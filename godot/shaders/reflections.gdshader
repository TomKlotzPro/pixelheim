shader_type canvas_item;
// Reflections in the water (PIX-223): what stands on a bank - trees, houses,
// the hero, a lamp at night - mirrored upside down into the water below it,
// wavering, fading with the depth from the shore. A pass over the drawn world
// (its screen), between the world and the HUD: on each art pixel of water
// it finds the bank above (PunyTerrain.water_map's green: how many water
// cells lie above) and mixes in what the screen shows mirrored about it.
// Only water takes it: the screen's own colour must look like water, so a
// bridge's planks or the hero wading stay as they are. LightRig passes the
// view and the map: on the Reach's plane (One Reach, PIX-269, step 5) the
// view in the plane's pixels and the water of every map drawn round it,
// laid out from `mirror_origin` (the plane cell at its first texel), so a
// map beside the hero's mirrors its banks too and nothing jumps at a line.
// Inland (PIX-306) the mask's alpha holds the water's code: still pools and
// lakes mirror deeper and steadier than a running river, and the mire's
// murk, olive rather than blue, mirrors in its own tone. There the bank is
// drawn inside its water's cells (PIX-467), up to 15 pixels in in the mire,
// whose marsh passes for its murk by its colour: so inland only what
// region_tint drew as water mirrors, by the bank's own test
// (water_bank.gdshaderinc), or the hero's reflection lay on the dry marsh
// under their feet. The sea mirrors no bank: its surf breaks there. Out on it
// a pier's piles and the legs under its end (PIX-521, Jetty) are mirrored
// each about its own waterline, in the water under it, and so is all that
// floats (`afloat`), in strokes the swell pulls apart.

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"

uniform sampler2D screen : hint_screen_texture, filter_nearest;
// Read smoothly, as the ground reads it to lay the bank; a cell's own texel
// at its middle.
uniform sampler2D water_map : filter_linear, repeat_disable;
// The mask's size, in pixels.
uniform vec2 map_pixels = vec2(16.0);
uniform vec2 mirror_origin = vec2(0.0);
// The world under the screen: its top-left corner and size, in pixels.
uniform vec2 view_origin;
uniform vec2 view_size = vec2(320.0, 180.0);
// How deep a reflection reaches from the shore, in pixels, and how strongly
// it shows at the shore.
uniform float reach = 30.0;
uniform float strength = 0.38;

const float CELL = 16.0;
// Shade's water spills about this far past its cells, so a bank's waterline
// stands this far above the cells' edge.
const float SPILL = 4.0;

// Still water mirrors this much deeper and stronger, wavering less.
const float STILL_REACH = 1.5;
const float STILL_STRENGTH = 1.35;
// Where the bank steps back a column over (a pond's arm beside its body),
// the mirror eases out over this many pixels before the step (PIX-543: it
// stopped dead on the column's edge, a lighter rectangle in the Deepwood's
// pond).
const float STEP_FADE = 10.0;

// A pier's piles (Jetty.PILE_AT + PILE_SIZE.y: the first row of water under
// one, in its cell beside the deck; PILE_SIZE.x wide) and the legs under its
// end (Jetty.LEG_AT), and how far down the water mirrors them.
const float PILE_FOOT = 12.0;
const float PILE_WIDE = 6.0;
const float LEG_FOOT = 5.0;
const float PILE_REACH = 6.0;
const float PILE_STRENGTH = 0.5;
// A pier's own cell in the mask's alpha (PunyTerrain.SPAN_BIT, tone 0).
const int PIER = 8;
// What floats (MapView.afloat, in the plane's pixels): from x to z its
// waterline lies on the row y, and the water holds it w pixels down. Near the
// hull it is whole and dark; from HULL_BREAKS of the way down, strokes of it.
uniform vec4 afloat[8];
uniform int afloat_count = 0;
const float HULL_STRENGTH = 0.62;
const float HULL_BREAKS = 0.25;
const vec3 HULL_TINT = vec3(0.5, 0.72, 0.92);
// A lit port keeps its gold.
const vec3 PORT_TINT = vec3(0.95, 0.74, 0.5);

#include "res://shaders/water_bank.gdshaderinc"

// Water as drawn, by day or darkened by the night: blue well over red; the
// mire's dark olive murk (a bridge's planks are redder, its lily pads
// lighter).
bool looks_like_water(vec3 c, int tone) {
	if (tone == TONE_MIRE) {
		return c.g >= c.r * 0.95 && c.g > c.b * 0.9 && dot(c, vec3(0.3, 0.6, 0.1)) < 0.4;
	}
	return c.b > 0.12 && c.b > c.r * 1.8 && c.b > c.g * 0.75;
}

// The sea, its palest shallows too.
bool looks_like_sea(vec3 c) {
	return looks_like_water(c, 0) || (c.g > c.r * 1.3 && c.b > c.r * 1.25);
}

// How much of its mirror the water a column over (`side`: -1 west, 1 east)
// shows level with `px`, 0..1; 1 where that column is land (the mirror runs
// up to a bank beside it).
float mirror_beside(vec2 cell, vec2 px, float side, float deepest) {
	vec4 beside = texture(water_map, (cell + vec2(side, 0.0) - mirror_origin + 0.5) * CELL / map_pixels);
	if (beside.r <= 0.5) {
		return 1.0;
	}
	float shore = (cell.y - round(beside.g * 255.0)) * CELL - SPILL;
	return clamp(1.0 - (px.y - shore) / deepest, 0.0, 1.0);
}

void fragment() {
	// Screen UV per rect UV (the canvas may sit letterboxed in the window).
	vec2 per_uv = vec2(dFdx(SCREEN_UV.x) / dFdx(UV.x), dFdy(SCREEN_UV.y) / dFdy(UV.y));
	vec2 px = floor(view_origin + UV * view_size) + 0.5;
	vec2 cell = floor((px + vec2(0.0, SPILL)) / CELL);
	vec4 water = texture(water_map, (cell - mirror_origin + 0.5) * CELL / map_pixels);
	vec3 seen = to_display(texture(screen, SCREEN_UV).rgb);
	int code = int(round(water.a * 255.0));
	int tone = code / 16;
	bool still = tone > 0 && code % 8 == 0;
	COLOR = vec4(0.0);
	bool piled = false;
	if (water.r > 0.5 && tone == 0 && looks_like_water(seen, tone)) {
		// The sea under a pier's pile or leg: the deck's cell lies beside this
		// one (a pile) or above it (a leg), a span in the mask.
		vec2 own = floor(px / CELL);
		vec2 into = px - own * CELL;
		bool beside = into.x < PILE_WIDE || into.x > CELL - PILE_WIDE;
		float foot = into.y > PILE_FOOT && beside ? PILE_FOOT : LEG_FOOT;
		float under = into.y - foot;
		if (under > 0.0 && under < PILE_REACH) {
			vec2 deck = own + (foot == PILE_FOOT ? vec2(into.x < PILE_WIDE ? -1.0 : 1.0, 0.0) : vec2(0.0, -1.0));
			vec4 span = texture(water_map, (deck - mirror_origin + 0.5) * CELL / map_pixels);
			if (span.r > 0.5 && int(round(span.a * 255.0)) == PIER) {
				float waver = floor(sin(px.y * 0.7 + world_time * 2.2) * 0.7 + 0.5);
				vec2 mirrored = vec2(px.x + waver, px.y - 2.0 * under);
				vec3 image = to_display(texture(screen, SCREEN_UV + ((mirrored - view_origin) / view_size - UV) * per_uv).rgb);
				if (!looks_like_water(image, tone)) {
					piled = true;
					COLOR = vec4(to_canvas(mix(seen, image * vec3(0.62, 0.86, 1.0), PILE_STRENGTH * (1.0 - under / PILE_REACH))), 1.0);
				}
			}
		}
	}
	if (!piled && tone == 0) {
		for (int i = 0; i < afloat_count; i++) {
			float under = px.y - afloat[i].y;
			if (under <= 0.0 || under > afloat[i].w || px.x < afloat[i].x || px.x > afloat[i].z || water.r <= 0.5 || !looks_like_sea(seen)) {
				continue;
			}
			float far = under / afloat[i].w;
			// Each row slips aside in whole pixels, further the deeper, and
			// lies a while before it breaks elsewhere.
			float slips = floor(sin(px.y * 0.9 + world_time * 1.7) * (0.6 + 2.6 * far) + 0.5);
			float turn = floor(world_time * 1.2 + hash(vec2(px.y, 9.4)) * 6.0);
			if (value_noise(vec2(px.x / (13.0 - 7.0 * far), px.y * 3.7 + turn * 5.3)) < (far - HULL_BREAKS) * 1.05) {
				continue;
			}
			vec3 image = to_display(texture(screen, SCREEN_UV + ((vec2(px.x + slips, px.y - 2.0 * under) - view_origin) / view_size - UV) * per_uv).rgb);
			if (!looks_like_sea(image)) {
				vec3 held = image * (image.r > 0.55 && image.r > image.b * 1.6 ? PORT_TINT : HULL_TINT);
				COLOR = vec4(to_canvas(mix(seen, held, HULL_STRENGTH * (far < 0.55 ? 1.0 : 0.7))), 1.0);
			}
		}
	} else if (!piled && water.r > 0.5 && looks_like_water(seen, tone)) {
		float shore = (cell.y - round(water.g * 255.0)) * CELL - SPILL;
		float depth = px.y - shore;
		float deepest = still ? reach * STILL_REACH : reach;
		if (depth < deepest) {
			// A whole-pixel waver, so the mirrored art stays crisp.
			float waver = floor(sin(px.y * 0.7 + world_time * 2.2) * (still ? 0.7 : 1.2) + 0.5);
			vec2 mirrored = vec2(px.x + waver, shore - depth);
			vec2 at = SCREEN_UV + ((mirrored - view_origin) / view_size - UV) * per_uv;
			vec3 image = to_display(texture(screen, at).rgb);
			// Inland, only inside the bank as drawn (asked last: its sums are
			// the dearest here).
			int bank_code;
			vec2 bend;
			int bank_ground;
			if (at.y > 0.0 && !looks_like_water(image, tone)
					&& bank_in_water(px, px - mirror_origin * CELL, bank_code, bend, bank_ground) >= 0.0) {
				float fade = 1.0 - depth / deepest;
				// Eased down to the column beside's own where that is fainter.
				float across = px.x - cell.x * CELL;
				fade = min(fade, mix(mirror_beside(cell, px, -1.0, deepest), fade, clamp(across / STEP_FADE, 0.0, 1.0)));
				fade = min(fade, mix(mirror_beside(cell, px, 1.0, deepest), fade, clamp((CELL - across) / STEP_FADE, 0.0, 1.0)));
				fade *= strength * (still ? STILL_STRENGTH : 1.0);
				vec3 tinted = image * (tone == TONE_MIRE ? vec3(0.62, 0.7, 0.55) : vec3(0.62, 0.86, 1.0));
				COLOR = vec4(to_canvas(mix(seen, tinted, fade)), 1.0);
			}
		}
	}
}
