// Agent translucent parts (Ye Shunguang dress, Soldier 11 goggles, Billy face cover) with the character fade: its dither and dissolve discards are commented out.
// Bound only while "Remove Character Fade" is on (addon.cpp).
// ---- Created with 3Dmigoto v1.3.16 on Sat Oct 24 20:56:41 2026
Texture2D<float4> t11 : register(t11);

Texture2D<float4> t10 : register(t10);

Texture2D<float4> t9 : register(t9);

Texture2DArray<float4> t8 : register(t8);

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

SamplerState s5_s : register(s5);

SamplerState s4_s : register(s4);

SamplerState s3_s : register(s3);

SamplerComparisonState s2_s : register(s2);

SamplerState s1_s : register(s1);

SamplerState s0_s : register(s0);

cbuffer cb3 : register(b3)
{
  float4 cb3[168];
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
  float4 cb0[209];
}




// 3Dmigoto declarations
#define cmp -


void main(
  linear sample float4 v0 : TEXCOORD0,
  linear sample float4 v1 : TEXCOORD1,
  linear sample float4 v2 : TEXCOORD2,
  linear sample float4 v3 : TEXCOORD3,
  linear sample float4 v4 : TEXCOORD4,
  linear sample float v5 : TEXCOORD5,
  linear sample float3 w5 : TEXCOORD8,
  linear sample float4 v6 : TEXCOORD7,
  float4 v7 : SV_POSITION0,
  uint v8 : SV_IsFrontFace0,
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
  float4 r0,r1,r2,r3,r4,r5,r6,r7,r8,r9,r10,r11,r12,r13,r14,r15,r16,r17,r18,r19,r20,r21,r22;
  uint4 bitmask, uiDest;
  float4 fDest;

  r0.x = v8.x ? 1 : -1;
  r0.y = cb3[137].y * cb3[137].z;
  r0.y = cmp(r0.y < 0.941176474);
  if (r0.y != 0) {
    r0.yz = (uint2)v7.xy;
    bitmask.y = ((~(-1 << 2)) << 2) & 0xffffffff;  r0.y = (((uint)r0.y << 2) & bitmask.y) | ((uint)0 & ~bitmask.y);
    bitmask.y = ((~(-1 << 2)) << 0) & 0xffffffff;  r0.y = (((uint)r0.z << 0) & bitmask.y) | ((uint)r0.y & ~bitmask.y);
    r0.y = cb3[137].y * cb3[137].z + -icb[r0.y+0].x;
    r0.y = cmp(r0.y < 0);
    // if (r0.y != 0) discard;  // character fade
  }
  r0.yz = cmp(float2(0.5,0.5) < cb3[148].xy);
  r0.w = cmp((int)v8.x == 0);
  r0.y = r0.w ? r0.y : 0;
  r0.w = cmp(1 < v0.z);
  r0.z = r0.w ? r0.z : 0;
  r0.z = (int)r0.z | (int)r0.y;
  r0.zw = r0.zz ? v0.zw : v0.xy;
  r1.xyz = t3.SampleBias(s1_s, r0.zw, cb0[199].x).xyz;
  r2.xyz = cb3[58].xyz * r1.xyz;
  r0.yz = r0.yy ? v0.zw : v0.xy;
  r3.xyz = t4.SampleBias(s1_s, r0.yz, cb0[199].x).xyz;
  r3.xyz = saturate(r3.xyz);
  r3.xyz = r3.xyz * float3(2,2,2) + float3(-1.00399995,-1.00399995,-1);
  r3.xy = cb3[138].zz * r3.xy;
  r0.w = dot(r3.xy, r3.xy);
  r0.w = min(1, r0.w);
  r0.w = 1 + -r0.w;
  r0.w = sqrt(r0.w);
  r0.x = r0.w * r0.x;
  r4.xyz = v4.xyz * r3.yyy;
  r3.xyw = r3.xxx * v3.xyz + r4.xyz;
  r3.xyw = r0.xxx * v2.xyz + r3.xyw;
  r0.x = dot(r3.xyw, r3.xyw);
  r0.x = rsqrt(r0.x);
  r3.xyw = r3.xyw * r0.xxx;
  r4.xyz = t6.SampleBias(s1_s, r0.yz, cb0[199].x).zxy;
  r4.xyz = saturate(r4.xyz);
  r0.x = cb3[138].w * r4.z;
  r0.yzw = t7.SampleBias(s1_s, r0.yz, cb0[199].x).xyz;
  r0.yzw = saturate(r0.yzw);
  r5.xy = cmp(float2(0.5,0.5) < cb3[145].yz);
  r1.w = r5.y ? r5.x : 0;
  r2.w = -0.200000003 + r0.w;
  r2.w = 1.25 * r2.w;
  r2.w = max(0, r2.w);
  r2.w = r1.w ? r2.w : r0.w;
  r2.w = r5.x ? r2.w : 0;
  r4.w = 5 * r4.y;
  r4.w = floor(r4.w);
  r4.w = 4 + -r4.w;
  r4.w = max(0, r4.w);
  r4.w = (int)r4.w;
  r5.x = cmp((int)r4.w == asint(cb3[133].y));
  r5.y = r5.x ? 0.000000 : 0;
  r5.z = cmp(0.5 < cb3[138].x);
  r6.xy = cb3[138].yy * v0.xy;
  r6.xyz = t2.SampleBias(s1_s, r6.xy, cb0[199].x).xyz;
  r1.xyz = r1.xyz * cb3[58].xyz + r6.xyz;
  r1.xyz = float3(-0.5,-0.5,-0.5) + r1.xyz;
  r1.xyz = max(float3(0,0,0), r1.xyz);
  r1.xyz = r5.zzz ? r1.xyz : r2.xyz;
  r6.xyzw = cmp(r4.yyyy < float4(0.200000003,0.400000006,0.600000024,0.800000012));
  r2.x = r6.w ? cb3[134].w : cb3[134].z;
  r2.x = r6.z ? cb3[135].x : r2.x;
  r2.x = r6.y ? cb3[135].y : r2.x;
  r2.x = r6.x ? cb3[135].z : r2.x;
  r7.x = v2.w;
  r7.y = v3.w;
  r7.z = v4.w;
  r8.xyz = cb0[53].xyz + -r7.xyz;
  r2.y = dot(r8.xyz, r8.xyz);
  r2.z = max(1.17549435e-038, r2.y);
  r2.z = rsqrt(r2.z);
  r9.xyz = r8.xyz * r2.zzz;
  r4.y = sqrt(r2.y);
  r5.z = cmp(0 < asint(cb0[196].x));
  if (r5.z != 0) {
    r5.w = (int)cb2[2].z;
    r8.w = asint(cb0[196].x) + -1;
    r5.w = min((int)r8.w, (int)r5.w);
    r5.w = max(0, (int)r5.w);
    r10.x = t1[r5.w].val[0/4];
    r10.y = t1[r5.w].val[0/4+1];
    r10.z = t1[r5.w].val[0/4+2];
    r10.w = t1[r5.w].val[0/4+3];
    r11.x = t1[r5.w].val[16/4];
    r11.y = t1[r5.w].val[16/4+1];
    r11.z = t1[r5.w].val[16/4+2];
    r11.w = t1[r5.w].val[16/4+3];
    r12.y = t1[r5.w].val[32/4];
    r12.x = r11.w;
  } else {
    r12.xy = float2(0,0);
    r10.xyzw = float4(0,0,0,0);
    r11.xyz = float3(0,0,0);
  }
  r11.xyz = r11.xyz + -r7.xyz;
  r5.w = dot(r11.xyz, r11.xyz);
  r5.w = max(1.17549435e-038, r5.w);
  r8.w = rsqrt(r5.w);
  r9.w = r10.w * r10.w;
  r5.w = r5.w / r9.w;
  r5.w = 1 + -r5.w;
  r5.w = max(0, r5.w);
  r10.xyz = -cb0[197].xyz + r10.xyz;
  r10.xyz = r5.www * r10.xyz + cb0[197].xyz;
  r9.w = -1 + r5.w;
  r5.w = r5.w * r9.w + 1;
  r12.zw = cmp(float2(0.5,0.5) < cb0[22].xy);
  if (r12.z != 0) {
    r9.w = r6.w ? cb3[164].x : cb3[163].w;
    r9.w = r6.z ? cb3[164].y : r9.w;
    r9.w = r6.y ? cb3[164].z : r9.w;
    r9.w = r6.x ? cb3[164].w : r9.w;
    r13.xyz = r3.xyw * cb3[135].www + r7.xyz;
    r13.xyz = -cb2[39].xyz + r13.xyz;
    r14.xyz = cb2[34].xyz * r13.yyy;
    r13.xyw = cb2[33].xyz * r13.xxx + r14.xyz;
    r13.xyz = cb2[35].xyz * r13.zzz + r13.xyw;
    r13.xyz = cb2[36].xyz + r13.xyz;
    r13.xy = r13.xy * cb2[38].xy + cb2[38].zw;
    r14.xy = -cb0[208].xy + r13.xy;
    r10.w = t11.SampleCmpLevelZero(s2_s, r14.xy, r13.z).x;
    r14.xyzw = cb0[208].xyxy * float4(-1,1,1,-1) + r13.xyxy;
    r11.w = t11.SampleCmpLevelZero(s2_s, r14.xy, r13.z).x;
    r10.w = r11.w + r10.w;
    r11.w = t11.SampleCmpLevelZero(s2_s, r14.zw, r13.z).x;
    r10.w = r11.w + r10.w;
    r14.xy = cb0[208].xy + r13.xy;
    r11.w = t11.SampleCmpLevelZero(s2_s, r14.xy, r13.z).x;
    r10.w = r11.w + r10.w;
    r14.xyzw = cb0[208].xyxy * float4(-1.41421294,0,1.41421294,0) + r13.xyxy;
    r11.w = t11.SampleCmpLevelZero(s2_s, r14.xy, r13.z).x;
    r10.w = r11.w + r10.w;
    r11.w = t11.SampleCmpLevelZero(s2_s, r14.zw, r13.z).x;
    r10.w = r11.w + r10.w;
    r14.xyzw = cb0[208].xyxy * float4(0,-1.41421294,0,1.41421294) + r13.xyxy;
    r11.w = t11.SampleCmpLevelZero(s2_s, r14.xy, r13.z).x;
    r10.w = r11.w + r10.w;
    r11.w = t11.SampleCmpLevelZero(s2_s, r14.zw, r13.z).x;
    r10.w = r11.w + r10.w;
    r11.w = t11.SampleCmpLevelZero(s2_s, r13.xy, r13.z).x;
    r10.w = r11.w + r10.w;
    r10.w = r10.w * 0.111100003 + -1;
    r9.w = r10.w * r9.w;
    r9.w = cb2[37].x * r9.w;
    r13.xyz = -cb1[20].xyz + r7.xyz;
    r14.xyz = -cb1[21].xyz + r7.xyz;
    r15.xyz = -cb1[22].xyz + r7.xyz;
    r16.xyz = -cb1[23].xyz + r7.xyz;
    r13.x = dot(r13.xyz, r13.xyz);
    r13.y = dot(r14.xyz, r14.xyz);
    r13.z = dot(r15.xyz, r15.xyz);
    r13.w = dot(r16.xyz, r16.xyz);
    r13.xyzw = cmp(r13.xyzw < cb1[24].xyzw);
    r14.xyzw = r13.xyzw ? float4(1,1,1,1) : 0;
    r13.xyz = r13.xyz ? float3(-1,-1,-1) : float3(-0,-0,-0);
    r13.xyz = r14.yzw + r13.xyz;
    r14.yzw = max(float3(0,0,0), r13.xyz);
    r10.w = dot(r14.xyzw, float4(4,3,2,1));
    r13.z = 4 + -r10.w;
    r10.w = (uint)r13.z;
    r10.w = (uint)r10.w << 2;
    r14.xyz = cb1[r10.w+1].xyz * v3.www;
    r14.xyz = cb1[r10.w+0].xyz * v2.www + r14.xyz;
    r14.xyz = cb1[r10.w+2].xyz * v4.www + r14.xyz;
    r14.xyz = cb1[r10.w+3].xyz + r14.xyz;
    r15.xy = float2(1024,1024) * r14.xy;
    r15.xy = frac(r15.xy);
    r10.w = dot(r15.xy, float2(12.9898005,78.2330017));
    r10.w = sin(r10.w);
    r10.w = 43758.5469 * r10.w;
    r10.w = frac(r10.w);
    sincos(r10.w, r15.x, r16.x);
    r17.xyzw = float4(1.29999995,1.29999995,1.29999995,1.29999995) * cb1[26].xxyy;
    r15.xz = r15.xx;
    r15.yw = r16.xx;
    r15.xyzw = r15.xyzw * r17.xyzw;
    r16.xyzw = float4(-0.172399998,-0.978299975,-0.978299975,0.172399998) * r15.xyzw;
    r16.xy = r16.xz + r16.yw;
    r13.xy = r16.xy + r14.xy;
    r10.w = t0.SampleCmpLevelZero(s2_s, r13.xyz, r14.z).x;
    r16.xyzw = float4(0.87470001,0.484600008,0.484600008,-0.87470001) * r15.xyzw;
    r16.xy = r16.xz + r16.yw;
    r13.xy = r16.xy + r14.xy;
    r11.w = t0.SampleCmpLevelZero(s2_s, r13.xyz, r14.z).x;
    r10.w = r11.w + r10.w;
    r16.xyzw = float4(-0.968299985,-0.0373999998,-0.0373999998,0.968299985) * r15.xyzw;
    r16.xy = r16.xz + r16.yw;
    r13.xy = r16.xy + r14.xy;
    r11.w = t0.SampleCmpLevelZero(s2_s, r13.xyz, r14.z).x;
    r10.w = r11.w + r10.w;
    r16.xyzw = float4(0.278299987,0.41960001,0.41960001,-0.278299987) * r15.xyzw;
    r16.xy = r16.xz + r16.yw;
    r13.xy = r16.xy + r14.xy;
    r11.w = t0.SampleCmpLevelZero(s2_s, r13.xyz, r14.z).x;
    r10.w = r11.w + r10.w;
    r16.xyzw = float4(-0.150700003,0.839100003,0.839100003,-0.150700003) * r15.xyzw;
    r16.xy = r16.xz + r16.yw;
    r13.xy = r16.xy + r14.xy;
    r11.w = t0.SampleCmpLevelZero(s2_s, r13.xyz, r14.z).x;
    r10.w = r11.w + r10.w;
    r16.xyzw = float4(-0.641700029,0.479299992,0.479299992,-0.641700029) * r15.xyzw;
    r16.xy = r16.xz + r16.yw;
    r13.xy = r16.xy + r14.xy;
    r11.w = t0.SampleCmpLevelZero(s2_s, r13.xyz, r14.z).x;
    r10.w = r11.w + r10.w;
    r16.xyzw = float4(0.577899992,-0.816100001,-0.816100001,0.577899992) * r15.xyzw;
    r16.xy = r16.xz + r16.yw;
    r13.xy = r16.xy + r14.xy;
    r11.w = t0.SampleCmpLevelZero(s2_s, r13.xyz, r14.z).x;
    r10.w = r11.w + r10.w;
    r16.xyzw = float4(-0.540899992,-0.458799988,-0.458799988,0.540899992) * r15.xyzw;
    r16.xy = r16.xz + r16.yw;
    r13.xy = r16.xy + r14.xy;
    r11.w = t0.SampleCmpLevelZero(s2_s, r13.xyz, r14.z).x;
    r10.w = r11.w + r10.w;
    r16.xyzw = float4(0.704400003,-0.1919,-0.1919,0.704400003) * r15.xyzw;
    r16.xy = r16.xz + r16.yw;
    r13.xy = r16.xy + r14.xy;
    r11.w = t0.SampleCmpLevelZero(s2_s, r13.xyz, r14.z).x;
    r10.w = r11.w + r10.w;
    r16.xyzw = float4(0.105300002,-0.446399987,-0.446399987,0.105300002) * r15.xyzw;
    r16.xy = r16.xz + r16.yw;
    r13.xy = r16.xy + r14.xy;
    r11.w = t0.SampleCmpLevelZero(s2_s, r13.xyz, r14.z).x;
    r10.w = r11.w + r10.w;
    r15.xyzw = float4(-0.206599995,0.0661000013,0.0661000013,-0.206599995) * r15.xyzw;
    r15.xy = r15.xz + r15.yw;
    r13.xy = r15.xy + r14.xy;
    r11.w = t0.SampleCmpLevelZero(s2_s, r13.xyz, r14.z).x;
    r10.w = r11.w + r10.w;
    r10.w = cb1[25].x * r10.w;
    r11.w = 1 + -cb1[25].x;
    r10.w = r10.w * 0.0908999965 + r11.w;
    r11.w = cmp(0 >= r14.z);
    r12.z = cmp(r14.z >= 1);
    r11.w = (int)r11.w | (int)r12.z;
    r10.w = r11.w ? 1 : r10.w;
    r11.w = 1 + -r12.x;
    r11.w = cb2[40].y * r11.w + r12.x;
    r10.w = r11.w * r10.w;
    r11.w = saturate(r12.y * 2 + -1);
    r12.x = cb0[197].w * r11.w;
    r12.y = cmp(0.5 < cb2[37].x);
    r9.w = r11.w * r9.w + 1;
    r9.w = min(1, r9.w);
    r9.w = r12.y ? r9.w : 1;
    r9.w = r9.w * r10.w;
    r10.w = 1 + -cb3[134].x;
    r10.w = r9.w * cb3[134].x + r10.w;
    r11.w = cb3[134].x * r12.x;
    r12.x = -r12.x * cb3[134].x + 1;
    r9.w = r9.w * r11.w + r12.x;
  } else {
    r10.w = 1;
    r9.w = 1;
  }
  r11.w = saturate(2.5 * cb2[1].w);
  r12.x = 1 + -r11.w;
  r9.w = r12.x * r9.w + r11.w;
  r10.xyz = float3(-0.800000012,-0.800000012,-0.800000012) + r10.xyz;
  r10.xyz = cb3[58].www * r10.xyz + float3(0.800000012,0.800000012,0.800000012);
  r2.y = rsqrt(r2.y);
  r12.xyz = r8.xyz * r2.yyy;
  r11.xyz = r11.xyz * r8.www + -r12.xyz;
  r11.xyz = cb3[58].www * r11.xyz + r12.xyz;
  r2.y = cmp(cb2[3].w != 0.000000);
  r7.y = dot(cb2[3].xyz, r7.xyz);
  r7.y = saturate(-cb2[3].w + r7.y);
  r12.xyz = cb0[15].xyz * r10.xyz;
  r13.xyz = cb0[15].xyz + r10.xyz;
  r13.xyz = -r10.xyz * cb0[15].xyz + r13.xyz;
  r12.xyz = cb0[15].www * r13.xyz + r12.xyz;
  r12.xyz = r12.xyz + -r10.xyz;
  r12.xyz = r7.yyy * r12.xyz + r10.xyz;
  r10.xyz = r2.yyy ? r12.xyz : r10.xyz;
  r2.x = max(9.99999975e-006, r2.x);
  r2.y = rcp(r2.x);
  r7.y = dot(r3.xyw, r11.xyz);
  r8.w = 1 + r7.y;
  r11.w = 3 * r11.y;
  r11.w = min(1, r11.w);
  r11.w = -r11.w * 0.5 + r3.y;
  r11.w = saturate(1.5 + r11.w);
  r8.w = r8.w * r11.w + -1;
  r8.w = r8.w + -r7.y;
  r8.w = v6.y * r8.w + r7.y;
  r3.z = r3.z * 2 + r8.w;
  r12.x = 3 * r3.z;
  r13.xy = float2(1.5,4.5) * r2.xx;
  r12.yz = r3.zz * float2(3,3) + -r13.xy;
  r12.xyz = float3(3,1,-1) + r12.xyz;
  r2.x = -r2.x * 3 + 2;
  r13.xyw = r12.xyz / r2.xxx;
  r12.xyz = float3(1,1,1) + -r13.xyw;
  r14.xyz = float3(0.333299994,-0.333299994,-0.333299994) + r3.zzz;
  r14.xyz = r2.yyy * r14.xyz + float3(0.5,0.5,-0.5);
  r15.xyz = float3(1,1,1) + -r14.xyz;
  r16.xy = min(r15.yx, r13.yx);
  r13.xz = min(r14.xz, r12.yz);
  r16.z = r12.x;
  r16.w = r13.x;
  r12.xyz = saturate(r16.zyw);
  r16.y = saturate(min(r15.z, r14.y));
  r16.x = saturate(r16.x);
  r13.zw = saturate(r13.zw);
  r2.x = r10.w + -r9.w;
  r2.x = cb2[40].y * r2.x + r9.w;
  r14.xyzw = r2.xxxx * float4(2,2,-2,-2) + float4(0,-1,1,2);
  r14.x = saturate(min(r14.x, r14.w));
  r14.yz = saturate(r14.yz);
  r2.x = cmp(0.5 < cb2[40].y);
  if (r2.x != 0) {
    if (r5.z != 0) {
      r2.x = (int)cb2[2].z;
      r2.y = asint(cb0[196].x) + -1;
      r2.x = min((int)r2.x, (int)r2.y);
      r2.x = max(0, (int)r2.x);
      r2.x = t1[r2.x].val[32/4];
    } else {
      r2.x = 0;
    }
    r2.x = cb0[197].w * r2.x;
    r15.y = r14.x * r2.x;
    r13.xy = -r14.zx * r2.xx + r14.zx;
    r2.y = r13.x + r13.y;
    r15.z = r14.y + r2.y;
    if (r5.z != 0) {
      r2.y = (int)cb2[2].z;
      r8.w = asint(cb0[196].x) + -1;
      r2.y = min((int)r8.w, (int)r2.y);
      r2.y = max(0, (int)r2.y);
      r2.y = t1[r2.y].val[28/4];
    } else {
      r2.y = 0;
    }
    r14.xy = r15.yz * r2.yy;
    r13.xy = -r15.yz * r2.yy + r15.yz;
    r2.y = r13.x + r13.y;
    r14.z = r14.z * r2.x + r2.y;
  } else {
    if (r5.z != 0) {
      r2.x = (int)cb2[2].z;
      r2.y = asint(cb0[196].x) + -1;
      r2.x = min((int)r2.x, (int)r2.y);
      r2.x = max(0, (int)r2.x);
      r2.x = t1[r2.x].val[32/4];
    } else {
      r2.x = 0;
    }
    r14.xz = r14.xz * r2.xx;
  }
  r2.x = 1 + -r12.x;
  r2.x = r2.x + -r12.y;
  r2.x = r2.x + -r12.z;
  r2.x = r14.z * r2.x + r12.z;
  r2.y = r14.x + r14.y;
  r13.xy = r16.xy * r2.yy;
  r2.y = r13.z + r13.w;
  r2.y = r2.y * r14.x + r13.y;
  r8.w = r14.y * r13.z;
  r11.w = v6.x * r12.x;
  r12.x = -r12.x * v6.x + r12.x;
  r12.x = r12.y + r12.x;
  r14.xzw = r6.www ? cb3[61].xyz : cb3[60].xyz;
  r14.xzw = r6.zzz ? cb3[62].xyz : r14.xzw;
  r14.xzw = r6.yyy ? cb3[63].xyz : r14.xzw;
  r14.xzw = r6.xxx ? cb3[64].xyz : r14.xzw;
  r15.xyz = r6.www ? cb3[66].xyz : cb3[65].xyz;
  r15.xyz = r6.zzz ? cb3[67].xyz : r15.xyz;
  r15.xyz = r6.yyy ? cb3[68].xyz : r15.xyz;
  r15.xyz = r6.xxx ? cb3[69].xyz : r15.xyz;
  r16.xyz = r5.xxx ? cb0[10].xyz : cb0[3].xyz;
  r17.xyz = r5.xxx ? cb0[11].xyz : cb0[4].xyz;
  r18.xyz = r5.xxx ? cb0[12].xyz : cb0[5].xyz;
  r19.xyz = r5.xxx ? cb0[9].xyz : cb0[6].xyz;
  r20.xyz = r5.xxx ? cb0[13].xyz : cb0[7].xyz;
  r21.xyz = r5.xxx ? cb0[14].xyz : cb0[8].xyz;
  r12.yz = float2(0.437249988,0.0500000007) * r4.yy;
  r12.y = min(1, r12.y);
  r22.x = r12.y * cb2[1].w + -r12.y;
  r22.y = -r12.y * cb2[1].w + r12.y;
  r13.yz = float2(1,-1) + r22.xy;
  r13.yz = cb3[133].ww * r13.yz + float2(0,1);
  r14.xzw = float3(6.10351563e-005,6.10351563e-005,6.10351563e-005) + r14.xzw;
  r12.y = r14.x + r14.z;
  r12.y = r12.y + r14.w;
  r12.y = 0.333330005 * r12.y;
  r22.xyz = saturate(r14.xzw / r12.yyy);
  r14.xzw = r14.xzw * r13.zzz;
  r14.xzw = r22.xyz * r13.yyy + r14.xzw;
  r15.xyz = float3(6.10351563e-005,6.10351563e-005,6.10351563e-005) + r15.xyz;
  r12.y = r15.x + r15.y;
  r12.y = r12.y + r15.z;
  r12.y = 0.333330005 * r12.y;
  r22.xyz = saturate(r15.xyz / r12.yyy);
  r15.xyz = r15.xyz * r13.zzz;
  r15.xyz = r22.xyz * r13.yyy + r15.xyz;
  r16.xyz = r14.xzw * r16.xyz;
  r14.xzw = r14.xzw * r17.xyz;
  r17.xyz = r15.xyz * r18.xyz;
  r15.xyz = r15.xyz * r21.xyz;
  r18.xyz = float3(1.17549435e-038,1.17549435e-038,1.17549435e-038) + r10.xyz;
  r12.y = max(r18.x, r18.y);
  r12.y = max(r12.y, r18.z);
  r12.y = rcp(r12.y);
  if (r5.z != 0) {
    r13.y = (int)cb2[2].z;
    r13.z = asint(cb0[196].x) + -1;
    r13.y = min((int)r13.y, (int)r13.z);
    r13.y = max(0, (int)r13.y);
    r13.y = t1[r13.y].val[32/4];
  } else {
    r13.y = 0;
  }
  r13.z = 1 + -r5.w;
  r5.w = r13.y * r13.z + r5.w;
  r18.xyz = r10.xyz * r5.www;
  r5.w = min(1, r12.y);
  r21.xyz = r18.xyz * r5.www;
  r19.xyz = r19.xyz * r8.www;
  r19.xyz = r20.xyz * r2.yyy + r19.xyz;
  r13.yzw = r13.www * r14.yyy + r19.xyz;
  r17.xyz = r17.xyz * r12.xxx;
  r15.xyz = r15.xyz * r11.www + r17.xyz;
  r14.xyz = r14.xzw * r2.xxx + r15.xyz;
  r14.xyz = r16.xyz * r13.xxx + r14.xyz;
  r14.xyz = r14.xyz * r21.xyz;
  r13.xyz = r18.xyz * r13.yzw + r14.xyz;
  r13.xyz = r13.xyz + -r10.xyz;
  r10.xyz = cb3[58].www * r13.xyz + r10.xyz;
  r2.x = cmp(cb0[22].z >= 0.5);
  if (r2.x != 0) {
    r2.x = cmp(cb3[r4.w+10].x < 50);
    if (r2.x != 0) {
      r2.x = 5.0999999 * r0.w;
      r2.x = min(1, r2.x);
      r2.y = cmp(0.200000003 >= r0.w);
      r2.y = r2.y ? 1.000000 : 0;
      r2.x = r2.x * r2.y;
      r0.w = r1.w ? r2.x : r0.w;
      r1.w = cmp(cb3[145].z >= 0.5);
      r1.w = r1.w ? 1.000000 : 0;
      r0.w = -1 + r0.w;
      r0.w = r1.w * r0.w + 1;
      r2.xy = cb0[118].xy * r3.yy;
      r2.xy = cb0[117].xy * r3.xx + r2.xy;
      r2.xy = cb0[119].xy * r3.ww + r2.xy;
      r2.xy = r2.xy * float2(0.5,0.5) + float2(0.5,0.5);
      r1.w = cmp(0.5 < cb3[r4.w+15].z);
      if (r1.w != 0) {
        r12.xy = cb3[r4.w+0].xy * v0.xy + cb3[r4.w+0].zw;
        r2.xy = cb3[r4.w+15].ww * r2.xy + r12.xy;
      }
      r1.w = cmp(0.5 < cb3[137].w);
      r1.w = r1.w ? cb0[37].x : cb0[40].y;
      r12.x = cb3[r4.w+10].w * r1.w;
      r12.y = cb3[r4.w+15].x * r1.w;
      r13.xy = r12.xy + r2.xy;
      r13.z = cb3[r4.w+10].x;
      r13.xyzw = t8.Sample(s4_s, r13.xyz).xyzw;
      r14.xyz = cb3[r4.w+5].xyz * r13.xyz;
      r0.w = r13.w * r0.w;
      r1.w = cmp(cb3[r4.w+15].y < 0.5);
      if (r1.w != 0) {
        r1.w = saturate(cb3[r4.w+10].z * r0.w);
        r15.xyz = r14.xyz * cb3[r4.w+10].yyy + -r1.xyz;
        r1.xyz = r1.www * r15.xyz + r1.xyz;
      } else {
        r1.w = cmp(cb3[r4.w+15].y < 1.5);
        if (r1.w != 0) {
          r1.w = saturate(cb3[r4.w+10].z * r0.w);
          r15.xyz = r14.xyz * r1.www;
          r1.xyz = r15.xyz * cb3[r4.w+10].yyy + r1.xyz;
        } else {
          r13.xyz = r13.xyz * cb3[r4.w+5].xyz + float3(-0.5,-0.5,-0.5);
          r13.xyz = saturate(r13.xyz * cb3[r4.w+10].yyy + r14.xyz);
          r0.w = saturate(cb3[r4.w+10].z * r0.w);
          r13.xyz = float3(-0.5,-0.5,-0.5) + r13.xyz;
          r13.xyz = r0.www * r13.xyz + float3(0.5,0.5,0.5);
          r14.xyz = r13.xyz * r1.xyz;
          r15.xyz = r14.xyz + r14.xyz;
          r16.xyz = float3(1,1,1) + -r1.xyz;
          r16.xyz = r16.xyz + r16.xyz;
          r13.xyz = float3(1,1,1) + -r13.xyz;
          r13.xyz = -r16.xyz * r13.xyz + float3(1,1,1);
          r16.xyz = cmp(r1.xyz >= float3(0.5,0.5,0.5));
          r16.xyz = r16.xyz ? float3(1,1,1) : 0;
          r13.xyz = -r14.xyz * float3(2,2,2) + r13.xyz;
          r1.xyz = r16.xyz * r13.xyz + r15.xyz;
        }
      }
    }
  }
  r0.w = cmp(0.5 < v6.z);
  if (r5.x == 0) {
    r13.xyz = r0.www ? r3.xyw : v2.xyz;
    r1.w = dot(r1.xyz, float3(0.289999992,0.600000024,0.109999999));
    r2.x = cmp(v6.z < 0.5);
    r5.xw = r1.ww * float2(0.287499994,0.400000006) + float2(1.4375,1);
    r2.y = dot(r11.xyz, r13.xyz);
    r4.w = r2.y + -r7.y;
    r4.w = saturate(-r4.w * 3 + 1);
    r8.w = r4.w + r4.w;
    r4.w = sqrt(r4.w);
    r4.w = r8.w * r4.w;
    r4.w = min(1, r4.w);
    r8.w = r7.y * 0.5 + 0.5;
    r11.w = saturate(r7.y);
    r4.w = r8.w * r4.w + -r11.w;
    r4.w = r4.w * 0.5 + r11.w;
    r2.y = saturate(r2.y);
    r8.w = max(r1.y, r1.z);
    r8.w = max(r8.w, r1.x);
    r11.w = cmp(1 < r8.w);
    r13.xyz = r1.xyz / r8.www;
    r13.xyz = r11.www ? r13.xyz : r1.xyz;
    r8.w = 1 + -r5.x;
    r4.w = r4.w * r8.w + r5.x;
    r13.xyz = log2(r13.xyz);
    r13.xyz = r13.xyz * r4.www;
    r13.xyz = exp2(r13.xyz);
    r14.xyz = r13.xyz + -r1.xyz;
    r14.xyz = r14.xyz * float3(0.5,0.5,0.5) + r1.xyz;
    r13.xyz = -r14.xyz + r13.xyz;
    r13.xyz = r2.yyy * r13.xyz + r14.xyz;
    r1.w = -r1.w * 0.0500000007 + 1.04999995;
    r14.xyz = log2(r1.xyz);
    r14.xyz = r14.xyz * r5.www;
    r14.xyz = exp2(r14.xyz);
    r14.xyz = r14.xyz * r1.www;
    r1.xyz = r2.xxx ? r13.xyz : r14.xyz;
  }
  r1.w = -r0.x * 0.959999979 + 0.959999979;
  r13.xyz = r1.xyz * r1.www;
  r14.xyz = float3(-0.0399999991,-0.0399999991,-0.0399999991) + r1.xyz;
  r14.xyz = r0.xxx * r14.xyz + float3(0.0399999991,0.0399999991,0.0399999991);
  r2.x = -r0.z * cb3[139].x + 1;
  r2.x = r2.x * r2.x;
  r2.y = r2.x * 4 + 2;
  r4.w = r2.x * r2.x;
  r5.x = r2.x * r2.x + -1;
  r15.xyz = cb0[2].xyz + r10.xyz;
  r15.xyz = w5.xyz + r15.xyz;
  r5.w = dot(r15.xyz, float3(0.212672904,0.715152204,0.0721750036));
  r8.w = cb0[19].y + -cb0[19].x;
  r11.w = 1 / r8.w;
  r12.x = -cb0[19].x * r11.w + 1;
  r11.w = r5.w * r11.w + r12.x;
  r11.w = rcp(r11.w);
  r8.w = -r8.w * r11.w + cb0[19].y;
  r11.w = cmp(r5.w < cb0[19].x);
  r8.w = r11.w ? r5.w : r8.w;
  r5.w = 9.99999975e-005 + r5.w;
  r5.w = r8.w / r5.w;
  r15.xyz = r10.xyz * r5.www;
  r16.xyz = r6.www ? cb3[76].xyz : cb3[75].xyz;
  r16.xyz = r6.zzz ? cb3[77].xyz : r16.xyz;
  r16.xyz = r6.yyy ? cb3[78].xyz : r16.xyz;
  r16.xyz = r6.xxx ? cb3[79].xyz : r16.xyz;
  r8.w = r6.w ? cb3[142].w : cb3[142].z;
  r8.w = r6.z ? cb3[143].x : r8.w;
  r8.w = r6.y ? cb3[143].y : r8.w;
  r8.w = r6.x ? cb3[143].z : r8.w;
  r11.w = cmp(0.5 < r8.w);
  if (r11.w != 0) {
    r3.z = saturate(r3.z * 1.5 + -0.5);
    r11.w = r6.w ? cb3[144].x : cb3[143].w;
    r11.w = r6.z ? cb3[144].y : r11.w;
    r11.w = r6.y ? cb3[144].z : r11.w;
    r11.w = r6.x ? cb3[144].w : r11.w;
    r17.xyz = r8.xyz * r2.zzz + r11.xyz;
    r12.x = dot(r17.xyz, r17.xyz);
    r12.x = rsqrt(r12.x);
    r17.xyz = r17.xyz * r12.xxx;
    r12.x = saturate(dot(r3.xyw, r17.xyz));
    r3.z = r3.z * r3.z;
    r3.z = -r3.z * r12.x + 1;
    r3.z = r4.x + -r3.z;
    r11.w = max(9.99999975e-006, r11.w);
    r4.x = saturate(r3.z / r11.w);
  }
  r3.z = cb3[145].x * r4.x;
  r16.xyz = r3.zzz * r16.xyz;
  r16.xyz = r16.xyz * r14.xyz;
  r3.z = cmp(r8.w < 0.5);
  r8.xyz = r8.xyz * r2.zzz + r11.xyz;
  r2.z = dot(r8.xyz, r8.xyz);
  r2.z = rsqrt(r2.z);
  r8.xyz = r8.xyz * r2.zzz;
  r2.z = r6.w ? cb3[141].z : cb3[141].y;
  r2.z = r6.z ? cb3[141].w : r2.z;
  r2.z = r6.y ? cb3[142].x : r2.z;
  r2.z = r6.x ? cb3[142].y : r2.z;
  r4.x = r2.z * r7.y;
  r4.x = saturate(r4.x * 0.75 + 0.25);
  r8.w = dot(r3.xyw, r8.xyz);
  r8.w = r8.w * r2.z;
  r8.w = saturate(r8.w * 0.75 + 0.25);
  r8.x = dot(r11.xyz, r8.xyz);
  r2.z = r8.x * r2.z;
  r2.z = saturate(r2.z * 0.75 + 0.25);
  r8.x = r8.w * r8.w;
  r5.x = r8.x * r5.x + 1.00001001;
  r2.z = r2.z * r2.z;
  r5.x = r5.x * r5.x;
  r2.z = max(0.100000001, r2.z);
  r5.x = r5.x * r2.z;
  r2.y = r5.x * r2.y;
  r2.y = r4.w / r2.y;
  r0.z = saturate(-r0.z * cb3[139].x + r2.y);
  r0.z = r0.z * r4.x;
  r2.x = max(9.99999975e-006, r2.x);
  r0.z = r0.z / r2.x;
  r2.x = r6.w ? cb3[140].y : cb3[140].x;
  r2.x = r6.z ? cb3[140].z : r2.x;
  r2.x = r6.y ? cb3[140].w : r2.x;
  r2.x = r6.x ? cb3[141].x : r2.x;
  r2.y = r6.w ? cb3[167].x : cb3[166].w;
  r2.y = r6.z ? cb3[167].y : r2.y;
  r2.y = r6.y ? cb3[167].z : r2.y;
  r2.y = r6.x ? cb3[167].w : r2.y;
  r2.x = r2.x * r2.y;
  r0.z = r2.x * r0.z;
  r0.z = saturate(10 * r0.z);
  r0.z = 100 * r0.z;
  r2.x = 0.166663334 / r2.z;
  r2.x = min(1, r2.x);
  r2.x = r2.x * r4.x;
  r2.x = 100 * r2.x;
  r0.z = r3.z ? r0.z : r2.x;
  r2.xyz = r0.zzz * r16.xyz;
  r8.xyz = r2.xyz * r15.xyz;
  r2.xyz = r2.xyz * r15.xyz + float3(-1,-1,-1);
  r2.xyz = max(float3(0,0,0), r2.xyz);
  r8.xyz = r13.xyz * r15.xyz + r8.xyz;
  r0.z = cmp(cb3[145].y >= 0.5);
  r16.xyz = r6.www ? cb3[81].xyz : cb3[80].xyz;
  r16.xyz = r6.zzz ? cb3[82].xyz : r16.xyz;
  r16.xyz = r6.yyy ? cb3[83].xyz : r16.xyz;
  r16.xyz = r6.xxx ? cb3[84].xyz : r16.xyz;
  r16.xyz = r16.xyz * r2.www;
  r16.xyz = r16.xyz * r1.xyz;
  r16.xyz = r0.zzz ? r16.xyz : 0;
  r17.xyz = w5.xyz * r5.www;
  r8.xyz = r17.xyz * r13.xyz + r8.xyz;
  if (r5.z != 0) {
    r0.z = (int)cb2[2].z;
    r2.w = asint(cb0[196].x) + -1;
    r0.z = min((int)r2.w, (int)r0.z);
    r0.z = max(0, (int)r0.z);
    r18.x = t1[r0.z].val[96/4];
    r18.y = t1[r0.z].val[96/4+1];
    r18.z = t1[r0.z].val[96/4+2];
    r19.x = t1[r0.z].val[112/4];
    r19.y = t1[r0.z].val[112/4+1];
    r19.z = t1[r0.z].val[112/4+2];
  } else {
    r18.xyz = float3(0,0,0);
    r19.xyz = float3(0,0,0);
  }
  r0.z = cmp(0.5 < cb0[23].y);
  r18.xyz = r5.yyy ? r18.xyz : r19.xyz;
  r18.xyz = r0.zzz ? float3(0.0500000007,0.0500000007,0.0500000007) : r18.xyz;
  r19.xyz = r5.www * r1.xyz;
  r8.xyz = r18.xyz * r19.xyz + r8.xyz;
  if (r12.w != 0) {
    r12.xyw = cb0[0].www * r8.zxy;
    r12.xyw = r12.xyw * float3(5.55555582,5.55555582,5.55555582) + float3(0.0479959995,0.0479959995,0.0479959995);
    r12.xyw = log2(r12.xyw);
    r12.xyw = saturate(r12.xyw * float3(0.0734997839,0.0734997839,0.0734997839) + float3(0.386036009,0.386036009,0.386036009));
    r18.xyz = cb0[0].zzz * r12.xyw;
    r0.z = floor(r18.x);
    r1.xy = float2(0.5,0.5) * cb0[0].xy;
    r18.yz = r18.yz * cb0[0].xy + r1.xy;
    r18.x = r0.z * cb0[0].y + r18.y;
    r19.xyz = t10.SampleLevel(s0_s, r18.xz, 0).xyz;
    r1.x = cb0[0].y;
    r1.y = 0;
    r1.xy = r18.xz + r1.xy;
    r18.xyz = t10.SampleLevel(s0_s, r1.xy, 0).xyz;
    r0.z = r12.x * cb0[0].z + -r0.z;
    r12.xyw = r18.xyz + -r19.xyz;
    r12.xyw = r0.zzz * r12.xyw + r19.xyz;
    r18.xyz = saturate(r12.xyw);
    r18.xyz = float3(1,1,1) + -r18.xyz;
    r18.xyz = r18.xyz + -r12.xyw;
    r12.xyw = cb0[48].zzz * r18.xyz + r12.xyw;
    r0.z = saturate(dot(r12.xyw, float3(0.212672904,0.715152204,0.0721750036)));
    r0.z = -cb0[46].z + r0.z;
    r0.z = saturate(cb0[47].z * r0.z);
    r18.x = cb0[46].y + -cb0[46].x;
    r18.y = cb0[47].y + -cb0[47].x;
    r18.z = cb0[48].y + -cb0[48].x;
    r19.x = cb0[46].x;
    r19.y = cb0[47].x;
    r19.z = cb0[48].x;
    r18.xyz = r0.zzz * r18.xyz + r19.xyz;
    r18.xyz = r18.xyz + -r12.xyw;
    r8.xyz = cb0[49].zzz * r18.xyz + r12.xyw;
  }
  r2.xyz = r8.xyz + r2.xyz;
  r0.z = cmp(0.5 >= cb0[196].y);
  if (r0.z != 0) {
    r0.z = dot(r9.xyz, r11.xyz);
    r0.z = saturate(-r0.z * 0.5 + 0.5);
    r1.x = r0.z * 0.800000012 + 0.200000003;
    r1.y = r3.y * 0.5 + 0.5;
    r2.w = r1.y * r1.y;
    r1.y = r5.y ? r1.y : r2.w;
    r1.y = -0.200000003 + r1.y;
    r1.y = saturate(1.25 * r1.y);
    r2.w = r1.y * -2 + 3;
    r1.y = r1.y * r1.y;
    r1.y = r2.w * r1.y;
    r2.w = r1.y * r1.y;
    r2.w = r2.w * r2.w;
    r2.w = r2.w * r1.y;
    r8.xyz = r5.yyy ? float3(1,0.300000012,-1) : float3(0.5,1,-0.5);
    r3.z = r8.y + r8.z;
    r2.w = r2.w * r3.z + r8.x;
    r1.y = r1.y * r2.w + -0.100000001;
    r1.y = cb0[207].x * r1.y + 0.100000001;
    r2.w = r7.y * 0.5 + 0.5;
    r2.w = r2.w * r9.w;
    r2.w = r2.w * 1.39999998 + 0.100000001;
    if (r5.z != 0) {
      r3.z = (int)cb2[2].z;
      r4.x = asint(cb0[196].x) + -1;
      r3.z = min((int)r4.x, (int)r3.z);
      r3.z = max(0, (int)r3.z);
      r3.z = t1[r3.z].val[32/4];
    } else {
      r3.z = 0;
    }
    r3.z = r3.z * 0.399999976 + r10.w;
    r3.z = saturate(0.600000024 + r3.z);
    r1.x = r1.x * r1.y;
    r1.x = r1.x * r2.w;
    r1.x = r1.x * r3.z;
    r1.y = cmp(0 != v6.z);
    r2.w = saturate(-r9.y);
    r3.z = r4.z * cb3[138].w + 2.5;
    r1.y = r1.y ? 4.5 : r3.z;
    r1.y = r2.w * r1.y + -0.5;
    r1.y = cb0[207].y * r1.y + 1;
    r1.x = r1.x * r1.y;
    r1.y = 0.0833333358 * r4.y;
    r1.y = min(1, r1.y);
    r4.xz = r1.yy * float2(-0.300000012,-0.300000012) + float2(0.5,0.600000024);
    r1.y = dot(r9.xyz, r3.xyw);
    r1.y = 1 + -r1.y;
    r3.xy = r1.yy + -r4.xz;
    r3.xy = saturate(float2(3.33333325,5.00000048) * r3.xy);
    r3.zw = r3.xy * float2(-2,-2) + float2(3,3);
    r3.xy = r3.xy * r3.xy;
    r3.xy = r3.zw * r3.xy;
    r1.y = r5.y ? r3.x : r3.y;
    r2.w = dot(cb0[197].xyz, float3(0.330000013,0.330000013,0.330000013));
    r3.xyz = cb0[197].xyz * cb0[197].xyz;
    r3.xyz = r3.xyz * r3.xyz;
    r3.xyz = r3.xyz * r3.xyz;
    r3.w = dot(r3.xyz, float3(0.699999988,0.699999988,0.699999988));
    r3.w = max(0.00999999978, r3.w);
    r3.w = rcp(r3.w);
    r2.w = r3.w * r2.w;
    r3.xyz = r2.www * r3.xyz + -r15.xyz;
    r3.xyz = r10.www * r3.xyz + r15.xyz;
    r0.z = r0.z * r0.z;
    r0.z = log2(r0.z);
    r0.z = 20 * r0.z;
    r0.z = exp2(r0.z);
    r4.xzw = r10.xyz * r5.www + -r3.xyz;
    r3.xyz = r0.zzz * r4.xzw + r3.xyz;
    r3.xyz = -r10.xyz * r5.www + r3.xyz;
    r3.xyz = cb0[207].zzz * r3.xyz + r15.xyz;
    r0.z = r13.x + r13.y;
    r0.z = r1.z * r1.w + r0.z;
    r0.z = 0.330000013 * r0.z;
    r0.z = r0.z * r0.z;
    r0.z = cb0[207].w * r0.z;
    r0.z = r0.z * -0.199999988 + 1;
    r13.xyz = saturate(r13.xyz);
    r4.xzw = log2(r13.xyz);
    r4.xzw = float3(0.200000003,0.200000003,0.200000003) * r4.xzw;
    r4.xzw = exp2(r4.xzw);
    r1.z = dot(r4.xzw, r4.xzw);
    r1.z = max(6.10351563e-005, r1.z);
    r1.z = rsqrt(r1.z);
    r4.xzw = r4.xzw * r1.zzz;
    r5.xyz = (int3)r4.xzw & int3(0x7fffffff,0x7fffffff,0x7fffffff);
    r5.xyz = cmp(int3(0x7f800000,0x7f800000,0x7f800000) < (uint3)r5.xyz);
    r1.z = (int)r5.y | (int)r5.x;
    r1.z = (int)r5.z | (int)r1.z;
    r4.xzw = r1.zzz ? float3(0,0,0) : r4.xzw;
    r1.z = 48 * cb0[206].w;
    r0.z = 0.100000001 * r0.z;
    r5.xyz = r0.zzz * r4.xzw;
    r4.xzw = -r0.zzz * r4.xzw + r14.xyz;
    r4.xzw = r0.xxx * r4.xzw + r5.xyz;
    r4.xzw = r4.xzw * r1.zzz;
    r0.x = r1.x * r1.y;
    r1.xyz = r0.xxx * r3.xyz;
    r1.xyz = r1.xyz * r4.xzw;
    r3.xyz = r6.www ? cb3[88].xyz : cb3[87].xyz;
    r3.xyz = r6.zzz ? cb3[89].xyz : r3.xyz;
    r3.xyz = r6.yyy ? cb3[90].xyz : r3.xyz;
    r3.xyz = r6.xxx ? cb3[91].xyz : r3.xyz;
    r1.xyz = r3.xyz * r1.xyz;
    r0.x = saturate(r4.y * 0.200000003 + -1);
    r0.x = r0.x * -0.699999988 + 1;
    r1.xyw = r1.xyz * r0.xxx;
    r0.z = r1.x + r1.y;
    r0.x = r1.z * r0.x + r0.z;
    r0.x = r0.x * r0.x;
    r0.x = r0.x * 0.0500000007 + 1;
    r1.xyz = r1.xyw * r0.xxx;
    r0.x = r0.w ? 0.5 : 1;
    r0.xzw = r1.xyz * r0.xxx;
    r1.x = cmp(0.5 < cb2[1].w);
    r1.yzw = min(float3(0.699999988,0.699999988,0.699999988), r0.xzw);
    r0.xzw = r1.xxx ? r1.yzw : r0.xzw;
    r0.xzw = cb0[206].xyz * r0.xzw;
  } else {
    r0.xzw = float3(0,0,0);
  }
  r0.xzw = cb3[58].www * r0.xzw;
  r1.xyz = r17.xyz * float3(2,2,2) + float3(1,1,1);
  r3.xyz = r1.xyz * r0.xzw;
  r2.xyz = r2.xyz + r16.xyz;
  r1.w = dot(r3.xyz, float3(0.298999995,0.587000012,0.114));
  r0.xzw = r0.xzw * r1.xyz + -r1.www;
  r0.xzw = cb3[41].xxx * r0.xzw + r1.www;
  r0.xzw = float3(-0.5,-0.5,-0.5) + r0.xzw;
  r0.xzw = cb3[41].yyy * r0.xzw + float3(0.5,0.5,0.5);
  r0.xzw = max(float3(0,0,0), r0.xzw);
  r0.xzw = cb3[41].yyy * r0.xzw;
  r1.x = dot(r2.xyz, float3(0.298999995,0.587000012,0.114));
  r1.yzw = r2.xyz + -r1.xxx;
  r1.xyz = cb3[41].xxx * r1.yzw + r1.xxx;
  r1.xyz = float3(-0.5,-0.5,-0.5) + r1.xyz;
  r1.xyz = cb3[41].yyy * r1.xyz + float3(0.5,0.5,0.5);
  r1.xyz = max(float3(0,0,0), r1.xyz);
  r1.w = cb3[156].w * cb3[29].w;
  r2.xyz = cb3[29].xyz + -r1.xyz;
  r1.xyz = r1.www * r2.xyz + r1.xyz;
  r1.w = -cb3[29].w * cb3[156].w + 1;
  r2.x = cmp(0.5 < cb3[154].w);
  if (r2.x != 0) {
    r2.x = cmp(0.5 < cb3[159].y);
    r2.xy = r2.xx ? v1.xy : v0.xy;
    r2.zw = r2.xy * cb3[44].xy + cb3[44].zw;
    r2.xy = r2.xy * cb3[103].xy + cb3[103].zw;
    r2.z = t9.Sample(s5_s, r2.zw).x;
    r2.x = t5.Sample(s3_s, r2.xy).x;
    r2.y = 1 + cb3[155].x;
    r2.y = cb3[155].y * r2.y + -cb3[155].x;
    r2.x = r2.z * r2.x + -r2.y;
    r2.y = -0.00100000005 + r2.x;
    r2.y = cmp(r2.y < 0);
    // if (r2.y != 0) discard;  // character fade (dissolve)
    r2.x = cmp(r2.x < cb3[155].x);
    r1.xyz = r2.xxx ? cb3[101].xyz : r1.xyz;
  }
  r0.xzw = r0.xzw * r1.www + r1.xyz;
  r1.x = cmp(0.5 < cb0[183].w);
  r7.w = r1.x ? abs(v3.w) : v3.w;
  r1.xyz = -cb0[53].xyz + r7.xwz;
  r1.w = dot(r1.xyz, r1.xyz);
  r1.w = sqrt(r1.w);
  r2.x = max(0.00999999978, r1.w);
  r1.xyz = r1.xyz / r2.xxx;
  r1.x = dot(r1.xyz, cb0[29].xyz);
  r2.xy = -cb0[176].xy;
  r2.z = -cb0[177].y;
  r2.w = -cb0[178].y;
  r1.z = r2.x + r1.w;
  r1.z = max(0, r1.z);
  r1.z = min(cb0[177].x, r1.z);
  r1.y = r1.y * r1.z;
  r2.x = cmp(cb0[178].x >= cb0[179].x);
  r3.x = cmp(cb0[172].w < 9.99999975e-005);
  r2.x = (int)r2.x | (int)r3.x;
  r3.x = cb0[179].x + -cb0[178].x;
  r3.x = max(9.99999975e-005, r3.x);
  r3.x = 5 / r3.x;
  r3.y = -cb0[178].x + cb0[53].y;
  r3.y = r3.y * r3.x;
  r1.y = r3.x * r1.y;
  r3.x = cmp(abs(r1.y) < 0.00999999978);
  r3.y = -1.44269502 * r3.y;
  r3.y = exp2(r3.y);
  r3.z = -1.44269502 * r1.y;
  r3.z = exp2(r3.z);
  r3.z = 1 + -r3.z;
  r3.z = r3.y * r3.z;
  r1.y = r3.z / r1.y;
  r1.y = r3.x ? r3.y : r1.y;
  r1.y = -r1.z * r1.y;
  r1.y = cb0[172].w * r1.y;
  r1.y = 0.0500000007 * r1.y;
  r3.x = cb0[172].x * r1.y;
  r3.y = cb0[173].x * r1.y;
  r3.z = cb0[174].x * r1.y;
  r3.xyz = float3(1.44269502,1.44269502,1.44269502) * r3.xyz;
  r3.xyz = exp2(r3.xyz);
  r3.xyz = min(float3(1,1,1), r3.xyz);
  r3.xyz = r2.xxx ? float3(1,1,1) : r3.xyz;
  r1.y = saturate(0.0078125 * r1.z);
  r5.x = 0.5 * cb0[172].z;
  r5.y = 0.5 * cb0[173].z;
  r5.z = 0.5 * cb0[174].z;
  r1.z = -cb0[175].z * cb0[175].z + 1;
  r2.x = cb0[175].z * cb0[175].z + 1;
  r1.x = dot(r1.xx, cb0[175].zz);
  r1.x = r2.x + -r1.x;
  r1.x = max(6.10351563e-005, r1.x);
  r1.x = log2(r1.x);
  r1.x = 1.5 * r1.x;
  r1.x = exp2(r1.x);
  r1.x = 12.566371 * r1.x;
  r1.x = r1.z / r1.x;
  r4.xzw = r5.xyz * r1.xxx;
  r5.x = 0.198943675 * cb0[172].y;
  r5.y = 0.198943675 * cb0[173].y;
  r5.z = 0.198943675 * cb0[174].y;
  r6.xyz = float3(1,1,1) + -r3.xyz;
  r6.xyz = cb0[173].www * r6.xyz;
  r1.xyz = r4.xzw * r1.yyy + r5.xyz;
  r1.xyz = r6.xyz * r1.xyz;
  r1.xyz = cb0[30].www * r1.xyz;
  r1.xyz = float3(3.14159274,3.14159274,3.14159274) * r1.xyz;
  r2.x = cb0[183].x + cb0[183].y;
  r2.x = cmp(0 < r2.x);
  r3.w = -cb0[182].z + r7.w;
  r4.x = cb0[183].z + -cb0[182].z;
  r3.w = r3.w / r4.x;
  r4.x = -cb0[181].z * 0.5 + cb0[180].z;
  r4.x = r7.w + -r4.x;
  r4.x = saturate(r4.x / cb0[181].z);
  r4.z = cb0[183].x + -cb0[183].y;
  r4.z = r4.x * r4.z + cb0[183].y;
  r4.z = 0.0500000007 * r4.z;
  r4.w = -cb0[180].w + r1.w;
  r4.w = max(0, r4.w);
  r4.w = min(cb0[181].w, r4.w);
  r3.w = -1.44269502 * r3.w;
  r3.w = exp2(r3.w);
  r3.w = -r3.w * r4.z;
  r3.w = r3.w * r4.w;
  r3.w = 1.44269502 * r3.w;
  r3.w = exp2(r3.w);
  r3.w = min(1, r3.w);
  r4.z = -cb0[181].w + r1.w;
  r4.w = cb0[182].w + -cb0[181].w;
  r4.z = saturate(r4.z / r4.w);
  r4.w = 1 + -r3.w;
  r3.w = r4.z * r4.w + r3.w;
  r5.x = cb0[180].x + -cb0[180].y;
  r5.y = cb0[181].x + -cb0[181].y;
  r5.z = cb0[182].x + -cb0[182].y;
  r6.x = cb0[180].y;
  r6.y = cb0[181].y;
  r6.z = cb0[182].y;
  r4.xzw = r4.xxx * r5.xyz + r6.xyz;
  r5.x = 1 + -r3.w;
  r4.xzw = r5.xxx * r4.xzw;
  r5.xyz = r3.xyz * r3.www;
  r4.xzw = r1.xyz * r3.www + r4.xzw;
  r3.xyz = r2.xxx ? r5.xyz : r3.xyz;
  r1.xyz = r2.xxx ? r4.xzw : r1.xyz;
  r2.x = cmp(0 < cb0[176].w);
  r3.w = cmp(0 < cb0[179].y);
  r2.x = r2.x ? r3.w : 0;
  r3.w = 1 + -cb0[177].w;
  r4.x = cb0[179].y * r3.w;
  r4.z = cb0[179].y + cb0[179].y;
  r2.yzw = r7.xwz + r2.yzw;
  r2.y = dot(r2.yzw, r2.yzw);
  r2.y = sqrt(r2.y);
  r2.z = r4.x * -2 + r4.z;
  r2.y = -cb0[179].y * r3.w + r2.y;
  r2.z = 1 / r2.z;
  r2.y = saturate(r2.y * r2.z);
  r2.z = r2.y * -2 + 3;
  r2.y = r2.y * r2.y;
  r2.y = -r2.z * r2.y + 1;
  r2.y = cb0[176].w * r2.y;
  r2.z = 1 + -cb0[179].z;
  r4.xzw = r2.zzz + -r3.xyz;
  r4.xzw = r2.yyy * r4.xzw + r3.xyz;
  r5.x = cb0[176].z + -r1.x;
  r5.y = cb0[177].z + -r1.y;
  r5.z = cb0[178].z + -r1.z;
  r2.yzw = r2.yyy * r5.xyz + r1.xyz;
  r3.xyz = r2.xxx ? r4.xzw : r3.xyz;
  r1.xyz = r2.xxx ? r2.yzw : r1.xyz;
  r2.x = cmp(cb0[184].x >= 0.5);
  if (r2.x != 0) {
    r2.x = saturate(dot(r3.xyz, float3(0.298999995,0.587000012,0.114)));
    r2.x = 1 + -r2.x;
    r2.y = saturate(cb0[186].y);
    r2.zw = max(float2(0.00999999978,9.99999975e-005), cb0[187].xy);
    r2.x = saturate(cb0[185].x + -r2.x);
    r3.w = cmp(9.99999975e-005 < r2.x);
    r4.x = -cb0[184].y + r7.w;
    r4.z = cb0[185].y + -cb0[184].y;
    r4.z = max(9.99999975e-005, r4.z);
    r4.x = saturate(r4.x / r4.z);
    r4.x = 1 + -r4.x;
    r4.x = log2(r4.x);
    r2.z = r4.x * r2.z;
    r2.z = exp2(r2.z);
    r2.y = min(r2.z, r2.y);
    r1.w = r2.w * -r1.w;
    r1.w = 1.44269502 * r1.w;
    r1.w = exp2(r1.w);
    r1.w = 1 + -r1.w;
    r1.w = r2.y * r1.w;
    r1.w = min(cb0[186].x, r1.w);
    r1.w = min(r1.w, r2.x);
    r2.x = 1 + -r1.w;
    r2.x = min(1, r2.x);
    r5.x = cb0[184].z * r1.w;
    r5.y = cb0[185].z * r1.w;
    r5.z = cb0[186].z * r1.w;
    r2.yzw = r3.xyz * r2.xxx;
    r4.xzw = r1.xyz * r2.xxx + r5.xyz;
    r3.xyz = r3.www ? r2.yzw : r3.xyz;
    r1.xyz = r3.www ? r4.xzw : r1.xyz;
  }
  r0.xzw = r0.xzw * r3.xyz + r1.xyz;
  r1.x = cmp(cb0[57].z < 0.999000013);
  r1.y = dot(r0.xzw, float3(0.212672904,0.715152204,0.0721750036));
  r2.xyz = -r1.yyy + r0.xzw;
  r1.yzw = cb0[57].zzz * r2.xyz + r1.yyy;
  r0.xzw = r1.xxx ? r1.yzw : r0.xzw;
  r1.xyz = r0.xzw * r0.yyy;
  r1.w = cmp(cb0[189].x < 0);
  r2.x = -1 + cb3[134].y;
  r2.x = r0.y * r2.x + 1;
  o0.w = r1.w ? r0.y : r2.x;
  r1.w = cmp(0.5 < cb0[21].w);
  r2.x = dot(r1.xyz, float3(0.400000006,0.400000006,0.400000006));
  r2.y = -1 + cb0[21].z;
  r2.y = r12.z * r2.y + 1;
  r2.x = log2(r2.x);
  r2.x = r2.y * r2.x;
  r2.x = exp2(r2.x);
  r2.x = min(0.949999988, r2.x);
  r2.y = cb0[21].y + -cb0[21].x;
  r2.z = r4.y * 0.0199999996 + -cb0[21].x;
  r2.y = 1 / r2.y;
  r2.y = saturate(r2.z * r2.y);
  r2.z = r2.y * -2 + 3;
  r2.y = r2.y * r2.y;
  r2.y = r2.z * r2.y;
  r0.xyz = -r0.xzw * r0.yyy + r2.xxx;
  r0.xyz = r2.yyy * r0.xyz + r1.xyz;
  r0.xyz = r1.www ? r0.xyz : r1.xyz;
  r1.xy = cmp(float2(0.5,1.5) < cb0[166].zz);
  r2.xz = -cb0[164].xz;
  r2.y = -cb0[165].x;
  r2.xyz = r4.yyy + r2.xyz;
  r0.w = saturate(cb0[166].x * r2.x);
  r3.z = saturate(cb0[167].x * r2.y);
  r1.z = r0.w * r0.w;
  r1.z = r1.z * r0.w;
  r1.w = r0.w * 6 + -15;
  r1.w = r0.w * r1.w + 10;
  r2.x = r1.z * r1.w;
  r0.w = -r1.z * r1.w + r0.w;
  r3.x = cb0[171].y * r0.w + r2.x;
  r0.w = saturate(cb0[165].z * r2.z);
  r1.zw = r1.yy ? r3.xz : r0.ww;
  r2.x = cb0[168].x;
  r2.y = cb0[169].x;
  r2.z = cb0[170].x;
  r3.x = cb0[168].y + -r2.x;
  r3.y = cb0[169].y + -r2.y;
  r3.z = cb0[170].y + -r2.z;
  r2.xyz = r1.zzz * r3.xyz + r2.xyz;
  r3.xyz = r2.xyz * r0.xyz;
  r0.w = cb0[171].x * r1.w;
  r0.w = cb0[167].z * r0.w;
  r4.x = -r2.x * r0.x + cb0[168].z;
  r4.y = -r2.y * r0.y + cb0[169].z;
  r4.z = -r2.z * r0.z + cb0[170].z;
  r3.xyz = r0.www * r4.xyz + r3.xyz;
  r3.xyz = r3.xyz + -r0.xyz;
  r3.xyz = cb0[170].www * r3.xyz + r0.xyz;
  r2.xyz = r2.xyz * r0.xyz + -r0.xyz;
  r2.xyz = cb0[170].www * r2.xyz + r0.xyz;
  r1.yzw = r1.yyy ? r3.xyz : r2.xyz;
  r1.xyz = r1.xxx ? r1.yzw : r0.xyz;
  r0.w = cmp(0.5 < cb0[168].w);
  o0.xyz = r0.www ? r1.xyz : r0.xyz;
  return;
}
