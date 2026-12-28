shader_type canvas_item;
render_mode blend_premul_alpha;
// What a dungeon's floor throws back (PolishedFloor): light, added to the
// floor's own, so its joints and its cracks stay. The walls, whole, from each
// one's foot out; the lamps' flames; and whoever stands on it, all drawn upside
// down by the node. All of the Kings' Vault's polished stone does, but for its
// carpets; in a crypt only the water that stands in its hollows.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"
#include "res://shaders/moonlit.gdshaderinc"

// The dungeon's picture, a texel a pixel: red, how many pixels out from the
// foot of the wall over it (0: none near); green, whether it is bare stone.
uniform sampler2D feet : filter_nearest, repeat_disable, hint_default_black;
// How far up and left of the map its first pixel lies.
uniform float edge = 0.0;
// How far out from its foot a wall shows (PolishedFloor.HIGH).
uniform float high = 40.0;
// How low a crypt's floor lies, a texel a pixel as `feet`: water over
// WATERLINE, sodden stone DAMP round it. Without it all of the floor shines.
uniform sampler2D hollows : filter_nearest, repeat_disable, hint_default_white;
uniform bool seeps = false;

const float WATERLINE = 0.75;
const float DAMP = 0.07;
// How much of a wall shows at its very foot; and at `high`, where stone shows
// none of it any more, in still water.
const float WALLS = 0.8;
const float IN_WATER = 0.45;
// Added to the screen's own colours as much shows more than added to light, and
// the more the darker what it is added to: how much of it stone takes, and water.
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
const vec2 ADDS = vec2(0.6, 0.42);
#else
const vec2 ADDS = vec2(1.0);
#endif
// Still water in the dark: what lies over the stone in it, its far bank's
// shadow, the light its near edge and a ring catch; and how much each hides.
const vec3 WATER = vec3(0.14, 0.2, 0.33);
const vec3 BANK = vec3(0.04, 0.05, 0.09);
const vec3 GLINT = vec3(0.56, 0.62, 0.72);
const float WATER_DEPTH = 0.58;
const float BANK_DEPTH = 0.7;
const float GLINT_DEPTH = 0.6;
const float DAMP_DEPTH = 0.26;
// A lamp's light on it: broken dashes, this many of all, this bright, that move
// on now and then.
const float DASHES = 0.1;
const float DASH = 0.3;
// What still drips: one drop a RING_CELL at a time, RING_BEAT a second, its
// ring opening to RING_WIDE pixels.
const vec2 RING_CELL = vec2(58.0, 34.0);
const float RING_BEAT = 0.4;
const float RING_WIDE = 13.0;

varying vec2 world_pos;
// What is drawn: red 0, the walls; green 0, a flame; else who stands there, this
// much of them its alpha.
varying vec4 strip;
// Whether it is open water, 0 or 1.
varying float wet;

// Whether a drop's ring passes over `px`.
bool rung(vec2 px) {
	vec2 cell = floor(px / RING_CELL);
	float beat = world_time * RING_BEAT + hash(cell + 0.5) * 7.0;
	float age = fract(beat);
	vec2 middle = (cell + 0.3 + 0.4 * vec2(hash(cell + floor(beat) * 3.1 + 0.1), hash(cell + floor(beat) * 7.7 + 0.2))) * RING_CELL;
	return age < 0.8 && abs(length((px - middle) * vec2(1.0, 2.0)) - age * RING_WIDE) < 0.9;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	strip = COLOR;
}

void fragment() {
	vec2 px = floor(world_pos + edge) + 0.5;
	vec2 texel = 1.0 / vec2(textureSize(feet, 0));
	vec2 here = texture(feet, px * texel).rg;
	float deep = texture(hollows, px * texel).r - WATERLINE;
	bool shines = here.g > 0.5 && deep > 0.0;
	vec4 seen = texture(TEXTURE, UV);
	float much = strip.a * (strip.g < 0.5 ? 1.0 : seeps ? ADDS.y : ADDS.x);
	vec4 over = vec4(0.0);
	wet = 0.0;
	if (strip.r < 0.5) {
		// The walls: a hair out of true from one course of stones to the next.
		float out_from = floor(here.r * 255.0 + 0.5);
		float slips = floor(value_noise(vec2(px.x / 31.0, px.y / 4.0)) * 3.0) - 1.0;
		// None with reduced motion (no wind at all): a ring would hang there.
		bool ring = seeps && shines && world_wind > 0.0 && rung(px);
		seen = texture(TEXTURE, (px + vec2(slips, 1.0 - 2.0 * out_from + (ring ? 2.0 : 0.0))) * TEXTURE_PIXEL_SIZE);
		much *= out_from < 0.5 ? 0.0 : WALLS * mix(1.0, seeps ? IN_WATER : 0.0, out_from / high);
		if (seeps && here.g > 0.5 && deep > -DAMP) {
			over = vec4(BANK, DAMP_DEPTH);
			if (shines) {
				bool bank = texture(hollows, (px - vec2(0.0, 1.0)) * texel).r < WATERLINE;
				bool lip = texture(hollows, (px + vec2(0.0, 1.0)) * texel).r < WATERLINE && value_noise(px / 5.0) > 0.45;
				wet = bank ? 0.0 : 1.0;
				over = bank ? vec4(BANK, BANK_DEPTH) : lip || ring ? vec4(GLINT, GLINT_DEPTH) : vec4(WATER, WATER_DEPTH);
			}
			over = vec4(to_canvas(over.rgb), 1.0) * veil(over.a);
		}
	} else if (strip.g < 0.5) {
		// A flame shines by itself, there as on the wall.
		seen.rgb *= vec3(1.0) / max(to_canvas(world_tone.rgb), vec3(0.02));
	}
	COLOR = vec4(seen.rgb * (shines ? seen.a * much : 0.0), 0.0) + over;
}

void light() {
	LIGHT = vec4(0.0);
	if (strip.r < 0.5 || strip.g > 0.5) {
		vec2 px = floor(world_pos);
		float dash = wet * step(1.0 - DASHES, hash(vec2(floor(px.x / 4.0 + floor(world_time * 0.7 + hash(px.yy + 0.3) * 9.0) * 0.5), px.y) + 0.1));
		LIGHT = vec4(LIGHT_COLOR.rgb * (COLOR.rgb + to_canvas(vec3(DASH)) * dash) * LIGHT_ENERGY, LIGHT_IS_DIRECTIONAL ? 1.0 : LIGHT_COLOR.a);
		LAMP_SHOWS(COLOR.rgb * to_canvas(world_tone.rgb));
	}
}
