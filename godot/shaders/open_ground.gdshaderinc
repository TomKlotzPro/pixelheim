// Open ground (PIX-305), for region_tint.gdshaderinc's ground layer
// (`ground_life`): what the tint mask asks for of each cell, which of his
// tiles' colours are land (its drawing is meadow.gdshaderinc's), where the
// mire's puddles lie in its murk, and the ripples of light that roll
// over the long grass when the wind gusts (wind.gdshaderinc's gust, the one
// the trees lean in).
//
// Included by region_tint.gdshaderinc after its BAYER and CELL.

// The murk's patches (`patch_noise` over MURK_ABOVE), by their sizes in
// cells: broad swells, and the clumps along them, each read turned off the
// grid (value noise left alone runs its edges along the lattice, in
// straight lines).
const float MURK_ABOVE = 0.58;
const vec2 PATCH_SCALES = vec2(6.0, 2.0);
const vec2 PATCH_WEIGHTS = vec2(0.62, 0.38);
const mat2 SWELLS_TURN = mat2(vec2(0.8775826, 0.4794255), vec2(-0.4794255, 0.8775826));
const mat2 CLUMPS_TURN = mat2(vec2(0.4535961, 0.8912074), vec2(-0.8912074, 0.4535961));
// The mire's puddles, in its murk: still water, a bank of shadow above it,
// the sky along its near edge. One may lie in each square of PUDDLE_BLOCK
// pixels whose middle is murk, a ragged oval wider than it is deep (seen
// from above, as the land is), PUDDLE_RADIUS pixels across and within its
// square.
const float PUDDLE_BLOCK = 32.0;
const float PUDDLE_CHANCE = 0.55;
const vec2 PUDDLE_RADIUS = vec2(4.0, 8.0);
const float PUDDLE_SQUASH = 0.65;
// The wind over long grass: ripples RIPPLE_CELLS apart rolling downwind at
// RIPPLE_SPEED cells a second, showing as a gust passes (from GUST_FROM).
const float RIPPLE_CELLS = 5.0;
const float RIPPLE_SPEED = 1.8;
const float RIPPLE_CREST = 0.6;
const float RIPPLE_FRAY = 4.0;
const float GUST_FROM = 0.15;

// The ash's tone in the mask (PunyTerrain.TINTS).
const vec3 ASH_TINT = vec3(0.47, 0.45, 0.43);

// What the tint mask's alpha asks for (PunyTerrain.KIND_*, read halfway
// between them): nothing, the dirt of a cell beside ash only (the fringe),
// the mire, a region's tone.
const int KIND_NONE = 0;
const int KIND_FRINGE = 1;
const int KIND_MIRE = 2;
const int KIND_TONE = 3;

int tone_kind(float a) {
	if (a < 0.19) {
		return KIND_NONE;
	}
	if (a < 0.56) {
		return KIND_FRINGE;
	}
	return a < 0.88 ? KIND_MIRE : KIND_TONE;
}

// The 4x4 Bayer threshold at an art pixel, 0..1.
float art_dither(vec2 px) {
	ivec2 b = ivec2(px) & ivec2(3);
	return (BAYER[b.y * 4 + b.x] + 0.5) / 16.0;
}

// A cheap hash of a lattice point, 0..1 (no sine: it runs a dozen times a
// pixel of the ground).
float ground_hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

// Smooth value noise over that hash, 0..1.
float ground_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(ground_hash(i), ground_hash(i + vec2(1.0, 0.0)), f.x),
		mix(ground_hash(i + vec2(0.0, 1.0)), ground_hash(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

// Shade's grass greens (base, tufts, a cliff's grassy top); not the yellow-
// green where his grass meets dirt, nor rock, sand or water.
bool is_grass(vec3 c) {
	return c.g > c.r + 0.06 && c.g > c.b * 1.8 && c.g > 0.45;
}

// Shade's dirt: the road's yellow, its edge's olive, the dirt under a cliff.
bool is_dirt(vec3 c) {
	return c.r > 0.58 && c.r > c.g - 0.05 && c.b < 0.36 && c.r - c.b > 0.3;
}

// The land: his grass, his dirt and the yellows between them.
bool is_land(vec3 c) {
	return is_grass(c) || (c.r > 0.58 && c.g > 0.6 && c.b < 0.36);
}

// The patches' noise at an art pixel (on the plane, so patches run on
// across a line between maps).
float patch_noise(vec2 px) {
	vec2 cells = px / CELL;
	return PATCH_WEIGHTS.x * ground_noise(SWELLS_TURN * (cells / PATCH_SCALES.x))
		+ PATCH_WEIGHTS.y * ground_noise(CLUMPS_TURN * (cells / PATCH_SCALES.y) + 31.7);
}

// The puddle of the square round an art pixel: its middle and radius, or a
// radius of 0 for none (no puddle drawn there, or not in the murk).
vec3 puddle_of(vec2 px) {
	vec2 block = floor(px / PUDDLE_BLOCK);
	// A marsh patch (region_tint's `mire_patches`, PIX-571) is small: a
	// pool in every square whose middle lies deep in it, murk or not, the
	// larger ones.
	if (!mire_patches && ground_hash(block + 57.0) > PUDDLE_CHANCE) {
		return vec3(0.0);
	}
	float radius = mix(mire_patches ? 6.0 : PUDDLE_RADIUS.x, PUDDLE_RADIUS.y, ground_hash(block + 21.4));
	vec2 room = vec2(PUDDLE_BLOCK) - 2.0 * vec2(PUDDLE_RADIUS.y + 1.0);
	vec2 middle = block * PUDDLE_BLOCK + PUDDLE_RADIUS.y + 1.0 + vec2(ground_hash(block + 3.1), ground_hash(block + 9.7)) * room;
	if (mire_patches ? fen_depth(middle) < FEN_POOL : patch_noise(floor(middle)) < MURK_ABOVE) {
		return vec3(0.0);
	}
	return vec3(middle, radius);
}

// Whether a puddle lies at an art pixel of the mire (in its murk).
bool puddled(vec2 px) {
	vec3 puddle = puddle_of(px);
	if (puddle.z <= 0.0) {
		return false;
	}
	vec2 off = (px + 0.5 - puddle.xy) / vec2(1.0, PUDDLE_SQUASH);
	float ragged = (ground_noise(px / 2.5 + floor(px / PUDDLE_BLOCK) * 7.3) - 0.5) * 2.0;
	return length(off) < puddle.z + ragged;
}

// The wind's gust over a spot of the plane, 0..1 (wind.gdshaderinc's).
float gust_at(vec2 plane) {
	float gust = 0.5 + 0.5 * sin(world_time * 0.55 - plane.x * 0.011 - plane.y * 0.004);
	return gust * gust * gust * world_wind;
}

// Whether a ripple's crest lies over an art pixel of long grass now: the
// ripples run with the gusts (from the west, a little north), whole pixels
// lit, each pair of rows a few pixels ahead of the next or behind it, as
// blades bend: a dithered crest read as a checker over the grass.
bool rippled(vec2 px) {
	float gust = gust_at(px);
	if (gust < GUST_FROM) {
		return false;
	}
	float ahead = floor(ground_hash(vec2(floor(px.y / 2.0), 3.7)) * RIPPLE_FRAY);
	float along = ((px.x + ahead) * 0.92 + px.y * 0.38) / (CELL * RIPPLE_CELLS);
	float crest = 0.5 + 0.5 * sin(6.2832 * (along - world_time * RIPPLE_SPEED / RIPPLE_CELLS));
	return crest * gust > RIPPLE_CREST;
}

// Whether the tint read is `of` (the mask's eight bits a channel).
bool tinted(vec3 tint, vec3 of) {
	return distance(tint, of) < 0.025;
}
