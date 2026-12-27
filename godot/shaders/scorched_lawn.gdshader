shader_type canvas_item;
// The lawns the Night of Ash burnt (ScorchedLawns): one sprite over the town's
// ground, of how hard each cell burnt, scaled to the cells and filtered
// between them. A slow noise bends its edge off the grid, blades of grass
// break it, and it is laid in three flat steps of whole art pixels: black by
// the walls with pale ash blown over it, brown stubble, then dry straw the
// green still shows through. Lit as the ground under it is.

#include "res://shaders/linear.gdshaderinc"

const vec3 CHAR = vec3(0.220, 0.173, 0.196);
const vec3 CHAR_LIT = vec3(0.302, 0.235, 0.243);
const vec3 ASH = vec3(0.420, 0.373, 0.373);
const vec3 ASH_LIT = vec3(0.533, 0.486, 0.475);
const vec3 STUBBLE = vec3(0.302, 0.220, 0.200);
const vec3 STUBBLE_LIT = vec3(0.420, 0.302, 0.227);
const vec3 STRAW = vec3(0.510, 0.408, 0.227);
const vec3 STRAW_LIT = vec3(0.667, 0.533, 0.290);
// How hard a pixel must have burnt for each step; how far the slow noise
// bends them, and the blades.
const float CHAR_AT = 0.66;
const float STUBBLE_AT = 0.4;
const float STRAW_AT = 0.16;
const float BEND = 0.2;
const float BENDS = 19.0;
const float BLADES = 0.13;

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 px = floor(world_pos);
	float burnt = texture(TEXTURE, UV).r;
	// Blades a pixel wide and some four high, standing in tufts.
	float column = hash(vec2(px.x, 7.0));
	float blade = hash(vec2(px.x, floor((px.y + floor(column * 5.0)) / 4.0)));
	float tuft = value_noise(px / vec2(4.0, 5.0));
	float at = burnt + ((value_noise(px / BENDS) - 0.5) * 2.0 * BEND + (0.6 * blade + 0.9 * tuft - 0.75) * BLADES * 1.6) * smoothstep(0.0, 0.12, burnt);
	vec4 laid = vec4(0.0);
	if (at > CHAR_AT) {
		// Ash lies on it here and there, powdery at its edges.
		float drift = 0.62 * value_noise(px / vec2(13.0, 9.0) + 40.0) + 0.24 * value_noise(px / 4.0) + 0.14 * hash(px);
		laid = vec4(drift > 0.7 ? ASH_LIT : (drift > 0.6 ? ASH : (0.5 * tuft + 0.5 * blade > 0.62 ? CHAR_LIT : CHAR)), 0.97);
	} else if (at > STUBBLE_AT) {
		laid = vec4(blade > 0.62 ? STUBBLE_LIT : STUBBLE, 0.93);
	} else if (at > STRAW_AT) {
		laid = vec4(blade > 0.55 ? STRAW_LIT : STRAW, 0.7);
	}
	COLOR = vec4(to_canvas(laid.rgb), laid.a);
}
