#ifndef SRC_ZENLESS_ZONE_ZERO_SHARED_H_
#define SRC_ZENLESS_ZONE_ZERO_SHARED_H_

#define RENODX_PEAK_WHITE_NITS                 shader_injection.peak_white_nits
#define RENODX_DIFFUSE_WHITE_NITS              shader_injection.diffuse_white_nits
#define RENODX_GRAPHICS_WHITE_NITS             shader_injection.graphics_white_nits
#define RENODX_COLOR_GRADE_STRENGTH            1.f
#define RENODX_COLOR_GRADE_LUT_STRENGTH        shader_injection.color_grade_lut_strength
#define RENODX_COLOR_GRADE_LUT_SCALING         shader_injection.color_grade_lut_scaling
#define RENODX_TONE_MAP_TYPE                   shader_injection.tone_map_type
#define RENODX_TONE_MAP_HUE_SHIFT              0.f  // shader_injection.tone_map_hue_shift
#define RENODX_GAMMA_CORRECTION                shader_injection.gamma_correction
#define RENODX_TONE_MAP_HUE_PROCESSOR          shader_injection.tone_map_hue_processor
#define RENODX_TONE_MAP_EXPOSURE               shader_injection.tone_map_exposure
#define RENODX_TONE_MAP_HIGHLIGHTS             shader_injection.tone_map_highlights
#define RENODX_TONE_MAP_SHADOWS                shader_injection.tone_map_shadows
#define RENODX_TONE_MAP_CONTRAST               shader_injection.tone_map_contrast
#define RENODX_TONE_MAP_SATURATION             shader_injection.tone_map_saturation
#define RENODX_TONE_MAP_DECHROMA               shader_injection.tone_map_dechroma
#define RENODX_TONE_MAP_HIGHLIGHT_SATURATION   shader_injection.tone_map_highlight_saturation
#define RENODX_TONE_MAP_BLOWOUT                shader_injection.tone_map_blowout
#define RENODX_TONE_MAP_FLARE                  shader_injection.tone_map_flare
#define RENODX_INTERMEDIATE_ENCODING           renodx::draw::ENCODING_NONE
#define RENODX_SWAP_CHAIN_GAMMA_CORRECTION     RENODX_GAMMA_CORRECTION
#define RENODX_SWAP_CHAIN_CUSTOM_COLOR_SPACE   shader_injection.swap_chain_custom_color_space
#define RENODX_SWAP_CHAIN_CLAMP_COLOR_SPACE    shader_injection.swap_chain_clamp_color_space
#define RENODX_SWAP_CHAIN_ENCODING             shader_injection.swap_chain_encoding
#define RENODX_SWAP_CHAIN_ENCODING_COLOR_SPACE shader_injection.swap_chain_encoding_color_space

#define RENODX_RENO_DRT_TONE_MAP_METHOD               renodx::tonemap::renodrt::config::tone_map_method::NEUTWO
#define RENODX_RENO_DRT_WHITE_CLIP                    shader_injection.tone_map_white_clip
#define RENODX_RENO_DRT_NEUTRAL_SDR_CLAMP_PEAK        -1.f
#define RENODX_RENO_DRT_NEUTRAL_SDR_CLAMP_COLOR_SPACE -1.f
#define RENODX_RENO_DRT_NEUTRAL_SDR_TONE_MAP_METHOD   renodx::tonemap::renodrt::config::tone_map_method::NEUTWO
#define RENODX_RENO_DRT_NEUTRAL_SDR_WHITE_CLIP        20.f
#define CUSTOM_CONE_RESPONSE                          shader_injection.custom_cone_response
#define RENODX_RENO_DRT_SCALING_METHOD                renodx::tonemap::renodrt::config::scaling_method::MAX_CHANNEL
#define RENODX_TONE_MAP_WORKING_COLOR_SPACE           0.f

#define RENODX_TONE_MAP_TYPE_VANILLA   0.f
#define RENODX_TONE_MAP_TYPE_RENODRT   3.f
#define RENODX_TONE_MAP_TYPE_PSYCHOV17 4.f

#define CUSTOM_BLOOM                shader_injection.custom_bloom
#define CUSTOM_VIGNETTE             shader_injection.custom_vignette
#define CUSTOM_FILM_GRAIN           shader_injection.custom_film_grain
#define CUSTOM_RANDOM               shader_injection.custom_random
#define CUSTOM_RCAS                 shader_injection.custom_rcas
#define RENODX_VIDEO_NITS           shader_injection.tone_map_video_nits
#define RENODX_TONE_MAP_HDR_VIDEO   shader_injection.tone_map_hdr_video
#define CUSTOM_HIDE_UI              shader_injection.custom_hide_ui
#define CUSTOM_CHROMATIC_ABERRATION shader_injection.custom_chromatic_aberration
#define CUSTOM_SCREEN_WIDTH         shader_injection.custom_screen_width
#define CUSTOM_SCREEN_HEIGHT        shader_injection.custom_screen_height
// Per-draw flag injected via on_inject on a UI-only slot (always >= 0 in global settings). Keeps ShaderInjectData at
// 33 floats. RenoDX injects only the slots that fit in a nearly full root signature; slot 22 sits before
// custom_rcas/custom_vignette at 25..28, which the uberposts and upscaler copies already read, so it always arrives.
#define RENODX_UPSCALER_COLOR_SPACE_ENCODED (shader_injection.custom_screen_width < 0.f)

// Must be 32bit aligned
// Should be 4x32
// The size sets the root constant count RenoDX injects into the game's D3D12 root signatures; changing it
// invalidates the game's precompiled pipelines (enforced in addon.cpp).
struct ShaderInjectData {
  float peak_white_nits;
  float diffuse_white_nits;
  float graphics_white_nits;
  float custom_chromatic_aberration;
  float tone_map_type;
  float tone_map_exposure;
  float tone_map_highlights;
  float tone_map_shadows;
  float tone_map_contrast;
  float tone_map_saturation;
  float tone_map_highlight_saturation;
  float tone_map_blowout;
  float tone_map_flare;
  float tone_map_white_clip;
  float tone_map_hue_processor;
  float gamma_correction;

  float swap_chain_encoding;
  float swap_chain_encoding_color_space;
  float swap_chain_custom_color_space;
  float swap_chain_clamp_color_space;

  float color_grade_lut_strength;
  float color_grade_lut_scaling;
  float custom_screen_width;
  float custom_screen_height;

  float custom_bloom;
  float custom_rcas;
  float custom_film_grain;
  float custom_random;
  float custom_vignette;
  float custom_cone_response;
  float custom_hide_ui;

  float tone_map_video_nits;
  float tone_map_hdr_video;
};

#ifndef __cplusplus
#if ((__SHADER_TARGET_MAJOR == 5 && __SHADER_TARGET_MINOR >= 1) || __SHADER_TARGET_MAJOR >= 6)
cbuffer shader_injection : register(b13, space50) {
#elif (__SHADER_TARGET_MAJOR < 5) || ((__SHADER_TARGET_MAJOR == 5) && (__SHADER_TARGET_MINOR < 1))
cbuffer shader_injection : register(b13) {
#endif
  ShaderInjectData shader_injection : packoffset(c0);
}

#include "../../shaders/renodx.hlsl"
#endif

#endif  // SRC_ZENLESS_ZONE_ZERO_SHARED_H_
