// Tones whole regions of the Puny ground from a per-cell mask (PunyTerrain
// .tint_map: a region's hue, and in its alpha what kind of toning the cell
// asks for). Each pixel takes the tone of one cell, read where a slow noise
// bends the edges off the grid (PIX-247: a region ended in straight lines
// and right angles, cell by cell) and a pixel's Bayer step jitters it, so
// an edge is a wandering line dithered over its last few pixels and every
// pixel inside a region is wholly toned (PIX-305: a coverage faded over a
// cell and a half and dithered in 2px blocks left bands across the ash
// wherever a road thinned it). Water keeps its own colours, so the mire and
// the ash stop at the shore. On the ground layer (`ground_life`) the open
// ground has its patches, drifts, murk and puddles, and the Ash its char,
// pale ash, cracks and cinders (open_ground.gdshaderinc); and a country
// road's ends and turns their own shape, not its cells' (PIX-404,
// road_shape.gdshaderinc), as Saltmere's sand has where it meets the grass
// (PIX-551, sand_shape.gdshaderinc).
//
// Under the ridges' woods (`canopy`) the crown layer is the dark between
// their trunks, or the Ash's own ground in their shade where the fire went
// through them (Woods.fire_image); what grows has a shader of its own
// (tree.gdshader). On the
// ground (`water_life`) the water swells with light, glints here and there,
// and foam laps where PunyTerrain.water_map's water meets the land; inland
// (PIX-306, inland_water.gdshaderinc) rivers, ponds and pools are drawn
// again with depth, banks bent off the grid and each region's own water.
//
// One plane (One Reach, PIX-269, step 5): a map drawn beside the hero's
// reads its masks from its own corner (`map_origin`, where its cell (0, 0)
// lies in the plane), and everything that wanders - a region's edge, the
// water's swell and glints, the foam's lapping - runs on the plane's own
// pixels (the world's plus `plane_origin`, the hero's map's place), so it
// runs on unbroken across the line and doesn't jump when the hero's map
// changes there. Beside another map the masks are laid out a few cells past
// this map's edges with the other's (`mask_origin`, the map pixel at their
// first texel), so a region's tone and the shore's foam cross the line too.
//
// The ice in the open air (PIX-398: the Frostgate's lake) is the ice cave's
// (frozen.gdshaderinc), drawn over the ground layer (`ice_life`) from a mask
// of the map's own (`ice_plan`, `ice_pixels`, read from `map_origin` alone:
// no map beside it has ice), its shore rounded and bent off the grid, the
// snow under it a ghost and its frost over the snow by the shore.
//
// Light relief (PIX-528, PIX-529, relief.gdshaderinc): the lamps and the
// lantern shape the decor and the trees (domed) and the Frostgate's paving
// (carved), as `relief_form` says; the open ground stays plain.
//
// Five shaders are made of it, each naming what it never draws (`#define
// sea_life false`): region_tint, canopy, planks, ground (the land) and
// ground_waters (the rivers and the sea, laid over it). All in one, Windows'
// browsers took a minute to build it, the page frozen; what they take grows as
// the cube of its length.

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"
uniform sampler2D tint_map : filter_linear, repeat_disable;
uniform vec2 map_pixels;
uniform vec2 map_origin = vec2(0.0);
uniform vec2 mask_origin = vec2(0.0);
uniform float strength = 0.85;
#ifndef canopy
uniform bool canopy = false;
#endif
const vec3 CANOPY_DARK = vec3(0.122, 0.227, 0.173);
const vec3 CANOPY_SNOW = vec3(0.373, 0.431, 0.639);
const vec3 CANOPY_CHAR = vec3(0.52, 0.47, 0.52);
#ifndef water_life
uniform bool water_life = false;
#endif
// Whether the waters lie over this in a layer of their own (ground_waters),
// which draws nothing (`waters_alone`) but them.
#ifndef waters_over
uniform bool waters_over = false;
#endif
#ifndef waters_alone
const bool waters_alone = false;
#endif
#ifndef ground_life
uniform bool ground_life = false;
#endif
// The year over the land (Seasons.look: spring, summer, autumn, winter), on
// the maps that follow it.
global uniform vec4 season;
#ifndef year_life
uniform bool year_life = false;
#endif
// A beach's salt keeps it bare of snow but where that lies deeper than this.
const float SAND_BARE = 0.2;
uniform sampler2D water_map : filter_linear, repeat_disable;
// Bridges' planks (PIX-306): what shows between them takes the water's own
// look under them.
#ifndef planks
uniform bool planks = false;
#endif
// The town as it stood giving way to the town as it stands (PIX-264): as
// this goes 0 to 1 its 2px blocks drop out in the Bayer order, the same
// pixels in every layer drawn with it, so it goes as one picture.
uniform float dissolve = 0.0;
#ifndef ice_life
uniform bool ice_life = false;
#endif
uniform vec2 ice_pixels = vec2(1.0);
// The map's other plans on one sheet (GroundPlans: a browser reads eight
// pictures here and no more), each its first texel and its size.
uniform sampler2D plans : filter_linear, repeat_disable;
uniform vec4 meadow_plan;
uniform vec4 rock_plan;
uniform vec4 bed_plan;
uniform vec4 ice_plan;
uniform vec4 paved_plan;
uniform vec4 floor_plan;
uniform vec4 burnt_plan;
uniform vec4 mine_plan;

// The plan `at` at `uv` of its own size, as texture() would read it alone.
vec4 plan_read(vec4 at, vec2 uv) {
	return texture(plans, (at.xy + clamp(uv, vec2(0.0), vec2(1.0)) * at.zw) / vec2(textureSize(plans, 0)));
}

// Light relief's form (Relief.PLAIN, CARVED, DOMED: the ground plain) and
// whether this draws a tile layer.
#ifndef relief_form
uniform int relief_form = 0;
#endif
uniform bool relief_tiles = true;
// The open air's ice a colder blue than the cave's, to read on the snow.
const vec3 OPEN_ICE = vec3(0.9, 0.95, 0.98);

// Where the pixel lies in the plane (see above).
varying vec2 world_pos;

const float BAYER[16] = float[16](
	0.0, 8.0, 2.0, 10.0,
	12.0, 4.0, 14.0, 6.0,
	3.0, 11.0, 1.0, 9.0,
	15.0, 7.0, 13.0, 5.0
);
// Foam under the moon (sun.w, LightRig): a cool lift.
global uniform vec4 sun;
const vec3 MOON_FOAM = vec3(0.7, 0.82, 1.0);
const float FOAM_MOON = 0.3;
vec3 moonlit(vec3 foam) {
	return foam * (1.0 + MOON_FOAM * FOAM_MOON * clamp(sun.w, 0.0, 1.0));
}
// The marsh gives the night's blue this much of what other land does, its
// murk still green (moonlit.gdshaderinc).
const float MOONLIT_FEN = 0.5;
// The moon come apart on the water, in a few places of the sea and the rivers
// (one in most squares of MOON_PATH art pixels): a path of level strokes of
// silver, two at the most to a row, long at its middle and few at its ends,
// each lying a while and then another. As the night shows them. None under
// cloud (the sun's w), nor before the night is half fallen.
const vec2 MOON_PATH = vec2(150.0, 84.0);
const vec3 MOON_PALE = vec3(0.77, 0.86, 0.93);
const vec3 MOON_BLUE = vec3(0.44, 0.59, 0.78);
// What shows between the planks, on the decks' picture (things_harbour.py).
const vec3 PLANK_GAP = vec3(0.039, 0.565, 0.627);

// A cell of the ground, in pixels.
const float CELL = 16.0;
// How far a region's edge wanders off the grid and how wide its bends are,
// in cells; and how far it frays, in art pixels from end to end.
const float EDGE_WANDER = 0.4;
const float EDGE_BENDS = 2.6;
const float EDGE_SEAM = 3.0;
// And how far its sides go in and out besides, quicker, in art pixels.
const float EDGE_SIDES = 11.0;
// And its bays, about a cell long: the slow bends alone lay straight for two or
// three cells on end. How much quicker they come, how deep, in art pixels.
const float EDGE_QUICK = 3.1;
const float EDGE_BAYS = 24.0;

// hash and value_noise (the slow bends of a region's edge), and where an
// inland water's bank lies, as the reflections read it too.
#include "res://shaders/water_bank.gdshaderinc"
#include "res://shaders/light_pool.gdshaderinc"
#include "res://shaders/relief.gdshaderinc"

// The plan's water, river and sea: blue-green with little red.
bool is_water(vec3 c) {
	return c.b > 0.5 && c.r < 0.45;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy + plane_origin;
	POOL_VERTEX;
}

// A marsh lying in patches among the grass (the Reach's two, PIX-571;
// `mire_patches`, the ground's layer alone). Toned cell by cell as a
// region's edge is, a patch of forty cells was a flat dark stain with a
// stair for an outline. The mask's mire cells are read as one smooth field
// (the mask's own filter between its cells, four taps round the pixel),
// bent by a slow noise and frayed by a quick one, so the marsh ends on a
// round, wandering shore: damp grass first, the murk further in, and pools
// where it lies deepest (open_ground.gdshaderinc). The grid, and where the
// hero walks, stay.
#ifndef mire_patches
uniform bool mire_patches = false;
#endif
// The mire's hue in the mask and the alpha that marks it (PunyTerrain.TINTS,
// KIND_MIRE).
const vec3 MIRE_TINT = vec3(0.30, 0.42, 0.34);
const float MIRE_ALPHA = 0.75;
// Where the field's edge falls; how far a slow noise and a quick one move
// it (of the field: a cell across a straight edge is about 0.6), how far
// apart their bends are (cells); past FEN_DEEP the damp grass is murk, past
// FEN_POOL a pool may lie.
const float FEN_EDGE = 0.5;
const float FEN_WANDER = 0.2;
const float FEN_BENDS = 1.9;
const float FEN_FRAY = 0.07;
const float FEN_FRAYS = 0.4;
const float FEN_DEEP = 0.8;
const float FEN_POOL = 0.93;
const float FEN_TAP = 0.3;

// How deep in a marsh patch the art pixel at `at` (plane pixels) lies: 0 on
// the grass, FEN_EDGE on its shore, 1 well inside. -1 where the mask holds
// another tone beside it (the mix of two hues can't be told apart): the
// cell's own tone stands there.
float fen_depth(vec2 at) {
	vec2 px = floor(at) + 0.5;
	vec2 read = px - map_origin - mask_origin;
	float field = 0.0;
	for (int i = 0; i < 4; i++) {
		vec2 tap = vec2(float(i % 2), float(i / 2)) * 2.0 - 1.0;
		vec4 mask = texture(tint_map, (read + tap * FEN_TAP * CELL) / map_pixels);
		if (mask.a > 0.1 && distance(mask.rgb / mask.a, MIRE_TINT / MIRE_ALPHA) > 0.08) {
			return -1.0;
		}
		field += min(mask.a / MIRE_ALPHA, 1.0) * 0.25;
	}
	if (field <= 0.0 || field >= 1.0) {
		return field;
	}
	vec2 cells = px / CELL;
	field += (value_noise(cells / FEN_BENDS + 41.3) - 0.5) * 2.0 * FEN_WANDER * min(1.0, 4.0 * min(field, 1.0 - field) + 0.3);
	field += (value_noise(cells / FEN_FRAYS + 7.9) - 0.5) * 2.0 * FEN_FRAY;
	return clamp(field, 0.001, 0.999);
}

#include "res://shaders/open_ground.gdshaderinc"
#include "res://shaders/meadow.gdshaderinc"
#include "res://shaders/frozen.gdshaderinc"
#include "res://shaders/road_shape.gdshaderinc"
#include "res://shaders/sand_shape.gdshaderinc"

// Where in the masks (their pixels) the tone over the art pixel `px` is read:
// where the land's broad swing bends the grid and its fine one frays it, each
// column of blades of the ground below standing up over the one above
// (meadow.gdshaderinc's sheets). The bank's land follows it (bank_land).
vec2 tone_bent(vec2 px, vec3 broad, vec4 fine) {
	vec2 bend = (vec2(broad.b, broad.r) - 0.5) * 2.0 * EDGE_WANDER * CELL + (land_broad(px * EDGE_QUICK + 17.0).gb - 0.5) * EDGE_BAYS;
	// The masks are the map's own, from its corner in the plane.
	return px + 0.5 + bend + vec2((broad.g - 0.5) * EDGE_SIDES + (fine.b - 0.5) * EDGE_SEAM, fine.a) - map_origin - mask_origin;
}

vec2 tone_read(vec2 at) {
	vec2 px = floor(at);
	return tone_bent(px, land_broad(px), land_fine(px));
}

// The snow frays into the ground beside it (PIX-664), as the lamps' healed
// earth does on the Reach: where the cell read and one a quick noise away
// (SNOW_FRAY cells at most, its bends SNOW_FRAYS apart) are one under snow
// and one not, the pixel takes the other's. Its
// edge comes off a cell's steps and wanders in and out of them: a step of
// the snow's walk (PunyTerrain.snow_mask) a cell long stood as a straight
// side, snow and ash meeting in squares under the Frostgate. Not along a
// road (the pass's stone, the mountain road's trodden way: PunyTerrain
// .REGION_PATHS), whose bank keeps its own clean line. Only on a
// map whose masks hold snow (`snow_edge`, PunyTerrain.holds_snow, PIX-681:
// its two tint reads and two noises a pixel cost the town and the City too).
// Snow is the snow's tone itself (PunyTerrain.TINTS), as a road's is: by its
// brightness alone it held only while snow was the one bright tone.
uniform bool snow_edge = false;
const float SNOW_FRAY = 0.45;
const float SNOW_FRAYS = 0.7;
const vec3 SNOW_TINT = vec3(0.80, 0.84, 0.90);
const vec3 MOON_SNOW = vec3(1.22, 1.2, 1.02);
// Of its pixels, how many glint at a time, and how often they change.
const float GLINTS = 0.0004;
const float GLINTS_S = 1.6;
const vec3 STONE_TINT = vec3(0.56, 0.56, 0.58);
const vec3 TRODDEN_TINT = vec3(0.62, 0.52, 0.4);
const vec3 HEALED_TINT = vec3(0.50, 0.40, 0.31);

bool snow_tone(vec4 tone) {
	return tone.a > 0.9 && tinted(tone.rgb, SNOW_TINT);
}

// What lies over the land, by its tone: 1 the snow, 2 the earth the lamps have
// healed (Lamps._frayed deals it cell by cell into the ash: squares, unfrayed).
int laid_tone(vec4 tone) {
	return snow_tone(tone) ? 1 : (tone.a > 0.9 && tinted(tone.rgb, HEALED_TINT) ? 2 : 0);
}

bool road_tone(vec4 tone) {
	return tone.a > 0.9 && min(distance(tone.rgb, STONE_TINT), distance(tone.rgb, TRODDEN_TINT)) < 0.03;
}

vec2 snow_frayed(vec2 read, vec2 at) {
	if (!snow_edge) {
		return read;
	}
	vec2 cells = floor(at) / CELL;
	vec2 fray = (vec2(value_noise(cells / SNOW_FRAYS + 23.1), value_noise(cells / SNOW_FRAYS + 5.3)) - 0.5) * 2.0 * SNOW_FRAY * CELL;
	vec4 here = texture(tint_map, (floor(read / CELL) + 0.5) * CELL / map_pixels);
	vec4 there = texture(tint_map, (floor((read + fray) / CELL) + 0.5) * CELL / map_pixels);
	return laid_tone(here) != laid_tone(there) && !road_tone(here) && !road_tone(there) ? read + fray : read;
}

// Whether the cell of the art pixel `px` is the snow's, or a road's through it.
bool snow_lies(vec2 px) {
	vec4 mask = texture(tint_map, (floor((px + 0.5 - map_origin - mask_origin) / CELL) + 0.5) * CELL / map_pixels);
	return mask.a > 0.9 && (tinted(mask.rgb, SNOW_TINT) || tinted(mask.rgb, STONE_TINT));
}

// Whether ash lies beside the road's art pixel `px`, two cells and a half off
// it either way (and a little up and down that side, or a gate's step
// between its rocks, a road's end, stayed red earth): a road of no region's
// own is grey with it there.
bool ash_beside(vec2 px, vec3 broad, vec4 fine) {
	vec2 read = px + 0.5 - map_origin - mask_origin + vec2(broad.b - 0.5, fine.r - 0.5) * 2.0 * CELL;
	for (int i = 0; i < 8; i++) {
		vec2 side = vec2(float(i & 1) * 2.0 - 1.0, float((i >> 1) & 1) - 0.5) * 2.5 * CELL;
		vec4 mask = texture(tint_map, (floor((read + (i < 4 ? side : side.yx)) / CELL) + 0.5) * CELL / map_pixels);
		if (tone_kind(mask.a) == KIND_TONE && tinted(mask.rgb, ASH_TINT)) {
			return true;
		}
	}
	return false;
}

// Where a road's own tone over the art pixel `px` is read, in map pixels: where
// it comes out of the snow or the marsh, up to ROAD_THAW cells along it, so
// that it thaws in tongues (never off the road, whose middle lies `way` from
// there: its worn sides lie past its cells).
const float ROAD_THAW = 2.4;

vec2 road_frayed(vec2 px, vec2 way, vec4 fine) {
	vec2 at = px + 0.5 - map_origin;
	vec2 middle = at + way * ROAD_OUT;
	bool down = road_texel(ivec2(floor(middle / CELL))).g > RUNS_DOWN * 0.5;
	float thaw = (land_broad(px * (down ? vec2(EDGE_QUICK, 1.0) : vec2(1.0, EDGE_QUICK)) + 40.0).g - 0.5) * 2.0 * ROAD_THAW * CELL + fine.a;
	vec2 there = middle + (down ? vec2(0.0, thaw) : vec2(thaw, 0.0));
	return road_texel(ivec2(floor(there / CELL))).r > 0.0 ? there : at;
}

// The tone over the art pixel `px`: the mask's texel (hue, and the kind in
// its alpha) of the one cell it's read from (tone_bent), the snow's edge
// frayed (snow_frayed). Where a country road meets open ground, the road's
// own edge decides which (PIX-404, road_toned).
vec4 region_tone(vec2 px, vec3 broad, vec4 fine, vec2 way, bool on_road) {
	vec2 read = on_road ? road_frayed(px, way, fine) - mask_origin : snow_frayed(tone_bent(px, broad, fine), px);
	vec2 texel = road_toned(floor(read / CELL) + 0.5, read + mask_origin, on_road);
	return texture(tint_map, texel * CELL / map_pixels);
}

// The land's inks (meadow.gdshaderinc's rows) under a tone of the mask: open
// country, or the road through it; `dirt` where the plan has dirt off a road.

int land_of(vec3 hue, int kind, bool on_road, bool dirt) {
	if (kind == KIND_MIRE) {
		return on_road ? LAND_SOIL : LAND_MIRE;
	}
	if (kind == KIND_NONE || (kind == KIND_FRINGE && (on_road || !dirt))) {
		return on_road || dirt ? LAND_EARTH : 0;
	}
	if (tinted(hue, STONE_TINT)) {
		return LAND_RIME;
	}
	if (tinted(hue, SNOW_TINT)) {
		return on_road ? LAND_RIME : LAND_SNOW;
	}
	if (tinted(hue, HEALED_TINT)) {
		return LAND_SOIL;
	}
	return on_road ? LAND_CINDER : LAND_ASH;
}

// The village's land as the Night of Ash left it (ScorchedLawns: how hard each
// cell burnt): black by the walls, the Ash's cinders, the black line the fire
// stopped on, singed straw, then dry grass, on lines that wander and stand in
// blades. On a road, `land` its earth, the soot that blew over it, in drifts.
#ifndef burnt_life
uniform bool burnt_life = false;
#endif
const vec4 BURNT = vec4(0.95, 0.6, 0.565, 0.2);
const float BURNT_DRY = 0.07;
const float BURNT_WANDER = 0.55;
const float BURNT_FRAY = 0.08;
// Its blades, all leaning a little west: how far out one stands for each step
// of its height.
const vec2 BURNT_BLADES = vec2(0.9, 1.8);
const float SOOTED = 0.5;

int land_burnt(vec2 px, int land, vec3 broad, vec4 fine) {
	bool road = land == LAND_EARTH;
	vec2 blade = road ? vec2(0.0) : BURNT_BLADES * land_fine(vec2(floor(px.y * 0.5) - px.x, 0.0)).a;
	float burnt = plan_read(burnt_plan, (px + 0.5 + blade - map_origin) / (burnt_plan.zw * CELL)).r;
	if (road) {
		return burnt + (0.62 * broad.r + 0.38 * fine.r - 0.5) * smoothstep(0.0, 0.2, burnt) > SOOTED ? LAND_CINDER : land;
	}
	burnt += ((broad.b - 0.5) * BURNT_WANDER + (fine.b - 0.5) * BURNT_FRAY) * smoothstep(0.0, 0.2, burnt);
	if (burnt > BURNT.x || (burnt > BURNT.z && burnt < BURNT.y)) {
		return LAND_CHAR;
	}
	return burnt > BURNT.y ? LAND_ASH : (burnt > BURNT.w ? LAND_STUBBLE : (burnt > BURNT_DRY ? LAND_DRY : 0));
}

// Blackiron's ground by what was dug, burnt and washed there (AshLand.STAINS: red
// its ore, green its coal, blue the ochre its pool leaves, in a rust ring).
#ifndef mined_life
uniform bool mined_life = false;
#endif
const float STAIN_WANDER = 0.75;
const float STAIN_FRAY = 0.16;
const float STAIN_RING = 0.13;
const float STAIN_SPILT = 0.12;

int land_mined(vec2 px, vec3 broad, vec4 fine) {
	vec3 by = plan_read(mine_plan, (px + 0.5 - map_origin) / (mine_plan.zw * CELL)).rgb;
	by += ((broad.b - 0.5) * STAIN_WANDER + (fine.b - 0.5) * STAIN_FRAY) * smoothstep(vec3(0.0), vec3(0.25), by);
	float most = max(by.r, max(by.g, by.b));
	// Its edge, then what was spilt past it, a crumb here and there.
	if (most < 0.5 && ground_hash(floor(px / vec2(3.0, 2.0)) + 41.0) > (most - 0.5 + STAIN_SPILT) * 0.9) {
		return LAND_MINE;
	}
	if (by.b == most) {
		return most < 0.5 + STAIN_RING ? LAND_ORE : LAND_OCHRE;
	}
	return by.g == most ? LAND_COAL : LAND_ORE;
}

// Earth and straw are gold already: under the morning's gold they came out neon
// orange. They are spared this much of the hour's warmth, as shade is
// (sky_shade.gdshaderinc); less as the light goes, whose long shades, spared
// it too, turned the earth grey.
const float EARTH_SPARED = 0.5;

vec3 earth_lit(vec3 earth) {
	vec3 tone = max(world_tone.rgb, vec3(0.01));
	float light = dot(tone, vec3(0.299, 0.587, 0.114));
	float spared = EARTH_SPARED * smoothstep(1.0, 1.15, tone.r / tone.b) * smoothstep(0.78, 0.97, light);
	return earth * mix(vec3(1.0), light / tone, spared * clamp((earth.r - earth.b) * 3.3, 0.0, 1.0));
}

#include "res://shaders/cliffs.gdshaderinc"
#include "res://shaders/inland_water.gdshaderinc"
#include "res://shaders/sea.gdshaderinc"

// The moon's stroke over the water's pixel `px` (plane pixels): its colour,
// alpha 1; alpha 0 for none. `share`: how much of it the water takes there (1
// for level water; the sea's swell takes it on its shoulders and leaves its
// troughs dark).
vec4 moon_stroke(vec2 px, float share) {
	vec2 path = floor(px / MOON_PATH);
	if (share <= 0.0 || hash(path + 2.3) < 0.3) {
		return vec4(0.0);
	}
	vec2 into = px - path * MOON_PATH;
	float middle = 40.0 + floor(hash(path + 5.1) * 70.0);
	float bulge = sin(PI * into.y / MOON_PATH.y);
	float wide = (2.0 + 12.0 * bulge * bulge) * max(share, 1.0);
	for (int i = 0; i < 2; i++) {
		float turn = floor(world_time * 0.8 + hash(vec2(px.y, 3.1 + float(i))) * 7.0);
		vec2 dice = vec2(px.y + turn * 17.0, float(i) * 5.7 + path.x);
		if (hash(dice) > (0.28 + 0.3 * bulge) * share) {
			continue;
		}
		float long = 2.0 + floor(hash(dice + 1.9) * (2.0 + wide * 0.7));
		float from = floor(middle - long * 0.5 + (hash(dice + 4.3) - 0.5) * wide * 1.4);
		if (into.x >= from && into.x < from + long) {
			return vec4(hash(dice + 8.1) < 0.3 ? MOON_PALE : MOON_BLUE, 1.0);
		}
	}
	return vec4(0.0);
}

// The edge of the woods' floor at `f` in a tile that has the four cells round
// it in its corners (`held`): how many pixels in from it, and how squarely it
// looks at the light, 1 to the north, under 0 to the south.
vec2 wood_edge(vec4 held, vec2 f, vec3 broad, vec4 fine) {
	float inside = mix(mix(held.x, held.y, f.x), mix(held.z, held.w, f.x), f.y) - 0.5;
	inside += (broad.b - 0.5) * 0.36 + (fine.g - 0.5) * 0.4 + (fine.b - 0.5) * 0.2;
	float south = mix(held.z - held.x, held.w - held.y, f.x);
	return vec2(inside * CELL, south + 0.6 * mix(held.y - held.x, held.w - held.z, f.y));
}

void fragment() {
	vec4 base = COLOR;  // already the texel times the modulate
	base.rgb = to_display(base.rgb);
	if (canopy) {
		// Nothing but the dark between the trunks: the trees over it are the
		// woods' (Woods.DEPTHS).
		base.rgb = CANOPY_DARK;
	}
	vec2 art = floor(world_pos);
	vec3 broad = land_broad(art);
	vec4 fine = land_fine(art);
	// Snow and sand stand in no blades over an edge: they lie on it in soft lumps.
	bool snowed_in = snow_edge && snow_lies(art);
	// The year, where it has come (meadow.gdshaderinc). The winter's snow is
	// from here on the land's own tone, as the Frostgate's is.
	float slow = 0.0;
	int year = SUMMER;
	float drift = 0.0;
	if (year_life && season.y < 1.0) {
		slow = year_slow(art, fine);
		year = year_at(slow);
		drift = season.w > 0.0 ? snow_deep(art, fine.b, slow) : 0.0;
	}
	bool white = drift > 0.0;
	snowed_in = snowed_in || white;
	bool soft = snowed_in || (sand_ground && sand_between(art + 0.5 - map_origin).r > 0.0);
	fine.a = soft ? floor(fine.b * 4.5) : fine.a;
	// The woods' floor ends on a line of its own, not on its tiles', under
	// leaves that lie over it, each of them whole.
	vec2 wood = vec2(0.0);
	int leaf = 0;
	if (canopy) {
		vec2 texel = floor(UV / TEXTURE_PIXEL_SIZE);
		vec2 tile = floor(texel / (CELL + 2.0)) * (CELL + 2.0) + 1.5;
		vec2 f = (texel - tile + 1.0) / CELL;
		vec2 far = vec2(CELL - 1.0, 0.0);
		vec4 held = step(0.5, vec4(texture(TEXTURE, tile * TEXTURE_PIXEL_SIZE).a, texture(TEXTURE, (tile + far.xy) * TEXTURE_PIXEL_SIZE).a, texture(TEXTURE, (tile + far.yx) * TEXTURE_PIXEL_SIZE).a, texture(TEXTURE, (tile + far.xx) * TEXTURE_PIXEL_SIZE).a));
		wood = wood_edge(held, f, broad, fine);
		vec2 off;
		leaf = wood_leaf(art, off);
		vec2 rim = wood_edge(held, f - off / CELL, land_broad(art - off), land_fine(art - off));
		if (snowed_in || rim.x < -1.5 || rim.x > 4.5) {
			leaf = 0;
		} else if (leaf > 0 && rim.y > 0.15) {
			leaf += 2;
		}
		base.a = wood.x >= 0.0 || leaf > 0 ? 1.0 : 0.0;
	}
	vec3 level;
	vec3 road = road_edge(art, broad.b, fine, soft, level);
	bool on_road = road.x < 0.0;
	vec4 tint = white && !on_road ? vec4(SNOW_TINT, 1.0) : region_tone(art, broad, fine, road.yz, on_road);
	bool charred = canopy && tone_kind(tint.a) == KIND_TONE && tinted(tint.rgb, ASH_TINT);
	if (charred) {
		base.rgb = PLAN_GRASS;  // drawn as the land is, darkened under its trunks below
		on_road = false;
	}
	ivec2 block = ivec2(floor(world_pos / 2.0)) & ivec2(3);
	float threshold = (BAYER[block.y * 4 + block.x] + 0.5) / 16.0;
	if (threshold < dissolve) {
		discard;
	}
	// Rivers, ponds and pools drawn again with their banks (PIX-306); the
	// bank is toned as the land is, the water keeps its own.
	// The rock that walls the map stands over whatever ground is at its foot;
	// the plateau on it is grass.
	float under_rock = 0.0;
	float off_rock = 7.0;
	int cut = 0;
	int rock = rock_life ? cliff_at(floor(world_pos) + 0.5 - map_origin, floor(world_pos), cut, under_rock, off_rock) : CLIFF_NONE;
	if (rock == CLIFF_TOP) {
		base.rgb = PLAN_GRASS;
	} else if (rock != CLIFF_NONE) {
		base.rgb = cliff_ink(rock, cut, tint.rgb, tone_kind(tint.a) == KIND_TONE, art, broad, year);
	}
	// (Asked for once, for the ground and for the gaps between planks alike:
	// a second call is all its code again in the shader, 0.5 ms a frame.)
	bool gap = planks && distance(base.rgb, PLANK_GAP) < 0.03;
	vec3 shown = base.rgb;
	int over = white ? TONE_SNOWED : (tone_kind(tint.a) == KIND_TONE && !tinted(tint.rgb, SNOW_TINT) ? TONE_BURNT : 0);
	int inland = (water_life || gap) && rock == CLIFF_NONE ? inland_water(world_pos, year, over, shown) : INLAND_NONE;
	base.rgb = shown;
	// (Such a bank is in that land's inks already.)
	bool inked = over != 0 && inland == INLAND_BANK;
	if (waters_over && rock == CLIFF_NONE && land_under(world_pos, base.rgb)) {
		inland = INLAND_LAND;
	}
	if (gap) {
		// Over the land, or the sea, the dark under the planks.
		if (inland == INLAND_NONE || inland == INLAND_LAND) {
			base.rgb = mask_texel(ivec2(floor((world_pos - map_origin - mask_origin) / CELL))).r > 0.5 ? INK_WATER[1] : INK_EARTH[0];
		}
		inland = INLAND_NONE;
	}
	bool drawn_back = inland == INLAND_LAND;
	float lift = 0.0;
	int sea = sea_life && rock == CLIFF_NONE && inland == INLAND_NONE ? sea_at(floor(world_pos) + 0.5 - map_origin, floor(world_pos), off_rock, base.rgb, lift) : SEA_NONE;
	if (waters_alone && sea == SEA_NONE && (inland == INLAND_NONE || inland == INLAND_LAND)) {
		discard;
	}
	// A bank's own turf, earth and stones, the rock's and the beach's: toned
	// as the land is, never drawn over as its grass or its dirt.
	bool turf = inland == INLAND_BANK || rock == CLIFF_ROCK || rock == CLIFF_TURF || sea == SEA_BEACH;
	if (turf) {
		inland = INLAND_BANK;
		// Its grass is the season's.
		for (int i = 0; i < 6 && year != SUMMER; i++) {
			if (distance(base.rgb, INK_GRASS[i]) < 0.005) {
				base.rgb = land_ink(LAND_SPRING - 1 + year, i);
				break;
			}
		}
	}
	if (drawn_back) {
		inland = INLAND_BANK;
	}
	bool water = inland == INLAND_WATER || inland == INLAND_THING || sea == SEA_WATER || (inland == INLAND_NONE && base.b > base.g);
	// Saltmere's sand drawn to its own wandering edge (PIX-551).
	if (sand_ground && !water && !turf) {
		base.rgb = sand_ground_at(base.rgb, art + 0.5 - map_origin, on_road);
	}
	if (ground_life && !water && !turf) {
		bool dry = distance(base.rgb, PLAN_SAND) < 0.03;
		bool blade = distance(base.rgb, INK_GRASS[1]) < 0.005;
		turf = dry || blade || distance(base.rgb, INK_SAND[2]) < 0.005;
		base.rgb = dry ? sand_at(floor(world_pos)) : base.rgb;
		if (white && turf && (blade || drift > SAND_BARE)) {
			base.rgb = land_ink(LAND_SNOW, blade || drift < SAND_BARE + 0.03 ? 3 : 4);
		}
		tint = white && turf ? vec4(0.0) : tint;
	}
	tint = white && sea == SEA_BEACH ? vec4(0.0) : tint;
	// A marsh patch's own shore (PIX-571), not its cells' stair.
	float fen = mire_patches && !white ? fen_depth(world_pos) : -1.0;
	if (fen >= 0.0) {
		float rim = (fine.b - 0.5) * 0.12;
		if (fen > FEN_EDGE + rim) {
			tint = vec4(MIRE_TINT, MIRE_ALPHA);
		} else if (tone_kind(tint.a) == KIND_MIRE) {
			tint = vec4(0.0);
		}
		// Damp grass along the shore, the murk's full tone further in.
		fen = fen > FEN_DEEP + rim * 2.0 ? 1.0 : 0.55;
	}
	int kind = tone_kind(tint.a);
	bool dirt = is_dirt(base.rgb);
	bool puddle = false;
	if (meadow_life && !water && !turf && is_land(base.rgb)) {
		// The land, by our own hand (meadow.gdshaderinc).
		// (Beside a toned land the tone alone says where it ends: by the tile's
		// own dirt it stopped on the cells' line wherever it wandered back.)
		dirt = on_road || (road.x >= ROAD_FAR && kind != KIND_FRINGE && !is_grass(base.rgb));
		int land = land_of(tint.rgb, kind, on_road, dirt);
		if (on_road && land == LAND_EARTH && ash_beside(art, broad, fine)) {
			land = LAND_CINDER;
		} else if (land == LAND_RIME && paved_life && (!snow_edge || (!on_road && paved_at(ivec2(floor((art - map_origin) / CELL))).b != 2))) {
			land = LAND_CINDER;  // a courtyard's dust, no snow on it though some lies not far off (Greyhold)
		} else if (land == LAND_RIME && !on_road) {
			land = LAND_SNOW;  // a yard's: its stones come up through it, no rim of its own
		}
		if (land == LAND_ASH) {
			land = ash_of(art, broad);
		}
		if (mined_life && land == LAND_MINE) {
			land = land_mined(art, broad, fine);
		}
		if (burnt_life && (land == 0 || land == LAND_EARTH)) {
			land = land_burnt(art, land, broad, fine);
		}
		puddle = ground_life && land == LAND_MIRE && puddled(art);
		vec3 laid = vec3(0.0);
		bool stone = false;
		bool set = !puddle && paved_ink(art, broad, fine, slow, laid);
		if (laid.r < 0.0) {
			// Stones under the winter's snow.
			land = LAND_SNOW;
			tint = vec4(SNOW_TINT, 1.0);
			kind = KIND_TONE;
			on_road = false;
			road.x = ROAD_FAR;
		}
		if (puddle) {
			base.rgb = puddle_color(art);
		} else if (set) {
			base.rgb = laid;
			dirt = true;
			stone = paved_life;  // before there is any, the square's floor is earth
		} else if (on_road || (land >= LAND_EARTH && land < LAND_MINE)) {
			base.rgb = road_at(art, land, broad, fine, slow, on_road ? -road.x : ROAD_FAR, road.yz, level, road_life && on_road ? road_wear(art, (vec2(broad.r, broad.b) - 0.5) * 18.0 + (vec2(fine.r, fine.b) - 0.5) * 7.0) : vec3(TROD_HALF, 0.0, 0.0));
			dirt = true;
		} else {
			// Damp grass along a marsh patch's shore, the mire further in.
			bool damp = land == LAND_MIRE && fen >= 0.0 && fen < 1.0;
			base.rgb = land_at(art, damp ? 0 : land, broad - vec3(damp ? 0.25 : 0.0, 0.0, 0.0), fine, road.x, road.yz, year, dirt);
			// The snow's near edge is as thick as it lies, and shades what is by it.
			if (drift != 0.0 && abs(drift) < 0.09 && (snow_deep(art + (white ? 1.0 : -1.0) * vec2(1.0, 2.0), fine.b, slow) > 0.0) != white) {
				base.rgb = white ? land_ink(LAND_SNOW, 3) : base.rgb * SNOW_BY;
			}
		}
		// (No leaf on the ash, whose trees are burnt, nor in the mines' country.)
		if (year == AUTUMN && !puddle && kind != KIND_TONE) {
			int fell = fallen_at(art);
			base.rgb = fell > 7 ? land_ink(LAND_LEAVES, fell - 8) : (fell > 0 ? base.rgb * LEAF_BY : base.rgb);
		}
		if ((dirt || land == LAND_STUBBLE) && !stone && kind != KIND_TONE) {
			base.rgb = earth_lit(base.rgb);
		}
	} else if (!water && !inked && rock == CLIFF_NONE && (kind == KIND_TONE || kind == KIND_MIRE || (kind == KIND_FRINGE && dirt))) {
		float luma = dot(base.rgb, vec3(0.299, 0.587, 0.114));
		base.rgb = mix(base.rgb, luma * tint.rgb * 2.0, kind == KIND_MIRE && fen >= 0.0 ? strength * fen : strength);
	}
	// The ice over the ground; the water in a hole in it left as it is.
	bool iced = false;
	if (ice_life && !water) {
		vec2 px = floor(world_pos) + 0.5;
		// A hole in the ice is cut in it (PIX-467): the ice lies whole up to the
		// hole's rim of shelf ice, which stays bare. Its own shore wandered
		// round the hole's cells, and its blue lip showed as a bar under the
		// hole once the hole's bank was drawn inside them.
		float reach = inland == INLAND_BANK ? float(drawn_back) : plan_read(ice_plan, (ice_shore_at(px) - map_origin) / ice_pixels).r;
		vec4 ice = ice_over(base.rgb, px, reach, OPEN_ICE);
		if (ice.a > 0.0) {
			base.rgb = deep_ice(ice.rgb, px, reach);
			iced = true;
		}
	}
	base.rgb *= mix(vec3(1.0), vec3(0.72, 0.72, 0.82), under_rock);
	if (rock == CLIFF_ROCK) {
		base.rgb *= mix(vec3(1.0), CLIFF_NIGHT, world_tone.w);
	}
	// Light relief (PIX-528, PIX-529), of the art as it is drawn here, in its
	// form: none on the water, a puddle, the ice or a bank.
	if (relief > 0.0 && relief_form != RELIEF_PLAIN && !water && !puddle && !iced && inland == INLAND_NONE) {
		NORMAL_MAP = RELIEF_SHAPE(relief_form, relief_tiles);
	} else {
		NORMAL_MAP = RELIEF_FLAT;
	}
	if (charred) {
		base.rgb *= CANOPY_CHAR;
	} else if (canopy) {
		bool white = kind == KIND_TONE && tinted(tint.rgb, SNOW_TINT);
		base.rgb = white ? CANOPY_SNOW : CANOPY_DARK;
		base.rgb = meadow_life ? wood_floor(art, broad, fine, wood, leaf, white) : base.rgb;
	}
	vec3 own = base.rgb;
	if (world_tone.w > 0.0 && kind != KIND_TONE) {
		base.rgb = moonlit_land(base.rgb, (dirt || turf ? MOONLIT_DIRT : MOONLIT_SHARE) * (kind == KIND_MIRE && !on_road ? MOONLIT_FEN : 1.0) * world_tone.w);
	}
	float moon = smoothstep(0.5, 1.0, sun.w);
	// Snow gives the moon back, and here and there a crystal catches a light.
	if (kind == KIND_TONE && tinted(tint.rgb, SNOW_TINT) && !iced && rock == CLIFF_NONE) {
		base.rgb *= mix(vec3(1.0), MOON_SNOW, sun.w);
		float slot = floor(world_time * GLINTS_S + ground_hash(art) * 9.0);
		if (ground_hash(art + slot * 3.1) < GLINTS) {
			base.rgb = vec3(1.0) / max(world_tone.rgb, vec3(0.35));
		}
	}
	// What still glows in the ash takes nothing of the night.
	if (kind == KIND_TONE && !on_road && own.r > own.b * 2.4 && tinted(tint.rgb, ASH_TINT)) {
		base.rgb /= clamp(world_tone.rgb, vec3(0.3), vec3(1.0));
	}
	// (Never over its foam, its lip or its reeds.)
	bool open_water = !iced && (inland == INLAND_WATER || sea == SEA_WATER);
	if (open_water && moon > 0.0) {
		vec4 silver = moon_stroke(floor(world_pos), sea == SEA_WATER ? 0.55 + (lift > 0.0 ? 1.45 : lift) : 1.0);
		base.rgb = mix(base.rgb, silver.rgb / max(world_tone.rgb, vec3(0.05)), silver.a * moon);
	}
	POOL_FRAGMENT(own, base.rgb * world_tone.rgb);
	if (open_water) {
		// A lamp comes apart on it in level strokes (light_pool.gdshaderinc).
		flat_here = 2.0 + 0.2 * lift;
	}
	COLOR = vec4(to_canvas(base.rgb), base.a);
}
