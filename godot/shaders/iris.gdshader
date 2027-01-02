shader_type canvas_item;
render_mode unshaded;
// The dark between two places (Iris): it closes on the hero as a lantern's
// light does when it is carried off, and opens from them again. The rect's own
// alpha says how shut it is; the edge falls in rings of the art's pixels, each
// broken into the next by a dither.

#include "res://shaders/linear.gdshaderinc"

// The rect's size and where the hero stands in it, on the canvas.
uniform vec2 view = vec2(1280.0, 720.0);
uniform vec2 hero = vec2(640.0, 360.0);
const float PIXEL = 4.0;
const float RIM = 150.0;
const float RINGS = 6.0;

float bayer(vec2 cell) {
	vec2 c = mod(cell, 4.0);
	vec2 half_cell = mod(c, 2.0);
	vec2 block = floor(c / 2.0);
	float fine = mod(half_cell.x * 2.0 + half_cell.y * 3.0, 4.0);
	float broad = mod(block.x * 2.0 + block.y * 3.0, 4.0);
	return (fine * 4.0 + broad + 0.5) / 16.0;
}

void fragment() {
	vec2 cell = floor(UV * view / PIXEL);
	float hole = (1.0 - COLOR.a) * (length(max(hero, view - hero)) + RIM);
	float away = distance((cell + 0.5) * PIXEL, hero);
	float dark = clamp((away - hole) / RIM + 1.0, 0.0, 1.0);
	COLOR.a = min(floor(dark * RINGS + bayer(cell)) / RINGS, 1.0);
}
