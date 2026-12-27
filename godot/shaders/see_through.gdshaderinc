// Whoever stands behind something is seen in it (SeenThrough: the hero, the
// foes in the fight, whoever walks with them), pixel for pixel as they move:
// in their own colours, the piece's a thin veil over them, a soft light round
// their edge, and the piece whole round them. (In its shade, till v0.491,
// they were a dark figure pasted on it.) A tree's crown, a roof, a bench, a
// great beast: everything tall drawn over an actor says SEE_THROUGH last in
// its fragment(). `foot` is the y the piece is sorted on, in the canvas: its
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
// This far behind it they are wholly under its veil: as they step round a
// trunk it comes over them little by little.
const float SEEN_DEEP = 7.0;
// One who stands on the very row of a piece is drawn under it.
const float SEEN_LEVEL = 0.05;
// How much of the piece lies over them, by day and at night (a wood is dark
// enough by then).
const float SEEN_VEIL = 0.35;
const float SEEN_NIGHT = 0.2;
// The light round their edge: the hero's, a foe's, a friend's; and how much of
// it the piece's own colour there takes, towards the light and away from it.
const vec3 SEEN_HERO = vec3(1.0, 0.93, 0.68);
const vec3 SEEN_FOE = vec3(1.0, 0.56, 0.4);
const vec3 SEEN_FRIEND = vec3(0.7, 0.9, 1.0);
const float SEEN_LIT = 0.85;
const float SEEN_FAR = 0.45;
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

// How far behind a piece sorted on `foot` stands who is in `who` (a texel of
// the picture), in pixels: 0, nobody there or in front of it.
float seen_past(vec4 who, float foot) {
	float feet = seen_from.y - SEEN_FEET + (floor(who.g * 255.0 + 0.5) * 256.0 + floor(who.r * 255.0 + 0.5)) / SEEN_FINE;
	return who.a < 0.1 || abs(who.b * 255.0 - SEEN_OWN) < 0.5 ? 0.0 : max(foot + SEEN_LEVEL - feet, 0.0);
}

bool shows_someone(vec2 pixel, float foot) {
	return seen_past(seen_at(floor(pixel - seen_from.xy)), foot) > 0.0;
}

// A piece's own colour, `own`, at `pixel` (canvas pixels) with who is behind it
// there, as the screen shows them by day (alpha 0: nobody).
vec4 seen_behind(vec3 own, vec2 pixel, float foot) {
	vec2 at = floor(pixel - seen_from.xy);
	vec4 who = seen_at(at);
	float past = seen_past(who, foot);
	if (past <= 0.0) {
		return vec4(0.0);
	}
	float deep = min(past / SEEN_DEEP, 1.0);
	vec3 shape = mix(texelFetch(seen, ivec2(at), 0).rgb, own, mix(SEEN_VEIL, SEEN_NIGHT, world_tone.w) * deep);
	// Two shapes that touch keep an edge between them.
	bool left = abs(seen_at(at - vec2(1.0, 0.0)).a - who.a) > 0.1;
	bool right = abs(seen_at(at + vec2(1.0, 0.0)).a - who.a) > 0.1;
	bool up = abs(seen_at(at - vec2(0.0, 1.0)).a - who.a) > 0.1;
	bool down = abs(seen_at(at + vec2(0.0, 1.0)).a - who.a) > 0.1;
	if (left || right || up || down) {
		vec3 light = who.a > 0.9 ? SEEN_HERO : (who.a > 0.6 ? SEEN_FOE : SEEN_FRIEND);
		shape = mix(shape, mix(own, light, right || down ? SEEN_FAR : SEEN_LIT), deep);
	}
	return vec4(shape, 1.0);
}

// In fragment(), COLOR final but for them: they stand as light at night as
// they do in the open. And of a piece the lights rim (RELIEF_RIM), a lamp
// lights them by their day's colours and draws no edge of the piece on them.
#define SEE_THROUGH vec4 behind = seen_behind(to_display(COLOR.rgb), canvas_pos, foot); if (behind.a > 0.0) { COLOR.rgb = to_canvas(night_lifts(behind.rgb)); }
#define SEE_THROUGH_RIMMED SEE_THROUGH if (behind.a > 0.0) { rim_sky = COLOR.rgb - to_canvas(behind.rgb); rim_out = vec3(0.0); }
