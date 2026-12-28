shader_type canvas_item;
render_mode unshaded;
// The hole in a cave's roof as the pool under it shows it (RoofGarden): its
// ragged edge, what hangs from it, and the sky of the hour in it, a cloud
// going over, by night the moon and a few stars; the water shakes it a row at
// a time, more while rain falls through. Its own light: the cave's dark
// doesn't touch it.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"
#include "res://shaders/pools.gdshaderinc"

global uniform float world_time;
uniform sampler2D pools : filter_linear, repeat_disable, hint_default_black;
uniform vec2 map_pixels = vec2(16.0);
// The middle of the hole in the water and half its breadth, in pixels; the
// sky and its clouds; how much it is night, and how hard it rains, 0 to 1.
uniform vec2 middle;
uniform vec2 breadth = vec2(24.0, 12.0);
uniform vec3 sky = vec3(0.5, 0.75, 0.95);
uniform vec3 cloud = vec3(1.0);
uniform float night = 0.0;
uniform float rain = 0.0;

const vec3 RIM = vec3(0.07, 0.14, 0.17);
const vec3 LEAVES = vec3(0.13, 0.27, 0.22);
const vec3 MOON = vec3(0.93, 0.97, 1.0);
// How much of what lies under the water still shows in it.
const float CLEAR = 0.16;

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 px = floor(world_pos) + 0.5;
	float row = floor(px.y);
	vec2 off = px - middle;
	off.x += floor((0.9 + 1.6 * rain) * sin(world_time * 1.7 + row * 0.9) * sin(world_time * 0.6 + row * 0.23) + 0.5);
	// Round, broken by the rock's beds, and what grows on its edge hanging in.
	float broken = value_noise(off / vec2(9.0, 6.0) + 4.0) - 0.5;
	float hangs = value_noise(vec2(off.x / 2.2, 7.0)) * 0.34;
	float out_to = length(off / breadth) + 0.42 * broken;
	float leaves = out_to + (off.y > 0.0 ? hangs * off.y / breadth.y : 0.0);
	vec3 c = out_to > 0.88 ? RIM : LEAVES;
	if (leaves < 0.86) {
		vec2 high = off + vec2(world_time * 1.1, 0.0);
		float puff = value_noise(high / vec2(15.0, 5.0) + 2.0) + 0.35 * value_noise(high / vec2(5.0, 3.0) + 9.0);
		c = mix(sky, cloud, floor(smoothstep(0.62, 0.95, puff) * 2.0 + 0.5) * 0.5 * mix(1.0, 0.35, night));
		vec2 moon = off - vec2(5.0, -2.0);
		float star = hash(floor(off) + 3.0);
		if (night > 0.5) {
			c = length(moon * vec2(1.0, 1.15)) < 3.4 ? MOON : (star > 0.985 ? mix(c, MOON, 0.5 + 0.4 * sin(world_time * 1.4 + star * 900.0)) : c);
		}
	}
	float wet = pool_at(pools, px, map_pixels);
	COLOR = vec4(to_canvas(c), out_to < 1.0 && wet > 4.0 ? haze(1.0 - CLEAR) : 0.0);
}
