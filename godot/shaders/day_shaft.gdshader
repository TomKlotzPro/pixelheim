shader_type canvas_item;
render_mode unshaded, blend_add;
// A beam of daylight down through a hall (DayShaft), its foot at the middle of
// its pool: bands of it stronger and weaker by the stones of the hole it came
// through, in whole pixels, weaker the higher, and the dust that goes down it.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"

global uniform float world_time;
uniform vec3 sky = vec3(1.0);
uniform float strong = 0.3;
uniform float wide = 30.0;
// The hole, from the pool's middle, in pixels.
uniform vec2 comes_from = vec2(-46.0, -190.0);

varying vec2 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	vec2 px = floor(at) + 0.5;
	float up = clamp(px.y / comes_from.y, 0.0, 1.0);
	float half_wide = mix(wide, wide * 0.56, up);
	float across = (px.x - comes_from.x * up) / half_wide;
	// Its foot is the pool's own near edge.
	float foot = 0.58 * wide * sqrt(max(1.0 - across * across, 0.0));
	float in_it = step(abs(across), 1.0) * step(px.y, foot);
	float bands = 0.5 + 0.5 * value_noise(vec2(across * 2.6 + 9.0, 3.0 + world_time * 0.03));
	bands = floor(bands * 4.0 + 0.5) / 4.0;
	float shows = in_it * bands * mix(0.85, 0.3, up) * (abs(across) > 0.86 ? 0.55 : 1.0);
	shows *= 1.0 - smoothstep(0.82, 1.0, up);
	// Dust: one speck a cell, each at its own pace.
	vec2 cell_size = vec2(11.0, 23.0);
	float lane = floor(px.x / cell_size.x);
	float fall = world_time * mix(2.0, 4.5, hash(vec2(lane, 3.0)));
	vec2 cell = vec2(lane, floor((px.y - fall) / cell_size.y));
	vec2 speck = floor(vec2(hash(cell + 1.3), hash(cell + 7.9)) * (cell_size - 2.0)) + 0.5;
	vec2 inside = vec2(px.x - lane * cell_size.x, px.y - floor(fall) - cell.y * cell_size.y);
	float dust = step(max(abs(inside.x - speck.x), abs(floor(inside.y) + 0.5 - speck.y)), 0.6) * step(0.45, hash(cell + 4.2)) * in_it;
	COLOR = vec4(to_canvas(sky * (shows * strong + dust * 0.4 * (1.0 - up * 0.6))), 1.0);
}
