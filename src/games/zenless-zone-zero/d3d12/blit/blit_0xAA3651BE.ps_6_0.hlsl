#include "../../common.hlsli"

// Generic flipped blit. Only bound for display-size colour copies on a command list after a 0x4990EB8E upscaler copy
// (see addon.cpp); with frame generation that is the copy the screen shows under the UI. Adds RCAS, film grain and the
// AP1 decode like 0x4990EB8E.

Texture2D<float4> t0 : register(t0);

SamplerState s0 : register(s0);

float4 main(
    linear float2 TEXCOORD: TEXCOORD,
    noperspective float4 SV_Position: SV_Position) : SV_Target {
  float2 source_uv = float2(TEXCOORD.x, 1.f - TEXCOORD.y);
  float4 SV_Target = t0.SampleLevel(s0, source_uv, 0.0f);

  const bool ap1_input = RENODX_UPSCALER_COLOR_SPACE_ENCODED;
  SV_Target.xyz = ApplyRCAS(SV_Target.xyz, source_uv, t0, s0, ap1_input);
  if (ap1_input) {
    SV_Target.xyz = renodx::color::bt709::from::AP1(SV_Target.xyz);
  }

  if (CUSTOM_FILM_GRAIN > 0.f) {
    SV_Target.xyz = renodx::effects::ApplyFilmGrain(
        SV_Target.xyz,
        TEXCOORD,
        CUSTOM_RANDOM,
        CUSTOM_FILM_GRAIN * 0.03f);
  }

  return SV_Target;
}
