shader_type canvas_item;
// What a river, a pond or the mire shows of who and what stands on its bank
// (WaterMirror): their picture, drawn upside down by the node, in the water's
// own colours, and only where region_tint draws water (the bank's own test,
// water_bank.gdshaderinc). Near the bank it is whole; further down each row
// slips aside in whole pixels, and lies in level strokes the current pulls
// apart, as the ship's does on the sea (reflections.gdshader).

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/plain_light.gdshaderinc"

uniform sampler2D water_map : filter_linear, repeat_disable;
uniform vec2 map_pixels = vec2(16.0);
uniform vec2 mask_origin = vec2(0.0);
uniform vec2 map_origin = vec2(0.0);

const float CELL = 16.0;
#include "res://shaders/water_bank.gdshaderinc"

// The water takes the red first; the mire's murk leaves an olive brown.
const vec3 CLEAR = vec3(0.44, 0.66, 0.8);
const vec3 MURK = vec3(0.6, 0.68, 0.52);
// WaterMirror.MOST and LEAST: how much of the picture its strips show.
const float MOST = 0.95;
const float LEAST = 0.35;
const float BREAKS = 0.25;
// How far out a bank's grass and its foot's stones stand, in pixels.
const float FRINGE = 3.0;
const float STONES = 2.0;

varying vec2 world_pos;
varying vec4 strip;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy + plane_origin;
	strip = COLOR;
}

void fragment() {
	vec2 px = floor(world_pos) + 0.5;
	int code;
	vec2 bend;
	int bank_ground;
	vec2 local_px = px - map_origin - mask_origin;
	float in_water = bank_in_water(px, local_px, code, bend, bank_ground);
	int tone = code / 16;
	// The bank's own face stands before the water (as inland_water finds it),
	// and its stones and its grass a little way out in it.
	float face = bank_face(tone);
	if (in_water >= 0.0 && in_water < face + 5.0) {
		float soft = tone == TONE_ICE ? 0.0 : BANK_SOFT;
		float above = in_water + (water_red(local_px + bend - vec2(0.0, face), soft) - water_red(local_px + bend, soft)) * CELL;
		in_water = min(in_water - FRINGE, above - STONES);
	}
	float far = clamp((MOST - strip.a) / (MOST - LEAST), 0.0, 1.0);
	float slips = floor(sin(px.y * 0.9 + world_time * 1.7) * (0.3 + 1.7 * far) + 0.5);
	vec4 seen = texture(TEXTURE, UV + vec2(slips, 0.0) * TEXTURE_PIXEL_SIZE);
	float turn = floor(world_time * 1.2 + hash(vec2(px.y, 9.4)) * 6.0);
	float apart = value_noise(vec2(px.x / (17.0 - 6.0 * far), px.y * 3.7 + turn * 5.3));
	COLOR.rgb = to_canvas(to_display(seen.rgb) * (tone == TONE_MIRE || tone == TONE_SHALLOWS ? MURK : CLEAR));
	COLOR.a = in_water < 0.0 || apart < (far - BREAKS) * 0.9 ? 0.0 : seen.a * strip.a;
}
