shader_type canvas_item;
render_mode unshaded;
// A little figure drawn twice as fine as it is, for a page that shows it large
// (AnimalScreen): each of its pixels cut in four, a corner taking the colour of
// its two neighbours where they agree (Scale2x). Its steps are halved, and no
// colour it hasn't is made.

#include "res://shaders/linear.gdshaderinc"

vec4 ink(vec4 found) {
	return vec4(to_display(found.rgb) * step(0.5, found.a), step(0.5, found.a));
}

bool same(vec4 one, vec4 other) {
	return distance(one, other) < 0.01;
}

void fragment() {
	vec2 cell = UV / TEXTURE_PIXEL_SIZE;
	vec2 at = (floor(cell) + 0.5) * TEXTURE_PIXEL_SIZE;
	vec2 half_of = step(0.5, fract(cell)) * 2.0 - 1.0;
	vec4 across = ink(texture(TEXTURE, at + vec2(half_of.x, 0.0) * TEXTURE_PIXEL_SIZE));
	vec4 along = ink(texture(TEXTURE, at + vec2(0.0, half_of.y) * TEXTURE_PIXEL_SIZE));
	vec4 far_across = ink(texture(TEXTURE, at - vec2(half_of.x, 0.0) * TEXTURE_PIXEL_SIZE));
	vec4 far_along = ink(texture(TEXTURE, at - vec2(0.0, half_of.y) * TEXTURE_PIXEL_SIZE));
	vec4 own = ink(texture(TEXTURE, at));
	vec4 takes = same(across, along) && !same(across, far_along) && !same(along, far_across) ? across : own;
	COLOR = vec4(to_canvas(takes.rgb), takes.a);
}
