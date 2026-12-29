// Whoever stands behind something is hidden by it, and a thin line of light
// follows their shape there, pixel for pixel as they move (SeenThrough: the
// hero, the foes in the fight, whoever walks with them), so that nobody is
// lost in a wood or behind a great beast. (Shown whole in its shade, till
// v0.501, they stood before the trunk they had gone behind.) A tree's crown,
// a roof, a bench, a great beast: everything tall drawn over an actor says
// SEE_THROUGH last in its fragment(). `foot` is the y the piece is sorted on,
// in the canvas: its sprite's own origin (MapLayer.see_through puts it
// there), and only who stands above it is behind it.

#include "res://shaders/moonlit.gdshaderinc"

// Their picture, a texel a pixel of the world, says of each how far down they
// stand (red and green), a great foe's own number (blue) and whose shape it is
// (alpha); and where it lies: its corner, its size.
global uniform sampler2D seen;
global uniform vec4 seen_from;

// SeenThrough's FEET and FINE.
const float SEEN_FEET = 128.0;
const float SEEN_FINE = 64.0;
// One who stands on the very row of a piece is drawn under it.
const float SEEN_LEVEL = 0.05;
// The line, a pixel wide: warm for the hero and their friends, a foe's red;
// whole on the side the light comes from, fainter on the other; this bright
// in the deepest night. Round it a dark one (the picture's EDGE): cream on a
// tent's cream canvas, the line alone was lost, and the fight with it.
const vec3 SEEN_HERO = vec3(1.0, 0.94, 0.74);
const vec3 SEEN_FOE = vec3(1.0, 0.56, 0.4);
const float SEEN_AWAY = 0.7;
const float SEEN_BRIGHT = 0.8;
const vec4 SEEN_EDGE = vec4(0.1, 0.07, 0.15, 0.7);
// Within it the piece is a little darker (the last: how much).
const vec4 SEEN_WITHIN = vec4(0.09, 0.09, 0.2, 0.24);
// A great foe is on the picture as well, and is not behind itself: its shader
// says its own number here before it takes this in.
#ifndef SEEN_OWN
#define SEEN_OWN -1.0
#endif

vec4 seen_at(vec2 at) {
	if (any(lessThan(at, vec2(0.0))) || any(greaterThanEqual(at, seen_from.zw))) {
		return vec4(0.0);
	}
	return texelFetch(seen, ivec2(at), 0);
}

// The y of the feet of who is in `who` (a texel of the picture).
float seen_feet(vec4 who) {
	return seen_from.y - SEEN_FEET + (floor(who.g * 255.0 + 0.5) * 256.0 + floor(who.r * 255.0 + 0.5)) / SEEN_FINE;
}

bool seen_ends(vec2 at, float whose) {
	return abs(seen_at(at).a - whose) > 0.1;
}

// What is laid over a piece sorted on `foot` at `pixel` (canvas pixels) for
// who is behind it: a colour of the day's, and how much of it.
vec4 seen_behind(vec2 pixel, float foot) {
	vec2 at = floor(pixel - seen_from.xy);
	vec4 who = seen_at(at);
	if (who.a < 0.1 || abs(who.b * 255.0 - SEEN_OWN) < 0.5 || seen_feet(who) >= foot + SEEN_LEVEL) {
		return vec4(0.0);
	}
	if (who.a < 0.4) {
		return SEEN_EDGE;
	}
	vec3 line = (who.a > 0.6 && who.a < 0.9 ? SEEN_FOE : SEEN_HERO) * max(SEEN_BRIGHT / world_tone.rgb, vec3(1.0));
	if (seen_ends(at - vec2(1.0, 0.0), who.a) || seen_ends(at - vec2(0.0, 1.0), who.a)) {
		return vec4(line, 1.0);
	}
	return seen_ends(at + vec2(1.0, 0.0), who.a) || seen_ends(at + vec2(0.0, 1.0), who.a) ? vec4(line, SEEN_AWAY) : SEEN_WITHIN;
}

// In fragment(), COLOR final but for them. And of a piece the lights rim
// (RELIEF_RIM), the line stands in a light of its own: no lamp dims it.
#define SEE_THROUGH vec4 behind = seen_behind(canvas_pos, foot); COLOR.rgb = mix(COLOR.rgb, to_canvas(behind.rgb), behind.a);
#define SEE_THROUGH_RIMMED SEE_THROUGH rim_sky *= 1.0 - behind.a; if (behind.a > 0.5) { rim_sky = COLOR.rgb; rim_out = vec3(0.0, 0.0, -1.0); }
