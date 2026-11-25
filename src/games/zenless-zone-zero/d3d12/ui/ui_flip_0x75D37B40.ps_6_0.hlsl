// Frame-generation UI vertical flip, run right before the UI texture is handed to Streamline / FidelityFX and
// composited. On RenoDX's FP16 clone, additive UI draws push alpha above 1; clamp it to match vanilla's
// R8G8B8A8_UNORM_SRGB output merger so generated frames and UI composites never see alpha > 1.
// Reads no shader_injection; addon.cpp skips injection in on_inject.

Texture2D<float4> t0 : register(t0);
SamplerState s0 : register(s0);

float4 main(
    noperspective float4 SV_Position: SV_Position,
    linear float2 TEXCOORD: TEXCOORD) : SV_Target {
  float4 color = t0.SampleLevel(s0, float2(TEXCOORD.x, 1.0f - TEXCOORD.y), 0.0f);
  color.a = saturate(color.a);
  return color;
}
