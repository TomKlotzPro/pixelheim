shader_type canvas_item;
// Reflections in the sea (PIX-223): a pass over the drawn world (its screen),
// between the world and the HUD. Out on it a pier's piles and the legs under
// its end (PIX-521, Jetty) are mirrored each about its own waterline, in the
// water under it, and so is all that floats (`afloat`), in strokes the swell
// pulls apart; it mirrors no bank, its surf breaks there. Only water takes
// them: the screen's own colour must look like it, so a boat or the hero
// wading stay as they are. LightRig passes the view and the map: on the
// Reach's plane (One Reach, PIX-269, step 5) the view in the plane's pixels
// and the water of every map drawn round it, laid out from `mirror_origin`
// (the plane cell at its first texel), so nothing jumps at a line. Rivers,
// ponds and the mire show who stands on their banks by themselves
// (water_mirror.gdshader).

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"

uniform sampler2D screen : hint_screen_texture, filter_nearest;
// A cell's own texel at its middle.
uniform sampler2D water_map : filter_linear, repeat_disable;
// The mask's size, in pixels.
uniform vec2 map_pixels = vec2(16.0);
uniform vec2 mirror_origin = vec2(0.0);
// The world under the screen: its top-left corner and size, in pixels.
uniform vec2 view_origin;
uniform vec2 view_size = vec2(320.0, 180.0);

const float CELL = 16.0;
// Shade's sea spills about this far past its cells.
const float SPILL = 4.0;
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
// What floats in the view (MapView.afloat, in the plane's pixels): from x to z
// its waterline lies on the row y, and the water holds it w pixels down. Near the
// hull it is whole and dark; from HULL_BREAKS of the way down, strokes of it.
// LightRig.HULLS of them at the most.
uniform vec4 afloat[24];
uniform int afloat_count = 0;
const float HULL_STRENGTH = 0.62;
const float HULL_BREAKS = 0.25;
const vec3 HULL_TINT = vec3(0.5, 0.72, 0.92);
// A lit port keeps its gold.
const vec3 PORT_TINT = vec3(0.95, 0.74, 0.5);

// Water as drawn, by day or darkened by the night: blue well over red.
bool looks_like_water(vec3 c) {
	return c.b > 0.12 && c.b > c.r * 1.8 && c.b > c.g * 0.75;
}

// The sea, its palest shallows too.
bool looks_like_sea(vec3 c) {
	return looks_like_water(c) || (c.g > c.r * 1.3 && c.b > c.r * 1.25);
}

void fragment() {
	// Screen UV per rect UV (the canvas may sit letterboxed in the window).
	vec2 per_uv = vec2(dFdx(SCREEN_UV.x) / dFdx(UV.x), dFdy(SCREEN_UV.y) / dFdy(UV.y));
	vec2 px = floor(view_origin + UV * view_size) + 0.5;
	vec2 cell = floor((px + vec2(0.0, SPILL)) / CELL);
	vec4 water = texture(water_map, (cell - mirror_origin + 0.5) * CELL / map_pixels);
	COLOR = vec4(0.0);
	vec3 seen = to_display(texture(screen, SCREEN_UV).rgb);
	// Neither the land nor inland water (its code's tone).
	bool sea = water.r > 0.5 && int(round(water.a * 255.0)) < 16;
	bool piled = false;
	if (sea && looks_like_water(seen)) {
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
				if (!looks_like_water(image)) {
					piled = true;
					COLOR = vec4(to_canvas(mix(seen, image * vec3(0.62, 0.86, 1.0), PILE_STRENGTH * (1.0 - under / PILE_REACH))), 1.0);
				}
			}
		}
	}
	if (sea && !piled) {
		for (int i = 0; i < afloat_count; i++) {
			float under = px.y - afloat[i].y;
			if (under <= 0.0 || under > afloat[i].w || px.x < afloat[i].x || px.x > afloat[i].z || !looks_like_sea(seen)) {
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
	}
}
