/*
 * Copyright (C) 2023 Carlos Lopez
 * SPDX-License-Identifier: MIT
 */

#pragma once

#include <array>
#include <atomic>
#include <cstdint>
#include <mutex>
#include <optional>
#include <shared_mutex>
#include <unordered_map>
#include <utility>

#include <d3d11.h>
#include <d3d12.h>
#include <windows.h>
#include <wrl/client.h>

#include <include/reshade.hpp>

#include <embed/shaders.h>

#include "../../utils/log.hpp"
#include "../../utils/render.hpp"
#include "../../utils/resource.hpp"
#include "./common.hpp"

// In-game camera saves: Unity renders the photo card into an R8G8B8A8_TYPELESS texture, which RenoDX clones to FP16
// and draws into, so the 8-bit original stays empty.
// D3D12: Unity reads the card back with copy_texture_to_buffer, and RenoDX's readback redirect is Vulkan-only. At the
// readback this copies the clone into a private texture and skips Unity's copy; when Unity closes that command list,
// after its last command, it converts the copy to sRGB and does the readback from it. A draw there needs no state
// restore: nothing of the game's follows on the list.
// D3D11: Unity copies the card into a CPU-readable texture; RenoDX redirects the source to the clone and then skips
// the copy (FP16 into 8-bit). At that copy this draws the clone into the card's own 8-bit texture on the native context
// and issues Unity's copy itself, with Unity's arguments.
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

// The card's FP16 clone, if the source is a cloned RGBA8 texture whose clone has the one-mip, single-sample 2D shape
// the conversion needs.
static bool GetCardClone(
    reshade::api::resource source, reshade::api::resource* clone, reshade::api::resource_desc* clone_desc) {
  renodx::utils::resource::GetResourceInfo(source, [&](const renodx::utils::resource::ResourceInfo& info) {
    if (info.destroyed || info.is_clone || !info.clone_enabled || info.clone.handle == 0u) return;
    if (info.desc.texture.format != reshade::api::format::r8g8b8a8_typeless) return;
    *clone = info.clone;
    *clone_desc = info.clone_desc;
  });
  return clone->handle != 0u
         && clone_desc->type == reshade::api::resource_type::texture_2d
         && clone_desc->texture.levels == 1u
         && clone_desc->texture.depth_or_layers == 1u
         && clone_desc->texture.samples == 1u
         && clone_desc->texture.format == reshade::api::format::r16g16b16a16_float;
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
  // The snapshot is a one-mip, single-sample FP16 2D texture, and copy_resource needs identical shapes.
  if (!GetCardClone(source, &clone, &clone_desc)) return false;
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
    created.pass.pipeline_subobjects.pixel_shader = __screenshot_blit_pixel_shader_dx12;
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

// The conversion's shaders, created on the native device so neither ReShade nor RenoDX tracks them.
struct Dx11Blit {
  ID3D11Device* device = nullptr;
  Microsoft::WRL::ComPtr<ID3D11VertexShader> vertex_shader;
  Microsoft::WRL::ComPtr<ID3D11PixelShader> pixel_shader;
};

static std::mutex dx11_mutex;
static Dx11Blit dx11_blit;

struct Dx11State {
  std::array<Microsoft::WRL::ComPtr<ID3D11RenderTargetView>, D3D11_SIMULTANEOUS_RENDER_TARGET_COUNT> render_targets;
  UINT render_target_count = 0u;  // Up to the last bound one: bound UAVs start after it.
  Microsoft::WRL::ComPtr<ID3D11DepthStencilView> depth_stencil;
  Microsoft::WRL::ComPtr<ID3D11VertexShader> vertex_shader;
  Microsoft::WRL::ComPtr<ID3D11HullShader> hull_shader;
  Microsoft::WRL::ComPtr<ID3D11DomainShader> domain_shader;
  Microsoft::WRL::ComPtr<ID3D11GeometryShader> geometry_shader;
  Microsoft::WRL::ComPtr<ID3D11PixelShader> pixel_shader;
  Microsoft::WRL::ComPtr<ID3D11ShaderResourceView> pixel_resource;
  Microsoft::WRL::ComPtr<ID3D11InputLayout> input_layout;
  D3D11_PRIMITIVE_TOPOLOGY topology = D3D11_PRIMITIVE_TOPOLOGY_UNDEFINED;
  Microsoft::WRL::ComPtr<ID3D11RasterizerState> rasterizer;
  std::array<D3D11_VIEWPORT, D3D11_VIEWPORT_AND_SCISSORRECT_OBJECT_COUNT_PER_PIPELINE> viewports = {};
  UINT viewport_count = D3D11_VIEWPORT_AND_SCISSORRECT_OBJECT_COUNT_PER_PIPELINE;
  Microsoft::WRL::ComPtr<ID3D11BlendState> blend;
  std::array<FLOAT, 4> blend_factor = {};
  UINT sample_mask = 0u;
  Microsoft::WRL::ComPtr<ID3D11DepthStencilState> depth_stencil_state;
  UINT stencil_ref = 0u;

  explicit Dx11State(ID3D11DeviceContext* context) {
    std::array<ID3D11RenderTargetView*, D3D11_SIMULTANEOUS_RENDER_TARGET_COUNT> views = {};
    context->OMGetRenderTargets(static_cast<UINT>(views.size()), views.data(), depth_stencil.GetAddressOf());
    for (UINT index = 0; index < views.size(); ++index) {
      render_targets[index].Attach(views[index]);
      if (views[index] != nullptr) {
        render_target_count = index + 1u;
      }
    }
    context->VSGetShader(vertex_shader.GetAddressOf(), nullptr, nullptr);
    context->HSGetShader(hull_shader.GetAddressOf(), nullptr, nullptr);
    context->DSGetShader(domain_shader.GetAddressOf(), nullptr, nullptr);
    context->GSGetShader(geometry_shader.GetAddressOf(), nullptr, nullptr);
    context->PSGetShader(pixel_shader.GetAddressOf(), nullptr, nullptr);
    context->PSGetShaderResources(0u, 1u, pixel_resource.GetAddressOf());
    context->IAGetInputLayout(input_layout.GetAddressOf());
    context->IAGetPrimitiveTopology(&topology);
    context->RSGetState(rasterizer.GetAddressOf());
    context->RSGetViewports(&viewport_count, viewports.data());
    context->OMGetBlendState(blend.GetAddressOf(), blend_factor.data(), &sample_mask);
    context->OMGetDepthStencilState(depth_stencil_state.GetAddressOf(), &stencil_ref);
  }

  // The pixel shader's view goes back first: the clone may be one of the render targets restored after it.
  void Restore(ID3D11DeviceContext* context) {
    context->PSSetShaderResources(0u, 1u, pixel_resource.GetAddressOf());
    std::array<ID3D11RenderTargetView*, D3D11_SIMULTANEOUS_RENDER_TARGET_COUNT> views = {};
    for (size_t index = 0; index < views.size(); ++index) {
      views[index] = render_targets[index].Get();
    }
    context->OMSetRenderTargetsAndUnorderedAccessViews(
        render_target_count, views.data(), depth_stencil.Get(), D3D11_KEEP_UNORDERED_ACCESS_VIEWS, 0u, nullptr, nullptr);
    context->VSSetShader(vertex_shader.Get(), nullptr, 0u);
    context->HSSetShader(hull_shader.Get(), nullptr, 0u);
    context->DSSetShader(domain_shader.Get(), nullptr, 0u);
    context->GSSetShader(geometry_shader.Get(), nullptr, 0u);
    context->PSSetShader(pixel_shader.Get(), nullptr, 0u);
    context->IASetInputLayout(input_layout.Get());
    context->IASetPrimitiveTopology(topology);
    context->RSSetState(rasterizer.Get());
    context->RSSetViewports(viewport_count, viewports.data());
    context->OMSetBlendState(blend.Get(), blend_factor.data(), sample_mask);
    context->OMSetDepthStencilState(depth_stencil_state.Get(), stencil_ref);
  }
};

// At Unity's copy of a card into a CPU-visible texture (its readback), draws the card's FP16 clone into the card's own
// 8-bit texture, which RenoDX leaves empty. Returns whether it did; the caller then issues Unity's copy itself, past
// RenoDX's redirect to the clone.
static bool ConvertDx11Card(reshade::api::command_list* cmd_list, reshade::api::resource source, reshade::api::resource dest) {
  auto* device = cmd_list->get_device();
  if (device->get_api() != reshade::api::device_api::d3d11) return false;
  // Staging textures (gpu_to_cpu when read-only, cpu_only when also writable): this rules out the per-frame copies
  // before any lookup.
  const auto dest_heap = device->get_resource_desc(dest).heap;
  if (dest_heap != reshade::api::memory_heap::gpu_to_cpu && dest_heap != reshade::api::memory_heap::cpu_only) return false;
  reshade::api::resource clone = {0u};
  reshade::api::resource_desc clone_desc = {};
  if (!GetCardClone(source, &clone, &clone_desc)) return false;

  auto* native_device = reinterpret_cast<ID3D11Device*>(device->get_native());
  auto* context = reinterpret_cast<ID3D11DeviceContext*>(cmd_list->get_native());
  const auto log_failure = [] {
    static std::atomic_flag logged;
    if (!logged.test_and_set()) {
      renodx::utils::log::w("Photo readback (DX11): could not convert the card; the photo stays blank.");
    }
  };
  const std::scoped_lock lock(dx11_mutex);
  if (dx11_blit.device != native_device) {
    dx11_blit = {.device = native_device};
    if (FAILED(native_device->CreateVertexShader(
            __swap_chain_proxy_vertex_shader_dx11.data(), __swap_chain_proxy_vertex_shader_dx11.size(), nullptr,
            dx11_blit.vertex_shader.GetAddressOf()))
        || FAILED(native_device->CreatePixelShader(
            __screenshot_blit_pixel_shader_dx11.data(), __screenshot_blit_pixel_shader_dx11.size(), nullptr,
            dx11_blit.pixel_shader.GetAddressOf()))) {
      dx11_blit = {};
      log_failure();
      return false;
    }
  }
  // The card is R8G8B8A8_TYPELESS; the shader encodes sRGB itself.
  const D3D11_RENDER_TARGET_VIEW_DESC card_target_desc = {
      .Format = DXGI_FORMAT_R8G8B8A8_UNORM,
      .ViewDimension = D3D11_RTV_DIMENSION_TEXTURE2D,
  };
  Microsoft::WRL::ComPtr<ID3D11RenderTargetView> card_target;
  Microsoft::WRL::ComPtr<ID3D11ShaderResourceView> clone_view;
  if (FAILED(native_device->CreateRenderTargetView(
          reinterpret_cast<ID3D11Resource*>(source.handle), &card_target_desc, card_target.GetAddressOf()))
      || FAILED(native_device->CreateShaderResourceView(
          reinterpret_cast<ID3D11Resource*>(clone.handle), nullptr, clone_view.GetAddressOf()))) {
    log_failure();
    return false;
  }

  Dx11State saved(context);
  // The clone was just drawn to and may still be bound as a render target: bind ours first, or D3D11 drops the view.
  context->OMSetRenderTargetsAndUnorderedAccessViews(
      1u, card_target.GetAddressOf(), nullptr, D3D11_KEEP_UNORDERED_ACCESS_VIEWS, 0u, nullptr, nullptr);
  context->PSSetShaderResources(0u, 1u, clone_view.GetAddressOf());
  context->VSSetShader(dx11_blit.vertex_shader.Get(), nullptr, 0u);
  context->HSSetShader(nullptr, nullptr, 0u);
  context->DSSetShader(nullptr, nullptr, 0u);
  context->GSSetShader(nullptr, nullptr, 0u);
  context->PSSetShader(dx11_blit.pixel_shader.Get(), nullptr, 0u);
  context->IASetInputLayout(nullptr);
  context->IASetPrimitiveTopology(D3D11_PRIMITIVE_TOPOLOGY_TRIANGLELIST);
  context->RSSetState(nullptr);
  const D3D11_VIEWPORT viewport = {
      .Width = static_cast<FLOAT>(clone_desc.texture.width),
      .Height = static_cast<FLOAT>(clone_desc.texture.height),
      .MaxDepth = 1.f,
  };
  context->RSSetViewports(1u, &viewport);
  context->OMSetBlendState(nullptr, nullptr, D3D11_DEFAULT_SAMPLE_MASK);
  context->OMSetDepthStencilState(nullptr, 0u);
  context->Draw(3u, 0u);
  saved.Restore(context);

  static std::atomic_flag converted_logged;
  if (!converted_logged.test_and_set()) {
    reshade::log::message(reshade::log::level::info, "Photo readback (DX11): converted the card for its readback.");
  }
  return true;
}

static bool OnCopyResource(reshade::api::command_list* cmd_list, reshade::api::resource source, reshade::api::resource dest) {
  if (!ConvertDx11Card(cmd_list, source, dest)) return false;
  reinterpret_cast<ID3D11DeviceContext*>(cmd_list->get_native())
      ->CopyResource(reinterpret_cast<ID3D11Resource*>(dest.handle), reinterpret_cast<ID3D11Resource*>(source.handle));
  return true;
}

// ReShade passes CopySubresourceRegion's source box as is; a destination box only for a non-zero offset.
static bool OnCopyTextureRegion(
    reshade::api::command_list* cmd_list,
    reshade::api::resource source,
    uint32_t source_subresource,
    const reshade::api::subresource_box* source_box,
    reshade::api::resource dest,
    uint32_t dest_subresource,
    const reshade::api::subresource_box* dest_box,
    reshade::api::filter_mode /*filter*/) {
  if (source_subresource != 0u || !ConvertDx11Card(cmd_list, source, dest)) return false;
  static_assert(sizeof(D3D11_BOX) == sizeof(reshade::api::subresource_box));
  reinterpret_cast<ID3D11DeviceContext*>(cmd_list->get_native())
      ->CopySubresourceRegion(
          reinterpret_cast<ID3D11Resource*>(dest.handle),
          dest_subresource,
          dest_box != nullptr ? dest_box->left : 0u,
          dest_box != nullptr ? dest_box->top : 0u,
          dest_box != nullptr ? dest_box->front : 0u,
          reinterpret_cast<ID3D11Resource*>(source.handle),
          source_subresource,
          reinterpret_cast<const D3D11_BOX*>(source_box));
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
  {
    const std::scoped_lock lock(dx11_mutex);
    if (dx11_blit.device != nullptr && reinterpret_cast<uint64_t>(dx11_blit.device) == device->get_native()) {
      dx11_blit = {};
    }
  }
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
      // Ahead of RenoDX's copy redirect (mods::swapchain::Use). ReShade calls every handler, so RenoDX still runs
      // after a converted readback; it no longer writes Unity's staging texture.
      reshade::register_event<reshade::addon_event::copy_resource>(OnCopyResource);
      reshade::register_event<reshade::addon_event::copy_texture_region>(OnCopyTextureRegion);
      reshade::register_event<reshade::addon_event::close_command_list>(OnCloseCommandList);
      reshade::register_event<reshade::addon_event::reset_command_list>(OnResetOrDestroyCommandList);
      reshade::register_event<reshade::addon_event::destroy_command_list>(OnResetOrDestroyCommandList);
      reshade::register_event<reshade::addon_event::destroy_device>(OnDestroyDevice);
      break;
    case DLL_PROCESS_DETACH:
      reshade::unregister_event<reshade::addon_event::copy_texture_to_buffer>(OnCopyTextureToBuffer);
      reshade::unregister_event<reshade::addon_event::copy_resource>(OnCopyResource);
      reshade::unregister_event<reshade::addon_event::copy_texture_region>(OnCopyTextureRegion);
      reshade::unregister_event<reshade::addon_event::close_command_list>(OnCloseCommandList);
      reshade::unregister_event<reshade::addon_event::reset_command_list>(OnResetOrDestroyCommandList);
      reshade::unregister_event<reshade::addon_event::destroy_command_list>(OnResetOrDestroyCommandList);
      reshade::unregister_event<reshade::addon_event::destroy_device>(OnDestroyDevice);
      break;
  }
}

}  // namespace zzz::photomode
