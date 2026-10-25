// Agent face outline, close with the character fade: its dither and dissolve discards are commented out.
// Bound only while "Remove Character Fade" is on (addon.cpp).
// ---- Created with 3Dmigoto v1.3.16 on Sat Oct 24 20:56:41 2026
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

SamplerState s4_s : register(s4);

SamplerState s3_s : register(s3);

SamplerComparisonState s2_s : register(s2);

SamplerState s1_s : register(s1);

SamplerState s0_s : register(s0);

cbuffer cb4 : register(b4)
{
  float4 cb4[131];
}

cbuffer cb3 : register(b3)
{
  float4 cb3[41];
}

cbuffer cb2 : register(b2)
{
  float4 cb2[27];
}

cbuffer cb1 : register(b1)
{
  float4 cb1[29];
}

cbuffer cb0 : register(b0)
{
  float4 cb0[209];
}




// 3Dmigoto declarations
#define cmp -


void main(
  float4 v0 : SV_POSITION0,
  float4 v1 : TEXCOORD0,
  float4 v2 : TEXCOORD1,
  float4 v3 : TEXCOORD2,
  float4 v4 : TEXCOORD5,
  float4 v5 : TEXCOORD6,
  float4 v6 : TEXCOORD4,
  float4 v7 : TEXCOORD3,
  float4 v8 : TEXCOORD7,
  float3 v9 : TEXCOORD8,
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
  float4 r0,r1,r2,r3,r4,r5,r6,r7,r8,r9,r10,r11;
  uint4 bitmask, uiDest;
  float4 fDest;

  r0.x = cmp(0.5 < cb1[28].y);
  r0.yz = v2.xy / v2.ww;
  r1.xy = v3.xy / v3.ww;
  r0.yz = -r1.xy + r0.yz;
  r0.yz = float2(0.5,-0.5) * r0.yz;
  r0.xy = r0.xx ? r0.yz : 0;
  r0.zw = sqrt(abs(r0.xy));
  r1.xy = cmp(float2(0,0) < r0.xy);
  r0.xy = cmp(r0.xy < float2(0,0));
  r0.xy = (int2)-r1.xy + (int2)r0.xy;
  r0.xy = (int2)r0.xy;
  r0.xy = r0.zw * r0.xy;
  o2.xy = r0.xy * float2(0.5,0.5) + float2(0.498039216,0.498039216);
  r0.x = cb4[112].z * cb4[112].w;
  r0.x = cmp(r0.x < 0.941176474);
  o2.w = r0.x ? 1.000000 : 0;
  r1.xyzw = t2.SampleBias(s1_s, v1.xy, cb0[199].x).xyzw;
  if (r0.x != 0) {
    r0.xy = (uint2)v0.xy;
    bitmask.x = ((~(-1 << 2)) << 2) & 0xffffffff;  r0.x = (((uint)r0.x << 2) & bitmask.x) | ((uint)0 & ~bitmask.x);
    bitmask.x = ((~(-1 << 2)) << 0) & 0xffffffff;  r0.x = (((uint)r0.y << 0) & bitmask.x) | ((uint)r0.x & ~bitmask.x);
    r0.x = cb4[112].z * cb4[112].w + -icb[r0.x+0].x;
    r0.x = cmp(r0.x < 0);
    // if (r0.x != 0) discard;  // character fade
  }
  r0.xy = cmp(v8.ww < float2(0.600000024,0.800000012));
  r2.xyzw = r0.yyyy ? cb4[63].xyzw : cb4[62].xyzw;
  r2.xyzw = r0.xxxx ? cb4[64].xyzw : r2.xyzw;
  r0.z = dot(v8.xyz, v8.xyz);
  r0.z = rsqrt(r0.z);
  r3.xyz = v8.xyz * r0.zzz;
  r4.xyz = cb0[118].xyz * r3.yyy;
  r3.xyw = cb0[117].xyz * r3.xxx + r4.xyz;
  r3.xyz = cb0[119].xyz * r3.zzz + r3.xyw;
  r3.xyz = float3(1,1,-1) * r3.xyz;
  r4.xyz = cb0[122].xyz * r3.yyy;
  r3.xyw = cb0[121].xyz * r3.xxx + r4.xyz;
  r3.xyz = cb0[123].xyz * r3.zzz + r3.xyw;
  r0.z = dot(r3.xyz, r3.xyz);
  r0.z = rsqrt(r0.z);
  r3.xyz = r3.xyz * r0.zzz;
  r0.z = cmp(0 < asint(cb0[196].x));
  if (r0.z != 0) {
    r0.w = (int)cb3[2].z;
    r3.w = asint(cb0[196].x) + -1;
    r0.w = min((int)r3.w, (int)r0.w);
    r0.w = max(0, (int)r0.w);
    r4.x = t1[r0.w].val[0/4];
    r4.y = t1[r0.w].val[0/4+1];
    r4.z = t1[r0.w].val[0/4+2];
    r4.w = t1[r0.w].val[0/4+3];
    r5.x = t1[r0.w].val[16/4];
    r5.y = t1[r0.w].val[16/4+1];
    r5.z = t1[r0.w].val[16/4+2];
    r5.w = t1[r0.w].val[16/4+3];
    r6.y = t1[r0.w].val[32/4];
    r6.x = r5.w;
  } else {
    r6.xy = float2(0,0);
    r4.xyzw = float4(0,0,0,0);
    r5.xyz = float3(0,0,0);
  }
  r5.xyz = -v4.xyz + r5.xyz;
  r0.w = dot(r5.xyz, r5.xyz);
  r0.w = max(1.17549435e-038, r0.w);
  r3.w = rsqrt(r0.w);
  r4.w = r4.w * r4.w;
  r0.w = r0.w / r4.w;
  r0.w = 1 + -r0.w;
  r0.w = max(0, r0.w);
  r4.xyz = -cb0[197].xyz + r4.xyz;
  r4.xyz = r0.www * r4.xyz + cb0[197].xyz;
  r6.zw = cmp(float2(0.5,0.5) < cb0[22].xy);
  if (r6.z != 0) {
    r0.y = r0.y ? cb4[130].x : cb4[129].w;
    r0.x = r0.x ? cb4[130].y : r0.y;
    r7.xyz = r3.xyz * cb4[111].xxx + v4.xyz;
    r7.xyz = -cb3[39].xyz + r7.xyz;
    r8.xyz = cb3[34].xyz * r7.yyy;
    r7.xyw = cb3[33].xyz * r7.xxx + r8.xyz;
    r7.xyz = cb3[35].xyz * r7.zzz + r7.xyw;
    r7.xyz = cb3[36].xyz + r7.xyz;
    r0.yw = r7.xy * cb3[38].xy + cb3[38].zw;
    r7.xy = -cb0[208].xy + r0.yw;
    r4.w = t6.SampleCmpLevelZero(s2_s, r7.xy, r7.z).x;
    r8.xyzw = cb0[208].xyxy * float4(-1,1,1,-1) + r0.ywyw;
    r5.w = t6.SampleCmpLevelZero(s2_s, r8.xy, r7.z).x;
    r4.w = r5.w + r4.w;
    r5.w = t6.SampleCmpLevelZero(s2_s, r8.zw, r7.z).x;
    r4.w = r5.w + r4.w;
    r7.xy = cb0[208].xy + r0.yw;
    r5.w = t6.SampleCmpLevelZero(s2_s, r7.xy, r7.z).x;
    r4.w = r5.w + r4.w;
    r8.xyzw = cb0[208].xyxy * float4(-1.41421294,0,1.41421294,0) + r0.ywyw;
    r5.w = t6.SampleCmpLevelZero(s2_s, r8.xy, r7.z).x;
    r4.w = r5.w + r4.w;
    r5.w = t6.SampleCmpLevelZero(s2_s, r8.zw, r7.z).x;
    r4.w = r5.w + r4.w;
    r8.xyzw = cb0[208].xyxy * float4(0,-1.41421294,0,1.41421294) + r0.ywyw;
    r5.w = t6.SampleCmpLevelZero(s2_s, r8.xy, r7.z).x;
    r4.w = r5.w + r4.w;
    r5.w = t6.SampleCmpLevelZero(s2_s, r8.zw, r7.z).x;
    r4.w = r5.w + r4.w;
    r0.y = t6.SampleCmpLevelZero(s2_s, r0.yw, r7.z).x;
    r0.y = r4.w + r0.y;
    r0.x = max(cb0[23].x, r0.x);
    r0.y = r0.y * 0.111100003 + -1;
    r0.x = r0.x * r0.y;
    r0.x = cb3[37].x * r0.x;
    r7.xyz = -cb2[20].xyz + v4.xyz;
    r8.xyz = -cb2[21].xyz + v4.xyz;
    r9.xyz = -cb2[22].xyz + v4.xyz;
    r10.xyz = -cb2[23].xyz + v4.xyz;
    r7.x = dot(r7.xyz, r7.xyz);
    r7.y = dot(r8.xyz, r8.xyz);
    r7.z = dot(r9.xyz, r9.xyz);
    r7.w = dot(r10.xyz, r10.xyz);
    r7.xyzw = cmp(r7.xyzw < cb2[24].xyzw);
    r8.xyzw = r7.xyzw ? float4(1,1,1,1) : 0;
    r7.xyz = r7.xyz ? float3(-1,-1,-1) : float3(-0,-0,-0);
    r7.xyz = r8.yzw + r7.xyz;
    r8.yzw = max(float3(0,0,0), r7.xyz);
    r0.y = dot(r8.xyzw, float4(4,3,2,1));
    r7.z = 4 + -r0.y;
    r0.y = (uint)r7.z;
    r0.y = (uint)r0.y << 2;
    r8.xyz = cb2[r0.y+1].xyz * v4.yyy;
    r8.xyz = cb2[r0.y+0].xyz * v4.xxx + r8.xyz;
    r8.xyz = cb2[r0.y+2].xyz * v4.zzz + r8.xyz;
    r8.xyz = cb2[r0.y+3].xyz + r8.xyz;
    r0.yw = float2(1024,1024) * r8.xy;
    r0.yw = frac(r0.yw);
    r0.y = dot(r0.yw, float2(12.9898005,78.2330017));
    r0.y = sin(r0.y);
    r0.y = 43758.5469 * r0.y;
    r0.y = frac(r0.y);
    sincos(r0.y, r9.x, r10.x);
    r11.xyzw = float4(1.29999995,1.29999995,1.29999995,1.29999995) * cb2[26].xxyy;
    r9.xz = r9.xx;
    r9.yw = r10.xx;
    r9.xyzw = r9.xyzw * r11.xyzw;
    r10.xyzw = float4(-0.172399998,-0.978299975,-0.978299975,0.172399998) * r9.xyzw;
    r0.yw = r10.xz + r10.yw;
    r7.xy = r0.yw + r8.xy;
    r0.y = t0.SampleCmpLevelZero(s2_s, r7.xyz, r8.z).x;
    r10.xyzw = float4(0.87470001,0.484600008,0.484600008,-0.87470001) * r9.xyzw;
    r10.xy = r10.xz + r10.yw;
    r7.xy = r10.xy + r8.xy;
    r0.w = t0.SampleCmpLevelZero(s2_s, r7.xyz, r8.z).x;
    r0.y = r0.y + r0.w;
    r10.xyzw = float4(-0.968299985,-0.0373999998,-0.0373999998,0.968299985) * r9.xyzw;
    r10.xy = r10.xz + r10.yw;
    r7.xy = r10.xy + r8.xy;
    r0.w = t0.SampleCmpLevelZero(s2_s, r7.xyz, r8.z).x;
    r0.y = r0.y + r0.w;
    r10.xyzw = float4(0.278299987,0.41960001,0.41960001,-0.278299987) * r9.xyzw;
    r10.xy = r10.xz + r10.yw;
    r7.xy = r10.xy + r8.xy;
    r0.w = t0.SampleCmpLevelZero(s2_s, r7.xyz, r8.z).x;
    r0.y = r0.y + r0.w;
    r10.xyzw = float4(-0.150700003,0.839100003,0.839100003,-0.150700003) * r9.xyzw;
    r10.xy = r10.xz + r10.yw;
    r7.xy = r10.xy + r8.xy;
    r0.w = t0.SampleCmpLevelZero(s2_s, r7.xyz, r8.z).x;
    r0.y = r0.y + r0.w;
    r10.xyzw = float4(-0.641700029,0.479299992,0.479299992,-0.641700029) * r9.xyzw;
    r10.xy = r10.xz + r10.yw;
    r7.xy = r10.xy + r8.xy;
    r0.w = t0.SampleCmpLevelZero(s2_s, r7.xyz, r8.z).x;
    r0.y = r0.y + r0.w;
    r10.xyzw = float4(0.577899992,-0.816100001,-0.816100001,0.577899992) * r9.xyzw;
    r10.xy = r10.xz + r10.yw;
    r7.xy = r10.xy + r8.xy;
    r0.w = t0.SampleCmpLevelZero(s2_s, r7.xyz, r8.z).x;
    r0.y = r0.y + r0.w;
    r10.xyzw = float4(-0.540899992,-0.458799988,-0.458799988,0.540899992) * r9.xyzw;
    r10.xy = r10.xz + r10.yw;
    r7.xy = r10.xy + r8.xy;
    r0.w = t0.SampleCmpLevelZero(s2_s, r7.xyz, r8.z).x;
    r0.y = r0.y + r0.w;
    r10.xyzw = float4(0.704400003,-0.1919,-0.1919,0.704400003) * r9.xyzw;
    r10.xy = r10.xz + r10.yw;
    r7.xy = r10.xy + r8.xy;
    r0.w = t0.SampleCmpLevelZero(s2_s, r7.xyz, r8.z).x;
    r0.y = r0.y + r0.w;
    r10.xyzw = float4(0.105300002,-0.446399987,-0.446399987,0.105300002) * r9.xyzw;
    r10.xy = r10.xz + r10.yw;
    r7.xy = r10.xy + r8.xy;
    r0.w = t0.SampleCmpLevelZero(s2_s, r7.xyz, r8.z).x;
    r0.y = r0.y + r0.w;
    r9.xyzw = float4(-0.206599995,0.0661000013,0.0661000013,-0.206599995) * r9.xyzw;
    r9.xy = r9.xz + r9.yw;
    r7.xy = r9.xy + r8.xy;
    r0.w = t0.SampleCmpLevelZero(s2_s, r7.xyz, r8.z).x;
    r0.y = r0.y + r0.w;
    r0.y = cb2[25].x * r0.y;
    r0.w = 1 + -cb2[25].x;
    r0.y = r0.y * 0.0908999965 + r0.w;
    r0.w = cmp(0 >= r8.z);
    r4.w = cmp(r8.z >= 1);
    r0.w = (int)r0.w | (int)r4.w;
    r0.y = r0.w ? 1 : r0.y;
    r0.w = 1 + -r6.x;
    r0.w = cb3[40].y * r0.w + r6.x;
    r0.y = r0.y * r0.w;
    r0.w = saturate(r6.y * 2 + -1);
    r4.w = cb0[197].w * r0.w;
    r5.w = cmp(0.5 < cb3[37].x);
    r0.x = r0.w * r0.x + 1;
    r0.x = min(1, r0.x);
    r0.x = r5.w ? r0.x : 1;
    r0.x = r0.x * r0.y;
    r0.y = 1 + -cb4[109].w;
    r6.x = r0.x * cb4[109].w + r0.y;
    r0.y = cb4[109].w * r4.w;
    r0.w = -r4.w * cb4[109].w + 1;
    r6.y = r0.x * r0.y + r0.w;
  } else {
    r6.xy = float2(1,1);
  }
  r0.x = saturate(2.5 * cb3[1].w);
  r0.y = 1 + -r0.x;
  r0.x = r0.y * r6.y + r0.x;
  r4.xyz = float3(-0.800000012,-0.800000012,-0.800000012) + r4.xyz;
  r4.xyz = cb4[54].www * r4.xyz + float3(0.800000012,0.800000012,0.800000012);
  r5.xyz = r5.xyz * r3.www + -r3.xyz;
  r5.xyz = cb4[54].www * r5.xyz + r3.xyz;
  r0.x = -1 + r0.x;
  r0.x = cb4[54].w * r0.x + 1;
  r1.xyz = r1.xyz * cb4[54].xyz + float3(-1,-1,-1);
  r7.xyw = saturate(r2.www * r1.yzx + float3(1,1,1));
  r0.y = cmp(r7.x >= r7.y);
  r0.y = r0.y ? 1.000000 : 0;
  r8.xy = r7.yx;
  r8.zw = float2(-1,0.666666687);
  r9.xy = -r8.xy + r7.xy;
  r9.zw = float2(1,-1);
  r8.xyzw = r0.yyyy * r9.xyzw + r8.xyzw;
  r0.y = cmp(r7.w >= r8.x);
  r0.y = r0.y ? 1.000000 : 0;
  r7.xyz = r8.xyw;
  r8.xyw = r7.wyx;
  r8.xyzw = r8.xyzw + -r7.xyzw;
  r7.xyzw = r0.yyyy * r8.xyzw + r7.xyzw;
  r0.y = min(r7.w, r7.y);
  r0.y = r7.x + -r0.y;
  r0.w = r7.w + -r7.y;
  r1.x = r0.y * 6 + 9.99999975e-005;
  r0.w = r0.w / r1.x;
  r0.w = r7.z + r0.w;
  r1.x = 9.99999975e-005 + r7.x;
  r0.y = r0.y / r1.x;
  r1.x = r7.x + -r0.y;
  r1.x = 1 + r1.x;
  r1.x = r1.x * -0.200000003 + 0.800000012;
  r1.y = dot(r5.xyz, r3.xyz);
  r1.y = -0.280000001 + r1.y;
  r1.y = saturate(10.000001 * r1.y);
  r0.x = r1.y * r0.x;
  r0.x = r0.x * r6.x;
  r0.x = r0.x * 0.300000012 + 0.699999988;
  r0.x = r1.x * r0.x;
  r0.x = r0.x * r7.x;
  r1.xyz = float3(1,0.666666687,0.333333343) + abs(r0.www);
  r1.xyz = frac(r1.xyz);
  r1.xyz = r1.xyz * float3(6,6,6) + float3(-3,-3,-3);
  r1.xyz = saturate(float3(-1,-1,-1) + abs(r1.xyz));
  r1.xyz = float3(-1,-1,-1) + r1.xyz;
  r1.xyz = r0.yyy * r1.xyz + float3(1,1,1);
  r0.xyw = r1.xyz * r0.xxx;
  r2.xyz = r2.xyz * r0.xyw;
  r2.xyzw = cb4[54].wxyz * r2.wxyz;
  r0.xyw = cb0[18].xyz * r2.yzw;
  r1.x = max(r4.x, r4.y);
  r1.x = max(r1.x, r4.z);
  r1.y = cmp(1 < r1.x);
  r3.xyz = r4.xyz / r1.xxx;
  r1.xyz = r1.yyy ? r3.xyz : r4.xyz;
  r1.xyz = v9.xyz + r1.xyz;
  if (r0.z != 0) {
    r0.z = (int)cb3[2].z;
    r3.x = asint(cb0[196].x) + -1;
    r0.z = min((int)r3.x, (int)r0.z);
    r0.z = max(0, (int)r0.z);
    r3.x = t1[r0.z].val[112/4];
    r3.y = t1[r0.z].val[112/4+1];
    r3.z = t1[r0.z].val[112/4+2];
  } else {
    r3.xyz = float3(0,0,0);
  }
  r0.z = cmp(0.5 < cb0[23].y);
  r3.xyz = r0.zzz ? float3(0.0500000007,0.0500000007,0.0500000007) : r3.xyz;
  r2.yzw = r3.xyz * r2.yzw;
  r0.xyz = r0.xyw * r1.xyz + r2.yzw;
  if (r6.w != 0) {
    r1.xyz = cb0[0].www * r0.zxy;
    r1.xyz = r1.xyz * float3(5.55555582,5.55555582,5.55555582) + float3(0.0479959995,0.0479959995,0.0479959995);
    r1.xyz = log2(r1.xyz);
    r1.xyz = saturate(r1.xyz * float3(0.0734997839,0.0734997839,0.0734997839) + float3(0.386036009,0.386036009,0.386036009));
    r2.yzw = cb0[0].zzz * r1.xyz;
    r0.w = floor(r2.y);
    r1.yz = float2(0.5,0.5) * cb0[0].xy;
    r3.yz = r2.zw * cb0[0].xy + r1.yz;
    r3.x = r0.w * cb0[0].y + r3.y;
    r2.yzw = t5.SampleLevel(s0_s, r3.xz, 0).xyz;
    r4.x = cb0[0].y;
    r4.y = 0;
    r1.yz = r4.xy + r3.xz;
    r3.xyz = t5.SampleLevel(s0_s, r1.yz, 0).xyz;
    r0.w = r1.x * cb0[0].z + -r0.w;
    r1.xyz = r3.xyz + -r2.yzw;
    r1.xyz = r0.www * r1.xyz + r2.yzw;
    r2.yzw = saturate(r1.xyz);
    r2.yzw = float3(1,1,1) + -r2.yzw;
    r2.yzw = r2.yzw + -r1.xyz;
    r1.xyz = cb0[48].zzz * r2.yzw + r1.xyz;
    r0.w = saturate(dot(r1.xyz, float3(0.212672904,0.715152204,0.0721750036)));
    r0.w = -cb0[46].z + r0.w;
    r0.w = saturate(cb0[47].z * r0.w);
    r3.x = cb0[46].y + -cb0[46].x;
    r3.y = cb0[47].y + -cb0[47].x;
    r3.z = cb0[48].y + -cb0[48].x;
    r4.x = cb0[46].x;
    r4.y = cb0[47].x;
    r4.z = cb0[48].x;
    r2.yzw = r0.www * r3.xyz + r4.xyz;
    r2.yzw = r2.yzw + -r1.xyz;
    r0.xyz = cb0[49].zzz * r2.yzw + r1.xyz;
  }
  r0.w = dot(r0.xyz, float3(0.298999995,0.587000012,0.114));
  r0.xyz = r0.xyz + -r0.www;
  r0.xyz = cb4[37].xxx * r0.xyz + r0.www;
  r0.xyz = float3(-0.5,-0.5,-0.5) + r0.xyz;
  r0.xyz = cb4[37].yyy * r0.xyz + float3(0.5,0.5,0.5);
  r0.xyz = max(float3(0,0,0), r0.xyz);
  r0.w = cmp(0.5 < cb4[120].w);
  if (r0.w != 0) {
    r0.w = cmp(0.5 < cb4[125].y);
    r1.xy = v1.xy * cb4[40].xy + cb4[40].zw;
    r1.xy = r0.ww ? v1.zw : r1.xy;
    r2.yz = r0.ww ? v1.zw : v1.xy;
    r2.yz = r2.yz * cb4[79].xy + cb4[79].zw;
    r0.w = t4.Sample(s4_s, r1.xy).x;
    r1.x = t3.Sample(s3_s, r2.yz).x;
    r1.y = 1 + cb4[121].x;
    r1.y = cb4[121].y * r1.y + -cb4[121].x;
    r0.w = r0.w * r1.x + -r1.y;
    r1.x = -0.00100000005 + r0.w;
    r1.x = cmp(r1.x < 0);
    // if (r1.x != 0) discard;  // character fade (dissolve)
    r0.w = cmp(r0.w < cb4[121].x);
    r0.xyz = r0.www ? cb4[77].xyz : r0.xyz;
  }
  r0.w = r2.x * r1.w;
  r1.x = cmp(cb4[112].y < 0.5);
  r0.w = r1.x ? 1 : r0.w;
  r1.xyz = r0.xyz * r0.www;
  r1.w = cmp(cb0[189].x < 0);
  r2.x = -1 + cb4[110].x;
  r2.x = r0.w * r2.x + 1;
  o0.w = r1.w ? r0.w : r2.x;
  r0.xyz = saturate(r0.xyz * r0.www + -cb0[20].zzz);
  r0.x = dot(r0.xyz, float3(0.212672904,0.715152204,0.0721750036));
  r0.x = cmp(0 < r0.x);
  o1.w = r0.x ? 1.000000 : 0;
  o0.xyz = r1.xyz;
  o1.xyz = float3(0,0,0);
  o2.z = 0;
  o3.xyzw = float4(0.5,0.5,0.5,1);
  return;
}
