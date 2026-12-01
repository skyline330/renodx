/*
 * Copyright (C) 2023 Carlos Lopez
 * SPDX-License-Identifier: MIT
 */

#pragma once

#include <array>
#include <atomic>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <exception>
#include <mutex>
#include <shared_mutex>

#include <dxgi.h>
#include <windows.h>

#include <sl_pcl.h>
#include <include/reshade.hpp>

#include "../../utils/detour.hpp"
#include "../../utils/log.hpp"
#include "../../utils/platform.hpp"
#include "./common.hpp"

// AMD Anti-Lag 2, driven by the Streamline latency markers the game also sends on AMD.
namespace zzz::anti_lag {

// The AMD Anti-Lag 2 setting (global, on by default), bound in addon.cpp's settings.
static float enabled_setting = 1;
// Set by Use.
static HMODULE addon_module = nullptr;
static bool optiscaler_loaded = false;

// Subset of AMD's Anti-Lag 2 DX12 SDK (ffx_antilag2_dx12.h, MIT License).
constexpr GUID IID_AMD_EXT_ANTI_LAG_API = {0x44085fbe, 0xe839, 0x40c5, {0xbf, 0x38, 0x0e, 0xbc, 0x5a, 0xb4, 0xd0, 0xa6}};

struct AmdExtAntiLagApi : IUnknown {
  virtual HRESULT UpdateAntiLagState(void* data) = 0;
};

// Keep the SDK context layout: FidelityFX reads it through the swapchain's private data on its presenter thread.
struct Context {
  AmdExtAntiLagApi* api = nullptr;
  bool enabled = false;
  uint32_t max_fps = 0;
};

constexpr uint32_t MODE_ENABLED = 1;
constexpr uint32_t MODE_DISABLED = 2;

struct ModeData {
  uint32_t size = sizeof(ModeData);
  uint32_t version = 1;
  uint32_t mode = MODE_DISABLED;
  const char* control_string = nullptr;
  uint32_t control_string_length = 0;
  uint32_t max_fps = 0;
};

constexpr uint32_t SIGNAL_END_OF_FRAME_INDEX = 1u << 5;

struct FrameGenerationData {
  uint32_t size = sizeof(FrameGenerationData);
  uint32_t version = 2;
  uint32_t flags = SIGNAL_END_OF_FRAME_INDEX;
  uint64_t frame_index = 0;
  uint64_t reserved[19] = {};
};

// FidelityFX reads this from the swapchain below it and calls SetFrameGenFrameType before each real/generated present.
constexpr GUID IID_FFX_ANTI_LAG_2_DATA = {0x5083ae5b, 0x8070, 0x4fca, {0x8e, 0xe5, 0x35, 0x82, 0xdd, 0x36, 0x7d, 0x13}};

struct SwapChainData {
  Context* context;
  bool enabled;
};

static_assert(sizeof(Context) == 16 && offsetof(Context, enabled) == 8 && offsetof(Context, max_fps) == 12);
static_assert(sizeof(ModeData) == 32 && offsetof(ModeData, control_string) == 16);
static_assert(sizeof(FrameGenerationData) == 176 && offsetof(FrameGenerationData, frame_index) == 16);
static_assert(sizeof(SwapChainData) == 16);

struct State {
  std::shared_mutex mutex;
  reshade::api::device* device = nullptr;
  Context context;
  IDXGISwapChain* swapchain = nullptr;  // Borrowed until destroy_swapchain.
};
static State state;
static PFun_slPCLSetMarker* real_set_marker = nullptr;

static void PublishSwapChainData(IDXGISwapChain* swapchain, bool enabled) {
  const SwapChainData data = {.context = &state.context, .enabled = enabled};
  swapchain->SetPrivateData(IID_FFX_ANTI_LAG_2_DATA, sizeof(data), &data);
}

static sl::Result OnSetMarker(sl::PCLMarker marker, const sl::FrameToken& frame) {
  switch (marker) {
    case sl::PCLMarker::eSimulationStart: {
      const bool enabled = IsEnabled(enabled_setting);
      {
        // Exclusive only for the mode update; the delay below holds the lock shared.
        const std::unique_lock lock(state.mutex);
        if (state.context.api != nullptr && state.context.enabled != enabled) {
          ModeData data = {.mode = (enabled ? MODE_ENABLED : MODE_DISABLED)};
          const auto result = state.context.api->UpdateAntiLagState(&data);
          if (SUCCEEDED(result)) {
            state.context.enabled = enabled;
            if (state.swapchain != nullptr) {
              PublishSwapChainData(state.swapchain, enabled);
            }
          } else {
            static std::atomic_flag warned;
            if (!warned.test_and_set()) {
              renodx::utils::log::w("AMD Anti-Lag 2: mode update failed: ", renodx::utils::log::AsHex(static_cast<uint32_t>(result)));
            }
          }
        }
      }
      // Shared for the driver's delay: the render thread's present markers and the overlay must not wait for it, but
      // destroy_device must not release the interface during it.
      const std::shared_lock lock(state.mutex);
      if (state.context.api == nullptr) break;
      // SDK Update: a null argument inserts the latency-reducing delay (no effect while disabled).
      const auto result = state.context.api->UpdateAntiLagState(nullptr);
      if (SUCCEEDED(result)) {
        static std::atomic_flag logged;
        if (enabled && !logged.test_and_set()) {
          renodx::utils::log::i("AMD Anti-Lag 2 follows the game's simulation start markers.");
        }
      } else {
        static std::atomic_flag warned;
        if (!warned.test_and_set()) {
          renodx::utils::log::w("AMD Anti-Lag 2: delay failed: ", renodx::utils::log::AsHex(static_cast<uint32_t>(result)));
        }
      }
      break;
    }
    case sl::PCLMarker::ePresentStart: {
      const std::shared_lock lock(state.mutex);
      if (state.context.api == nullptr || !state.context.enabled) break;
      // SDK MarkEndOfFrameRendering: frame generation needs this before FFX presents the frame.
      FrameGenerationData data = {};
      state.context.api->UpdateAntiLagState(&data);
      break;
    }
    default:
      break;
  }
  return real_set_marker(marker, frame);
}

static void OnInitDevice(reshade::api::device* device) {
  if (device->get_api() != reshade::api::device_api::d3d12) return;
  HMODULE driver = GetModuleHandleW(L"amdxc64.dll");
  if (driver == nullptr) return;
  using CreateInterfaceFn = HRESULT(__cdecl*)(IUnknown*, REFIID, void**);
  auto* create_interface = reinterpret_cast<CreateInterfaceFn>(GetProcAddress(driver, "AmdExtD3DCreateInterface"));
  if (create_interface == nullptr) return;

  // OptiScaler runs its own Anti-Lag 2 (directly or through its fakenvapi); two contexts would both delay each frame.
  if (optiscaler_loaded) return;
  // A jump (0xE9) out of the driver means another tool hooked the extension for its own Anti-Lag; leave it alone.
  const auto* entry = reinterpret_cast<const uint8_t*>(create_interface);
  if (entry[0] == 0xE9) {
    int32_t offset = 0;
    std::memcpy(&offset, entry + 1, sizeof(offset));
    if (GetModuleFromAddress(const_cast<uint8_t*>(entry + 5 + offset)) != driver) {
      renodx::utils::log::i("AMD Anti-Lag 2: driver extension already hooked; leaving latency reduction to that tool.");
      return;
    }
  }

  const std::unique_lock lock(state.mutex);
  if (state.context.api != nullptr) return;
  AmdExtAntiLagApi* api = nullptr;
  HRESULT result = create_interface(
      reinterpret_cast<IUnknown*>(device->get_native()),
      IID_AMD_EXT_ANTI_LAG_API,
      reinterpret_cast<void**>(&api));
  if (SUCCEEDED(result) && api != nullptr) {
    ModeData data = {};
    result = api->UpdateAntiLagState(&data);
  }
  if (FAILED(result) || api == nullptr) {
    if (api != nullptr) {
      api->Release();
    }
    renodx::utils::log::w("AMD Anti-Lag 2 is not available: ", renodx::utils::log::AsHex(static_cast<uint32_t>(result)));
    return;
  }
  state.device = device;
  state.context = {.api = api};
  renodx::utils::log::i("AMD Anti-Lag 2 is available.");
}

static void OnDestroyDevice(reshade::api::device* device) {
  const std::unique_lock lock(state.mutex);
  if (device != state.device) return;
  if (state.swapchain != nullptr) {
    PublishSwapChainData(state.swapchain, false);
    state.swapchain = nullptr;
  }
  // Disable before release: releasing an enabled Anti-Lag 2 context isn't clean on some drivers.
  ModeData data = {};
  state.context.api->UpdateAntiLagState(&data);
  state.context.api->Release();
  state.context = {};
  state.device = nullptr;
}

static void OnInitSwapchain(reshade::api::swapchain* swapchain, bool resize) {
  {
    const std::unique_lock lock(state.mutex);
    if (swapchain->get_device() != state.device) return;
    state.swapchain = reinterpret_cast<IDXGISwapChain*>(swapchain->get_native());
    PublishSwapChainData(state.swapchain, state.context.enabled);
  }

  // The game caches this function from slGetFeatureFunction once its device is set, so hook the function itself,
  // not the lookup; that works without early loading.
  static std::shared_mutex install_mutex;
  const std::unique_lock lock(install_mutex);
  if (real_set_marker != nullptr) return;
  HMODULE interposer = GetModuleHandleW(L"sl.interposer.dll");
  if (interposer == nullptr) return;
  auto* get_feature_function = reinterpret_cast<PFun_slGetFeatureFunction*>(GetProcAddress(interposer, "slGetFeatureFunction"));
  if (get_feature_function == nullptr) return;
  void* set_marker = nullptr;
  const auto result = get_feature_function(sl::kFeaturePCL, "slPCLSetMarker", set_marker);
  if (result != sl::Result::eOk || set_marker == nullptr) {
    renodx::utils::log::w("AMD Anti-Lag 2: no Streamline latency markers (", static_cast<int>(result), ").");
    return;
  }
  real_set_marker = reinterpret_cast<PFun_slPCLSetMarker*>(set_marker);
  try {
    renodx::utils::detour::Install(std::array{renodx::utils::detour::Function(&real_set_marker, &OnSetMarker)});
  } catch (const std::exception& e) {
    real_set_marker = nullptr;
    renodx::utils::log::w("AMD Anti-Lag 2: failed to hook Streamline latency markers: ", e.what());
    return;
  }
  // The detour is permanent; keep Streamline and this addon loaded. The detoured function lives in sl.pcl.dll, which
  // ought to be pinned instead; that waits for a test of a normal game exit on AMD.
  renodx::utils::platform::PinModule(interposer);
  renodx::utils::platform::PinModule(addon_module);
  renodx::utils::log::i("AMD Anti-Lag 2: hooked Streamline latency markers.");
}

static void OnDestroySwapchain(reshade::api::swapchain* swapchain, bool resize) {
  const std::unique_lock lock(state.mutex);
  if (reinterpret_cast<IDXGISwapChain*>(swapchain->get_native()) != state.swapchain) return;
  // Do not leave a raw context pointer attached after the swapchain/device is torn down.
  state.swapchain->SetPrivateData(IID_FFX_ANTI_LAG_2_DATA, 0, nullptr);
  state.swapchain = nullptr;
}

static void Use(DWORD fdw_reason, HMODULE addon, bool optiscaler) {
  switch (fdw_reason) {
    case DLL_PROCESS_ATTACH:
      addon_module = addon;
      optiscaler_loaded = optiscaler;
      reshade::register_event<reshade::addon_event::init_device>(OnInitDevice);
      reshade::register_event<reshade::addon_event::destroy_device>(OnDestroyDevice);
      reshade::register_event<reshade::addon_event::init_swapchain>(OnInitSwapchain);
      reshade::register_event<reshade::addon_event::destroy_swapchain>(OnDestroySwapchain);
      break;
    case DLL_PROCESS_DETACH:
      reshade::unregister_event<reshade::addon_event::init_device>(OnInitDevice);
      reshade::unregister_event<reshade::addon_event::destroy_device>(OnDestroyDevice);
      reshade::unregister_event<reshade::addon_event::init_swapchain>(OnInitSwapchain);
      reshade::unregister_event<reshade::addon_event::destroy_swapchain>(OnDestroySwapchain);
      break;
  }
}

}  // namespace zzz::anti_lag
