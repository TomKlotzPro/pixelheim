shader_type canvas_item;
// Ice over a dungeon's stone (PIX-255: the ice cave's frozen lake and its
// glass hall). MapView lays the floor of the ice cells, and of the stone
// round them, again on a layer of its own with this; `ice_map` has a texel a
// cell, white where the ice is. The look is frozen.gdshaderinc's, which the
// ground in the open air shares (region_tint.gdshader, PIX-398): here the
// stone is the ghost under the ice and the frost creeps out over it.

#include "res://shaders/linear.gdshaderinc"
// Its light() and its shadows, as every floor's (PIX-528).
#include "res://shaders/relief.gdshaderinc"

global uniform float world_time;
uniform sampler2D ice_map : filter_linear, repeat_disable;
uniform vec2 map_pixels;
// Where the ice is black ice (BlackIce), white: polished, slid on.
uniform sampler2D glaze_map : filter_linear, repeat_disable, hint_default_black;

varying vec2 world_pos;

const float BAYER[16] = float[16](
	0.0, 8.0, 2.0, 10.0,
	12.0, 4.0, 14.0, 6.0,
	3.0, 11.0, 1.0, 9.0,
	15.0, 7.0, 13.0, 5.0
);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// Smooth value noise, 0..1: the shore's slow bends, the ice's depth.
float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

#include "res://shaders/frozen.gdshaderinc"

const vec3 GLAZE = vec3(0.13, 0.27, 0.42);
const vec3 GLAZE_LIGHT = vec3(0.7, 0.88, 1.0);

// Black ice: clear and dark, the stone a ghost far under it, a bright cut
// edge, and long streaks of light lying across its polish, so it is told
// from the pale ice that holds by its shape as well as its tone.
vec3 glaze_over(vec3 base, vec2 px, float reach) {
	if (reach < 0.58) {
		return ICE_FROST;
	}
	vec3 ice = GLAZE * (0.8 + 0.5 * dot(base, vec3(0.299, 0.587, 0.114)));
	float across = floor(px.x) + floor(px.y);
	float lane = floor(across / 38.0);
	float at = mod(across, 38.0);
	float along = floor((px.x - px.y) / 2.0) + hash(vec2(lane, 1.0)) * 60.0;
	bool lit = value_noise(vec2(along / 14.0, lane * 7.3)) > 0.42;
	if (lit && (at < 4.0 || (at > 6.0 && at < 8.0))) {
		ice = mix(ice, GLAZE_LIGHT, at < 4.0 ? 0.5 : 0.32);
	}
	return ice;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec4 base = COLOR;  // already the texel times the modulate
	base.rgb = to_display(base.rgb);
	vec2 px = floor(world_pos) + 0.5;
	ivec2 block = ivec2(floor(world_pos / 2.0)) & ivec2(3);
	float threshold = (BAYER[block.y * 4 + block.x] + 0.5) / 16.0;
	vec4 ice = ice_over(base.rgb, px, texture(ice_map, ice_shore_at(px) / map_pixels).r, threshold, vec3(1.0));
	float glazed = texture(glaze_map, (px + (ice_shore_at(px) - px) * 0.25) / map_pixels).r;
	if (glazed > 0.5) {
		ice = vec4(glaze_over(base.rgb, px, glazed), 1.0);
	}
	if (ice.a == 0.0) {
		discard;
	}
	COLOR = vec4(to_canvas(ice.rgb), base.a);
}
