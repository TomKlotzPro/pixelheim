shader_type canvas_item;
// The bridges, their planks' gaps showing the water under them.
// region_tint.gdshaderinc draws it, without what it never needs.
#define planks true
#define relief_form 0
#define canopy false
#define water_life false
#define waters_over false
#define ground_life false
#define year_life false
#define ice_life false
#define mire_patches false
#define meadow_life false
#define paved_life false
#define floor_life false
#define sand_ground false
#define burnt_life false
#define mined_life false
#define rock_life false
#define sea_life false
#include "res://shaders/region_tint.gdshaderinc"
