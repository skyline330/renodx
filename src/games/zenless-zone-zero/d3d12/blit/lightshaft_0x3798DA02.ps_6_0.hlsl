#include "../../../../shaders/color/rgb.hlsl"

// Unity FragLightShaftBlit: additive half-res light shafts drawn onto the upscaler input right after the uberpost.
// Only bound when targeting the AP1-encoded upscaler input (see addon.cpp), so its sample is converted to AP1.
// Reads no shader_injection; addon.cpp skips injection in on_inject.

Texture2D<float4> t0 : register(t0);

cbuffer cb0 : register(b0) {
  float4 cb0[62];
}

SamplerState s0 : register(s0);

float4 main(
    noperspective float4 SV_Position: SV_Position,
    linear float2 TEXCOORD: TEXCOORD0) : SV_Target {
  float3 color = t0.SampleBias(s0, TEXCOORD, cb0[61].x).rgb;
  return float4(renodx::color::ap1::from::BT709(color), 1.f);
}
