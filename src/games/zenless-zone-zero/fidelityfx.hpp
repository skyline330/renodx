/*
 * Copyright (C) 2023 Carlos Lopez
 * SPDX-License-Identifier: MIT
 */

#pragma once

#include <algorithm>
#include <atomic>
#include <cstddef>
#include <cstdint>
#include <mutex>
#include <vector>

#include <d3d12.h>
#include <dxgi1_6.h>
#include <windows.h>

#include <include/reshade.hpp>

#include "../../utils/detour.hpp"
#include "../../utils/log.hpp"
#include "../../utils/mutex.hpp"
#include "../../utils/resource.hpp"
#include "../../utils/resource_upgrade.hpp"
#include "./common.hpp"
#include "./shared.h"

// FSR frame generation: FidelityFX creates its back buffer copies and interpolation outputs on the native device, so
// RenoDX never sees them and the game's output is clipped to their R10G10B10A2 format. Track them with FP16 clones,
// run frame generation on the clones as linear HDR and leave the HDR10 encode to the swapchain proxy.
namespace zzz::ffx {

// Set by Use.
static HMODULE addon_module = nullptr;
static ShaderInjectData* shader_injection = nullptr;

// Subset of the FidelityFX API 2.1 headers (AMD FidelityFX SDK v2.1.0, MIT License).
struct Header {
  uint64_t type;
  Header* next;
};

struct ResourceDescription {
  uint32_t type;
  uint32_t format;
  uint32_t width;   // or buffer size
  uint32_t height;  // or buffer stride
  uint32_t depth;   // or buffer alignment
  uint32_t mip_count;
  uint32_t flags;
  uint32_t usage;
};

struct Resource {
  void* resource;
  ResourceDescription description;
  uint32_t state;
};

struct Rect {
  int32_t left, top, width, height;
};

struct CreateContextFrameGeneration {
  Header header;
  uint32_t flags;
  uint32_t display_size[2];
  uint32_t max_render_size[2];
  uint32_t back_buffer_format;
};

// Common prefix of the Wrap, New and ForHwnd swapchain creation descs.
struct CreateContextSwapChain {
  Header header;
  IDXGISwapChain4** swapchain;
};

struct CallbackFrameGenerationPresent {
  Header header;
  void* device;
  void* command_list;
  Resource current_back_buffer;
  Resource current_ui;
  Resource output_swap_chain_buffer;
  bool is_generated_frame;
  uint64_t frame_id;
};

using PresentCallback = uint32_t (*)(CallbackFrameGenerationPresent*, void*);

struct ConfigureFrameGeneration {
  Header header;
  void* swapchain;
  PresentCallback present_callback;
  void* present_callback_user_context;
  void* frame_generation_callback;
  void* frame_generation_callback_user_context;
  bool frame_generation_enabled;
  bool allow_async_workloads;
  Resource hudless_color;
  uint32_t flags;
  bool only_present_generated;
  Rect generation_rect;
  uint64_t frame_id;
};

struct ConfigureSwapChainRegisterUiResource {
  Header header;
  Resource ui_resource;
  uint32_t flags;
};

struct DispatchFrameGeneration {
  Header header;
  void* command_list;
  Resource present_color;
  Resource outputs[4];
  uint32_t num_generated_frames;
  bool reset;
  uint32_t back_buffer_transfer_function;
  float min_max_luminance[2];
  Rect generation_rect;
  uint64_t frame_id;
};

struct DispatchFrameGenerationPrepareV2 {
  Header header;
  uint64_t frame_id;
  uint32_t flags;
  void* command_list;
  uint32_t render_size[2];
  float jitter_offset[2];
  float motion_vector_scale[2];
  float frame_time_delta;
  bool reset;
  float camera_near;
  float camera_far;
  float camera_fov_angle_vertical;
  float view_space_to_meters_factor;
  Resource depth;
  Resource motion_vectors;
  float camera_position[3];
  float camera_up[3];
  float camera_right[3];
  float camera_forward[3];
};

// Guards the copied layouts against an edit that drifts from the SDK headers (x64).
static_assert(sizeof(Resource) == 48 && offsetof(Resource, state) == 40);
static_assert(sizeof(CreateContextFrameGeneration) == 40 && offsetof(CreateContextFrameGeneration, back_buffer_format) == 36);
static_assert(sizeof(CallbackFrameGenerationPresent) == 192 && offsetof(CallbackFrameGenerationPresent, current_ui) == 80
              && offsetof(CallbackFrameGenerationPresent, frame_id) == 184);
static_assert(sizeof(ConfigureFrameGeneration) == 144 && offsetof(ConfigureFrameGeneration, hudless_color) == 64
              && offsetof(ConfigureFrameGeneration, frame_id) == 136);
static_assert(sizeof(ConfigureSwapChainRegisterUiResource) == 72 && offsetof(ConfigureSwapChainRegisterUiResource, flags) == 64);
static_assert(sizeof(DispatchFrameGeneration) == 312 && offsetof(DispatchFrameGeneration, back_buffer_transfer_function) == 272
              && offsetof(DispatchFrameGeneration, frame_id) == 304);
static_assert(sizeof(DispatchFrameGenerationPrepareV2) == 232
              && offsetof(DispatchFrameGenerationPrepareV2, motion_vector_scale) == 56
              && offsetof(DispatchFrameGenerationPrepareV2, depth) == 88);

constexpr uint64_t CREATE_CONTEXT_FRAMEGENERATION = 0x00020001;
constexpr uint64_t CONFIGURE_FRAMEGENERATION = 0x00020002;
constexpr uint64_t DISPATCH_FRAMEGENERATION = 0x00020003;
constexpr uint64_t DISPATCH_FRAMEGENERATION_PREPARE_V2 = 0x0002000C;
constexpr uint64_t CREATE_CONTEXT_SWAPCHAIN_WRAP_DX12 = 0x00030001;
constexpr uint64_t CONFIGURE_SWAPCHAIN_REGISTERUIRESOURCE_DX12 = 0x00030002;
constexpr uint64_t CREATE_CONTEXT_SWAPCHAIN_NEW_DX12 = 0x00030005;
constexpr uint64_t CREATE_CONTEXT_SWAPCHAIN_FOR_HWND_DX12 = 0x00030006;
constexpr uint32_t SURFACE_FORMAT_R16G16B16A16_FLOAT = 4;
constexpr uint32_t RESOURCE_STATE_PIXEL_COMPUTE_READ = (1u << 2) | (1u << 3);
constexpr uint32_t FRAMEGENERATION_ENABLE_HIGH_DYNAMIC_RANGE = 1u << 5;
constexpr uint32_t UI_COMPOSITION_ENABLE_INTERNAL_UI_DOUBLE_BUFFERING = 1u << 1;
constexpr uint32_t BACKBUFFER_TRANSFER_FUNCTION_SCRGB = 2;

using CreateContextFn = uint32_t (*)(void**, Header*, const void*);
using ConfigureFn = uint32_t (*)(void**, const Header*);
using DispatchFn = uint32_t (*)(void**, const Header*);

static CreateContextFn real_create_context = nullptr;
static ConfigureFn real_configure = nullptr;
static DispatchFn real_dispatch = nullptr;
static std::atomic<PresentCallback> game_present_callback = nullptr;
// The UI clone registered with FidelityFX until its UI copy (one per registration, at the next present) consumes it.
// Only RenoDX clones: the game never copies from those itself.
static std::atomic<void*> registered_ui = nullptr;

static renodx::utils::resource::ResourceUpgradeInfo clone_info = {
    .new_format = reshade::api::format::r16g16b16a16_float,
    .usage_set = static_cast<uint32_t>(
        reshade::api::resource_usage::shader_resource
        | reshade::api::resource_usage::render_target
        | reshade::api::resource_usage::unordered_access),
    .use_resource_view_cloning_and_upgrade = true,
};

// The swapchain below FidelityFX's frame generation swapchain, and the FidelityFX resources tracked for it.
static std::mutex mutex;
static reshade::api::swapchain* swapchain = nullptr;
static IDXGISwapChain4* frame_generation_swapchain = nullptr;
static std::vector<reshade::api::resource> tracked_resources;
// Fully transparent stand-in for the UI surface while Hide UI is on; released with the tracked resources.
static reshade::api::resource transparent_ui = {0u};
static thread_local bool creating_swapchain = false;

static void Track(void* native, reshade::api::resource_usage initial_state) {
  const reshade::api::resource resource = {reinterpret_cast<uint64_t>(native)};
  const std::scoped_lock lock(mutex);
  if (swapchain == nullptr || native == nullptr || std::ranges::find(tracked_resources, resource) != tracked_resources.end()) return;
  auto* device = swapchain->get_device();
  renodx::utils::resource::OnInitResource(device, device->get_resource_desc(resource), nullptr, initial_state, resource);
  renodx::utils::resource::UpdateResourceInfo(resource, [](renodx::utils::resource::ResourceInfo* info) {
    info->clone_target = &clone_info;
    info->clone_enabled = true;
    info->clone_can_deactivate = false;
  });
  tracked_resources.push_back(resource);
}

// The game renders into the back buffer copies right after GetBuffer, so track them before it gets them.
static void TrackBackBuffers() {
  DXGI_SWAP_CHAIN_DESC1 desc = {};
  if (frame_generation_swapchain == nullptr || FAILED(frame_generation_swapchain->GetDesc1(&desc))) return;
  for (UINT index = 0; index < desc.BufferCount; ++index) {
    ID3D12Resource* buffer = nullptr;
    if (FAILED(frame_generation_swapchain->GetBuffer(index, IID_PPV_ARGS(&buffer)))) continue;
    Track(buffer, reshade::api::resource_usage::present);
    buffer->Release();
  }
}

// FidelityFX releases its resources before resizing or destroying the swapchain below it.
static void ReleaseTracked() {
  const std::scoped_lock lock(mutex);
  for (const auto resource : tracked_resources) {
    renodx::utils::resource::OnDestroyResource(swapchain->get_device(), resource);
  }
  tracked_resources.clear();
  registered_ui.store(nullptr);
  if (transparent_ui.handle != 0u) {
    swapchain->get_device()->destroy_resource(transparent_ui);
    transparent_ui = {0u};
  }
}

static bool UseClone(Resource* resource) {
  if (resource->resource == nullptr) return false;
  const auto clone = renodx::utils::resource::upgrade::CloneResource({reinterpret_cast<uint64_t>(resource->resource)});
  if (clone.handle == 0u) {
    // The context is already HDR, so this can't fall back cleanly; at least make it visible once.
    static std::atomic_flag warned;
    if (!warned.test_and_set()) {
      renodx::utils::log::w("No HDR copy for a FidelityFX resource; FSR frame generation output may be clipped.");
    }
    return false;
  }
  resource->resource = reinterpret_cast<void*>(clone.handle);
  resource->description.format = SURFACE_FORMAT_R16G16B16A16_FLOAT;
  return true;
}

// FidelityFX recreates its UI copy on the native device whenever frame generation turns on, often at an address where
// RenoDX still holds a destroyed resource's record. RenoDX's copy redirect trusts that record: its copy of the UI was
// skipped (UI missing for a frame) or written to the old resource's freed clone (crash). Its first use is this copy,
// so reset the record first; registered before RenoDX's own copy_resource handler.
static bool OnCopyResource(reshade::api::command_list* cmd_list, reshade::api::resource source, reshade::api::resource dest) {
  // Consumed here: the registered clone can be destroyed and its address reused by any resource afterwards.
  void* expected = reinterpret_cast<void*>(source.handle);
  if (source.handle == 0u || expected != registered_ui.load()
      || !registered_ui.compare_exchange_strong(expected, nullptr)) {
    return false;
  }
  bool is_live_clone = false;
  renodx::utils::resource::GetLiveResourceInfo(source, [&](const renodx::utils::resource::ResourceInfo& info) {
    is_live_clone = info.is_clone;
  });
  if (!is_live_clone) return false;
  auto* device = cmd_list->get_device();
  const auto desc = device->get_resource_desc(dest);
  bool stale = true;
  renodx::utils::resource::GetResourceInfo(dest, [&](const renodx::utils::resource::ResourceInfo& info) {
    stale = info.destroyed || info.clone_target != nullptr || info.desc.texture.format != desc.texture.format
            || info.desc.texture.width != desc.texture.width || info.desc.texture.height != desc.texture.height;
  });
  if (stale) {
    renodx::utils::resource::OnInitResource(device, desc, nullptr, reshade::api::resource_usage::copy_dest, dest);
  }
  return false;
}

// Hide UI: the game's composition (0xBA779BCF) can't read the settings, so it gets a transparent UI surface instead.
static void HideUi(Resource* current_ui) {
  if (current_ui->resource == nullptr) return;
  const std::scoped_lock lock(mutex);
  if (swapchain == nullptr) return;
  auto* device = swapchain->get_device();
  const auto ui_desc = device->get_resource_desc({reinterpret_cast<uint64_t>(current_ui->resource)});
  if (transparent_ui.handle == 0u) {
    const reshade::api::resource_desc create_desc(
        ui_desc.texture.width,
        ui_desc.texture.height,
        1u,
        1u,
        reshade::api::format_to_default_typed(ui_desc.texture.format),
        1u,
        reshade::api::memory_heap::gpu_only,
        reshade::api::resource_usage::shader_resource);
    // Upload zeros: not every driver or translation layer zeroes new resources.
    const uint32_t row_pitch = reshade::api::format_row_pitch(create_desc.texture.format, create_desc.texture.width);
    std::vector<uint8_t> zeros(static_cast<size_t>(row_pitch) * create_desc.texture.height);
    const reshade::api::subresource_data initial_data = {
        .data = zeros.data(),
        .row_pitch = row_pitch,
        .slice_pitch = static_cast<uint32_t>(zeros.size()),
    };
    if (!device->create_resource(create_desc, &initial_data, reshade::api::resource_usage::shader_resource, &transparent_ui)) {
      transparent_ui = {0u};
      return;
    }
  }
  // FidelityFX recreates its UI surface with the swapchain, which also releases transparent_ui.
  const auto transparent_desc = device->get_resource_desc(transparent_ui);
  if (transparent_desc.texture.width != ui_desc.texture.width || transparent_desc.texture.height != ui_desc.texture.height) return;
  current_ui->resource = reinterpret_cast<void*>(transparent_ui.handle);
  current_ui->state = RESOURCE_STATE_PIXEL_COMPUTE_READ;
}

// Runs on FidelityFX's presenter thread.
static uint32_t OnPresentCallback(CallbackFrameGenerationPresent* params, void* user_context) {
  UseClone(&params->current_back_buffer);
  if (IsEnabled(shader_injection->custom_hide_ui)) {
    HideUi(&params->current_ui);
  }
  return game_present_callback.load()(params, user_context);
}

static uint32_t OnCreateContext(void** context, Header* desc, const void* allocation_callbacks) {
  IDXGISwapChain4** created_swapchain = nullptr;
  for (auto* item = desc; item != nullptr; item = item->next) {
    if (item->type == CREATE_CONTEXT_FRAMEGENERATION) {
      auto* frame_generation = reinterpret_cast<CreateContextFrameGeneration*>(item);
      frame_generation->flags |= FRAMEGENERATION_ENABLE_HIGH_DYNAMIC_RANGE;
      frame_generation->back_buffer_format = SURFACE_FORMAT_R16G16B16A16_FLOAT;
    } else if (item->type == CREATE_CONTEXT_SWAPCHAIN_WRAP_DX12
               || item->type == CREATE_CONTEXT_SWAPCHAIN_NEW_DX12
               || item->type == CREATE_CONTEXT_SWAPCHAIN_FOR_HWND_DX12) {
      created_swapchain = reinterpret_cast<CreateContextSwapChain*>(item)->swapchain;
    }
  }

  creating_swapchain = created_swapchain != nullptr;
  const auto result = real_create_context(context, desc, allocation_callbacks);
  creating_swapchain = false;
  if (result == 0 && created_swapchain != nullptr) {
    frame_generation_swapchain = *created_swapchain;
    TrackBackBuffers();
  }
  return result;
}

static uint32_t OnConfigure(void** context, const Header* desc) {
  if (desc == nullptr) return real_configure(context, desc);
  if (desc->type == CONFIGURE_FRAMEGENERATION) {
    auto config = *reinterpret_cast<const ConfigureFrameGeneration*>(desc);
    if (config.present_callback != nullptr && config.present_callback != &OnPresentCallback) {
      game_present_callback.store(config.present_callback);
      config.present_callback = &OnPresentCallback;
    }
    return real_configure(context, &config.header);
  }
  if (desc->type == CONFIGURE_SWAPCHAIN_REGISTERUIRESOURCE_DX12) {
    // The game draws its UI into RenoDX's clone; FidelityFX copies the registered resource for composition.
    auto register_ui = *reinterpret_cast<const ConfigureSwapChainRegisterUiResource*>(desc);
    // Without internal double buffering FidelityFX reads the UI directly and never copies it.
    const bool cloned = UseClone(&register_ui.ui_resource);
    registered_ui.store((cloned && (register_ui.flags & UI_COMPOSITION_ENABLE_INTERNAL_UI_DOUBLE_BUFFERING) != 0u)
                            ? register_ui.ui_resource.resource
                            : nullptr);
    return real_configure(context, &register_ui.header);
  }
  return real_configure(context, desc);
}

static uint32_t OnDispatch(void** context, const Header* desc) {
  if (desc != nullptr && desc->type == DISPATCH_FRAMEGENERATION_PREPARE_V2) {
    auto prepare = *reinterpret_cast<const DispatchFrameGenerationPrepareV2*>(desc);
    // ZZZ's motion vectors are in UV space, but it tells FSR frame generation they are in pixels (scale 1,1).
    // Scale them by the render size, as OptiScaler does with the same data from Streamline; otherwise generated
    // frames blend instead of interpolating (double image).
    if (prepare.motion_vector_scale[0] == 1.f && prepare.motion_vector_scale[1] == 1.f) {
      prepare.motion_vector_scale[0] = static_cast<float>(prepare.render_size[0]);
      prepare.motion_vector_scale[1] = static_cast<float>(prepare.render_size[1]);
      return real_dispatch(context, &prepare.header);
    }
  }
  if (desc == nullptr || desc->type != DISPATCH_FRAMEGENERATION) return real_dispatch(context, desc);

  auto dispatch = *reinterpret_cast<const DispatchFrameGeneration*>(desc);
  // Without the back buffer clone there is no HDR source; leave the dispatch as the game sent it.
  if (!UseClone(&dispatch.present_color)) return real_dispatch(context, desc);
  for (uint32_t index = 0; index < dispatch.num_generated_frames && index < std::size(dispatch.outputs); ++index) {
    Track(dispatch.outputs[index].resource, reshade::api::resource_usage::unordered_access);
    UseClone(&dispatch.outputs[index]);
  }
  // Settings are written under the global mutex, from the overlay on FidelityFX's presenter thread.
  float peak_white_nits = 0.f;
  float graphics_white_nits = 0.f;
  {
    const std::shared_lock lock(renodx::utils::mutex::global_mutex);
    peak_white_nits = shader_injection->peak_white_nits;
    graphics_white_nits = shader_injection->graphics_white_nits;
  }
  // scRGB is 80 nits per 1.0, the clones hold 1.0 at UI brightness.
  const float scale = 80.f / graphics_white_nits;
  dispatch.back_buffer_transfer_function = BACKBUFFER_TRANSFER_FUNCTION_SCRGB;
  dispatch.min_max_luminance[0] *= scale;
  dispatch.min_max_luminance[1] = peak_white_nits * scale;
  return real_dispatch(context, &dispatch.header);
}

// Hook the frame generation provider rather than the loader: the loader forwards to its exports, and OptiScaler calls
// them directly. The game's version queries load it at startup, before frame generation contexts exist.
static void Install() {
  static std::mutex install_mutex;
  const std::scoped_lock lock(install_mutex);
  if (real_create_context != nullptr) return;
  // Pinned: the detours stay installed for the lifetime of the process.
  HMODULE provider = nullptr;
  if (!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_PIN, L"amd_fidelityfx_framegeneration_dx12.dll", &provider)) return;
  static const renodx::utils::detour::Export EXPORTS[] = {
      {"ffxCreateContext", &real_create_context, &OnCreateContext},
      {"ffxConfigure", &real_configure, &OnConfigure},
      {"ffxDispatch", &real_dispatch, &OnDispatch},
  };
  // All or nothing: a partial hook would leave FidelityFX half configured for HDR.
  if (std::ranges::any_of(EXPORTS, [&](const auto& item) { return GetProcAddress(provider, item.name) == nullptr; })
      || !renodx::utils::detour::Install(provider, EXPORTS).Complete()) {
    renodx::utils::log::w("Failed to hook FidelityFX API; FSR frame generation will not use HDR.");
    return;
  }
  // The detours are never removed, so keep this module loaded even when ReShade unloads late-loaded addons.
  HMODULE pinned = nullptr;
  GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_PIN,
                     reinterpret_cast<LPCWSTR>(addon_module), &pinned);
  reshade::log::message(reshade::log::level::info, "Hooked FidelityFX API for FSR frame generation.");
}

static void OnInitSwapchain(reshade::api::swapchain* new_swapchain, bool resize) {
  if (new_swapchain->get_device()->get_api() == reshade::api::device_api::d3d12) Install();
  if (creating_swapchain) {
    const std::scoped_lock lock(mutex);
    swapchain = new_swapchain;
  } else if (resize && new_swapchain == swapchain) {
    TrackBackBuffers();
  }
}

static void OnDestroySwapchain(reshade::api::swapchain* old_swapchain, bool resize) {
  if (old_swapchain != swapchain) return;
  ReleaseTracked();
  if (resize) return;
  const std::scoped_lock lock(mutex);
  swapchain = nullptr;
  frame_generation_swapchain = nullptr;
}

static void OnInitDevice(reshade::api::device* device) {
  if (device->get_api() != reshade::api::device_api::d3d12) return;
  Install();
}

// Call where the events belong in addon.cpp's registration order: copy_resource before mods::swapchain::Use.
static void Use(DWORD fdw_reason, HMODULE addon, ShaderInjectData* injection) {
  switch (fdw_reason) {
    case DLL_PROCESS_ATTACH: {
      addon_module = addon;
      shader_injection = injection;
      reshade::register_event<reshade::addon_event::init_device>(OnInitDevice);
      reshade::register_event<reshade::addon_event::init_swapchain>(OnInitSwapchain);
      reshade::register_event<reshade::addon_event::destroy_swapchain>(OnDestroySwapchain);
      // Ahead of RenoDX's copy redirect.
      reshade::register_event<reshade::addon_event::copy_resource>(OnCopyResource);
      break;
    }
    case DLL_PROCESS_DETACH:
      reshade::unregister_event<reshade::addon_event::init_device>(OnInitDevice);
      reshade::unregister_event<reshade::addon_event::init_swapchain>(OnInitSwapchain);
      reshade::unregister_event<reshade::addon_event::destroy_swapchain>(OnDestroySwapchain);
      reshade::unregister_event<reshade::addon_event::copy_resource>(OnCopyResource);
      break;
  }
}

}  // namespace zzz::ffx
