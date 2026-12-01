/*
 * Copyright (C) 2023 Carlos Lopez
 * SPDX-License-Identifier: MIT
 */

#pragma once

#include <algorithm>
#include <shared_mutex>
#include <string_view>
#include <vector>

#include <windows.h>

#include <psapi.h>

#include <include/reshade.hpp>

#include "../../utils/mutex.hpp"

// Helpers shared by addon.cpp, fidelityfx.hpp and anti_lag.hpp.
namespace zzz {

// By reference, so the value is read under the lock: the overlay writes settings under it on another thread.
static bool IsEnabled(const float& setting) {
  const std::shared_lock lock(renodx::utils::mutex::global_mutex);
  return setting != 0.f;
}

static reshade::api::resource_desc MakeCopyDesc(const reshade::api::resource_desc& source) {
  return reshade::api::resource_desc(
      source.texture.width,
      source.texture.height,
      1u,
      1u,
      source.texture.format,
      1u,
      reshade::api::memory_heap::gpu_only,
      reshade::api::resource_usage::shader_resource | reshade::api::resource_usage::copy_dest);
}

static HMODULE GetModuleFromAddress(void* address) {
  HMODULE module = nullptr;
  GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,
                     static_cast<LPCWSTR>(address), &module);
  return module;
}

// OptiScaler has no unique export; its product name is in its version resource.
static bool IsOptiScalerLoaded() {
  std::vector<HMODULE> modules(1024);
  DWORD needed = 0;
  if (!K32EnumProcessModules(GetCurrentProcess(), modules.data(), static_cast<DWORD>(modules.size() * sizeof(HMODULE)), &needed)) {
    return false;
  }
  modules.resize(std::min<size_t>(modules.size(), needed / sizeof(HMODULE)));
  return std::ranges::any_of(modules, [](HMODULE module) {
    // RT_VERSION is the narrow MAKEINTRESOURCE variant here (no UNICODE); as an integer ID either type works.
    HRSRC info = FindResourceW(module, MAKEINTRESOURCEW(VS_VERSION_INFO), reinterpret_cast<LPCWSTR>(RT_VERSION));
    HGLOBAL data = (info != nullptr ? LoadResource(module, info) : nullptr);
    if (data == nullptr) return false;
    const std::wstring_view version(static_cast<const wchar_t*>(LockResource(data)), SizeofResource(module, info) / sizeof(wchar_t));
    return version.find(L"OptiScaler") != std::wstring_view::npos;
  });
}

}  // namespace zzz
