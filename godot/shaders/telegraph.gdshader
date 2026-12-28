shader_type canvas_item;
render_mode unshaded;
// A blow told on the ground (Telegraph): within a crisp edge the ground cracks
// open from where the blow comes, embers in the cracks, and they reach the
// edge as it lands: how far they have run is how long is left. Struck, it
// flares and cools. On the world's own pixels, in its own light at any hour.
// A band is a box laid along its way; a ring, a box of no size, all corners.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"

uniform vec2 middle = vec2(0.0);
uniform vec2 along = vec2(1.0, 0.0);
uniform vec2 half_size = vec2(0.0);
uniform float round_by = 24.0;
// How much of its tell has gone by, then how much of its cooling.
uniform float told : hint_range(0.0, 1.0) = 0.0;
uniform float spent : hint_range(0.0, 1.0) = 0.0;
// Nobody is struck: the ground itself is about to turn.
uniform bool cold = false;

// The slabs the ground breaks into, in pixels.
const float SLAB = 10.0;
// Burnt, dull, ember, gold, white-hot (fighter.gdshader's heat); and its cold.
const vec3 FIRE[5] = vec3[5](vec3(0.20, 0.05, 0.10), vec3(0.62, 0.13, 0.10), vec3(0.98, 0.42, 0.14), vec3(1.0, 0.76, 0.28), vec3(1.0, 0.95, 0.74));
const vec3 COLD[5] = vec3[5](vec3(0.06, 0.10, 0.28), vec3(0.14, 0.34, 0.62), vec3(0.30, 0.64, 0.95), vec3(0.70, 0.92, 1.0), vec3(0.96, 1.0, 1.0));

varying vec2 place;
// Told again over the great foe it starts under (Telegraph.over).
varying float over;

void vertex() {
	place = VERTEX;
	over = COLOR.a < 0.9 ? 1.0 : 0.0;
}

// How far a pixel is from the nearest crack, and which slab it is on.
vec2 slab(vec2 at) {
	vec2 p = at / SLAB;
	vec2 cell = floor(p);
	float first = 9.0;
	float second = 9.0;
	float which = 0.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 one = cell + vec2(float(i), float(j));
			vec2 heart = one + 0.12 + 0.76 * vec2(hash(one), hash(one + vec2(7.3, 1.7)));
			float off = length(heart - p);
			if (off < first) {
				second = first;
				first = off;
				which = hash(one + vec2(3.1, 9.2));
			} else {
				second = min(second, off);
			}
		}
	}
	return vec2((second - first) * SLAB * 0.5, which);
}

// `paint` laid `cover` thick over what is there.
vec4 lay(vec4 under, vec3 paint, float cover) {
	float a = cover + under.a * (1.0 - cover);
	return vec4(mix(under.rgb * under.a, paint, cover) / max(a, 0.001), a);
}

void fragment() {
	vec2 at = floor(place) + 0.5;
	vec2 off = at - middle;
	vec2 p = vec2(dot(off, along), dot(off, vec2(-along.y, along.x)));
	vec2 past = abs(p) - half_size;
	float inside = round_by - length(max(past, 0.0)) - min(max(past.x, past.y), 0.0);
	if (inside < 0.0) {
		discard;
	}
	bool ring = half_size.x <= 0.0;
	float whole = ring ? round_by : 2.0 * (half_size.x + round_by);
	float from = ring ? length(p) : p.x + half_size.x + round_by;
	float rough = value_noise(at / 4.0);
	vec2 crack = slab(at);
	vec3 paint[5] = FIRE;
	if (cold) {
		paint = COLD;
	}
	vec4 c;
	if (spent <= 0.0) {
		// How many pixels ago the cracks ran through here.
		float run = told * whole * 1.03 - from + (rough - 0.5) * 6.0 * (1.0 - told);
		c = vec4(paint[1], 0.36);
		if (inside < 2.2) {
			c = lay(c, paint[1], 0.55);
		}
		if (run > 0.0) {
			c = lay(c, paint[0], crack.y > 0.6 ? 0.46 : 0.3);
			float wide = 0.5 + 0.55 * clamp(run / 12.0, 0.0, 1.0);
			if (crack.x < wide) {
				c = vec4(crack.x < wide * 0.45 || run < 5.0 ? paint[3] : paint[2], 1.0);
			}
		}
		if (over > 0.5) {
			// No cracks on a body, nor a veil over the hero: how far they have
			// run, and the dark that sets its edge off a red hide.
			c = vec4(paint[3], run > 0.0 && run < 1.6 ? 1.0 : 0.0);
			if (inside < 2.2) {
				c = vec4(paint[0], 1.0);
			}
		}
		if (inside < 1.1) {
			// Its edge flares as it is drawn, and where the cracks have come.
			c = vec4(run > 0.0 || told < 0.1 || told > 0.9 ? paint[3] : paint[2], 1.0);
		}
	} else {
		c = lay(vec4(paint[0], 0.44 * (1.0 - spent)), paint[3], 0.8 * max(0.0, 1.0 - spent * 4.0));
		float wide = 1.3 * (1.0 - spent) + 0.2;
		if (over > 0.5) {
			c = vec4(paint[3], 0.3 * max(0.0, 1.0 - spent * 4.0));
		} else if (crack.x < wide && rough > spent * 0.9) {
			c = vec4(crack.x < wide * 0.5 ? (spent < 0.25 ? paint[4] : paint[3]) : paint[2], 1.0);
		}
	}
	COLOR = vec4(to_canvas(c.rgb), c.a > 0.99 ? 1.0 : veil(c.a));
}
