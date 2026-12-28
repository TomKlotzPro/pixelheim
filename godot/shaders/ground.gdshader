shader_type canvas_item;
// The open ground itself, but for its waters (ground_waters).
// region_tint.gdshaderinc draws it, without what it never needs.
#define relief_form 0
#define canopy false
#define water_life false
#define planks false
#define sea_life false
#include "res://shaders/region_tint.gdshaderinc"
