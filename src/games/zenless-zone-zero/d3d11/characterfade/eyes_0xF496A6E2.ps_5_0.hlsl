// Agent eyes with the character fade: its dither and dissolve discards are commented out.
// Bound only while "Remove Character Fade" is on (addon.cpp).
// ---- Created with 3Dmigoto v1.3.16 on Sat Oct 24 20:56:41 2026
Texture2D<float4> t7 : register(t7);

Texture2D<float4> t6 : register(t6);

Texture2D<float4> t5 : register(t5);

Texture2D<float4> t4 : register(t4);

Texture2D<float4> t3 : register(t3);

Texture2D<float4> t2 : register(t2);

struct t1_t {
  float val[32];
};
StructuredBuffer<t1_t> t1 : register(t1);

Texture2DArray<float4> t0 : register(t0);

SamplerState s3_s : register(s3);

SamplerState s2_s : register(s2);

SamplerComparisonState s1_s : register(s1);

SamplerState s0_s : register(s0);

cbuffer cb3 : register(b3)
{
  float4 cb3[109];
}

cbuffer cb2 : register(b2)
{
  float4 cb2[41];
}

cbuffer cb1 : register(b1)
{
  float4 cb1[27];
}

cbuffer cb0 : register(b0)
{
  float4 cb0[208];
}




// 3Dmigoto declarations
#define cmp -


void main(
  linear sample float4 v0 : TEXCOORD0,
  linear sample float4 v1 : TEXCOORD1,
  linear sample float3 v2 : TEXCOORD2,
  linear sample float w2 : TEXCOORD5,
  float4 v3 : TEXCOORD3,
  linear sample float4 v4 : TEXCOORD4,
  linear sample float4 v5 : TEXCOORD6,
  linear sample float4 v6 : TEXCOORD7,
  linear sample float3 v7 : TEXCOORD8,
  float4 v8 : SV_POSITION0,
  uint v9 : SV_IsFrontFace0,
  out float4 o0 : SV_Target0,
  out float4 o1 : SV_Target1,
  out float4 o2 : SV_Target2,
  out float4 o3 : SV_Target3)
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
  float4 r0,r1,r2,r3,r4,r5,r6,r7,r8,r9,r10,r11,r12;
  uint4 bitmask, uiDest;
  float4 fDest;

  r0.x = cb3[91].x * cb3[91].y;
  r0.x = cmp(r0.x < 0.941176474);
  if (r0.x != 0) {
    r0.xy = (uint2)v8.xy;
    bitmask.x = ((~(-1 << 2)) << 2) & 0xffffffff;  r0.x = (((uint)r0.x << 2) & bitmask.x) | ((uint)0 & ~bitmask.x);
    bitmask.x = ((~(-1 << 2)) << 0) & 0xffffffff;  r0.x = (((uint)r0.y << 0) & bitmask.x) | ((uint)r0.x & ~bitmask.x);
    r0.x = cb3[91].x * cb3[91].y + -icb[r0.x+0].x;
    r0.x = cmp(r0.x < 0);
    // if (r0.x != 0) discard;  // character fade
  }
  r0.xyzw = t3.SampleBias(s0_s, v0.xy, cb0[198].x).xyzw;
  r1.xyz = cb3[42].xyz * r0.xyz;
  r2.xyz = t4.SampleBias(s0_s, v0.zy, cb0[198].x).xyw;
  r2.xyz = saturate(r2.xyz);
  r1.w = cmp(0.5 < v6.y);
  r2.x = r1.w ? r2.x : v6.z;
  r2.w = cmp(0.400000006 < r2.y);
  r3.x = cmp(r2.y < 0.949999988);
  r2.w = r2.w ? r3.x : 0;
  r3.x = t4.SampleBias(s0_s, v0.xy, cb0[198].x).y;
  r3.x = saturate(r3.x);
  r2.y = r2.w ? r2.y : r3.x;
  r1.w = r1.w ? r2.z : 1;
  r2.z = dot(v2.xyz, v2.xyz);
  r2.z = rsqrt(r2.z);
  r3.xyz = v2.xyz * r2.zzz;
  r2.z = cmp(0.5 < cb3[91].w);
  r4.xy = cb3[92].xx * v0.xy;
  r4.xyz = t2.SampleBias(s0_s, r4.xy, cb0[198].x).xyz;
  r0.xyz = r0.xyz * cb3[42].xyz + r4.xyz;
  r0.xyz = float3(-0.5,-0.5,-0.5) + r0.xyz;
  r0.xyz = max(float3(0,0,0), r0.xyz);
  r0.xyz = r2.zzz ? r0.xyz : r1.xyz;
  r1.xyz = v5.xyz * r0.xyz;
  r0.w = v5.w * r0.w;
  r4.xyz = cb0[52].xyz + -v4.xyz;
  r2.z = dot(r4.xyz, r4.xyz);
  r2.w = sqrt(r2.z);
  r3.w = cmp(0 < asint(cb0[195].x));
  if (r3.w != 0) {
    r4.w = (int)cb2[2].z;
    r5.x = asint(cb0[195].x) + -1;
    r4.w = min((int)r5.x, (int)r4.w);
    r4.w = max(0, (int)r4.w);
    r5.x = t1[r4.w].val[0/4];
    r5.y = t1[r4.w].val[0/4+1];
    r5.z = t1[r4.w].val[0/4+2];
    r5.w = t1[r4.w].val[0/4+3];
    r6.x = t1[r4.w].val[16/4];
    r6.y = t1[r4.w].val[16/4+1];
    r6.z = t1[r4.w].val[16/4+2];
    r6.w = t1[r4.w].val[16/4+3];
    r7.y = t1[r4.w].val[32/4];
    r7.x = r6.w;
  } else {
    r7.xy = float2(0,0);
    r5.xyzw = float4(0,0,0,0);
    r6.xyz = float3(0,0,0);
  }
  r6.xyz = -v4.xyz + r6.xyz;
  r4.w = dot(r6.xyz, r6.xyz);
  r4.w = max(1.17549435e-038, r4.w);
  r6.w = rsqrt(r4.w);
  r5.w = r5.w * r5.w;
  r4.w = r4.w / r5.w;
  r4.w = 1 + -r4.w;
  r4.w = max(0, r4.w);
  r5.xyz = -cb0[196].xyz + r5.xyz;
  r5.xyz = r4.www * r5.xyz + cb0[196].xyz;
  r5.w = -1 + r4.w;
  r4.w = r4.w * r5.w + 1;
  r5.w = cmp(0.5 < cb0[21].x);
  if (r5.w != 0) {
    r5.w = cmp(0.99000001 < r1.w);
    r7.z = cmp(cb0[22].x < 0.5);
    r5.w = r5.w ? r7.z : 0;
    if (r5.w == 0) {
      r8.xyz = r3.xyz * cb3[89].zzz + v4.xyz;
      r8.xyz = -cb2[39].xyz + r8.xyz;
      r9.xyz = cb2[34].xyz * r8.yyy;
      r8.xyw = cb2[33].xyz * r8.xxx + r9.xyz;
      r8.xyz = cb2[35].xyz * r8.zzz + r8.xyw;
      r8.xyz = cb2[36].xyz + r8.xyz;
      r7.zw = r8.xy * cb2[38].xy + cb2[38].zw;
      r8.xy = -cb0[207].xy + r7.zw;
      r5.w = t7.SampleCmpLevelZero(s1_s, r8.xy, r8.z).x;
      r9.xyzw = cb0[207].xyxy * float4(-1,1,1,-1) + r7.zwzw;
      r8.x = t7.SampleCmpLevelZero(s1_s, r9.xy, r8.z).x;
      r5.w = r8.x + r5.w;
      r8.x = t7.SampleCmpLevelZero(s1_s, r9.zw, r8.z).x;
      r5.w = r8.x + r5.w;
      r8.xy = cb0[207].xy + r7.zw;
      r8.x = t7.SampleCmpLevelZero(s1_s, r8.xy, r8.z).x;
      r5.w = r8.x + r5.w;
      r9.xyzw = cb0[207].xyxy * float4(-1.41421294,0,1.41421294,0) + r7.zwzw;
      r8.x = t7.SampleCmpLevelZero(s1_s, r9.xy, r8.z).x;
      r5.w = r8.x + r5.w;
      r8.x = t7.SampleCmpLevelZero(s1_s, r9.zw, r8.z).x;
      r5.w = r8.x + r5.w;
      r9.xyzw = cb0[207].xyxy * float4(0,-1.41421294,0,1.41421294) + r7.zwzw;
      r8.x = t7.SampleCmpLevelZero(s1_s, r9.xy, r8.z).x;
      r5.w = r8.x + r5.w;
      r8.x = t7.SampleCmpLevelZero(s1_s, r9.zw, r8.z).x;
      r5.w = r8.x + r5.w;
      r7.z = t7.SampleCmpLevelZero(s1_s, r7.zw, r8.z).x;
      r5.w = r7.z + r5.w;
      r7.z = cb3[108].y + -r1.w;
      r7.z = max(cb0[22].x, r7.z);
      r5.w = r5.w * 0.111100003 + -1;
      r5.w = r7.z * r5.w + 1;
    } else {
      r5.w = 1;
    }
    r5.w = -1 + r5.w;
    r5.w = cb2[37].x * r5.w;
    r8.xyz = -cb1[20].xyz + v4.xyz;
    r9.xyz = -cb1[21].xyz + v4.xyz;
    r10.xyz = -cb1[22].xyz + v4.xyz;
    r11.xyz = -cb1[23].xyz + v4.xyz;
    r8.x = dot(r8.xyz, r8.xyz);
    r8.y = dot(r9.xyz, r9.xyz);
    r8.z = dot(r10.xyz, r10.xyz);
    r8.w = dot(r11.xyz, r11.xyz);
    r8.xyzw = cmp(r8.xyzw < cb1[24].xyzw);
    r9.xyzw = r8.xyzw ? float4(1,1,1,1) : 0;
    r8.xyz = r8.xyz ? float3(-1,-1,-1) : float3(-0,-0,-0);
    r8.xyz = r9.yzw + r8.xyz;
    r9.yzw = max(float3(0,0,0), r8.xyz);
    r7.z = dot(r9.xyzw, float4(4,3,2,1));
    r8.z = 4 + -r7.z;
    r7.z = (uint)r8.z;
    r7.z = (uint)r7.z << 2;
    r9.xyz = cb1[r7.z+1].xyz * v4.yyy;
    r9.xyz = cb1[r7.z+0].xyz * v4.xxx + r9.xyz;
    r9.xyz = cb1[r7.z+2].xyz * v4.zzz + r9.xyz;
    r9.xyz = cb1[r7.z+3].xyz + r9.xyz;
    r7.zw = float2(1024,1024) * r9.xy;
    r7.zw = frac(r7.zw);
    r7.z = dot(r7.zw, float2(12.9898005,78.2330017));
    r7.z = sin(r7.z);
    r7.z = 43758.5469 * r7.z;
    r7.z = frac(r7.z);
    sincos(r7.z, r10.x, r11.x);
    r12.xyzw = float4(1.29999995,1.29999995,1.29999995,1.29999995) * cb1[26].xxyy;
    r10.xz = r10.xx;
    r10.yw = r11.xx;
    r10.xyzw = r10.xyzw * r12.xyzw;
    r11.xyzw = float4(-0.172399998,-0.978299975,-0.978299975,0.172399998) * r10.xyzw;
    r7.zw = r11.xz + r11.yw;
    r8.xy = r7.zw + r9.xy;
    r7.z = t0.SampleCmpLevelZero(s1_s, r8.xyz, r9.z).x;
    r11.xyzw = float4(0.87470001,0.484600008,0.484600008,-0.87470001) * r10.xyzw;
    r11.xy = r11.xz + r11.yw;
    r8.xy = r11.xy + r9.xy;
    r7.w = t0.SampleCmpLevelZero(s1_s, r8.xyz, r9.z).x;
    r7.z = r7.z + r7.w;
    r11.xyzw = float4(-0.968299985,-0.0373999998,-0.0373999998,0.968299985) * r10.xyzw;
    r11.xy = r11.xz + r11.yw;
    r8.xy = r11.xy + r9.xy;
    r7.w = t0.SampleCmpLevelZero(s1_s, r8.xyz, r9.z).x;
    r7.z = r7.z + r7.w;
    r11.xyzw = float4(0.278299987,0.41960001,0.41960001,-0.278299987) * r10.xyzw;
    r11.xy = r11.xz + r11.yw;
    r8.xy = r11.xy + r9.xy;
    r7.w = t0.SampleCmpLevelZero(s1_s, r8.xyz, r9.z).x;
    r7.z = r7.z + r7.w;
    r11.xyzw = float4(-0.150700003,0.839100003,0.839100003,-0.150700003) * r10.xyzw;
    r11.xy = r11.xz + r11.yw;
    r8.xy = r11.xy + r9.xy;
    r7.w = t0.SampleCmpLevelZero(s1_s, r8.xyz, r9.z).x;
    r7.z = r7.z + r7.w;
    r11.xyzw = float4(-0.641700029,0.479299992,0.479299992,-0.641700029) * r10.xyzw;
    r11.xy = r11.xz + r11.yw;
    r8.xy = r11.xy + r9.xy;
    r7.w = t0.SampleCmpLevelZero(s1_s, r8.xyz, r9.z).x;
    r7.z = r7.z + r7.w;
    r11.xyzw = float4(0.577899992,-0.816100001,-0.816100001,0.577899992) * r10.xyzw;
    r11.xy = r11.xz + r11.yw;
    r8.xy = r11.xy + r9.xy;
    r7.w = t0.SampleCmpLevelZero(s1_s, r8.xyz, r9.z).x;
    r7.z = r7.z + r7.w;
    r11.xyzw = float4(-0.540899992,-0.458799988,-0.458799988,0.540899992) * r10.xyzw;
    r11.xy = r11.xz + r11.yw;
    r8.xy = r11.xy + r9.xy;
    r7.w = t0.SampleCmpLevelZero(s1_s, r8.xyz, r9.z).x;
    r7.z = r7.z + r7.w;
    r11.xyzw = float4(0.704400003,-0.1919,-0.1919,0.704400003) * r10.xyzw;
    r11.xy = r11.xz + r11.yw;
    r8.xy = r11.xy + r9.xy;
    r7.w = t0.SampleCmpLevelZero(s1_s, r8.xyz, r9.z).x;
    r7.z = r7.z + r7.w;
    r11.xyzw = float4(0.105300002,-0.446399987,-0.446399987,0.105300002) * r10.xyzw;
    r11.xy = r11.xz + r11.yw;
    r8.xy = r11.xy + r9.xy;
    r7.w = t0.SampleCmpLevelZero(s1_s, r8.xyz, r9.z).x;
    r7.z = r7.z + r7.w;
    r10.xyzw = float4(-0.206599995,0.0661000013,0.0661000013,-0.206599995) * r10.xyzw;
    r10.xy = r10.xz + r10.yw;
    r8.xy = r10.xy + r9.xy;
    r7.w = t0.SampleCmpLevelZero(s1_s, r8.xyz, r9.z).x;
    r7.z = r7.z + r7.w;
    r7.z = cb1[25].x * r7.z;
    r7.w = 1 + -cb1[25].x;
    r7.z = r7.z * 0.0908999965 + r7.w;
    r7.w = cmp(0 >= r9.z);
    r8.x = cmp(r9.z >= 1);
    r7.w = (int)r7.w | (int)r8.x;
    r7.z = r7.w ? 1 : r7.z;
    r7.w = 1 + -r7.x;
    r7.x = cb2[40].y * r7.w + r7.x;
    r7.x = r7.z * r7.x;
    r7.y = saturate(r7.y * 2 + -1);
    r7.z = cb0[196].w * r7.y;
    r7.w = cmp(0.5 < cb2[37].x);
    r5.w = r7.y * r5.w + 1;
    r5.w = min(1, r5.w);
    r5.w = r7.w ? r5.w : 1;
    r5.w = r5.w * r7.x;
    r7.x = 1 + -cb3[88].w;
    r7.x = r5.w * cb3[88].w + r7.x;
    r7.y = cb3[88].w * r7.z;
    r7.z = -r7.z * cb3[88].w + 1;
    r5.w = r5.w * r7.y + r7.z;
  } else {
    r7.x = 1;
    r5.w = 1;
  }
  r7.y = saturate(2.5 * cb2[1].w);
  r7.z = 1 + -r7.y;
  r5.w = r7.z * r5.w + r7.y;
  r5.xyz = float3(-0.800000012,-0.800000012,-0.800000012) + r5.xyz;
  r5.xyz = cb3[42].www * r5.xyz + float3(0.800000012,0.800000012,0.800000012);
  r2.z = rsqrt(r2.z);
  r4.xyz = r4.xyz * r2.zzz;
  r6.xyz = r6.xyz * r6.www + -r4.xyz;
  r4.xyz = cb3[42].www * r6.xyz + r4.xyz;
  r2.z = cmp(cb2[3].w != 0.000000);
  r6.x = dot(cb2[3].xyz, v4.xyz);
  r6.x = saturate(-cb2[3].w + r6.x);
  r6.yzw = cb0[15].xyz * r5.xyz;
  r7.yzw = cb0[15].xyz + r5.xyz;
  r7.yzw = -r5.xyz * cb0[15].xyz + r7.yzw;
  r6.yzw = cb0[15].www * r7.yzw + r6.yzw;
  r6.yzw = r6.yzw + -r5.xyz;
  r6.xyz = r6.xxx * r6.yzw + r5.xyz;
  r5.xyz = r2.zzz ? r6.xyz : r5.xyz;
  r2.z = -0.5 + r2.y;
  r2.z = saturate(2.5 * r2.z);
  r6.x = 0.0250000004 + -cb3[89].y;
  r2.z = r2.z * r6.x + cb3[89].y;
  r6.x = cmp(0.949999988 >= r2.y);
  r6.x = r6.x ? 1.000000 : 0;
  r2.z = r6.x * r2.z;
  r2.y = cmp(r2.y >= 0.400000006);
  r2.y = r2.y ? 1.000000 : 0;
  r2.y = r2.z * r2.y;
  r2.y = max(9.99999975e-006, r2.y);
  r6.yw = rcp(r2.yy);
  r2.x = r2.x * 1.20000005 + -0.600000024;
  r2.z = r2.y * 4 + 1;
  r2.x = r2.x / r2.z;
  r8.x = 0.600000024 + r2.x;
  r8.y = r8.x + -r2.y;
  r8.z = -r2.y * 2 + r8.x;
  r9.xyzw = abs(v0.wwww) + -r8.xyyz;
  r6.xz = -r6.ww;
  r6.xyzw = saturate(r9.xyzw * r6.xyzw);
  r8.w = -0.125 + r8.z;
  r2.xy = abs(v0.ww) + -r8.zw;
  r8.zw = saturate(float2(-8,8) * r2.xy);
  r2.x = r7.x + -r5.w;
  r2.x = cb2[40].y * r2.x + r5.w;
  r2.y = saturate(r2.x * -2 + 1);
  if (r3.w != 0) {
    r2.z = (int)cb2[2].z;
    r5.w = asint(cb0[195].x) + -1;
    r2.z = min((int)r5.w, (int)r2.z);
    r2.z = max(0, (int)r2.z);
    r2.z = t1[r2.z].val[32/4];
  } else {
    r2.z = 0;
  }
  r2.y = r2.y * r2.z;
  r8.x = min(r6.x, r6.w);
  r8.y = min(r8.w, r6.z);
  if (r3.w != 0) {
    r2.z = (int)cb2[2].z;
    r5.w = asint(cb0[195].x) + -1;
    r2.z = min((int)r5.w, (int)r2.z);
    r2.z = max(0, (int)r2.z);
    r2.z = t1[r2.z].val[52/4];
  } else {
    r2.z = 0;
  }
  r5.w = r2.y * r2.z;
  r6.x = -r6.y * r5.w + r6.y;
  if (r3.w != 0) {
    r6.z = (int)cb2[2].z;
    r6.w = asint(cb0[195].x) + -1;
    r6.z = min((int)r6.z, (int)r6.w);
    r6.z = max(0, (int)r6.z);
    r6.z = t1[r6.z].val[52/4];
  } else {
    r6.z = 0;
  }
  r2.y = -r2.y * r2.z + r6.z;
  r2.z = cmp(0.5 < cb2[40].y);
  r6.z = -1 + r2.y;
  r6.z = cb0[196].w * r6.z + 1;
  r2.y = r2.z ? r6.z : r2.y;
  r7.xyz = r8.xyz * r2.yyy;
  if (r3.w != 0) {
    r2.y = (int)cb2[2].z;
    r6.z = asint(cb0[195].x) + -1;
    r2.y = min((int)r6.z, (int)r2.y);
    r2.y = max(0, (int)r2.y);
    r2.y = t1[r2.y].val[28/4];
  } else {
    r2.y = 0;
  }
  r8.xyz = -r7.xyz * r2.yyy + r8.xyz;
  r6.z = r8.x + r8.y;
  r6.z = r6.z + r8.z;
  r5.w = r6.y * r5.w + r6.z;
  r6.y = -r6.x * v6.x + r6.x;
  r6.z = max(9.99999975e-006, cb3[89].y);
  r6.w = rcp(r6.z);
  r3.x = dot(r3.xyz, r4.xyz);
  r3.z = 1 + r3.x;
  r7.w = 3 * r4.y;
  r7.w = min(1, r7.w);
  r3.y = -r7.w * 0.5 + r3.y;
  r3.y = saturate(1.5 + r3.y);
  r8.xyz = r3.zzz * r3.yyy + float3(-1,-0.666700006,-1.33329999);
  r9.x = 3 * r8.x;
  r3.yz = float2(1.5,4.5) * r6.zz;
  r9.yz = r8.xx * float2(3,3) + -r3.yz;
  r9.xyz = float3(3,1,-1) + r9.xyz;
  r3.y = -r6.z * 3 + 2;
  r9.xyw = r9.xyz / r3.yyy;
  r10.xyz = float3(1,1,1) + -r9.xyw;
  r8.xyz = r6.www * r8.yzz + float3(0.5,0.5,-0.5);
  r11.xyz = float3(1,1,1) + -r8.xyz;
  r12.yw = min(r11.xy, r9.xy);
  r9.xz = min(r10.yz, r8.xz);
  r12.x = r10.x;
  r12.z = r9.x;
  r12.xyz = saturate(r12.xyz);
  r9.y = saturate(min(r11.z, r8.y));
  r9.x = saturate(r12.w);
  r9.zw = saturate(r9.zw);
  r8.xyzw = r2.xxxx * float4(2,2,-2,-2) + float4(0,-1,1,2);
  r8.x = saturate(min(r8.x, r8.w));
  r8.yz = saturate(r8.yz);
  if (r2.z != 0) {
    if (r3.w != 0) {
      r2.x = (int)cb2[2].z;
      r2.z = asint(cb0[195].x) + -1;
      r2.x = min((int)r2.x, (int)r2.z);
      r2.x = max(0, (int)r2.x);
      r2.x = t1[r2.x].val[32/4];
    } else {
      r2.x = 0;
    }
    r2.x = cb0[196].w * r2.x;
    r3.y = r8.x * r2.x;
    r6.zw = -r8.zx * r2.xx + r8.zx;
    r2.z = r6.z + r6.w;
    r3.z = r8.y + r2.z;
    if (r3.w != 0) {
      r2.z = (int)cb2[2].z;
      r6.z = asint(cb0[195].x) + -1;
      r2.z = min((int)r6.z, (int)r2.z);
      r2.z = max(0, (int)r2.z);
      r2.z = t1[r2.z].val[28/4];
    } else {
      r2.z = 0;
    }
    r8.xy = r3.yz * r2.zz;
    r3.yz = -r3.yz * r2.zz + r3.yz;
    r2.z = r3.y + r3.z;
    r8.z = r8.z * r2.x + r2.z;
  } else {
    if (r3.w != 0) {
      r2.x = (int)cb2[2].z;
      r2.z = asint(cb0[195].x) + -1;
      r2.x = min((int)r2.x, (int)r2.z);
      r2.x = max(0, (int)r2.x);
      r2.x = t1[r2.x].val[32/4];
    } else {
      r2.x = 0;
    }
    r8.xz = r8.xz * r2.xx;
  }
  r2.x = 1 + -r12.x;
  r2.x = r2.x + -r12.y;
  r2.x = r2.x + -r12.z;
  r2.x = r8.z * r2.x + r12.z;
  r2.z = r8.x + r8.y;
  r3.yz = r9.xy * r2.zz;
  r2.z = r9.z + r9.w;
  r2.z = r2.z * r8.x + r3.z;
  r6.zw = r9.zw * r8.yy;
  r3.z = v6.x * r12.x;
  r7.w = -r12.x * v6.x + r12.x;
  r7.w = r12.y + r7.w;
  r7.x = r7.x * r2.y + -r2.z;
  r2.z = r1.w * r7.x + r2.z;
  r7.xy = r7.yz * r2.yy + -r6.zw;
  r6.zw = r1.ww * r7.xy + r6.zw;
  r2.y = r6.x * v6.x + -r3.z;
  r2.y = r1.w * r2.y + r3.z;
  r3.z = -r7.w + r6.y;
  r3.z = r1.w * r3.z + r7.w;
  r5.w = r5.w + -r2.x;
  r2.x = r1.w * r5.w + r2.x;
  r1.w = r1.w * -r3.y + r3.y;
  r2.w = 0.437249988 * r2.w;
  r2.w = min(1, r2.w);
  r6.x = r2.w * cb2[1].w + -r2.w;
  r6.y = -r2.w * cb2[1].w + r2.w;
  r6.xy = float2(1,-1) + r6.xy;
  r6.xy = cb3[88].zz * r6.xy + float2(0,1);
  r7.xyz = float3(6.10351563e-005,6.10351563e-005,6.10351563e-005) + cb3[44].xyz;
  r2.w = r7.x + r7.y;
  r2.w = r2.w + r7.z;
  r2.w = 0.333330005 * r2.w;
  r8.xyz = saturate(r7.xyz / r2.www);
  r7.xyz = r7.xyz * r6.yyy;
  r7.xyz = r8.xyz * r6.xxx + r7.xyz;
  r8.xyz = float3(6.10351563e-005,6.10351563e-005,6.10351563e-005) + cb3[45].xyz;
  r2.w = r8.x + r8.y;
  r2.w = r2.w + r8.z;
  r2.w = 0.333330005 * r2.w;
  r9.xyz = saturate(r8.xyz / r2.www);
  r8.xyz = r8.xyz * r6.yyy;
  r8.xyz = r9.xyz * r6.xxx + r8.xyz;
  r9.xyz = cb0[3].xyz * r7.xyz;
  r7.xyz = cb0[4].xyz * r7.xyz;
  r10.xyz = cb0[5].xyz * r8.xyz;
  r8.xyz = cb0[8].xyz * r8.xyz;
  r2.w = max(r5.x, r5.y);
  r2.w = max(r2.w, r5.z);
  r3.y = cmp(r2.w == 0.000000);
  r5.w = max(0.00999999978, r2.w);
  r5.w = rcp(r5.w);
  r3.y = r3.y ? 0 : r5.w;
  if (r3.w != 0) {
    r5.w = (int)cb2[2].z;
    r6.x = asint(cb0[195].x) + -1;
    r5.w = min((int)r6.x, (int)r5.w);
    r5.w = max(0, (int)r5.w);
    r5.w = t1[r5.w].val[32/4];
  } else {
    r5.w = 0;
  }
  r6.x = 1 + -r4.w;
  r4.w = r5.w * r6.x + r4.w;
  r11.xyz = r5.xyz * r4.www;
  r2.w = cmp(1 < r2.w);
  r2.w = r2.w ? r3.y : 1;
  r12.xyz = r11.xyz * r2.www;
  r10.xyz = r10.xyz * r3.zzz;
  r8.xyz = r8.xyz * r2.yyy + r10.xyz;
  r2.xyw = r7.xyz * r2.xxx + r8.xyz;
  r2.xyw = r9.xyz * r1.www + r2.xyw;
  r6.xyz = cb0[6].xyz * r6.zzz;
  r6.xyz = cb0[7].xyz * r2.zzz + r6.xyz;
  r6.xyz = r6.xyz + r6.www;
  r6.xyz = r11.xyz * r6.xyz;
  r2.xyz = r12.xyz * r2.xyw + r6.xyz;
  r2.xyz = r2.xyz + -r5.xyz;
  r2.xyz = cb3[42].www * r2.xyz + r5.xyz;
  r1.w = dot(r1.xyz, float3(0.289999992,0.600000024,0.109999999));
  r1.w = r1.w * 0.287499994 + 1.4375;
  r2.w = dot(r4.xyz, v2.xyz);
  r3.y = r2.w + -r3.x;
  r3.y = saturate(-r3.y * 3 + 1);
  r3.z = r3.y + r3.y;
  r3.y = sqrt(r3.y);
  r3.y = r3.z * r3.y;
  r3.y = min(1, r3.y);
  r3.z = r3.x * 0.5 + 0.5;
  r3.x = saturate(r3.x);
  r3.y = r3.z * r3.y + -r3.x;
  r3.x = r3.y * 0.5 + r3.x;
  r2.w = saturate(r2.w);
  r3.y = max(r1.y, r1.z);
  r3.y = max(r3.y, r1.x);
  r3.z = cmp(1 < r3.y);
  r4.xyz = r1.xyz / r3.yyy;
  r4.xyz = r3.zzz ? r4.xyz : r1.xyz;
  r3.y = 1 + -r1.w;
  r1.w = r3.x * r3.y + r1.w;
  r3.xyz = log2(r4.xyz);
  r3.xyz = r3.xyz * r1.www;
  r3.xyz = exp2(r3.xyz);
  r0.xyz = -r0.xyz * v5.xyz + r3.xyz;
  r0.xyz = r0.xyz * float3(0.5,0.5,0.5) + r1.xyz;
  r1.xyz = r3.xyz + -r0.xyz;
  r0.xyz = r2.www * r1.xyz + r0.xyz;
  r1.xyz = float3(0.959999979,0.959999979,0.959999979) * r0.xyz;
  r3.xyz = cb0[2].xyz + r2.xyz;
  r3.xyz = v7.xyz + r3.xyz;
  r1.w = dot(r3.xyz, float3(0.212672904,0.715152204,0.0721750036));
  r2.w = cb0[19].y + -cb0[19].x;
  r3.x = 1 / r2.w;
  r3.y = -cb0[19].x * r3.x + 1;
  r3.x = r1.w * r3.x + r3.y;
  r3.x = rcp(r3.x);
  r2.w = -r2.w * r3.x + cb0[19].y;
  r3.x = cmp(r1.w < cb0[19].x);
  r2.w = r3.x ? r1.w : r2.w;
  r1.w = 9.99999975e-005 + r1.w;
  r1.w = r2.w / r1.w;
  r2.xyz = r2.xyz * r1.www;
  r3.xyz = v7.xyz * r1.www;
  r3.xyz = r3.xyz * r1.xyz;
  r1.xyz = r1.xyz * r2.xyz + r3.xyz;
  if (r3.w != 0) {
    r2.x = (int)cb2[2].z;
    r2.y = asint(cb0[195].x) + -1;
    r2.x = min((int)r2.x, (int)r2.y);
    r2.x = max(0, (int)r2.x);
    r2.x = t1[r2.x].val[112/4];
    r2.y = t1[r2.x].val[112/4+1];
    r2.z = t1[r2.x].val[112/4+2];
  } else {
    r2.xyz = float3(0,0,0);
  }
  r2.w = cmp(0.5 < cb0[22].y);
  r2.xyz = r2.www ? float3(0.0500000007,0.0500000007,0.0500000007) : r2.xyz;
  r0.xyz = r1.www * r0.xyz;
  r0.xyz = r2.xyz * r0.xyz + r1.xyz;
  r1.x = dot(r0.xyz, float3(0.298999995,0.587000012,0.114));
  r0.xyz = -r1.xxx + r0.xyz;
  r0.xyz = cb3[25].xxx * r0.xyz + r1.xxx;
  r0.xyz = float3(-0.5,-0.5,-0.5) + r0.xyz;
  r0.xyz = cb3[25].yyy * r0.xyz + float3(0.5,0.5,0.5);
  r0.xyz = max(float3(0,0,0), r0.xyz);
  r1.x = cb3[101].y * cb3[13].w;
  r1.yzw = cb3[13].xyz + -r0.xyz;
  r1.xyz = r1.xxx * r1.yzw + r0.xyz;
  r0.x = cmp(0.5 < cb3[99].y);
  if (r0.x != 0) {
    r0.x = cmp(0.5 < cb3[103].w);
    r0.xy = r0.xx ? v1.xy : v0.xy;
    r2.xy = r0.xy * cb3[28].xy + cb3[28].zw;
    r0.xy = r0.xy * cb3[58].xy + cb3[58].zw;
    r0.z = t6.Sample(s3_s, r2.xy).x;
    r0.x = t5.Sample(s2_s, r0.xy).x;
    r0.y = 1 + cb3[99].z;
    r0.y = cb3[99].w * r0.y + -cb3[99].z;
    r0.x = r0.z * r0.x + -r0.y;
    r0.y = -0.00100000005 + r0.x;
    r0.y = cmp(r0.y < 0);
    // if (r0.y != 0) discard;  // character fade (dissolve)
    r0.x = cmp(r0.x < cb3[99].z);
    r0.y = cb3[56].x + cb3[56].y;
    r2.w = cb3[56].z + r0.y;
    r2.xyz = cb3[56].xyz;
    r1.w = 0;
    r1.xyzw = r0.xxxx ? r2.xyzw : r1.xyzw;
  } else {
    r1.w = 0;
  }
  r0.x = cmp(0.5 < cb0[182].w);
  r0.y = r0.x ? abs(v4.y) : v4.y;
  r0.xz = v4.xz;
  r2.xyz = -cb0[52].xyz + r0.xyz;
  r2.w = dot(r2.xyz, r2.xyz);
  r2.w = sqrt(r2.w);
  r3.x = max(0.00999999978, r2.w);
  r2.xyz = r2.xyz / r3.xxx;
  r2.x = dot(r2.xyz, cb0[28].xyz);
  r3.xy = -cb0[175].xy;
  r3.z = -cb0[176].y;
  r3.w = -cb0[177].y;
  r2.z = r3.x + r2.w;
  r2.z = max(0, r2.z);
  r2.z = min(cb0[176].x, r2.z);
  r2.y = r2.y * r2.z;
  r3.x = cmp(cb0[177].x >= cb0[178].x);
  r4.x = cmp(cb0[171].w < 9.99999975e-005);
  r3.x = (int)r3.x | (int)r4.x;
  r4.x = cb0[178].x + -cb0[177].x;
  r4.x = max(9.99999975e-005, r4.x);
  r4.x = 5 / r4.x;
  r4.y = -cb0[177].x + cb0[52].y;
  r4.y = r4.y * r4.x;
  r2.y = r4.x * r2.y;
  r4.x = cmp(abs(r2.y) < 0.00999999978);
  r4.y = -1.44269502 * r4.y;
  r4.y = exp2(r4.y);
  r4.z = -1.44269502 * r2.y;
  r4.z = exp2(r4.z);
  r4.z = 1 + -r4.z;
  r4.z = r4.y * r4.z;
  r2.y = r4.z / r2.y;
  r2.y = r4.x ? r4.y : r2.y;
  r2.y = -r2.z * r2.y;
  r2.y = cb0[171].w * r2.y;
  r2.y = 0.0500000007 * r2.y;
  r4.x = cb0[171].x * r2.y;
  r4.y = cb0[172].x * r2.y;
  r4.z = cb0[173].x * r2.y;
  r4.xyz = float3(1.44269502,1.44269502,1.44269502) * r4.xyz;
  r4.xyz = exp2(r4.xyz);
  r4.xyz = min(float3(1,1,1), r4.xyz);
  r4.xyz = r3.xxx ? float3(1,1,1) : r4.xyz;
  r2.y = saturate(0.0078125 * r2.z);
  r5.x = 0.5 * cb0[171].z;
  r5.y = 0.5 * cb0[172].z;
  r5.z = 0.5 * cb0[173].z;
  r2.z = -cb0[174].z * cb0[174].z + 1;
  r3.x = cb0[174].z * cb0[174].z + 1;
  r2.x = dot(r2.xx, cb0[174].zz);
  r2.x = r3.x + -r2.x;
  r2.x = max(6.10351563e-005, r2.x);
  r2.x = log2(r2.x);
  r2.x = 1.5 * r2.x;
  r2.x = exp2(r2.x);
  r2.x = 12.566371 * r2.x;
  r2.x = r2.z / r2.x;
  r5.xyz = r5.xyz * r2.xxx;
  r6.x = 0.198943675 * cb0[171].y;
  r6.y = 0.198943675 * cb0[172].y;
  r6.z = 0.198943675 * cb0[173].y;
  r7.xyz = float3(1,1,1) + -r4.xyz;
  r7.xyz = cb0[172].www * r7.xyz;
  r2.xyz = r5.xyz * r2.yyy + r6.xyz;
  r2.xyz = r7.xyz * r2.xyz;
  r2.xyz = cb0[29].www * r2.xyz;
  r2.xyz = float3(3.14159274,3.14159274,3.14159274) * r2.xyz;
  r3.x = cb0[182].x + cb0[182].y;
  r3.x = cmp(0 < r3.x);
  r4.w = -cb0[181].z + r0.y;
  r5.x = cb0[182].z + -cb0[181].z;
  r4.w = r4.w / r5.x;
  r5.x = -cb0[180].z * 0.5 + cb0[179].z;
  r5.x = -r5.x + r0.y;
  r5.x = saturate(r5.x / cb0[180].z);
  r5.y = cb0[182].x + -cb0[182].y;
  r5.y = r5.x * r5.y + cb0[182].y;
  r5.y = 0.0500000007 * r5.y;
  r5.z = -cb0[179].w + r2.w;
  r5.z = max(0, r5.z);
  r5.z = min(cb0[180].w, r5.z);
  r4.w = -1.44269502 * r4.w;
  r4.w = exp2(r4.w);
  r4.w = -r4.w * r5.y;
  r4.w = r4.w * r5.z;
  r4.w = 1.44269502 * r4.w;
  r4.w = exp2(r4.w);
  r4.w = min(1, r4.w);
  r5.y = -cb0[180].w + r2.w;
  r5.z = cb0[181].w + -cb0[180].w;
  r5.y = saturate(r5.y / r5.z);
  r5.z = 1 + -r4.w;
  r4.w = r5.y * r5.z + r4.w;
  r6.x = cb0[179].x + -cb0[179].y;
  r6.y = cb0[180].x + -cb0[180].y;
  r6.z = cb0[181].x + -cb0[181].y;
  r7.x = cb0[179].y;
  r7.y = cb0[180].y;
  r7.z = cb0[181].y;
  r5.xyz = r5.xxx * r6.xyz + r7.xyz;
  r5.w = 1 + -r4.w;
  r5.xyz = r5.xyz * r5.www;
  r6.xyz = r4.xyz * r4.www;
  r5.xyz = r2.xyz * r4.www + r5.xyz;
  r4.xyz = r3.xxx ? r6.xyz : r4.xyz;
  r2.xyz = r3.xxx ? r5.xyz : r2.xyz;
  r3.x = cmp(0 < cb0[175].w);
  r4.w = cmp(0 < cb0[178].y);
  r3.x = r3.x ? r4.w : 0;
  r4.w = 1 + -cb0[176].w;
  r5.x = cb0[178].y * r4.w;
  r5.y = cb0[178].y + cb0[178].y;
  r3.yzw = r3.yzw + r0.xyz;
  r0.x = dot(r3.yzw, r3.yzw);
  r0.x = sqrt(r0.x);
  r0.z = r5.x * -2 + r5.y;
  r0.x = -cb0[178].y * r4.w + r0.x;
  r0.z = 1 / r0.z;
  r0.x = saturate(r0.x * r0.z);
  r0.z = r0.x * -2 + 3;
  r0.x = r0.x * r0.x;
  r0.x = -r0.z * r0.x + 1;
  r0.x = cb0[175].w * r0.x;
  r0.z = 1 + -cb0[178].z;
  r3.yzw = r0.zzz + -r4.xyz;
  r3.yzw = r0.xxx * r3.yzw + r4.xyz;
  r5.x = cb0[175].z + -r2.x;
  r5.y = cb0[176].z + -r2.y;
  r5.z = cb0[177].z + -r2.z;
  r5.xyz = r0.xxx * r5.xyz + r2.xyz;
  r3.yzw = r3.xxx ? r3.yzw : r4.xyz;
  r2.xyz = r3.xxx ? r5.xyz : r2.xyz;
  r0.x = cmp(cb0[183].x >= 0.5);
  if (r0.x != 0) {
    r0.x = saturate(dot(r3.yzw, float3(0.298999995,0.587000012,0.114)));
    r0.x = 1 + -r0.x;
    r0.z = saturate(cb0[185].y);
    r4.xy = max(float2(0.00999999978,9.99999975e-005), cb0[186].xy);
    r0.x = saturate(cb0[184].x + -r0.x);
    r3.x = cmp(9.99999975e-005 < r0.x);
    r0.y = -cb0[183].y + r0.y;
    r4.z = cb0[184].y + -cb0[183].y;
    r4.z = max(9.99999975e-005, r4.z);
    r0.y = saturate(r0.y / r4.z);
    r0.y = 1 + -r0.y;
    r0.y = log2(r0.y);
    r0.y = r4.x * r0.y;
    r0.y = exp2(r0.y);
    r0.y = min(r0.y, r0.z);
    r0.z = r4.y * -r2.w;
    r0.z = 1.44269502 * r0.z;
    r0.z = exp2(r0.z);
    r0.z = 1 + -r0.z;
    r0.y = r0.y * r0.z;
    r0.y = min(cb0[185].x, r0.y);
    r0.x = min(r0.y, r0.x);
    r0.y = 1 + -r0.x;
    r0.y = min(1, r0.y);
    r4.x = cb0[183].z * r0.x;
    r4.y = cb0[184].z * r0.x;
    r4.z = cb0[185].z * r0.x;
    r5.xyz = r3.yzw * r0.yyy;
    r0.xyz = r2.xyz * r0.yyy + r4.xyz;
    r3.yzw = r3.xxx ? r5.xyz : r3.yzw;
    r2.xyz = r3.xxx ? r0.xyz : r2.xyz;
  }
  r0.xyz = r1.xyz * r3.yzw + r2.xyz;
  r1.x = cmp(cb0[56].z < 0.999000013);
  r1.y = dot(r0.xyz, float3(0.212672904,0.715152204,0.0721750036));
  r2.xyz = -r1.yyy + r0.xyz;
  r2.xyz = cb0[56].zzz * r2.xyz + r1.yyy;
  r0.xyz = r1.xxx ? r2.xyz : r0.xyz;
  o0.xyz = r0.xyz * r0.www;
  o1.w = 0.333299994 * r1.w;
  o0.w = r0.w;
  o1.xyz = float3(0,0,0);
  o2.xyzw = float4(0,0,0,0);
  o3.xyzw = float4(0.5,0.5,0.5,1);
  return;
}
