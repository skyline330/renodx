#include "../../shared.h"

// Unity FragForBlitWithNoAlpha: copies the scene into the in-game camera's photo buffer
// before the polaroid border, stickers and UID are drawn. Decodes AP1 on upscaler copies,
// undoes intermediate brightness scaling and gamma correction, and rolls HDR highlights
// into SDR so saved PNGs (and the matching preview card) stay consistent across AA modes
// and Game/UI Brightness ratios while keeping UI frame white at 1.0.

Texture2D<float4> t0 : register(t0);

cbuffer cb0 : register(b0) {
  float4 cb0[62];
}

SamplerState s0 : register(s0);

float4 main(
    noperspective float4 SV_Position : SV_Position,
    linear float2 TEXCOORD : TEXCOORD0,
    linear float4 TEXCOORD_1 : TEXCOORD1) : SV_Target {
  float3 color = t0.SampleBias(s0, TEXCOORD, cb0[61].x).rgb;

  renodx::draw::Config config = renodx::draw::BuildConfig();
  if (RENODX_UPSCALER_COLOR_SPACE_ENCODED) {
    config.intermediate_color_space = renodx::color::convert::COLOR_SPACE_AP1;
  }
  color = renodx::draw::InvertIntermediatePass(color, config);

  if (RENODX_TONE_MAP_TYPE > 0.f) {
    color = renodx::color::gamut::GamutCompressBT709(color);
    float peak_ratio = max(renodx::math::DivideSafe(RENODX_PEAK_WHITE_NITS, RENODX_DIFFUSE_WHITE_NITS, 1.f), 1.f);
    color = renodx::tonemap::neutwo::MaxChannel(color, 1.f, peak_ratio);
  }

  return float4(saturate(color), 1.f);
}
