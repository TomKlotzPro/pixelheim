shader_type canvas_item;
// Ice over a dungeon's stone (PIX-255: the ice cave's frozen lake and its
// glass hall). MapView lays the floor of the ice cells, and of the stone
// round them, again on a layer of its own with this; `ice_map` has a texel a
// cell, white where the ice is. The look is frozen.gdshaderinc's, which the
// ground in the open air shares (region_tint.gdshaderinc, PIX-398): here the
// stone is the ghost under the ice and the frost creeps out over it.

#include "res://shaders/linear.gdshaderinc"
// Its light() and its shadows, as every floor's (PIX-528).
#include "res://shaders/relief.gdshaderinc"

global uniform float world_time;
uniform sampler2D ice_map : filter_linear, repeat_disable;
uniform vec2 map_pixels;
// Where the ice is black ice (BlackIce), white: polished, slid on.
uniform sampler2D glaze_map : filter_linear, repeat_disable, hint_default_black;

// What swims under it (UnderIce): its line from the head on, each point's x
// and y and half its breadth there; away while the first has none.
const int UNDER_POINTS = 20;
uniform vec3 under[UNDER_POINTS];
// Where any of it shows, for the ice elsewhere to pass it by.
uniform vec4 under_box;

varying vec2 world_pos;
// Where the camera stands over the map, in pixels.
varying flat vec2 camera;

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

// Black ice: a lake's, thick and clear. Its dark from the deep to the shoal
// by its shore; the face of a crack, seen going down into it.
const vec3 GLAZE[3] = vec3[3](vec3(0.078, 0.172, 0.318), vec3(0.118, 0.247, 0.404), vec3(0.176, 0.349, 0.506));
const vec3 GLAZE_FACE = vec3(0.42, 0.67, 0.8);
// Its long cracks: two families that cross, each a crack a lane this wide,
// and how deep their faces are seen, in pixels.
const vec2 GLAZE_LANES = vec2(82.0, 118.0);
const float GLAZE_DEEP = 11.0;
// How many patches of it are crazed with fine cracks, and hold bubbles.
const float GLAZE_CRAZED = 0.36;
const float GLAZE_BUBBLES = 0.2;

// The long crack nearest `px` of the family that runs along `way`, a crack a
// `lane` of its breadth: x how far past its line `px` lies (its face hangs
// from the line on that side), y how deep its face goes there, 0 where the
// crack has closed.
vec2 long_crack(vec2 px, vec2 way, float lane, float family) {
	vec2 at = vec2(dot(px, way), dot(px, vec2(-way.y, way.x)));
	vec2 nearest = vec2(99.0, 0.0);
	for (int i = -1; i <= 1; i++) {
		float own = floor(at.y / lane) + float(i);
		float line = (own + 0.2 + 0.6 * hash(vec2(own, family))) * lane
				+ (value_noise(vec2(at.x / 52.0, own * 5.3 + family)) - 0.5) * 38.0
				+ (value_noise(vec2(at.x / 8.0, own * 3.1 + family)) - 0.5) * 7.0;
		float past = at.y - line;
		if (past > -0.6 && past < nearest.x) {
			float open = value_noise(vec2(at.x / 27.0, own * 9.7 + family));
			nearest = open > 0.24 ? vec2(past, 2.0 + GLAZE_DEEP * open * open) : nearest;
		}
	}
	return nearest;
}

// The dark of its body, the light on its back, and its own lights.
const vec3 UNDER_DARK = vec3(0.027, 0.067, 0.149);
const vec3 UNDER_GLOW = vec3(0.47, 0.92, 0.93);
// A light every so many pixels down each flank.
const float UNDER_LIGHTS = 11.0;

// `ice` with what passes under it at the art pixel `px`, seen from above: a
// long dark back, a fin each side behind the head, and down its flanks two
// rows of small lights that brighten one after the other.
vec3 under_ice(vec3 ice, vec2 px) {
	if (under[0].z <= 0.0 || px.x < under_box.x || px.y < under_box.y || px.x > under_box.z || px.y > under_box.w) {
		return ice;
	}
	float within = -99.0;
	float down = 0.0;
	float side = 0.0;
	float half_wide = 1.0;
	float run = 0.0;
	for (int i = 0; i < UNDER_POINTS - 1; i++) {
		vec2 from = under[i].xy;
		vec2 leg = under[i + 1].xy - from;
		float long = max(length(leg), 0.01);
		float along = clamp(dot(px - from, leg) / (long * long), 0.0, 1.0);
		float wide = mix(under[i].z, under[i + 1].z, along);
		float in_by = wide - distance(px, from + leg * along);
		if (in_by > within) {
			within = in_by;
			down = run + along * long;
			side = dot(px - from, vec2(-leg.y, leg.x)) / long;
			half_wide = wide;
		}
		run += long;
	}
	// Its fins, laid back, each a blade from the shoulder.
	vec2 back = normalize(under[6].xy - under[3].xy);
	float beat = sin(world_time * 1.3) * 0.14;
	for (int fin = -1; fin <= 1; fin += 2) {
		vec2 out_to = vec2(-back.y, back.x) * float(fin);
		vec2 blade = (out_to * 0.8 + back * (0.75 + beat)) * under[4].z * 1.5;
		vec2 from = under[4].xy + out_to * under[4].z * 0.6;
		float along = clamp(dot(px - from, blade) / dot(blade, blade), 0.0, 1.0);
		within = max(within, mix(8.5, 2.2, along) - distance(px, from + blade * along));
	}
	// Its lights brighten one after the other, from the head on.
	float light = floor(down / UNDER_LIGHTS);
	float lit = 0.25 + 0.75 * smoothstep(0.1, 1.0, sin(light * 0.55 - world_time * 1.9));
	if (within < 0.0) {
		// The water they light round it, which its dark stands out against.
		float about = within + 15.0 + (value_noise(px / 6.0) - 0.5) * 5.0;
		return mix(ice, UNDER_GLOW, about < 0.0 ? 0.0 : (about < 6.0 ? 0.07 : (about < 11.0 ? 0.16 : 0.27)) * (0.5 + 0.5 * lit));
	}
	vec3 seen = mix(ice, UNDER_DARK, within < 1.3 ? 0.55 : 0.85);
	// What light comes down lies along its back.
	if (abs(side) < half_wide * 0.18 && within > 2.0 && down > 14.0) {
		seen = mix(seen, GLAZE[2], 0.4);
	}
	vec2 off = vec2(down - (light + 0.5) * UNDER_LIGHTS, abs(side) - half_wide * 0.6);
	float near = dot(off, off);
	if (light > 1.0 && half_wide > 2.6 && near < 6.5) {
		seen = mix(seen, UNDER_GLOW, (near < 2.6 ? 1.0 : 0.3) * lit);
	}
	return seen;
}

// The black ice over `base` at the art pixel `px`, `reach` the glaze map read
// there: told from the pale ice that holds by its tone and by what is seen
// in it. `over`: how far the camera stands over the map, for the light on its
// polish, which slides as it goes.
vec3 glaze_over(vec3 base, vec2 px, float reach, vec2 over) {
	if (reach < 0.57) {
		return INK_ICE[4];
	}
	float stroke = value_noise(vec2(px.x / 23.0, floor(px.y) / 4.5) + 31.4) - 0.5;
	float depth = value_noise(px / vec2(58.0, 36.0) + 13.7) + stroke * 0.24 + max(0.72 - reach, 0.0) * 2.4;
	int tone = depth > 0.72 ? 2 : (depth > 0.44 ? 1 : 0);
	// The light on its polish.
	vec2 lit = px + floor(over * 0.5);
	float polish = value_noise(lit / vec2(74.0, 23.0) + 5.1) + (value_noise(vec2(lit.x / 21.0, floor(lit.y) / 4.0)) - 0.5) * 0.24;
	vec3 ice = GLAZE[tone] + (polish > 0.68 ? vec3(0.045, 0.075, 0.09) : vec3(0.0));
	ice *= 0.8 + 0.5 * dot(base, vec3(0.299, 0.587, 0.114));
	ice = under_ice(ice, px);
	// Bubbles caught as they rose: a cluster of small round ones, those near
	// the top whiter, each with the light on its shoulder.
	vec2 well = floor(px / 26.0);
	if (hash(well + 71.3) < GLAZE_BUBBLES) {
		vec2 middle = (well + 0.5) * 26.0;
		for (int i = 0; i < 7; i++) {
			vec2 dealt = vec2(hash(well + float(i) * 3.7), hash(well + float(i) * 5.1 + 9.0));
			float wide = 0.9 + 2.0 * dealt.x * dealt.x;
			vec2 at = px - floor(middle + (dealt - 0.5) * vec2(17.0, 13.0)) - 0.5;
			float out_to = length(at * vec2(1.0, 1.35));
			if (out_to < wide) {
				float near = 0.12 + 0.05 * float(i);
				ice = mix(ice, INK_ICE[3], out_to > wide - 1.0 && at.x + at.y < 0.0 ? near + 0.24 : near);
			}
		}
	}
	// Fine cracks, crazing a patch here and there.
	vec2 bent = px + (vec2(value_noise(px / 9.0), value_noise(px / 9.0 + 6.1)) - 0.5) * 9.0;
	if (value_noise(px / 58.0 + 47.1) > 1.0 - GLAZE_CRAZED && value_noise(px / 10.0 + 3.3) > 0.46
			&& ice_plate_edge(bent / 27.0) * 27.0 < 0.6) {
		ice = mix(ice, GLAZE_FACE, 0.42);
	}
	// The long ones, their faces hanging from them into the dark.
	for (int family = 0; family < 2; family++) {
		vec2 crack = long_crack(px, family == 0 ? vec2(0.974, 0.225) : vec2(0.421, -0.907), GLAZE_LANES[family], float(family) * 17.3);
		if (crack.x < 0.6) {
			ice = INK_ICE[4];
		} else if (crack.x < crack.y) {
			float down = crack.x / crack.y + stroke * 0.3;
			ice = mix(ice, GLAZE_FACE, down < 0.3 ? 0.55 : (down < 0.62 ? 0.32 : 0.14));
		}
	}
	return ice_glint(ice, px);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	camera = -(inverse(CANVAS_MATRIX) * vec4(0.0, 0.0, 0.0, 1.0)).xy;
}

void fragment() {
	vec4 base = COLOR;  // already the texel times the modulate
	base.rgb = to_display(base.rgb);
	vec2 px = floor(world_pos) + 0.5;
	vec4 ice = ice_over(base.rgb, px, texture(ice_map, ice_shore_at(px) / map_pixels).r, vec3(1.0));
	// Its edge strays off the cells less than the shore's: whoever steps on it
	// slides. The small bends keep its sides from running straight.
	vec2 ragged = vec2(value_noise(px / 11.0 + 23.0), value_noise(px / 11.0 + 41.0)) - 0.5;
	float glazed = texture(glaze_map, (px + (ice_shore_at(px) - px) * 0.5 + ragged * 7.0) / map_pixels).r;
	if (glazed > 0.5) {
		ice = vec4(glaze_over(base.rgb, px, glazed, -camera), 1.0);
	}
	if (ice.a == 0.0) {
		discard;
	}
	COLOR = vec4(to_canvas(ice.rgb), base.a);
}
