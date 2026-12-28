shader_type canvas_item;
// The picture in the crypt's floor (WatchFloor): grey under fifty years of
// dust until the lamp by a face is lit, which clears it from the lamp
// inwards, a small stone at a time; the keep in its middle with the last.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/moonlit.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"

// How far each face is cleared, from the north as the sun goes, and the keep
// in the middle, 0 to 1.
uniform float cleared[12];
uniform float keep_cleared = 0.0;

// Its middle from its foot and half its size, in pixels, as drawn
// (tools/hand/watch_floor.py), and a small stone of it.
const vec2 MIDDLE = vec2(-0.5, -58.5);
const vec2 HALF = vec2(92.0, 57.0);
const float STONE = 2.0;
const vec3 DUST = vec3(0.30, 0.27, 0.33);
const vec3 EDGE = vec3(1.0, 0.78, 0.36);

varying vec2 from_foot;

void vertex() {
	from_foot = VERTEX;
}

void fragment() {
	vec2 px = floor(from_foot - MIDDLE) + 0.5;
	vec2 out_by = px / HALF;
	float ring = length(out_by);
	int face = int(mod(degrees(atan(out_by.x, -out_by.y)) + 375.0, 360.0) / 30.0) % 12;
	float turn = radians(float(face) * 30.0);
	float way = distance(px, vec2(sin(turn), -cos(turn)) * HALF * 1.1) / 74.0;
	float shown = cleared[face];
	if (ring < 0.5) {
		way = ring * 1.7;
		shown = keep_cleared;
	}
	float ahead = shown * 1.3 - way - 0.24 * hash(floor(px / STONE));
	vec3 c = to_display(COLOR.rgb);
	float light = dot(c, vec3(0.3, 0.55, 0.15));
	c = mix(mix(DUST * (0.7 + 0.5 * light), c, 0.16), c, step(0.0, ahead));
	c += EDGE * step(0.0, ahead) * step(ahead, 0.09) * step(shown, 0.99);
	COLOR.rgb = to_canvas(c);
}

// Lamplight, whiter on it than on the flags round it: its blues stay blue.
void light() {
	vec3 lamp = mix(LIGHT_COLOR.rgb, vec3(max(LIGHT_COLOR.r, LIGHT_COLOR.b)), 0.45);
	LIGHT = vec4(lamp * COLOR.rgb * LIGHT_ENERGY, LIGHT_IS_DIRECTIONAL ? 1.0 : LIGHT_COLOR.a);
	LAMP_SHOWS(COLOR.rgb * to_canvas(world_tone.rgb));
}
