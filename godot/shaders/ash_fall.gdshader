shader_type canvas_item;
// Ash coming down over the village on the Night of Ash (CampsLayer): flakes of
// a pixel or two, each falling slowly on its own swing and leaning downwind
// with the smoke, one in a few still alight as it falls. One quad over the
// map, its flakes a cell of a grid each, in whole art pixels and in steps, as
// the flames move. Lit as the world is: pale over a fire, faint in the dark.
// Not there with Reduce motion.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/plain_light.gdshaderinc"

global uniform float world_time;
global uniform float world_wind;
uniform vec2 size = vec2(1344.0, 704.0);
const float STEPS = 10.0;
const vec3 ASH = vec3(0.85, 0.78, 0.76);
const vec3 DULL = vec3(0.58, 0.51, 0.52);
const vec3 ALIGHT = vec3(2.6, 1.15, 0.4);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 px = floor(UV * size);
	float t = floor(world_time * STEPS) / STEPS;
	vec4 flake = vec4(0.0);
	for (int i = 0; i < 2; i++) {
		float near = float(i);
		float side = 44.0 - 10.0 * near;
		vec2 at = px - floor(vec2(5.0 + 9.0 * world_wind + 3.0 * near, 8.0 + 7.0 * near) * t) + 500.0 * near;
		vec2 cell = floor(at / side);
		float own = hash(cell);
		vec2 spot = floor(vec2(hash(cell + 3.7), hash(cell + 9.1)) * (side - 12.0) + 6.0 + vec2(4.0 * sin(t * (0.8 + own) + own * 40.0), 0.0));
		vec2 off = at - cell * side - spot;
		// A flake turns as it swings: flat, on edge, flat.
		float turn = fract(t * 0.7 + own * 7.0);
		bool here = off.y == 0.0 && (off.x == 0.0 || (off.x == 1.0 && turn < 0.6)) || (near > 0.5 && own > 0.5 && off == vec2(turn < 0.3 ? 0.0 : 1.0, 1.0));
		if (here && own > 0.25) {
			flake = own > 0.93 ? vec4(ALIGHT, 0.95) : vec4(own > 0.6 ? ASH : DULL, 0.8);
		}
	}
	COLOR = vec4(to_canvas(flake.rgb), flake.a);
}
