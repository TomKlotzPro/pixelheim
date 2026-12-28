// How a light lies on flat ground by night: in a pool, in a few broad tones,
// the land's own colours come back in it as warm as the flame. A shader of
// flat ground (region_tint's land, relief's paving) includes this before
// relief.gdshaderinc, whose light() draws the pool; it writes, in vertex(),
//     POOL_VERTEX
// and in fragment(), of what it draws in the screen's colours,
//     POOL_FRAGMENT(<by itself>, <as the night shows it>);
// Godot reads a light's picture at the screen's pixel whatever LIGHT_VERTEX
// says, so the pool is worked out from the light's place and its reach.
// Included after wind.gdshaderinc and linear.gdshaderinc.

#include "res://shaders/noise.gdshaderinc"
#include "res://shaders/paintbox.gdshaderinc"

#define LIGHT_POOL
// Lights.RELIEF_HEIGHT and REACH_PACK, which a light's reach is read by.
const float LIGHT_HEIGHT = 40.0;
const float LIGHT_PACK = 1024.0;
// The pixel in the plane; the view's place and scale, for the light at an
// art pixel's middle: the same number over the whole of it (worked out from
// the pixel's own place, a tone's edge came out combed).
varying vec2 pool_at;
varying flat vec4 view_of;
// What is drawn here, by itself and as the night shows it, in the screen's
// colours, for the light to bring the one back out of the other; and whether
// it lies flat, so a pool lies on it (2: open water, where the lamp itself
// comes apart in strokes and its pool is faint; more on a swell's shoulder,
// less in its trough).
varying vec3 own_land;
varying vec3 night_land;
varying float flat_here;
#define POOL_VERTEX pool_at = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy + plane_origin; view_of = vec4(CANVAS_MATRIX[0].x, CANVAS_MATRIX[1].y, CANVAS_MATRIX[3].xy)
#define POOL_FRAGMENT(own, night) own_land = own; night_land = night; flat_here = 1.0; LIGHT_VERTEX.xy = (floor(pool_at) + 0.5 - plane_origin) * view_of.xy + view_of.zw

// A lamp's pool on the ground, seen from above and aslant: an oval round its
// foot, POOL_FLAT wider than tall, whole at its heart and then sinking in
// three tones (POOL_TONES, each ending at its share of the reach,
// POOL_ENDS). Its edges waver slowly, POOL_WAVER of the reach over
// POOL_WAVES art pixels, and break in tufts, POOL_FRAY over POOL_TUFTS.
const float POOL_FLAT = 1.3;
const vec4 POOL_ENDS = vec4(0.4, 0.62, 0.81, 0.96);
const vec4 POOL_TONES = vec4(1.0, 0.6, 0.3, 0.1);
const float POOL_WAVER = 0.14;
const float POOL_WAVES = 15.0;
const float POOL_FRAY = 0.12;
const float POOL_TUFTS = 2.3;
// A lit window's light thrown on the ground before it: the glass's half
// width in art pixels, how much wider by its end (a share of its length),
// where its tones end; and how far down the bar across its panes falls. An
// open door's (SPILL_DOOR) is wider and stronger, and has no bar.
#ifdef SPILL_DOOR
const float SPILL_GLASS = 9.0;
const vec3 SPILL_TONES = vec3(0.9, 0.55, 0.25);
const bool SPILL_BARRED = false;
#else
const float SPILL_GLASS = 6.5;
const vec3 SPILL_TONES = vec3(0.7, 0.4, 0.15);
const bool SPILL_BARRED = true;
#endif
const float SPILL_OPENS = 0.24;
const vec3 SPILL_ENDS = vec3(0.26, 0.52, 0.8);
const float SPILL_BAR = 9.0;

// How much of a light lies on the ground at the art pixel `px` (plane
// pixels), `off` from it in art pixels: a lamp's pool, or (`reach` under 0)
// a window's.
float light_pool(vec2 off, float reach, vec2 px) {
	float far = reach > 0.0 ? length(off * vec2(1.0, POOL_FLAT)) / reach : off.y / -reach;
	if (far > 1.1 || (reach < 0.0 && (far < 0.0 || abs(off.x) > SPILL_GLASS + 3.0 - far * reach * SPILL_OPENS))) {
		return 0.0;
	}
	float tuft = value_noise(px / POOL_TUFTS) - 0.5;
	if (reach < 0.0) {
		float inside = SPILL_GLASS - far * reach * SPILL_OPENS - abs(off.x) + tuft * 3.0;
		far += tuft * POOL_FRAY + (inside < 2.0 ? 0.26 : 0.0);
		if (inside < 0.0 || far > SPILL_ENDS.z) {
			return 0.0;
		}
		// Its bars, a tone darker, as far as the light is strong.
		bool barred = SPILL_BARRED && (floor(off.x) == 0.0 || floor(off.y) == SPILL_BAR);
		return far < SPILL_ENDS.x && !barred ? SPILL_TONES.x : (far < SPILL_ENDS.y ? SPILL_TONES.y : SPILL_TONES.z);
	}
	far += (value_noise(px / POOL_WAVES + vec2(0.25, -0.15) * world_time) - 0.5) * POOL_WAVER + tuft * POOL_FRAY;
	return far < POOL_ENDS.x ? POOL_TONES.x : (far < POOL_ENDS.y ? POOL_TONES.y : (far < POOL_ENDS.z ? POOL_TONES.z : (far < POOL_ENDS.w ? POOL_TONES.w : 0.0)));
}

// A lamp seen in the water: under its foot, as far down as its flame stands
// over it (about LAMP_HIGH of its reach, LAMP_STANDS px at the least and the
// most), it comes apart in level strokes, wide and hot round the flame's own
// place, short embers at the ends, each row lying a while and then another.
// How hot the art pixel `px` is (`off` from the light, `reach` its reach), 0
// to 1; under 0 where no stroke lies. A swell takes it whole and wide on its
// shoulder (`lift` above 0) and leaves its trough dark (under 0).
const float LAMP_HIGH = 0.36;
const vec2 LAMP_STANDS = vec2(8.0, 34.0);
const float WATER_POOL = 0.35;
float lamp_stroke(vec2 off, float reach, vec2 px, float lift) {
	float high = clamp(reach * LAMP_HIGH, LAMP_STANDS.x, LAMP_STANDS.y);
	float near = 1.0 - abs(off.y - high) / (high * 0.75 + 4.0);
	if (near <= 0.0 || off.y < 1.0 || lift < 0.0) {
		return -1.0;
	}
	float turn = floor(world_time * 1.7 + hash(vec2(px.y, 6.1)) * 5.0);
	vec2 dice = vec2(px.y, turn * 3.1 + 0.7);
	if (hash(dice) > 0.55 + 0.35 * near + lift) {
		return -1.0;
	}
	float half_wide = 0.8 + 3.6 * near + 1.8 * hash(dice + 2.2) + 8.0 * lift;
	float across = abs(floor(off.x) + 0.5 - floor((hash(dice + 5.5) - 0.5) * 3.2));
	if (across > half_wide + 2.0) {
		return -1.0;
	}
	if (across < half_wide - 1.5 && near > 0.6 && mod(px.y, 2.0) < 1.0) {
		return 0.99;
	}
	return across < half_wide ? (near < 0.4 ? 0.3 : 0.6) : (near < 0.6 ? 0.1 : 0.3);
}
