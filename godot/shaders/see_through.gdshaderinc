// Whoever stands behind something is seen in it (SeenThrough: the hero, the
// foes in the fight, whoever walks with them), pixel for pixel as they move:
// whole, in its shade, and the piece whole round them. (Their colours and the
// piece's mixed under a pale edge, till v0.493, were a mush of two pictures.)
// They stand in what grows, not behind it: its lit leaves pass in front of
// them up to the chest (SEEN_LEAF). A tree's crown, a roof, a bench, a great
// beast: everything tall drawn over an actor says SEE_THROUGH last in its
// fragment(). `foot` is the y the piece is sorted on, in the canvas: its
// sprite's own origin (MapLayer.see_through puts it there), and only who
// stands above it is behind it.

#include "res://shaders/moonlit.gdshaderinc"

// Their picture, a texel a pixel of the world: on its left half their colours,
// on its right what is said of them (red and green: how far down they stand;
// blue: a great foe's own number; alpha: whose shape it is); and where it lies
// (its corner, a half's size).
global uniform sampler2D seen;
global uniform vec4 seen_from;

// SeenThrough's FEET and FINE.
const float SEEN_FEET = 128.0;
const float SEEN_FINE = 64.0;
// This far behind it they are wholly in its shade: as they step round a trunk
// it falls on them little by little.
const float SEEN_DEEP = 7.0;
// One who stands on the very row of a piece is drawn under it.
const float SEEN_LEVEL = 0.05;
// What its shade does to their colours, by day and at night (a wood is dark
// enough by then).
const vec3 SEEN_SHADE = vec3(0.66, 0.62, 0.8);
const vec3 SEEN_NIGHT = vec3(0.85, 0.83, 0.92);
// A foe is never lost in there: a line of its light down its lit side.
const vec3 SEEN_FOE = vec3(1.0, 0.56, 0.4);
const float SEEN_LINE = 0.85;
// Leaves reach this high over their feet, in pixels: never over a face. What
// grows says before it takes this in how it knows a lit leaf (tree.gdshader).
const float SEEN_LEAVES = 13.0;
#ifndef SEEN_LEAF
#define SEEN_LEAF false
#endif
// A great foe is on the picture as well, and is not behind itself: its shader
// says its own number here before it takes this in.
#ifndef SEEN_OWN
#define SEEN_OWN -1.0
#endif

vec4 seen_at(vec2 at) {
	if (any(lessThan(at, vec2(0.0))) || any(greaterThanEqual(at, seen_from.zw))) {
		return vec4(0.0);
	}
	return texelFetch(seen, ivec2(at + vec2(seen_from.z, 0.0)), 0);
}

// The y of the feet of who is in `who` (a texel of the picture).
float seen_feet(vec4 who) {
	return seen_from.y - SEEN_FEET + (floor(who.g * 255.0 + 0.5) * 256.0 + floor(who.r * 255.0 + 0.5)) / SEEN_FINE;
}

// How far behind a piece sorted on `foot` they stand, in pixels: 0, nobody
// there or in front of it.
float seen_past(vec4 who, float foot) {
	return who.a < 0.1 || abs(who.b * 255.0 - SEEN_OWN) < 0.5 ? 0.0 : max(foot + SEEN_LEVEL - seen_feet(who), 0.0);
}

bool shows_someone(vec2 pixel, float foot) {
	return seen_past(seen_at(floor(pixel - seen_from.xy)), foot) > 0.0;
}

// Who is behind a piece at `pixel` (canvas pixels), as the screen shows them
// by day (alpha 0: nobody; 0.5: low enough for a leaf to pass before them).
vec4 seen_behind(vec2 pixel, float foot) {
	vec2 at = floor(pixel - seen_from.xy);
	vec4 who = seen_at(at);
	float past = seen_past(who, foot);
	if (past <= 0.0) {
		return vec4(0.0);
	}
	float deep = min(past / SEEN_DEEP, 1.0);
	vec3 shape = texelFetch(seen, ivec2(at), 0).rgb * mix(vec3(1.0), mix(SEEN_SHADE, SEEN_NIGHT, world_tone.w), deep);
	if (who.a > 0.6 && who.a < 0.9 && (abs(seen_at(at - vec2(1.0, 0.0)).a - who.a) > 0.1 || abs(seen_at(at - vec2(0.0, 1.0)).a - who.a) > 0.1)) {
		shape = mix(shape, SEEN_FOE, SEEN_LINE * deep);
	}
	return vec4(shape, seen_feet(who) - pixel.y < SEEN_LEAVES ? 0.5 : 1.0);
}

// In fragment(), COLOR final but for them: they stand as light at night as
// they do in the open. And of a piece the lights rim (RELIEF_RIM), a lamp
// lights them by their day's colours and draws no edge of the piece on them.
#define SEE_THROUGH vec4 behind = seen_behind(canvas_pos, foot); if (behind.a == 0.5 && SEEN_LEAF) { behind.a = 0.0; } if (behind.a > 0.0) { COLOR.rgb = to_canvas(night_lifts(behind.rgb)); }
#define SEE_THROUGH_RIMMED SEE_THROUGH if (behind.a > 0.0) { rim_sky = COLOR.rgb - to_canvas(behind.rgb); rim_out = vec3(0.0); }
