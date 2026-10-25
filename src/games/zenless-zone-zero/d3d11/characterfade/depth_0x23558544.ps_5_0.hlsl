// Agent body depth pass with the character fade: its dither and dissolve discards are commented out.
// Bound only while "Remove Character Fade" is on (addon.cpp).
// ---- Created with 3Dmigoto v1.3.16 on Sat Oct 24 20:56:41 2026
Texture2D<float4> t1 : register(t1);

Texture2D<float4> t0 : register(t0);

SamplerState s1_s : register(s1);

SamplerState s0_s : register(s0);

cbuffer cb1 : register(b1)
{
  float4 cb1[162];
}

cbuffer cb0 : register(b0)
{
  float4 cb0[162];
}




// 3Dmigoto declarations
#define cmp -


void main(
  linear sample float4 v0 : TEXCOORD0,
  linear sample float4 v1 : TEXCOORD1,
  linear sample float4 v2 : TEXCOORD2,
  linear sample float4 v3 : TEXCOORD3,
  linear sample float4 v4 : TEXCOORD4,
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
  float4 r0,r1;
  uint4 bitmask, uiDest;
  float4 fDest;

  r0.x = asint(cb1[135].z);
  r0.x = cmp(0.5 < r0.x);
  r0.yz = -v9.xy * cb0[161].zw + cb1[127].xy;
  r1.y = cb0[83].y / cb0[83].x;
  r1.x = 1;
  r0.yz = r1.xy * r0.yz;
  r0.w = cb0[118].z * v3.w;
  r0.w = cb0[117].z * v2.w + r0.w;
  r0.w = cb0[119].z * v4.w + r0.w;
  r0.w = cb0[120].z + r0.w;
  r0.w = -0.100000001 * r0.w;
  r0.w = r0.w / cb0[161].z;
  r0.y = dot(r0.yz, r0.yz);
  r0.y = sqrt(r0.y);
  r0.z = cb1[127].z / r0.w;
  r0.z = max(1.17549435e-038, r0.z);
  r0.y = r0.y / r0.z;
  r0.y = min(1, r0.y);
  r0.y = log2(r0.y);
  r0.y = cb1[127].w * r0.y;
  r0.y = exp2(r0.y);
  r0.y = max(cb1[136].x, r0.y);
  r0.y = cb1[139].z * r0.y;
  r0.x = r0.x ? r0.y : cb1[139].z;
  r0.y = -cb1[128].w + v1.y;
  r0.z = -cb1[128].w + -cb1[128].z;
  r0.z = 1 + r0.z;
  r0.z = max(9.99999975e-005, r0.z);
  r0.y = saturate(r0.y / r0.z);
  r0.z = cb1[128].x + -cb1[128].y;
  r0.y = r0.y * r0.z + cb1[128].y;
  r0.x = r0.x * r0.y;
  r0.y = cb1[139].y * r0.x;
  r0.y = cmp(r0.y < 0.941176474);
  if (r0.y != 0) {
    r0.yz = (uint2)v9.xy;
    bitmask.y = ((~(-1 << 2)) << 2) & 0xffffffff;  r0.y = (((uint)r0.y << 2) & bitmask.y) | ((uint)0 & ~bitmask.y);
    bitmask.y = ((~(-1 << 2)) << 0) & 0xffffffff;  r0.y = (((uint)r0.z << 0) & bitmask.y) | ((uint)r0.y & ~bitmask.y);
    r0.x = cb1[139].y * r0.x + -icb[r0.y+0].x;
    r0.x = cmp(r0.x < 0);
    // if (r0.x != 0) discard;  // character fade
  }
  r0.x = cmp(0.5 < cb1[156].w);
  if (r0.x != 0) {
    r0.x = cmp(0.5 < cb1[161].y);
    r0.xy = r0.xx ? v1.xy : v0.xy;
    r0.zw = r0.xy * cb1[44].xy + cb1[44].zw;
    r0.xy = r0.xy * cb1[103].xy + cb1[103].zw;
    r0.z = t1.Sample(s1_s, r0.zw).x;
    r0.x = t0.Sample(s0_s, r0.xy).x;
    r0.y = 1 + cb1[157].x;
    r0.y = cb1[157].y * r0.y + -cb1[157].x;
    r0.x = r0.z * r0.x + -r0.y;
    r0.x = -0.00100000005 + r0.x;
    r0.x = cmp(r0.x < 0);
    // if (r0.x != 0) discard;  // character fade (dissolve)
  }
  r0.x = cmp(v5.z < 0);
  if (r0.x != 0) discard;
  return;
}
