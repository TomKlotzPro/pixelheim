// The rock that walls the maps, in the paintbox: from the rock's own mask
// (KeptGround's rock, `rock_plan`, a cell a texel, from `rock_origin`, a map pixel),
// read smoothly, so a cliff bends off its cells' corners and a slow noise
// wanders it, always inside the cells that stop the hero. It is seen from the
// front: a crest of turf in the sun, hanging over a face of two beds of stone
// with a ledge between them, grass on the ledge, and a foot in the shade with
// what fell from it lying there. Its sides are a rim of rock, lit from the
// west, its back a thin crest. All of it toned after as the land is: under
// the snow its turf is snow, in the Ash it is burnt, and it stands wet where
// water lies at its foot.
//
// Included by region_tint.gdshader after water_bank.gdshaderinc.

#include "res://shaders/paintbox.gdshaderinc"

uniform bool rock_life = false;
uniform vec2 rock_origin = vec2(0.0);
uniform vec2 rock_pixels = vec2(1.0);

// What cliff_at made of a pixel: nothing, its stone, the turf on it, or the
// plateau's own ground.
const int CLIFF_NONE = 0;
const int CLIFF_ROCK = 1;
const int CLIFF_TURF = 2;
const int CLIFF_TOP = 3;

// How tall a face stands, in pixels; how far a cliff's edge wanders either
// way inside its cells, over how many pixels; how far what fell from it lies
// out over the ground.
const float CLIFF_FACE = 14.0;
const float CLIFF_WANDER = 2.0;
const float CLIFF_BENDS = 21.0;
const float CLIFF_FALLEN = 5.0;
// How far apart its buttresses stand, near enough, and how tall the blocks of
// its sides are, in pixels.
const float CLIFF_BUTTRESS = 11.0;
const float CLIFF_BLOCK = 11.0;
// And how wide the squares are that hold a stone each along its back.
const float CLIFF_BROW = 11.0;
// The night's blue on its stone, that is blue enough already.
const vec3 CLIFF_NIGHT = vec3(0.92, 0.88, 0.72);
// Shade's plain grass, for the plateau's ground where his cliff was drawn.
const vec3 CLIFF_GRASS = vec3(0.5216, 0.651, 0.2627);

float rock_read(vec2 p) {
	return plan_read(rock_plan, (p - rock_origin) / rock_pixels).r;
}

// Whether the tile drawn at `texel` of his padded sheet is one of Shade's
// fifteen of rock in his grass: his rock is drawn anew over the grass.
bool rock_tile(vec2 texel) {
	vec2 slot = floor(texel / (CELL + 2.0));
	return slot.x < 5.0 && slot.y > 3.0 && slot.y < 7.0;
}

// How many pixels inside the rock's drawn edge the map pixel `p` lies, once
// bent: 0 and up in it, no more than half a cell.
float in_rock(vec2 p) {
	return (rock_read(p) - 0.5) * CELL - CLIFF_WANDER;
}

// Where buttress `i` of the face begins, `up` pixels over its foot: no two as
// wide, and the cracks between them lean.
float buttress_from(float i, float up) {
	return floor(i * CLIFF_BUTTRESS + hash(vec2(i, 2.9)) * 6.0 + up * (hash(vec2(i, 8.3)) - 0.5) * 0.6);
}

// The face's tone at the plane column `x`, `up` pixels over its foot: each
// buttress lit on its west side, in the shade on its east, a crack before the
// next, most of them stepped where a bed ends, with grass on a few steps
// (`grown`).
int cliff_face(float x, float up, out bool grown) {
	grown = false;
	float i = floor(x / CLIFF_BUTTRESS);
	i -= float(x < buttress_from(i, up));
	float into = x - buttress_from(i, up);
	float wide = buttress_from(i + 1.0, up) - into - buttress_from(i, up);
	float pick = hash(vec2(i, 4.4));
	if (wide <= 1.0) {
		return int(pick > 0.6);
	}
	float chip = floor(hash(vec2(i, floor(up / 3.0) + 0.5)) * 2.99) - 1.0;
	int tone = into + chip < 3.0 + pick * 2.0 ? 4 : (wide + chip < 4.0 ? 2 : 3);
	float bed = 4.0 + floor(hash(vec2(i, 5.1)) * 6.0) + floor(into * (hash(vec2(i, 1.7)) - 0.5) * 0.5);
	if (pick > 0.2) {
		if (up >= bed && up < bed + 1.0 + float(chip > 0.0)) {
			grown = pick > 0.62 && into > 0.0;
			tone += 1;
		} else if (up >= bed - 1.0 && up < bed) {
			tone = 1;
		} else if (up < bed) {
			tone -= int(pick > 0.5);
		}
	}
	return tone - int(up < 2.0) - int(pick > 0.8);
}

// The rock over the ground's pixel at map pixel `p` (`px` its place in the
// plane), `base` its colour as shown; `shade` how dark the ground under it
// lies, 0 to 1. `snowed`: snow lies over its back, stones and all; `green`:
// grass grows there (in the ash it stood in a row like a line of writing).
int cliff_at(vec2 p, vec2 px, bool snowed, bool green, inout vec3 base, out float shade) {
	shade = 0.0;
	float near = rock_read(p);
	if (near <= 0.0) {
		return CLIFF_NONE;
	}
	vec2 down = vec2(0.0, CLIFF_FACE);
	if (near >= 1.0 && rock_read(p + down) >= 1.0) {
		return CLIFF_TOP;
	}
	vec2 bent = p + (vec2(value_noise(px / CLIFF_BENDS + 5.7), value_noise(px / CLIFF_BENDS + 87.1)) - 0.5) * 2.0 * CLIFF_WANDER;
	float inside = in_rock(bent);
	bool wet = texture(water_map, (p - mask_origin + vec2(0.0, inside + 6.0)) / map_pixels).r > 0.4;
	// Whether it looks south here: the rock rises behind the pixel.
	bool front = in_rock(bent - vec2(0.0, 5.0)) > inside + 2.0;
	// What fell from it, at its foot and out over the ground.
	if (front && inside > -CLIFF_FALLEN && inside < 3.5) {
		float slot = floor(px.x / 10.0);
		float fell = hash(vec2(slot, 13.7));
		if (fell > 0.45) {
			vec2 half_stone = vec2(1.6 + floor(fell * 7.0 - 3.1), 1.4 + floor(hash(vec2(slot, 4.6)) * 1.8));
			vec2 off = vec2(px.x - slot * 10.0 - 4.0 - floor(hash(vec2(slot, 9.2)) * 3.0), -inside - floor(hash(vec2(slot, 6.4)) * 3.0) + 1.0) / half_stone;
			if (dot(off, off) < 1.0) {
				float turned = off.y * 1.3 + off.x * 0.7;
				base = INK_STONE[(turned < -0.8 ? 5 : (turned < -0.1 ? 4 : (turned < 0.55 ? 3 : 1))) - int(wet)];
				return CLIFF_ROCK;
			}
		}
	}
	if (inside < 0.0) {
		shade = front && inside > -2.0 ? 1.0 : 0.0;
		return CLIFF_NONE;
	}
	float below = in_rock(bent + down);
	float east = rock_read(p + vec2(3.0, 0.0)) - rock_read(p - vec2(3.0, 0.0));
	if (below >= 0.0) {
		float south = rock_read(p + vec2(0.0, 3.0)) - rock_read(p - vec2(0.0, 3.0));
		if (abs(east) < 0.03 && south <= 0.0 || south < -abs(east)) {
			return CLIFF_TOP;
		}
		if (south > 0.3 * abs(east)) {
			// The plateau's back, seen from above: no face to see, but the
			// stones it wore down to, one here and two there, and between them
			// the grass nobody treads, standing up over its brow.
			vec2 square = floor(px / CLIFF_BROW);
			vec4 dice = vec4(hash(square + 21.3), hash(square + 4.6), hash(square + 9.1), hash(square + 57.7));
			vec2 off = px - (square + 0.5) * CLIFF_BROW - floor(dice.xy * 5.0 - 2.0);
			float sunk = in_rock(bent - off);
			off = (off + vec2(off.y * (dice.z - 0.5), 0.0)) / (vec2(1.8, 1.5) + floor(dice.zw * vec2(3.99, 2.99)) * 0.7);
			if (!snowed && sunk > 0.6 && sunk < 4.8 && dot(off, off) < 1.0) {
				float turned = off.y * 1.3 + off.x * 0.7;
				base = INK_STONE[turned < -0.75 ? 5 : (turned < -0.05 ? 4 : (turned < 0.6 ? 3 : 1))];
				return CLIFF_ROCK;
			}
			float tall = floor(hash(vec2(px.x, 2.2)) * 5.4 * smoothstep(0.3, 0.6, value_noise(vec2(px.x / 6.0, 12.9))));
			float down = 3.0 - floor(inside);
			if (!green || tall < 2.0 || down < 0.0 || down >= tall) {
				return CLIFF_TOP;
			}
			base = INK_GRASS[down < 1.0 ? 1 : (down > tall - 2.0 ? 4 : 2)];
			return CLIFF_TURF;
		}
		// Its sides: boulders one over another, no two as tall, as wide, nor
		// standing out as far, each round at its corners and lit from the
		// upper left: in the sun on the west, in the shade on the east.
		float block = floor(px.y / CLIFF_BLOCK);
		float down_it = px.y - block * CLIFF_BLOCK - floor(hash(vec2(block, 7.9)) * 5.0);
		if (down_it < 0.0) {
			block -= 1.0;
			down_it = px.y - block * CLIFF_BLOCK - floor(hash(vec2(block, 7.9)) * 5.0);
		}
		float tall = CLIFF_BLOCK + floor(hash(vec2(block + 1.0, 7.9)) * 5.0) - floor(hash(vec2(block, 7.9)) * 5.0);
		// (The map's red is whole half a cell in: past that it is read from
		// further out.)
		float in_by = inside < 4.0 ? inside : in_rock(bent - vec2(sign(east) * 5.0, 0.0)) + 5.0;
		float across = in_by - floor(hash(vec2(block, 3.7)) * 3.4);
		float wide = 6.0 + floor(hash(vec2(block, 5.3)) * 3.0);
		float ends = min(down_it, tall - 1.0 - down_it);
		if (across < (ends < 1.0 ? 2.0 : (ends < 2.0 ? 1.0 : 0.0))) {
			shade = 1.0;
			return CLIFF_NONE;
		}
		// The turf over its inner edge, by blades.
		float hem = wide - floor(hash(vec2(floor(px.y / 2.0), 8.8)) * 3.9);
		if (across >= hem) {
			if (across >= wide + 1.0) {
				return CLIFF_TOP;
			}
			base = INK_GRASS[across < hem + 1.0 ? 1 : (hash(px + 2.8) > 0.6 ? 3 : 2)];
			return CLIFF_TURF;
		}
		bool sunny = east > 0.0;
		float turned = down_it / tall + (sunny ? across : wide - across) / wide * 0.6;
		int side = turned < 0.34 ? 5 : (turned < 0.72 ? 4 : (turned < 1.12 ? 3 : 2));
		if (down_it >= tall - 1.0) {
			side = 1;
		} else if (hash(vec2(block, 4.2)) > 0.4 && down_it == floor(tall * 0.55) && across > 1.0 && across < wide - 2.0) {
			side -= 2;
		}
		base = INK_STONE[max(side - (sunny ? 0 : 2), 0)];
		return CLIFF_ROCK;
	}
	// How high up the face the pixel stands, from its foot, and down from its
	// crest.
	float up = inside < 4.5 ? inside : CLIFF_FACE + below;
	float from_top = CLIFF_FACE - up;
	// Its turf hangs over it by blades, here and there in a long tuft.
	float blade = 2.0 + floor(hash(vec2(px.x, 9.4)) * 2.2);
	float tuft = floor(px.x / 27.0);
	if (hash(vec2(tuft, 5.8)) > 0.45) {
		float off = abs(px.x - tuft * 27.0 - 6.0 - floor(hash(vec2(tuft, 2.4)) * 15.0));
		blade = max(blade, floor(7.0 - off + hash(vec2(px.x, 7.7)) * 2.0));
	}
	if (from_top < blade) {
		float sunny = value_noise(vec2(px.x / 4.0, 3.1));
		base = INK_GRASS[from_top < 1.0 ? (sunny > 0.72 ? 4 : (sunny > 0.4 ? 3 : 2)) : (from_top > blade - 1.0 ? 1 : 2)];
		return CLIFF_TURF;
	}
	bool grown;
	int tone = cliff_face(px.x, up, grown);
	if (from_top < blade + 1.0) {
		// Under the turf's hem.
		tone = 1;
	} else if (grown) {
		base = INK_GRASS[hash(px) > 0.5 ? 3 : 2];
		return CLIFF_TURF;
	}
	// A shoulder turned from the sun, and rock the water wets, a tone down.
	tone -= int(east < -0.12) + int(wet && up < 5.0);
	base = INK_STONE[clamp(tone, 0, 5)];
	return CLIFF_ROCK;
}
