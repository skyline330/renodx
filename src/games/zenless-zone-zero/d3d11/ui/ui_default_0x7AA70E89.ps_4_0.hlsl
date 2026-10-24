// Unity UI-Default with "Remove Black Bars", see UiDefaultWithoutBlackBars. DX12 twin: d3d12/ui/ui_default_0x72D50EDB.
#include "../../common.hlsli"

Texture2D<float4> t0 : register(t0);
SamplerState s0 : register(s0);

cbuffer cb0 : register(b0) {
  float4 cb0[11];
}

float4 main(
    float4 v0: SV_POSITION,
    float4 v1: COLOR0,
    float2 v2: TEXCOORD0,
    float4 v3: TEXCOORD1,
    float4 v4: TEXCOORD2) : SV_Target0 {
  float4 color = (t0.Sample(s0, v2) + cb0[10]) * v1;
  return UiDefaultWithoutBlackBars(color, t0, v0, v2);
}
