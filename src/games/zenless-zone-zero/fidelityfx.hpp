/*
 * Copyright (C) 2023 Carlos Lopez
 * SPDX-License-Identifier: MIT
 */

#pragma once

#include <algorithm>
#include <atomic>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <exception>
#include <filesystem>
#include <mutex>
#include <shared_mutex>
#include <stdexcept>
#include <string_view>
#include <vector>

#include <d3d12.h>
#include <dxgi1_6.h>
#include <intrin.h>
#include <windows.h>
#include <winternl.h>
#include <wrl/client.h>

#include <include/reshade.hpp>

#include "../../utils/detour.hpp"
#include "../../utils/directx.hpp"
#include "../../utils/log.hpp"
#include "../../utils/mutex.hpp"
#include "../../utils/platform.hpp"
#include "../../utils/resource.hpp"
#include "../../utils/resource_upgrade.hpp"
#include "../../utils/vtable.hpp"
#include "./common.hpp"
#include "./shared.h"

// FSR frame generation: FidelityFX creates its back buffer copies and interpolation outputs on the native device, so
// RenoDX never sees them and the game's output is clipped to their R10G10B10A2 format. Track them with FP16 clones,
// run frame generation on the clones as linear HDR and leave the HDR10 encode to the swapchain proxy.
namespace zzz::ffx {

// Set by Use.
static HMODULE addon_module = nullptr;
static ShaderInjectData* shader_injection = nullptr;
static bool optiscaler_loaded = false;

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

struct CreateContextUpscale {
  Header header;
  uint32_t flags;
  uint32_t max_render_size[2];
  uint32_t max_upscale_size[2];
  void* message_callback;
};

struct DispatchUpscale {
  Header header;
  void* command_list;
  Resource color;
  Resource depth;
  Resource motion_vectors;
  Resource exposure;
  Resource reactive;
  Resource transparency_and_composition;
  Resource output;
  float jitter_offset[2];
  float motion_vector_scale[2];
  uint32_t render_size[2];
  uint32_t upscale_size[2];
  bool enable_sharpening;
  float sharpness;
  float frame_time_delta;
  float pre_exposure;
  bool reset;
  float camera_near;
  float camera_far;
  float camera_fov_angle_vertical;
  float view_space_to_meters_factor;
  uint32_t flags;
};

// Guards the copied layouts against an edit that drifts from the SDK headers (x64).
static_assert(sizeof(Resource) == 48 && offsetof(Resource, state) == 40);
static_assert(sizeof(CreateContextUpscale) == 48 && offsetof(CreateContextUpscale, message_callback) == 40);
static_assert(sizeof(DispatchUpscale) == 432 && offsetof(DispatchUpscale, output) == 312 && offsetof(DispatchUpscale, flags) == 428);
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

constexpr uint64_t CREATE_CONTEXT_UPSCALE = 0x00010000;
constexpr uint64_t DISPATCH_UPSCALE = 0x00010001;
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
constexpr uint32_t UPSCALE_ENABLE_HIGH_DYNAMIC_RANGE = 1u << 0;
constexpr uint32_t FRAMEGENERATION_ENABLE_HIGH_DYNAMIC_RANGE = 1u << 5;
constexpr uint32_t UI_COMPOSITION_ENABLE_INTERNAL_UI_DOUBLE_BUFFERING = 1u << 1;
constexpr uint32_t BACKBUFFER_TRANSFER_FUNCTION_SCRGB = 2;

using CreateContextFn = uint32_t (*)(void**, Header*, const void*);
using ConfigureFn = uint32_t (*)(void**, const Header*);
using DispatchFn = uint32_t (*)(void**, const Header*);
using DestroyContextFn = uint32_t (*)(void**, const void*);

static CreateContextFn real_create_context = nullptr;
static ConfigureFn real_configure = nullptr;
static DispatchFn real_dispatch = nullptr;
static DestroyContextFn real_destroy_context = nullptr;
// The loader's exports, detoured in front of OptiScaler's own detour (OnInitDevice).
static CreateContextFn real_loader_create_context = nullptr;
static ConfigureFn real_loader_configure = nullptr;
static DispatchFn real_loader_dispatch = nullptr;
static std::atomic<PresentCallback> game_present_callback = nullptr;
// The UI clone registered with FidelityFX until its UI copy (one per registration, at the next present) consumes it.
// Only RenoDX clones: the game never copies from those itself.
static std::atomic<void*> registered_ui = nullptr;
// frameGenerationEnabled from the provider's last CONFIGURE_FRAMEGENERATION, from any context. OptiScaler keeps an
// idle frame generation swapchain while its frame generation is off.
static std::atomic<bool> frame_generation_enabled = false;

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
static reshade::api::swapchain* lower_swapchain = nullptr;
// FidelityFX frame generation swapchains by context, newest last: with OptiScaler, the game's own sits on top of
// OptiScaler's.
struct FrameGenerationSwapchain {
  void* context;
  IDXGISwapChain4* swapchain;
};
static std::vector<FrameGenerationSwapchain> frame_generation_swapchains;
static std::vector<reshade::api::resource> tracked_resources;
// Fully transparent stand-in for the UI surface while Hide UI is on; released with the tracked resources.
static reshade::api::resource transparent_ui = {0u};
// OptiScaler FSR input only: the scene before the game's composition adds the UI, used as OptiScaler's HUD-less
// source. Released with the tracked resources.
static reshade::api::resource hudless_scene = {0u};
static thread_local bool creating_swapchain = false;

static void Track(void* native, reshade::api::resource_usage initial_state) {
  const reshade::api::resource resource = {reinterpret_cast<uint64_t>(native)};
  const std::scoped_lock lock(mutex);
  if (lower_swapchain == nullptr || native == nullptr || std::ranges::find(tracked_resources, resource) != tracked_resources.end()) return;
  auto* device = lower_swapchain->get_device();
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
  // Referenced while used outside the lock: a context can be destroyed on another thread meanwhile.
  std::vector<Microsoft::WRL::ComPtr<IDXGISwapChain4>> swapchains;
  {
    const std::scoped_lock lock(mutex);
    for (const auto& [context, frame_generation_swapchain] : frame_generation_swapchains) {
      swapchains.emplace_back(frame_generation_swapchain);
    }
  }
  for (const auto& frame_generation_swapchain : swapchains) {
    DXGI_SWAP_CHAIN_DESC1 desc = {};
    if (FAILED(frame_generation_swapchain->GetDesc1(&desc))) continue;
    for (UINT index = 0; index < desc.BufferCount; ++index) {
      ID3D12Resource* buffer = nullptr;
      if (FAILED(frame_generation_swapchain->GetBuffer(index, IID_PPV_ARGS(&buffer)))) continue;
      Track(buffer, reshade::api::resource_usage::present);
      buffer->Release();
    }
  }
}

// FidelityFX releases its resources before resizing or destroying the swapchain below it.
static void ReleaseTracked() {
  const std::scoped_lock lock(mutex);
  for (const auto resource : tracked_resources) {
    renodx::utils::resource::OnDestroyResource(lower_swapchain->get_device(), resource);
  }
  tracked_resources.clear();
  registered_ui.store(nullptr);
  if (transparent_ui.handle != 0u) {
    lower_swapchain->get_device()->destroy_resource(transparent_ui);
    transparent_ui = {0u};
  }
  if (hudless_scene.handle != 0u) {
    lower_swapchain->get_device()->destroy_resource(hudless_scene);
    hudless_scene = {0u};
  }
}

static bool UseClone(Resource* resource) {
  if (resource->resource == nullptr) return false;
  const auto clone = renodx::utils::resource::upgrade::CloneResource({reinterpret_cast<uint64_t>(resource->resource)});
  if (clone.handle == 0u) return false;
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
  if (lower_swapchain == nullptr) return;
  auto* device = lower_swapchain->get_device();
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

// FidelityFX and OptiScaler pass either ReShade's command list proxy or a native list.
static ID3D12GraphicsCommandList* GetNativeCommandList(void* command_list) {
  auto* native_list = static_cast<ID3D12GraphicsCommandList*>(command_list);
  renodx::utils::directx::ReShadeRetrieveBaseInterface* base = nullptr;
  if (native_list != nullptr && SUCCEEDED(native_list->QueryInterface(&base))) {
    base->Release();
    native_list = reinterpret_cast<ID3D12GraphicsCommandList*>(base);
  }
  return native_list;
}

// Native FidelityFX calls this on its presenter thread; OptiScaler's FSR frame generation input on its presenting thread.
static uint32_t OnPresentCallback(CallbackFrameGenerationPresent* params, void* user_context) {
  auto* const native_list = GetNativeCommandList(params->command_list);
  const bool back_buffer_cloned = UseClone(&params->current_back_buffer);
  // OptiScaler's FSR input passes a copy of the original back buffer, which is empty under RenoDX. The scene is in the
  // clone of the game's frame generation back buffer.
  bool scene_replaced = false;
  if (optiscaler_loaded && !back_buffer_cloned) {
    Microsoft::WRL::ComPtr<IDXGISwapChain4> game_swapchain;
    {
      const std::scoped_lock lock(mutex);
      if (!frame_generation_swapchains.empty()) {
        game_swapchain = frame_generation_swapchains.back().swapchain;
      }
    }
    ID3D12Resource* buffer = nullptr;
    if (game_swapchain != nullptr
        && SUCCEEDED(game_swapchain->GetBuffer(game_swapchain->GetCurrentBackBufferIndex(), IID_PPV_ARGS(&buffer)))) {
      Resource scene = params->current_back_buffer;
      scene.resource = buffer;
      buffer->Release();
      if (UseClone(&scene)) {
        params->current_back_buffer = scene;
        scene_replaced = true;
      }
    }
  }
  // The composition draws the UI into this scene before OptiScaler takes its HUD-less source: copy it first (Configure).
  if (scene_replaced && native_list != nullptr) {
    const std::scoped_lock lock(mutex);
    auto* scene = reinterpret_cast<ID3D12Resource*>(params->current_back_buffer.resource);
    if (lower_swapchain != nullptr) {
      auto* device = lower_swapchain->get_device();
      const auto scene_desc = device->get_resource_desc({reinterpret_cast<uint64_t>(scene)});
      if (hudless_scene.handle != 0u) {
        const auto copy_desc = device->get_resource_desc(hudless_scene);
        if (copy_desc.texture.width != scene_desc.texture.width || copy_desc.texture.height != scene_desc.texture.height
            || copy_desc.texture.format != scene_desc.texture.format) {
          device->destroy_resource(hudless_scene);
          hudless_scene = {0u};
        }
      }
      if (hudless_scene.handle == 0u) {
        if (!device->create_resource(MakeCopyDesc(scene_desc), nullptr, reshade::api::resource_usage::shader_resource, &hudless_scene)) {
          hudless_scene = {0u};
        }
      }
      if (hudless_scene.handle != 0u) {
        // On the native list: through ReShade, RenoDX's copy redirect trusts whatever record a destroyed resource left at
        // the copy's address and sends the copy elsewhere, leaving the HUD-less source empty at random.
        auto* copy = reinterpret_cast<ID3D12Resource*>(hudless_scene.handle);
        const auto transition = [](ID3D12Resource* resource, D3D12_RESOURCE_STATES before, D3D12_RESOURCE_STATES after) {
          return D3D12_RESOURCE_BARRIER{
              .Type = D3D12_RESOURCE_BARRIER_TYPE_TRANSITION,
              .Transition = {
                  .pResource = resource,
                  .Subresource = D3D12_RESOURCE_BARRIER_ALL_SUBRESOURCES,
                  .StateBefore = before,
                  .StateAfter = after,
              },
          };
        };
        constexpr auto SHADER_READ = D3D12_RESOURCE_STATE_PIXEL_SHADER_RESOURCE | D3D12_RESOURCE_STATE_NON_PIXEL_SHADER_RESOURCE;
        // Only the copy is transitioned: RenoDX's D3D12 clones keep their creation state in its bookkeeping, so their real
        // state here is unknown.
        const D3D12_RESOURCE_BARRIER before_copy[] = {
            transition(copy, SHADER_READ, D3D12_RESOURCE_STATE_COPY_DEST),
        };
        native_list->ResourceBarrier(static_cast<UINT>(std::size(before_copy)), before_copy);
        native_list->CopyResource(copy, scene);
        const D3D12_RESOURCE_BARRIER after_copy[] = {
            transition(copy, D3D12_RESOURCE_STATE_COPY_DEST, SHADER_READ),
        };
        native_list->ResourceBarrier(static_cast<UINT>(std::size(after_copy)), after_copy);
      }
    }
  }
  // OptiScaler composites its own UI copy, which RenoDX clones like any game resource; FidelityFX's internal copy (the
  // game's path) has no clone and stays.
  if (optiscaler_loaded) {
    UseClone(&params->current_ui);
  }
  if (IsEnabled(shader_injection->custom_hide_ui)) {
    HideUi(&params->current_ui);
  }
  return game_present_callback.load()(params, user_context);
}

// OptiScaler sizes its HUD-less copy from GetDesc, which reports the game's RGBA8 (ReShade hides RenoDX's upgrade):
// the copy clips and, because RenoDX redirects its writes to a clone, goes stale (ghosts). Report FP16 to OptiScaler.
static std::atomic<HMODULE> hdr_format_reader = nullptr;

constexpr size_t FRAME_GENERATION_SWAPCHAIN = 0;
constexpr size_t RESHADE_SWAPCHAIN = 1;
using GetDescFn = HRESULT(STDMETHODCALLTYPE*)(IDXGISwapChain*, DXGI_SWAP_CHAIN_DESC*);
using GetDesc1Fn = HRESULT(STDMETHODCALLTYPE*)(IDXGISwapChain1*, DXGI_SWAP_CHAIN_DESC1*);
// Original GetDesc/GetDesc1 per swapchain class; published before the vtable can reach the hook, and never cleared.
static std::atomic<GetDescFn> real_get_desc[2] = {};
static std::atomic<GetDesc1Fn> real_get_desc1[2] = {};

// Only OptiScaler's own calls: FidelityFX queries the swapchain below when the game's frame generation sits on top.
static bool IsHdrFormatReader(void* caller) {
  const HMODULE reader = hdr_format_reader.load();
  return reader != nullptr && GetModuleFromAddress(caller) == reader;
}

template <size_t SwapchainClass>
static HRESULT STDMETHODCALLTYPE OnGetDesc(IDXGISwapChain* swapchain, DXGI_SWAP_CHAIN_DESC* desc) {
  const auto result = real_get_desc[SwapchainClass].load()(swapchain, desc);
  if (SUCCEEDED(result) && IsHdrFormatReader(_ReturnAddress())) {
    desc->BufferDesc.Format = DXGI_FORMAT_R16G16B16A16_FLOAT;
  }
  return result;
}

template <size_t SwapchainClass>
static HRESULT STDMETHODCALLTYPE OnGetDesc1(IDXGISwapChain1* swapchain, DXGI_SWAP_CHAIN_DESC1* desc) {
  const auto result = real_get_desc1[SwapchainClass].load()(swapchain, desc);
  if (SUCCEEDED(result) && IsHdrFormatReader(_ReturnAddress())) {
    desc->Format = DXGI_FORMAT_R16G16B16A16_FLOAT;
  }
  return result;
}

// ReShade stores its swapchain proxy in the private data of the swapchain it wraps (DXGISwapChain, dxgi_swapchain.cpp).
constexpr GUID IID_RESHADE_DXGI_SWAPCHAIN = {0x1F445F9F, 0x9887, 0x4C4C, {0x90, 0x55, 0x4E, 0x3B, 0xAD, 0xAF, 0xCC, 0xA8}};

constexpr wchar_t PROVIDER_NAME[] = L"amd_fidelityfx_framegeneration_dx12.dll";
constexpr wchar_t LOADER_NAME[] = L"amd_fidelityfx_loader_dx12.dll";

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
  if (result != 0 || created_swapchain == nullptr) return result;
  {
    const std::scoped_lock lock(mutex);
    frame_generation_swapchains.push_back({.context = *context, .swapchain = *created_swapchain});
  }
  TrackBackBuffers();
  if (!optiscaler_loaded) return result;

  // OptiScaler creates its swapchain itself; the game's goes through the loader.
  const HMODULE creator = GetModuleFromAddress(_ReturnAddress());
  if (creator == nullptr || creator == GetModuleHandleW(LOADER_NAME)) return result;
  hdr_format_reader.store(creator);
  // Each class shares one vtable, so replace it once. A second class with another original is refused: only one
  // original is stored per kind. The same original is retried after a failed replacement. Not vtable::Install: it stores
  // the original only after patching, and other threads call these methods constantly.
  const auto replace_method = []<typename Fn>(IDXGISwapChain* target, size_t index, std::atomic<Fn>* original, Fn replacement) {
    auto** entry = *reinterpret_cast<void***>(target) + index;
    void* current = *entry;
    if (current == reinterpret_cast<void*>(replacement)) return;
    const auto previous = original->load();
    if (previous != nullptr && previous != reinterpret_cast<Fn>(current)) {
      throw std::runtime_error("a second swapchain implementation isn't supported");
    }
    original->store(reinterpret_cast<Fn>(current));
    renodx::utils::vtable::internal::Replace(entry, current, reinterpret_cast<void*>(replacement));
  };
  // Slots 12 and 18: IDXGISwapChain::GetDesc and IDXGISwapChain1::GetDesc1.
  try {
    const std::scoped_lock lock(mutex);
    replace_method(*created_swapchain, 12, &real_get_desc[FRAME_GENERATION_SWAPCHAIN], &OnGetDesc<FRAME_GENERATION_SWAPCHAIN>);
    replace_method(*created_swapchain, 18, &real_get_desc1[FRAME_GENERATION_SWAPCHAIN], &OnGetDesc1<FRAME_GENERATION_SWAPCHAIN>);
    // OptiScaler re-reads the desc from ReShade's proxy of the lower swapchain after each resize.
    IDXGISwapChain* reshade_swapchain = nullptr;
    UINT size = sizeof(reshade_swapchain);
    if (lower_swapchain != nullptr
        && SUCCEEDED(reinterpret_cast<IDXGISwapChain*>(lower_swapchain->get_native())
                         ->GetPrivateData(IID_RESHADE_DXGI_SWAPCHAIN, &size, &reshade_swapchain))
        && reshade_swapchain != nullptr) {
      replace_method(reshade_swapchain, 12, &real_get_desc[RESHADE_SWAPCHAIN], &OnGetDesc<RESHADE_SWAPCHAIN>);
      replace_method(reshade_swapchain, 18, &real_get_desc1[RESHADE_SWAPCHAIN], &OnGetDesc1<RESHADE_SWAPCHAIN>);
    }
  } catch (const std::exception& e) {
    renodx::utils::log::w("Failed to report HDR to OptiScaler's frame generation: ", e.what());
    return result;
  }
  static std::atomic_flag logged;
  if (!logged.test_and_set()) {
    wchar_t creator_path[MAX_PATH] = L"";
    GetModuleFileNameW(creator, creator_path, ARRAYSIZE(creator_path));
    renodx::utils::log::i("Reporting FP16 to ", std::filesystem::path(creator_path).filename().string(),
                          " for its frame generation swapchains.");
  }
  return result;
}

// Runs on the provider and, with OptiScaler, on the loader in front of it: OptiScaler takes the game's calls there.
static uint32_t Configure(ConfigureFn real, void** context, const Header* desc) {
  if (desc == nullptr) return real(context, desc);
  if (desc->type == CONFIGURE_FRAMEGENERATION) {
    auto config = *reinterpret_cast<const ConfigureFrameGeneration*>(desc);
    if (config.present_callback != nullptr && config.present_callback != &OnPresentCallback) {
      game_present_callback.store(config.present_callback);
      config.present_callback = &OnPresentCallback;
    }
    // OptiScaler's HUD-less source: with DLSS input a clone or a resource with one; with FSR input OptiScaler's copy of
    // an original that is empty under RenoDX, so use hudless_scene.
    if (optiscaler_loaded && config.hudless_color.resource != nullptr && !UseClone(&config.hudless_color)) {
      bool is_live_clone = false;
      renodx::utils::resource::GetLiveResourceInfo({reinterpret_cast<uint64_t>(config.hudless_color.resource)},
                                                   [&](const renodx::utils::resource::ResourceInfo& info) {
                                                     is_live_clone = info.is_clone;
                                                   });
      const std::scoped_lock lock(mutex);
      if (!is_live_clone && hudless_scene.handle != 0u) {
        config.hudless_color.resource = reinterpret_cast<void*>(hudless_scene.handle);
        config.hudless_color.description.format = SURFACE_FORMAT_R16G16B16A16_FLOAT;
        config.hudless_color.state = RESOURCE_STATE_PIXEL_COMPUTE_READ;
        // The copy is single-buffered; asynchronous interpolation would need one per frame in flight (FidelityFX's
        // frame interpolation API documentation).
        config.allow_async_workloads = false;
      }
    }
    return real(context, &config.header);
  }
  if (desc->type == CONFIGURE_SWAPCHAIN_REGISTERUIRESOURCE_DX12) {
    // The game draws its UI into RenoDX's clone; FidelityFX copies the registered resource for composition.
    auto register_ui = *reinterpret_cast<const ConfigureSwapChainRegisterUiResource*>(desc);
    // Already the clone when the loader's hook ran first (OptiScaler). Checked as a live clone, not by address: the game's
    // UI can come back at a destroyed clone's address.
    bool is_live_clone = false;
    if (register_ui.ui_resource.resource != nullptr) {
      renodx::utils::resource::GetLiveResourceInfo({reinterpret_cast<uint64_t>(register_ui.ui_resource.resource)},
                                                   [&](const renodx::utils::resource::ResourceInfo& info) { is_live_clone = info.is_clone; });
    }
    if (!is_live_clone) {
      const bool cloned = UseClone(&register_ui.ui_resource);
      // Without internal double buffering FidelityFX reads the UI directly and never copies it.
      registered_ui.store((cloned && (register_ui.flags & UI_COMPOSITION_ENABLE_INTERNAL_UI_DOUBLE_BUFFERING) != 0u)
                              ? register_ui.ui_resource.resource
                              : nullptr);
    }
    return real(context, &register_ui.header);
  }
  return real(context, desc);
}

static uint32_t OnConfigure(void** context, const Header* desc) {
  if (desc != nullptr && desc->type == CONFIGURE_FRAMEGENERATION) {
    frame_generation_enabled.store(reinterpret_cast<const ConfigureFrameGeneration*>(desc)->frame_generation_enabled);
  }
  return Configure(real_configure, context, desc);
}

static uint32_t OnLoaderConfigure(void** context, const Header* desc) {
  return Configure(real_loader_configure, context, desc);
}

// ZZZ's motion vectors are in UV space, but it tells FSR frame generation they are in pixels (scale 1,1). Scale them
// by the render size, as OptiScaler does with the same data from Streamline; otherwise generated frames blend instead
// of interpolating (double image). With OptiScaler this runs at the loader first, so the provider sees the result.
static bool CorrectMotionVectorScale(DispatchFrameGenerationPrepareV2* prepare) {
  if (prepare->motion_vector_scale[0] != 1.f || prepare->motion_vector_scale[1] != 1.f) return false;
  prepare->motion_vector_scale[0] = static_cast<float>(prepare->render_size[0]);
  prepare->motion_vector_scale[1] = static_cast<float>(prepare->render_size[1]);
  return true;
}

static uint32_t OnDispatch(void** context, const Header* desc) {
  if (desc != nullptr && desc->type == DISPATCH_FRAMEGENERATION_PREPARE_V2) {
    auto prepare = *reinterpret_cast<const DispatchFrameGenerationPrepareV2*>(desc);
    if (CorrectMotionVectorScale(&prepare)) return real_dispatch(context, &prepare.header);
  }
  if (desc == nullptr || desc->type != DISPATCH_FRAMEGENERATION) return real_dispatch(context, desc);

  auto dispatch = *reinterpret_cast<const DispatchFrameGeneration*>(desc);
  // OptiScaler passes its own FP16 copy of the HDR scene.
  const bool hdr_source = (optiscaler_loaded && dispatch.present_color.description.format == SURFACE_FORMAT_R16G16B16A16_FLOAT)
                          || UseClone(&dispatch.present_color);
  if (!hdr_source) {
    // The context is already HDR, so this can't fall back cleanly; at least make it visible once.
    static std::atomic_flag warned;
    if (!warned.test_and_set()) {
      renodx::utils::log::w("No clone for FidelityFX's present color; FSR frame generation output may be clipped.");
    }
    return real_dispatch(context, desc);
  }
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

static uint32_t OnDestroyContext(void** context, const void* allocation_callbacks) {
  if (context != nullptr) {
    const std::scoped_lock lock(mutex);
    std::erase_if(frame_generation_swapchains, [&](const FrameGenerationSwapchain& item) { return item.context == *context; });
  }
  return real_destroy_context(context, allocation_callbacks);
}

// Hooks the frame generation provider, which the loader forwards to. OptiScaler loads and detours its own copy at
// once and calls it through trampolines, so only an early-loaded addon gets there first (OnDllNotification).
// Otherwise this runs at the first D3D12 device or swapchain; the game loads the provider at startup.
static void Install(HMODULE provider,
                    renodx::utils::detour::ThreadPolicy thread_policy = renodx::utils::detour::ThreadPolicy::ENLIST_EXISTING_THREADS) {
  // Never block: OnDllNotification holds the loader lock, which the thread holding this mutex may be waiting for. That
  // thread is installing the same hooks.
  static std::shared_mutex install_mutex;
  const std::unique_lock lock(install_mutex, std::try_to_lock);
  if (!lock.owns_lock() || provider == nullptr || real_create_context != nullptr) return;
  const renodx::utils::detour::Export EXPORTS[] = {
      {"ffxCreateContext", &real_create_context, &OnCreateContext, thread_policy},
      {"ffxConfigure", &real_configure, &OnConfigure, thread_policy},
      {"ffxDispatch", &real_dispatch, &OnDispatch, thread_policy},
      {"ffxDestroyContext", &real_destroy_context, &OnDestroyContext, thread_policy},
  };
  // All or nothing: a partial hook would leave FidelityFX half configured for HDR. Pinned first: the detours stay
  // installed for the lifetime of the process.
  if (!renodx::utils::platform::PinModule(provider)
      || std::ranges::any_of(EXPORTS, [&](const auto& item) { return GetProcAddress(provider, item.name) == nullptr; })
      || !renodx::utils::detour::Install(provider, EXPORTS).Complete()) {
    // Retried at every D3D12 device and swapchain creation.
    static std::atomic_flag warned;
    if (!warned.test_and_set()) {
      renodx::utils::log::w("Failed to hook FidelityFX API; FSR frame generation will not use HDR.");
    }
    return;
  }
  // The detours are never removed, so keep this module loaded even when ReShade unloads late-loaded addons.
  renodx::utils::platform::PinModule(addon_module);
  reshade::log::message(reshade::log::level::info, "Hooked FidelityFX API for FSR frame generation.");
}

// Windows loader notification (ntdll), sent after a DLL is mapped and before its entry point runs.
struct DllNotificationData {
  ULONG flags;
  const UNICODE_STRING* full_name;
  const UNICODE_STRING* base_name;
  void* base;
  ULONG size;
};
using DllNotificationFn = void(CALLBACK*)(ULONG reason, const DllNotificationData* data, void* context);
using LdrRegisterDllNotificationFn = LONG(NTAPI*)(ULONG flags, DllNotificationFn callback, void* context, void** cookie);
using LdrUnregisterDllNotificationFn = LONG(NTAPI*)(void* cookie);
constexpr ULONG DLL_NOTIFICATION_LOADED = 1;
static void* dll_notification_cookie = nullptr;

static void CALLBACK OnDllNotification(ULONG reason, const DllNotificationData* data, void* context) {
  if (reason != DLL_NOTIFICATION_LOADED || data->base_name == nullptr) return;
  const std::wstring_view name(data->base_name->Buffer, data->base_name->Length / sizeof(wchar_t));
  if (name.size() != std::size(PROVIDER_NAME) - 1 || _wcsnicmp(name.data(), PROVIDER_NAME, name.size()) != 0) return;
  // Just mapped, before its entry point: none of its code can run yet, and suspending the game's threads while holding
  // the loader lock could deadlock.
  Install(static_cast<HMODULE>(data->base), renodx::utils::detour::ThreadPolicy::CALLER_GUARANTEES_QUIESCENCE);
}

// OptiScaler answers the game's FSR upscaler calls (through the loader) with its own upscaler. That one reads the game's
// SDR buffers, not RenoDX's clones, and binds descriptor heaps it created below ReShade on the game's command list,
// which ReShade unwraps as its own (crash). These hooks run before OptiScaler and give it the HDR flag, RenoDX's clones
// and the native command list.
static uint32_t OnLoaderCreateContext(void** context, Header* desc, const void* allocation_callbacks) {
  for (auto* item = desc; item != nullptr; item = item->next) {
    if (item->type == CREATE_CONTEXT_UPSCALE) {
      reinterpret_cast<CreateContextUpscale*>(item)->flags |= UPSCALE_ENABLE_HIGH_DYNAMIC_RANGE;
    }
  }
  return real_loader_create_context(context, desc, allocation_callbacks);
}

static uint32_t OnLoaderDispatch(void** context, const Header* desc) {
  if (desc == nullptr) return real_loader_dispatch(context, desc);
  // OptiScaler's FSR frame generation input takes the game's prepare here, before the provider's hook could correct it.
  if (desc->type == DISPATCH_FRAMEGENERATION_PREPARE_V2) {
    auto prepare = *reinterpret_cast<const DispatchFrameGenerationPrepareV2*>(desc);
    if (CorrectMotionVectorScale(&prepare)) return real_loader_dispatch(context, &prepare.header);
  }
  if (desc->type != DISPATCH_UPSCALE) return real_loader_dispatch(context, desc);
  auto upscale = *reinterpret_cast<const DispatchUpscale*>(desc);
  for (auto* resource : {&upscale.color, &upscale.depth, &upscale.motion_vectors, &upscale.exposure, &upscale.reactive,
                         &upscale.transparency_and_composition, &upscale.output}) {
    UseClone(resource);
  }
  upscale.command_list = GetNativeCommandList(upscale.command_list);
  return real_loader_dispatch(context, &upscale.header);
}

static void OnInitSwapchain(reshade::api::swapchain* new_swapchain, bool resize) {
  if (new_swapchain->get_device()->get_api() == reshade::api::device_api::d3d12) {
    Install(GetModuleHandleW(PROVIDER_NAME));
  }
  if (creating_swapchain) {
    const std::scoped_lock lock(mutex);
    lower_swapchain = new_swapchain;
  }
  // Not an else: creating the game's frame generation swapchain on top of OptiScaler's resizes this one.
  if (resize && new_swapchain == lower_swapchain) {
    TrackBackBuffers();
  }
}

static void OnDestroySwapchain(reshade::api::swapchain* old_swapchain, bool resize) {
  if (old_swapchain != lower_swapchain) return;
  ReleaseTracked();
  if (resize) return;
  const std::scoped_lock lock(mutex);
  lower_swapchain = nullptr;
  frame_generation_swapchains.clear();
}

// The FidelityFX loader is hooked in front of OptiScaler, which detoured it at its startup, before the first device.
static void OnInitDevice(reshade::api::device* device) {
  if (device->get_api() != reshade::api::device_api::d3d12) return;
  Install(GetModuleHandleW(PROVIDER_NAME));
  if (!optiscaler_loaded) {
    // Detected only when RenoDX loads: an OptiScaler loaded later gets none of the handling for it.
    static std::atomic_flag checked;
    if (!checked.test_and_set() && IsOptiScalerLoaded()) {
      renodx::utils::log::w("OptiScaler loaded after RenoDX (unsupported load order): its upscaling and frame generation will not use HDR.");
    }
    return;
  }
  static std::shared_mutex install_mutex;
  const std::unique_lock lock(install_mutex);
  HMODULE loader = nullptr;
  if (real_loader_dispatch != nullptr) return;
  if (!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_PIN, LOADER_NAME, &loader)) {
    static std::atomic_flag warned;
    if (!warned.test_and_set()) {
      renodx::utils::log::w("FidelityFX's loader isn't loaded at device creation (unsupported load order): FSR upscaling with OptiScaler will not use HDR.");
    }
    return;
  }
  static const renodx::utils::detour::Export EXPORTS[] = {
      {"ffxCreateContext", &real_loader_create_context, &OnLoaderCreateContext},
      {"ffxConfigure", &real_loader_configure, &OnLoaderConfigure},
      {"ffxDispatch", &real_loader_dispatch, &OnLoaderDispatch},
  };
  if (std::ranges::none_of(EXPORTS, [&](const auto& item) { return GetProcAddress(loader, item.name) == nullptr; })
      && renodx::utils::detour::Install(loader, EXPORTS).Complete()) {
    // The detours are never removed.
    renodx::utils::platform::PinModule(addon_module);
    renodx::utils::log::i("Hooked the FidelityFX loader for OptiScaler's upscaler.");
  } else {
    renodx::utils::log::w("Failed to hook the FidelityFX loader; FSR upscaling with OptiScaler will not use HDR.");
  }
}

// Buffers of FidelityFX's frame generation swapchain (native FSR FG and OptiScaler, FG on or off).
static bool IsFrameGenerationBuffer(reshade::api::resource resource) {
  const std::scoped_lock lock(mutex);
  return std::ranges::find(tracked_resources, resource) != tracked_resources.end();
}

// With OptiScaler's frame generation off, the game draws into the buffers of OptiScaler's idle frame generation
// swapchain instead of the back buffer, and FidelityFX copies them to the back buffer.
static bool IsIdleFrameGenerationBuffer(reshade::api::resource resource) {
  if (!optiscaler_loaded || frame_generation_enabled.load()) return false;
  return IsFrameGenerationBuffer(resource);
}

// Call where the events belong in addon.cpp's registration order: copy_resource before mods::swapchain::Use.
static void Use(DWORD fdw_reason, HMODULE addon, ShaderInjectData* injection, bool optiscaler) {
  switch (fdw_reason) {
    case DLL_PROCESS_ATTACH: {
      addon_module = addon;
      shader_injection = injection;
      optiscaler_loaded = optiscaler;
      // Hooks OptiScaler's frame generation provider when it is mapped, before OptiScaler's own detour. The callback
      // runs under the loader lock, more than ntdll documents as safe; no later point is early enough.
      if (optiscaler_loaded) {
        // The notification only sees a provider mapped from now on. Mapped earlier, OptiScaler has already detoured it and
        // calls it through its own trampolines, past these hooks.
        if (GetModuleHandleW(PROVIDER_NAME) != nullptr) {
          renodx::utils::log::w("OptiScaler loaded FidelityFX frame generation before RenoDX (unsupported load order): its frame generation will not use HDR.");
        }
        auto* register_notification = reinterpret_cast<LdrRegisterDllNotificationFn>(
            GetProcAddress(GetModuleHandleW(L"ntdll.dll"), "LdrRegisterDllNotification"));
        if (register_notification == nullptr
            || register_notification(0, &OnDllNotification, nullptr, &dll_notification_cookie) != 0) {
          renodx::utils::log::w("Could not watch for OptiScaler's frame generation provider; its frame generation may not use HDR.");
        }
      }
      reshade::register_event<reshade::addon_event::init_device>(OnInitDevice);
      reshade::register_event<reshade::addon_event::init_swapchain>(OnInitSwapchain);
      reshade::register_event<reshade::addon_event::destroy_swapchain>(OnDestroySwapchain);
      // Ahead of RenoDX's copy redirect.
      reshade::register_event<reshade::addon_event::copy_resource>(OnCopyResource);
      break;
    }
    case DLL_PROCESS_DETACH:
      if (dll_notification_cookie != nullptr) {
        if (auto* unregister_notification = reinterpret_cast<LdrUnregisterDllNotificationFn>(
                GetProcAddress(GetModuleHandleW(L"ntdll.dll"), "LdrUnregisterDllNotification"));
            unregister_notification != nullptr) {
          unregister_notification(dll_notification_cookie);
        }
      }
      reshade::unregister_event<reshade::addon_event::init_device>(OnInitDevice);
      reshade::unregister_event<reshade::addon_event::init_swapchain>(OnInitSwapchain);
      reshade::unregister_event<reshade::addon_event::destroy_swapchain>(OnDestroySwapchain);
      reshade::unregister_event<reshade::addon_event::copy_resource>(OnCopyResource);
      break;
  }
}

}  // namespace zzz::ffx
