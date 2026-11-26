/*
 * Copyright (C) 2023 Carlos Lopez
 * SPDX-License-Identifier: MIT
 */

#pragma once

#include <atomic>
#include <cstdint>
#include <mutex>
#include <optional>
#include <shared_mutex>
#include <unordered_map>
#include <utility>

#include <d3d12.h>
#include <windows.h>

#include <include/reshade.hpp>

#include <embed/shaders.h>

#include "../../utils/log.hpp"
#include "../../utils/render.hpp"
#include "../../utils/resource.hpp"
#include "./common.hpp"

// In-game camera saves (D3D12): Unity renders the photo card into an R8G8B8A8_TYPELESS texture and reads it back
// with copy_texture_to_buffer. RenoDX draws into the texture's FP16 clone, so the 8-bit original stays empty, and
// RenoDX's own readback redirect is Vulkan-only. At the readback this copies the clone into a private texture and
// skips Unity's copy; when Unity closes that command list, after its last command, it converts the copy to sRGB
// and does the readback from it. A draw there needs no state restore: nothing of the game's follows on the list.
namespace zzz::photomode {

// Private textures for one card size.
struct Blit {
  reshade::api::resource snapshot = {0u};  // FP16 copy of the clone; rests in shader_resource.
  reshade::api::resource target = {0u};    // 8-bit sRGB result; rests in copy_source.
  renodx::utils::render::RenderPass pass;
  uint32_t width = 0u;
  uint32_t height = 0u;
};

struct Readback {
  reshade::api::resource dest = {0u};
  uint64_t dest_offset = 0u;
  uint32_t row_length = 0u;
  uint32_t slice_height = 0u;
  std::optional<reshade::api::subresource_box> box;
};

struct BlitState {
  std::shared_mutex mutex;
  reshade::api::device* device = nullptr;
  Blit current;
  // The previous size's set: a list that closed but hasn't run yet may still use it.
  Blit retired;
  // Readbacks on lists that haven't closed yet. They always use current: its size can't change while any exist.
  std::unordered_map<reshade::api::command_list*, Readback> pending;
};

static BlitState blit_state;
// Always blit_state.pending.size(), so the per-list events can skip the lock while no save is in progress.
static std::atomic<uint32_t> pending_count = 0u;

static void DestroyBlit(reshade::api::device* device, Blit* blit) {
  blit->pass.DestroyAll(device);
  if (blit->snapshot.handle != 0u) {
    device->destroy_resource(blit->snapshot);
  }
  if (blit->target.handle != 0u) {
    device->destroy_resource(blit->target);
  }
  *blit = {};
}

static bool OnCopyTextureToBuffer(
    reshade::api::command_list* cmd_list,
    reshade::api::resource source,
    uint32_t source_subresource,
    const reshade::api::subresource_box* source_box,
    reshade::api::resource dest,
    uint64_t dest_offset,
    uint32_t row_length,
    uint32_t slice_height) {
  auto* device = cmd_list->get_device();
  if (source_subresource != 0u || device->get_api() != reshade::api::device_api::d3d12) return false;

  reshade::api::resource clone = {0u};
  reshade::api::resource_desc clone_desc = {};
  renodx::utils::resource::GetResourceInfo(source, [&](const renodx::utils::resource::ResourceInfo& info) {
    if (info.destroyed || info.is_clone || !info.clone_enabled || info.clone.handle == 0u) return;
    if (info.desc.texture.format != reshade::api::format::r8g8b8a8_typeless) return;
    clone = info.clone;
    clone_desc = info.clone_desc;
  });
  if (clone.handle == 0u) return false;
  // The snapshot is a one-mip, single-sample FP16 2D texture, and copy_resource needs identical shapes.
  if (clone_desc.type != reshade::api::resource_type::texture_2d
      || clone_desc.texture.levels != 1u
      || clone_desc.texture.depth_or_layers != 1u
      || clone_desc.texture.samples != 1u
      || clone_desc.texture.format != reshade::api::format::r16g16b16a16_float) {
    return false;
  }
  // The conversion is a draw, which copy and compute lists can't record.
  auto* native_list = reinterpret_cast<ID3D12CommandList*>(static_cast<uintptr_t>(cmd_list->get_native()));
  if (native_list->GetType() != D3D12_COMMAND_LIST_TYPE_DIRECT) return false;

  const std::unique_lock lock(blit_state.mutex);
  if (blit_state.device != nullptr && blit_state.device != device) return false;
  // One snapshot per list: a second readback before the list closes keeps Unity's copy (a blank photo).
  if (blit_state.pending.contains(cmd_list)) {
    static std::atomic_flag second_logged;
    if (!second_logged.test_and_set()) {
      renodx::utils::log::w("Photo readback: a second readback on one command list was left unconverted.");
    }
    return false;
  }
  auto& current = blit_state.current;
  if (current.width != clone_desc.texture.width || current.height != clone_desc.texture.height) {
    if (!blit_state.pending.empty()) {
      static std::atomic_flag resize_logged;
      if (!resize_logged.test_and_set()) {
        renodx::utils::log::w("Photo readback: a new card size while another readback is open was left unconverted.");
      }
      return false;
    }
    Blit created = {.width = clone_desc.texture.width, .height = clone_desc.texture.height};
    if (!device->create_resource(
            MakeCopyDesc(clone_desc), nullptr, reshade::api::resource_usage::shader_resource, &created.snapshot)
        || !device->create_resource(
            reshade::api::resource_desc(
                clone_desc.texture.width,
                clone_desc.texture.height,
                1u,
                1u,
                reshade::api::format::r8g8b8a8_unorm,
                1u,
                reshade::api::memory_heap::gpu_only,
                reshade::api::resource_usage::render_target | reshade::api::resource_usage::copy_source),
            nullptr,
            reshade::api::resource_usage::copy_source,
            &created.target)) {
      DestroyBlit(device, &created);
      static std::atomic_flag create_logged;
      if (!create_logged.test_and_set()) {
        renodx::utils::log::w("Photo readback: could not create its textures; the photo stays blank.");
      }
      return false;
    }
    created.pass.render_target_slots.resources = {created.target};
    created.pass.render_target_slots.view_descs = {reshade::api::resource_view_desc(reshade::api::format::r8g8b8a8_unorm)};
    created.pass.shader_resource_slots.resources = {created.snapshot};
    created.pass.shader_resource_slots.view_descs = {
        reshade::api::resource_view_desc(reshade::api::format::r16g16b16a16_float)};
    created.pass.pipeline_subobjects.vertex_shader = __swap_chain_proxy_vertex_shader_dx12;
    created.pass.pipeline_subobjects.pixel_shader = __screenshot_blit_pixel_shader;
    created.pass.revert_state_after_render = false;
    created.pass.use_render_pass = false;
    DestroyBlit(device, &blit_state.retired);
    blit_state.retired = std::move(current);
    current = std::move(created);
    blit_state.device = device;
  }

  // Unity may reuse its pooled texture later in this list, so keep the card as it is now. A copy only. The clone was
  // just drawn to: as elsewhere in the mod it is declared render_target (RenoDX passes no D3D12 barriers on to clones,
  // so the state it was created in, COMMON here, is stale).
  CopyResourceWithBarriers(
      cmd_list, clone, reshade::api::resource_usage::render_target, current.snapshot, reshade::api::resource_usage::shader_resource);
  blit_state.pending.emplace(
      cmd_list,
      Readback{
          .dest = dest,
          .dest_offset = dest_offset,
          .row_length = row_length,
          .slice_height = slice_height,
          .box = (source_box != nullptr ? std::optional(*source_box) : std::nullopt),
      });
  pending_count.store(static_cast<uint32_t>(blit_state.pending.size()));
  return true;
}

static void OnCloseCommandList(reshade::api::command_list* cmd_list) {
  if (pending_count.load() == 0u) return;
  const std::unique_lock lock(blit_state.mutex);
  auto entry = blit_state.pending.extract(cmd_list);
  if (entry.empty()) return;
  pending_count.store(static_cast<uint32_t>(blit_state.pending.size()));

  const auto& readback = entry.mapped();
  auto& current = blit_state.current;
  cmd_list->barrier(current.target, reshade::api::resource_usage::copy_source, reshade::api::resource_usage::render_target);
  const bool rendered = current.pass.Render(cmd_list);
  cmd_list->barrier(current.target, reshade::api::resource_usage::render_target, reshade::api::resource_usage::copy_source);
  if (!rendered) {
    static std::atomic_flag render_logged;
    if (!render_logged.test_and_set()) {
      renodx::utils::log::w("Photo readback: the conversion failed; the photo stays blank.");
    }
    return;
  }
  // ReShade builds the buffer layout from these arguments the same way as for Unity's own copy.
  cmd_list->copy_texture_to_buffer(
      current.target,
      0u,
      readback.box.has_value() ? &*readback.box : nullptr,
      readback.dest,
      readback.dest_offset,
      readback.row_length,
      readback.slice_height);
}

// A list can be reset or destroyed without being closed after the readback.
static void OnResetOrDestroyCommandList(reshade::api::command_list* cmd_list) {
  if (pending_count.load() == 0u) return;
  const std::unique_lock lock(blit_state.mutex);
  blit_state.pending.erase(cmd_list);
  pending_count.store(static_cast<uint32_t>(blit_state.pending.size()));
}

static void OnDestroyDevice(reshade::api::device* device) {
  const std::unique_lock lock(blit_state.mutex);
  if (device != blit_state.device) return;
  DestroyBlit(device, &blit_state.current);
  DestroyBlit(device, &blit_state.retired);
  blit_state.pending.clear();
  pending_count.store(0u);
  blit_state.device = nullptr;
}

static void Use(DWORD fdw_reason) {
  switch (fdw_reason) {
    case DLL_PROCESS_ATTACH:
      reshade::register_event<reshade::addon_event::copy_texture_to_buffer>(OnCopyTextureToBuffer);
      reshade::register_event<reshade::addon_event::close_command_list>(OnCloseCommandList);
      reshade::register_event<reshade::addon_event::reset_command_list>(OnResetOrDestroyCommandList);
      reshade::register_event<reshade::addon_event::destroy_command_list>(OnResetOrDestroyCommandList);
      reshade::register_event<reshade::addon_event::destroy_device>(OnDestroyDevice);
      break;
    case DLL_PROCESS_DETACH:
      reshade::unregister_event<reshade::addon_event::copy_texture_to_buffer>(OnCopyTextureToBuffer);
      reshade::unregister_event<reshade::addon_event::close_command_list>(OnCloseCommandList);
      reshade::unregister_event<reshade::addon_event::reset_command_list>(OnResetOrDestroyCommandList);
      reshade::unregister_event<reshade::addon_event::destroy_command_list>(OnResetOrDestroyCommandList);
      reshade::unregister_event<reshade::addon_event::destroy_device>(OnDestroyDevice);
      break;
  }
}

}  // namespace zzz::photomode
