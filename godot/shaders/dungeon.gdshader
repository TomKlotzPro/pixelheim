shader_type canvas_item;
// A dungeon's ground and its rock (DungeonLayer), each one picture as our own
// hand drew it (DungeonArt), its wear, its damp and its moss in it: here is
// only what the game adds. The lamps and the lantern carve the stones from
// their own joints (Light relief); and on the sea cave's ground lies the sea:
// its pools, and the ways the tide comes in by, in the paintbox's water. They
// lie lower than the floor, as every water does: the bank north of them is
// seen from the front, dark, and its shade is on the water; the stone round
// them is wet, and level strokes of light lie on them. What may be waded is
// clear, its bed seen from bank to bank; what bars the way is dark, with foam
// along every bank: the two are told apart by that alone.

#include "res://shaders/linear.gdshaderinc"
// A joint is a step darker than its stone, wherever one is drawn.
#define RELIEF_OTHER_JOINT RELIEF_JOINT
#define RELIEF_WHOLE_SHEET
#include "res://shaders/relief.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"
#include "res://shaders/pools.gdshaderinc"
#include "res://shaders/paintbox.gdshaderinc"

global uniform float world_time;
// How high the floor stands over the water, in pixels.
const float BANK_FACE = 3.0;
#include "res://shaders/water_ink.gdshaderinc"

uniform vec2 map_pixels;
// A texel a cell: how deep the pools lie (DungeonLook's `water`); and the
// sea's ways (Tide.mask): red its channels, green its always deep water.
uniform sampler2D pools : filter_linear, repeat_disable, hint_default_black;
uniform sampler2D tideway : filter_linear, repeat_disable, hint_default_black;
// How high the sea stands in its channels, 0 to 1 (Tide, Flood), and whether
// it bars them: up to the end of its fall (Tide.is_high), so never as it rises.
uniform float tide = 0.0;
uniform bool barred = false;
// How strongly the way it is about to take is told (Flood): a blue over the
// wet sand, brighter along its edge.
uniform float told : hint_range(0.0, 1.0) = 0.0;
const vec3 COMING = vec3(0.2, 0.62, 1.0);
// The rock the rooms were cut in, wherever a wall's picture has `rock_ink`
// (DungeonArt.deep; its alpha: how much of it the dark takes), and where in it
// this floor begins; and a texel a cell, the picture's EDGE of one round the
// map with them, how far into it each lies (DungeonArt.paint's `buried`), in
// fifths of a cell.
uniform sampler2D rock : filter_nearest, repeat_enable, hint_default_black;
uniform sampler2D buried : filter_linear, repeat_disable, hint_default_black;
uniform vec3 rock_ink = vec3(-1.0);
uniform vec2 rock_from;
// Where it is no rock but a drop (LampsAgain): how far it has been left behind
// by whoever walks over it, in pixels; and what hangs burning in it, added to
// it, the alpha how many of the others burn before that one does.
uniform vec2 behind;
uniform sampler2D burning : filter_nearest, repeat_enable, hint_default_transparent;
uniform float burn : hint_range(0.0, 1.0) = 0.0;
// What the floor's own dark takes of a colour, given back to it.
uniform vec3 over = vec3(1.0);
// It is whole behind the coping, and goes under by steps, their edges
// wandering, in this many cells, until the dark has this much of it.
const float SEEN_TO = 2.0;
const float GONE_BY = 6.8;
const float STEPS = 4.0;
const float GONE = 0.9;

varying vec2 world_pos;

// How wide the stone lies wet round it, in pixels.
const float WET = 3.0;
// Wet stone, and stone under the shallows: what is left of its own colours.
const vec3 WET_STONE = vec3(0.68, 0.78, 0.84);
const vec3 DROWNED = vec3(0.62, 0.92, 0.9);
// What of the water's own ink lies over their bed, by its tone: which, and how much.
const int VEIL[4] = int[4](2, 2, 3, 4);
const float VEILS[4] = float[4](0.4, 0.5, 0.36, 0.3);
// How much of its bed's own hue the water takes from it: over red stone the sea
// cave's own would run brown.
uniform float takes_hue : hint_range(0.0, 1.0) = 0.0;

// The foam along the banks of what bars the way, `edge` pixels out from them:
// its ink, 0 where there is none. It drifts along them, thick and thin.
int foam_at(vec2 w, float edge) {
	float much = 0.7 * value_noise(vec2(w.x + floor(world_time * 3.0), w.y) / vec2(9.0, 6.0) + 21.7) + 0.3 * value_noise(w / vec2(4.0, 3.0) + 5.2);
	float reach = 9.0 * (much - 0.36);
	return edge > reach ? 0 : (edge > max(1.0, 0.5 * reach) ? 3 : 5);
}

// The water at `px`, `far` pixels in from its shore (under none: out on the
// stone), `above` as far in as the pixel BANK_FACE higher: over `c`, what is
// drawn there. `deep`: it bars the way, and nothing of the stone shows.
vec3 sea_over(vec3 c, vec2 px, float far, float above, bool deep) {
	if (far < 0.0) {
		return far > -WET ? c * WET_STONE : c;
	}
	if (above < 0.0) {
		// The floor's edge, from the front: its lip, then its dark, a step
		// down alone where the bed is seen.
		return deep ? (above > -1.0 ? INK_FEN[0] : c * 0.42) : c * (above > -1.0 ? 0.5 : 0.72);
	}
	vec2 w = floor(px);
	int ink = water_tone(w - vec2(floor(world_time * 2.0), 0.0), above, deep ? 1.0 : 0.0);
	vec3 bed = mix(c, vec3(dot(c, vec3(0.45, 0.35, 0.2))), takes_hue) * DROWNED;
	vec3 water = deep ? (ink == 1 ? INK_FEN[0] : INK_WATER[ink - 2]) : mix(bed, INK_WATER[VEIL[ink]], VEILS[ink]);
	int stroke = above > 3.0 ? water_stroke(w - vec2(floor(world_time * 3.0), 0.0)) : 0;
	if (stroke > 0) {
		water = INK_WATER[(deep ? 0 : 2) + stroke];
	}
	int foam = deep ? foam_at(w, min(far, above)) : 0;
	if (foam > 0) {
		return INK_WATER[foam];
	}
	// A drop from the roof: a ring where it fell, spreading, then gone.
	vec2 spot = floor(w / 24.0);
	float beat = fract(world_time / 3.3 + hash(spot + 1.9));
	vec2 off = w - spot * 24.0 - 8.0 - floor(vec2(hash(spot + 5.1), hash(spot + 46.8)) * 8.0);
	float out_to = length(off * vec2(1.0, 2.0));
	// A pixel thick all the way round, flat as it lies.
	float thick = 0.5 * length(off * vec2(1.0, 4.0)) / max(out_to, 1.0);
	float wide = beat * 14.0;
	// Under a few pixels wide a ring is a box: it starts as the splash.
	bool ring = wide < 3.6 ? abs(off.y) < 0.6 && abs(off.x) < wide * 0.7 : abs(out_to - wide) < thick;
	if (beat < 0.5 && hash(spot + 9.9) > 0.55 && ring) {
		water = INK_WATER[beat < 0.3 ? 5 : 4];
	}
	return water;
}

// The bed of the sea's way while it is out: wet sand in long ripples, the
// weed it left in a line along its edge.
vec3 sea_bed(vec3 c, vec2 px, float far) {
	if (far < 3.0) {
		float left = hash(floor(px / vec2(3.0, 2.0)) + 4.4);
		return left > 0.55 ? INK_FEN[left > 0.8 ? 2 : 1] : c * WET_STONE;
	}
	float ripple = fract((px.y + 3.0 * value_noise(px / vec2(23.0, 9.0)) + 2.0 * value_noise(px / vec2(7.0, 5.0) + 9.1)) / 5.0);
	return c * WET_STONE * (ripple < 0.2 ? 0.76 : (ripple < 0.4 ? 1.24 : 1.0));
}

// How much of the rock is lost in the dark at `px`: past the map's edge it
// goes on under.
float buried_at(vec2 px) {
	vec2 past = max(max(-px, px - map_pixels), vec2(0.0));
	float cells = texture(buried, (px + CELL) / (map_pixels + 2.0 * CELL)).r * 51.0 + max(past.x, past.y) / CELL;
	cells += 1.8 * (value_noise(px / 21.0) - 0.5);
	return GONE * clamp(ceil((cells - SEEN_TO) / (GONE_BY - SEEN_TO) * STEPS) / STEPS, 0.0, 1.0);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 px = floor(world_pos) + 0.5;
	vec2 up = vec2(0.0, BANK_FACE);
	vec2 bend = shore_bend(px);
	vec2 at = px + bend * WANDER;
	float pool = (texture(pools, at / map_pixels).r - SHORE) * CELL;
	vec4 way = texture(tideway, (px + bend * WAY_WANDER) / map_pixels);
	vec4 way_above = texture(tideway, (px + bend * WAY_WANDER - up) / map_pixels);
	bool under = false;
	if (pool > -WET || way.r + way.g > 0.2) {
		vec3 c = to_display(COLOR.rgb);
		float risen = risen_at(px, way.r, tide);
		// A pool the sea has come in over has no bank left.
		bool lost = tide > 0.0 && risen > 0.0;
		if (pool > (lost ? 0.0 : -WET)) {
			c = sea_over(c, px, pool, lost ? pool : (texture(pools, (at - up) / map_pixels).r - SHORE) * CELL, false);
			under = pool >= 0.0;
		} else {
			// The channels join the deep once the sea is in; until it is, it comes
			// up them from the middle.
			float full = step(0.98, tide);
			float deep = (way.g + way.r * full - 0.5) * CELL;
			float deep_above = (way_above.g + way_above.r * full - 0.5) * CELL;
			float bed = (way.r - 0.5) * CELL;
			if (deep > -WET || full > 0.0) {
				c = sea_over(c, px, deep, deep_above, true);
				under = deep >= 0.0;
			} else if (bed >= 0.0) {
				under = lost;
				if (lost) {
					// In pixels, however gently the mask falls there (the grotto's
					// hall: its front was a dark band ten pixels wide).
					vec2 slope = vec2(risen_at(px + vec2(1.0, 0.0), texture(tideway, (px + vec2(1.0, 0.0) + bend * WAY_WANDER) / map_pixels).r, tide),
							risen_at(px + vec2(0.0, 1.0), texture(tideway, (px + vec2(0.0, 1.0) + bend * WAY_WANDER) / map_pixels).r, tide)) - risen;
					risen /= max(length(slope), 0.02);
					c = !barred && risen < 1.0 ? INK_WATER[4] : sea_over(c, px, risen, risen, barred);
				} else {
					c = mix(sea_bed(c, px, bed), COMING, told * (bed < 1.5 ? 0.7 : 0.26));
				}
			} else if (bed > -WET) {
				c *= WET_STONE;
			}
		}
		COLOR.rgb = to_canvas(c);
	}
	if (rock_ink.r >= 0.0) {
		vec3 c = to_display(COLOR.rgb);
		// What lies caught in the rock is seen a little further in than it is.
		float takes = 0.7;
		vec3 more = vec3(0.0);
		if (distance(c, rock_ink) < 0.002) {
			vec2 into = (px + rock_from - behind) / vec2(textureSize(rock, 0));
			vec4 deep = texture(rock, into);
			c = deep.rgb;
			takes = deep.a;
			if (burn > 0.0) {
				vec4 flame = texture(burning, into);
				float low = step(0.5, hash(vec2(flame.a * 91.0, floor(world_time * 5.0))));
				more = flame.rgb * over * step(0.01, flame.a) * step(flame.a, burn) * (1.0 - 0.14 * low);
			}
		}
		COLOR.rgb = to_canvas(mix(c, rock_ink, takes * buried_at(px)) + more);
	}
	NORMAL_MAP = relief > 0.0 && !under ? RELIEF_SHAPE(RELIEF_CARVED, true) : RELIEF_FLAT;
}
