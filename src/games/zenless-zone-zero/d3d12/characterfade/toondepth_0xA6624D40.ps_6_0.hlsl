// Character toon depth pass with the character dither fade; its dither and dissolve discards are commented out.
// Bound only while "Remove Character Fade" is on (addon.cpp).

Texture2D<float4> t0 : register(t0);

Texture2D<float4> t1 : register(t1);

cbuffer cb0 : register(b0) {
  float cb0_083x : packoffset(c083.x);
  float cb0_083y : packoffset(c083.y);
  float cb0_084x : packoffset(c084.x);
  float cb0_117z : packoffset(c117.z);
  float cb0_118z : packoffset(c118.z);
  float cb0_119z : packoffset(c119.z);
  float cb0_120z : packoffset(c120.z);
  float cb0_161z : packoffset(c161.z);
  float cb0_161w : packoffset(c161.w);
};

cbuffer cb1 : register(b1) {
  float cb1_044x : packoffset(c044.x);
  float cb1_044y : packoffset(c044.y);
  float cb1_044z : packoffset(c044.z);
  float cb1_044w : packoffset(c044.w);
  float cb1_103x : packoffset(c103.x);
  float cb1_103y : packoffset(c103.y);
  float cb1_103z : packoffset(c103.z);
  float cb1_103w : packoffset(c103.w);
  float cb1_127x : packoffset(c127.x);
  float cb1_127y : packoffset(c127.y);
  float cb1_127z : packoffset(c127.z);
  float cb1_127w : packoffset(c127.w);
  float cb1_128x : packoffset(c128.x);
  float cb1_128y : packoffset(c128.y);
  float cb1_128z : packoffset(c128.z);
  float cb1_128w : packoffset(c128.w);
  int cb1_135w : packoffset(c135.w);
  float cb1_136y : packoffset(c136.y);
  float cb1_139z : packoffset(c139.z);
  float cb1_139w : packoffset(c139.w);
  float cb1_156w : packoffset(c156.w);
  float cb1_157x : packoffset(c157.x);
  float cb1_157y : packoffset(c157.y);
  float cb1_161y : packoffset(c161.y);
};

SamplerState s0 : register(s0);

SamplerState s1 : register(s1);

static const float _global_0[16] = { 0.05882352963089943f, 0.529411792755127f, 0.1764705926179886f, 0.6470588445663452f, 0.7647058963775635f, 0.29411765933036804f, 0.8823529481887817f, 0.4117647111415863f, 0.23529411852359772f, 0.7058823704719543f, 0.11764705926179886f, 0.5882353186607361f, 0.9411764740943909f, 0.47058823704719543f, 0.8235294222831726f, 0.3529411852359772f };

void main(
  linear sample float4 TEXCOORD : TEXCOORD,
  linear sample float4 TEXCOORD_1 : TEXCOORD1,
  linear sample float4 TEXCOORD_2 : TEXCOORD2,
  linear sample float4 TEXCOORD_3 : TEXCOORD3,
  linear sample float4 TEXCOORD_4 : TEXCOORD4,
  linear sample float4 TEXCOORD_5 : TEXCOORD5,
  linear sample float4 TEXCOORD_6 : TEXCOORD6,
  linear sample float4 TEXCOORD_7 : TEXCOORD7,
  linear sample float3 TEXCOORD_8 : TEXCOORD8,
  noperspective sample float4 SV_Position : SV_Position,
  nointerpolation uint SV_IsFrontFace : SV_IsFrontFace
) {
  float _18 = float((int)(cb1_135w));
  bool _19 = (_18 > 0.5f);
  float _69;
  if (_19) {
    float _30 = cb0_161z * SV_Position.x;
    float _31 = cb0_161w * SV_Position.y;
    float _32 = cb1_127x - _30;
    float _33 = cb1_127y - _31;
    float _37 = cb0_083y / cb0_083x;
    float _38 = _33 * _37;
    float _47 = cb0_117z * TEXCOORD_2.w;
    float _48 = mad(cb0_118z, TEXCOORD_3.w, _47);
    float _49 = mad(cb0_119z, TEXCOORD_4.w, _48);
    float _50 = _49 + cb0_120z;
    float _51 = _50 * -0.10000000149011612f;
    float _52 = dot(float2(_32, _38), float2(_32, _38));
    float _53 = sqrt(_52);
    float _55 = cb1_127z * cb0_161z;
    float _56 = _55 / _51;
    float _57 = max(_56, 1.1754943508222875e-38f);
    float _58 = _53 / _57;
    float _59 = saturate(_58);
    float _63 = log2(_59);
    float _64 = _63 * cb1_127w;
    float _65 = exp2(_64);
    float _66 = max(_65, cb1_136y);
    float _67 = _66 * cb1_139w;
    _69 = _67;
  } else {
    _69 = cb1_139w;
  }
  float _72 = TEXCOORD_1.y - cb1_128w;
  float _74 = 1.0f - cb1_128z;
  float _75 = _74 - cb1_128w;
  float _76 = max(_75, 9.999999747378752e-05f);
  float _77 = _72 / _76;
  float _78 = saturate(_77);
  float _81 = cb1_128x - cb1_128y;
  float _82 = _81 * _78;
  float _83 = _82 + cb1_128y;
  float _85 = cb1_139z * _69;
  float _86 = _85 * _83;
  bool _87 = !(_86 >= 0.9411764740943909f);
  if (_87) {
    uint _89 = uint(SV_Position.y);
    uint _90 = uint(SV_Position.x);
    int _91 = _89 & 3;
    uint _92 = _90 << 2;
    int _93 = _92 & 12;
    int _94 = _93 | _91;
    float _96 = _global_0[_94];
    float _97 = _86 - _96;
    bool _98 = (_97 < 0.0f);
    // if (_98) discard;  // character fade
  }
  bool _102 = (cb1_161y > 0.5f);
  float _103 = select(_102, TEXCOORD_1.x, TEXCOORD.x);
  float _104 = select(_102, TEXCOORD_1.y, TEXCOORD.y);
  float _108 = _103 * cb1_044x;
  float _109 = _104 * cb1_044y;
  float _112 = _108 + cb1_044z;
  float _113 = _109 + cb1_044w;
  float _117 = _103 * cb1_103x;
  float _118 = _104 * cb1_103y;
  float _121 = _117 + cb1_103z;
  float _122 = _118 + cb1_103w;
  bool _127 = (cb1_156w > 0.5f);
  [branch]
  if (_127) {
    float4 _132 = t1.SampleBias(s1, float2(_112, _113), cb0_084x, int2(0, 0));
    float4 _134 = t0.SampleBias(s0, float2(_121, _122), cb0_084x, int2(0, 0));
    float _136 = _134.x * _132.x;
    float _137 = cb1_157x + 1.0f;
    float _138 = _137 * cb1_157y;
    float _139 = cb1_157x + -0.0010000000474974513f;
    float _140 = _139 - _138;
    float _141 = _140 + _136;
    bool _142 = (_141 < 0.0f);
    // if (_142) discard;  // character fade (dissolve)
  }
  bool _144 = (TEXCOORD_5.z < 0.0f);
  if (_144) discard;
}
