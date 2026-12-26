shader_type canvas_item;
// What lies on the courier's table in the light of the lantern over it
// (Loading): warm under the flame, the wood's own night away from it, in the
// table's pixels, each ring of light broken into the next by a dither.

#include "res://shaders/linear.gdshaderinc"

// The flame and how far it lights, on the canvas.
uniform vec2 lamp;
uniform float reach = 820.0;
const float PIXEL = 3.0;
const float RINGS = 14.0;
const vec3 DARK = vec3(0.26, 0.24, 0.38);
const vec3 WARM = vec3(1.16, 1.06, 0.9);

varying vec2 spot;

void vertex() {
	spot = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float bayer(vec2 cell) {
	vec2 c = mod(cell, 4.0);
	vec2 half_cell = mod(c, 2.0);
	vec2 block = floor(c / 2.0);
	float fine = mod(half_cell.x * 2.0 + half_cell.y * 3.0, 4.0);
	float broad = mod(block.x * 2.0 + block.y * 3.0, 4.0);
	return (fine * 4.0 + broad + 0.5) / 16.0;
}

void fragment() {
	vec2 cell = floor(spot / PIXEL);
	float away = clamp(distance((cell + 0.5) * PIXEL, lamp) / reach, 0.0, 1.0);
	float light = (1.0 - away) * (1.0 + 0.55 * away);
	light = min(floor(light * RINGS + bayer(cell)) / RINGS, 1.0);
	COLOR.rgb = to_canvas(to_display(COLOR.rgb) * mix(DARK, WARM, light));
}
