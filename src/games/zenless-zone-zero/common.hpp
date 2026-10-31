/*
 * Copyright (C) 2023 Carlos Lopez
 * SPDX-License-Identifier: MIT
 */

#pragma once

#include <shared_mutex>

#include <windows.h>

#include "../../utils/mutex.hpp"

// Helpers shared by addon.cpp, fidelityfx.hpp.
namespace zzz {

// By reference, so the value is read under the lock: the overlay writes settings under it on another thread.
static bool IsEnabled(const float& setting) {
  const std::shared_lock lock(renodx::utils::mutex::global_mutex);
  return setting != 0.f;
}

}  // namespace zzz
