shader_type canvas_item;
// The rivers, ponds and sea with their banks and beaches, over the ground.
// region_tint.gdshaderinc draws it, without what it never needs.
#define relief_form 0
#define waters_alone true
#define canopy false
#define waters_over false
#define ground_life false
#define planks false
#define ice_life false
#define meadow_life false
#define paved_life false
#define floor_life false
#define sand_ground false
#define burnt_life false
#define mined_life false
#include "res://shaders/region_tint.gdshaderinc"
