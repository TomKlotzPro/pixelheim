shader_type canvas_item;
// A drawing told by its shape alone, on the codex's pages (CodexScreen): the
// beast not met yet, its outline in pencil and its inside struck through
// every third pixel, or the shade a drawing throws on its page. One texel is
// one pixel of the art. Its colours, and the modulate, reach it already linear
// on the app's canvas (linear.gdshaderinc).

#include "res://shaders/linear.gdshaderinc"

uniform vec4 line : source_color;
// Its inside: the stroke every third pixel, and the paper between.
uniform vec4 stroke : source_color;
uniform vec4 paper : source_color;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE;
	// Nothing lies past the drawing's own edge: there it is outline too.
	float round_it = 1.0;
	vec2 ways[4] = vec2[](vec2(px.x, 0.0), vec2(-px.x, 0.0), vec2(0.0, px.y), vec2(0.0, -px.y));
	for (int i = 0; i < 4; i++) {
		vec2 at = UV + ways[i];
		float in_it = step(0.0, min(at.x, at.y)) * step(max(at.x, at.y), 1.0);
		round_it = min(round_it, texture(TEXTURE, at).a * in_it);
	}
	ivec2 at = ivec2(UV / px);
	vec4 inside = (at.x + at.y) % 3 == 0 ? stroke : paper;
	vec4 told = round_it < 0.5 ? line : inside;
	COLOR = vec4(to_canvas(to_display(told.rgb) * to_display(tint.rgb)), told.a * tint.a * step(0.5, texture(TEXTURE, UV).a));
}
