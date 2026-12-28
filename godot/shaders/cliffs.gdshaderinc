// The rock that walls the maps, in the paintbox: from the rock's own mask
// (KeptGround's rock, `rock_plan`, a cell a texel, from `rock_origin`, a map pixel),
// read smoothly, so a cliff bends off its cells' corners and a slow noise
// wanders it, always inside the cells that stop the hero. It is seen from the
// front: a crest of turf in the sun, hanging over a face of two beds of stone
// with a ledge between them, grass on the ledge, and a foot in the shade with
// what fell from it lying there. Its sides are a dry edge two stones wide, lit
// from the upper left, the turf come over it in places, its back a line of
// tufts and sunk stones. All of it toned after as the land is: under the snow
// its turf is snow, in the Ash it is burnt, and it stands wet where water lies
// at its foot.
//
// Included by region_tint.gdshaderinc after water_bank.gdshaderinc.

#include "res://shaders/paintbox.gdshaderinc"

#ifndef rock_life
uniform bool rock_life = false;
#endif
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
// How far apart its buttresses stand, near enough, and how long the stones of
// its sides are, in pixels; how wide those two rows are at most.
const float CLIFF_BUTTRESS = 11.0;
const float CLIFF_BLOCK = 9.0;
const float CLIFF_SIDE = 12.0;
// The mask is whole half a cell in: how much further out a pixel past that is
// read, in pixels.
const float CLIFF_DEEP = 9.0;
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

// Where stone `i` of a side's outer row (0) or its inner one (1) begins, down
// the plane: none as long as the next, no joint across both.
float side_from(float i, float row) {
	return i * CLIFF_BLOCK + floor(hash(vec2(i, 7.9 + row)) * 5.0) - row * 4.0;
}

// The rock's side at the plane's row `y`, `in_by` pixels in from its edge, the
// land outside on its west if `west`: two rows of stones, each round at its
// corners and lit from the upper left, one gone here and there, those on the
// east in the shade. `shade` as cliff_at has it.
int cliff_side(float y, float in_by, bool west, inout vec3 base, inout float shade) {
	// The whole of it wanders in and out, a course at a time.
	in_by -= floor(value_noise(vec2(y / 15.0, 7.3)) * 3.99);
	float outer = floor(y / CLIFF_BLOCK);
	outer -= float(y < side_from(outer, 0.0));
	float inner = floor((y + 4.0) / CLIFF_BLOCK);
	inner -= float(y < side_from(inner, 1.0));
	float stands = floor(hash(vec2(outer, 3.7)) * 3.4);
	float middle = 5.0 + floor(hash(vec2(outer, 5.3)) * 2.99);
	float wide = CLIFF_SIDE - floor(hash(vec2(inner, 2.2)) * 2.99);
	// The turf hangs over its inner edge by blades, and in places has come over
	// most of it.
	float over = value_noise(vec2(y / 11.0, 61.7));
	float hem = wide - floor(hash(vec2(floor(y / 2.0), 8.8)) * 2.9) - floor(max(over - 0.62, 0.0) * 24.0);
	if (in_by >= wide + 1.0) {
		return CLIFF_TOP;
	}
	bool gone = hash(vec2(outer, 11.3)) > 0.86;
	if (in_by >= hem && (in_by >= stands || gone)) {
		base = INK_GRASS[in_by < hem + 1.0 ? 1 : (hash(vec2(in_by, floor(y / 3.0)) + 2.8) > 0.7 ? 3 : 2)];
		return CLIFF_TURF;
	}
	bool out_row = in_by < middle;
	float i = out_row ? outer : inner;
	float row = out_row ? 0.0 : 1.0;
	float from = side_from(i, row);
	float tall = side_from(i + 1.0, row) - from;
	float down_it = y - from;
	float ends = min(down_it, tall - 1.0 - down_it);
	if (out_row && (gone || in_by < stands || (in_by < stands + 2.0 && in_by + ends < stands + 2.0))) {
		// The ground beside it, dark where a stone keeps the sun off.
		shade = float(in_by >= stands - (west || down_it < 2.0 ? 1.0 : 2.0));
		return CLIFF_NONE;
	}
	float room = out_row ? middle - stands : wide - middle;
	float into = in_by - (out_row ? stands : middle);
	float left = west ? into : room - 1.0 - into;
	if (ends < 0.5 && down_it > 0.0 || left > room - 1.5 || ends + min(left, room - 2.0 - left) < 1.0) {
		base = INK_STONE[west && out_row ? 1 : 0];
		return CLIFF_ROCK;
	}
	float turned = down_it / tall + left / room * 0.7;
	int tone = turned < 0.45 ? 5 : (turned < 0.95 ? 4 : (turned < 1.35 ? 3 : 2));
	tone -= int(hash(vec2(i, 4.2 + row)) > 0.7) + (west ? 0 : (out_row ? 2 : 1));
	base = INK_STONE[max(tone, 1)];
	return CLIFF_ROCK;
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
	vec2 beside = vec2(CLIFF_DEEP, 0.0);
	if (near >= 1.0 && rock_read(p + down) >= 1.0 && rock_read(p + beside) >= 1.0 && rock_read(p - beside) >= 1.0) {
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
	// Which way its edge looks, read at the edge itself from deep in it.
	const vec2 REACH = vec2(3.0, 0.0);
	vec2 edge = near < 1.0 ? p : p - beside * sign(rock_read(p + beside) - rock_read(p - beside));
	float east = rock_read(edge + REACH) - rock_read(edge - REACH);
	if (inside < 0.0) {
		shade = front && inside > -2.0 ? 1.0 : 0.0;
		// A stone fallen from its side here and there, by its foot.
		float slot = floor(px.y / 43.0);
		float fell = hash(vec2(slot, 19.4));
		if (!front && abs(east) > 0.2 && fell > 0.5) {
			float big = floor(fell * 6.0 - 3.0);
			vec2 off = vec2((-inside - 2.0 - big) * sign(-east), px.y - slot * 43.0 - 5.0 - floor(hash(vec2(slot, 3.3)) * 32.0)) / vec2(1.6 + big * 0.7, 1.4 + big * 0.5);
			if (dot(off, off) < 1.0) {
				float turned = off.y * 1.2 + off.x * 0.8;
				base = INK_STONE[(turned < -0.5 ? 4 : (turned < 0.4 ? 3 : 1)) + int(east > 0.0)];
				return CLIFF_ROCK;
			}
			off -= vec2(0.4, 0.5);
			shade = float(dot(off, off) < 1.0);
		}
		return CLIFF_NONE;
	}
	float below = in_rock(bent + down);
	if (below >= 0.0) {
		// (Read from further: a step of its back has no side of its own, and a
		// stone lay alone on the plateau by each.)
		float south = rock_read(edge + beside.yx) - rock_read(edge - beside.yx);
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
		float in_by = inside < 4.0 ? inside : in_rock(bent - sign(east) * beside) + CLIFF_DEEP;
		return cliff_side(px.y, floor(in_by), east > 0.0, base, shade);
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
