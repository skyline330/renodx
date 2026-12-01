#include "../../common.hlsli"

// Unity FragForBlitWithNoAlpha (Gaussian Blur pass 14): photo capture, see PhotoCaptureToSdr. DX11 twin:
// d3d11/blit/photo_0xCF733AF0.

Texture2D<float4> t0 : register(t0);

cbuffer cb0 : register(b0) {
  float4 cb0[62];
}

SamplerState s0 : register(s0);

float4 main(
    noperspective float4 SV_Position : SV_Position,
    linear float2 TEXCOORD : TEXCOORD0,
    linear float4 TEXCOORD_1 : TEXCOORD1) : SV_Target {
  return PhotoCaptureToSdr(t0.SampleBias(s0, TEXCOORD, cb0[61].x).rgb);
}
