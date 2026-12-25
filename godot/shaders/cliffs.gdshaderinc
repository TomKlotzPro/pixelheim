// The rock that walls the maps, in the paintbox: from the rock's own mask
// (KeptGround's `rock_map`, a cell a texel, from `rock_origin`, a map pixel),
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
uniform sampler2D rock_map : filter_linear, repeat_disable;
uniform vec2 rock_origin = vec2(0.0);
uniform vec2 rock_pixels = vec2(1.0);

// What cliff_at made of a pixel: nothing, the rock (to be toned as the land
// is), its crest (that, and the moon's silver on it), or the plateau's own
// ground.
const int CLIFF_NONE = 0;
const int CLIFF_ROCK = 1;
const int CLIFF_CREST = 2;
const int CLIFF_TOP = 3;

// How tall a face stands, in pixels; how far a cliff's edge wanders either
// way inside its cells, over how many pixels; how far what fell from it lies
// out over the ground.
const float CLIFF_FACE = 14.0;
const float CLIFF_WANDER = 1.5;
const float CLIFF_BENDS = 21.0;
const float CLIFF_FALLEN = 5.0;
// How far apart its buttresses stand, near enough, and how wide its sides
// show, in pixels.
const float CLIFF_BUTTRESS = 11.0;
const float CLIFF_SIDE = 3.0;
// Shade's plain grass, for the plateau's ground where his cliff was drawn.
const vec3 CLIFF_GRASS = vec3(0.5216, 0.651, 0.2627);

float rock_read(vec2 p) {
	return texture(rock_map, (p - rock_origin) / rock_pixels).r;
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
// lies, 0 to 1.
int cliff_at(vec2 p, vec2 px, inout vec3 base, out float shade) {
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
		// The plateau: a rim of rock at its sides, in the sun on the west, a
		// thin crest at its back.
		float ragged = hash(floor(px / 2.0) + 0.7);
		if (abs(east) < 0.12) {
			if (inside < 1.0) {
				// Turf over a stone here and there, no wire drawn along it.
				bool bare = value_noise(vec2(px.x / 7.0, 33.1)) > 0.6;
				base = bare ? INK_STONE[3] : INK_GRASS[1];
				return CLIFF_ROCK;
			}
			if (inside < 2.0 && ragged > 0.45) {
				base = INK_GRASS[3];
				return CLIFF_CREST;
			}
		} else if (inside < CLIFF_SIDE + float(ragged > 0.5)) {
			// In the sun on the west, in the shade on the east, cracked across.
			int side = inside < 1.0 ? 1 : (inside < CLIFF_SIDE - 1.0 ? 3 : 4);
			float crack = hash(vec2(floor((px.y + floor(px.x / 3.0)) / 5.0), 6.6));
			side -= int(crack > 0.6) + int(east < 0.0);
			base = INK_STONE[side];
			return CLIFF_ROCK;
		} else if (inside < CLIFF_SIDE + 2.0 && ragged > 0.35) {
			base = INK_GRASS[east > 0.0 ? 4 : 2];
			return CLIFF_CREST;
		}
		return CLIFF_TOP;
	}
	// How high up the face the pixel stands, from its foot, and down from its
	// crest.
	float up = inside < 4.5 ? inside : CLIFF_FACE + below;
	float from_top = CLIFF_FACE - up;
	// Its turf hangs over it by blades, here and there in a long tuft.
	float blade = 1.0 + floor(hash(vec2(px.x, 9.4)) * 2.6);
	float tuft = floor(px.x / 27.0);
	if (hash(vec2(tuft, 5.8)) > 0.45) {
		float off = abs(px.x - tuft * 27.0 - 6.0 - floor(hash(vec2(tuft, 2.4)) * 15.0));
		blade = max(blade, floor(7.0 - off + hash(vec2(px.x, 7.7)) * 2.0));
	}
	if (from_top < blade) {
		float sunny = hash(vec2(floor(px.x / 2.0), 3.1));
		base = INK_GRASS[from_top < 1.0 ? (sunny > 0.65 ? 4 : 3) : (from_top > blade - 1.0 ? 1 : 2)];
		return from_top < 1.0 ? CLIFF_CREST : CLIFF_ROCK;
	}
	bool grown;
	int tone = cliff_face(px.x, up, grown);
	if (from_top < blade + 1.0) {
		// Under the turf's hem.
		tone = 1;
	} else if (grown) {
		base = INK_GRASS[hash(px) > 0.5 ? 3 : 2];
		return CLIFF_ROCK;
	}
	// A shoulder turned from the sun, and rock the water wets, a tone down.
	tone -= int(east < -0.12) + int(wet && up < 5.0);
	base = INK_STONE[clamp(tone, 0, 5)];
	return CLIFF_ROCK;
}
