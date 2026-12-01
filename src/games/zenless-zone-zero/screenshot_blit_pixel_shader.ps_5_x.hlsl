#include "../../shaders/color/srgb.hlsl"

// In-game camera save: converts the FP16 copy of the photo card to the 8-bit sRGB that Unity reads back. The card
// is linear sRGB with UI white at 1.0, and the capture blit (DX12 0xF1F5DD47, DX11 0xCF733AF0) already mapped the
// photo inside it to SDR. This assumes an sRGB-rendered card: a readback of another cloned RGBA8 texture would get
// encoded too (photo mode is the only one).

Texture2D<float4> card : register(t0);

float4 main(float4 position : SV_POSITION) : SV_TARGET {
  float4 color = card.Load(int3(int2(position.xy), 0));
  return float4(renodx::color::srgb::Encode(saturate(color.rgb)), saturate(color.a));
}
