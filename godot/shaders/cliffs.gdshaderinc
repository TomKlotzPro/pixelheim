// The rock that walls the maps, cut by our own hand in the boulders' planes
// (tools/hand/crags.py, on the land's sheet, a code a pixel) and laid from the
// rock's own mask (KeptGround's rock, `rock_plan`, a cell a texel, from
// `rock_origin`, a map pixel), read smoothly, so a cliff bends off its cells'
// corners and a slow noise wanders it, always inside the cells that stop the
// hero. A face is seen from the front, its beds standing up through the turf
// that hangs over them, what fell from it lying at its foot; an edge that runs
// away is stones on end, in the sun on its west, out of it on its east; its
// back a few stones worn down to the grass. A cell of rock with none on both
// its sides is a boulder by itself, whole.
//
// Included by region_tint.gdshaderinc after meadow.gdshaderinc.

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
// The tone of a ledge in the light, where snow lies.
const int CLIFF_LEDGE = 6;

// How far a cliff's edge wanders either way inside its cells, over how many
// pixels; and how far back its face stands from them in places.
const float CLIFF_WANDER = 2.0;
const float CLIFF_BENDS = 21.0;
const float CLIFF_BAYS = 7.0;
// How much closer to its cells' corners it is cut than the mask lies.
const float CLIFF_CLOSE = 2.0;
// The night's blue on its stone, that is blue enough already.
const vec3 CLIFF_NIGHT = vec3(0.92, 0.88, 0.72);

// Where crags.py's drawings lie on the land's sheet: a face of CRAG_HIGH rows,
// its foot on row CRAG_FOOT, its lip on CRAG_LIP; under it the boulders, each
// CRAG_OVER pixels over its cell; the back, CRAG_BACK rows in; and the sides,
// CRAG_BESIDE pixels of the land by them, then CRAG_DEEP in, the west's red,
// the east's green.
const ivec2 CRAGS = ivec2(512, 256);
const float CRAG_LONG = 768.0;
const int CRAG_HIGH = 24;
const int CRAG_FOOT = 18;
const int CRAG_LIP = 5;
const int CRAG_OVER = 4;
const int CRAG_BROW = 44;
const int CRAG_BACK = 8;
const int CRAG_SIDES = 64;
const float CRAG_TALL = 192.0;
const int CRAG_BESIDE = 4;
const int CRAG_DEEP = 16;
// Its codes: nothing, the tones of stone from 1, the land in its shade, the
// tones of grass.
const int CRAG_SHADE = 8;
const int CRAG_GRASS = 9;

float rock_read(vec2 p) {
	return plan_read(rock_plan, (p - rock_origin) / rock_pixels).r;
}

// Whether the map pixel `p`, once bent, lies in the rock as it is drawn (0 and
// up): its corners cut close, a step of its edge a block come forward, where
// read as it lies a face ran in waves from one to the next.
float in_rock(vec2 p) {
	vec2 at = (p - rock_origin) / CELL - 0.5;
	vec2 near = clamp((fract(at) - 0.5) * CLIFF_CLOSE + 0.5, 0.0, 1.0);
	return (rock_read(rock_origin + (floor(at) + near + 0.5) * CELL) - 0.5) * CELL / CLIFF_CLOSE - CLIFF_WANDER;
}

// How many pixels on from `p`, `way`, are rock as it is (`kept` 1), or land as
// it is (-1): twice `most` less one at the most.
float rock_run(vec2 p, vec2 way, float kept, float most) {
	float run = 0.0;
	for (float far = most; far > 0.5; far *= 0.5) {
		run += in_rock(p + way * (run + far)) * kept >= 0.0 ? far : 0.0;
	}
	return run;
}

int crag(int x, int y, int channel) {
	return int(texelFetch(land_sheet, CRAGS + ivec2(x, y), 0)[channel] * 255.0 + 0.5) / LAND_CODE;
}

int crag_along(float x, int row) {
	int at = int(mod(x, CRAG_LONG));
	return crag(at & 255, row, at >> 8);
}

// The rock over the ground's pixel at map pixel `p` (`px` its place in the
// plane), the `tone` of its stone or its turf; `shade` how dark the ground
// under it lies, 0 to 1, and `off` how many pixels before it or beside it, 7
// at the most.
int cliff_at(vec2 p, vec2 px, out int tone, out float shade, out float off) {
	tone = 0;
	shade = 0.0;
	off = 7.0;
	int code = 0;
	bool top = false;
	// A boulder by itself, the nearer over the farther.
	ivec2 cell = ivec2(floor((p - rock_origin) / CELL));
	ivec2 within = ivec2(px) & ivec2(15);
	for (int i = 1; i >= 0 && code == 0; i--) {
		int row = within.y + CRAG_OVER - i * 16;
		if (row >= 0 && texelFetch(plans, ivec2(rock_plan.xy) + cell + ivec2(0, i), 0).b > 0.5) {
			code = crag(int(hash(floor(px / CELL) + vec2(0.0, float(i))) * 15.99) * 16 + within.x, CRAG_HIGH + row, 0);
		}
	}
	float near = code == 0 ? rock_read(p) : 0.0;
	if (near >= 1.0 && rock_read(p + vec2(0.0, 20.0)) >= 1.0 && rock_read(p - vec2(0.0, 8.0)) >= 1.0 && rock_read(p + vec2(CELL, 0.0)) >= 1.0 && rock_read(p - vec2(CELL, 0.0)) >= 1.0) {
		return CLIFF_TOP;
	}
	if (near > 0.0) {
		vec2 bent = p + (vec2(value_noise(vec2(px.y / CLIFF_BENDS, 5.7)), value_noise(vec2(px.x / CLIFF_BENDS, 87.1))) - 0.5) * 2.0 * CLIFF_WANDER;
		float kept = in_rock(bent) >= 0.0 ? 1.0 : -1.0;
		// From its foot up the face, or under 0, out over the land before it.
		float foot = kept * rock_run(bent, vec2(0.0, kept), kept, kept > 0.0 ? 16.0 : 4.0) + min(kept, 0.0);
		// (Water comes right up to it: asked at its foot, one answer a column, or
		// its upper rows slid down over the lower.)
		float dry = 1.0 - min(texture(water_map, (p - mask_origin + vec2(0.0, foot + 8.0)) / map_pixels).r * 2.0, 1.0);
		float back = floor(value_noise(vec2(px.x / 27.0, 31.3)) * CLIFF_BAYS * dry);
		vec2 bay = bent + vec2(0.0, back);
		if (kept < 0.0 && in_rock(bay) >= 0.0) {
			return CLIFF_NONE;
		}
		foot -= back;
		top = foot >= 0.0;
		kept = top ? 1.0 : -1.0;
		float west = rock_run(bay, vec2(-kept, 0.0), kept, top ? 8.0 : 4.0);
		float east = rock_run(bay, vec2(kept, 0.0), kept, top ? 8.0 : 4.0);
		float side = min(west, east);
		off = top ? 0.0 : min(-foot - 1.0, side);
		// It is round at its two ends, low at the last and up to its lip some
		// pixels in.
		float turn = top ? max(5.0 - side, 0.0) : 0.0;
		float stands = 14.0 - 0.4 * turn * turn;
		int row = CRAG_FOOT - int(foot);
		if (row >= 0 && row < CRAG_HIGH && (turn <= 0.0 || (foot < stands && foot >= turn - 4.0))) {
			code = crag_along(px.x, row);
			if (top && code > 1 && code < CRAG_SHADE - 1) {
				// It ends in the dark, turns from the sun on its east, and is dark
				// where the water wets it.
				bool wet = foot < 5.0 && texture(water_map, (p - mask_origin + vec2(0.0, foot + 6.0)) / map_pixels).r > 0.4;
				code = side < 1.0 ? 1 : max(code - int(east < 6.0) - int(wet), 1);
			} else if (turn > 0.0 && code > CRAG_SHADE) {
				code = foot >= stands - 1.0 ? CLIFF_LEDGE : 4;
			}
		}
		if (code == 0 && side < (top ? 15.0 : 3.0)) {
			code = crag(CRAG_BESIDE + (top ? int(side) : -1 - int(side)), CRAG_SIDES + int(mod(px.y, CRAG_TALL)), west <= east ? 0 : 1);
		}
		if (code == 0 && top) {
			int back = int(rock_run(bent, vec2(0.0, -1.0), 1.0, 4.0));
			code = back < CRAG_BACK - 1 ? crag_along(px.x, CRAG_BROW + back) : 0;
		}
	}
	if (code == 0 || code == CRAG_SHADE) {
		shade = float(code == CRAG_SHADE);
		return top ? CLIFF_TOP : CLIFF_NONE;
	}
	tone = code < CRAG_SHADE ? code - 1 : code - CRAG_GRASS;
	return code < CRAG_SHADE ? CLIFF_ROCK : CLIFF_TURF;
}

// The ink of cliff_at's `rock` and `tone` in its country (`hue` the region's,
// `toned` whether it has one): the stone the fire went over is the burnt
// boulders', and what hangs over it is the land that lies on it: snow, the
// ash, the grass of its climate and its season.
vec3 cliff_ink(int rock, int tone, vec3 hue, bool toned, vec2 px, vec3 broad, int year) {
	bool snow = toned && tinted(hue, SNOW_TINT);
	if (rock == CLIFF_ROCK && !(snow && tone == CLIFF_LEDGE)) {
		return toned && !snow ? land_ink(LAND_CRAG, min(tone, 5)) : INK_STONE[min(tone, 5)];
	}
	if (snow) {
		return land_ink(LAND_SNOW, clamp(tone + 2, 3, 5));
	}
	return land_ink(toned ? ash_of(px, broad) : (year == SUMMER ? clamp(int(land_climate(px) * 4.0 + 0.5), 0, 4) : LAND_SPRING - 1 + year), tone);
}
