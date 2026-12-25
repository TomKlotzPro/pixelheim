shader_type canvas_item;
// Dawn's mist: a long low bank of it, drawn on a quad by the Atmosphere (its
// modulate's alpha how far it has risen). Thick at its heart and torn into
// strands at its ends by a slow noise laid along the ground, which it drifts
// through, so no two banks are alike and none keeps its shape. In three
// whole tones, an art pixel at a time: no blur, no straight side. As the sun
// climbs (`thick`) it burns off from its edges in, to its hearts' last
// strands. Its crown takes the sun, its foot the sky's blue.

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"

uniform sampler2D noise : filter_linear, repeat_enable;
// How much of it the sun has left, 0..1.
uniform float thick = 1.0;
// How opaque its three tones are.
uniform vec3 tones = vec3(0.2, 0.36, 0.52);

const vec3 CROWN = vec3(1.0, 0.97, 0.9);
const vec3 FOOT = vec3(0.78, 0.87, 0.97);
// The art pixels one turn of the noise runs over: its strands, long and
// thin, and the puffs of its crown.
const vec2 STRANDS = vec2(150.0, 26.0);
const vec2 PUFFS = vec2(70.0, 60.0);

varying vec2 plane_at;

void vertex() {
	plane_at = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy + plane_origin;
}

void fragment() {
	vec2 px = floor(plane_at) + 0.5;
	vec2 per_px = vec2(dFdx(UV.x) / dFdx(plane_at.x), dFdy(UV.y) / dFdy(plane_at.y));
	vec2 at = (UV + (px - plane_at) * per_px) * 2.0 - 1.0;
	float strand = texture(noise, (px + vec2(-1.5, 0.0) * world_time) / STRANDS).r - 0.5;
	float puff = texture(noise, (px + vec2(-3.0, 0.4) * world_time) / PUFFS + 0.37).r - 0.5;
	float ends = abs(at.x);
	// A lens lying on its foot: flat below, heaped above.
	float body = 1.0 - ends * ends - pow(abs(at.y), at.y < 0.0 ? 1.3 : 2.2);
	float depth = body + strand * mix(1.0, 2.6, ends) + puff * 1.4 * step(at.y, 0.0) - (1.0 - COLOR.a * thick) * 1.2;
	int tone = int(depth > 0.1) + int(depth > 0.45) + int(depth > 0.8);
	if (tone == 0) {
		discard;
	}
	vec3 lit = at.y + puff * 1.5 < 0.0 && tone > 1 ? CROWN : FOOT;
	COLOR = vec4(to_canvas(lit), haze(tones[tone - 1]));
}
