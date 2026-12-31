shader_type canvas_item;
render_mode unshaded;
// One rocket over the village (Firework): it goes up, and after a beat of dark
// it opens. A quad knows only its number: `tail` of them to a spark, its head
// and the places it has just left. Where all of them are at each second is
// worked out here, in whole pixels, in four flat tones that go out one after
// the other. What the river makes of it is the same, upside down and drawn in
// strokes (`mirrored`).

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"
#include "res://shaders/wind.gdshaderinc"

uniform float seconds = 0.0;
// Of a second between them, no two are thrown alike.
uniform float seed = 0.0;
// Firework.KINDS, in their order.
uniform int kind = 0;
uniform float sparks = 72.0;
uniform float tail = 12.0;
uniform float reach = 50.0;
uniform float drag = 2.0;
uniform float fall = 5.0;
uniform float trail = 0.4;
uniform float lasts = 2.4;
// How wide its head is while it is hot.
uniform float head_wide = 2.0;
// Where it was lit, from where it opens.
uniform vec2 lit_at = vec2(0.0, 160.0);
// Drawn over the village, never added to it: on pale stone a glow goes white.
uniform vec3 tones[4];
// The second colour, of an inner shell or a second break.
uniform vec3 others[4];
uniform bool mirrored = false;
// With Reduce motion nothing flies: it stands open and goes out.
uniform bool still = false;

const int RING = 2;
const int CROSSETTE = 3;
const int DOUBLE = 4;
const int PALM = 5;
const int GLITTER = 6;
// Seconds going up, the last of them dark (Firework.RISES).
const float RISES = 1.5;
const float DARK = 0.22;
// When a crossette's stars break, and how far their four arms go.
const float BREAKS = 0.75;
const float ARMS = 0.42;
// Open to the full, for `still`.
const float OPEN = 0.95;
// The river lies flat: how high a burst is in it, and how its strokes run.
const float FLAT = 0.42;
const float STROKE = 3.0;

varying flat vec4 tone;
// How much of the last tone is left: an ember, half gone.
const float EMBER = 0.55;

// Thrown out by the burst, `e` of the way there.
vec2 thrown(float n, float e, float t) {
	float die = hash(vec2(n, seed));
	float way = n * 2.399963 + seed;
	float z = 1.0 - (2.0 * n + 1.0) / sparks;
	vec2 to = vec2(cos(way), sin(way)) * sqrt(1.0 - z * z) * (0.94 + 0.12 * die);
	if (kind == RING) {
		way = n / sparks * TAU;
		vec2 hoop = vec2(cos(way), 0.42 * sin(way));
		float tilt = 0.9 * (hash(vec2(seed, 2.0)) - 0.5);
		to = mat2(vec2(cos(tilt), sin(tilt)), vec2(-sin(tilt), cos(tilt))) * hoop;
		// A small heart in it, a spark in five.
		to = mod(n, 5.0) == 0.0 ? 0.3 * vec2(cos(n), sin(n)) : to;
	} else if (kind == PALM) {
		way = (n + 0.5 * die) / sparks * TAU;
		to = vec2(cos(way), sin(way) * 0.9 - 0.18) * (0.8 + 0.3 * die);
	} else if (kind == DOUBLE && mod(n, 5.0) < 2.0) {
		to *= 0.46;
	} else if (kind == CROSSETTE) {
		float star = floor(n / 4.0);
		way = star / floor(sparks / 4.0) * TAU + seed;
		to = vec2(cos(way), sin(way)) * (0.72 + 0.2 * hash(vec2(star, seed)));
		float arm = mod(n, 4.0) * TAU / 4.0 + TAU / 8.0;
		to += vec2(cos(arm), sin(arm)) * ARMS * (1.0 - exp(-3.0 * max(0.0, t - BREAKS)));
	}
	return reach * to * e + vec2(0.0, fall * t * t / (1.0 + 0.3 * t));
}

void vertex() {
	// The ends of the tails first, the heads over them all.
	float row = floor((VERTEX.x + 0.5) / sparks);
	float n = VERTEX.x - row * sparks;
	float back = (tail - 1.0 - row) / tail;
	float die = hash(vec2(n, seed + 7.3));
	vec2 at = vec2(0.0);
	// How far gone: a tone each, and past the fourth nothing.
	float gone = 9.0;
	float wide = 1.0;
	bool second = false;
	float t = still ? OPEN : seconds - RISES;
	if (back < 0.0) {
		// More quads than this kind has places.
	} else if (t < 0.0) {
		float up = seconds / (RISES - DARK);
		if (n < 3.0) {
			// One long tail, lent by three sparks.
			float far = (n + back) / 3.0;
			float was = clamp(up - far * 0.42, 0.0, 1.0);
			at = lit_at * pow(1.0 - was, 1.7) + vec2(sin(was * 9.0 + seed), 0.0) * (1.0 - was);
			gone = up > 1.0 || up < far * 0.42 ? 9.0 : far * 3.4 + 0.4;
			wide = far == 0.0 ? head_wide : 1.0;
		} else if (n < 16.0 && back == 0.0) {
			// What falls off it on the way.
			float born = (n - 2.0) / 15.0;
			float since = (up - born) * RISES;
			at = lit_at * pow(1.0 - born, 1.7) + vec2((die - 0.5) * 9.0 * since, 13.0 * since * since);
			gone = since < 0.0 ? 9.0 : 1.4 + since * 4.6;
		}
	} else {
		float head = 1.0 - exp(-drag * t);
		float end = 1.0 - exp(-drag * max(0.0, t - trail));
		float e = mix(head, end, back);
		float then = back == 0.0 ? t : -log(max(1.0 - e, 0.00001)) / drag;
		at = thrown(n, e, then);
		float age = (still ? seconds : t) / (lasts * (0.8 + 0.2 * die));
		gone = back * 1.9 + 3.0 * age * age + (t < 0.14 ? 0.0 : (back == 0.0 ? 0.7 : 1.1));
		second = (kind == DOUBLE && mod(n, 5.0) < 2.0) || (kind == CROSSETTE && t > BREAKS) || (kind == RING && mod(n, 5.0) == 0.0);
		wide = back == 0.0 && gone < 1.7 ? head_wide : 1.0;
		if (kind == GLITTER && !still && age > 0.42) {
			// Its tails let go, each spark winks as it falls.
			gone = back > 0.0 || hash(vec2(n, floor(seconds * 7.0 + die * 7.0))) < 0.55 ? 9.0 : 3.6 * (age - 0.42);
			wide = 1.0;
		}
	}
	vec2 corner = UV * wide;
	at = floor(at + 0.5);
	if (mirrored) {
		at.y = floor(-at.y * FLAT + 0.5);
		at.x += floor(sin(at.y * 0.9 + world_time * 1.7) * 1.6 + 0.5);
		corner = UV * vec2(STROKE, 1.0);
		gone += 0.9;
		// The ripples swallow a row in three.
		gone = mod(at.y + floor(world_time * 1.2), 3.0) == 0.0 ? 9.0 : gone;
	}
	int step_of = clamp(int(floor(gone)), 0, 3);
	tone = vec4(second ? others[step_of] : tones[step_of], step_of == 3 ? EMBER : 1.0);
	VERTEX = gone < 4.0 ? at + corner : vec2(0.0);
}

void fragment() {
	COLOR = vec4(to_canvas(tone.rgb), tone.a);
}
