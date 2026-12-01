// Agent body outline, close with the character fade: its dither and dissolve discards are commented out.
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

SamplerState s3_s : register(s3);

SamplerState s2_s : register(s2);

SamplerComparisonState s1_s : register(s1);

SamplerState s0_s : register(s0);

cbuffer cb4 : register(b4)
{
  float4 cb4[167];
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
  float4 r0,r1,r2,r3,r4,r5,r6,r7,r8,r9,r10;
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
  r0.x = cb4[139].y * cb4[139].z;
  r0.x = cmp(r0.x < 0.941176474);
  o2.w = r0.x ? 1.000000 : 0;
  r0.x = cmp(0.5 < cb4[150].y);
  r0.y = cmp(1 < v6.x);
  r0.x = r0.y ? r0.x : 0;
  r0.xy = r0.xx ? v6.xy : v1.xy;
  r0.xyz = t2.SampleBias(s0_s, r0.xy, cb0[199].x).xyz;
  r0.xyz = cb4[58].xyz * r0.xyz;
  r0.w = asint(cb4[135].z);
  r0.w = cmp(0.5 < r0.w);
  r1.xy = -v0.xy * cb0[161].zw + cb4[127].xy;
  r2.y = cb0[83].y / cb0[83].x;
  r2.x = 1;
  r1.xy = r2.xy * r1.xy;
  r1.z = cb0[118].z * v4.y;
  r1.z = cb0[117].z * v4.x + r1.z;
  r1.z = cb0[119].z * v4.z + r1.z;
  r1.z = cb0[120].z + r1.z;
  r1.z = -0.100000001 * r1.z;
  r1.z = r1.z / cb0[161].z;
  r1.x = dot(r1.xy, r1.xy);
  r1.x = sqrt(r1.x);
  r1.y = cb4[127].z / r1.z;
  r1.y = max(1.17549435e-038, r1.y);
  r1.x = r1.x / r1.y;
  r1.x = min(1, r1.x);
  r1.x = log2(r1.x);
  r1.x = cb4[127].w * r1.x;
  r1.x = exp2(r1.x);
  r1.x = max(cb4[136].x, r1.x);
  r1.x = cb4[139].z * r1.x;
  r0.w = r0.w ? r1.x : cb4[139].z;
  r1.x = -cb4[128].w + v7.w;
  r1.y = -cb4[128].w + -cb4[128].z;
  r1.y = 1 + r1.y;
  r1.y = max(9.99999975e-005, r1.y);
  r1.x = saturate(r1.x / r1.y);
  r1.y = cb4[128].x + -cb4[128].y;
  r1.x = r1.x * r1.y + cb4[128].y;
  r0.w = r1.x * r0.w;
  r1.x = cb4[139].y * r0.w;
  r1.x = cmp(r1.x < 0.941176474);
  if (r1.x != 0) {
    r1.xy = (uint2)v0.xy;
    bitmask.x = ((~(-1 << 2)) << 2) & 0xffffffff;  r1.x = (((uint)r1.x << 2) & bitmask.x) | ((uint)0 & ~bitmask.x);
    bitmask.x = ((~(-1 << 2)) << 0) & 0xffffffff;  r1.x = (((uint)r1.y << 0) & bitmask.x) | ((uint)r1.x & ~bitmask.x);
    r0.w = cb4[139].y * r0.w + -icb[r1.x+0].x;
    r0.w = cmp(r0.w < 0);
    // if (r0.w != 0) discard;  // character fade
  }
  r1.xy = t4.SampleBias(s0_s, v1.xy, cb0[199].x).xy;
  r0.w = cb4[140].w * r1.y;
  r1.xyzw = cmp(r1.xxxx < float4(0.200000003,0.400000006,0.600000024,0.800000012));
  r2.xyzw = r1.wwww ? cb4[71].xyzw : cb4[70].xyzw;
  r2.xyzw = r1.zzzz ? cb4[72].xyzw : r2.xyzw;
  r2.xyzw = r1.yyyy ? cb4[73].xyzw : r2.xyzw;
  r2.xyzw = r1.xxxx ? cb4[74].xyzw : r2.xyzw;
  r3.x = dot(v8.xyz, v8.xyz);
  r3.x = rsqrt(r3.x);
  r3.xyz = v8.xyz * r3.xxx;
  r4.xyz = cb0[118].xyz * r3.yyy;
  r3.xyw = cb0[117].xyz * r3.xxx + r4.xyz;
  r3.xyz = cb0[119].xyz * r3.zzz + r3.xyw;
  r3.xyz = float3(1,1,-1) * r3.xyz;
  r4.xyz = cb0[122].xyz * r3.yyy;
  r3.xyw = cb0[121].xyz * r3.xxx + r4.xyz;
  r3.xyz = cb0[123].xyz * r3.zzz + r3.xyw;
  r3.w = dot(r3.xyz, r3.xyz);
  r3.w = rsqrt(r3.w);
  r3.xyz = r3.xyz * r3.www;
  r3.w = cmp(0 < asint(cb0[196].x));
  if (r3.w != 0) {
    r4.x = (int)cb3[2].z;
    r4.y = asint(cb0[196].x) + -1;
    r4.x = min((int)r4.x, (int)r4.y);
    r4.x = max(0, (int)r4.x);
    r5.x = t1[r4.x].val[0/4];
    r5.y = t1[r4.x].val[0/4+1];
    r5.z = t1[r4.x].val[0/4+2];
    r5.w = t1[r4.x].val[0/4+3];
    r6.x = t1[r4.x].val[16/4];
    r6.y = t1[r4.x].val[16/4+1];
    r6.z = t1[r4.x].val[16/4+2];
    r6.w = t1[r4.x].val[16/4+3];
    r4.y = t1[r4.x].val[32/4];
    r4.x = r6.w;
  } else {
    r4.xy = float2(0,0);
    r5.xyzw = float4(0,0,0,0);
    r6.xyz = float3(0,0,0);
  }
  r6.xyz = -v4.xyz + r6.xyz;
  r4.z = dot(r6.xyz, r6.xyz);
  r4.z = max(1.17549435e-038, r4.z);
  r4.w = rsqrt(r4.z);
  r5.w = r5.w * r5.w;
  r4.z = r4.z / r5.w;
  r4.z = 1 + -r4.z;
  r4.z = max(0, r4.z);
  r5.xyz = -cb0[197].xyz + r5.xyz;
  r5.xyz = r4.zzz * r5.xyz + cb0[197].xyz;
  r4.z = cmp(0.5 < cb0[22].x);
  if (r4.z != 0) {
    r1.w = r1.w ? cb4[166].x : cb4[165].w;
    r1.z = r1.z ? cb4[166].y : r1.w;
    r1.y = r1.y ? cb4[166].z : r1.z;
    r1.x = r1.x ? cb4[166].w : r1.y;
    r1.yzw = r3.xyz * cb4[138].xxx + v4.xyz;
    r1.yzw = -cb3[39].xyz + r1.yzw;
    r7.xyz = cb3[34].xyz * r1.zzz;
    r7.xyz = cb3[33].xyz * r1.yyy + r7.xyz;
    r1.yzw = cb3[35].xyz * r1.www + r7.xyz;
    r1.yzw = cb3[36].xyz + r1.yzw;
    r1.yz = r1.yz * cb3[38].xy + cb3[38].zw;
    r7.xy = -cb0[208].xy + r1.yz;
    r4.z = t6.SampleCmpLevelZero(s1_s, r7.xy, r1.w).x;
    r7.xyzw = cb0[208].xyxy * float4(-1,1,1,-1) + r1.yzyz;
    r5.w = t6.SampleCmpLevelZero(s1_s, r7.xy, r1.w).x;
    r4.z = r5.w + r4.z;
    r5.w = t6.SampleCmpLevelZero(s1_s, r7.zw, r1.w).x;
    r4.z = r5.w + r4.z;
    r7.xy = cb0[208].xy + r1.yz;
    r5.w = t6.SampleCmpLevelZero(s1_s, r7.xy, r1.w).x;
    r4.z = r5.w + r4.z;
    r7.xyzw = cb0[208].xyxy * float4(-1.41421294,0,1.41421294,0) + r1.yzyz;
    r5.w = t6.SampleCmpLevelZero(s1_s, r7.xy, r1.w).x;
    r4.z = r5.w + r4.z;
    r5.w = t6.SampleCmpLevelZero(s1_s, r7.zw, r1.w).x;
    r4.z = r5.w + r4.z;
    r7.xyzw = cb0[208].xyxy * float4(0,-1.41421294,0,1.41421294) + r1.yzyz;
    r5.w = t6.SampleCmpLevelZero(s1_s, r7.xy, r1.w).x;
    r4.z = r5.w + r4.z;
    r5.w = t6.SampleCmpLevelZero(s1_s, r7.zw, r1.w).x;
    r4.z = r5.w + r4.z;
    r1.y = t6.SampleCmpLevelZero(s1_s, r1.yz, r1.w).x;
    r1.y = r4.z + r1.y;
    r1.y = r1.y * 0.111100003 + -1;
    r1.x = r1.x * r1.y;
    r1.x = cb3[37].x * r1.x;
    r1.yzw = -cb2[20].xyz + v4.xyz;
    r7.xyz = -cb2[21].xyz + v4.xyz;
    r8.xyz = -cb2[22].xyz + v4.xyz;
    r9.xyz = -cb2[23].xyz + v4.xyz;
    r10.x = dot(r1.yzw, r1.yzw);
    r10.y = dot(r7.xyz, r7.xyz);
    r10.z = dot(r8.xyz, r8.xyz);
    r10.w = dot(r9.xyz, r9.xyz);
    r7.xyzw = cmp(r10.xyzw < cb2[24].xyzw);
    r8.xyzw = r7.xyzw ? float4(1,1,1,1) : 0;
    r1.yzw = r7.xyz ? float3(-1,-1,-1) : float3(-0,-0,-0);
    r1.yzw = r8.yzw + r1.yzw;
    r8.yzw = max(float3(0,0,0), r1.yzw);
    r1.y = dot(r8.xyzw, float4(4,3,2,1));
    r7.z = 4 + -r1.y;
    r1.y = (uint)r7.z;
    r1.y = (uint)r1.y << 2;
    r8.xyz = cb2[r1.y+1].xyz * v4.yyy;
    r8.xyz = cb2[r1.y+0].xyz * v4.xxx + r8.xyz;
    r8.xyz = cb2[r1.y+2].xyz * v4.zzz + r8.xyz;
    r1.yzw = cb2[r1.y+3].xyz + r8.xyz;
    r8.xy = float2(1024,1024) * r1.yz;
    r8.xy = frac(r8.xy);
    r4.z = dot(r8.xy, float2(12.9898005,78.2330017));
    r4.z = sin(r4.z);
    r4.z = 43758.5469 * r4.z;
    r4.z = frac(r4.z);
    sincos(r4.z, r8.x, r9.x);
    r10.xyzw = float4(1.29999995,1.29999995,1.29999995,1.29999995) * cb2[26].xxyy;
    r8.xz = r8.xx;
    r8.yw = r9.xx;
    r8.xyzw = r8.xyzw * r10.xyzw;
    r9.xyzw = float4(-0.172399998,-0.978299975,-0.978299975,0.172399998) * r8.xyzw;
    r9.xy = r9.xz + r9.yw;
    r7.xy = r9.xy + r1.yz;
    r4.z = t0.SampleCmpLevelZero(s1_s, r7.xyz, r1.w).x;
    r9.xyzw = float4(0.87470001,0.484600008,0.484600008,-0.87470001) * r8.xyzw;
    r9.xy = r9.xz + r9.yw;
    r7.xy = r9.xy + r1.yz;
    r5.w = t0.SampleCmpLevelZero(s1_s, r7.xyz, r1.w).x;
    r4.z = r5.w + r4.z;
    r9.xyzw = float4(-0.968299985,-0.0373999998,-0.0373999998,0.968299985) * r8.xyzw;
    r9.xy = r9.xz + r9.yw;
    r7.xy = r9.xy + r1.yz;
    r5.w = t0.SampleCmpLevelZero(s1_s, r7.xyz, r1.w).x;
    r4.z = r5.w + r4.z;
    r9.xyzw = float4(0.278299987,0.41960001,0.41960001,-0.278299987) * r8.xyzw;
    r9.xy = r9.xz + r9.yw;
    r7.xy = r9.xy + r1.yz;
    r5.w = t0.SampleCmpLevelZero(s1_s, r7.xyz, r1.w).x;
    r4.z = r5.w + r4.z;
    r9.xyzw = float4(-0.150700003,0.839100003,0.839100003,-0.150700003) * r8.xyzw;
    r9.xy = r9.xz + r9.yw;
    r7.xy = r9.xy + r1.yz;
    r5.w = t0.SampleCmpLevelZero(s1_s, r7.xyz, r1.w).x;
    r4.z = r5.w + r4.z;
    r9.xyzw = float4(-0.641700029,0.479299992,0.479299992,-0.641700029) * r8.xyzw;
    r9.xy = r9.xz + r9.yw;
    r7.xy = r9.xy + r1.yz;
    r5.w = t0.SampleCmpLevelZero(s1_s, r7.xyz, r1.w).x;
    r4.z = r5.w + r4.z;
    r9.xyzw = float4(0.577899992,-0.816100001,-0.816100001,0.577899992) * r8.xyzw;
    r9.xy = r9.xz + r9.yw;
    r7.xy = r9.xy + r1.yz;
    r5.w = t0.SampleCmpLevelZero(s1_s, r7.xyz, r1.w).x;
    r4.z = r5.w + r4.z;
    r9.xyzw = float4(-0.540899992,-0.458799988,-0.458799988,0.540899992) * r8.xyzw;
    r9.xy = r9.xz + r9.yw;
    r7.xy = r9.xy + r1.yz;
    r5.w = t0.SampleCmpLevelZero(s1_s, r7.xyz, r1.w).x;
    r4.z = r5.w + r4.z;
    r9.xyzw = float4(0.704400003,-0.1919,-0.1919,0.704400003) * r8.xyzw;
    r9.xy = r9.xz + r9.yw;
    r7.xy = r9.xy + r1.yz;
    r5.w = t0.SampleCmpLevelZero(s1_s, r7.xyz, r1.w).x;
    r4.z = r5.w + r4.z;
    r9.xyzw = float4(0.105300002,-0.446399987,-0.446399987,0.105300002) * r8.xyzw;
    r9.xy = r9.xz + r9.yw;
    r7.xy = r9.xy + r1.yz;
    r5.w = t0.SampleCmpLevelZero(s1_s, r7.xyz, r1.w).x;
    r4.z = r5.w + r4.z;
    r8.xyzw = float4(-0.206599995,0.0661000013,0.0661000013,-0.206599995) * r8.xyzw;
    r8.xy = r8.xz + r8.yw;
    r7.xy = r8.xy + r1.yz;
    r1.y = t0.SampleCmpLevelZero(s1_s, r7.xyz, r1.w).x;
    r1.y = r4.z + r1.y;
    r1.y = cb2[25].x * r1.y;
    r1.z = 1 + -cb2[25].x;
    r1.y = r1.y * 0.0908999965 + r1.z;
    r1.z = cmp(0 >= r1.w);
    r1.w = cmp(r1.w >= 1);
    r1.z = (int)r1.w | (int)r1.z;
    r1.y = r1.z ? 1 : r1.y;
    r1.z = 1 + -r4.x;
    r1.z = cb3[40].y * r1.z + r4.x;
    r1.y = r1.y * r1.z;
    r1.z = saturate(r4.y * 2 + -1);
    r1.w = cb0[197].w * r1.z;
    r4.x = cmp(0.5 < cb3[37].x);
    r1.x = r1.z * r1.x + 1;
    r1.x = min(1, r1.x);
    r1.x = r4.x ? r1.x : 1;
    r1.x = r1.x * r1.y;
    r1.y = 1 + -cb4[136].z;
    r4.x = r1.x * cb4[136].z + r1.y;
    r1.y = cb4[136].z * r1.w;
    r1.z = -r1.w * cb4[136].z + 1;
    r4.y = r1.x * r1.y + r1.z;
  } else {
    r4.xy = float2(1,1);
  }
  r1.x = saturate(2.5 * cb3[1].w);
  r1.y = 1 + -r1.x;
  r1.x = r1.y * r4.y + r1.x;
  r1.yzw = float3(-0.800000012,-0.800000012,-0.800000012) + r5.xyz;
  r1.yzw = cb4[58].www * r1.yzw + float3(0.800000012,0.800000012,0.800000012);
  r4.yzw = r6.xyz * r4.www + -r3.xyz;
  r4.yzw = cb4[58].www * r4.yzw + r3.xyz;
  r1.x = -1 + r1.x;
  r1.x = cb4[58].w * r1.x + 1;
  r0.xyz = r0.www * -r0.xyz + r0.xyz;
  r0.xyz = float3(-1,-1,-1) + r0.xyz;
  r0.xyw = saturate(r2.www * r0.yzx + float3(1,1,1));
  r5.x = cmp(r0.x >= r0.y);
  r5.x = r5.x ? 1.000000 : 0;
  r6.xy = r0.yx;
  r6.zw = float2(-1,0.666666687);
  r7.xy = -r6.xy + r0.xy;
  r7.zw = float2(1,-1);
  r5.xyzw = r5.xxxx * r7.xyzw + r6.xyzw;
  r6.x = cmp(r0.w >= r5.x);
  r6.x = r6.x ? 1.000000 : 0;
  r0.xyz = r5.xyw;
  r5.xyw = r0.wyx;
  r5.xyzw = r5.xyzw + -r0.xyzw;
  r0.xyzw = r6.xxxx * r5.xyzw + r0.xyzw;
  r5.x = min(r0.w, r0.y);
  r5.x = -r5.x + r0.x;
  r0.y = r0.w + -r0.y;
  r0.w = r5.x * 6 + 9.99999975e-005;
  r0.y = r0.y / r0.w;
  r0.y = r0.z + r0.y;
  r0.z = 9.99999975e-005 + r0.x;
  r0.z = r5.x / r0.z;
  r0.w = r0.x + -r0.z;
  r0.w = 1 + r0.w;
  r0.w = r0.w * -0.200000003 + 0.800000012;
  r3.x = dot(r4.yzw, r3.xyz);
  r3.x = -0.280000001 + r3.x;
  r3.x = saturate(10.000001 * r3.x);
  r1.x = r3.x * r1.x;
  r1.x = r1.x * r4.x;
  r1.x = r1.x * 0.300000012 + 0.699999988;
  r0.w = r1.x * r0.w;
  r0.x = r0.w * r0.x;
  r3.xyz = float3(1,0.666666687,0.333333343) + abs(r0.yyy);
  r3.xyz = frac(r3.xyz);
  r3.xyz = r3.xyz * float3(6,6,6) + float3(-3,-3,-3);
  r3.xyz = saturate(float3(-1,-1,-1) + abs(r3.xyz));
  r3.xyz = float3(-1,-1,-1) + r3.xyz;
  r0.yzw = r0.zzz * r3.xyz + float3(1,1,1);
  r0.xyz = r0.xxx * r0.yzw;
  r2.xyz = r2.xyz * r0.xyz;
  r0.xyzw = cb4[58].xyzw * r2.xyzw;
  r2.xyz = cb0[18].xyz * r0.xyz;
  r1.x = max(r1.y, r1.z);
  r1.x = max(r1.x, r1.w);
  r2.w = cmp(1 < r1.x);
  r3.xyz = r1.yzw / r1.xxx;
  r1.xyz = r2.www ? r3.xyz : r1.yzw;
  r1.xyz = v9.xyz + r1.xyz;
  if (r3.w != 0) {
    r1.w = (int)cb3[2].z;
    r2.w = asint(cb0[196].x) + -1;
    r1.w = min((int)r2.w, (int)r1.w);
    r1.w = max(0, (int)r1.w);
    r3.x = t1[r1.w].val[112/4];
    r3.y = t1[r1.w].val[112/4+1];
    r3.z = t1[r1.w].val[112/4+2];
  } else {
    r3.xyz = float3(0,0,0);
  }
  r1.w = cmp(0.5 < cb0[23].y);
  r3.xyz = r1.www ? float3(0.0500000007,0.0500000007,0.0500000007) : r3.xyz;
  r3.xyz = r3.xyz * r0.xyz;
  r1.xyz = r2.xyz * r1.xyz + r3.xyz;
  r1.w = dot(r1.xyz, float3(0.298999995,0.587000012,0.114));
  r1.xyz = r1.xyz + -r1.www;
  r1.xyz = cb4[41].xxx * r1.xyz + r1.www;
  r1.xyz = float3(-0.5,-0.5,-0.5) + r1.xyz;
  r1.xyz = cb4[41].yyy * r1.xyz + float3(0.5,0.5,0.5);
  r0.xyz = max(float3(0,0,0), r1.xyz);
  r1.x = cmp(0.5 < cb4[156].w);
  if (r1.x != 0) {
    r1.x = cmp(0.5 < cb4[161].y);
    r1.yz = v1.xy * cb4[44].xy + cb4[44].zw;
    r1.yz = r1.xx ? v1.zw : r1.yz;
    r1.xw = r1.xx ? v1.zw : v1.xy;
    r1.xw = r1.xw * cb4[103].xy + cb4[103].zw;
    r1.y = t5.Sample(s3_s, r1.yz).x;
    r1.x = t3.Sample(s2_s, r1.xw).x;
    r1.z = 1 + cb4[157].x;
    r1.z = cb4[157].y * r1.z + -cb4[157].x;
    r1.x = r1.y * r1.x + -r1.z;
    r1.y = -0.00100000005 + r1.x;
    r1.y = cmp(r1.y < 0);
    // if (r1.y != 0) discard;  // character fade (dissolve)
    r1.x = cmp(r1.x < cb4[157].x);
    r0.xyz = r1.xxx ? cb4[101].xyz : r0.xyz;
  }
  r1.xyz = saturate(-cb0[20].zzz + r0.xyz);
  r1.x = dot(r1.xyz, float3(0.212672904,0.715152204,0.0721750036));
  r1.x = cmp(0 < r1.x);
  o1.w = r1.x ? 1.000000 : 0;
  o0.xyzw = r0.xyzw;
  o1.xyz = float3(0,0,0);
  o2.z = 0;
  o3.xyzw = float4(0.5,0.5,0.5,1);
  return;
}
