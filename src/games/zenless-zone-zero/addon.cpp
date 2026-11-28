/*
 * Copyright (C) 2023 Carlos Lopez
 * SPDX-License-Identifier: MIT
 */

#define ImTextureID ImU64

// #define DEBUG_LEVEL_0

#define RENODX_MODS_SWAPCHAIN_VERSION 2

#include <algorithm>
#include <array>
#include <atomic>
#include <cstddef>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <mutex>
#include <optional>
#include <shared_mutex>
#include <span>
#include <string>
#include <string_view>
#include <unordered_map>
#include <utility>
#include <vector>

#include <d3d11.h>
#include <dxgi1_6.h>
#include <wrl/client.h>

#include <deps/imgui/imgui.h>
#include <include/reshade.hpp>

#include <embed/shaders.h>

#include "../../mods/shader.hpp"
#include "../../mods/swapchain.hpp"
#include "../../utils/command_action.hpp"
#include "../../utils/constants.hpp"
#include "../../utils/data.hpp"
#include "../../utils/detour.hpp"
#include "../../utils/directx.hpp"
#include "../../utils/dlss_hook.hpp"
#include "../../utils/log.hpp"
#include "../../utils/mutex.hpp"
#include "../../utils/path.hpp"
#include "../../utils/pipeline.hpp"
#include "../../utils/random.hpp"
#include "../../utils/render.hpp"
#include "../../utils/resource.hpp"
#include "../../utils/settings.hpp"
#include "../../utils/shader.hpp"
#include "../../utils/state.hpp"
#include "../../utils/swapchain.hpp"
#include "../../utils/vtable.hpp"
#include "./anti_lag.hpp"
#include "./common.hpp"
#include "./fidelityfx.hpp"
#include "./photomode.hpp"
#include "./shared.h"

namespace {

using zzz::CopyResourceWithBarriers;
using zzz::GetModuleFromAddress;
using zzz::IsEnabled;
using zzz::IsOptiScalerLoaded;
using zzz::MakeCopyDesc;

ShaderInjectData shader_injection;
// Fixed size: see shared.h.
static_assert(sizeof(ShaderInjectData) == 33 * sizeof(float));

float current_settings_mode = 0;
float remove_black_bars = 0;
float remove_character_fade = 0;
float remove_character_outlines = 0;

const std::string build_date = __DATE__;
const std::string build_time = __TIME__;

// Forward declarations for preset functions
void OnPresetOff();
void OnPresetHdrLook();
bool IsCustomToneMapperEnabled() { return shader_injection.tone_map_type != RENODX_TONE_MAP_TYPE_VANILLA; }
bool IsRenoDRTEnabled() { return shader_injection.tone_map_type == RENODX_TONE_MAP_TYPE_RENODRT; }
bool IsPsychoV17Enabled() { return shader_injection.tone_map_type == RENODX_TONE_MAP_TYPE_PSYCHOV17; }

// Streamline v2 hooks must precede the game's Streamline/DXGI/D3D12 setup, which needs ReShade's early addon load.
HMODULE addon_module = nullptr;
bool has_early_load_entry = false;
bool early_load_entry_added = false;
// Set in DllMain. OptiScaler loads before ReShade, as d3d12.dll or another proxy DLL.
bool optiscaler_loaded = false;

std::filesystem::path GetAddonPath() {
  std::wstring path(32768, L'\0');
  path.resize(GetModuleFileNameW(addon_module, path.data(), static_cast<DWORD>(path.size())));
  return path;
}

// ReShade config values are UTF-8.
std::filesystem::path Utf8Path(const std::string& value) {
  return std::u8string(value.begin(), value.end());
}

// ReShade loads [ADDON] LoadFromDllMain entries relative to its base path, or to [ADDON] AddonPath under it.
std::filesystem::path GetAddonSearchPath() {
  auto path = renodx::utils::path::GetReShadeBasePath();
  size_t size = 0;
  if (reshade::get_config_value(nullptr, "ADDON", "AddonPath", nullptr, &size) && size > 1) {
    std::string value(size, '\0');
    reshade::get_config_value(nullptr, "ADDON", "AddonPath", value.data(), &size);
    value.resize(strnlen(value.data(), value.size()));
    path /= Utf8Path(value);
  }
  return path;
}

// ReShade stores [ADDON] LoadFromDllMain as a null-separated list.
std::vector<std::string> ReadLoadFromDllMain() {
  size_t size = 0;
  if (!reshade::get_config_value(nullptr, "ADDON", "LoadFromDllMain", nullptr, &size) || size == 0) return {};
  std::string raw(size, '\0');
  if (!reshade::get_config_value(nullptr, "ADDON", "LoadFromDllMain", raw.data(), &size)) return {};

  // Elements can be empty, so walk the returned byte count instead of stopping at the first empty one.
  std::vector<std::string> values;
  for (size_t offset = 0; offset < size;) {
    const size_t length = strnlen(raw.data() + offset, size - offset);
    if (length != 0) values.emplace_back(raw.data() + offset, length);
    offset += length + 1;
  }
  return values;
}

// Only an entry that resolves to this module counts; a stale entry with the same file name fails to load early.
bool HasLoadFromDllMainEntry(const std::vector<std::string>& values) {
  const auto search_path = GetAddonSearchPath();
  const auto addon_path = GetAddonPath();
  return std::ranges::any_of(values, [&](const auto& value) {
    std::error_code error;
    return std::filesystem::equivalent(search_path / Utf8Path(value), addon_path, error);
  });
}

void AddLoadFromDllMainEntry() {
  early_load_entry_added = true;
  auto values = ReadLoadFromDllMain();
  if (HasLoadFromDllMainEntry(values)) return;
  // Replace stale entries for this addon with its path relative to the search path (absolute on another drive).
  const auto addon_path = GetAddonPath();
  std::erase_if(values, [&](const auto& value) {
    return _wcsicmp(Utf8Path(value).filename().c_str(), addon_path.filename().c_str()) == 0;
  });
  std::error_code error;
  auto entry = std::filesystem::relative(addon_path, GetAddonSearchPath(), error);
  if (entry.empty()) entry = addon_path;
  const auto utf8_entry = entry.u8string();
  values.emplace_back(utf8_entry.begin(), utf8_entry.end());

  std::string serialized;
  for (const auto& value : values) {
    serialized.append(value);
    serialized.push_back('\0');
  }
  reshade::set_config_value(nullptr, "ADDON", "LoadFromDllMain", serialized.c_str(), serialized.size());
  reshade::log::message(reshade::log::level::info, "Added this addon to [ADDON] LoadFromDllMain. Restart required.");
}

// Streamline answers this IID with the object below its proxy. The Streamline v2 hooks put ReShade's device, queues
// and swapchain above Streamline's, and ReShade forwards unknown IIDs, so tools that unwrap Streamline proxies
// (OptiScaler) get native objects and work past ReShade and Streamline. With OptiScaler, only Streamline may unwrap
// through ReShade; without it, tools such as ReLimiter need the native queue.
constexpr GUID IID_STREAMLINE_BASE_INTERFACE = {0xADEC44E2, 0x61F0, 0x45C3, {0xAD, 0x9F, 0x1B, 0x37, 0x37, 0x92, 0x84, 0xFF}};

using QueryInterfaceFn = HRESULT(STDMETHODCALLTYPE*)(IUnknown*, REFIID, void**);

// Original QueryInterface per Streamline proxy class (device, command queue, swapchain, factory); each class shares its
// vtable across instances. Published before the vtable can reach the hook, and never cleared.
std::atomic<QueryInterfaceFn> streamline_query_interfaces[4] = {};
std::mutex streamline_query_interface_mutex;

template <size_t Index>
HRESULT STDMETHODCALLTYPE StreamlineQueryInterface(IUnknown* proxy, REFIID riid, void** object) {
  if (riid == IID_STREAMLINE_BASE_INTERFACE) {
    void* callers[2] = {};
    const auto count = RtlCaptureStackBackTrace(1, 2, callers, nullptr);
    // ReShade forwards with a call or a tail call, so look past its frame when present.
    HMODULE requester = count > 0 ? GetModuleFromAddress(callers[0]) : nullptr;
    if (requester == reshade::internal::get_reshade_module_handle()) {
      requester = count > 1 ? GetModuleFromAddress(callers[1]) : nullptr;
    }
    wchar_t path[MAX_PATH] = L"";
    if (requester != nullptr && GetModuleFileNameW(requester, path, ARRAYSIZE(path)) != 0
        && _wcsnicmp(std::filesystem::path(path).filename().c_str(), L"sl.", 3) != 0) {
      if (object != nullptr) *object = nullptr;
      return E_NOINTERFACE;
    }
  }
  return streamline_query_interfaces[Index].load(std::memory_order_acquire)(proxy, riid, object);
}

constexpr QueryInterfaceFn STREAMLINE_QUERY_INTERFACE_HOOKS[] = {
    &StreamlineQueryInterface<0>,
    &StreamlineQueryInterface<1>,
    &StreamlineQueryInterface<2>,
    &StreamlineQueryInterface<3>,
};

void GuardStreamlineUnwrap(uint64_t native, size_t index) {
  // Decided at the first call (the first device), so an OptiScaler loaded after this addon is still guarded.
  static const bool guard = optiscaler_loaded || IsOptiScalerLoaded();
  if (!guard) return;
  auto* proxy = reinterpret_cast<IUnknown*>(native);
  if (proxy == nullptr || streamline_query_interfaces[index].load(std::memory_order_acquire) != nullptr) return;
  IUnknown* base = nullptr;
  if (FAILED(proxy->QueryInterface(IID_STREAMLINE_BASE_INTERFACE, reinterpret_cast<void**>(&base)))) return;
  base->Release();

  const std::scoped_lock lock(streamline_query_interface_mutex);
  if (streamline_query_interfaces[index].load(std::memory_order_relaxed) != nullptr) return;
  auto** entry = *reinterpret_cast<void***>(proxy);
  void* original = *entry;
  if (std::ranges::find(STREAMLINE_QUERY_INTERFACE_HOOKS, reinterpret_cast<QueryInterfaceFn>(original))
      != std::end(STREAMLINE_QUERY_INTERFACE_HOOKS)) {
    return;
  }
  streamline_query_interfaces[index].store(reinterpret_cast<QueryInterfaceFn>(original), std::memory_order_release);
  try {
    renodx::utils::vtable::internal::Replace(entry, original, reinterpret_cast<void*>(STREAMLINE_QUERY_INTERFACE_HOOKS[index]));
  } catch (const std::exception& e) {
    // Replace can roll back after the hook was briefly reachable, so the original stays published. This also leaves
    // one install attempt per class; without the guard OptiScaler unwraps as before.
    reshade::log::message(reshade::log::level::warning, e.what());
    return;
  }
  // The hook is never removed: ReShade does not unload early-loaded addons, and Streamline may be gone by exit.
  HMODULE pinned = nullptr;
  GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_PIN,
                     reinterpret_cast<LPCWSTR>(addon_module), &pinned);
  reshade::log::message(reshade::log::level::info, "Guarding Streamline unwrap behind ReShade.");
}

// ReLimiter 4.1 and later ask Streamline for the swapchain below its proxy, which here is ReShade's native swapchain.
// The shared slGetNativeInterface hook expects the game's ReShade swapchain: it answers with a wrapper around the input
// and drops Streamline's referenced answer. The tool then hooks a Present nobody calls and retries every second, and
// the leaked references keep the swapchain alive, so recreating it (frame generation on or off) fails with
// E_ACCESSDENIED. Swapchains that aren't ReShade's get Streamline's own answer; everything else goes to the shared hook.
decltype(&slGetNativeInterface) shared_get_native_interface = nullptr;

sl::Result OnGetNativeInterface(void* proxy_interface, void** base_interface) {
  auto* unknown = static_cast<IUnknown*>(proxy_interface);
  IDXGISwapChain* swapchain = nullptr;
  if (unknown != nullptr && SUCCEEDED(unknown->QueryInterface(&swapchain))) {
    swapchain->Release();
    renodx::utils::directx::ReShadeRetrieveBaseInterface* reshade_base = nullptr;
    if (FAILED(unknown->QueryInterface(&reshade_base))) {
      return renodx::utils::streamline::v2::Real_slGetNativeInterface(proxy_interface, base_interface);
    }
    reshade_base->Release();
  }
  return shared_get_native_interface(proxy_interface, base_interface);
}

// Detoured on top of the shared hook, which dlss_hook installed at startup, so this one runs first. Skipped when the
// shared hooks aren't installed (nothing to bypass to).
void HookGetNativeInterface() {
  if (renodx::utils::streamline::v2::Real_slGetNativeInterface == nullptr) return;
  HMODULE interposer = GetModuleHandleW(L"sl.interposer.dll");
  if (interposer == nullptr) return;
  shared_get_native_interface =
      reinterpret_cast<decltype(&slGetNativeInterface)>(GetProcAddress(interposer, "slGetNativeInterface"));
  if (shared_get_native_interface == nullptr) return;
  // The detour is permanent; keep this addon loaded.
  renodx::utils::platform::PinModule(addon_module);
  try {
    renodx::utils::detour::Install(
        std::array{renodx::utils::detour::Function(&shared_get_native_interface, &OnGetNativeInterface)});
  } catch (const std::exception& e) {
    shared_get_native_interface = nullptr;
    renodx::utils::log::w("Could not hook slGetNativeInterface: ", e.what());
  }
}

// Registered after the Streamline v2 hooks, so these see objects Streamline has already upgraded.
void OnInitStreamlineDevice(reshade::api::device* device) {
  // Once: this runs for every device, D3D11 ones included.
  static std::once_flag get_native_interface_hooked;
  std::call_once(get_native_interface_hooked, HookGetNativeInterface);
  GuardStreamlineUnwrap(device->get_native(), 0);
  if (!optiscaler_loaded || streamline_query_interfaces[3].load(std::memory_order_acquire) != nullptr) return;

  // OptiScaler creates its frame generation swapchain on the factory below Streamline's, past ReShade, so RenoDX never
  // sees it. Guard the factory class too, from a factory made like the game's (ReShade's in front of Streamline's).
  auto* create_factory = reinterpret_cast<decltype(&CreateDXGIFactory2)>(
      GetProcAddress(GetModuleHandleW(L"sl.interposer.dll"), "CreateDXGIFactory2"));
  IDXGIFactory2* factory = nullptr;
  if (create_factory == nullptr || FAILED(create_factory(0, IID_PPV_ARGS(&factory)))) return;
  // ReShade's factory proxy answers with the factory it wraps.
  renodx::utils::directx::ReShadeRetrieveBaseInterface* streamline_factory = nullptr;
  if (SUCCEEDED(factory->QueryInterface(&streamline_factory))) {
    GuardStreamlineUnwrap(reinterpret_cast<uint64_t>(streamline_factory), 3);
    streamline_factory->Release();
  }
  factory->Release();
}

void OnInitStreamlineCommandQueue(reshade::api::command_queue* queue) {
  GuardStreamlineUnwrap(queue->get_native(), 1);
}

struct LastUberpostDraw {
  uint64_t target = 0u;  // Original (non-clone) resource handle.
  bool encoded = false;
};

struct LastUpscalerCopy {
  uint32_t width = 0u;
  uint32_t height = 0u;
  bool encoded = false;
};

// Original resource handle of the upscaler's input texture, learned from the uberpost draw before 0x4990EB8E and
// kept until destroy_resource / destroy_device so menu transitions don't break temporal history.
std::atomic<uint64_t> upscaler_input = 0u;

// Last non-back-buffer uberpost draw (VS 0x255B5295) per command list.
renodx::utils::data::ParallelFlatHashMap<reshade::api::command_list*, LastUberpostDraw, std::shared_mutex>
    last_uberpost_draws;

// Last 0x4990EB8E draw (DLSS/FSR output copy) per command list. Following 0xAA3651BE and 0xF1F5DD47 draws into
// colour targets of the same size copy the upscaler output for frame generation and photo-mode capture.
renodx::utils::data::ParallelFlatHashMap<reshade::api::command_list*, LastUpscalerCopy, std::shared_mutex>
    last_upscaler_copies;

// Per-command-list upscaler state belongs to one recording (reset_command_list, destroy_command_list).
void ForgetUpscalerCommandListState(reshade::api::command_list* cmd_list) {
  last_uberpost_draws.erase(cmd_list);
  last_upscaler_copies.erase(cmd_list);
}

uint64_t GetSingleRenderTargetOriginal(reshade::api::command_list* cmd_list) {
  const auto& render_targets = renodx::utils::swapchain::GetRenderTargets(cmd_list);
  if (render_targets.size() != 1u || render_targets[0].handle == 0u) return 0u;
  return renodx::utils::resource::GetResourceFromView(cmd_list->get_device(), render_targets[0]).handle;
}

bool IsColorTargetFormat(reshade::api::format format) {
  switch (format) {
    case reshade::api::format::r8g8b8a8_typeless:
    case reshade::api::format::r8g8b8a8_unorm:
    case reshade::api::format::r8g8b8a8_unorm_srgb:
    case reshade::api::format::b8g8r8a8_typeless:
    case reshade::api::format::b8g8r8a8_unorm:
    case reshade::api::format::b8g8r8a8_unorm_srgb:
    case reshade::api::format::r10g10b10a2_typeless:
    case reshade::api::format::r10g10b10a2_unorm:
    case reshade::api::format::r16g16b16a16_typeless:
    case reshade::api::format::r16g16b16a16_float:
      return true;
    default:
      return false;
  }
}

// Pushes a stack copy of shader_injection with custom_screen_width = -1 (the per-draw AP1 upscaler sentinel) and
// returns false so mods::shader skips its default push. Falls back to true if pipeline layout details are missing.
bool PushUpscalerColorSpaceInjection(reshade::api::command_list* cmd_list) {
  const auto pipeline = renodx::utils::state::GetBoundShaderPipeline(
      cmd_list, reshade::api::pipeline_stage::pixel_shader);
  if (pipeline.handle == 0u) return true;
  reshade::api::pipeline_layout layout = {0u};
  int32_t index = -1;
  int32_t offset = 0;
  renodx::utils::shader::GetPipelineShaderDetails(
      pipeline, [&](const renodx::utils::pipeline::PipelineShaderDetails& details) {
        layout = details.injection_layout;
        index = details.injection_index;
        offset = details.injection_constant_buffer_offset;
      });
  if (layout.handle == 0u || index < 0) {
    static std::atomic_flag warned;
    if (!warned.test_and_set()) {
      renodx::utils::log::w("Upscaler colour-space injection skipped: missing pipeline layout/index.");
    }
    return true;
  }

  ShaderInjectData local;
  {
    const std::shared_lock lock(renodx::utils::mutex::global_mutex);
    local = shader_injection;
  }
  local.custom_screen_width = -1.f;

  renodx::utils::constants::PushShaderInjections(
      cmd_list,
      layout,
      static_cast<uint32_t>(index),
      false,
      {reinterpret_cast<float*>(&local), sizeof(local) / sizeof(float)},
      static_cast<uint32_t>(offset));
  return false;
}

// Runs at the vertex stage of VS 0x255B5295, before the pixel stage's OnUberpostInject.
constexpr auto RecordUberpostDraw =
    []<typename Context>(Context& context) -> renodx::utils::command_action::CallbackResult<Context> {
  if (context.cmd_list->get_device()->get_api() != reshade::api::device_api::d3d12) return {};
  if (renodx::utils::swapchain::HasBackBufferRenderTarget(context.cmd_list)) return {};
  if (const uint64_t target = GetSingleRenderTargetOriginal(context.cmd_list); target != 0u) {
    last_uberpost_draws.insert_or_assign(context.cmd_list, LastUberpostDraw{.target = target, .encoded = false});
  }
  return {};
};

bool OnUberpostInject(reshade::api::command_list* cmd_list) {
  const uint64_t input = upscaler_input.load(std::memory_order_relaxed);
  if (input == 0u) return true;
  if (renodx::utils::state::GetCurrentShaderHash(cmd_list, reshade::api::pipeline_stage::vertex_shader) != 0x255B5295u) {
    return true;
  }
  if (GetSingleRenderTargetOriginal(cmd_list) != input) return true;
  if (PushUpscalerColorSpaceInjection(cmd_list)) return true;
  last_uberpost_draws.insert_or_assign(cmd_list, LastUberpostDraw{.target = input, .encoded = true});
  return false;
}

// VR training's effect pass reads the uberpost's output and always writes BT.709; it decodes its input when that
// uberpost encoded AP1. Its frames stay out of the learning: the list's record is removed, so the copy neither decodes
// nor relearns, and the uberpost encodes again as soon as the effect ends (a session or resolution change during an
// effect learns its input on the first frame after it).
constexpr std::array VREFFECT_SHADERS = {
    0x29A18EE1u, 0x31CB677Eu, 0x768EF05Eu, 0x811F7AC5u, 0x9AFC9200u, 0xAA6A4120u, 0xCACF9E45u};

bool OnVreffectInject(reshade::api::command_list* cmd_list) {
  bool uberpost_encoded = false;
  last_uberpost_draws.erase_if(cmd_list, [&](const auto& entry) {
    const auto& [list, draw] = entry;
    uberpost_encoded = draw.encoded;
    return true;
  });
  if (!uberpost_encoded) return true;
  return PushUpscalerColorSpaceInjection(cmd_list);
}

bool OnUpscalerWriterReplace(reshade::api::command_list* cmd_list) {
  uint64_t encoded_target = 0u;
  last_uberpost_draws.if_contains(cmd_list, [&](const auto& entry) {
    const auto& [list, draw] = entry;
    if (draw.encoded) {
      encoded_target = draw.target;
    }
  });
  return encoded_target != 0u && GetSingleRenderTargetOriginal(cmd_list) == encoded_target;
}

bool IsDisplaySizeColorTarget(const reshade::api::resource_desc& desc) {
  if (!IsColorTargetFormat(desc.texture.format)) return false;
  const std::shared_lock lock(renodx::utils::mutex::global_mutex);
  return shader_injection.custom_screen_width > 0.f
         && shader_injection.custom_screen_height > 0.f
         && desc.texture.width == static_cast<uint32_t>(shader_injection.custom_screen_width)
         && desc.texture.height == static_cast<uint32_t>(shader_injection.custom_screen_height);
}

// With frame generation the screen shows a flipped copy of the DLSS/FSR output instead of 0x4990EB8E's result,
// and blurred menus and photo-mode previews draw 0x4990EB8E into display-size RGBA temp buffers. Only those
// colour targets (and paired display-size RGBA 0xAA3651BE copies) get RCAS, film grain and AP1 decode; other
// uses of these generic blits (e.g. FSR FG's R16G16 motion-vector and R32 depth copies) stay vanilla.
bool OnUpscalerCopyReplace(reshade::api::command_list* cmd_list) {
  const uint64_t target_handle = GetSingleRenderTargetOriginal(cmd_list);
  if (target_handle == 0u) return false;
  const auto target_desc = cmd_list->get_device()->get_resource_desc({target_handle});
  const bool is_screen_color_target = renodx::utils::swapchain::HasBackBufferRenderTarget(cmd_list)
                                      || zzz::ffx::IsFrameGenerationBuffer({target_handle})
                                      || IsDisplaySizeColorTarget(target_desc);
  if (!is_screen_color_target) return false;
  uint64_t uberpost_target = 0u;
  bool encoded = false;
  last_uberpost_draws.if_contains(cmd_list, [&](const auto& entry) {
    const auto& [list, draw] = entry;
    uberpost_target = draw.target;
    encoded = draw.encoded;
  });
  if (uberpost_target != 0u) {
    // Destroyed inputs are cleared (OnDestroyResource), so another non-zero value is a live texture.
    const uint64_t previous_input = upscaler_input.load(std::memory_order_relaxed);
    if (previous_input != 0u && previous_input != uberpost_target) {
      static std::atomic_flag switch_logged;
      if (!switch_logged.test_and_set()) {
        renodx::utils::log::i("Upscaler input switched to another live texture (logged once).");
      }
    }
    upscaler_input.store(uberpost_target, std::memory_order_relaxed);
  }
  last_upscaler_copies.insert_or_assign(
      cmd_list,
      LastUpscalerCopy{
          .width = target_desc.texture.width,
          .height = target_desc.texture.height,
          .encoded = encoded,
      });
  return true;
}

bool OnUpscalerCopyInject(reshade::api::command_list* cmd_list) {
  bool encoded = false;
  last_upscaler_copies.if_contains(cmd_list, [&](const auto& entry) {
    const auto& [list, copy] = entry;
    encoded = copy.encoded;
  });
  if (!encoded) return true;
  return PushUpscalerColorSpaceInjection(cmd_list);
}

bool OnFrameGenerationCopyReplace(reshade::api::command_list* cmd_list) {
  const uint64_t target_handle = GetSingleRenderTargetOriginal(cmd_list);
  if (target_handle == 0u) return false;
  const auto target_desc = cmd_list->get_device()->get_resource_desc({target_handle});
  if (!IsColorTargetFormat(target_desc.texture.format)) return false;
  bool matches = false;
  last_upscaler_copies.if_contains(cmd_list, [&](const auto& entry) {
    const auto& [list, copy] = entry;
    matches = copy.width == target_desc.texture.width && copy.height == target_desc.texture.height;
  });
  return matches;
}

// Photo capture (DX12 0xF1F5DD47, DX11 0xCF733AF0) copies the scene into a display-size RGBA TempBuffer across all
// AA modes (TAA, DLSS, FSR). On DX12, OnUpscalerCopyInject sets the AP1 decode flag only when last_upscaler_copies was
// encoded.
bool OnPhotoCaptureReplace(reshade::api::command_list* cmd_list) {
  // DX11's photo blit shares its bytecode with Hidden/VolumetricFogBlit (VS 0x4F044ACA, every frame); Gaussian Blur's
  // vertex shader marks the photo capture.
  if (cmd_list->get_device()->get_api() == reshade::api::device_api::d3d11
      && renodx::utils::state::GetCurrentShaderHash(cmd_list, reshade::api::pipeline_stage::vertex_shader) != 0xA249127Bu) {
    return false;
  }
  const uint64_t target_handle = GetSingleRenderTargetOriginal(cmd_list);
  if (target_handle == 0u) return false;
  if (renodx::utils::swapchain::HasBackBufferRenderTarget(cmd_list)
      || zzz::ffx::IsFrameGenerationBuffer({target_handle})) {
    return false;
  }
  return IsDisplaySizeColorTarget(cmd_list->get_device()->get_resource_desc({target_handle}));
}

// The replacement stays bound after the draw, and Unity can draw with this pipeline again without rebinding it.
// Rebind the game's pipeline (the tracked one) so later uses of the blit stay vanilla.
void RebindGamePipeline(reshade::api::command_list* cmd_list) {
  renodx::utils::state::PipelineBind bind = {};
  const auto pipeline = renodx::utils::state::GetBoundShaderPipeline(
      cmd_list, reshade::api::pipeline_stage::pixel_shader, nullptr, &bind);
  if (pipeline.handle != 0u) {
    cmd_list->bind_pipeline(bind.stages, pipeline);
  }
}

// DX12 without frame generation draws the UI straight onto the scene in the back buffer. For Hide UI and for RCAS
// and film grain without a DLSS/FSR copy pass (TAA, SMAA, no AA), the scene is copied out once it is complete and
// the back buffer cleared, so the UI lands in it as a separate premultiplied layer, as the game itself does with
// frame generation. ui_composite_pixel_shader recombines both at present. Mid-frame this only adds a copy and a
// clear, which leave the game's bindings alone.
struct UiLayer {
  reshade::api::resource scene = {0u};
  reshade::api::resource_view render_target_view = {0u};
  renodx::utils::render::RenderPass composite_pass;
  float apply_scene_effects = 0.f;
  bool separated = false;
};

struct UiLayerState {
  std::shared_mutex mutex;
  // Owns every resource below: the game's D3D12 device.
  reshade::api::device* device = nullptr;
  // Keyed by RenoDX's back buffer clone. Node-based on purpose: composite_pass holds &layer.apply_scene_effects.
  std::unordered_map<uint64_t, UiLayer> layers;
  // ZZZ has one swapchain per device; resizes recreate everything through destroy_swapchain.
  reshade::api::resource ui_copy = {0u};
  reshade::api::resource_desc ui_copy_desc = {};
  // The shader injection for the composite, copied at present under the settings lock.
  ShaderInjectData injection = {};
  // A composite failed: no more separating until the swapchain is recreated.
  bool failed = false;
};
UiLayerState ui_layers;

reshade::api::resource GetCloneOrSelf(reshade::api::resource resource) {
  renodx::utils::resource::GetResourceInfo(resource, [&](const renodx::utils::resource::ResourceInfo& info) {
    if (!info.is_clone && info.clone.handle != 0u) {
      resource = info.clone;
    }
  });
  return resource;
}

// Null unless the back buffer is the only render target. With OptiScaler's frame generation off, the game draws into
// the buffers of OptiScaler's idle frame generation swapchain instead, which FidelityFX copies to the back buffer.
reshade::api::resource GetBoundBackBufferClone(reshade::api::command_list* cmd_list) {
  const auto& render_targets = renodx::utils::swapchain::GetRenderTargets(cmd_list);
  if (render_targets.size() != 1u || render_targets[0].handle == 0u) return {0u};
  const auto target = cmd_list->get_device()->get_resource_from_view(render_targets[0]);
  if (!renodx::utils::swapchain::HasBackBufferRenderTarget(cmd_list) && !zzz::ffx::IsIdleFrameGenerationBuffer(target)) {
    return {0u};
  }
  return GetCloneOrSelf(target);
}

void DestroyUiLayers(reshade::api::device* device) {
  const std::unique_lock lock(ui_layers.mutex);
  if (device != ui_layers.device) return;
  for (auto& [clone, layer] : ui_layers.layers) {
    layer.composite_pass.DestroyAll(device);
    device->destroy_resource_view(layer.render_target_view);
    device->destroy_resource(layer.scene);
  }
  ui_layers.layers.clear();
  if (ui_layers.ui_copy.handle != 0u) {
    device->destroy_resource(ui_layers.ui_copy);
    ui_layers.ui_copy = {0u};
  }
  ui_layers.device = nullptr;
  ui_layers.failed = false;
}

// Before the last scene draw into the back buffer: the uberpost with TAA, SMAA or no AA (scene_needs_effects), or the
// DLSS/FSR output copy, which applies RCAS and film grain itself. Creates everything that can fail first, then
// separates the UI layer right after the draw.
template <typename Context>
renodx::utils::command_action::CallbackResult<Context> PrepareUiLayer(Context& context, bool scene_needs_effects) {
  auto* device = context.cmd_list->get_device();
  if (device->get_api() != reshade::api::device_api::d3d12) return {};
  bool apply_scene_effects = false;
  {
    const std::shared_lock lock(renodx::utils::mutex::global_mutex);
    apply_scene_effects = scene_needs_effects
                          && (shader_injection.custom_rcas != 0.f || shader_injection.custom_film_grain != 0.f);
    if (shader_injection.custom_hide_ui == 0.f && !apply_scene_effects) return {};
  }
  const auto clone = GetBoundBackBufferClone(context.cmd_list);
  if (clone.handle == 0u) return {};
  const auto clone_desc = device->get_resource_desc(clone);
  const auto view_format = reshade::api::format_to_default_typed(clone_desc.texture.format);
  const auto copy_desc = MakeCopyDesc(clone_desc);

  const std::unique_lock lock(ui_layers.mutex);
  if (ui_layers.failed || (ui_layers.device != nullptr && ui_layers.device != device)) return {};
  ui_layers.device = device;
  if (ui_layers.ui_copy.handle == 0u) {
    if (!device->create_resource(copy_desc, nullptr, reshade::api::resource_usage::shader_resource, &ui_layers.ui_copy)) {
      ui_layers.ui_copy = {0u};
      return {};
    }
    ui_layers.ui_copy_desc = copy_desc;
  } else if (ui_layers.ui_copy_desc.texture.width != copy_desc.texture.width
             || ui_layers.ui_copy_desc.texture.height != copy_desc.texture.height
             || ui_layers.ui_copy_desc.texture.format != copy_desc.texture.format) {
    // Another back buffer size without a swapchain recreation: stay vanilla rather than replace a texture that
    // composite passes and in-flight frames still use.
    return {};
  }
  auto& layer = ui_layers.layers[clone.handle];
  if (layer.scene.handle == 0u) {
    if (!device->create_resource(copy_desc, nullptr, reshade::api::resource_usage::shader_resource, &layer.scene)) {
      ui_layers.layers.erase(clone.handle);
      return {};
    }
    if (!device->create_resource_view(
            clone,
            reshade::api::resource_usage::render_target,
            reshade::api::resource_view_desc(view_format),
            &layer.render_target_view)) {
      device->destroy_resource(layer.scene);
      ui_layers.layers.erase(clone.handle);
      return {};
    }
    auto& pass = layer.composite_pass;
    pass.render_target_slots.resources = {clone};
    pass.render_target_slots.view_descs = {reshade::api::resource_view_desc(view_format)};
    pass.shader_resource_slots.resources = {layer.scene, ui_layers.ui_copy};
    pass.shader_resource_slots.view_descs = {reshade::api::resource_view_desc(view_format), reshade::api::resource_view_desc(view_format)};
    pass.sampler_descs = {reshade::api::sampler_desc{}};
    pass.pipeline_subobjects.vertex_shader = __swap_chain_proxy_vertex_shader_dx12;
    pass.pipeline_subobjects.pixel_shader = __ui_composite_pixel_shader_dx12;
    pass.push_constants[renodx::utils::render::ConstantBuffersSlots{0u, 0u}] = std::span<const float>(&layer.apply_scene_effects, 1u);
    pass.push_constants[renodx::utils::render::ConstantBuffersSlots{13u, 50u}] = std::span<const float>(
        reinterpret_cast<const float*>(&ui_layers.injection),
        sizeof(ui_layers.injection) / sizeof(float));
    pass.revert_state_after_render = false;
    pass.use_render_pass = false;
  }
  layer.apply_scene_effects = (apply_scene_effects ? 1.f : 0.f);

  return {
      .post_callback = [](Context& drawn_context, const void*) {
        const auto drawn_clone = GetBoundBackBufferClone(drawn_context.cmd_list);
        const std::unique_lock drawn_lock(ui_layers.mutex);
        const auto found = ui_layers.layers.find(drawn_clone.handle);
        if (found == ui_layers.layers.end()) return;
        auto& [clone_handle, drawn_layer] = *found;
        auto* cmd_list = drawn_context.cmd_list;
        CopyResourceWithBarriers(cmd_list, drawn_clone, reshade::api::resource_usage::render_target,
                                 drawn_layer.scene, reshade::api::resource_usage::shader_resource);
        const float transparent[4] = {0.f, 0.f, 0.f, 0.f};
        cmd_list->clear_render_target_view(drawn_layer.render_target_view, transparent, 0u, nullptr);
        drawn_layer.separated = true;
      },
  };
}

// command_action callbacks, registered for these draws only: requesting a post-draw step makes the draw replayed.
constexpr auto PrepareUiLayerAtUberpost = [](auto& context) { return PrepareUiLayer(context, true); };
constexpr auto PrepareUiLayerAtUpscalerCopy = [](auto& context) { return PrepareUiLayer(context, false); };

// With DLSS frame generation the game composites its own UI buffer into the back buffer.
bool OnDlssUiCompositionDraw(reshade::api::command_list* cmd_list) {
  const auto clone = GetBoundBackBufferClone(cmd_list);
  const std::unique_lock lock(ui_layers.mutex);
  if (auto found = ui_layers.layers.find(clone.handle); found != ui_layers.layers.end()) {
    auto& [clone_handle, layer] = *found;
    layer.separated = false;
  }
  return true;
}

void OnPresent(
    reshade::api::command_queue* queue,
    reshade::api::swapchain* swapchain,
    const reshade::api::rect* source_rect,
    const reshade::api::rect* dest_rect,
    uint32_t dirty_rect_count,
    const reshade::api::rect* dirty_rects) {
  auto* device = queue->get_device();
  if (device->get_api() != reshade::api::device_api::d3d12) return;
  const auto back_buffer_clone = GetCloneOrSelf(swapchain->get_current_back_buffer());
  ShaderInjectData injection;
  {
    const std::shared_lock lock(renodx::utils::mutex::global_mutex);
    injection = shader_injection;
  }

  const std::unique_lock lock(ui_layers.mutex);
  if (device != ui_layers.device) return;
  auto found = ui_layers.layers.find(back_buffer_clone.handle);
  if (found == ui_layers.layers.end() && optiscaler_loaded) {
    found = std::ranges::find_if(ui_layers.layers, [](const auto& entry) {
      const auto& [clone_handle, layer] = entry;
      return layer.separated;
    });
  }
  if (found == ui_layers.layers.end()) return;
  auto& [layer_clone_handle, layer] = *found;
  if (!layer.separated) return;
  // With OptiScaler, the layer is in its frame generation swapchain buffer, already copied here with the UI.
  const reshade::api::resource layer_target = {layer_clone_handle};
  layer.separated = false;
  ui_layers.injection = injection;

  auto* cmd_list = queue->get_immediate_command_list();
  CopyResourceWithBarriers(cmd_list, back_buffer_clone, reshade::api::resource_usage::render_target,
                           ui_layers.ui_copy, reshade::api::resource_usage::shader_resource);
  if (layer.composite_pass.Render(cmd_list, queue)) {
    if (layer_target != back_buffer_clone) {
      CopyResourceWithBarriers(cmd_list, layer_target, reshade::api::resource_usage::render_target,
                               back_buffer_clone, reshade::api::resource_usage::render_target);
    }
    // RenoDX's swapchain proxy samples the clone next without a transition (AMD showed tiles of the cleared UI layer).
    cmd_list->barrier(back_buffer_clone, reshade::api::resource_usage::render_target, reshade::api::resource_usage::shader_resource);
    cmd_list->barrier(back_buffer_clone, reshade::api::resource_usage::shader_resource, reshade::api::resource_usage::render_target);
    return;
  }

  // Show the scene rather than only the UI layer.
  CopyResourceWithBarriers(cmd_list, layer.scene, reshade::api::resource_usage::shader_resource,
                           back_buffer_clone, reshade::api::resource_usage::render_target);
  ui_layers.failed = true;
  renodx::utils::log::e("UI layer composite failed; Hide UI and RCAS/film grain without an upscaler are off until the swapchain is recreated.");
}

// DX11 draws the UI into the uberpost's render target, which the final blit (0x20133A8B) copies to the back buffer
// and where RCAS and film grain are applied. For Hide UI the scene is copied right after the uberpost, and the blit
// samples that copy. Menus render their 3D scene into another target, so their blit keeps the UI. The uberpost's vertex
// shader (0xA249127B) also draws other targets (LUT builders, blur passes, a smaller second uberpost, the photo
// capture), so only targets shaped like the blit's source are copied: no copy recreated per frame, and it follows
// render scale and window size.
struct Dx11SceneCopy {
  std::shared_mutex mutex;
  // Owns resource and view.
  reshade::api::device* device = nullptr;
  reshade::api::resource resource = {0u};
  reshade::api::resource_view view = {0u};
  // The uberpost's target (RenoDX's clone) copied this frame, until the blit reads it.
  reshade::api::resource copied_target = {0u};
  // Size and format of the texture the last blit into the back buffer read, recorded also while Hide UI is off.
  uint32_t blit_source_width = 0u;
  uint32_t blit_source_height = 0u;
  reshade::api::format blit_source_format = reshade::api::format::unknown;
};
Dx11SceneCopy dx11_scene_copy;
// The blit's own scene view, restored after the draw: Unity skips rebinding views it believes are bound.
thread_local Microsoft::WRL::ComPtr<ID3D11ShaderResourceView> blit_scene_view;

void DestroyDx11SceneCopy(reshade::api::device* device) {
  const std::unique_lock lock(dx11_scene_copy.mutex);
  if (device != dx11_scene_copy.device) return;
  if (dx11_scene_copy.view.handle != 0u) {
    device->destroy_resource_view(dx11_scene_copy.view);
  }
  if (dx11_scene_copy.resource.handle != 0u) {
    device->destroy_resource(dx11_scene_copy.resource);
  }
  dx11_scene_copy.device = nullptr;
  dx11_scene_copy.resource = {0u};
  dx11_scene_copy.view = {0u};
  dx11_scene_copy.copied_target = {0u};
}

constexpr auto CopySceneAfterUberpostDx11 = []<typename Context>(Context& context) -> renodx::utils::command_action::CallbackResult<Context> {
  if (context.cmd_list->get_device()->get_api() != reshade::api::device_api::d3d11 || !IsEnabled(shader_injection.custom_hide_ui)) return {};
  return {
      .post_callback = [](Context& drawn_context, const void*) {
        auto* cmd_list = drawn_context.cmd_list;
        auto* device = cmd_list->get_device();
        const auto& render_targets = renodx::utils::swapchain::GetRenderTargets(cmd_list);
        if (render_targets.size() != 1u || render_targets[0].handle == 0u) return;
        const auto target = GetCloneOrSelf(device->get_resource_from_view(render_targets[0]));
        const auto target_desc = device->get_resource_desc(target);

        const std::unique_lock lock(dx11_scene_copy.mutex);
        if (target_desc.texture.width != dx11_scene_copy.blit_source_width
            || target_desc.texture.height != dx11_scene_copy.blit_source_height
            || target_desc.texture.format != dx11_scene_copy.blit_source_format) {
          return;
        }
        if (dx11_scene_copy.device != nullptr && dx11_scene_copy.device != device) return;
        dx11_scene_copy.device = device;
        const auto copy_desc = (dx11_scene_copy.resource.handle != 0u
                                    ? device->get_resource_desc(dx11_scene_copy.resource)
                                    : reshade::api::resource_desc{});
        if (copy_desc.texture.width != target_desc.texture.width
            || copy_desc.texture.height != target_desc.texture.height
            || copy_desc.texture.format != target_desc.texture.format) {
          // D3D11 keeps resources alive while the GPU still uses them.
          if (dx11_scene_copy.view.handle != 0u) {
            device->destroy_resource_view(dx11_scene_copy.view);
            dx11_scene_copy.view = {0u};
          }
          if (dx11_scene_copy.resource.handle != 0u) {
            device->destroy_resource(dx11_scene_copy.resource);
            dx11_scene_copy.resource = {0u};
          }
          if (!device->create_resource(
                  MakeCopyDesc(target_desc),
                  nullptr,
                  reshade::api::resource_usage::shader_resource,
                  &dx11_scene_copy.resource)) {
            dx11_scene_copy.resource = {0u};
            return;
          }
          if (!device->create_resource_view(
                  dx11_scene_copy.resource,
                  reshade::api::resource_usage::shader_resource,
                  reshade::api::resource_view_desc(reshade::api::format_to_default_typed(target_desc.texture.format)),
                  &dx11_scene_copy.view)) {
            device->destroy_resource(dx11_scene_copy.resource);
            dx11_scene_copy.resource = {0u};
            dx11_scene_copy.view = {0u};
            return;
          }
        }
        cmd_list->copy_resource(target, dx11_scene_copy.resource);
        dx11_scene_copy.copied_target = target;
      },
  };
};

// Swap the final blit's scene view for the copy taken after the uberpost.
bool OnDx11FinalBlitDraw(reshade::api::command_list* cmd_list) {
  auto* device = cmd_list->get_device();
  if (device->get_api() != reshade::api::device_api::d3d11) return true;
  auto* context = reinterpret_cast<ID3D11DeviceContext*>(cmd_list->get_native());
  Microsoft::WRL::ComPtr<ID3D11ShaderResourceView> scene_view;
  context->PSGetShaderResources(0u, 1u, scene_view.GetAddressOf());
  if (scene_view == nullptr) return true;
  Microsoft::WRL::ComPtr<ID3D11Resource> scene;
  scene_view->GetResource(scene.GetAddressOf());
  const auto source = GetCloneOrSelf({reinterpret_cast<uint64_t>(scene.Get())});
  // Recorded only from blits into the back buffer, so no other use of this blit sets the shape.
  const bool to_back_buffer = renodx::utils::swapchain::HasBackBufferRenderTarget(cmd_list);
  const auto source_desc = (to_back_buffer ? device->get_resource_desc(source) : reshade::api::resource_desc{});
  const bool hide_ui = IsEnabled(shader_injection.custom_hide_ui);

  const std::unique_lock lock(dx11_scene_copy.mutex);
  if (to_back_buffer) {
    dx11_scene_copy.blit_source_width = source_desc.texture.width;
    dx11_scene_copy.blit_source_height = source_desc.texture.height;
    dx11_scene_copy.blit_source_format = source_desc.texture.format;
  }
  if (!hide_ui || dx11_scene_copy.copied_target.handle == 0u || source.handle != dx11_scene_copy.copied_target.handle) return true;
  dx11_scene_copy.copied_target = {0u};
  auto* scene_copy_view = reinterpret_cast<ID3D11ShaderResourceView*>(dx11_scene_copy.view.handle);
  context->PSSetShaderResources(0u, 1u, &scene_copy_view);
  blit_scene_view = std::move(scene_view);
  return true;
}

void OnDx11FinalBlitDrawn(reshade::api::command_list* cmd_list) {
  if (blit_scene_view == nullptr) return;
  auto* context = reinterpret_cast<ID3D11DeviceContext*>(cmd_list->get_native());
  context->PSSetShaderResources(0u, 1u, blit_scene_view.GetAddressOf());
  blit_scene_view.Reset();
}

// No key: never saved, and every preset load turns it off (ResetHideUi). The game isn't playable without its UI.
renodx::utils::settings::Setting* const hide_ui_setting = new renodx::utils::settings::Setting{
    .binding = &shader_injection.custom_hide_ui,
    .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
    .default_value = 0.f,
    .label = "Hide UI",
    .section = "Effects",
    .tooltip = "Hides the user interface. Always off when the game starts.",
};

// Without a key the settings presets don't cover it: preset loads, Preset Off, HDR Look and Reset All call this.
void ResetHideUi() {
  const std::unique_lock lock(renodx::utils::mutex::global_mutex);
  hide_ui_setting->Set(0.f)->Write();
}

// Hide UI hotkey as a Win32 virtual-key code, 0 = none. Saved in the global section, not per preset.
std::atomic_int hide_ui_hotkey = 0;
// Set by the hotkey button, advanced in OnReShadePresent. While capturing, the current hotkey doesn't toggle Hide UI.
enum HotkeyCapture : int {
  HOTKEY_CAPTURE_NONE,
  HOTKEY_CAPTURE_STARTED,
  HOTKEY_CAPTURE_WAITING,
};
std::atomic_int hide_ui_hotkey_capture = HOTKEY_CAPTURE_NONE;

// ReShade's input only counts keys while the game window has focus, and keeps counting them while its overlay is
// open (GetAsyncKeyState returns nothing then).
void OnReShadePresent(reshade::api::effect_runtime* runtime) {
  switch (hide_ui_hotkey_capture.load()) {
    case HOTKEY_CAPTURE_STARTED:
      // Skip the frame of the click: Enter or Space may have pressed the button.
      hide_ui_hotkey_capture.store(HOTKEY_CAPTURE_WAITING);
      return;
    case HOTKEY_CAPTURE_WAITING: {
      // Lowest key code pressed this frame; codes below 0x08 are mouse buttons.
      const auto key = static_cast<int>(runtime->last_key_pressed());
      if (key < 0x08) return;
      hide_ui_hotkey_capture.store(HOTKEY_CAPTURE_NONE);
      if (key == VK_ESCAPE) return;
      hide_ui_hotkey.store((key == VK_BACK || key == VK_DELETE) ? 0 : key);
      reshade::set_config_value(nullptr, renodx::utils::settings::global_name.c_str(), "HideUIHotkey", hide_ui_hotkey.load());
      return;
    }
    default:
      break;
  }

  const int hotkey = hide_ui_hotkey.load();
  // Preset Off shows the vanilla game.
  if (hotkey == 0 || renodx::utils::settings::IsPresetOff() || !runtime->is_key_pressed(hotkey)) return;
  const std::unique_lock lock(renodx::utils::mutex::global_mutex);
  hide_ui_setting->Set((hide_ui_setting->GetValue() == 0.f) ? 1.f : 0.f)->Write();
}

bool OnReShadeOpenOverlay(reshade::api::effect_runtime* runtime, bool open, reshade::api::input_source source) {
  if (!open) {
    hide_ui_hotkey_capture.store(HOTKEY_CAPTURE_NONE);
  }
  return false;
}

// Unity UI-Default: replaced only to drop the pillarbox bars, so vanilla runs while the setting is off. Only on
// screen-size targets: the shader tests positions against the screen size, and UI/Default also draws elsewhere (the
// in-game photo card).
bool OnBlackBarsReplace(reshade::api::command_list* cmd_list) {
  if (!IsEnabled(remove_black_bars)) return false;
  const uint64_t target_handle = GetSingleRenderTargetOriginal(cmd_list);
  return target_handle != 0u && IsDisplaySizeColorTarget(cmd_list->get_device()->get_resource_desc({target_handle}));
}

// Agent shaders with the close-camera dither (d3d12/ and d3d11/characterfade/), replaced while the fade is removed.
// Hashes of game 3.3; a game update can change them (and the outline lists below): the replacements are the decompiled
// shaders with only the dither and dissolve discards commented out.
constexpr std::array CHARACTER_FADE_SHADERS = {
    0x110A2D6Au, 0x29C1AF04u, 0x4B1A80DDu, 0x8D9117FAu, 0xA6624D40u,                             // DX12
    0x23558544u, 0x470ECFD4u, 0xC718060Au, 0xCC007A00u, 0xD21F0668u, 0xD84F4D12u, 0xF496A6E2u};  // DX11

// Every outlineFragment pixel shader in the game's precompiled set (a DevKit shader dump after the in-game
// precompilation). Agents, also in menus, draw their outlines with ExecuteIndirect; NPCs share some of these shaders
// but draw them directly, so they keep theirs.
constexpr std::array CHARACTER_OUTLINE_SHADERS = {
    0x02714C65u, 0x02DE1C0Du, 0x03C7E13Bu, 0x0DA8D902u, 0x110A2D6Au, 0x129C5788u,
    0x132479FCu, 0x17C38B56u, 0x1CDF328Fu, 0x1DF07E84u, 0x20AEE8E1u, 0x260461D7u,
    0x28741E6Eu, 0x2A1FA64Au, 0x368488B8u, 0x3A3EA11Au, 0x42503801u, 0x43AEDE1Fu,
    0x443DD539u, 0x456B170Au, 0x48E0E954u, 0x4AF2D126u, 0x4F9536CFu, 0x57686E23u,
    0x5C48C2D6u, 0x5CE622F2u, 0x5F185D71u, 0x66E388A9u, 0x74C5F707u, 0x775CE3F9u,
    0x83221C86u, 0x8CF72C19u, 0x8D11CB12u, 0x8D9117FAu, 0x91618EBCu, 0x924BC6B3u,
    0x94C5155Bu, 0x9BA13CA1u, 0xA1264D8Au, 0xA93C61DCu, 0xA99B8B31u, 0xA9D67D49u,
    0xA9F11D6Eu, 0xAACA0A8Cu, 0xAF5B4BE9u, 0xB21AC5FAu, 0xBB4B161Du, 0xC0882458u,
    0xC0C5BDEBu, 0xC295C0D3u, 0xCF7532DBu, 0xD308DEF5u, 0xD3C626B9u, 0xD9CCB68Cu,
    0xDCAF3FCFu, 0xDE1E8062u, 0xDE3B39FBu, 0xE4ADDB98u, 0xE5B40529u, 0xE8861351u,
    0xEAD36C8Du, 0xEB13B7C3u, 0xEE274D68u, 0xF03BD54Du, 0xF3695763u, 0xFC94AE1Du};

// DX11 agent outline shaders (close, distant, agent selection and live wallpaper variants of body and face); NPC
// outlines use other shaders.
constexpr std::array CHARACTER_OUTLINE_SHADERS_DX11 = {
    0x32C60B5Bu, 0x342F5AB4u, 0x40DC0464u, 0x4DC51AEFu, 0x8C9B0A1Cu, 0xB2D56FEEu, 0xC718060Au, 0xD21F0668u};

constexpr auto SkipOutlineDrawDx11 =
    []<typename Context>(Context& context) -> renodx::utils::command_action::CallbackResult<Context> {
  return {.bypass = IsEnabled(remove_character_outlines)};
};

bool OnCharacterFadeReplace(reshade::api::command_list* cmd_list) {
  return IsEnabled(remove_character_fade);
}

// ReShade reports every D3D12 ExecuteIndirect as an unknown command, and RenoDX treats it as a dispatch while a
// compute pipeline from an earlier dispatch is still tracked as bound. Agents are drawn with ExecuteIndirect
// right after their skinning dispatches, so RenoDX never matches their pixel shaders: skip outlines and bind the
// fade replacements here.
using IndirectCommandContext = renodx::utils::command_action::CommandContext<renodx::utils::command_action::IndirectArguments>;

constexpr auto OnIndirectCommand =
    [](IndirectCommandContext& context) -> renodx::utils::command_action::CallbackResult<IndirectCommandContext> {
  bool fade_removed = false;
  bool outlines_removed = false;
  {
    const std::shared_lock lock(renodx::utils::mutex::global_mutex);
    fade_removed = remove_character_fade != 0.f;
    outlines_removed = remove_character_outlines != 0.f;
  }
  if (!fade_removed && !outlines_removed) return {};
  if (context.arguments.command != reshade::api::indirect_command::unknown) return {};
  auto* cmd_list = context.cmd_list;
  renodx::utils::state::PipelineBind compute_bind = {};
  renodx::utils::state::PipelineBind pixel_bind = {};
  renodx::utils::state::GetBoundShaderPipeline(cmd_list, reshade::api::pipeline_stage::compute_shader, nullptr, &compute_bind);
  const auto pipeline = renodx::utils::state::GetBoundShaderPipeline(
      cmd_list, reshade::api::pipeline_stage::pixel_shader, nullptr, &pixel_bind);
  // One pipeline slot per D3D12 command list: a draw only if the graphics pipeline was bound last.
  if (pipeline.handle == 0u || pixel_bind.sequence < compute_bind.sequence) return {};
  const uint32_t pixel_shader = renodx::utils::state::GetCurrentShaderHash(cmd_list, reshade::api::pipeline_stage::pixel_shader);
  if (outlines_removed && std::ranges::find(CHARACTER_OUTLINE_SHADERS, pixel_shader) != CHARACTER_OUTLINE_SHADERS.end()) {
    return {.bypass = true};
  }
  // Without a tracked compute pipeline RenoDX classifies the draw itself and binds the replacement.
  if (!fade_removed || !context.arguments.unknown_command_is_dispatch) return {};
  if (std::ranges::find(CHARACTER_FADE_SHADERS, pixel_shader) == CHARACTER_FADE_SHADERS.end()) return {};
  renodx::utils::shader::WithReplacementPipeline(pipeline, [&](reshade::api::pipeline replacement, reshade::api::pipeline_stage stages) {
    if (replacement.handle != 0u) {
      cmd_list->bind_pipeline(stages, replacement);
    }
  });
  return {};
};

renodx::mods::shader::CustomShaders custom_shaders = {
    {0x4990EB8E, {
                     .crc32 = 0x4990EB8E,
                     .code = __0x4990EB8E,
                     .on_replace = &OnUpscalerCopyReplace,
                     .on_inject = &OnUpscalerCopyInject,
                     .on_drawn = &RebindGamePipeline,
                 }},
    {0xAA3651BE, {
                     .crc32 = 0xAA3651BE,
                     .code = __0xAA3651BE,
                     .on_replace = &OnFrameGenerationCopyReplace,
                     .on_inject = &OnUpscalerCopyInject,
                     .on_drawn = &RebindGamePipeline,
                 }},
    {0x3798DA02, {
                     .crc32 = 0x3798DA02,
                     .code = __0x3798DA02,
                     .on_replace = &OnUpscalerWriterReplace,
                     .on_inject = [](reshade::api::command_list*) { return false; },
                     .on_drawn = &RebindGamePipeline,
                 }},
    {0xF1F5DD47, {
                     .crc32 = 0xF1F5DD47,
                     .code = __0xF1F5DD47,
                     .on_replace = &OnPhotoCaptureReplace,
                     .on_inject = &OnUpscalerCopyInject,
                     .on_drawn = &RebindGamePipeline,
                 }},
    {0xCF733AF0, {
                     .crc32 = 0xCF733AF0,
                     .code = __0xCF733AF0,
                     .on_replace = &OnPhotoCaptureReplace,
                     .on_drawn = &RebindGamePipeline,
                 }},
    {0x75D37B40, {
                     .crc32 = 0x75D37B40,
                     .code = __0x75D37B40,
                     .on_inject = [](reshade::api::command_list*) { return false; },
                 }},
    {0x854C15A7, {
                     .crc32 = 0x854C15A7,
                     .code = __0x854C15A7,
                     .on_draw = &OnDlssUiCompositionDraw,
                 }},
    {0x20133A8B, {
                     .crc32 = 0x20133A8B,
                     .code = __0x20133A8B,
                     .on_draw = &OnDx11FinalBlitDraw,
                     .on_drawn = &OnDx11FinalBlitDrawn,
                 }},
    // The game's FSR FG UI composition. Its layout already has root constants, so RenoDX adds no injection slot, and a
    // requested injection would skip the replacement.
    {0xBA779BCF, {
                     .crc32 = 0xBA779BCF,
                     .code = __0xBA779BCF,
                     .on_inject = [](reshade::api::command_list*) { return false; },
                 }},
    CustomShaderEntryCallback(0x72D50EDB, &OnBlackBarsReplace),
    CustomShaderEntryCallback(0x7AA70E89, &OnBlackBarsReplace),
    __ALL_CUSTOM_SHADERS,
};

renodx::utils::settings::Settings settings = {
    new renodx::utils::settings::Setting{
        .key = "SettingsMode",
        .binding = &current_settings_mode,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 0.f,
        .can_reset = false,
        .label = "Settings Mode",
        .labels = {"Simple", "Advanced"},
        .is_global = true,
    },
    new renodx::utils::settings::Setting{
        .key = "ToneMapPeakNits",
        .binding = &shader_injection.peak_white_nits,
        .default_value = 1000.f,
        .label = "Peak Brightness",
        .section = "Tone Mapping",
        .tooltip = "Sets the value of peak white in nits",
        .min = 80.f,
        .max = 4000.f,
    },
    new renodx::utils::settings::Setting{
        .key = "ToneMapGameNits",
        .binding = &shader_injection.diffuse_white_nits,
        .default_value = 203.f,
        .label = "Game Brightness",
        .section = "Tone Mapping",
        .tooltip = "Sets the value of 100% white in nits",
        .min = 80.f,
        .max = 500.f,
    },
    new renodx::utils::settings::Setting{
        .key = "ToneMapUINits",
        .binding = &shader_injection.graphics_white_nits,
        .default_value = 203.f,
        .label = "UI Brightness",
        .section = "Tone Mapping",
        .tooltip = "Sets the brightness of UI and HUD elements in nits",
        .min = 80.f,
        .max = 500.f,
    },
    new renodx::utils::settings::Setting{
        .key = "GammaCorrection",
        .binding = &shader_injection.gamma_correction,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 1.f,
        .label = "SDR EOTF Emulation",
        .section = "Tone Mapping",
        .tooltip = "Emulates a display EOTF.",
        .labels = {"Off", "2.2", "BT.1886"},
        .is_visible = []() { return current_settings_mode >= 1; },
    },
    new renodx::utils::settings::Setting{
        .key = "ToneMapType",
        .binding = &shader_injection.tone_map_type,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 1.f,
        .can_reset = true,
        .label = "Tone Mapper",
        .section = "Tone Mapping",
        .tooltip = "Sets the tone mapper type",
        .labels = {"Vanilla", "RenoDRT", "PsychoV-17"},
        .parse = [](float value) {
            if (value == 1.f) return RENODX_TONE_MAP_TYPE_RENODRT;
            if (value == 2.f) return RENODX_TONE_MAP_TYPE_PSYCHOV17;
            return RENODX_TONE_MAP_TYPE_VANILLA; },
    },
    new renodx::utils::settings::Setting{
        .key = "ToneMapHueProcessor",
        .binding = &shader_injection.tone_map_hue_processor,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 0.f,
        .label = "Hue Processor",
        .section = "Grading",
        .tooltip = "Selects hue processor",
        .labels = {"OKLab", "ICtCp", "darkTable UCS"},
        .is_enabled = &IsRenoDRTEnabled,
    },
    new renodx::utils::settings::Setting{
        .key = "ToneMapWhiteClip",
        .binding = &shader_injection.tone_map_white_clip,
        .default_value = 100.f,
        .label = "White Clip",
        .section = "Grading",
        .min = 0.f,
        .max = 100.f,
        .is_enabled = &IsRenoDRTEnabled,
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeExposure",
        .binding = &shader_injection.tone_map_exposure,
        .default_value = 1.f,
        .label = "Exposure",
        .section = "Grading",
        .max = 2.f,
        .format = "%.2f",
        .is_enabled = &IsCustomToneMapperEnabled,
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeHighlights",
        .binding = &shader_injection.tone_map_highlights,
        .default_value = 50.f,
        .label = "Highlights",
        .section = "Grading",
        .max = 100.f,
        .is_enabled = &IsCustomToneMapperEnabled,
        .parse = [](float value) { return value * 0.02f; },
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeShadows",
        .binding = &shader_injection.tone_map_shadows,
        .default_value = 50.f,
        .label = "Shadows",
        .section = "Grading",
        .max = 100.f,
        .is_enabled = &IsCustomToneMapperEnabled,
        .parse = [](float value) { return value * 0.02f; },
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeContrast",
        .binding = &shader_injection.tone_map_contrast,
        .default_value = 50.f,
        .label = "Contrast",
        .section = "Grading",
        .max = 100.f,
        .is_enabled = &IsCustomToneMapperEnabled,
        .parse = [](float value) { return value * 0.02f; },
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeSaturation",
        .binding = &shader_injection.tone_map_saturation,
        .default_value = 50.f,
        .label = "Saturation",
        .section = "Grading",
        .max = 100.f,
        .is_enabled = &IsCustomToneMapperEnabled,
        .parse = [](float value) { return value * 0.02f; },
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeConeResponse",
        .binding = &shader_injection.custom_cone_response,
        .default_value = 50.f,
        .label = "Cone Response",
        .section = "Grading",
        .tooltip = "Scales PsychoV cone response.",
        .max = 100.f,
        .is_enabled = &IsPsychoV17Enabled,
        .parse = [](float value) { return value * 0.02f; },
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeHighlightSaturation",
        .binding = &shader_injection.tone_map_highlight_saturation,
        .default_value = 50.f,
        .label = "Highlight Saturation",
        .section = "Grading",
        .tooltip = "Adds or removes highlight color.",
        .max = 100.f,
        .is_enabled = &IsRenoDRTEnabled,
        .parse = [](float value) { return value * 0.02f; },
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeBlowout",
        .binding = &shader_injection.tone_map_blowout,
        .default_value = 0.f,
        .label = "Blowout",
        .section = "Grading",
        .tooltip = "Controls highlight desaturation due to overexposure.",
        .max = 100.f,
        .is_enabled = &IsCustomToneMapperEnabled,
        .parse = [](float value) { return value * 0.01f; },
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeFlare",
        .binding = &shader_injection.tone_map_flare,
        .default_value = 0.f,
        .label = "Flare",
        .section = "Grading",
        .tooltip = "Flare/Glare Compensation",
        .max = 100.f,
        .is_enabled = &IsRenoDRTEnabled,
        .parse = [](float value) { return value * 0.02f; },
    },
    new renodx::utils::settings::Setting{
        .key = "SwapChainCustomColorSpace",
        .binding = &shader_injection.swap_chain_custom_color_space,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 0.f,
        .label = "Custom Color Space",
        .section = "Color Grading",
        .tooltip = "Selects output color space"
                   "\nUS Modern for BT.709 D65."
                   "\nJPN Modern for BT.709 D93."
                   "\nUS CRT for BT.601 (NTSC-U)."
                   "\nJPN CRT for BT.601 ARIB-TR-B9 D93 (NTSC-J)."
                   "\nDefault: US Modern",
        .labels = {
            "US Modern",
            "JPN Modern",
            "US CRT",
            "JPN CRT",
        },
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeLUTStrength",
        .binding = &shader_injection.color_grade_lut_strength,
        .default_value = 100.f,
        .label = "LUT Strength",
        .section = "LUT Grading",
        .max = 100.f,
        .parse = [](float value) { return value * 0.01f; },
    },
    new renodx::utils::settings::Setting{
        .key = "ColorGradeLUTScaling",
        .binding = &shader_injection.color_grade_lut_scaling,
        .default_value = 100.f,
        .label = "LUT Scaling",
        .section = "LUT Grading",
        .max = 100.f,
        .parse = [](float value) { return value * 0.01f; },
    },
    new renodx::utils::settings::Setting{
        .key = "FxBloomIntensity",
        .binding = &shader_injection.custom_bloom,
        .default_value = 50.f,
        .label = "Bloom Intensity",
        .section = "Effects",
        .tooltip = "Adjusts bloom intensity by clamping bloom shader output."
                   "\n0% = Off"
                   "\n100% = Unclamped",
        .max = 100.f,
        .parse = [](float value) { return value * 0.01f; },
    },
    new renodx::utils::settings::Setting{
        .key = "FxVignetteStrength",
        .binding = &shader_injection.custom_vignette,
        .default_value = 50.f,
        .label = "Vignette Strength",
        .section = "Effects",
        .tooltip = "Adjusts vignette strength."
                   "\n50 = Vanilla",
        .min = 0.f,
        .max = 100.f,
        .parse = [](float value) { return value * 0.01f; },
    },
    new renodx::utils::settings::Setting{
        .key = "FxChromaticAberration",
        .binding = &shader_injection.custom_chromatic_aberration,
        .default_value = 100.f,
        .label = "Chromatic Aberration",
        .section = "Effects",
        .tooltip = "Adjusts chromatic aberration strength."
                   "\n0 = Off"
                   "\n100 = Vanilla",
        .max = 100.f,
        .parse = [](float value) { return value * 0.01f; },
    },
    new renodx::utils::settings::Setting{
        .key = "FxRCASAmount",
        .binding = &shader_injection.custom_rcas,
        .default_value = 0.f,
        .label = "RCAS Sharpening Amount",
        .section = "Effects",
        .tooltip = "Adjusts RCAS sharpening strength."
                   "\n0 = Disabled",
        .max = 100.f,
        .parse = [](float value) { return value == 0 ? 0.f : exp2(-(1.f - (value * 0.01f))); },
    },
    new renodx::utils::settings::Setting{
        .key = "FxFilmGrainAmount",
        .binding = &shader_injection.custom_film_grain,
        .default_value = 0.f,
        .label = "Film Grain",
        .section = "Effects",
        .tooltip = "Adjusts perceptual film grain strength."
                   "\n0 = Disabled",
        .max = 100.f,
        .parse = [](float value) { return value * 0.02f; },
    },
    new renodx::utils::settings::Setting{
        .key = "VideoAutoHDR",
        .binding = &shader_injection.tone_map_hdr_video,
        .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
        .default_value = 1.f,
        .label = "Video AutoHDR",
        .section = "Effects",
        .tooltip = "Upgrades SDR videos to HDR using inverse tonemapping.",
    },
    new renodx::utils::settings::Setting{
        .key = "ToneMapVideoNits",
        .binding = &shader_injection.tone_map_video_nits,
        .default_value = 400.f,
        .label = "Video Peak Brightness",
        .section = "Effects",
        .tooltip = "Sets the peak brightness for video content in nits."
                   "\nNot recommended to exceed 600 nits.",
        .min = 80.f,
        .max = 1000.f,
    },
    hide_ui_setting,
    new renodx::utils::settings::Setting{
        .key = "HideUIHotkey",
        .value_type = renodx::utils::settings::SettingValueType::CUSTOM,
        .can_reset = false,
        .label = "Hide UI Hotkey",
        .section = "Effects",
        .tooltip = "Toggles Hide UI while the game has focus.\n"
                   "Click the button, then press a key. Escape cancels, Backspace or Delete removes the hotkey.",
        .on_draw = []() {
          const int hotkey = hide_ui_hotkey.load();
          char button_text[64] = "None";
          if (hide_ui_hotkey_capture.load() != HOTKEY_CAPTURE_NONE) {
            std::snprintf(button_text, sizeof(button_text), "Press a key...");
          } else if (hotkey != 0) {
            // MAPVK_VK_TO_VSC_EX adds the 0xE0 prefix of extended keys (arrows, Insert, right Ctrl, ...).
            const UINT scan_code = MapVirtualKeyA(hotkey, MAPVK_VK_TO_VSC_EX);
            const UINT extended_key_flag = (((scan_code & 0xFF00u) != 0u) ? (1u << 24) : 0u);
            const auto key_name_lparam = static_cast<LONG>(((scan_code & 0xFFu) << 16) | extended_key_flag);
            if (GetKeyNameTextA(key_name_lparam, button_text, sizeof(button_text)) == 0) {
              std::snprintf(button_text, sizeof(button_text), "Key 0x%02X", hotkey);
            }
          }
          // One group, so the setting's tooltip (added after on_draw) covers the button and not only the label.
          ImGui::BeginGroup();
          if (ImGui::Button(button_text, ImVec2(ImGui::CalcItemWidth(), 0.f))) {
            hide_ui_hotkey_capture.store(HOTKEY_CAPTURE_STARTED);
          }
          ImGui::SameLine(0.f, ImGui::GetStyle().ItemInnerSpacing.x);
          ImGui::TextUnformatted("Hide UI Hotkey");
          ImGui::EndGroup();
          return false;
        },
        .is_global = true,
    },
    new renodx::utils::settings::Setting{
        .key = "RemoveCharacterFade",
        .binding = &remove_character_fade,
        .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
        .default_value = 0.f,
        .label = "Remove Character Fade",
        .section = "Effects",
        .tooltip = "Keeps characters solid when the camera gets close.",
    },
    new renodx::utils::settings::Setting{
        .key = "RemoveCharacterOutlines",
        .binding = &remove_character_outlines,
        .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
        .default_value = 0.f,
        .label = "Remove Character Outlines",
        .section = "Effects",
        .tooltip = "Removes the outlines of playable characters, also in menus.",
    },
    new renodx::utils::settings::Setting{
        .key = "RemoveBlackBars",
        .binding = &remove_black_bars,
        .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
        .default_value = 0.f,
        .label = "Remove Black Bars",
        .section = "Display Output",
        .tooltip = "Removes the black bars on the sides of screens wider than 16:9.",
    },
    new renodx::utils::settings::Setting{
        .key = "SwapchainClampColorSpace",
        .binding = &shader_injection.swap_chain_clamp_color_space,
        .value_type = renodx::utils::settings::SettingValueType::INTEGER,
        .default_value = 2.f,
        .label = "Clamp Color Space",
        .section = "Display Output",
        .labels = {"None", "BT709", "BT2020", "AP1"},
        .is_enabled = []() { return shader_injection.tone_map_type >= 1; },
        .parse = [](float value) { return value - 1.f; },
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::BUTTON,
        .label = "Enable DLSS HDR / Frame Generation (Restart Required)",
        .section = "Display Output",
        .tooltip = "Adds this addon to ReShade's [ADDON] LoadFromDllMain.\n"
                   "Without it, DLSS output is limited to SDR range and frame generation may render black.",
        .tint = 0xFFB84D,
        .is_enabled = []() { return !early_load_entry_added; },
        .on_change = AddLoadFromDllMainEntry,
        .is_visible = []() { return !has_early_load_entry; },
    },
    new renodx::utils::settings::Setting{
        .key = "AntiLag2",
        .binding = &zzz::anti_lag::enabled_setting,
        .value_type = renodx::utils::settings::SettingValueType::BOOLEAN,
        .default_value = 1.f,
        .label = "AMD Anti-Lag 2",
        .section = "Display Output",
        .tooltip = "Reduces input latency, also with FSR frame generation.\n"
                   "Turn off if another tool, such as fakenvapi, already provides Anti-Lag 2.",
        .is_global = true,
        .is_visible = []() {
          const std::shared_lock lock(zzz::anti_lag::state.mutex);
          return zzz::anti_lag::state.context.api != nullptr;
        },
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::BUTTON,
        .label = "Reset All",
        .section = "Presets",
        .group = "button-line-1",
        .on_change = []() {
          for (auto setting : settings) {
            if (setting->key.empty()) continue;
            if (!setting->can_reset) continue;
            renodx::utils::settings::UpdateSetting(setting->key, setting->default_value);
          }
          ResetHideUi();
        },
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::BUTTON,
        .label = "HDR Look",
        .section = "Presets",
        .group = "button-line-1",
        .on_change = OnPresetHdrLook,
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::TEXT,
        .label = "Thanks to ShortFuse for creating the RenoDX framework,"
                 "\nMaple for the original game mod, and Spiwar for previously maintaining it."
                 "\nCurrently maintained by Nick.",
        .section = "About",
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::TEXT,
        .label = "Note: Changes to the LUT Grading section may require a scene change to apply!",
        .section = "About",
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::BUTTON,
        .label = "HDR Den Discord",
        .section = "About",
        .group = "button-line-1",
        .tint = 0x5865F2,
        .on_change = []() {
          static const std::string obfuscated_link = std::string("start https://discord.gg/XUhv") + std::string("tR54yc");
          system(obfuscated_link.c_str());
        },
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::BUTTON,
        .label = "GitHub",
        .section = "About",
        .group = "button-line-1",
        .on_change = []() {
          ShellExecute(0, "open", "https://github.com/clshortfuse/renodx", 0, 0, SW_SHOW);
        },
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::BUTTON,
        .label = "Nick's Ko-fi",
        .section = "About",
        .group = "button-line-2",
        .on_change = []() {
          ShellExecute(0, "open", "https://ko-fi.com/vietnick", 0, 0, SW_SHOW);
        },
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::BUTTON,
        .label = "Nick's Steam Wishlist",
        .section = "About",
        .group = "button-line-2",
        .on_change = []() {
          ShellExecute(0, "open", "https://store.steampowered.com/wishlist/id/skyline330/?sort=discount", 0, 0, SW_SHOW);
        },
    },
    new renodx::utils::settings::Setting{
        .value_type = renodx::utils::settings::SettingValueType::TEXT,
        .label = "This build was compiled on " + build_date + " at " + build_time + ".",
        .section = "About",
    },
};

void OnPresetOff() {
  renodx::utils::settings::UpdateSettings({
      {"ToneMapType", 0.f},
      {"ToneMapPeakNits", 203.f},
      {"ToneMapGameNits", 203.f},
      {"ToneMapUINits", 203.f},
      {"GammaCorrection", 0.f},
      {"ToneMapHueProcessor", 0.f},
      {"ToneMapWhiteClip", 1.f},
      {"ColorGradeExposure", 1.f},
      {"ColorGradeHighlights", 50.f},
      {"ColorGradeShadows", 50.f},
      {"ColorGradeContrast", 50.f},
      {"ColorGradeSaturation", 50.f},
      {"ColorGradeConeResponse", 50.f},
      {"ColorGradeHighlightSaturation", 50.f},
      {"ColorGradeBlowout", 0.f},
      {"ColorGradeFlare", 0.f},
      {"FxVignetteStrength", 50.f},
      {"FxChromaticAberration", 100.f},
      {"FxBloomIntensity", 50.f},
      {"FxRCASAmount", 0.f},
      {"FxFilmGrainAmount", 0.f},
      {"RemoveBlackBars", 0.f},
      {"RemoveCharacterFade", 0.f},
      {"RemoveCharacterOutlines", 0.f},
  });
  ResetHideUi();
}

void OnPresetHdrLook() {
  renodx::utils::settings::ResetSettings();
  ResetHideUi();
  renodx::utils::settings::UpdateSettings({
      {"ToneMapWhiteClip", 20.f},
      {"ColorGradeHighlights", 50.f},
      {"ColorGradeShadows", 50.f},
      {"ColorGradeContrast", 60.f},
      {"ColorGradeSaturation", 60.f},
      {"ColorGradeBlowout", 25.f},
      {"FxVignetteStrength", 50.f},
      {"FxChromaticAberration", 100.f},
      {"FxBloomIntensity", 25.f},
      {"FxFilmGrainAmount", 25.f},
  });
}

void OnInitDevice(reshade::api::device* device) {
  if (device->get_api() == reshade::api::device_api::d3d12) {
    // Only use resource cloning on D3D12 where it is required.
    renodx::mods::swapchain::resource_upgrade_infos[0].use_resource_view_cloning = true;
  }
}

void OnDestroySwapchain(reshade::api::swapchain* swapchain, bool resize) {
  DestroyUiLayers(swapchain->get_device());
  DestroyDx11SceneCopy(swapchain->get_device());
}

void OnDestroyResource(reshade::api::device* device, reshade::api::resource resource) {
  // Load first on purpose: a compare-exchange per destroyed resource would contend with the render thread's reads.
  uint64_t expected = upscaler_input.load(std::memory_order_relaxed);
  if (expected != 0u && expected == resource.handle) {
    upscaler_input.compare_exchange_strong(expected, 0u, std::memory_order_relaxed);
  }
}

void OnDestroyDevice(reshade::api::device* device) {
  upscaler_input.store(0u, std::memory_order_relaxed);
  last_uberpost_draws.clear();
  last_upscaler_copies.clear();
  DestroyUiLayers(device);
  DestroyDx11SceneCopy(device);
}

bool fired_on_init_swapchain = false;

void OnInitSwapchain(reshade::api::swapchain* swapchain, bool resize) {
  if (renodx::mods::swapchain::use_resource_cloning_dx12_only && swapchain->get_device()->get_api() == reshade::api::device_api::d3d11) {
    static std::atomic_flag warned;
    if (!warned.test_and_set()) {
      renodx::utils::log::w("D3D11 swapchain despite -use-d3d12 on the command line: HDR may be incomplete.");
    }
  }
  // ReShade's native swapchain is Streamline's proxy when the Streamline v2 hooks are active.
  if (has_early_load_entry) {
    GuardStreamlineUnwrap(swapchain->get_device()->get_native(), 0);
    GuardStreamlineUnwrap(swapchain->get_native(), 2);
  }

  // The UI shader needs the back buffer size to tell the pillarbox area from the 16:9 UI area.
  const auto back_buffer_desc = swapchain->get_device()->get_resource_desc(swapchain->get_current_back_buffer());
  {
    const std::unique_lock lock(renodx::utils::mutex::global_mutex);
    shader_injection.custom_screen_width = static_cast<float>(back_buffer_desc.texture.width);
    shader_injection.custom_screen_height = static_cast<float>(back_buffer_desc.texture.height);
  }

  if (fired_on_init_swapchain) return;
  fired_on_init_swapchain = true;

  auto peak = renodx::utils::swapchain::GetPeakNits(swapchain);
  if (!peak.has_value()) {
    peak = 1000.f;
  }
  settings[1]->default_value = peak.value();
}

}  // namespace

extern "C" __declspec(dllexport) constexpr const char* NAME = "RenoDX";
extern "C" __declspec(dllexport) constexpr const char* DESCRIPTION = "RenoDX for Zenless Zone Zero";

BOOL APIENTRY DllMain(HMODULE h_module, DWORD fdw_reason, LPVOID lpv_reserved) {
  switch (fdw_reason) {
    case DLL_PROCESS_ATTACH: {
      if (!reshade::register_addon(h_module)) return FALSE;

      addon_module = h_module;
      has_early_load_entry = HasLoadFromDllMainEntry(ReadLoadFromDllMain());
      optiscaler_loaded = IsOptiScalerLoaded();
      if (optiscaler_loaded) {
        renodx::utils::log::i("OptiScaler detected: keeping its frame generation in HDR.");
      }
      if (!has_early_load_entry) {
        reshade::log::message(reshade::log::level::warning,
                             "Not listed in [ADDON] LoadFromDllMain: DLSS HDR/frame generation support disabled.");
      }

      // Check if we're a raytracing pipeline using NvAPI SER, it follows this layout:
      // [0] | TBL | 1885845696336 | TUAV, array_size: 1, binding: 0, count: 1, register: 0, space: 2, visibility: all
      renodx::mods::shader::on_create_pipeline_layout = [](auto, std::span<reshade::api::pipeline_layout_param> params) {
        if (params.size() != 1) {
          return true;
        }

        bool has_tbl = std::ranges::any_of(params, [](auto param) {
          return (param.type == reshade::api::pipeline_layout_param_type::descriptor_table);
        });

        return !has_tbl || params[0].descriptor_table.ranges->type != reshade::api::descriptor_type::texture_unordered_access_view
               || params[0].descriptor_table.ranges->dx_register_index != 0
               || params[0].descriptor_table.ranges->dx_register_space != 2;
      };

      // The same list decides the ExecuteIndirect workaround (OnIndirectCommand), so it isn't repeated in custom_shaders.
      for (const uint32_t hash : CHARACTER_FADE_SHADERS) {
        if (auto found = custom_shaders.find(hash); found != custom_shaders.end()) {
          auto& [shader_hash, shader] = *found;
          shader.on_replace = &OnCharacterFadeReplace;
        }
      }
      for (const uint32_t hash : VREFFECT_SHADERS) {
        if (auto found = custom_shaders.find(hash); found != custom_shaders.end()) {
          auto& [shader_hash, shader] = *found;
          shader.on_inject = &OnVreffectInject;
        }
      }
      // Attach the per-draw AP1 upscaler injection check to all remaining shaders (covers all 64 D3D12 uberposts
      // without duplicating their hash list; OnUberpostInject filters by VS 0x255B5295 and the upscaler input target).
      for (auto& [shader_hash, shader] : custom_shaders) {
        if (shader.on_inject == nullptr) {
          shader.on_inject = &OnUberpostInject;
        }
      }
      for (const uint32_t hash : CHARACTER_OUTLINE_SHADERS_DX11) {
        renodx::utils::command_action::Register(
            SkipOutlineDrawDx11,
            {
                .shader_hash = hash,
                .command_types = renodx::utils::command_action::COMMAND_TYPE_DIRECT_DRAW
                                 | renodx::utils::command_action::COMMAND_TYPE_INDIRECT,
            });
      }
      renodx::utils::command_action::Register(
          OnIndirectCommand,
          {.shader_hash = 0u, .command_types = renodx::utils::command_action::COMMAND_TYPE_INDIRECT});
      renodx::utils::command_action::Register(
          CopySceneAfterUberpostDx11,
          {
              .shader_hash = 0xA249127B,
              .command_types = renodx::utils::command_action::COMMAND_TYPE_DIRECT_DRAW,
          });
      renodx::utils::command_action::Register(
          RecordUberpostDraw,
          {
              .shader_hash = 0x255B5295,
              .command_types = renodx::utils::command_action::COMMAND_TYPE_DIRECT_DRAW,
          });
      renodx::utils::command_action::Register(
          PrepareUiLayerAtUberpost,
          {
              .shader_hash = 0x255B5295,
              .command_types = renodx::utils::command_action::COMMAND_TYPE_DIRECT_DRAW,
          });
      renodx::utils::command_action::Register(
          PrepareUiLayerAtUpscalerCopy,
          {
              .shader_hash = 0x4990EB8E,
              .command_types = renodx::utils::command_action::COMMAND_TYPE_DIRECT_DRAW,
          });

      renodx::mods::shader::expected_constant_buffer_index = 13;
      renodx::mods::shader::expected_constant_buffer_space = 50;
      renodx::mods::shader::force_pipeline_cloning = true;
      renodx::mods::swapchain::expected_constant_buffer_index = 13;
      renodx::mods::swapchain::expected_constant_buffer_space = 50;
      renodx::mods::swapchain::use_resource_cloning = true;
      // Unity takes the graphics API from the command line (HoYoPlay passes -use-d3d12). Without the DX11 cloning events,
      // ReShade skips its locked GPU address lookup on every CreateConstantBufferView.
      {
        const std::wstring_view command_line = GetCommandLineW();
        renodx::mods::swapchain::use_resource_cloning_dx12_only =
            (command_line.find(L"-use-d3d12") != std::wstring_view::npos || command_line.find(L"-force-d3d12") != std::wstring_view::npos)
            && command_line.find(L"-use-d3d11") == std::wstring_view::npos
            && command_line.find(L"-force-d3d11") == std::wstring_view::npos
            && command_line.find(L"-force-vulkan") == std::wstring_view::npos;
      }

      renodx::mods::swapchain::swap_chain_proxy_shaders = {
          {
              reshade::api::device_api::d3d11,
              {
                  .vertex_shader = __swap_chain_proxy_vertex_shader_dx11,
                  .pixel_shader = __swap_chain_proxy_pixel_shader_dx11,
              },
          },
          {
              reshade::api::device_api::d3d12,
              {
                  .vertex_shader = __swap_chain_proxy_vertex_shader_dx12,
                  .pixel_shader = __swap_chain_proxy_pixel_shader_dx12,
              },
          },
      };
      /*
      //  RG11B10_float (UAV stuff)
      renodx::mods::swapchain::resource_upgrade_infos.push_back({
          .old_format = reshade::api::format::r11g11b10_float,
          .new_format = reshade::api::format::r16g16b16a16_float,
          // .ignore_size = true,
          .use_resource_view_cloning = true,
          .usage_include = reshade::api::resource_usage::render_target | reshade::api::resource_usage::unordered_access,
      });
      */
      //  R8G8B8A8_typeless resources - Main game
      renodx::mods::swapchain::resource_upgrade_infos.push_back({
          .old_format = reshade::api::format::r8g8b8a8_typeless,
          .new_format = reshade::api::format::r16g16b16a16_float,
          .ignore_size = true,
          .use_resource_view_cloning = true,
          // .aspect_ratio = renodx::mods::swapchain::SwapChainUpgradeTarget::BACK_BUFFER,
          // .aspect_ratio_tolerance = 0.02f,
      });
      /*
      //  R8G8B8A8_unorm resources - VR Training lut
      renodx::mods::swapchain::resource_upgrade_infos.push_back({
          .old_format = reshade::api::format::r8g8b8a8_unorm,
          .new_format = reshade::api::format::r16g16b16a16_typeless,
          .use_resource_view_cloning = true,
          .dimensions = {.height = 64},
          .usage_include = reshade::api::resource_usage::render_target,
      });
      */
      /*
      //  R10G10B10A2_UNORM
      renodx::mods::swapchain::resource_upgrade_infos.push_back({
          .old_format = reshade::api::format::r10g10b10a2_unorm,
          .new_format = reshade::api::format::r16g16b16a16_float,
          // .aspect_ratio = renodx::mods::swapchain::SwapChainUpgradeTarget::BACK_BUFFER,
          // .aspect_ratio_tolerance = 0.02f,
          // .ignore_size = true,
      });
      */
      {
        auto* setting = new renodx::utils::settings::Setting{
            .key = "SwapChainEncoding",
            .binding = &shader_injection.swap_chain_encoding,
            .value_type = renodx::utils::settings::SettingValueType::INTEGER,
            .default_value = 4.f,
            .label = "Encoding",
            .section = "Display Output",
            .labels = {"None", "SRGB", "2.2", "2.4", "HDR10", "scRGB"},
            .is_enabled = []() { return shader_injection.tone_map_type >= 1; },
            .on_change_value = [](float previous, float current) {
              bool is_hdr10 = current == 4;
              shader_injection.swap_chain_encoding_color_space = (is_hdr10 ? 1.f : 0.f);
              // return void
            },
            .is_global = true,
        };
        setting->ReadFromConfig(renodx::utils::settings::global_name);
        bool is_hdr10 = setting->GetValue() == 4;
        renodx::mods::swapchain::SetUseHDR10(is_hdr10);
        renodx::mods::swapchain::use_resize_buffer = setting->GetValue() < 4;
        shader_injection.swap_chain_encoding_color_space = is_hdr10 ? 1.f : 0.f;
        settings.push_back(setting);
      }

      reshade::register_event<reshade::addon_event::init_device>(OnInitDevice);

      // Streamline v2: DLSS HDR mode and FP16 clone tags for DLSS and frame generation.
      renodx::utils::dlss_hook::nvngx_dlss_file_path = (renodx::utils::path::GetExecutableBasePath() / "nvngx_dlss.dll").string();
      renodx::utils::dlss_hook::streamline_interposer_file_path = (renodx::utils::path::GetExecutableBasePath() / "sl.interposer.dll").string();

      // peak nits
      reshade::register_event<reshade::addon_event::init_swapchain>(OnInitSwapchain);

      // Before mods::swapchain::Use below (copy_resource).
      zzz::ffx::Use(fdw_reason, h_module, &shader_injection, optiscaler_loaded);
      reshade::register_event<reshade::addon_event::reset_command_list>(ForgetUpscalerCommandListState);
      reshade::register_event<reshade::addon_event::destroy_command_list>(ForgetUpscalerCommandListState);
      reshade::register_event<reshade::addon_event::destroy_resource>(OnDestroyResource);
      // Before mods::swapchain::Use below: the UI layer composite must finish before the swapchain proxy samples the clone.
      reshade::register_event<reshade::addon_event::present>(OnPresent);
      reshade::register_event<reshade::addon_event::destroy_swapchain>(OnDestroySwapchain);
      reshade::register_event<reshade::addon_event::destroy_device>(OnDestroyDevice);
      reshade::register_event<reshade::addon_event::reshade_present>(OnReShadePresent);
      reshade::register_event<reshade::addon_event::reshade_open_overlay>(OnReShadeOpenOverlay);
      zzz::anti_lag::Use(fdw_reason, h_module, optiscaler_loaded);
      zzz::photomode::Use(fdw_reason);
      {
        int saved_hotkey = 0;
        // ReShade's key state covers virtual-key codes below 256.
        if (reshade::get_config_value(nullptr, renodx::utils::settings::global_name.c_str(), "HideUIHotkey", saved_hotkey)
            && saved_hotkey > 0 && saved_hotkey < 256) {
          hide_ui_hotkey.store(saved_hotkey);
        }
      }

      break;
    }
    case DLL_PROCESS_DETACH:
      reshade::unregister_addon(h_module);
      reshade::unregister_event<reshade::addon_event::init_device>(OnInitDevice);
      zzz::ffx::Use(fdw_reason, h_module, &shader_injection, optiscaler_loaded);
      reshade::unregister_event<reshade::addon_event::reset_command_list>(ForgetUpscalerCommandListState);
      reshade::unregister_event<reshade::addon_event::destroy_command_list>(ForgetUpscalerCommandListState);
      reshade::unregister_event<reshade::addon_event::destroy_resource>(OnDestroyResource);
      reshade::unregister_event<reshade::addon_event::present>(OnPresent);
      reshade::unregister_event<reshade::addon_event::destroy_swapchain>(OnDestroySwapchain);
      reshade::unregister_event<reshade::addon_event::destroy_device>(OnDestroyDevice);
      reshade::unregister_event<reshade::addon_event::reshade_present>(OnReShadePresent);
      reshade::unregister_event<reshade::addon_event::reshade_open_overlay>(OnReShadeOpenOverlay);
      zzz::anti_lag::Use(fdw_reason, h_module, optiscaler_loaded);
      zzz::photomode::Use(fdw_reason);
      renodx::utils::command_action::Unregister(OnIndirectCommand);
      renodx::utils::command_action::Unregister(SkipOutlineDrawDx11);
      renodx::utils::command_action::Unregister(CopySceneAfterUberpostDx11);
      renodx::utils::command_action::Unregister(RecordUberpostDraw);
      renodx::utils::command_action::Unregister(PrepareUiLayerAtUberpost);
      renodx::utils::command_action::Unregister(PrepareUiLayerAtUpscalerCopy);
      break;
  }

  renodx::utils::settings::Use(fdw_reason, &settings, &OnPresetOff, &ResetHideUi);
  renodx::mods::swapchain::Use(fdw_reason, &shader_injection);
  renodx::mods::shader::Use(fdw_reason, custom_shaders, &shader_injection);
  renodx::utils::random::Use(fdw_reason, {&shader_injection.custom_random});
  // Late Streamline hooks miss the game's setup and break rendering, so leave DLSS untouched instead.
  if (has_early_load_entry) {
    renodx::utils::dlss_hook::Use(fdw_reason);
    if (fdw_reason == DLL_PROCESS_ATTACH) {
      reshade::register_event<reshade::addon_event::init_device>(OnInitStreamlineDevice);
      reshade::register_event<reshade::addon_event::init_command_queue>(OnInitStreamlineCommandQueue);
    } else if (fdw_reason == DLL_PROCESS_DETACH) {
      reshade::unregister_event<reshade::addon_event::init_device>(OnInitStreamlineDevice);
      reshade::unregister_event<reshade::addon_event::init_command_queue>(OnInitStreamlineCommandQueue);
    }
  }

  return TRUE;
}
