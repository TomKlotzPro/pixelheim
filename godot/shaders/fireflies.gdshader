shader_type canvas_item;
render_mode unshaded;
// The Mirefen's fireflies (FireflySwarm): each a quad whose corners all stand
// on its own place, from which come its dice, its drift and its lateness. It
// is lit as the last two waves of light reach it, and holds its light where
// the hero has just been. The one in the water is the same light, pulled apart
// by the ripples. Whole pixels, flat tones.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"

uniform float seconds = 0.0;
// How many are out, 0..1; with Reduce motion, how lit they all are, else -1.
uniform float share = 0.0;
uniform float together = -1.0;
// The last two waves: where each starts and when; which way it runs (none: out
// of its start), whether a bed at a time, and how far out of step they are.
uniform vec4 froms[2];
uniform vec4 ways[2];
// Where the hero has been, and how much of the dark they left is still there.
uniform vec3 wake[6];

const float SPEED = 170.0;
const float BEAT = 5.0;
const float BED = 74.0;
const float SHY = 30.0;
const float SIDE = 9.0;
const float DEEP = 8.0;
const float BELOW = 1.0;
const vec3 HEART = vec3(1.0, 1.0, 0.7);
const vec3 GOLD = vec3(0.86, 0.94, 0.36);
const vec3 EMBER = vec3(0.56, 0.62, 0.2);

varying flat float lit;
varying flat float die;
varying flat float in_water;
varying vec2 at;

// How lit one is, `since` it began: up at once, held, let go slowly.
float flash(float since) {
	return smoothstep(0.0, 0.14, since) * (1.0 - smoothstep(0.3, 1.25, since));
}

void vertex() {
	vec2 place = VERTEX;
	vec2 says = floor(UV * 0.5);
	vec2 corner = UV - says * 2.0;
	in_water = says.y;
	die = hash(place);
	float own = hash(place.yx + 31.7);
	vec2 drift = (3.0 + 5.0 * own) * vec2(sin(seconds * (0.25 + 0.3 * die) + own * 40.0), 0.6 * sin(seconds * (0.35 + 0.3 * own) + die * 40.0));
	vec2 fly = floor(place + drift - vec2(0.0, says.x));
	// All of them at once would be a fair's lamps: half.
	lit = own < 0.5 ? together : 0.0;
	if (together < 0.0) {
		// Some never quite follow.
		lit = own > 0.93 ? 0.8 * flash(mod(seconds + die * 9.0, 2.6 + 2.0 * die)) : 0.0;
		for (int i = 0; i < 2 && own <= 0.93; i++) {
			vec2 bed = floor((place + 22.0 * sin(place.yx * 0.043)) / BED);
			vec2 off = mix(place, (bed + 0.5) * BED, ways[i].z) - froms[i].xy;
			float far = ways[i].x == 0.0 ? length(off) : dot(off, ways[i].xy);
			float late = die * mix(0.0, BEAT, ways[i].w) + 0.3 * hash(bed + froms[i].z);
			// The wave's front isn't ruled.
			far += 26.0 * sin(place.y * 0.037 + froms[i].z) + 14.0 * sin(place.x * 0.05 + place.y * 0.11);
			lit = max(lit, (0.7 + 0.3 * own) * flash(seconds - froms[i].z - far / SPEED - late));
		}
	}
	for (int i = 0; i < 6; i++) {
		lit *= 1.0 - wake[i].z * (1.0 - smoothstep(SHY * 0.6, SHY, distance(fly, wake[i].xy - vec2(0.0, 8.0))));
	}
	lit *= step(hash(place + 5.3), share);
	at = corner * vec2(SIDE, in_water > 0.5 ? DEEP : SIDE);
	vec2 hung = in_water > 0.5 ? vec2(4.0, -floor(2.0 * (says.x - drift.y)) - BELOW) : vec2(4.0);
	VERTEX = lit < 0.12 ? place : fly + at - hung;
}

void fragment() {
	vec2 px = floor(at) - 4.0;
	vec2 off = abs(px);
	float square = max(off.x, off.y);
	vec4 shown = vec4(0.0);
	if (in_water > 0.5) {
		// Three level strokes, each slipped aside by the ripples, and a last
		// glint: a dark row between them all.
		float row = floor(at.y);
		float slips = floor(1.5 * sin(row * 1.7 + seconds * 2.1 + die * 40.0) + 0.5);
		float from = px.x - (row < 1.0 ? 0.0 : slips);
		float wide = row == 0.0 || row == 4.0 ? 2.0 : (row == 2.0 ? 3.0 : (row == 7.0 ? 1.0 : 0.0));
		shown = vec4(mix(GOLD, EMBER, row / DEEP), step(0.0, from) * step(from, wide - 1.0) * step(0.3, lit) * (0.66 - 0.05 * row));
	} else if (lit < 0.4) {
		shown = vec4(EMBER, step(square, 0.0) * step(0.2, lit) + 0.5 * step(square, 0.0) * step(lit, 0.2));
	} else {
		bool whole = lit > 0.68;
		float halo = whole ? step(off.x + off.y, 4.0) * step(square, 3.0) * 0.13 : 0.0;
		halo = max(halo, step(square, 1.0) * (whole ? 0.46 : 0.2));
		bool heart = square < 0.5 || (whole && die > 0.6 && px.y == 0.0 && px.x == 1.0);
		shown = heart ? vec4(whole ? HEART : GOLD, 1.0) : vec4(GOLD, halo);
	}
	COLOR = vec4(to_canvas(shown.rgb), haze(shown.a));
}
