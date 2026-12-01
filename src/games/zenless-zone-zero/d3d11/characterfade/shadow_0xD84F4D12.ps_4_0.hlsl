// Agent shadow caster with the character fade: its dither and dissolve discards are commented out.
// Bound only while "Remove Character Fade" is on (addon.cpp).
// ---- Created with 3Dmigoto v1.3.16 on Sat Oct 24 20:56:41 2026
Texture2D<float4> t1 : register(t1);

Texture2D<float4> t0 : register(t0);

SamplerState s1_s : register(s1);

SamplerState s0_s : register(s0);

cbuffer cb0 : register(b0)
{
  float4 cb0[162];
}




// 3Dmigoto declarations
#define cmp -


void main(
  float4 v0 : TEXCOORD1,
  float2 v1 : TEXCOORD0,
  float4 v2 : SV_POSITION0,
  out float4 o0 : SV_Target0)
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

  r0.x = cmp(0.5 < cb0[156].w);
  if (r0.x != 0) {
    r0.x = cmp(0.5 < cb0[161].y);
    r0.yz = v0.xy * cb0[44].xy + cb0[44].zw;
    r0.yz = r0.xx ? v1.xy : r0.yz;
    r0.xw = r0.xx ? v0.zw : v0.xy;
    r0.xw = r0.xw * cb0[103].xy + cb0[103].zw;
    r1.xyzw = t1.Sample(s1_s, r0.yz).xyzw;
    r0.xyzw = t0.Sample(s0_s, r0.xw).xyzw;
    r0.y = 1 + cb0[157].x;
    r0.y = cb0[157].y * r0.y + -cb0[157].x;
    r0.x = r1.x * r0.x + -r0.y;
    r0.x = -0.00100000005 + r0.x;
    r0.x = cmp(r0.x < 0);
    // if (r0.x != 0) discard;  // character fade (dissolve)
  }
  r0.x = -cb0[128].w + v0.w;
  r0.y = -cb0[128].w + -cb0[128].z;
  r0.y = 1 + r0.y;
  r0.y = max(9.99999975e-005, r0.y);
  r0.x = saturate(r0.x / r0.y);
  r0.y = cb0[128].x + -cb0[128].y;
  r0.x = r0.x * r0.y + cb0[128].y;
  r0.y = cb0[139].z * r0.x;
  r0.z = cmp(0.5 < cb0[138].y);
  if (r0.z != 0) {
    r0.z = cmp(r0.y < 0.400000006);
    // if (r0.z != 0) discard;  // character fade
  } else {
    r0.y = cmp(r0.y < 0.941176474);
    if (r0.y != 0) {
      r0.yz = (uint2)v2.xy;
      r0.yz = (int2)r0.yz & int2(3,3);
      r0.y = (uint)r0.y << 2;
      r0.y = (int)r0.z + (int)r0.y;
      r0.x = cb0[139].z * r0.x + -icb[r0.y+0].x;
      r0.x = cmp(r0.x < 0);
      // if (r0.x != 0) discard;  // character fade
    }
  }
  o0.xyzw = float4(0,0,0,0);
  return;
}
