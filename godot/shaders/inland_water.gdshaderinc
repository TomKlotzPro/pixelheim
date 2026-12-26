// Water inland (PIX-306): the rivers, the ponds, the Deepwood's lake and the
// Mirefen's pools, in the paintbox (paintbox.gdshaderinc), drawn from the
// water mask (PunyTerrain.water_map): red where the water lies (a half on its
// cells' edge, read smoothly), blue how far its bank is (deep down the
// middle), alpha its code - its tone, whether it runs and which way, a bridge
// standing in it - and on the land beside it the tone and the land's ground.
//
// The water is flat tones, lighter where it is shallow and darker down the
// middle, that meet along level streaks; long level strokes of light lie on
// it in families and slide with the current. It lies lower than the land, so
// the bank north of it is seen from the front: turf hanging over its edge,
// its earth, a line of wet stones at its foot and its own dark on the water
// under it; the bank south of it is the tips of its grass, standing before
// the water; a bank to the side is its earth, lit or not. Foam only where the
// water meets a bridge's piles. Each region has its own: clear in the Reach
// and the village, a tone darker in the Deepwood, green over black and still
// in the Mirefen, with lily pads, duckweed, reeds and a bubble now and then,
// icy in the Frostgate.
//
// Included by region_tint.gdshader after its BAYER, CELL, moonlit (foam
// catching the moon) and water_bank.gdshaderinc (where the bank lies, which
// the reflections read too), reading its water_map, map_origin, mask_origin
// and map_pixels. All of it in whole pixels of the art, and only within a
// cell and a half of inland water (one read of the mask everywhere else).

#include "res://shaders/paintbox.gdshaderinc"

// What inland_water made of a pixel: nothing (no inland water near), the
// bank (to be toned as the land is), the water (drawn, kept as it is), the
// land under where Shade's water was (its sheet's pixel to read in the
// colour's red and green, then toned as the bank is), or what floats or
// stands in the water (kept as it is; no moon or lamp comes apart on it).
const int INLAND_NONE = 0;
const int INLAND_BANK = 1;
const int INLAND_WATER = 2;
const int INLAND_LAND = 3;
const int INLAND_THING = 4;

// How far past his water's cells Shade drew his water (about 4) and his
// bank, which the land's own tile covers where the bank draws back.
const float SHADE_BANK = 9.5;
// How far below the turf the water lies, seen from the front, in pixels: a
// river's bank, the marsh's low one, the ice's shelf.
const float BANK_FACE = 6.0;
const float MIRE_FACE = 3.0;
const float ICE_FACE = 4.0;
// How far the bank darkens the water under it, at the most.
const float BANK_SHADE = 5.0;
// The mask's blue (cells from the bank / 3) where the water starts to
// deepen, and over how much more it reaches its deepest.
const float DEPTH_FROM = 0.17;
const float DEPTH_OVER = 0.5;
// How far its deep channel wanders off the cells, in pixels, and over how
// many.
const float DEPTH_WANDER = 13.0;
const float DEPTH_BENDS = 40.0;
// How wide a bank to the side shows its earth, in pixels.
const float BANK_SIDE = 3.0;
// How fast a river's tones slide, and its strokes of light over them (pixels
// a second); how far apart the strokes lie, across and down.
const float DRIFT_SPEED = 4.0;
const float STREAK_SPEED = 9.0;
const vec2 STROKES = vec2(23.0, 3.0);
// A bridge's piles stand every PILE_EVERY pixels, as Shade's legs under his
// planks (875-877), the heap at each swelling to about PILE_R and sinking
// to nothing, each its own size, beat, pace and quiet spells (all alike, a
// row of mounds); a wake runs up to WAKE_LONG downstream (each pile's its
// own length, dashes and quiet spells: all alike they read as a comb, and
// most of them quiet at a time), its arms starting a pixel below the face
// at the leg's sides and opening WAKE_SPREAD a pixel, in dashes about
// WAKE_DASH long (opening a third as fast from the face, they hung as
// drips; only the longest reach 3.5 from the pile, so two seldom meet);
// on still water a post's ring grows to RIPPLE.
const float PILE_EVERY = 8.0;
const float PILE_R = 2.0;
const float WAKE_LONG = 4.0;
const float WAKE_SPREAD = 1.0;
const float WAKE_DASH = 5.0;
const float RIPPLE = 3.5;
// A pile's quiet spell eases in and out (PIX-544): its beat's sine was cut
// at a line, so a heap still full or a whole wake went in one frame. Over
// QUIET_EASE either side of that line a heap now goes from none to all
// (about 0.7 s), its rim drawing in to the pile in whole pixels. A wake is
// only two or three rows of two pixels, so it takes WAKE_EASE (about 0.9 s)
// and goes a pixel at a time, from its far row back to the leg: cut by its
// length alone, its rows all went within a quarter of a second.
const float QUIET_EASE = 0.25;
const float WAKE_EASE = 0.36;

// A water's ink, 0 its deepest to 5 a stroke of light, by its region's tone:
// the Deepwood's is the clear one a tone down, its lights kept.
vec3 water_ink(int tone, int ink) {
	if (tone == TONE_MIRE) {
		return INK_FEN[ink];
	} else if (tone == TONE_ICE) {
		return INK_ICE[ink];
	}
	return INK_WATER[tone == TONE_DEEP && ink > 0 ? ink - 1 : ink];
}

float bank_face(int tone) {
	return tone == TONE_MIRE ? MIRE_FACE : (tone == TONE_ICE ? ICE_FACE : BANK_FACE);
}

// Shade's full tiles of the land a bank may stand on (PunyTerrain
// .BANK_GROUNDS): his nine grasses, his dirt, his sand.
const int GRASS_TILES[9] = int[9](0, 1, 2, 27, 28, 29, 54, 55, 56);
const int DIRT_TILE = 38;
const int SAND_TILE = 50;
const float SHEET_COLUMNS = 27.0;

// The land by the bank where it bends back over what Shade drew as water:
// his own tile of that land's ground (marked on the land's cells by the
// bank), at this pixel's place in the dual grid's tile, so it runs on from
// the land round it; toned after as the land is. Where to read it on the
// tile layer's sheet (`sheet_pixel` its texel's size), in its pixels: the
// fragment reads it (a function can't be handed the TEXTURE built-in).
// `fallback`: the ground where no land cell is that near (a meandering
// river's bank drawn a cell in, river_swung). Where a region's toned dirt
// and another ground reach the bank together (the Ash's border, PIX-437),
// each pixel takes the ground of the land cell nearest where its tone is
// read (`toned_at`, tone_read), so the two end on the tone's ragged edge: one
// ground for the whole tile drew Shade's grass under the ash, a grey square.
vec2 bank_land(vec2 local_px, vec2 map_px, vec2 sheet_pixel, int fallback, vec2 toned_at) {
	ivec2 corner = ivec2(floor((local_px - CELL * 0.5) / CELL));
	int ground = fallback;
	bool border = false;
	float nearest = CELL * 4.0;
	int nearest_ground = 0;
	for (int i = 0; i < 4; i++) {
		ivec2 land = corner + ivec2(i % 2, i / 2);
		vec4 texel = mask_texel(land);
		if (texel.r < 0.5 && texel.a > 0.0) {
			ground = int(round(texel.a * 255.0)) % 16;
			border = border || (ground == 1 && tone_kind(texelFetch(tint_map, land, 0).a) == KIND_TONE);
			float away = distance(toned_at, (vec2(land) + 0.5) * CELL);
			if (away < nearest) {
				nearest = away;
				nearest_ground = ground;
			}
		}
	}
	if (border) {
		ground = nearest_ground;
	}
	// The ground layer lies half a tile up-left of the cells.
	vec2 dual = floor((map_px + CELL * 0.5) / CELL);
	int tile = ground == 1 ? DIRT_TILE : (ground == 2 ? SAND_TILE : GRASS_TILES[int(hash(dual + 0.17) * 8.99)]);
	// The tile layer draws from Godot's padded copy of the sheet: each tile
	// a pixel in from its slot's edges.
	float slot = 1.0 / sheet_pixel.x / SHEET_COLUMNS;
	vec2 origin = vec2(mod(float(tile), SHEET_COLUMNS), floor(float(tile) / SHEET_COLUMNS)) * slot + (slot - CELL) * 0.5;
	vec2 in_tile = mod(floor(map_px) + CELL * 0.5, CELL);
	return origin + in_tile + 0.5;
}

// The water's ink at `w` (whole pixels, moving with the current), `d` pixels
// out from its bank, `deep` 0 to 1. Its streaks are a pixel tall: where two
// tones meet they meet in level strokes, never in a dither.
int water_tone(vec2 w, float d, float deep) {
	// The quickest of the three is a noise along its own row alone.
	vec2 dash = vec2(floor(w.x / 7.0), w.y + 3.1);
	float ragged = mix(hash(dash), hash(dash + vec2(1.0, 0.0)), smoothstep(0.0, 1.0, fract(w.x / 7.0)));
	float drift = 0.5 * value_noise(w / vec2(46.0, 9.0) + 51.3) + 0.3 * value_noise(w / vec2(17.0, 3.0) + 7.7) + 0.2 * ragged;
	if (d < BANK_FACE * 1.5 + 5.0 && drift > 0.36) {
		if (d < BANK_FACE * 1.5 + 5.0 * value_noise(w / vec2(9.0, 2.0) + 5.6)) {
			return 3;
		}
	}
	return drift > 0.53 + 0.12 * deep ? 3 : (drift < 0.28 + 0.15 * deep ? 1 : 2);
}

// A long level stroke of light on the water at `w` (moving with the
// current): 0 none, 1 light, 2 its bright heart, 3 white. They lie in
// families, and each lengthens, holds and thins away in its own time.
int water_stroke(vec2 w) {
	float lane = floor(w.y / STROKES.y);
	if (w.y - lane * STROKES.y != floor(hash(vec2(lane, 2.7)) * STROKES.y)) {
		return 0;
	}
	float along = w.x + floor(hash(vec2(lane, 9.1)) * 97.0);
	vec2 id = vec2(floor(along / STROKES.x), lane);
	if (value_noise(vec2(id.x * STROKES.x, w.y) / vec2(58.0, 15.0) + 8.4) < 0.56) {
		return 0;
	}
	float life = smoothstep(-0.4, 0.5, sin(world_time * (0.4 + 0.5 * hash(id + 1.3)) + hash(id) * TAU));
	float most = 4.0 + floor(hash(id + 4.4) * 9.0);
	float half_long = floor(most * life * 0.5);
	float off = along - id.x * STROKES.x - floor(STROKES.x * 0.5) - floor((hash(id + 7.7) - 0.5) * (STROKES.x - most));
	if (off < -half_long || off >= half_long) {
		return 0;
	}
	float pick = hash(id + 5.9);
	return abs(off + 0.5) < half_long - 1.0 ? (pick > 0.9 ? 3 : (pick > 0.62 ? 2 : 1)) : 1;
}

// A lily pad on the water, if one floats over `px` (plane pixels): its
// colour, alpha 1; alpha 0 if none. They float in a few close families,
// `most` of a family's places taken, one in a place of 12 by 8 pixels, every
// other row of places half a place over, a notch cut in each, some in flower.
vec4 lily_pad(vec2 px, float in_water, float most) {
	float shift = mod(floor(px.y / 8.0), 2.0) * 6.0;
	vec2 place = floor((px + vec2(shift, 0.0)) / vec2(12.0, 8.0));
	if (hash(place + 7.3) > most || value_noise(place / vec2(4.3, 5.1) + 61.7) < 0.7) {
		return vec4(0.0);
	}
	vec2 centre = place * vec2(12.0, 8.0) - vec2(shift, 0.0) + vec2(4.0, 2.0) + floor(vec2(hash(place + 1.9), hash(place + 4.4)) * vec2(4.99, 3.99));
	vec2 wide = hash(place + 2.6) > 0.45 ? vec2(4.0, 2.6) : vec2(3.0, 1.7);
	vec2 d = floor(px) - centre;
	float turn = hash(place + 8.8) > 0.5 ? 1.0 : -1.0;
	if (in_water < 3.0 || dot(d / wide, d / wide) > 1.0 || (d.x * turn > 0.5 && d.y == 0.0)) {
		return vec4(0.0);
	}
	if (hash(place + 5.5) > 0.7 && abs(d.x + turn) + abs(d.y + 1.0) < 1.5) {
		return vec4(INK_PETAL[d.x + turn == 0.0 && d.y == -1.0 ? 4 : (d.y < -1.0 ? 3 : 2)], 1.0);
	}
	float shade = d.y * 2.0 + d.x * 0.5;
	return vec4(INK_GRASS[shade < -2.0 ? 4 : (shade < 1.5 ? 3 : 1)], 1.0);
}

// Reeds along a bank in the mire, if a stem stands over `px`: its colour,
// alpha 1; else alpha 0. A clump may root in each patch of 9 by 8 pixels
// where its root lies in the water by the bank: three stems rising up to 7
// pixels, the tallest with a brown head, leaning with the wind. In the
// shallows (`tone` TONE_SHALLOWS) a tuft roots anywhere, in fewer patches.
vec4 reeds(vec2 px, vec2 local_px, vec2 bend, int tone) {
	vec2 patch_size = vec2(9.0, 8.0);
	for (int below = 0; below < 2; below++) {
		vec2 patch = floor(px / patch_size) + vec2(0.0, float(below));
		if (hash(patch + 3.7) < (tone == TONE_SHALLOWS ? 0.5 : 0.3)) {
			continue;
		}
		vec2 root = patch * patch_size + floor(vec2(hash(patch + 6.1) * 5.0 + 2.0, hash(patch + 0.7) * 3.0 + 4.0)) + 0.5;
		float in_water = (water_red(local_px + (root - px) + bend, MIRE_SOFT) - 0.5) * CELL - bank_lie(tone);
		if (in_water < 0.5 || (in_water > 6.0 && tone != TONE_SHALLOWS)) {
			continue;
		}
		float lean = floor(world_wind * 0.8 * (0.5 + 0.5 * sin(world_time * 1.4 + root.x * 0.3)) + 0.5);
		for (int stem = 0; stem < 3; stem++) {
			float x = root.x + float(stem * 2 - 2) + floor(hash(patch + float(stem) * 1.7) * 2.0);
			float tall = 4.0 + floor(hash(patch + float(stem) * 3.1 + 9.0) * 5.0);
			float rise = root.y - px.y;
			if (rise < 0.0 || rise > tall) {
				continue;
			}
			// The top leans with the wind, a pixel at most.
			float bent = rise > tall * 0.6 ? lean : 0.0;
			if (abs(px.x - (x + bent)) < 0.5) {
				if (stem == 1 && rise > tall - 2.0) {
					return vec4(INK_EARTH[rise > tall - 1.0 ? 2 : 1], 1.0);
				}
				return vec4(stem == 0 ? INK_FEN[3] : INK_FEN[4], 1.0);
			}
		}
	}
	return vec4(0.0);
}

// A bubble in the mire, now and then: it swells under the surface, stands
// round a moment and leaves a ring that widens. 0 none, else its ink.
int mire_bubble(vec2 at) {
	vec2 place = floor(at / vec2(41.0, 29.0));
	float beat = world_time * 0.22 + hash(place + 3.3);
	float turn = floor(beat);
	if (hash(place + turn * 7.1) < 0.6) {
		return 0;
	}
	float age = fract(beat) * 4.5;
	vec2 off = at - place * vec2(41.0, 29.0) - floor(vec2(6.0) + vec2(hash(place + turn + 1.1), hash(place + turn + 2.2)) * vec2(29.0, 17.0));
	float far = length(off * vec2(1.0, 1.5));
	if (age < 0.5) {
		return off == vec2(0.0) ? 4 : 0;
	} else if (age < 1.2) {
		return far < 2.2 ? (off.y < 0.0 || off.x < 0.0 ? 5 : 3) : 0;
	} else if (age < 2.4) {
		return abs(far - (age - 0.2) * 3.0) < 0.6 && hash(at + 0.7) > (age - 1.2) * 0.6 ? 4 : 0;
	}
	return 0;
}

// The bank's earth, 0 its dark foot to 3 in the sun; the marsh's is peat.
vec3 bank_earth(int tone, int ink) {
	return tone == TONE_MIRE ? INK_FEN[ink] : INK_EARTH[ink];
}

// The bank's face at the art pixel `px`, `row` pixels down it (0 at its
// turf): grass hanging over it by blades and, here and there, in a long
// tuft; its earth in two tones, darker at its foot; a line of wet stones.
// `foot`: how far down the water lies. Alpha 0 past the face where no stone
// stands in the water.
vec4 bank_front(vec2 px, float row, float foot, int tone) {
	float column = floor(px.x);
	if (tone == TONE_ICE) {
		// A shelf of ice, its lip snowed.
		return row >= foot ? vec4(0.0) : vec4(INK_ICE[row < 1.0 ? 5 : (row > foot - 1.0 ? 2 : 3)], 1.0);
	}
	float slot = floor(px.x / 9.0);
	float pick = hash(vec2(slot, 3.3));
	if (pick > (tone == TONE_MIRE ? 0.8 : 0.36)) {
		vec2 stone = vec2(1.6 + floor(hash(vec2(slot, 6.1)) * 3.0), 1.3 + floor(hash(vec2(slot, 8.2)) * 2.0));
		vec2 off = vec2(px.x - slot * 9.0 - 4.5 - floor((hash(vec2(slot, 1.7)) - 0.5) * 3.0), row - foot + 0.4) / stone;
		if (dot(off, off) < 1.0) {
			float shade = off.y * 1.4 + off.x * 0.6;
			return vec4(shade < -0.75 ? INK_STONE[4] : (shade < 0.1 ? INK_STONE[3] : (off.y > 0.55 ? INK_WATER[1] : INK_STONE[shade < 0.65 ? 2 : 1])), 1.0);
		}
	}
	if (row >= foot) {
		return vec4(0.0);
	}
	float blade = floor(hash(vec2(floor(column / (1.0 + floor(hash(vec2(floor(column / 5.0), 4.1)) * 2.0))), 9.4)) * 3.4);
	float tuft = floor(px.x / 21.0);
	if (hash(vec2(tuft, 5.8)) > 0.5) {
		float off = abs(column - tuft * 21.0 - 5.0 - floor(hash(vec2(tuft, 2.4)) * 11.0));
		blade = max(blade, min(floor(foot + 0.5 - off * 0.9 + hash(vec2(column, 7.7)) * 1.6), foot + 1.0));
	}
	if (row < max(blade, 1.0)) {
		return vec4(INK_GRASS[row < 1.0 ? 4 : (row > blade - 1.0 ? 1 : (hash(vec2(column, 1.9)) > 0.5 ? 3 : 2))], 1.0);
	}
	bool clod = value_noise(vec2(px.x / 6.0, floor(px.y) / 2.5) + 41.0) > 0.55;
	int earth = row > foot - 2.0 ? (clod ? 1 : 0) : (row < blade + 1.0 ? 1 : (clod ? 3 : 2));
	return vec4(bank_earth(tone, earth), 1.0);
}

// How much of a pile's foam is up, 0..1: its beat's sine, eased `ease`
// either side of the line it falls quiet under.
float foam_up(float beat_sine, float quiet_under, float ease) {
	return smoothstep(quiet_under - ease, quiet_under + ease, beat_sine);
}

// Draws inland water and its bank over the ground's pixel at `at` (plane
// pixels), `base` its colour as shown; says what it made of it.
int inland_water(vec2 at, inout vec3 base, vec2 sheet_pixel) {
	vec2 px = floor(at) + 0.5;
	// Where the pixel lies in the mask (a texel a cell), as the sea's reads.
	vec2 local_px = px - map_origin - mask_origin;
	int code;
	vec2 bend;
	int bank_ground;
	float in_water = bank_in_water(px, local_px, code, bend, bank_ground);
	int tone = code / 16;
	if (tone == 0) {
		return INLAND_NONE;
	}
	// The mire's shallows are the mire's water, but for their own look.
	int lies = tone;
	bool shallows = tone == TONE_SHALLOWS;
	if (shallows) {
		tone = TONE_MIRE;
	}
	// Which way its bank faces, near one: how far into the water the pixel a
	// face's height up lies, by the mask's own slope (the whole of
	// bank_in_water asked again was 2 ms of a frame). Under the bank north of
	// the water that is less by as much (the land itself, on the face), over
	// the south one more.
	float foot = shallows ? 0.0 : bank_face(tone);
	float above = in_water;
	vec2 mask_at = local_px + bend;
	float soft = tone == TONE_MIRE ? MIRE_SOFT : 0.0;
	float red = 0.0;
	bool by_bank = !shallows && in_water > -1.0 && in_water < foot + BANK_SHADE;
	if (by_bank) {
		red = water_red(mask_at, soft);
		above += (water_red(mask_at - vec2(0.0, foot), soft) - red) * CELL;
	}
	float turned = by_bank ? clamp((in_water - above) / foot, -1.0, 1.0) : 0.0;
	if (in_water < 0.0) {
		vec4 reed = tone == TONE_MIRE && in_water > -9.0 ? reeds(px, local_px, bend, lies) : vec4(0.0);
		if (reed.a > 0.0) {
			base = reed.rgb;
			return INLAND_THING;
		}
		// The turf's lip in the sun; the marsh's is duller, and the near bank
		// has its blades alone.
		if (in_water >= -1.0 && (turned > -0.35 || tone == TONE_ICE)) {
			bool sunny = hash(floor(px / vec2(3.0, 2.0)) + 0.3) > 0.55;
			base = tone == TONE_ICE ? INK_ICE[5] : (tone == TONE_MIRE ? INK_FEN[sunny ? 4 : 3] : INK_GRASS[sunny ? 4 : 3]);
			return INLAND_BANK;
		}
		// The land's own ground where the bank draws back over Shade's water
		// and his rim.
		if ((texture(water_map, local_px / map_pixels).r - 0.5) * CELL >= -SHADE_BANK) {
			base = vec3(bank_land(local_px, px - map_origin, sheet_pixel, bank_ground, tone_read(at)), 0.0);
			return INLAND_LAND;
		}
		return INLAND_NONE;
	}
	// How far down the bank's face the pixel lies, or past its foot in the
	// water; and how far out from the waterline.
	float row = above < 0.0 ? foot * in_water / max(in_water - above, 0.01) : foot + above;
	bool under = above < 0.0 || turned > 0.35;
	float out_px = under ? row - foot : in_water;
	if (under && by_bank) {
		vec4 front = bank_front(px, row, foot, tone);
		if (front.a > 0.0) {
			base = front.rgb;
			return INLAND_BANK;
		}
	} else if (by_bank && tone != TONE_ICE) {
		if (turned < -0.35) {
			// The near bank: its blades stand before the water, tips lit.
			float blade = floor(hash(vec2(floor(px.x), 3.9)) * 3.6);
			float tuft = floor(px.x / 26.0);
			float off = abs(floor(px.x) - tuft * 26.0 - 6.0 - floor(hash(vec2(tuft, 2.9)) * 14.0));
			if (hash(vec2(tuft, 6.6)) > 0.55 && off < 4.0) {
				blade = max(blade, floor(5.5 - off + hash(vec2(floor(px.x), 7.1)) * 2.0));
			}
			// How far up from the bank, where it runs aslant.
			float over = in_water / -turned;
			if (texture(water_map, (local_px + vec2(0.0, over + 8.0)) / map_pixels).r > 0.5) {
				blade = 0.0;
			}
			if (over < blade) {
				int leaf = over > blade - 1.0 ? (hash(vec2(floor(px.x), 1.1)) > 0.65 ? 4 : 3) : 2;
				base = tone == TONE_MIRE ? INK_FEN[leaf] : INK_GRASS[leaf];
				return INLAND_BANK;
			}
			if (over < blade + 1.0) {
				base = water_ink(tone, 1);
				return INLAND_WATER;
			}
		} else {
			// A bank to the side: its earth, in the sun where it looks west.
			float east = water_red(mask_at + vec2(BANK_SIDE, 0.0), soft);
			float west = water_red(mask_at - vec2(BANK_SIDE, 0.0), soft);
			bool lit = east < west;
			if (in_water < BANK_SIDE * 2.0) {
				float beside = in_water + (min(east, west) - red) * CELL;
				if (beside < 0.0) {
					float from = BANK_SIDE * in_water / max(in_water - beside, 0.01);
					float over = floor(hash(vec2(floor(px.y / 2.0), lit ? 5.1 : 8.7)) * 2.9);
					base = from < over ? (tone == TONE_MIRE ? INK_FEN[lit ? 4 : 2] : INK_GRASS[lit ? 3 : 2]) : bank_earth(tone, from < 2.0 ? (lit ? 2 : 1) : (lit ? 1 : 0));
					return INLAND_BANK;
				}
			}
			out_px -= min(foot + BANK_SHADE - in_water, BANK_SIDE);
		}
	}
	ivec2 cell = ivec2(floor(local_px / CELL));
	bool still = code % 8 == 0;
	vec2 flow = flow_of(code);
	vec2 meander = (vec2(value_noise(floor(px) / DEPTH_BENDS + 13.1), value_noise(floor(px) / DEPTH_BENDS + 71.9)) - 0.5) * 2.0 * DEPTH_WANDER;
	float deep = clamp((texture(water_map, (local_px + meander) / map_pixels).b - DEPTH_FROM) / DEPTH_OVER, 0.0, 1.0);
	// The water's own place, carried along by the current.
	vec2 w = floor(px) - floor(flow * world_time * DRIFT_SPEED);
	int ink = water_tone(w, under ? out_px - BANK_SHADE : out_px, deep);
	if (still && tone != TONE_ICE && deep > 0.55) {
		// Dark at its heart: a pool one can't see the bottom of.
		ink = deep > 0.55 + 0.5 * value_noise(w / vec2(31.0, 6.0) + 17.2) ? max(ink - 1, 0) : ink;
	}
	vec3 water = water_ink(tone, ink);
	int made = INLAND_WATER;
	if (shallows) {
		// Ankle-deep: the mud showing through in patches, silt in others.
		float bed = value_noise(floor(px) / vec2(9.0, 4.0) + 23.7);
		water = INK_FEN[bed > 0.66 ? 1 : (bed < 0.36 ? 2 : 3)];
	} else if (under && out_px < 1.0) {
		// The waterline under the bank, broken, lapping along it.
		water = water_ink(tone, value_noise(vec2(px.x / 7.0 + world_time * 0.35, 5.5)) > 0.42 ? 4 : 2);
	} else if (under && out_px < 1.5 + (BANK_SHADE - 1.0) * value_noise(w / vec2(6.0, 2.0) + 54.0)) {
		water = water_ink(tone, 1);
	}
	// Light on it: the strokes sliding with the current, a glint in one place
	// and then another, a small cross of light.
	if (out_px > 2.0 && !(under && out_px < BANK_SHADE)) {
		vec2 s = floor(px) - floor(flow * world_time * STREAK_SPEED);
		int stroke = tone == TONE_MIRE && !shallows ? (water_stroke(s) > 2 ? 1 : 0) : water_stroke(s);
		if (stroke > 0) {
			water = stroke > 2 ? INK_PLASTER[5] : water_ink(tone, 3 + stroke);
		} else if (tone != TONE_MIRE) {
			vec2 spark = floor(s / vec2(37.0, 23.0));
			float turn = floor(world_time * 1.1 + hash(spark) * 9.0);
			if (hash(spark + turn * 3.7) > 0.72) {
				vec2 off = abs(s - spark * vec2(37.0, 23.0) - floor(vec2(3.0) + vec2(hash(spark + turn), hash(spark + turn + 4.0)) * vec2(31.0, 17.0)));
				water = off.x + off.y < 0.5 ? INK_PLASTER[5] : (off.x + off.y < 1.5 ? water_ink(tone, 5) : water);
			}
		} else {
			int bubble = mire_bubble(floor(px));
			water = bubble > 0 ? INK_FEN[bubble] : water;
		}
	}
	// Where it meets a bridge's piles (PIX-532): on a river a heap white at
	// each pile upstream and a wake trailing downstream; on still water (the
	// mire's boardwalks) a ring round each post in the water's own lip, each
	// on its own beat. One fetch a side.
	vec2 into = local_px - vec2(cell) * CELL;
	ivec2 size = textureSize(water_map, 0);
	bool spanned = span_at(cell);
	for (int side = 0; side < 4; side++) {
		ivec2 toward = side == 0 ? ivec2(-1, 0) : (side == 1 ? ivec2(1, 0) : (side == 2 ? ivec2(0, -1) : ivec2(0, 1)));
		ivec2 next = cell + toward;
		bool inside = next.x >= 0 && next.y >= 0 && next.x < size.x && next.y < size.y;
		vec4 texel = texelFetch(water_map, clamp(next, ivec2(0), size - 1), 0);
		bool span = !spanned && inside && texel.r > 0.5 && (int(round(texel.a * 255.0)) / 8) % 2 == 1;
		if (!span) {
			continue;
		}
		float edge = toward.x < 0 ? into.x : (toward.x > 0 ? CELL - into.x : (toward.y < 0 ? into.y : CELL - into.y));
		float along = toward.x != 0 ? into.y : into.x;
		// Shade's legs every PILE_EVERY from the cell's edge: one on the edge
		// is the cell beside's too, so it is never cut.
		float off = along - round(along / PILE_EVERY) * PILE_EVERY;
		// Each pile its own beat, the same from either cell it stands
		// between: by where it stands on its face's line in the mask.
		float face = toward.x != 0 ? float(cell.x + max(toward.x, 0)) : float(cell.y + max(toward.y, 0));
		float pile = round((toward.x != 0 ? local_px.y : local_px.x) / PILE_EVERY) + face * 7.1 + float(side / 2) * 3.3;
		float beat = hash(vec2(pile, 2.9));
		float pace = hash(vec2(pile, 8.3));
		if (still) {
			// Frayed out by a hash a pixel (PIX-544), as the rest of the
			// foam: it went by the Bayer step. And frayed in over its first
			// half pixel out, about 0.4 s: its first pixels came at once.
			float r = 1.0 + RIPPLE * fract(world_time * 0.35 + beat);
			float ring = length(vec2(off, edge));
			if (abs(ring - r) < 0.5 && hash(px + 5.7) > max(r / (RIPPLE + 1.0), 1.0 - (r - 1.0) * 2.0)) {
				made = INLAND_THING;
				water = moonlit(water_ink(tone, 4));
			}
		} else if (dot(vec2(toward), flow) > 0.5) {
			// Heaped against the pile, taller than wide, each its own size,
			// swelling and sinking to nothing, its rim ragged with the churn;
			// and now and then a pile quiet a while, its heap drawn in to
			// nothing first.
			float up = foam_up(sin(world_time * 0.7 + pace * TAU + 1.3), -0.2, QUIET_EASE);
			float churn = sin(world_time * 3.1 + (px.x + px.y) * 0.9) + sin(world_time * 1.7 - (px.x - px.y) * 0.5);
			float heap = up * (PILE_R * (0.6 + 0.6 * pace) * (0.2 + 0.8 * sin(world_time * (1.6 + 1.4 * pace) + beat * TAU)) + 0.25 * churn + 1.0) - 1.0;
			float ring = length(vec2(off * 1.3, edge));
			if (ring < heap + 1.0) {
				made = INLAND_THING;
				water = moonlit(ring > heap ? INK_PLASTER[5] : INK_WATER[5]);
			}
		} else if (dot(vec2(toward), flow) < -0.5 && edge > 1.0 && edge < WAKE_LONG) {
			// Two arms opening downstream from the leg's sides in dashes,
			// drawn back to the leg before a quiet spell: a pixel at a time,
			// the far row first, each row's left before its right.
			float up = foam_up(sin(world_time * 0.8 + pace * TAU), 0.2, WAKE_EASE);
			float reach = WAKE_LONG * (0.7 + 0.3 * pace);
			float gone = (edge - 1.5 + (off < 0.0 ? 0.25 : 0.75)) / ceil(reach - 1.5);
			float arm = abs(abs(off) - (0.5 + (edge - 0.5) * WAKE_SPREAD));
			float dash = fract((edge - world_time * STREAK_SPEED) / (WAKE_DASH * (0.6 + 0.8 * beat)) + beat);
			if (arm < 0.5 && dash < 0.6 && edge < reach && up > gone) {
				made = INLAND_THING;
				water = moonlit(INK_WATER[5]);
			}
		}
	}
	// What floats and stands in it: lily pads in families where it lies still
	// or by the bank, the mire's duckweed and reeds, a leaf or two drifting on
	// the Deepwood's lake.
	if (!shallows && tone != TONE_ICE && (still || in_water < 22.0)) {
		vec4 pad = lily_pad(px, out_px, still ? 0.62 : 0.4);
		if (pad.a > 0.0) {
			base = pad.rgb;
			return INLAND_THING;
		}
	}
	if (tone == TONE_MIRE) {
		if (!shallows && in_water < 9.0 && value_noise(floor(px) / vec2(5.0, 2.0) + 31.0) > 0.74 && hash(floor(px) + 0.31) > 0.4) {
			water = INK_FEN[4];
			made = INLAND_THING;
		}
		if (in_water < 7.0 || shallows) {
			vec4 reed = reeds(px, local_px, bend, lies);
			if (reed.a > 0.0) {
				water = reed.rgb;
				made = INLAND_THING;
			}
		}
	} else if (tone == TONE_DEEP && in_water > 6.0) {
		vec2 drifting = floor(px + vec2(world_time * 0.6, sin(world_time * 0.3) * 1.5));
		vec2 leaf = floor(drifting / 19.0);
		if (hash(leaf + 0.9) > 0.86) {
			vec2 spot = leaf * 19.0 + floor(vec2(hash(leaf + 2.2), hash(leaf + 4.9)) * 15.0) + 2.0;
			if (drifting == spot || drifting == spot + vec2(1.0, 0.0)) {
				water = hash(leaf + 6.6) > 0.5 ? INK_EARTH[4] : INK_GRASS[4];
				made = INLAND_THING;
			}
		}
	}
	base = water;
	return made;
}
