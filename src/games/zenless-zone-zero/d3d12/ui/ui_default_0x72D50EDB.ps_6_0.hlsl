// Unity UI-Default with "Remove Black Bars", see UiDefaultWithoutBlackBars. DX11 twin: d3d11/ui/ui_default_0x7AA70E89.
#include "../../common.hlsli"

Texture2D<float4> t0 : register(t0);
SamplerState s0 : register(s0);

cbuffer cb0 : register(b0) {
  float4 cb0[11];
}

float4 main(
    float4 SV_Position: SV_Position,
    float4 COLOR: COLOR,
    float2 TEXCOORD: TEXCOORD,
    float4 TEXCOORD_1: TEXCOORD1,
    float4 TEXCOORD_2: TEXCOORD2) : SV_Target {
  float4 color = (t0.Sample(s0, TEXCOORD) + cb0[10]) * COLOR;
  return UiDefaultWithoutBlackBars(color, t0, SV_Position, TEXCOORD);
}
