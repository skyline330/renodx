// EXODUS Demo (UE 5.5.4.0)

#include "../lutbuilderoutput.hlsli"

Texture2D<float4> t0 : register(t0);

cbuffer cb0 : register(b0) {
  float cb0_005x : packoffset(c005.x);
  float cb0_005y : packoffset(c005.y);
  float cb0_013x : packoffset(c013.x);
  float cb0_013y : packoffset(c013.y);
  float cb0_013z : packoffset(c013.z);
  float cb0_013w : packoffset(c013.w);
  float cb0_014x : packoffset(c014.x);
  float cb0_014y : packoffset(c014.y);
  float cb0_014z : packoffset(c014.z);
  float cb0_015x : packoffset(c015.x);
  float cb0_015y : packoffset(c015.y);
  float cb0_015z : packoffset(c015.z);
  float cb0_015w : packoffset(c015.w);
  float cb0_016x : packoffset(c016.x);
  float cb0_016y : packoffset(c016.y);
  float cb0_016z : packoffset(c016.z);
  float cb0_016w : packoffset(c016.w);
  float cb0_017x : packoffset(c017.x);
  float cb0_017y : packoffset(c017.y);
  float cb0_017z : packoffset(c017.z);
  float cb0_017w : packoffset(c017.w);
  float cb0_018x : packoffset(c018.x);
  float cb0_018y : packoffset(c018.y);
  float cb0_018z : packoffset(c018.z);
  float cb0_018w : packoffset(c018.w);
  float cb0_019x : packoffset(c019.x);
  float cb0_019y : packoffset(c019.y);
  float cb0_019z : packoffset(c019.z);
  float cb0_019w : packoffset(c019.w);
  float cb0_020x : packoffset(c020.x);
  float cb0_020y : packoffset(c020.y);
  float cb0_020z : packoffset(c020.z);
  float cb0_020w : packoffset(c020.w);
  float cb0_021x : packoffset(c021.x);
  float cb0_021y : packoffset(c021.y);
  float cb0_021z : packoffset(c021.z);
  float cb0_021w : packoffset(c021.w);
  float cb0_022x : packoffset(c022.x);
  float cb0_022y : packoffset(c022.y);
  float cb0_022z : packoffset(c022.z);
  float cb0_022w : packoffset(c022.w);
  float cb0_023x : packoffset(c023.x);
  float cb0_023y : packoffset(c023.y);
  float cb0_023z : packoffset(c023.z);
  float cb0_023w : packoffset(c023.w);
  float cb0_024x : packoffset(c024.x);
  float cb0_024y : packoffset(c024.y);
  float cb0_024z : packoffset(c024.z);
  float cb0_024w : packoffset(c024.w);
  float cb0_025x : packoffset(c025.x);
  float cb0_025y : packoffset(c025.y);
  float cb0_025z : packoffset(c025.z);
  float cb0_025w : packoffset(c025.w);
  float cb0_026x : packoffset(c026.x);
  float cb0_026y : packoffset(c026.y);
  float cb0_026z : packoffset(c026.z);
  float cb0_026w : packoffset(c026.w);
  float cb0_027x : packoffset(c027.x);
  float cb0_027y : packoffset(c027.y);
  float cb0_027z : packoffset(c027.z);
  float cb0_027w : packoffset(c027.w);
  float cb0_028x : packoffset(c028.x);
  float cb0_028y : packoffset(c028.y);
  float cb0_028z : packoffset(c028.z);
  float cb0_028w : packoffset(c028.w);
  float cb0_029x : packoffset(c029.x);
  float cb0_029y : packoffset(c029.y);
  float cb0_029z : packoffset(c029.z);
  float cb0_029w : packoffset(c029.w);
  float cb0_030x : packoffset(c030.x);
  float cb0_030y : packoffset(c030.y);
  float cb0_030z : packoffset(c030.z);
  float cb0_030w : packoffset(c030.w);
  float cb0_031x : packoffset(c031.x);
  float cb0_031y : packoffset(c031.y);
  float cb0_031z : packoffset(c031.z);
  float cb0_031w : packoffset(c031.w);
  float cb0_032x : packoffset(c032.x);
  float cb0_032y : packoffset(c032.y);
  float cb0_032z : packoffset(c032.z);
  float cb0_032w : packoffset(c032.w);
  float cb0_033x : packoffset(c033.x);
  float cb0_033y : packoffset(c033.y);
  float cb0_033z : packoffset(c033.z);
  float cb0_033w : packoffset(c033.w);
  float cb0_034x : packoffset(c034.x);
  float cb0_034y : packoffset(c034.y);
  float cb0_034z : packoffset(c034.z);
  float cb0_034w : packoffset(c034.w);
  float cb0_035x : packoffset(c035.x);
  float cb0_035y : packoffset(c035.y);
  float cb0_035z : packoffset(c035.z);
  float cb0_035w : packoffset(c035.w);
  float cb0_036x : packoffset(c036.x);
  float cb0_036y : packoffset(c036.y);
  float cb0_036z : packoffset(c036.z);
  float cb0_036w : packoffset(c036.w);
  float cb0_037x : packoffset(c037.x);
  float cb0_037y : packoffset(c037.y);
  float cb0_037z : packoffset(c037.z);
  float cb0_037w : packoffset(c037.w);
  float cb0_038x : packoffset(c038.x);
  float cb0_038y : packoffset(c038.y);
  int cb0_038w : packoffset(c038.w);
  float cb0_039x : packoffset(c039.x);
  float cb0_039y : packoffset(c039.y);
  float cb0_039z : packoffset(c039.z);
  float cb0_040y : packoffset(c040.y);
  int cb0_041x : packoffset(c041.x);
};

cbuffer cb1 : register(b1) {
  float4 WorkingColorSpace_000[4] : packoffset(c000.x);
  float4 WorkingColorSpace_064[4] : packoffset(c004.x);
  float4 WorkingColorSpace_128[4] : packoffset(c008.x);
  float4 WorkingColorSpace_192[4] : packoffset(c012.x);
  float4 WorkingColorSpace_256[4] : packoffset(c016.x);
  int WorkingColorSpace_320 : packoffset(c020.x);
};

SamplerState s0 : register(s0);

// DXIL FirstbitHi: returns bit position counting from MSB (leading zeros count)
uint firstbithigh_msb(int value) {
  return (value == 0) ? 0xFFFFFFFF : (31u - firstbithigh(value));
}
uint firstbithigh_msb(uint value) {
  return (value == 0) ? 0xFFFFFFFF : (31u - firstbithigh(value));
}

float4 main(
    noperspective float2 TEXCOORD: TEXCOORD,
    precise noperspective float4 SV_Position: SV_Position,
    nointerpolation uint SV_RenderTargetArrayIndex: SV_RenderTargetArrayIndex) : SV_Target {
  float4 SV_Target;
  float _12;
  float _17;
  float _41;
  float _42;
  float _43;
  float _44;
  float _45;
  float _46;
  float _47;
  float _48;
  float _49;
  float _112;
  float _819;
  float _852;
  float _866;
  float _930;
  float _1121;
  float _1132;
  float _1143;
  float _1300;
  float _1301;
  float _1302;
  float _1313;
  float _1324;
  float _1335;
  bool _30;
  float _62;
  float _63;
  float _64;
  bool _91;
  float _95;
  float _126;
  float _133;
  float _136;
  float _141;
  float _142;
  float _144;
  bool _145;
  float _154;
  float _156;
  float _163;
  float _165;
  float _167;
  float _168;
  float _171;
  float _174;
  float _179;
  float _185;
  float _186;
  float _187;
  float _188;
  float _189;
  float _190;
  float _191;
  float _192;
  float _195;
  float _196;
  float _197;
  float _200;
  float _219;
  float _220;
  float _221;
  float _222;
  float _223;
  float _224;
  float _225;
  float _226;
  float _227;
  float _230;
  float _233;
  float _236;
  float _239;
  float _242;
  float _245;
  float _248;
  float _251;
  float _254;
  float _257;
  float _260;
  float _263;
  float _266;
  float _269;
  float _272;
  float _275;
  float _278;
  float _281;
  float _311;
  float _314;
  float _317;
  float _332;
  float _335;
  float _338;
  float _339;
  float _343;
  float _344;
  float _345;
  float _357;
  float _373;
  float _374;
  float _375;
  float _376;
  float _390;
  float _404;
  float _418;
  float _432;
  float _446;
  float _450;
  float _451;
  float _452;
  float _509;
  float _513;
  float _514;
  float _523;
  float _532;
  float _541;
  float _550;
  float _559;
  float _622;
  float _626;
  float _635;
  float _644;
  float _653;
  float _662;
  float _671;
  float _729;
  float _740;
  float _742;
  float _744;
  float _759;
  float _760;
  float _761;
  float _764;
  float _767;
  float _770;
  float _774;
  float _779;
  float _792;
  float _793;
  float _794;
  float _795;
  float _799;
  float _810;
  float _820;
  float _821;
  float _822;
  float _823;
  float _830;
  float _833;
  float _835;
  bool _838;
  bool _839;
  bool _840;
  bool _841;
  float _857;
  float _870;
  float _874;
  float _880;
  float _890;
  float _891;
  float _892;
  float _893;
  float _908;
  float _910;
  float _912;
  float _921;
  float _933;
  float _935;
  float _939;
  float _940;
  float _941;
  float _945;
  float _946;
  float _947;
  float _948;
  float _950;
  float _951;
  float _952;
  float _953;
  float _972;
  float _974;
  float _999;
  float _1000;
  float _1001;
  float _1008;
  float _1012;
  float _1013;
  float _1014;
  bool _1015;
  float _1019;
  float _1020;
  float _1021;
  float _1040;
  float _1041;
  float _1042;
  float _1043;
  float _1063;
  float _1064;
  float _1065;
  float _1081;
  float _1082;
  float _1083;
  float _1108;
  float _1109;
  float _1110;
  float _1147;
  float _1154;
  float _1155;
  float _1156;
  float _1158;
  float4 _1161;
  float4 _1168;
  float _1187;
  float _1188;
  float _1189;
  float _1211;
  float _1212;
  float _1213;
  float _1239;
  float _1240;
  float _1241;
  float _1262;
  float _1263;
  float _1264;
  float _1283;
  float _1286;
  float _1289;
  _12 = 0.5f / cb0_035x;
  _17 = cb0_035x + -1.0f;
  if (!(cb0_041x == 1)) {
    if (!(cb0_041x == 2)) {
      if (!(cb0_041x == 3)) {
        _30 = (cb0_041x == 4);
        _41 = select(_30, 1.0f, 1.705051064491272f);
        _42 = select(_30, 0.0f, -0.6217921376228333f);
        _43 = select(_30, 0.0f, -0.0832589864730835f);
        _44 = select(_30, 0.0f, -0.13025647401809692f);
        _45 = select(_30, 1.0f, 1.140804648399353f);
        _46 = select(_30, 0.0f, -0.010548308491706848f);
        _47 = select(_30, 0.0f, -0.024003351107239723f);
        _48 = select(_30, 0.0f, -0.1289689838886261f);
        _49 = select(_30, 1.0f, 1.1529725790023804f);
      } else {
        _41 = 0.6954522132873535f;
        _42 = 0.14067870378494263f;
        _43 = 0.16386906802654266f;
        _44 = 0.044794563204050064f;
        _45 = 0.8596711158752441f;
        _46 = 0.0955343171954155f;
        _47 = -0.005525882821530104f;
        _48 = 0.004025210160762072f;
        _49 = 1.0015007257461548f;
      }
    } else {
      _41 = 1.0258246660232544f;
      _42 = -0.020053181797266006f;
      _43 = -0.005771636962890625f;
      _44 = -0.002234415616840124f;
      _45 = 1.0045864582061768f;
      _46 = -0.002352118492126465f;
      _47 = -0.005013350863009691f;
      _48 = -0.025290070101618767f;
      _49 = 1.0303035974502563f;
    }
  } else {
    _41 = 1.3792141675949097f;
    _42 = -0.30886411666870117f;
    _43 = -0.0703500509262085f;
    _44 = -0.06933490186929703f;
    _45 = 1.08229660987854f;
    _46 = -0.012961871922016144f;
    _47 = -0.0021590073592960835f;
    _48 = -0.0454593189060688f;
    _49 = 1.0476183891296387f;
  }
  _62 = (exp2((((cb0_035x * (TEXCOORD.x - _12)) / _17) + -0.4340175986289978f) * 14.0f) * 0.18000000715255737f) + -0.002667719265446067f;
  _63 = (exp2((((cb0_035x * (TEXCOORD.y - _12)) / _17) + -0.4340175986289978f) * 14.0f) * 0.18000000715255737f) + -0.002667719265446067f;
  _64 = (exp2(((((float)((uint)(uint)(SV_RenderTargetArrayIndex))) / _17) + -0.4340175986289978f) * 14.0f) * 0.18000000715255737f) + -0.002667719265446067f;
  _91 = (cb0_038w != 0);
  _95 = 0.9994439482688904f / cb0_035y;
  if (!((cb0_035y * 1.0005563497543335f) <= 7000.0f)) {
    _112 = (((((1901800.0f - (_95 * 2006400000.0f)) * _95) + 247.47999572753906f) * _95) + 0.23703999817371368f);
  } else {
    _112 = (((((2967800.0f - (_95 * 4607000064.0f)) * _95) + 99.11000061035156f) * _95) + 0.24406300485134125f);
  }
  _126 = ((((cb0_035y * 1.2864121856637212e-07f) + 0.00015411825734190643f) * cb0_035y) + 0.8601177334785461f) / ((((cb0_035y * 7.081451371959702e-07f) + 0.0008424202096648514f) * cb0_035y) + 1.0f);
  _133 = cb0_035y * cb0_035y;
  _136 = ((((cb0_035y * 4.204816761443908e-08f) + 4.228062607580796e-05f) * cb0_035y) + 0.31739872694015503f) / ((1.0f - (cb0_035y * 2.8974181986995973e-05f)) + (_133 * 1.6145605741257896e-07f));
  _141 = ((_126 * 2.0f) + 4.0f) - (_136 * 8.0f);
  _142 = (_126 * 3.0f) / _141;
  _144 = (_136 * 2.0f) / _141;
  _145 = (cb0_035y < 4000.0f);
  _154 = ((cb0_035y + 1189.6199951171875f) * cb0_035y) + 1412139.875f;
  _156 = ((-1137581184.0f - (cb0_035y * 1916156.25f)) - (_133 * 1.5317699909210205f)) / (_154 * _154);
  _163 = (6193636.0f - (cb0_035y * 179.45599365234375f)) + _133;
  _165 = ((1974715392.0f - (cb0_035y * 705674.0f)) - (_133 * 308.60699462890625f)) / (_163 * _163);
  _167 = rsqrt(dot(float2(_156, _165), float2(_156, _165)));
  _168 = cb0_035z * 0.05000000074505806f;
  _171 = ((_168 * _165) * _167) + _126;
  _174 = _136 - ((_168 * _156) * _167);
  _179 = (4.0f - (_174 * 8.0f)) + (_171 * 2.0f);
  _185 = (((_171 * 3.0f) / _179) - _142) + select(_145, _142, _112);
  _186 = (((_174 * 2.0f) / _179) - _144) + select(_145, _144, (((_112 * 2.869999885559082f) + -0.2750000059604645f) - ((_112 * _112) * 3.0f)));
  _187 = select(_91, _185, 0.3127000033855438f);
  _188 = select(_91, _186, 0.32899999618530273f);
  _189 = select(_91, 0.3127000033855438f, _185);
  _190 = select(_91, 0.32899999618530273f, _186);
  _191 = max(_188, 1.000000013351432e-10f);
  _192 = _187 / _191;
  _195 = ((1.0f - _187) - _188) / _191;
  _196 = max(_190, 1.000000013351432e-10f);
  _197 = _189 / _196;
  _200 = ((1.0f - _189) - _190) / _196;
  _219 = mad(-0.16140000522136688f, _200, ((_197 * 0.8950999975204468f) + 0.266400009393692f)) / mad(-0.16140000522136688f, _195, ((_192 * 0.8950999975204468f) + 0.266400009393692f));
  _220 = mad(0.03669999912381172f, _200, (1.7135000228881836f - (_197 * 0.7501999735832214f))) / mad(0.03669999912381172f, _195, (1.7135000228881836f - (_192 * 0.7501999735832214f)));
  _221 = mad(1.0296000242233276f, _200, ((_197 * 0.03889999911189079f) + -0.06849999725818634f)) / mad(1.0296000242233276f, _195, ((_192 * 0.03889999911189079f) + -0.06849999725818634f));
  _222 = mad(_220, -0.7501999735832214f, 0.0f);
  _223 = mad(_220, 1.7135000228881836f, 0.0f);
  _224 = mad(_220, 0.03669999912381172f, -0.0f);
  _225 = mad(_221, 0.03889999911189079f, 0.0f);
  _226 = mad(_221, -0.06849999725818634f, 0.0f);
  _227 = mad(_221, 1.0296000242233276f, 0.0f);
  _230 = mad(0.1599626988172531f, _225, mad(-0.1470542997121811f, _222, (_219 * 0.883457362651825f)));
  _233 = mad(0.1599626988172531f, _226, mad(-0.1470542997121811f, _223, (_219 * 0.26293492317199707f)));
  _236 = mad(0.1599626988172531f, _227, mad(-0.1470542997121811f, _224, (_219 * -0.15930065512657166f)));
  _239 = mad(0.04929120093584061f, _225, mad(0.5183603167533875f, _222, (_219 * 0.38695648312568665f)));
  _242 = mad(0.04929120093584061f, _226, mad(0.5183603167533875f, _223, (_219 * 0.11516613513231277f)));
  _245 = mad(0.04929120093584061f, _227, mad(0.5183603167533875f, _224, (_219 * -0.0697740763425827f)));
  _248 = mad(0.9684867262840271f, _225, mad(0.04004279896616936f, _222, (_219 * -0.007634039502590895f)));
  _251 = mad(0.9684867262840271f, _226, mad(0.04004279896616936f, _223, (_219 * -0.0022720457054674625f)));
  _254 = mad(0.9684867262840271f, _227, mad(0.04004279896616936f, _224, (_219 * 0.0013765322510153055f)));
  _257 = mad(_236, (WorkingColorSpace_000[2].x), mad(_233, (WorkingColorSpace_000[1].x), (_230 * (WorkingColorSpace_000[0].x))));
  _260 = mad(_236, (WorkingColorSpace_000[2].y), mad(_233, (WorkingColorSpace_000[1].y), (_230 * (WorkingColorSpace_000[0].y))));
  _263 = mad(_236, (WorkingColorSpace_000[2].z), mad(_233, (WorkingColorSpace_000[1].z), (_230 * (WorkingColorSpace_000[0].z))));
  _266 = mad(_245, (WorkingColorSpace_000[2].x), mad(_242, (WorkingColorSpace_000[1].x), (_239 * (WorkingColorSpace_000[0].x))));
  _269 = mad(_245, (WorkingColorSpace_000[2].y), mad(_242, (WorkingColorSpace_000[1].y), (_239 * (WorkingColorSpace_000[0].y))));
  _272 = mad(_245, (WorkingColorSpace_000[2].z), mad(_242, (WorkingColorSpace_000[1].z), (_239 * (WorkingColorSpace_000[0].z))));
  _275 = mad(_254, (WorkingColorSpace_000[2].x), mad(_251, (WorkingColorSpace_000[1].x), (_248 * (WorkingColorSpace_000[0].x))));
  _278 = mad(_254, (WorkingColorSpace_000[2].y), mad(_251, (WorkingColorSpace_000[1].y), (_248 * (WorkingColorSpace_000[0].y))));
  _281 = mad(_254, (WorkingColorSpace_000[2].z), mad(_251, (WorkingColorSpace_000[1].z), (_248 * (WorkingColorSpace_000[0].z))));
  _311 = mad(mad((WorkingColorSpace_064[0].z), _281, mad((WorkingColorSpace_064[0].y), _272, (_263 * (WorkingColorSpace_064[0].x)))), _64, mad(mad((WorkingColorSpace_064[0].z), _278, mad((WorkingColorSpace_064[0].y), _269, (_260 * (WorkingColorSpace_064[0].x)))), _63, (mad((WorkingColorSpace_064[0].z), _275, mad((WorkingColorSpace_064[0].y), _266, (_257 * (WorkingColorSpace_064[0].x)))) * _62)));
  _314 = mad(mad((WorkingColorSpace_064[1].z), _281, mad((WorkingColorSpace_064[1].y), _272, (_263 * (WorkingColorSpace_064[1].x)))), _64, mad(mad((WorkingColorSpace_064[1].z), _278, mad((WorkingColorSpace_064[1].y), _269, (_260 * (WorkingColorSpace_064[1].x)))), _63, (mad((WorkingColorSpace_064[1].z), _275, mad((WorkingColorSpace_064[1].y), _266, (_257 * (WorkingColorSpace_064[1].x)))) * _62)));
  _317 = mad(mad((WorkingColorSpace_064[2].z), _281, mad((WorkingColorSpace_064[2].y), _272, (_263 * (WorkingColorSpace_064[2].x)))), _64, mad(mad((WorkingColorSpace_064[2].z), _278, mad((WorkingColorSpace_064[2].y), _269, (_260 * (WorkingColorSpace_064[2].x)))), _63, (mad((WorkingColorSpace_064[2].z), _275, mad((WorkingColorSpace_064[2].y), _266, (_257 * (WorkingColorSpace_064[2].x)))) * _62)));
  _332 = mad((WorkingColorSpace_128[0].z), _317, mad((WorkingColorSpace_128[0].y), _314, ((WorkingColorSpace_128[0].x) * _311)));
  _335 = mad((WorkingColorSpace_128[1].z), _317, mad((WorkingColorSpace_128[1].y), _314, ((WorkingColorSpace_128[1].x) * _311)));
  _338 = mad((WorkingColorSpace_128[2].z), _317, mad((WorkingColorSpace_128[2].y), _314, ((WorkingColorSpace_128[2].x) * _311)));
  _339 = dot(float3(_332, _335, _338), float3(0.2722287178039551f, 0.6740817427635193f, 0.053689517080783844f));
  _343 = (_332 / _339) + -1.0f;
  _344 = (_335 / _339) + -1.0f;
  _345 = (_338 / _339) + -1.0f;

  // _357 = (1.0f - exp2(((_339 * _339) * -4.0f) * cb0_036w)) * (1.0f - exp2(dot(float3(_343, _344, _345), float3(_343, _344, _345)) * -4.0f));
  _357 = (1.0f - exp2(((_339 * _339) * -4.0f) * 0.f)) * (1.0f - exp2(dot(float3(_343, _344, _345), float3(_343, _344, _345)) * -4.0f));

  _373 = ((mad(-0.06368321925401688f, _338, mad(-0.3292922377586365f, _335, (_332 * 1.3704125881195068f))) - _332) * _357) + _332;
  _374 = ((mad(-0.010861365124583244f, _338, mad(1.0970927476882935f, _335, (_332 * -0.08343357592821121f))) - _335) * _357) + _335;
  _375 = ((mad(1.2036951780319214f, _338, mad(-0.09862580895423889f, _335, (_332 * -0.02579331398010254f))) - _338) * _357) + _338;
  _376 = dot(float3(_373, _374, _375), float3(0.2722287178039551f, 0.6740817427635193f, 0.053689517080783844f));
  _390 = cb0_019w + cb0_024w;
  _404 = cb0_018w * cb0_023w;
  _418 = cb0_017w * cb0_022w;
  _432 = cb0_016w * cb0_021w;
  _446 = cb0_015w * cb0_020w;
  _450 = _373 - _376;
  _451 = _374 - _376;
  _452 = _375 - _376;
  _509 = saturate(_376 / cb0_035w);
  _513 = (_509 * _509) * (3.0f - (_509 * 2.0f));
  _514 = 1.0f - _513;
  _523 = cb0_019w + cb0_034w;
  _532 = cb0_018w * cb0_033w;
  _541 = cb0_017w * cb0_032w;
  _550 = cb0_016w * cb0_031w;
  _559 = cb0_015w * cb0_030w;
  _622 = saturate((_376 - cb0_036x) / (cb0_036y - cb0_036x));
  _626 = (_622 * _622) * (3.0f - (_622 * 2.0f));
  _635 = cb0_019w + cb0_029w;
  _644 = cb0_018w * cb0_028w;
  _653 = cb0_017w * cb0_027w;
  _662 = cb0_016w * cb0_026w;
  _671 = cb0_015w * cb0_025w;
  _729 = _513 - _626;
  _740 = ((_626 * (((cb0_019x + cb0_034x) + _523) + (((cb0_018x * cb0_033x) * _532) * exp2(log2(exp2(((cb0_016x * cb0_031x) * _550) * log2(max(0.0f, ((((cb0_015x * cb0_030x) * _559) * _450) + _376)) * 5.55555534362793f)) * 0.18000000715255737f) * (1.0f / ((cb0_017x * cb0_032x) * _541)))))) + (_514 * (((cb0_019x + cb0_024x) + _390) + (((cb0_018x * cb0_023x) * _404) * exp2(log2(exp2(((cb0_016x * cb0_021x) * _432) * log2(max(0.0f, ((((cb0_015x * cb0_020x) * _446) * _450) + _376)) * 5.55555534362793f)) * 0.18000000715255737f) * (1.0f / ((cb0_017x * cb0_022x) * _418))))))) + ((((cb0_019x + cb0_029x) + _635) + (((cb0_018x * cb0_028x) * _644) * exp2(log2(exp2(((cb0_016x * cb0_026x) * _662) * log2(max(0.0f, ((((cb0_015x * cb0_025x) * _671) * _450) + _376)) * 5.55555534362793f)) * 0.18000000715255737f) * (1.0f / ((cb0_017x * cb0_027x) * _653))))) * _729);
  _742 = ((_626 * (((cb0_019y + cb0_034y) + _523) + (((cb0_018y * cb0_033y) * _532) * exp2(log2(exp2(((cb0_016y * cb0_031y) * _550) * log2(max(0.0f, ((((cb0_015y * cb0_030y) * _559) * _451) + _376)) * 5.55555534362793f)) * 0.18000000715255737f) * (1.0f / ((cb0_017y * cb0_032y) * _541)))))) + (_514 * (((cb0_019y + cb0_024y) + _390) + (((cb0_018y * cb0_023y) * _404) * exp2(log2(exp2(((cb0_016y * cb0_021y) * _432) * log2(max(0.0f, ((((cb0_015y * cb0_020y) * _446) * _451) + _376)) * 5.55555534362793f)) * 0.18000000715255737f) * (1.0f / ((cb0_017y * cb0_022y) * _418))))))) + ((((cb0_019y + cb0_029y) + _635) + (((cb0_018y * cb0_028y) * _644) * exp2(log2(exp2(((cb0_016y * cb0_026y) * _662) * log2(max(0.0f, ((((cb0_015y * cb0_025y) * _671) * _451) + _376)) * 5.55555534362793f)) * 0.18000000715255737f) * (1.0f / ((cb0_017y * cb0_027y) * _653))))) * _729);
  _744 = ((_626 * (((cb0_019z + cb0_034z) + _523) + (((cb0_018z * cb0_033z) * _532) * exp2(log2(exp2(((cb0_016z * cb0_031z) * _550) * log2(max(0.0f, ((((cb0_015z * cb0_030z) * _559) * _452) + _376)) * 5.55555534362793f)) * 0.18000000715255737f) * (1.0f / ((cb0_017z * cb0_032z) * _541)))))) + (_514 * (((cb0_019z + cb0_024z) + _390) + (((cb0_018z * cb0_023z) * _404) * exp2(log2(exp2(((cb0_016z * cb0_021z) * _432) * log2(max(0.0f, ((((cb0_015z * cb0_020z) * _446) * _452) + _376)) * 5.55555534362793f)) * 0.18000000715255737f) * (1.0f / ((cb0_017z * cb0_022z) * _418))))))) + ((((cb0_019z + cb0_029z) + _635) + (((cb0_018z * cb0_028z) * _644) * exp2(log2(exp2(((cb0_016z * cb0_026z) * _662) * log2(max(0.0f, ((((cb0_015z * cb0_025z) * _671) * _452) + _376)) * 5.55555534362793f)) * 0.18000000715255737f) * (1.0f / ((cb0_017z * cb0_027z) * _653))))) * _729);

  UECbufferConfig cb_config = CreateCbufferConfig();
  cb_config.ue_filmblackclip = cb0_038x;
  cb_config.ue_filmtoe = cb0_037z;
  cb_config.ue_filmshoulder = cb0_037w;
  cb_config.ue_filmslope = cb0_037y;
  cb_config.ue_filmwhiteclip = cb0_038y;
  cb_config.ue_tonecurveammount = cb0_037x;
  cb_config.ue_mappingpolynomial = float3(cb0_039x, cb0_039y, cb0_039z);
  cb_config.ue_overlaycolor = float4(cb0_013x, cb0_013y, cb0_013z, cb0_013w);
  cb_config.ue_bluecorrection = cb0_036z;
  cb_config.ue_colorscale = float3(cb0_014x, cb0_014y, cb0_014z);
  float4 lutweights[2] = { float4(cb0_005x, cb0_005y, 0.f, 0.f), float4(0.f, 0.f, 0.f, 0.f) };
  cb_config.ue_lutweights = lutweights;

  cb_config.ue_srgb_only = true;
  cb_config.ue_output_exponent = cb0_040y;

  float4 output = ProcessLutbuilder(float3(_740, _742, _744), s0, t0, cb_config, SV_Target, 3u);
  SV_Target = output;
  return SV_Target;

  _759 = ((mad(0.061360642313957214f, _744, mad(-4.540197551250458e-09f, _742, (_740 * 0.9386394023895264f))) - _740) * cb0_036z) + _740;
  _760 = ((mad(0.169205904006958f, _744, mad(0.8307942152023315f, _742, (_740 * 6.775371730327606e-08f))) - _742) * cb0_036z) + _742;
  _761 = (mad(-2.3283064365386963e-10f, _742, (_740 * -9.313225746154785e-10f)) * cb0_036z) + _744;
  _764 = mad(0.16386905312538147f, _761, mad(0.14067868888378143f, _760, (_759 * 0.6954522132873535f)));
  _767 = mad(0.0955343246459961f, _761, mad(0.8596711158752441f, _760, (_759 * 0.044794581830501556f)));
  _770 = mad(1.0015007257461548f, _761, mad(0.004025210160762072f, _760, (_759 * -0.005525882821530104f)));
  _774 = max(max(_764, _767), _770);
  _779 = (max(_774, 1.000000013351432e-10f) - max(min(min(_764, _767), _770), 1.000000013351432e-10f)) / max(_774, 0.009999999776482582f);
  _792 = ((_767 + _764) + _770) + (sqrt((((_770 - _767) * _770) + ((_767 - _764) * _767)) + ((_764 - _770) * _764)) * 1.75f);
  _793 = _792 * 0.3333333432674408f;
  _794 = _779 + -0.4000000059604645f;
  _795 = _794 * 5.0f;
  _799 = max((1.0f - abs(_794 * 2.5f)), 0.0f);
  _810 = ((float((int)(((int)(uint)((int)(_795 > 0.0f))) - ((int)(uint)((int)(_795 < 0.0f))))) * (1.0f - (_799 * _799))) + 1.0f) * 0.02500000037252903f;
  if (!(_793 <= 0.0533333346247673f)) {
    if (!(_793 >= 0.1599999964237213f)) {
      _819 = (((0.23999999463558197f / _792) + -0.5f) * _810);
    } else {
      _819 = 0.0f;
    }
  } else {
    _819 = _810;
  }
  _820 = _819 + 1.0f;
  _821 = _820 * _764;
  _822 = _820 * _767;
  _823 = _820 * _770;
  if (!((_821 == _822) && (_822 == _823))) {
    _830 = ((_821 * 2.0f) - _822) - _823;
    _833 = ((_767 - _770) * 1.7320507764816284f) * _820;
    _835 = atan(_833 / _830);
    _838 = (_830 < 0.0f);
    _839 = (_830 == 0.0f);
    _840 = (_833 >= 0.0f);
    _841 = (_833 < 0.0f);
    _852 = select((_840 && _839), 90.0f, select((_841 && _839), -90.0f, (select((_841 && _838), (_835 + -3.1415927410125732f), select((_840 && _838), (_835 + 3.1415927410125732f), _835)) * 57.2957763671875f)));
  } else {
    _852 = 0.0f;
  }
  _857 = min(max(select((_852 < 0.0f), (_852 + 360.0f), _852), 0.0f), 360.0f);
  if (_857 < -180.0f) {
    _866 = (_857 + 360.0f);
  } else {
    if (_857 > 180.0f) {
      _866 = (_857 + -360.0f);
    } else {
      _866 = _857;
    }
  }
  _870 = saturate(1.0f - abs(_866 * 0.014814814552664757f));
  _874 = (_870 * _870) * (3.0f - (_870 * 2.0f));
  _880 = ((_874 * _874) * ((_779 * 0.18000000715255737f) * (0.029999999329447746f - _821))) + _821;
  _890 = max(0.0f, mad(-0.21492856740951538f, _823, mad(-0.2365107536315918f, _822, (_880 * 1.4514392614364624f))));
  _891 = max(0.0f, mad(-0.09967592358589172f, _823, mad(1.17622971534729f, _822, (_880 * -0.07655377686023712f))));
  _892 = max(0.0f, mad(0.9977163076400757f, _823, mad(-0.006032449658960104f, _822, (_880 * 0.008316148072481155f))));
  _893 = dot(float3(_890, _891, _892), float3(0.2722287178039551f, 0.6740817427635193f, 0.053689517080783844f));
  _908 = (cb0_038x + 1.0f) - cb0_037z;
  _910 = cb0_038y + 1.0f;
  _912 = _910 - cb0_037w;
  if (cb0_037z > 0.800000011920929f) {
    _930 = (((0.8199999928474426f - cb0_037z) / cb0_037y) + -0.7447274923324585f);
  } else {
    _921 = (cb0_038x + 0.18000000715255737f) / _908;
    _930 = (-0.7447274923324585f - ((log2(_921 / (2.0f - _921)) * 0.3465735912322998f) * (_908 / cb0_037y)));
  }
  _933 = ((1.0f - cb0_037z) / cb0_037y) - _930;
  _935 = (cb0_037w / cb0_037y) - _933;
  _939 = log2(lerp(_893, _890, 0.9599999785423279f)) * 0.3010300099849701f;
  _940 = log2(lerp(_893, _891, 0.9599999785423279f)) * 0.3010300099849701f;
  _941 = log2(lerp(_893, _892, 0.9599999785423279f)) * 0.3010300099849701f;
  _945 = cb0_037y * (_939 + _933);
  _946 = cb0_037y * (_940 + _933);
  _947 = cb0_037y * (_941 + _933);
  _948 = _908 * 2.0f;
  _950 = (cb0_037y * -2.0f) / _908;
  _951 = _939 - _930;
  _952 = _940 - _930;
  _953 = _941 - _930;
  _972 = _912 * 2.0f;
  _974 = (cb0_037y * 2.0f) / _912;
  _999 = select((_939 < _930), ((_948 / (exp2((_951 * 1.4426950216293335f) * _950) + 1.0f)) - cb0_038x), _945);
  _1000 = select((_940 < _930), ((_948 / (exp2((_952 * 1.4426950216293335f) * _950) + 1.0f)) - cb0_038x), _946);
  _1001 = select((_941 < _930), ((_948 / (exp2((_953 * 1.4426950216293335f) * _950) + 1.0f)) - cb0_038x), _947);
  _1008 = _935 - _930;
  _1012 = saturate(_951 / _1008);
  _1013 = saturate(_952 / _1008);
  _1014 = saturate(_953 / _1008);
  _1015 = (_935 < _930);
  _1019 = select(_1015, (1.0f - _1012), _1012);
  _1020 = select(_1015, (1.0f - _1013), _1013);
  _1021 = select(_1015, (1.0f - _1014), _1014);
  _1040 = (((_1019 * _1019) * (select((_939 > _935), (_910 - (_972 / (exp2(((_939 - _935) * 1.4426950216293335f) * _974) + 1.0f))), _945) - _999)) * (3.0f - (_1019 * 2.0f))) + _999;
  _1041 = (((_1020 * _1020) * (select((_940 > _935), (_910 - (_972 / (exp2(((_940 - _935) * 1.4426950216293335f) * _974) + 1.0f))), _946) - _1000)) * (3.0f - (_1020 * 2.0f))) + _1000;
  _1042 = (((_1021 * _1021) * (select((_941 > _935), (_910 - (_972 / (exp2(((_941 - _935) * 1.4426950216293335f) * _974) + 1.0f))), _947) - _1001)) * (3.0f - (_1021 * 2.0f))) + _1001;
  _1043 = dot(float3(_1040, _1041, _1042), float3(0.2722287178039551f, 0.6740817427635193f, 0.053689517080783844f));
  _1063 = (cb0_037x * (max(0.0f, (lerp(_1043, _1040, 0.9300000071525574f))) - _759)) + _759;
  _1064 = (cb0_037x * (max(0.0f, (lerp(_1043, _1041, 0.9300000071525574f))) - _760)) + _760;
  _1065 = (cb0_037x * (max(0.0f, (lerp(_1043, _1042, 0.9300000071525574f))) - _761)) + _761;
  _1081 = ((mad(-0.06537103652954102f, _1065, mad(1.451815478503704e-06f, _1064, (_1063 * 1.065374732017517f))) - _1063) * cb0_036z) + _1063;
  _1082 = ((mad(-0.20366770029067993f, _1065, mad(1.2036634683609009f, _1064, (_1063 * -2.57161445915699e-07f))) - _1064) * cb0_036z) + _1064;
  _1083 = ((mad(0.9999996423721313f, _1065, mad(2.0954757928848267e-08f, _1064, (_1063 * 1.862645149230957e-08f))) - _1065) * cb0_036z) + _1065;
  _1108 = saturate(max(0.0f, mad((WorkingColorSpace_192[0].z), _1083, mad((WorkingColorSpace_192[0].y), _1082, ((WorkingColorSpace_192[0].x) * _1081)))));
  _1109 = saturate(max(0.0f, mad((WorkingColorSpace_192[1].z), _1083, mad((WorkingColorSpace_192[1].y), _1082, ((WorkingColorSpace_192[1].x) * _1081)))));
  _1110 = saturate(max(0.0f, mad((WorkingColorSpace_192[2].z), _1083, mad((WorkingColorSpace_192[2].y), _1082, ((WorkingColorSpace_192[2].x) * _1081)))));
  if (_1108 < 0.0031306699384003878f) {
    _1121 = (_1108 * 12.920000076293945f);
  } else {
    _1121 = (((pow(_1108, 0.4166666567325592f)) * 1.0549999475479126f) + -0.054999999701976776f);
  }
  if (_1109 < 0.0031306699384003878f) {
    _1132 = (_1109 * 12.920000076293945f);
  } else {
    _1132 = (((pow(_1109, 0.4166666567325592f)) * 1.0549999475479126f) + -0.054999999701976776f);
  }
  if (_1110 < 0.0031306699384003878f) {
    _1143 = (_1110 * 12.920000076293945f);
  } else {
    _1143 = (((pow(_1110, 0.4166666567325592f)) * 1.0549999475479126f) + -0.054999999701976776f);
  }
  _1147 = (_1132 * 0.9375f) + 0.03125f;
  _1154 = _1143 * 15.0f;
  _1155 = floor(_1154);
  _1156 = _1154 - _1155;
  _1158 = (((_1121 * 0.9375f) + 0.03125f) + _1155) * 0.0625f;
  _1161 = t0.Sample(s0, float2(_1158, _1147));
  _1168 = t0.Sample(s0, float2((_1158 + 0.0625f), _1147));
  _1187 = max(6.103519990574569e-05f, (((lerp(_1161.x, _1168.x, _1156)) * cb0_005y) + (cb0_005x * _1121)));
  _1188 = max(6.103519990574569e-05f, (((lerp(_1161.y, _1168.y, _1156)) * cb0_005y) + (cb0_005x * _1132)));
  _1189 = max(6.103519990574569e-05f, (((lerp(_1161.z, _1168.z, _1156)) * cb0_005y) + (cb0_005x * _1143)));
  _1211 = select((_1187 > 0.040449999272823334f), exp2(log2((_1187 * 0.9478672742843628f) + 0.05213269963860512f) * 2.4000000953674316f), (_1187 * 0.07739938050508499f));
  _1212 = select((_1188 > 0.040449999272823334f), exp2(log2((_1188 * 0.9478672742843628f) + 0.05213269963860512f) * 2.4000000953674316f), (_1188 * 0.07739938050508499f));
  _1213 = select((_1189 > 0.040449999272823334f), exp2(log2((_1189 * 0.9478672742843628f) + 0.05213269963860512f) * 2.4000000953674316f), (_1189 * 0.07739938050508499f));
  _1239 = cb0_014x * (((cb0_039y + (cb0_039x * _1211)) * _1211) + cb0_039z);
  _1240 = cb0_014y * (((cb0_039y + (cb0_039x * _1212)) * _1212) + cb0_039z);
  _1241 = cb0_014z * (((cb0_039y + (cb0_039x * _1213)) * _1213) + cb0_039z);
  _1262 = exp2(log2(max(0.0f, (lerp(_1239, cb0_013x, cb0_013w)))) * cb0_040y);
  _1263 = exp2(log2(max(0.0f, (lerp(_1240, cb0_013y, cb0_013w)))) * cb0_040y);
  _1264 = exp2(log2(max(0.0f, (lerp(_1241, cb0_013z, cb0_013w)))) * cb0_040y);
  if (WorkingColorSpace_320 == 0) {
    _1283 = mad((WorkingColorSpace_128[0].z), _1264, mad((WorkingColorSpace_128[0].y), _1263, ((WorkingColorSpace_128[0].x) * _1262)));
    _1286 = mad((WorkingColorSpace_128[1].z), _1264, mad((WorkingColorSpace_128[1].y), _1263, ((WorkingColorSpace_128[1].x) * _1262)));
    _1289 = mad((WorkingColorSpace_128[2].z), _1264, mad((WorkingColorSpace_128[2].y), _1263, ((WorkingColorSpace_128[2].x) * _1262)));
    _1300 = mad(_43, _1289, mad(_42, _1286, (_1283 * _41)));
    _1301 = mad(_46, _1289, mad(_45, _1286, (_1283 * _44)));
    _1302 = mad(_49, _1289, mad(_48, _1286, (_1283 * _47)));
  } else {
    _1300 = _1262;
    _1301 = _1263;
    _1302 = _1264;
  }
  if (_1300 < 0.0031306699384003878f) {
    _1313 = (_1300 * 12.920000076293945f);
  } else {
    _1313 = (((pow(_1300, 0.4166666567325592f)) * 1.0549999475479126f) + -0.054999999701976776f);
  }
  if (_1301 < 0.0031306699384003878f) {
    _1324 = (_1301 * 12.920000076293945f);
  } else {
    _1324 = (((pow(_1301, 0.4166666567325592f)) * 1.0549999475479126f) + -0.054999999701976776f);
  }
  if (_1302 < 0.0031306699384003878f) {
    _1335 = (_1302 * 12.920000076293945f);
  } else {
    _1335 = (((pow(_1302, 0.4166666567325592f)) * 1.0549999475479126f) + -0.054999999701976776f);
  }
  SV_Target.x = (_1313 * 0.9523810148239136f);
  SV_Target.y = (_1324 * 0.9523810148239136f);
  SV_Target.z = (_1335 * 0.9523810148239136f);
  SV_Target.w = 0.0f;
  return SV_Target;
}
