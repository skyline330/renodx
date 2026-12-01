#include "../../common.hlsli"

// Unity FragForBlitWithNoAlpha (Gaussian Blur pass 14): photo capture, see PhotoCaptureToSdr. DX12 twin:
// d3d12/blit/photo_0xF1F5DD47.

Texture2D<float4> t0 : register(t0);

SamplerState s0 : register(s0);

float4 main(float4 v0 : SV_POSITION, float2 v1 : TEXCOORD0, float4 v2 : TEXCOORD1) : SV_Target0 {
  return PhotoCaptureToSdr(t0.Sample(s0, v1).rgb);
}
