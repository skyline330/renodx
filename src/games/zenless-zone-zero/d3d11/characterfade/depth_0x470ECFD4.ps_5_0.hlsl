// Agent face depth pass with the character fade: its dither and dissolve discards are commented out.
// Bound only while "Remove Character Fade" is on (addon.cpp).
// ---- Created with 3Dmigoto v1.3.16 on Sat Oct 24 20:56:41 2026
Texture2D<float4> t1 : register(t1);

Texture2D<float4> t0 : register(t0);

SamplerState s1_s : register(s1);

SamplerState s0_s : register(s0);

cbuffer cb0 : register(b0)
{
  float4 cb0[126];
}




// 3Dmigoto declarations
#define cmp -


void main(
  linear sample float4 v0 : TEXCOORD0,
  linear sample float4 v1 : TEXCOORD1,
  float4 v2 : TEXCOORD2,
  float4 v3 : TEXCOORD3,
  float4 v4 : TEXCOORD4,
  linear sample float4 v5 : TEXCOORD5,
  float4 v6 : TEXCOORD6,
  float4 v7 : TEXCOORD7,
  float3 v8 : TEXCOORD8,
  float4 v9 : SV_POSITION0,
  uint v10 : SV_IsFrontFace0)
{
  const float4 icb[] = { { 0.058824, 0, 0, 0},
                              { 0.529412, 0, 0, 0},
                              { 0.176471, 0, 0, 0},
                              { 0.647059, 0, 0, 0},
                              { 0.764706, 0, 0, 0},
                              { 0.294118, 0, 0, 0},
                              { 0.882353, 0, 0, 0},
                              { 0.411765, 0, 0, 0},
                              { 0.235294, 0, 0, 0},
                              { 0.705882, 0, 0, 0},
                              { 0.117647, 0, 0, 0},
                              { 0.588235, 0, 0, 0},
                              { 0.941176, 0, 0, 0},
                              { 0.470588, 0, 0, 0},
                              { 0.823529, 0, 0, 0},
                              { 0.352941, 0, 0, 0} };
  float4 r0;
  uint4 bitmask, uiDest;
  float4 fDest;

  r0.x = cb0[112].z * cb0[112].w;
  r0.x = cmp(r0.x < 0.941176474);
  if (r0.x != 0) {
    r0.xy = (uint2)v9.xy;
    bitmask.x = ((~(-1 << 2)) << 2) & 0xffffffff;  r0.x = (((uint)r0.x << 2) & bitmask.x) | ((uint)0 & ~bitmask.x);
    bitmask.x = ((~(-1 << 2)) << 0) & 0xffffffff;  r0.x = (((uint)r0.y << 0) & bitmask.x) | ((uint)r0.x & ~bitmask.x);
    r0.x = cb0[112].z * cb0[112].w + -icb[r0.x+0].x;
    r0.x = cmp(r0.x < 0);
    // if (r0.x != 0) discard;  // character fade
  }
  r0.x = cmp(0.5 < cb0[120].w);
  if (r0.x != 0) {
    r0.x = cmp(0.5 < cb0[125].y);
    r0.xy = r0.xx ? v1.xy : v0.xy;
    r0.zw = r0.xy * cb0[40].xy + cb0[40].zw;
    r0.xy = r0.xy * cb0[79].xy + cb0[79].zw;
    r0.z = t1.Sample(s1_s, r0.zw).x;
    r0.x = t0.Sample(s0_s, r0.xy).x;
    r0.y = 1 + cb0[121].x;
    r0.y = cb0[121].y * r0.y + -cb0[121].x;
    r0.x = r0.z * r0.x + -r0.y;
    r0.x = -0.00100000005 + r0.x;
    r0.x = cmp(r0.x < 0);
    // if (r0.x != 0) discard;  // character fade (dissolve)
  }
  r0.x = cmp(v5.z < 0);
  if (r0.x != 0) discard;
  return;
}
