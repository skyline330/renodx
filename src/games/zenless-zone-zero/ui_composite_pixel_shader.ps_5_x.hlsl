#include "common.hlsli"

// Recombines the scene and the UI layer that addon.cpp separates on DX12 without frame generation, the way the game
// does with frame generation (0x854C15A7): RCAS and film grain only touch the scene, Hide UI drops the layer.

Texture2D t0 : register(t0);  // scene
Texture2D t1 : register(t1);  // UI, premultiplied alpha
SamplerState s0 : register(s0);

cbuffer ui_composite : register(b0) {
  float apply_scene_effects;
}

float4 main(float4 vpos: SV_POSITION, float2 uv: TEXCOORD0) : SV_TARGET {
  float4 scene = t0.SampleLevel(s0, uv, 0.0f);

  if (apply_scene_effects > 0.f) {
    scene.rgb = ApplyRCAS(scene.rgb, uv, t0, s0);

    if (CUSTOM_FILM_GRAIN > 0.f) {
      scene.rgb = renodx::effects::ApplyFilmGrain(
          scene.rgb,
          uv,
          CUSTOM_RANDOM,
          CUSTOM_FILM_GRAIN * 0.03f);
    }
  }

  if (CUSTOM_HIDE_UI > 0.f) return scene;

  float4 ui = t1.SampleLevel(s0, uv, 0.0f);
  return float4(ui.rgb + scene.rgb * (1.f - saturate(ui.a)), scene.a);
}
