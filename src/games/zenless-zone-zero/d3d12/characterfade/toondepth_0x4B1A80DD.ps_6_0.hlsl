// Character toon depth pass with the character dither fade; its dither and dissolve discards are commented out.
// Bound only while "Remove Character Fade" is on (addon.cpp).

Texture2D<float4> t0 : register(t0);

Texture2D<float4> t1 : register(t1);

cbuffer cb0 : register(b0) {
  float cb0_084x : packoffset(c084.x);
};

cbuffer cb1 : register(b1) {
  float cb1_040x : packoffset(c040.x);
  float cb1_040y : packoffset(c040.y);
  float cb1_040z : packoffset(c040.z);
  float cb1_040w : packoffset(c040.w);
  float cb1_079x : packoffset(c079.x);
  float cb1_079y : packoffset(c079.y);
  float cb1_079z : packoffset(c079.z);
  float cb1_079w : packoffset(c079.w);
  float cb1_112w : packoffset(c112.w);
  float cb1_113x : packoffset(c113.x);
  float cb1_121x : packoffset(c121.x);
  float cb1_121y : packoffset(c121.y);
  float cb1_121z : packoffset(c121.z);
  float cb1_125z : packoffset(c125.z);
};

SamplerState s0 : register(s0);

SamplerState s1 : register(s1);

static const float _global_0[16] = { 0.05882352963089943f, 0.529411792755127f, 0.1764705926179886f, 0.6470588445663452f, 0.7647058963775635f, 0.29411765933036804f, 0.8823529481887817f, 0.4117647111415863f, 0.23529411852359772f, 0.7058823704719543f, 0.11764705926179886f, 0.5882353186607361f, 0.9411764740943909f, 0.47058823704719543f, 0.8235294222831726f, 0.3529411852359772f };

void main(
  linear sample float4 TEXCOORD : TEXCOORD,
  linear sample float4 TEXCOORD_1 : TEXCOORD1,
  linear sample float3 TEXCOORD_2 : TEXCOORD2,
  linear sample float3 TEXCOORD_3 : TEXCOORD3,
  linear sample float3 TEXCOORD_4 : TEXCOORD4,
  linear sample float4 TEXCOORD_5 : TEXCOORD5,
  linear sample float4 TEXCOORD_6 : TEXCOORD6,
  linear sample float4 TEXCOORD_7 : TEXCOORD7,
  linear sample float3 TEXCOORD_8 : TEXCOORD8,
  noperspective sample float4 SV_Position : SV_Position,
  nointerpolation uint SV_IsFrontFace : SV_IsFrontFace
) {
  float _16 = cb1_113x * cb1_112w;
  bool _17 = !(_16 >= 0.9411764740943909f);
  if (_17) {
    uint _20 = uint(SV_Position.y);
    uint _22 = uint(SV_Position.x);
    int _23 = _20 & 3;
    uint _24 = _22 << 2;
    int _25 = _24 & 12;
    int _26 = _25 | _23;
    float _28 = _global_0[_26];
    float _29 = _16 - _28;
    bool _30 = (_29 < 0.0f);
    // if (_30) discard;  // character fade
  }
  bool _34 = (cb1_125z > 0.5f);
  float _35 = select(_34, TEXCOORD_1.x, TEXCOORD.x);
  float _36 = select(_34, TEXCOORD_1.y, TEXCOORD.y);
  float _40 = _35 * cb1_040x;
  float _41 = _36 * cb1_040y;
  float _44 = _40 + cb1_040z;
  float _45 = _41 + cb1_040w;
  float _49 = _35 * cb1_079x;
  float _50 = _36 * cb1_079y;
  float _53 = _49 + cb1_079z;
  float _54 = _50 + cb1_079w;
  bool _59 = (cb1_121x > 0.5f);
  [branch]
  if (_59) {
    float4 _64 = t1.SampleBias(s1, float2(_44, _45), cb0_084x, int2(0, 0));
    float4 _66 = t0.SampleBias(s0, float2(_53, _54), cb0_084x, int2(0, 0));
    float _68 = _66.x * _64.x;
    float _69 = cb1_121y + 1.0f;
    float _70 = _69 * cb1_121z;
    float _71 = cb1_121y + -0.0010000000474974513f;
    float _72 = _71 - _70;
    float _73 = _72 + _68;
    bool _74 = (_73 < 0.0f);
    // if (_74) discard;  // character fade (dissolve)
  }
  bool _76 = (TEXCOORD_5.z < 0.0f);
  if (_76) discard;
}
