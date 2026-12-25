shader_type canvas_item;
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
// And what moves in the open air (PIX-223): `sway` leans the top of each quad
// it draws (a tree, a wheat sheaf, a flower) while its foot stays put - one
// sprite as one (`sway_alone`, its own beat) or a layer's tiles together;
// `canopy` sways a whole forest's crowns as one sheet, in pixels. On the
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
// of the map's own (`ice_map`, `ice_pixels`, read from `map_origin` alone:
// no map beside it has ice), its shore rounded and bent off the grid, the
// snow under it a ghost and its frost over the snow by the shore.
//
// Light relief (PIX-528, PIX-529, relief.gdshaderinc): the lamps and the
// lantern shape the decor and the trees (domed) and the Frostgate's paving
// (carved), as `relief_form` says; the open ground stays plain.

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/see_through.gdshaderinc"
uniform sampler2D tint_map : filter_linear, repeat_disable;
uniform vec2 map_pixels;
uniform vec2 map_origin = vec2(0.0);
uniform vec2 mask_origin = vec2(0.0);
uniform float strength = 0.85;
uniform float sway = 0.0;
uniform bool sway_alone = false;
uniform float canopy = 0.0;
uniform bool water_life = false;
uniform bool ground_life = false;
// The cliffs standing in the ash (the rim layer) scorched on their tops as
// the ground's are, and nothing else of the ground's life (PIX-308).
uniform bool scorch_life = false;
uniform sampler2D water_map : filter_linear, repeat_disable;
// Bridges' planks (PIX-306): Shade drew his river showing between them,
// which takes the water's own look under them.
uniform bool planks = false;
// The town as it stood giving way to the town as it stands (PIX-264): as
// this goes 0 to 1 its 2px blocks drop out in the Bayer order, the same
// pixels in every layer drawn with it, so it goes as one picture.
uniform float dissolve = 0.0;
uniform bool ice_life = false;
uniform sampler2D ice_map : filter_linear, repeat_disable;
uniform vec2 ice_pixels = vec2(1.0);
// Light relief's form (Relief.PLAIN, CARVED, DOMED: the ground plain) and
// whether this draws a tile layer.
uniform int relief_form = 0;
uniform bool relief_tiles = true;
// The open air's ice a colder blue than the cave's, to read on the snow.
const vec3 OPEN_ICE = vec3(0.82, 0.88, 0.95);

// Where the pixel lies in the plane (see above).
varying vec2 world_pos;
// A sprite standing alone (a tree): the y it is sorted on (its foot), in
// the canvas, so it turns see-through round the hero while it stands over
// them (PIX-430, see_through.gdshaderinc).
varying float sorted_on;

const float BAYER[16] = float[16](
	0.0, 8.0, 2.0, 10.0,
	12.0, 4.0, 14.0, 6.0,
	3.0, 11.0, 1.0, 9.0,
	15.0, 7.0, 13.0, 5.0
);
// Shade's sea foam (his sand shore's ring, overworld tiles 282-286,
// 309-313, 336-338), its shade and his shallows' light; his white water
// (his falls, 598-601) where the sea breaks. Whole pixels, never mixed in.
const vec3 SEA_FOAM = vec3(0.624, 0.918, 0.867);
const vec3 SEA_FOAM_SHADE = vec3(0.494, 0.875, 0.808);
const vec3 SEA_LACE = vec3(0.369, 0.82, 0.714);
const vec3 WHITE_WATER = vec3(0.616, 1.0, 0.996);
// The water map reads 0.5 on its cells' edge, a sixteenth more or less a
// pixel either way; Shade's water spills about 4 pixels past his cells
// (WATERLINE). The shallows reach SHALLOWS.
const float SHALLOWS = 0.45;
const float WATERLINE = 0.25;
// A rock's foot (the mask's blue from STEEP up: PunyTerrain.ROCK_SURF) is
// steep: Shade's water begins at the cell's edge (0.5), and a wave runs in
// half as far before it slaps the rock. His cliff's face hangs ROCK_FOOT px
// down over the water at its foot, so there the wash reads its shore from
// that far up: read where it lies, the first water seen under a rock was
// already past the red's gradient, and nothing ever broke on it.
const float STEEP = 0.85;
const float ROCK_FOOT = 6.0;
// The wash (PIX-532): once a swell (SWELL_SPEED, the light's beat) a wave
// rolls in from WASH_FROM pixels out to the waterline over RUN_IN of it,
// its spent foam WASH_BODY behind, then draws back BACKWASH as a lace;
// each stretch of shore SWELL_LATE sooner or later over SWELL_BENDS
// pixels, so it reaches a beach bent and broken, never ruled (at 80 and
// 1.5 a whole cove came in at once, an even band along Shade's ring). Its
// crest breaks white over its last BREAK_RUN px and as much more of its run
// as the sea breaks there (the mask's blue), and as it turns heaps white
// over as much of the shore as it broke on (a point's reaching past the
// lighthouse's foot, 4 px out), BREAK_HEAP at the most and never all of it
// (HEAP_THICK): a storm's ran into the red's plateau, a white slab with a
// ruled edge. Each wave its own crest: wavering CREST_WAVER either way over
// CREST_BENDS pixels and broken off in gaps CREST_GAPS across, about
// CREST_GAP of it, so a rock's straight foot never draws a ruled line (a
// pixel's waver over 5 drew one band under the headland); and its spent
// foam its own grain, a hash a pixel (a Bayer step drew a ruled row of dots
// under it). A storm whitens every shore (STORM_SURF a wind above 1).
const float SWELL_SPEED = 1.1;
const float SWELL_LATE = 2.0;
const float SWELL_BENDS = 56.0;
const float BREAK_RUN = 1.0;
const float BREAK_HEAP = 6.0;
const float HEAP_THICK = 0.85;
const float WASH_FROM = 7.0;
const float WASH_BODY = 3.0;
const float RUN_IN = 0.3;
const float BACKWASH = 4.0;
const float STORM_SURF = 0.5;
const float CREST_WAVER = 1.5;
const float CREST_BENDS = 4.0;
const float CREST_GAPS = 6.0;
const float CREST_GAP = 0.4;
// A pier's posts: one each POST_EVERY pixels under each side, a half-gap
// from the cell's ends so no ring is cut there. A post froths only near its
// swell's top (past POST_PEAK), and on each swell only some do (POST_QUIET
// of them stay still): a broken arc POST_RING round, POST_LIFT more with
// the wind at the top. All of them at once read as a ruled row of beads.
const float POST_EVERY = 8.0;
const float POST_PEAK = 0.6;
const float POST_QUIET = 0.5;
const float POST_RING = 2.0;
const float POST_LIFT = 1.5;
// The lighthouse's beam (PIX-521, Beacon): its lantern in the canvas (xy),
// the angle it points (z) and its reach (w: 0, none). Where it passes the
// sea's glints answer: BEACON_GLINTS times as many catch the light, warm.
global uniform vec4 beacon;
const float BEACON_HALF = 0.21;
const float BEACON_GLINTS = 14.0;
const vec3 BEACON_GLINT = vec3(1.0, 0.95, 0.78);
// How squarely the beam falls on canvas pixel `at`, 0 (off it) to 1.
float beacon_on(vec2 at) {
	if (beacon.w <= 0.0) {
		return 0.0;
	}
	vec2 to = at - beacon.xy;
	float far = length(to) / beacon.w;
	if (far >= 1.0) {
		return 0.0;
	}
	float off = abs(mod(atan(to.y, to.x) - beacon.z + PI, TAU) - PI);
	return (1.0 - smoothstep(0.0, BEACON_HALF, off)) * (1.0 - far);
}

// Foam under the moon (sun.w, LightRig): a cool lift, as the roofs' (roof_light).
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
// Shade's river between his planks.
const vec3 PLANK_GAP = vec3(0.039, 0.565, 0.627);

// A cell of the ground, in pixels.
const float CELL = 16.0;
// How far a region's edge wanders off the grid and how wide its bends are,
// in cells; and how many art pixels either side of it the dither reaches.
const float EDGE_WANDER = 0.4;
const float EDGE_BENDS = 2.6;
const float EDGE_SEAM = 1.5;

// hash and value_noise (the slow bends of a region's edge), and where an
// inland water's bank lies, as the reflections read it too.
#include "res://shaders/water_bank.gdshaderinc"
#include "res://shaders/light_pool.gdshaderinc"
#include "res://shaders/relief.gdshaderinc"

// Shade's water, river and sea: blue-green with little red.
bool is_water(vec3 c) {
	return c.b > 0.5 && c.r < 0.45;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy + plane_origin;
	sorted_on = MODEL_MATRIX[3].y;
	POOL_VERTEX;
	float lean = canopy * wind_lean(world_pos - plane_origin, 0.0);
	if (sway > 0.0 && top_corner(VERTEX_ID)) {
		if (sway_alone) {
			vec2 foot = MODEL_MATRIX[3].xy;
			lean += sway * wind_lean(foot, hash(foot + plane_origin) * 6.2832);
		} else {
			lean += sway * wind_lean(world_pos - plane_origin, 0.0);
		}
	}
	VERTEX.x += lean;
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
uniform bool mire_patches = false;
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

// Where in the masks (their pixels) the tone over the art pixel at `at` is
// read: where a slow noise bends the grid and the pixel's Bayer step jitters
// it by up to EDGE_SEAM pixels. The bank's land follows it (bank_land).
vec2 tone_read(vec2 at) {
	vec2 px = floor(at);
	vec2 cells = px / CELL;
	vec2 bend = vec2(value_noise(cells / EDGE_BENDS), value_noise(cells / EDGE_BENDS + 17.3)) - 0.5;
	vec2 jitter = vec2(art_dither(px), art_dither(px.yx + vec2(1.0, 2.0))) - 0.5;
	// The masks are the map's own, from its corner in the plane.
	return px + 0.5 + bend * 2.0 * EDGE_WANDER * CELL + jitter * 2.0 * EDGE_SEAM - map_origin - mask_origin;
}

// The snow frays into the ground beside it (PIX-664): where the cell read and
// one a quick noise away (SNOW_FRAY cells at most, its bends SNOW_FRAYS
// apart) are one under snow and one not, the pixel takes the other's. Its
// edge comes off a cell's steps and wanders in and out of them: a step of
// the snow's walk (PunyTerrain.snow_mask) a cell long stood as a straight
// side, snow and ash meeting in squares under the Frostgate. Not along a
// road (the pass's stone, the mountain road's trodden way: PunyTerrain
// .REGION_PATHS), whose bank keeps its own clean line (snow_road). Only on a
// map whose masks hold snow (`snow_edge`, PunyTerrain.holds_snow, PIX-681:
// its two tint reads and two noises a pixel cost the town and the City too).
// Snow is the snow's tone itself (PunyTerrain.TINTS), as a road's is: by its
// brightness alone it held only while snow was the one bright tone.
uniform bool snow_edge = false;
const float SNOW_FRAY = 0.45;
const float SNOW_FRAYS = 0.7;
const vec3 SNOW_TINT = vec3(0.80, 0.84, 0.90);
const vec3 STONE_TINT = vec3(0.56, 0.56, 0.58);
const vec3 TRODDEN_TINT = vec3(0.62, 0.52, 0.4);

bool snow_tone(vec4 tone) {
	return tone.a > 0.9 && tinted(tone.rgb, SNOW_TINT);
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
	return snow_tone(here) != snow_tone(there) && !road_tone(here) && !road_tone(there) ? read + fray : read;
}

// The tone over the art pixel at `at`: the mask's texel (hue, and the kind
// in its alpha) of the one cell it's read from, where a slow noise bends the
// grid and the pixel's Bayer step jitters it by up to EDGE_SEAM pixels, the
// snow's edge frayed (snow_frayed). Where a country road meets open ground,
// the road's own shape decides which (PIX-404, road_toned).
vec4 region_tone(vec2 at) {
	vec2 read = snow_frayed(tone_read(at), at);
	vec2 texel = road_toned(floor(read / CELL) + 0.5, read + mask_origin);
	return texture(tint_map, texel * CELL / map_pixels);
}

// A paved road under the snow (PIX-521, `snow_road`: the Frostgate's
// cobbles): Shade's dirt shows past the stones' cells and whitens to a bank
// of snow along them, but two dithers crossed it, a checker of noise along
// both sides of the path: his dirt's own into his grass at its far edge,
// and by the stones the tone's seam, the road's tone and the snow's read
// through the Bayer jitter (tone_read). The bank is drawn again to the
// road's own field (road_shape.gdshaderinc): snow up to the dirt's edge, in
// its own cell's tone whole, and along the edge small tufts,
// SNOW_TUFT_WIDE pixels each and up to SNOW_TUFT_DEEP out, as the Medieval
// Age's snow patches end; past them the open snow.
uniform bool snow_road = false;
const float SNOW_TUFT_WIDE = 3.0;
const float SNOW_TUFT_DEEP = 2.0;

// How far past the bank's edge the art pixel at map pixel `p` lies, in
// pixels (under 0: on the bank), the edge tufted.
float snow_bank(vec2 p) {
	vec3 field = road_field(p);
	float out_px = (ROAD_GROUND_EDGE - field.x) / max(length(field.yz), 0.002);
	// A tuft runs along the edge: across the field's slope.
	float along = abs(field.y) > abs(field.z) ? p.y : p.x;
	float tuft = floor(hash(vec2(floor((along + dot(map_origin, vec2(1.0))) / SNOW_TUFT_WIDE), 5.21)) * (SNOW_TUFT_DEEP + 1.0));
	return out_px - tuft + 0.5;
}

#include "res://shaders/inland_water.gdshaderinc"
#include "res://shaders/cliffs.gdshaderinc"

// The swell's beat at `px` (plane pixels): one wash a TAU, each stretch of
// shore a little sooner or later than the next.
float wash_beat(vec2 px) {
	return world_time * SWELL_SPEED + (value_noise(px / SWELL_BENDS + 9.1) - 0.5) * 2.0 * SWELL_LATE;
}

// The wash's foam over the sea's pixel `px` (plane pixels), `red` and
// `surf` the water map's red and how hard the sea breaks there: Shade's
// colour, alpha 1, or alpha 0. The wind sets how far it runs: none with
// Reduce motion.
vec4 sea_foam(vec2 px, float red, float surf) {
	float steep = smoothstep(STEEP, 1.0, surf);
	float d = (red - mix(WATERLINE, 0.5, steep)) * CELL;
	float wind = clamp(world_wind, 0.0, 2.0);
	float run = min(wind, 1.0);
	float white = clamp(surf + (wind - 1.0) * STORM_SURF, 0.0, 1.0);
	float beat = wash_beat(px) / TAU;
	float c = fract(beat);
	float wave = floor(beat);
	float grain = hash(px + vec2(wave * 3.7, 1.3));
	float broken = value_noise(px / 3.0 + vec2(world_time * 0.6, 0.0));
	float churn = hash(px + floor(world_time * 3.0));
	float from = WASH_FROM * (1.0 - 0.5 * steep);
	float breaks = BREAK_RUN + from * white;
	if (c < RUN_IN) {
		float k = c / RUN_IN;
		float front = from * run * (1.0 - k) * (1.0 - k);
		float waver = (value_noise(px / CREST_BENDS + 3.3 + wave * 1.9) - 0.5) * 2.0 * CREST_WAVER;
		bool gap = value_noise(px / CREST_GAPS + 7.7 + wave * 2.3) < CREST_GAP;
		if (!gap && abs(d - front - waver) < 0.5 + white && broken > 0.4 - white * 0.1) {
			return vec4(front < breaks && churn < white * 0.9 ? WHITE_WATER : SEA_FOAM, 1.0);
		}
		// Its spent foam behind, in patches (a plain dither drew a cove's
		// whole ring in an even checkered band).
		float trail = d - front;
		if (trail > 0.0 && trail < WASH_BODY * run && broken > 0.35 && grain < (1.0 - trail / WASH_BODY) * 0.75) {
			return vec4(SEA_FOAM_SHADE, 1.0);
		}
	} else {
		float k = (c - RUN_IN) / (1.0 - RUN_IN);
		// White water heaped where it broke, its edge ragged, settling.
		if (k < 0.25 && d < min(breaks, BREAK_HEAP) * (1.0 + 0.4 * broken) && churn < min(white * 1.2, HEAP_THICK) * (1.0 - k * 4.0)) {
			return vec4(WHITE_WATER, 1.0);
		}
		float back = BACKWASH * (1.0 - 0.5 * steep) * run * k;
		if (d >= 0.0 && abs(d - back) < 1.0 && broken > 0.4 && grain < (1.0 - k) * 0.6) {
			// Spent foam first, then lace as it thins: his shallows' light
			// alone hardly shows on them.
			return vec4(k < 0.5 ? SEA_FOAM_SHADE : SEA_LACE, 1.0);
		}
	}
	return vec4(0.0);
}

// The sea round a pier's posts (PIX-532): now and then, near the top of its
// own swell, a post froths, a broken arc on the water's side, white at its
// height; a different few on each swell, most of them still.
vec4 pier_posts(vec2 px, vec2 local_px) {
	ivec2 cell = ivec2(floor(local_px / CELL));
	vec2 into = local_px - vec2(cell) * CELL;
	for (int side = 0; side < 4; side++) {
		ivec2 toward = side == 0 ? ivec2(-1, 0) : (side == 1 ? ivec2(1, 0) : (side == 2 ? ivec2(0, -1) : ivec2(0, 1)));
		if (!span_at(cell + toward)) {
			continue;
		}
		float edge = toward.x < 0 ? into.x : (toward.x > 0 ? CELL - into.x : (toward.y < 0 ? into.y : CELL - into.y));
		float along = toward.x != 0 ? into.y : into.x;
		float off = mod(along, POST_EVERY) - POST_EVERY * 0.5;
		float post = floor(along / POST_EVERY) + dot(vec2(cell), vec2(7.1, 3.3)) + float(side) * 1.7;
		float phase = wash_beat(px) + hash(vec2(post, 4.2)) * TAU;
		// Which swell this is turns over while the post is still (sin 0,
		// under POST_PEAK), never while it froths.
		if (hash(vec2(post, floor(phase / TAU))) < POST_QUIET) {
			continue;
		}
		float rise = (sin(phase) - POST_PEAK) / (1.0 - POST_PEAK);
		float reach = POST_RING + POST_LIFT * clamp(world_wind, 0.0, 1.0) * rise;
		if (rise > 0.0 && abs(length(vec2(off, edge)) - reach) < 0.5 && hash(floor(px) + floor(phase * 2.0)) > 0.35) {
			return vec4(rise > 0.6 ? WHITE_WATER : SEA_FOAM, 1.0);
		}
	}
	return vec4(0.0);
}

// The moon's stroke over the water's pixel `px` (plane pixels): its colour,
// alpha 1; alpha 0 for none.
vec4 moon_stroke(vec2 px) {
	vec2 path = floor(px / MOON_PATH);
	if (hash(path + 2.3) < 0.3) {
		return vec4(0.0);
	}
	vec2 into = px - path * MOON_PATH;
	float middle = 40.0 + floor(hash(path + 5.1) * 70.0);
	float bulge = sin(PI * into.y / MOON_PATH.y);
	float wide = 2.0 + 12.0 * bulge * bulge;
	for (int i = 0; i < 2; i++) {
		float turn = floor(world_time * 0.8 + hash(vec2(px.y, 3.1 + float(i))) * 7.0);
		vec2 dice = vec2(px.y + turn * 17.0, float(i) * 5.7 + path.x);
		if (hash(dice) > 0.28 + 0.3 * bulge) {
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

void fragment() {
	vec4 base = COLOR;  // already the texel times the modulate
	base.rgb = to_display(base.rgb);
	vec4 tint = region_tone(world_pos);
	ivec2 block = ivec2(floor(world_pos / 2.0)) & ivec2(3);
	float threshold = (BAYER[block.y * 4 + block.x] + 0.5) / 16.0;
	if (threshold < dissolve) {
		discard;
	}
	// Rivers, ponds and pools drawn again with their banks (PIX-306); the
	// bank is toned as the land is, the water keeps its own.
	// The rock that walls the map stands over whatever ground is at its foot;
	// the plateau on it, and what of Shade's rock is left bare, are his grass.
	float under_rock = 0.0;
	int rock = rock_life ? cliff_at(floor(world_pos) + 0.5 - map_origin, floor(world_pos), base.rgb, under_rock) : CLIFF_NONE;
	bool plain = rock == CLIFF_TOP || (rock_life && rock == CLIFF_NONE && rock_tile(UV / TEXTURE_PIXEL_SIZE));
	if (plain) {
		base.rgb = CLIFF_GRASS;
	}
	int inland = water_life && rock == CLIFF_NONE ? inland_water(world_pos, base.rgb, TEXTURE_PIXEL_SIZE) : INLAND_NONE;
	bool drawn_back = inland == INLAND_LAND;
	// A bank's own turf, earth and stones, and the rock's: toned as the land
	// is, never drawn over as its grass or its dirt.
	bool turf = inland == INLAND_BANK || rock == CLIFF_ROCK || rock == CLIFF_CREST;
	if (turf) {
		inland = INLAND_BANK;
	}
	if (drawn_back) {
		base.rgb = to_display(texture(TEXTURE, base.xy * TEXTURE_PIXEL_SIZE).rgb);
		inland = INLAND_BANK;
	}
	if (planks && distance(base.rgb, PLANK_GAP) < 0.03) {
		vec3 under = base.rgb;
		int below = inland_water(world_pos, under, TEXTURE_PIXEL_SIZE);
		if (below == INLAND_WATER || below == INLAND_THING) {
			base.rgb = under;
		}
	}
	bool water = inland == INLAND_WATER || inland == INLAND_THING || (inland == INLAND_NONE && base.b > base.g);
	// A country road's ends and turns drawn to its shape (PIX-404), before
	// the grass's patches read the ground.
	if (road_ground && !water && !turf) {
		base.rgb = road_ground_at(base.rgb, floor(world_pos) + 0.5 - map_origin);
	}
	// Saltmere's sand drawn to its own wandering edge (PIX-551), after the
	// road's, whose dirt it leaves.
	if (sand_ground && !water && !turf) {
		base.rgb = sand_ground_at(base.rgb, floor(world_pos) + 0.5 - map_origin);
	}
	// A marsh patch's own shore (PIX-571), not its cells' stair.
	float fen = mire_patches ? fen_depth(world_pos) : -1.0;
	if (fen >= 0.0) {
		float rim = (art_dither(floor(world_pos)) - 0.5) * 0.08;
		if (fen > FEN_EDGE + rim) {
			tint = vec4(MIRE_TINT, MIRE_ALPHA);
		} else if (tone_kind(tint.a) == KIND_MIRE) {
			tint = vec4(0.0);
		}
		// Damp grass along the shore, the murk's full tone further in.
		fen = fen > FEN_DEEP + rim * 2.0 ? 1.0 : 0.55;
	}
	int kind = tone_kind(tint.a);
	// The Ash's ground and burnt rock's grassy top, scorched once toned
	// (PIX-308).
	bool ashen = (ground_life || scorch_life) && !water && !turf && kind == KIND_TONE && (is_grass(base.rgb) || is_dirt(base.rgb))
		&& (tinted(tint.rgb, ASH_TINT) || (tinted(tint.rgb, BURNT_ROCK) && is_grass(base.rgb)));
	// Open ground (PIX-305): the grass's patches, before the tone takes it.
	bool grass = ground_life && !water && !turf && !ashen && is_grass(base.rgb);
	// The open country's own green, where no region tones it (meadow.gdshaderinc).
	bool meadow = meadow_life && !water && !turf && is_grass(base.rgb) && kind != KIND_TONE && kind != KIND_MIRE;
	int level = grass && !meadow ? patch_level(floor(world_pos)) : 0;
	bool puddle = grass && kind == KIND_MIRE && puddled(floor(world_pos));
	if (meadow) {
		// Shade's nine tiles of plain grass lead his sheet, padded a pixel.
		base.rgb = meadow_at(base.rgb, floor(world_pos), plain || all(lessThan(UV / TEXTURE_PIXEL_SIZE, vec2(54.0))));
	} else if (grass) {
		base.rgb = ground_patches(base.rgb, level);
	}
	bool toned = kind == KIND_TONE || kind == KIND_MIRE || (kind == KIND_FRINGE && is_dirt(base.rgb));
	// A paved road's bank of snow (PIX-521): his dirt on it, his grass past
	// it, whichever his dither drew there.
	if (snow_road && toned && !water && (grass || is_dirt(base.rgb))) {
		vec2 p = floor(world_pos) + 0.5 - map_origin;
		bool banked = snow_bank(p) < 0.0;
		if (banked == grass) {
			grass = !banked;
			level = grass ? patch_level(floor(world_pos)) : 0;
			base.rgb = grass ? ground_patches(ROAD_INKS[0], level) : ROAD_INKS[5];
		}
		if (banked) {
			// One dirt, in the tone of the cell it lies on, at its middle.
			base.rgb = ROAD_INKS[5];
			tint.rgb = texture(tint_map, (floor((p - mask_origin) / CELL) + 0.5) * CELL / map_pixels).rgb;
		}
	}
	if (toned && !water && !puddle) {
		float luma = dot(base.rgb, vec3(0.299, 0.587, 0.114));
		base.rgb = mix(base.rgb, luma * tint.rgb * 2.0, kind == KIND_MIRE && fen >= 0.0 ? strength * fen : strength);
	}
	if (puddle) {
		base.rgb = puddle_color(floor(world_pos));
	} else if (grass && !meadow) {
		bool snow = toned && tinted(tint.rgb, SNOW_TINT);
		base.rgb = ground_after(base.rgb, floor(world_pos), level, snow, kind == KIND_MIRE);
	} else if (ashen) {
		base.rgb = scorched_ground(base.rgb, floor(world_pos));
	}
	// The ice over the ground; the water in a hole in it left as it is.
	bool iced = false;
	if (ice_life && !water) {
		vec2 px = floor(world_pos) + 0.5;
		// A hole in the ice is cut in it (PIX-467): the ice lies whole up to the
		// hole's rim of shelf ice, which stays bare. Its own shore wandered
		// round the hole's cells, and its blue lip showed as a bar under the
		// hole once the hole's bank was drawn inside them.
		float reach = inland == INLAND_BANK ? float(drawn_back) : texture(ice_map, (ice_shore_at(px) - map_origin) / ice_pixels).r;
		vec4 ice = ice_over(base.rgb, px, reach, threshold, OPEN_ICE);
		if (ice.a > 0.0) {
			base.rgb = ice.rgb;
			iced = true;
		}
	}
	// Ice never swells, foams or glints as water: its blue lip passed for water.
	if (water_life && !iced && inland == INLAND_NONE && is_water(base.rgb)) {
		vec2 px = floor(world_pos);
		// A slow swell of light rolling over the water.
		float swell = 0.6 * sin(world_time * 1.1 + px.x * 0.09 + px.y * 0.17)
			+ 0.4 * sin(world_time * 0.7 - px.x * 0.05 + px.y * 0.13);
		base.rgb *= 1.0 + 0.045 * swell;
		// Lighter in the shallows; the wash rolling in and drawing back with
		// the swell, white where the sea breaks, and round a pier's posts
		// (PIX-532).
		vec2 local_px = px - map_origin - mask_origin + 0.5;
		vec4 sea = texture(water_map, local_px / map_pixels);
		if (sea.r < SHALLOWS) {
			base.rgb = mix(base.rgb, SEA_FOAM, 0.12);
		}
		// Only inside the shore's gradient (red < 1): where it saturates every
		// pixel reads the same and a band would fill the open sea.
		// How hard it breaks, of the sea's cells alone: the land's blue is 0,
		// and read smoothly it halved a rock's foot at its edge.
		float red = sea.r;
		float surf = red > 0.0 ? sea.b / red : 0.0;
		if (sea.b > 0.0) {
			vec4 up = texture(water_map, (local_px - vec2(0.0, ROCK_FOOT)) / map_pixels);
			if (up.r < red && up.b > STEEP * up.r) {
				red = up.r;
				surf = up.b / up.r;
			}
		}
		vec4 foam = red < 0.99 ? sea_foam(px, red, surf) : vec4(0.0);
		if (foam.a == 0.0 && sea.b > 0.0) {
			foam = pier_posts(px, local_px);
		}
		if (foam.a > 0.0) {
			base.rgb = moonlit(foam.rgb);
		}
		// Glints: a short streak catches the light for a moment, here and
		// there, brightest in its middle.
		vec2 streak = vec2(floor(px.x / 3.0), px.y);
		float slot = floor(world_time * 1.8 + hash(streak) * 9.0);
		float beam = beacon_on(px - plane_origin);
		if (hash(streak + slot * 13.7) > 1.0 - 0.0035 * (1.0 + BEACON_GLINTS * beam)) {
			float middle = mod(px.x, 3.0) == 1.0 ? 0.7 : 0.4;
			base.rgb = mix(base.rgb, mix(vec3(0.9, 1.0, 1.0), BEACON_GLINT, step(0.001, beam)), middle);
		}
	}
	base.rgb *= mix(vec3(1.0), vec3(0.72, 0.72, 0.82), under_rock);
	if (sway_alone) {
		base.a *= see_through(world_pos - plane_origin, sorted_on);
	}
	// Light relief (PIX-528, PIX-529), of the art as it is drawn here, in its
	// form: none on the water, a puddle, the ice or a bank drawn again over
	// Shade's.
	if (relief > 0.0 && relief_form != RELIEF_PLAIN && !water && !puddle && !iced && inland == INLAND_NONE) {
		NORMAL_MAP = RELIEF_SHAPE(relief_form, relief_tiles);
	} else {
		NORMAL_MAP = RELIEF_FLAT;
	}
	vec3 own = base.rgb;
	if (world_tone.w > 0.0 && kind != KIND_TONE) {
		base.rgb = moonlit_land(base.rgb, (is_dirt(base.rgb) ? MOONLIT_DIRT : MOONLIT_SHARE) * (kind == KIND_MIRE ? MOONLIT_FEN : 1.0) * world_tone.w);
	}
	// (Never over its foam, its lip or its reeds.)
	float moon = smoothstep(0.5, 1.0, sun.w);
	bool open_water = !iced && (inland == INLAND_WATER || (water && inland == INLAND_NONE && is_water(own)));
	if (open_water && moon > 0.0) {
		vec4 silver = moon_stroke(floor(world_pos));
		base.rgb = mix(base.rgb, silver.rgb / max(world_tone.rgb, vec3(0.05)), silver.a * moon);
	}
	POOL_FRAGMENT(own, base.rgb * world_tone.rgb);
	if (open_water) {
		// A lamp comes apart on it in level strokes (light_pool.gdshaderinc).
		flat_here = 2.0;
	}
	COLOR = vec4(to_canvas(base.rgb), base.a);
}
