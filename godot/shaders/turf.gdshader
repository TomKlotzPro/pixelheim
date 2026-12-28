shader_type canvas_item;
// Turf that came in round a cave's pool (RoofGarden): our own hand's drawing,
// open where the pool lies (pools.gdshaderinc), its bank left bare and wet.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/plain_light.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"
#include "res://shaders/pools.gdshaderinc"

uniform sampler2D pools : filter_linear, repeat_disable, hint_default_black;
uniform vec2 map_pixels = vec2(16.0);
// The most of the bank left bare, in pixels.
const float BANK = 5.0;

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 px = floor(world_pos) + 0.5;
	// Blades stand out over the bank here and there.
	float bare = BANK * value_noise(px / vec2(5.0, 4.0) + 3.7) + 1.5 * hash(vec2(px.x, 4.0));
	COLOR.a *= step(pool_at(pools, px, map_pixels), -bare);
}
