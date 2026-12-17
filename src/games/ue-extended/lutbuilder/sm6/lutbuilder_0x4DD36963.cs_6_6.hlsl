// EXODUS Demo (UE 5.5.4.0)

#include "../lutbuilderoutput.hlsli"

Texture2D<float4> t0 : register(t0);

Texture2D<float4> t1 : register(t1);

Texture2D<float4> t2 : register(t2);

RWTexture3D<float4> u0 : register(u0);

cbuffer cb0 : register(b0) {
  float cb0_005x : packoffset(c005.x);
  float cb0_005y : packoffset(c005.y);
  float cb0_005z : packoffset(c005.z);
  float cb0_005w : packoffset(c005.w);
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
  float cb0_042x : packoffset(c042.x);
  float cb0_042y : packoffset(c042.y);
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

SamplerState s1 : register(s1);

SamplerState s2 : register(s2);

// DXIL FirstbitHi: returns bit position counting from MSB (leading zeros count)
uint firstbithigh_msb(int value) {
  return (value == 0) ? 0xFFFFFFFF : (31u - firstbithigh(value));
}
uint firstbithigh_msb(uint value) {
  return (value == 0) ? 0xFFFFFFFF : (31u - firstbithigh(value));
}

[numthreads(8, 8, 8)]
void main(
    uint3 SV_DispatchThreadID: SV_DispatchThreadID,
    uint3 SV_GroupID: SV_GroupID,
    uint3 SV_GroupThreadID: SV_GroupThreadID,
    uint SV_GroupIndex: SV_GroupIndex) {
  float _26;
  float _31;
  float _55;
  float _56;
  float _57;
  float _58;
  float _59;
  float _60;
  float _61;
  float _62;
  float _63;
  float _126;
  float _833;
  float _866;
  float _880;
  float _944;
  float _1135;
  float _1146;
  float _1157;
  float _1352;
  float _1353;
  float _1354;
  float _1365;
  float _1376;
  float _1387;
  bool _44;
  float _76;
  float _77;
  float _78;
  bool _105;
  float _109;
  float _140;
  float _147;
  float _150;
  float _155;
  float _156;
  float _158;
  bool _159;
  float _168;
  float _170;
  float _177;
  float _179;
  float _181;
  float _182;
  float _185;
  float _188;
  float _193;
  float _199;
  float _200;
  float _201;
  float _202;
  float _203;
  float _204;
  float _205;
  float _206;
  float _209;
  float _210;
  float _211;
  float _214;
  float _233;
  float _234;
  float _235;
  float _236;
  float _237;
  float _238;
  float _239;
  float _240;
  float _241;
  float _244;
  float _247;
  float _250;
  float _253;
  float _256;
  float _259;
  float _262;
  float _265;
  float _268;
  float _271;
  float _274;
  float _277;
  float _280;
  float _283;
  float _286;
  float _289;
  float _292;
  float _295;
  float _325;
  float _328;
  float _331;
  float _346;
  float _349;
  float _352;
  float _353;
  float _357;
  float _358;
  float _359;
  float _371;
  float _387;
  float _388;
  float _389;
  float _390;
  float _404;
  float _418;
  float _432;
  float _446;
  float _460;
  float _464;
  float _465;
  float _466;
  float _523;
  float _527;
  float _528;
  float _537;
  float _546;
  float _555;
  float _564;
  float _573;
  float _636;
  float _640;
  float _649;
  float _658;
  float _667;
  float _676;
  float _685;
  float _743;
  float _754;
  float _756;
  float _758;
  float _773;
  float _774;
  float _775;
  float _778;
  float _781;
  float _784;
  float _788;
  float _793;
  float _806;
  float _807;
  float _808;
  float _809;
  float _813;
  float _824;
  float _834;
  float _835;
  float _836;
  float _837;
  float _844;
  float _847;
  float _849;
  bool _852;
  bool _853;
  bool _854;
  bool _855;
  float _871;
  float _884;
  float _888;
  float _894;
  float _904;
  float _905;
  float _906;
  float _907;
  float _922;
  float _924;
  float _926;
  float _935;
  float _947;
  float _949;
  float _953;
  float _954;
  float _955;
  float _959;
  float _960;
  float _961;
  float _962;
  float _964;
  float _965;
  float _966;
  float _967;
  float _986;
  float _988;
  float _1013;
  float _1014;
  float _1015;
  float _1022;
  float _1026;
  float _1027;
  float _1028;
  bool _1029;
  float _1033;
  float _1034;
  float _1035;
  float _1054;
  float _1055;
  float _1056;
  float _1057;
  float _1077;
  float _1078;
  float _1079;
  float _1095;
  float _1096;
  float _1097;
  float _1122;
  float _1123;
  float _1124;
  float _1161;
  float _1168;
  float _1169;
  float _1170;
  float _1172;
  float4 _1175;
  float _1179;
  float4 _1180;
  float4 _1202;
  float4 _1206;
  float4 _1228;
  float4 _1232;
  float _1251;
  float _1252;
  float _1253;
  float _1275;
  float _1276;
  float _1277;
  float _1303;
  float _1304;
  float _1305;
  float _1326;
  float _1327;
  float _1328;
  float _1335;
  float _1338;
  float _1341;
  _26 = 0.5f / cb0_035x;
  _31 = cb0_035x + -1.0f;
  if (!(cb0_041x == 1)) {
    if (!(cb0_041x == 2)) {
      if (!(cb0_041x == 3)) {
        _44 = (cb0_041x == 4);
        _55 = select(_44, 1.0f, 1.705051064491272f);
        _56 = select(_44, 0.0f, -0.6217921376228333f);
        _57 = select(_44, 0.0f, -0.0832589864730835f);
        _58 = select(_44, 0.0f, -0.13025647401809692f);
        _59 = select(_44, 1.0f, 1.140804648399353f);
        _60 = select(_44, 0.0f, -0.010548308491706848f);
        _61 = select(_44, 0.0f, -0.024003351107239723f);
        _62 = select(_44, 0.0f, -0.1289689838886261f);
        _63 = select(_44, 1.0f, 1.1529725790023804f);
      } else {
        _55 = 0.6954522132873535f;
        _56 = 0.14067870378494263f;
        _57 = 0.16386906802654266f;
        _58 = 0.044794563204050064f;
        _59 = 0.8596711158752441f;
        _60 = 0.0955343171954155f;
        _61 = -0.005525882821530104f;
        _62 = 0.004025210160762072f;
        _63 = 1.0015007257461548f;
      }
    } else {
      _55 = 1.0258246660232544f;
      _56 = -0.020053181797266006f;
      _57 = -0.005771636962890625f;
      _58 = -0.002234415616840124f;
      _59 = 1.0045864582061768f;
      _60 = -0.002352118492126465f;
      _61 = -0.005013350863009691f;
      _62 = -0.025290070101618767f;
      _63 = 1.0303035974502563f;
    }
  } else {
    _55 = 1.3792141675949097f;
    _56 = -0.30886411666870117f;
    _57 = -0.0703500509262085f;
    _58 = -0.06933490186929703f;
    _59 = 1.08229660987854f;
    _60 = -0.012961871922016144f;
    _61 = -0.0021590073592960835f;
    _62 = -0.0454593189060688f;
    _63 = 1.0476183891296387f;
  }
  _76 = (exp2((((cb0_035x * ((cb0_042x * (((float)((uint)SV_DispatchThreadID.x)) + 0.5f)) - _26)) / _31) + -0.4340175986289978f) * 14.0f) * 0.18000000715255737f) + -0.002667719265446067f;
  _77 = (exp2((((cb0_035x * ((cb0_042y * (((float)((uint)SV_DispatchThreadID.y)) + 0.5f)) - _26)) / _31) + -0.4340175986289978f) * 14.0f) * 0.18000000715255737f) + -0.002667719265446067f;
  _78 = (exp2(((((float)((uint)SV_DispatchThreadID.z)) / _31) + -0.4340175986289978f) * 14.0f) * 0.18000000715255737f) + -0.002667719265446067f;
  _105 = (cb0_038w != 0);
  _109 = 0.9994439482688904f / cb0_035y;
  if (!((cb0_035y * 1.0005563497543335f) <= 7000.0f)) {
    _126 = (((((1901800.0f - (_109 * 2006400000.0f)) * _109) + 247.47999572753906f) * _109) + 0.23703999817371368f);
  } else {
    _126 = (((((2967800.0f - (_109 * 4607000064.0f)) * _109) + 99.11000061035156f) * _109) + 0.24406300485134125f);
  }
  _140 = ((((cb0_035y * 1.2864121856637212e-07f) + 0.00015411825734190643f) * cb0_035y) + 0.8601177334785461f) / ((((cb0_035y * 7.081451371959702e-07f) + 0.0008424202096648514f) * cb0_035y) + 1.0f);
  _147 = cb0_035y * cb0_035y;
  _150 = ((((cb0_035y * 4.204816761443908e-08f) + 4.228062607580796e-05f) * cb0_035y) + 0.31739872694015503f) / ((1.0f - (cb0_035y * 2.8974181986995973e-05f)) + (_147 * 1.6145605741257896e-07f));
  _155 = ((_140 * 2.0f) + 4.0f) - (_150 * 8.0f);
  _156 = (_140 * 3.0f) / _155;
  _158 = (_150 * 2.0f) / _155;
  _159 = (cb0_035y < 4000.0f);
  _168 = ((cb0_035y + 1189.6199951171875f) * cb0_035y) + 1412139.875f;
  _170 = ((-1137581184.0f - (cb0_035y * 1916156.25f)) - (_147 * 1.5317699909210205f)) / (_168 * _168);
  _177 = (6193636.0f - (cb0_035y * 179.45599365234375f)) + _147;
  _179 = ((1974715392.0f - (cb0_035y * 705674.0f)) - (_147 * 308.60699462890625f)) / (_177 * _177);
  _181 = rsqrt(dot(float2(_170, _179), float2(_170, _179)));
  _182 = cb0_035z * 0.05000000074505806f;
  _185 = ((_182 * _179) * _181) + _140;
  _188 = _150 - ((_182 * _170) * _181);
  _193 = (4.0f - (_188 * 8.0f)) + (_185 * 2.0f);
  _199 = (((_185 * 3.0f) / _193) - _156) + select(_159, _156, _126);
  _200 = (((_188 * 2.0f) / _193) - _158) + select(_159, _158, (((_126 * 2.869999885559082f) + -0.2750000059604645f) - ((_126 * _126) * 3.0f)));
  _201 = select(_105, _199, 0.3127000033855438f);
  _202 = select(_105, _200, 0.32899999618530273f);
  _203 = select(_105, 0.3127000033855438f, _199);
  _204 = select(_105, 0.32899999618530273f, _200);
  _205 = max(_202, 1.000000013351432e-10f);
  _206 = _201 / _205;
  _209 = ((1.0f - _201) - _202) / _205;
  _210 = max(_204, 1.000000013351432e-10f);
  _211 = _203 / _210;
  _214 = ((1.0f - _203) - _204) / _210;
  _233 = mad(-0.16140000522136688f, _214, ((_211 * 0.8950999975204468f) + 0.266400009393692f)) / mad(-0.16140000522136688f, _209, ((_206 * 0.8950999975204468f) + 0.266400009393692f));
  _234 = mad(0.03669999912381172f, _214, (1.7135000228881836f - (_211 * 0.7501999735832214f))) / mad(0.03669999912381172f, _209, (1.7135000228881836f - (_206 * 0.7501999735832214f)));
  _235 = mad(1.0296000242233276f, _214, ((_211 * 0.03889999911189079f) + -0.06849999725818634f)) / mad(1.0296000242233276f, _209, ((_206 * 0.03889999911189079f) + -0.06849999725818634f));
  _236 = mad(_234, -0.7501999735832214f, 0.0f);
  _237 = mad(_234, 1.7135000228881836f, 0.0f);
  _238 = mad(_234, 0.03669999912381172f, -0.0f);
  _239 = mad(_235, 0.03889999911189079f, 0.0f);
  _240 = mad(_235, -0.06849999725818634f, 0.0f);
  _241 = mad(_235, 1.0296000242233276f, 0.0f);
  _244 = mad(0.1599626988172531f, _239, mad(-0.1470542997121811f, _236, (_233 * 0.883457362651825f)));
  _247 = mad(0.1599626988172531f, _240, mad(-0.1470542997121811f, _237, (_233 * 0.26293492317199707f)));
  _250 = mad(0.1599626988172531f, _241, mad(-0.1470542997121811f, _238, (_233 * -0.15930065512657166f)));
  _253 = mad(0.04929120093584061f, _239, mad(0.5183603167533875f, _236, (_233 * 0.38695648312568665f)));
  _256 = mad(0.04929120093584061f, _240, mad(0.5183603167533875f, _237, (_233 * 0.11516613513231277f)));
  _259 = mad(0.04929120093584061f, _241, mad(0.5183603167533875f, _238, (_233 * -0.0697740763425827f)));
  _262 = mad(0.9684867262840271f, _239, mad(0.04004279896616936f, _236, (_233 * -0.007634039502590895f)));
  _265 = mad(0.9684867262840271f, _240, mad(0.04004279896616936f, _237, (_233 * -0.0022720457054674625f)));
  _268 = mad(0.9684867262840271f, _241, mad(0.04004279896616936f, _238, (_233 * 0.0013765322510153055f)));
  _271 = mad(_250, (WorkingColorSpace_000[2].x), mad(_247, (WorkingColorSpace_000[1].x), (_244 * (WorkingColorSpace_000[0].x))));
  _274 = mad(_250, (WorkingColorSpace_000[2].y), mad(_247, (WorkingColorSpace_000[1].y), (_244 * (WorkingColorSpace_000[0].y))));
  _277 = mad(_250, (WorkingColorSpace_000[2].z), mad(_247, (WorkingColorSpace_000[1].z), (_244 * (WorkingColorSpace_000[0].z))));
  _280 = mad(_259, (WorkingColorSpace_000[2].x), mad(_256, (WorkingColorSpace_000[1].x), (_253 * (WorkingColorSpace_000[0].x))));
  _283 = mad(_259, (WorkingColorSpace_000[2].y), mad(_256, (WorkingColorSpace_000[1].y), (_253 * (WorkingColorSpace_000[0].y))));
  _286 = mad(_259, (WorkingColorSpace_000[2].z), mad(_256, (WorkingColorSpace_000[1].z), (_253 * (WorkingColorSpace_000[0].z))));
  _289 = mad(_268, (WorkingColorSpace_000[2].x), mad(_265, (WorkingColorSpace_000[1].x), (_262 * (WorkingColorSpace_000[0].x))));
  _292 = mad(_268, (WorkingColorSpace_000[2].y), mad(_265, (WorkingColorSpace_000[1].y), (_262 * (WorkingColorSpace_000[0].y))));
  _295 = mad(_268, (WorkingColorSpace_000[2].z), mad(_265, (WorkingColorSpace_000[1].z), (_262 * (WorkingColorSpace_000[0].z))));
  _325 = mad(mad((WorkingColorSpace_064[0].z), _295, mad((WorkingColorSpace_064[0].y), _286, (_277 * (WorkingColorSpace_064[0].x)))), _78, mad(mad((WorkingColorSpace_064[0].z), _292, mad((WorkingColorSpace_064[0].y), _283, (_274 * (WorkingColorSpace_064[0].x)))), _77, (mad((WorkingColorSpace_064[0].z), _289, mad((WorkingColorSpace_064[0].y), _280, (_271 * (WorkingColorSpace_064[0].x)))) * _76)));
  _328 = mad(mad((WorkingColorSpace_064[1].z), _295, mad((WorkingColorSpace_064[1].y), _286, (_277 * (WorkingColorSpace_064[1].x)))), _78, mad(mad((WorkingColorSpace_064[1].z), _292, mad((WorkingColorSpace_064[1].y), _283, (_274 * (WorkingColorSpace_064[1].x)))), _77, (mad((WorkingColorSpace_064[1].z), _289, mad((WorkingColorSpace_064[1].y), _280, (_271 * (WorkingColorSpace_064[1].x)))) * _76)));
  _331 = mad(mad((WorkingColorSpace_064[2].z), _295, mad((WorkingColorSpace_064[2].y), _286, (_277 * (WorkingColorSpace_064[2].x)))), _78, mad(mad((WorkingColorSpace_064[2].z), _292, mad((WorkingColorSpace_064[2].y), _283, (_274 * (WorkingColorSpace_064[2].x)))), _77, (mad((WorkingColorSpace_064[2].z), _289, mad((WorkingColorSpace_064[2].y), _280, (_271 * (WorkingColorSpace_064[2].x)))) * _76)));
  _346 = mad((WorkingColorSpace_128[0].z), _331, mad((WorkingColorSpace_128[0].y), _328, ((WorkingColorSpace_128[0].x) * _325)));
  _349 = mad((WorkingColorSpace_128[1].z), _331, mad((WorkingColorSpace_128[1].y), _328, ((WorkingColorSpace_128[1].x) * _325)));
  _352 = mad((WorkingColorSpace_128[2].z), _331, mad((WorkingColorSpace_128[2].y), _328, ((WorkingColorSpace_128[2].x) * _325)));
  _353 = dot(float3(_346, _349, _352), float3(0.2722287178039551f, 0.6740817427635193f, 0.053689517080783844f));
  _357 = (_346 / _353) + -1.0f;
  _358 = (_349 / _353) + -1.0f;
  _359 = (_352 / _353) + -1.0f;

  // _371 = (1.0f - exp2(((_353 * _353) * -4.0f) * cb0_036w)) * (1.0f - exp2(dot(float3(_357, _358, _359), float3(_357, _358, _359)) * -4.0f));
  _371 = (1.0f - exp2(((_353 * _353) * -4.0f) * 0.f)) * (1.0f - exp2(dot(float3(_357, _358, _359), float3(_357, _358, _359)) * -4.0f));

  _387 = ((mad(-0.06368321925401688f, _352, mad(-0.3292922377586365f, _349, (_346 * 1.3704125881195068f))) - _346) * _371) + _346;
  _388 = ((mad(-0.010861365124583244f, _352, mad(1.0970927476882935f, _349, (_346 * -0.08343357592821121f))) - _349) * _371) + _349;
  _389 = ((mad(1.2036951780319214f, _352, mad(-0.09862580895423889f, _349, (_346 * -0.02579331398010254f))) - _352) * _371) + _352;
  _390 = dot(float3(_387, _388, _389), float3(0.2722287178039551f, 0.6740817427635193f, 0.053689517080783844f));
  _404 = cb0_019w + cb0_024w;
  _418 = cb0_018w * cb0_023w;
  _432 = cb0_017w * cb0_022w;
  _446 = cb0_016w * cb0_021w;
  _460 = cb0_015w * cb0_020w;
  _464 = _387 - _390;
  _465 = _388 - _390;
  _466 = _389 - _390;
  _523 = saturate(_390 / cb0_035w);
  _527 = (_523 * _523) * (3.0f - (_523 * 2.0f));
  _528 = 1.0f - _527;
  _537 = cb0_019w + cb0_034w;
  _546 = cb0_018w * cb0_033w;
  _555 = cb0_017w * cb0_032w;
  _564 = cb0_016w * cb0_031w;
  _573 = cb0_015w * cb0_030w;
  _636 = saturate((_390 - cb0_036x) / (cb0_036y - cb0_036x));
  _640 = (_636 * _636) * (3.0f - (_636 * 2.0f));
  _649 = cb0_019w + cb0_029w;
  _658 = cb0_018w * cb0_028w;
  _667 = cb0_017w * cb0_027w;
  _676 = cb0_016w * cb0_026w;
  _685 = cb0_015w * cb0_025w;
  _743 = _527 - _640;
  _754 = ((_640 * (((cb0_019x + cb0_034x) + _537) + (((cb0_018x * cb0_033x) * _546) * exp2(log2(exp2(((cb0_016x * cb0_031x) * _564) * log2(max(0.0f, ((((cb0_015x * cb0_030x) * _573) * _464) + _390)) * 5.55555534362793f)) * 0.18000000715255737f) * (1.0f / ((cb0_017x * cb0_032x) * _555)))))) + (_528 * (((cb0_019x + cb0_024x) + _404) + (((cb0_018x * cb0_023x) * _418) * exp2(log2(exp2(((cb0_016x * cb0_021x) * _446) * log2(max(0.0f, ((((cb0_015x * cb0_020x) * _460) * _464) + _390)) * 5.55555534362793f)) * 0.18000000715255737f) * (1.0f / ((cb0_017x * cb0_022x) * _432))))))) + ((((cb0_019x + cb0_029x) + _649) + (((cb0_018x * cb0_028x) * _658) * exp2(log2(exp2(((cb0_016x * cb0_026x) * _676) * log2(max(0.0f, ((((cb0_015x * cb0_025x) * _685) * _464) + _390)) * 5.55555534362793f)) * 0.18000000715255737f) * (1.0f / ((cb0_017x * cb0_027x) * _667))))) * _743);
  _756 = ((_640 * (((cb0_019y + cb0_034y) + _537) + (((cb0_018y * cb0_033y) * _546) * exp2(log2(exp2(((cb0_016y * cb0_031y) * _564) * log2(max(0.0f, ((((cb0_015y * cb0_030y) * _573) * _465) + _390)) * 5.55555534362793f)) * 0.18000000715255737f) * (1.0f / ((cb0_017y * cb0_032y) * _555)))))) + (_528 * (((cb0_019y + cb0_024y) + _404) + (((cb0_018y * cb0_023y) * _418) * exp2(log2(exp2(((cb0_016y * cb0_021y) * _446) * log2(max(0.0f, ((((cb0_015y * cb0_020y) * _460) * _465) + _390)) * 5.55555534362793f)) * 0.18000000715255737f) * (1.0f / ((cb0_017y * cb0_022y) * _432))))))) + ((((cb0_019y + cb0_029y) + _649) + (((cb0_018y * cb0_028y) * _658) * exp2(log2(exp2(((cb0_016y * cb0_026y) * _676) * log2(max(0.0f, ((((cb0_015y * cb0_025y) * _685) * _465) + _390)) * 5.55555534362793f)) * 0.18000000715255737f) * (1.0f / ((cb0_017y * cb0_027y) * _667))))) * _743);
  _758 = ((_640 * (((cb0_019z + cb0_034z) + _537) + (((cb0_018z * cb0_033z) * _546) * exp2(log2(exp2(((cb0_016z * cb0_031z) * _564) * log2(max(0.0f, ((((cb0_015z * cb0_030z) * _573) * _466) + _390)) * 5.55555534362793f)) * 0.18000000715255737f) * (1.0f / ((cb0_017z * cb0_032z) * _555)))))) + (_528 * (((cb0_019z + cb0_024z) + _404) + (((cb0_018z * cb0_023z) * _418) * exp2(log2(exp2(((cb0_016z * cb0_021z) * _446) * log2(max(0.0f, ((((cb0_015z * cb0_020z) * _460) * _466) + _390)) * 5.55555534362793f)) * 0.18000000715255737f) * (1.0f / ((cb0_017z * cb0_022z) * _432))))))) + ((((cb0_019z + cb0_029z) + _649) + (((cb0_018z * cb0_028z) * _658) * exp2(log2(exp2(((cb0_016z * cb0_026z) * _676) * log2(max(0.0f, ((((cb0_015z * cb0_025z) * _685) * _466) + _390)) * 5.55555534362793f)) * 0.18000000715255737f) * (1.0f / ((cb0_017z * cb0_027z) * _667))))) * _743);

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
  float4 lutweights[2] = { float4(cb0_005x, cb0_005y, cb0_005z, cb0_005w), float4(0.f, 0.f, 0.f, 0.f) };
  cb_config.ue_lutweights = lutweights;

  cb_config.ue_srgb_only = true;
  cb_config.ue_output_exponent = cb0_040y;

  float4 output = ProcessLutbuilder(float3(_754, _756, _758), s0, s1, s2, t0, t1, t2, cb_config, u0[int3((uint)(SV_DispatchThreadID.x), (uint)(SV_DispatchThreadID.y), (uint)(SV_DispatchThreadID.z))], 3u);
  u0[int3((uint)(SV_DispatchThreadID.x), (uint)(SV_DispatchThreadID.y), (uint)(SV_DispatchThreadID.z))] = output;
  return;

  _773 = ((mad(0.061360642313957214f, _758, mad(-4.540197551250458e-09f, _756, (_754 * 0.9386394023895264f))) - _754) * cb0_036z) + _754;
  _774 = ((mad(0.169205904006958f, _758, mad(0.8307942152023315f, _756, (_754 * 6.775371730327606e-08f))) - _756) * cb0_036z) + _756;
  _775 = (mad(-2.3283064365386963e-10f, _756, (_754 * -9.313225746154785e-10f)) * cb0_036z) + _758;
  _778 = mad(0.16386905312538147f, _775, mad(0.14067868888378143f, _774, (_773 * 0.6954522132873535f)));
  _781 = mad(0.0955343246459961f, _775, mad(0.8596711158752441f, _774, (_773 * 0.044794581830501556f)));
  _784 = mad(1.0015007257461548f, _775, mad(0.004025210160762072f, _774, (_773 * -0.005525882821530104f)));
  _788 = max(max(_778, _781), _784);
  _793 = (max(_788, 1.000000013351432e-10f) - max(min(min(_778, _781), _784), 1.000000013351432e-10f)) / max(_788, 0.009999999776482582f);
  _806 = ((_781 + _778) + _784) + (sqrt((((_784 - _781) * _784) + ((_781 - _778) * _781)) + ((_778 - _784) * _778)) * 1.75f);
  _807 = _806 * 0.3333333432674408f;
  _808 = _793 + -0.4000000059604645f;
  _809 = _808 * 5.0f;
  _813 = max((1.0f - abs(_808 * 2.5f)), 0.0f);
  _824 = ((float((int)(((int)(uint)((int)(_809 > 0.0f))) - ((int)(uint)((int)(_809 < 0.0f))))) * (1.0f - (_813 * _813))) + 1.0f) * 0.02500000037252903f;
  if (!(_807 <= 0.0533333346247673f)) {
    if (!(_807 >= 0.1599999964237213f)) {
      _833 = (((0.23999999463558197f / _806) + -0.5f) * _824);
    } else {
      _833 = 0.0f;
    }
  } else {
    _833 = _824;
  }
  _834 = _833 + 1.0f;
  _835 = _834 * _778;
  _836 = _834 * _781;
  _837 = _834 * _784;
  if (!((_835 == _836) && (_836 == _837))) {
    _844 = ((_835 * 2.0f) - _836) - _837;
    _847 = ((_781 - _784) * 1.7320507764816284f) * _834;
    _849 = atan(_847 / _844);
    _852 = (_844 < 0.0f);
    _853 = (_844 == 0.0f);
    _854 = (_847 >= 0.0f);
    _855 = (_847 < 0.0f);
    _866 = select((_854 && _853), 90.0f, select((_855 && _853), -90.0f, (select((_855 && _852), (_849 + -3.1415927410125732f), select((_854 && _852), (_849 + 3.1415927410125732f), _849)) * 57.2957763671875f)));
  } else {
    _866 = 0.0f;
  }
  _871 = min(max(select((_866 < 0.0f), (_866 + 360.0f), _866), 0.0f), 360.0f);
  if (_871 < -180.0f) {
    _880 = (_871 + 360.0f);
  } else {
    if (_871 > 180.0f) {
      _880 = (_871 + -360.0f);
    } else {
      _880 = _871;
    }
  }
  _884 = saturate(1.0f - abs(_880 * 0.014814814552664757f));
  _888 = (_884 * _884) * (3.0f - (_884 * 2.0f));
  _894 = ((_888 * _888) * ((_793 * 0.18000000715255737f) * (0.029999999329447746f - _835))) + _835;
  _904 = max(0.0f, mad(-0.21492856740951538f, _837, mad(-0.2365107536315918f, _836, (_894 * 1.4514392614364624f))));
  _905 = max(0.0f, mad(-0.09967592358589172f, _837, mad(1.17622971534729f, _836, (_894 * -0.07655377686023712f))));
  _906 = max(0.0f, mad(0.9977163076400757f, _837, mad(-0.006032449658960104f, _836, (_894 * 0.008316148072481155f))));
  _907 = dot(float3(_904, _905, _906), float3(0.2722287178039551f, 0.6740817427635193f, 0.053689517080783844f));
  _922 = (cb0_038x + 1.0f) - cb0_037z;
  _924 = cb0_038y + 1.0f;
  _926 = _924 - cb0_037w;
  if (cb0_037z > 0.800000011920929f) {
    _944 = (((0.8199999928474426f - cb0_037z) / cb0_037y) + -0.7447274923324585f);
  } else {
    _935 = (cb0_038x + 0.18000000715255737f) / _922;
    _944 = (-0.7447274923324585f - ((log2(_935 / (2.0f - _935)) * 0.3465735912322998f) * (_922 / cb0_037y)));
  }
  _947 = ((1.0f - cb0_037z) / cb0_037y) - _944;
  _949 = (cb0_037w / cb0_037y) - _947;
  _953 = log2(lerp(_907, _904, 0.9599999785423279f)) * 0.3010300099849701f;
  _954 = log2(lerp(_907, _905, 0.9599999785423279f)) * 0.3010300099849701f;
  _955 = log2(lerp(_907, _906, 0.9599999785423279f)) * 0.3010300099849701f;
  _959 = cb0_037y * (_953 + _947);
  _960 = cb0_037y * (_954 + _947);
  _961 = cb0_037y * (_955 + _947);
  _962 = _922 * 2.0f;
  _964 = (cb0_037y * -2.0f) / _922;
  _965 = _953 - _944;
  _966 = _954 - _944;
  _967 = _955 - _944;
  _986 = _926 * 2.0f;
  _988 = (cb0_037y * 2.0f) / _926;
  _1013 = select((_953 < _944), ((_962 / (exp2((_965 * 1.4426950216293335f) * _964) + 1.0f)) - cb0_038x), _959);
  _1014 = select((_954 < _944), ((_962 / (exp2((_966 * 1.4426950216293335f) * _964) + 1.0f)) - cb0_038x), _960);
  _1015 = select((_955 < _944), ((_962 / (exp2((_967 * 1.4426950216293335f) * _964) + 1.0f)) - cb0_038x), _961);
  _1022 = _949 - _944;
  _1026 = saturate(_965 / _1022);
  _1027 = saturate(_966 / _1022);
  _1028 = saturate(_967 / _1022);
  _1029 = (_949 < _944);
  _1033 = select(_1029, (1.0f - _1026), _1026);
  _1034 = select(_1029, (1.0f - _1027), _1027);
  _1035 = select(_1029, (1.0f - _1028), _1028);
  _1054 = (((_1033 * _1033) * (select((_953 > _949), (_924 - (_986 / (exp2(((_953 - _949) * 1.4426950216293335f) * _988) + 1.0f))), _959) - _1013)) * (3.0f - (_1033 * 2.0f))) + _1013;
  _1055 = (((_1034 * _1034) * (select((_954 > _949), (_924 - (_986 / (exp2(((_954 - _949) * 1.4426950216293335f) * _988) + 1.0f))), _960) - _1014)) * (3.0f - (_1034 * 2.0f))) + _1014;
  _1056 = (((_1035 * _1035) * (select((_955 > _949), (_924 - (_986 / (exp2(((_955 - _949) * 1.4426950216293335f) * _988) + 1.0f))), _961) - _1015)) * (3.0f - (_1035 * 2.0f))) + _1015;
  _1057 = dot(float3(_1054, _1055, _1056), float3(0.2722287178039551f, 0.6740817427635193f, 0.053689517080783844f));
  _1077 = (cb0_037x * (max(0.0f, (lerp(_1057, _1054, 0.9300000071525574f))) - _773)) + _773;
  _1078 = (cb0_037x * (max(0.0f, (lerp(_1057, _1055, 0.9300000071525574f))) - _774)) + _774;
  _1079 = (cb0_037x * (max(0.0f, (lerp(_1057, _1056, 0.9300000071525574f))) - _775)) + _775;
  _1095 = ((mad(-0.06537103652954102f, _1079, mad(1.451815478503704e-06f, _1078, (_1077 * 1.065374732017517f))) - _1077) * cb0_036z) + _1077;
  _1096 = ((mad(-0.20366770029067993f, _1079, mad(1.2036634683609009f, _1078, (_1077 * -2.57161445915699e-07f))) - _1078) * cb0_036z) + _1078;
  _1097 = ((mad(0.9999996423721313f, _1079, mad(2.0954757928848267e-08f, _1078, (_1077 * 1.862645149230957e-08f))) - _1079) * cb0_036z) + _1079;
  _1122 = saturate(max(0.0f, mad((WorkingColorSpace_192[0].z), _1097, mad((WorkingColorSpace_192[0].y), _1096, ((WorkingColorSpace_192[0].x) * _1095)))));
  _1123 = saturate(max(0.0f, mad((WorkingColorSpace_192[1].z), _1097, mad((WorkingColorSpace_192[1].y), _1096, ((WorkingColorSpace_192[1].x) * _1095)))));
  _1124 = saturate(max(0.0f, mad((WorkingColorSpace_192[2].z), _1097, mad((WorkingColorSpace_192[2].y), _1096, ((WorkingColorSpace_192[2].x) * _1095)))));
  if (_1122 < 0.0031306699384003878f) {
    _1135 = (_1122 * 12.920000076293945f);
  } else {
    _1135 = (((pow(_1122, 0.4166666567325592f)) * 1.0549999475479126f) + -0.054999999701976776f);
  }
  if (_1123 < 0.0031306699384003878f) {
    _1146 = (_1123 * 12.920000076293945f);
  } else {
    _1146 = (((pow(_1123, 0.4166666567325592f)) * 1.0549999475479126f) + -0.054999999701976776f);
  }
  if (_1124 < 0.0031306699384003878f) {
    _1157 = (_1124 * 12.920000076293945f);
  } else {
    _1157 = (((pow(_1124, 0.4166666567325592f)) * 1.0549999475479126f) + -0.054999999701976776f);
  }
  _1161 = (_1146 * 0.9375f) + 0.03125f;
  _1168 = _1157 * 15.0f;
  _1169 = floor(_1168);
  _1170 = _1168 - _1169;
  _1172 = (_1169 + ((_1135 * 0.9375f) + 0.03125f)) * 0.0625f;
  _1175 = t0.SampleLevel(s0, float2(_1172, _1161), 0.0f);
  _1179 = _1172 + 0.0625f;
  _1180 = t0.SampleLevel(s0, float2(_1179, _1161), 0.0f);
  _1202 = t1.SampleLevel(s1, float2(_1172, _1161), 0.0f);
  _1206 = t1.SampleLevel(s1, float2(_1179, _1161), 0.0f);
  _1228 = t2.SampleLevel(s2, float2(_1172, _1161), 0.0f);
  _1232 = t2.SampleLevel(s2, float2(_1179, _1161), 0.0f);
  _1251 = max(6.103519990574569e-05f, (((((lerp(_1175.x, _1180.x, _1170)) * cb0_005y) + (cb0_005x * _1135)) + ((lerp(_1202.x, _1206.x, _1170)) * cb0_005z)) + ((lerp(_1228.x, _1232.x, _1170)) * cb0_005w)));
  _1252 = max(6.103519990574569e-05f, (((((lerp(_1175.y, _1180.y, _1170)) * cb0_005y) + (cb0_005x * _1146)) + ((lerp(_1202.y, _1206.y, _1170)) * cb0_005z)) + ((lerp(_1228.y, _1232.y, _1170)) * cb0_005w)));
  _1253 = max(6.103519990574569e-05f, (((((lerp(_1175.z, _1180.z, _1170)) * cb0_005y) + (cb0_005x * _1157)) + ((lerp(_1202.z, _1206.z, _1170)) * cb0_005z)) + ((lerp(_1228.z, _1232.z, _1170)) * cb0_005w)));
  _1275 = select((_1251 > 0.040449999272823334f), exp2(log2((_1251 * 0.9478672742843628f) + 0.05213269963860512f) * 2.4000000953674316f), (_1251 * 0.07739938050508499f));
  _1276 = select((_1252 > 0.040449999272823334f), exp2(log2((_1252 * 0.9478672742843628f) + 0.05213269963860512f) * 2.4000000953674316f), (_1252 * 0.07739938050508499f));
  _1277 = select((_1253 > 0.040449999272823334f), exp2(log2((_1253 * 0.9478672742843628f) + 0.05213269963860512f) * 2.4000000953674316f), (_1253 * 0.07739938050508499f));
  _1303 = cb0_014x * (((cb0_039y + (cb0_039x * _1275)) * _1275) + cb0_039z);
  _1304 = cb0_014y * (((cb0_039y + (cb0_039x * _1276)) * _1276) + cb0_039z);
  _1305 = cb0_014z * (((cb0_039y + (cb0_039x * _1277)) * _1277) + cb0_039z);
  _1326 = exp2(log2(max(0.0f, (lerp(_1303, cb0_013x, cb0_013w)))) * cb0_040y);
  _1327 = exp2(log2(max(0.0f, (lerp(_1304, cb0_013y, cb0_013w)))) * cb0_040y);
  _1328 = exp2(log2(max(0.0f, (lerp(_1305, cb0_013z, cb0_013w)))) * cb0_040y);
  if (WorkingColorSpace_320 == 0) {
    _1335 = mad((WorkingColorSpace_128[0].z), _1328, mad((WorkingColorSpace_128[0].y), _1327, ((WorkingColorSpace_128[0].x) * _1326)));
    _1338 = mad((WorkingColorSpace_128[1].z), _1328, mad((WorkingColorSpace_128[1].y), _1327, ((WorkingColorSpace_128[1].x) * _1326)));
    _1341 = mad((WorkingColorSpace_128[2].z), _1328, mad((WorkingColorSpace_128[2].y), _1327, ((WorkingColorSpace_128[2].x) * _1326)));
    _1352 = mad(_57, _1341, mad(_56, _1338, (_1335 * _55)));
    _1353 = mad(_60, _1341, mad(_59, _1338, (_1335 * _58)));
    _1354 = mad(_63, _1341, mad(_62, _1338, (_1335 * _61)));
  } else {
    _1352 = _1326;
    _1353 = _1327;
    _1354 = _1328;
  }
  if (_1352 < 0.0031306699384003878f) {
    _1365 = (_1352 * 12.920000076293945f);
  } else {
    _1365 = (((pow(_1352, 0.4166666567325592f)) * 1.0549999475479126f) + -0.054999999701976776f);
  }
  if (_1353 < 0.0031306699384003878f) {
    _1376 = (_1353 * 12.920000076293945f);
  } else {
    _1376 = (((pow(_1353, 0.4166666567325592f)) * 1.0549999475479126f) + -0.054999999701976776f);
  }
  if (_1354 < 0.0031306699384003878f) {
    _1387 = (_1354 * 12.920000076293945f);
  } else {
    _1387 = (((pow(_1354, 0.4166666567325592f)) * 1.0549999475479126f) + -0.054999999701976776f);
  }
  u0[int3((int)(SV_DispatchThreadID.x), (int)(SV_DispatchThreadID.y), (int)(SV_DispatchThreadID.z))] = float4((_1365 * 0.9523810148239136f), (_1376 * 0.9523810148239136f), (_1387 * 0.9523810148239136f), 0.0f);
}
