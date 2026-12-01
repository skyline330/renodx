#include "../../common.hlsli"

// Copies the DLSS/FSR output to the screen (back buffer or frame generation buffer) before the UI, and into
// display-size buffers for blurred menus and photo-mode previews; the DX12 counterpart of the DX11 final blit for RCAS
// and film grain, and where the AP1 upscaler input is decoded. TAA, SMAA and no AA write the back buffer from the
// uberpost.

Texture2D<float4> t0 : register(t0);

Texture2D<float4> t1 : register(t1);

cbuffer cb0 : register(b0) {
  float4 cb0[4];
}

SamplerState s0 : register(s0);

SamplerState s1 : register(s1);

float4 main(
    linear float2 TEXCOORD: TEXCOORD,
    noperspective float4 SV_Position: SV_Position) : SV_Target {
  float4 SV_Target = t0.SampleLevel(s0, TEXCOORD, 0.0f);

  const bool ap1_input = RENODX_UPSCALER_COLOR_SPACE_ENCODED;
  SV_Target.xyz = ApplyRCAS(SV_Target.xyz, TEXCOORD, t0, s0, ap1_input);
  if (ap1_input) {
    SV_Target.xyz = renodx::color::bt709::from::AP1(SV_Target.xyz);
  }

  if (cb0[2].x > 0.5f) {
    SV_Target.xyz += t1.SampleLevel(s1, TEXCOORD * cb0[3].xy, 0.0f).xyz;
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
