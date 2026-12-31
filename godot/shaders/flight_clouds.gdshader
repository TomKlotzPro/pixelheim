shader_type canvas_item;
// The clouds a flight on the dragon goes among (features/ride), cut on whole art
// pixels in flat tones and lit from the upper left. Wisps under them and over
// them, each at its own speed: the drawn clouds whose shadows cross the land
// (cloud_shapes.png: how far each texel lies from a cloud's edge). And the `bank`
// that closes on them between two maps: heaps of it swelling up one before the
// other till nothing else is seen. The night darkens them with everything else.

#include "res://shaders/linear.gdshaderinc"

uniform sampler2D clouds : filter_linear, repeat_enable;
// Where the view stands in that sky, in art pixels, and how many of the screen's
// go to one.
uniform vec2 at;
uniform float pixel = 2.0;
// How far past their drawn edge they reach, in art pixels: from -64, a clear
// sky, to 64, nothing but cloud.
uniform float reach = -64.0;
uniform float thick = 1.0;
// How long and how flat they lie: the wisps are drawn out by the wind.
uniform vec2 drawn = vec2(1.0);
uniform bool bank = false;

const float SHEET = 1280.0;
const float REACH = 64.0;
// The bank's heaps: one to each square so wide, in art pixels, and the lumps
// round the top of each.
const float HEAP = 66.0;
const vec3 TONES[6] = { vec3(0.55, 0.64, 0.80), vec3(0.67, 0.75, 0.88), vec3(0.79, 0.86, 0.94), vec3(0.90, 0.94, 0.97), vec3(0.97, 0.98, 0.97), vec3(1.0, 0.99, 0.94) };

float away(vec2 art) {
	return (textureLod(clouds, art * drawn / SHEET, 0.0).r - 0.5) * 2.0 * REACH;
}

float dice(vec2 cell) {
	vec3 p = fract(vec3(cell.xyx) * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

// The tone of the heap that stands foremost at `art`, -1 where there is none yet.
int heaped(vec2 art) {
	float shut = clamp((reach + REACH) / (2.0 * REACH), 0.0, 1.0);
	vec2 home = floor(art / HEAP);
	float front = -1e9;
	int tone = -1;
	for (int y = -2; y <= 2; y++) {
		for (int x = -2; x <= 2; x++) {
			vec2 cell = home + vec2(float(x), float(y));
			float a = dice(cell);
			float b = dice(cell + 71.0);
			vec2 middle = (cell + 0.5 + (vec2(a, b) - 0.5) * 0.8) * HEAP;
			float wide = HEAP * mix(0.75, 1.5, b * b) * smoothstep(a * 0.45, a * 0.45 + 0.55, shut);
			vec2 off = (art - middle) / max(wide, 1.0);
			off.y *= 1.2;
			float out_ = length(off);
			if (out_ > 1.02 || middle.y <= front) {
				continue;
			}
			float turn = atan(off.y, off.x);
			float lumps = abs(sin(turn * 3.5 + a * 6.3)) * 0.13 + abs(sin(turn * 8.0 + b * 6.3)) * 0.06;
			if (out_ + 0.17 - lumps < 1.0) {
				front = middle.y;
				// Up and to the left is in the light, and its rim most of all.
				float lit = dot(off, vec2(-0.42, -0.91)) + (lumps - 0.1) * 2.2 * smoothstep(0.45, 0.95, out_) + (textureLod(clouds, art / 190.0 + a, 0.0).r - 0.7) * 0.22;
				tone = lit > 0.72 ? 5 : lit > 0.38 ? 4 : lit > 0.08 ? 3 : lit > -0.2 ? 2 : lit > -0.48 ? 1 : 0;
			}
		}
	}
	return tone;
}

void fragment() {
	vec2 art = floor(FRAGCOORD.xy / pixel) + floor(at) + 0.5;
	if (bank) {
		int tone = heaped(art);
		if (tone < 0) {
			discard;
		}
		COLOR = vec4(to_canvas(TONES[tone]), 1.0);
	} else {
		float here = away(art);
		if (here >= reach) {
			// Clear sky, most of it: read once.
			discard;
		}
		// What turns up and to the left is in the light.
		float slope = away(art + vec2(4.0, 6.0) / drawn) - here;
		vec3 tone = vec3(0.90, 0.94, 0.95);
		if (slope < -3.2) {
			tone = vec3(1.0, 0.99, 0.95);
		} else if (slope > 5.4) {
			tone = vec3(0.68, 0.77, 0.88);
		} else if (slope > 2.4) {
			tone = vec3(0.80, 0.88, 0.94);
		}
		// Thin at their edge, in one step.
		COLOR = vec4(to_canvas(tone), here < reach - 7.0 ? thick : thick * 0.5);
	}
}
