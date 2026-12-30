shader_type canvas_item;
render_mode unshaded;
// What is seen down the shafts' chasm (Chasm), where its near rock ends: a
// gallery far below by its own lanterns, and under that the bottom, a thread
// of ember in it. Each goes along with the view, the farther the more, so the
// dark has a depth as the hero crosses. Its own light: the hall's lamps don't
// reach down there.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"

global uniform float world_time;
// The halls' sheet and what shines on it; where the gallery and the bottom lie
// on it, in pixels, and how far each has gone with the view.
uniform sampler2D sheet : filter_nearest, repeat_disable;
uniform sampler2D sheet_lit : filter_nearest, repeat_disable;
uniform vec4 gallery;
uniform vec4 bottom;
uniform vec2 gone_near;
uniform vec2 gone_far;
// The lanterns, on the gallery's own picture; the last is carried.
uniform vec2 lamps[5];

// How big the hole's own picture is.
const vec2 HOLE = vec2(288.0, 128.0);
const vec3 AMBER = vec3(1.0, 0.7, 0.36);
const vec3 DARK = vec3(0.13, 0.1, 0.17);
// How much of a lantern's light is left within each ring, in pixels.
const vec4 RINGS = vec4(6.0, 13.0, 23.0, 36.0);
const vec4 LEFT = vec4(1.0, 0.6, 0.3, 0.12);

varying vec2 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	vec2 px = floor(at) + 1.0;
	vec2 on = px + floor((gallery.zw - HOLE) * 0.5) - gone_near;
	vec2 deep = px + floor((bottom.zw - HOLE) * 0.5) - gone_far;
	vec2 size = vec2(textureSize(sheet, 0));
	float light = 0.0;
	float heart = 0.0;
	for (int i = 0; i < 5; i++) {
		vec2 off = on - lamps[i];
		float far = length(off * vec2(1.0, 1.15)) + 0.8 * sin(world_time * (5.0 + float(i)) + float(i) * 2.3);
		light += far < RINGS.x ? LEFT.x : (far < RINGS.y ? LEFT.y : (far < RINGS.z ? LEFT.z : (far < RINGS.w ? LEFT.w : 0.0)));
		heart = max(heart, abs(off.x) < 1.5 && abs(off.y) < 2.0 ? 1.0 : (far < 4.5 ? 0.3 : (far < 9.0 ? 0.1 : 0.0)));
	}
	light = min(light, 1.1);
	vec4 near = textureLod(sheet, (gallery.xy + on + 0.5) / size, 0.0);
	vec3 c;
	if (near.a > 0.5) {
		c = near.rgb * (DARK * 1.5 + AMBER * light);
	} else {
		vec2 uv = (bottom.xy + deep + 0.5) / size;
		vec4 ember = textureLod(sheet_lit, uv, 0.0);
		float breath = 0.8 + 0.2 * floor(2.0 * value_noise(vec2(deep.x / 23.0, world_time * 0.5)) + 0.5);
		c = ember.a > 0.5 ? ember.rgb * 0.72 * breath : textureLod(sheet, uv, 0.0).rgb * (DARK + AMBER * light * 0.3);
	}
	c = heart > 0.9 ? vec3(1.0, 0.9, 0.62) : c + AMBER * heart;
	COLOR.rgb = to_canvas(c);
}
