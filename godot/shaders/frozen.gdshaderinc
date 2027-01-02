// The ice's look, wherever it lies (PIX-255, PIX-398): shaders/frozen.gdshader
// draws it over the ice cave's floors, region_tint.gdshaderinc over the ground
// in the open air (the Frostgate's lake). The mask has a texel a cell, white
// where the ice is, read smoothly so the shore runs between the cells, and a
// slow noise bends it off the grid as region_tint's edges are.
// The ice is pale and flat, what lies under it a ghost, bluer where it lies
// deep; thin cracks run between its plates here and there; a lip of deeper
// blue rims it, and frost creeps a little way out past it, thinning pixel by
// pixel; the wind has laid a little snow in along it. Flat tones of the
// paintbox, that meet in level strokes. A few reflections lie on its
// polish, and now and then a glint catches the light and goes out. All of it
// in whole pixels of the art, so it reads as drawn, not smudged.
// The shader including it gives hash(vec2), value_noise(vec2) and world_time.

#include "res://shaders/paintbox.gdshaderinc"

const float ICE_CELL = 16.0;
// How far the shore wanders off the grid, in pixels, and how wide its bends.
const float ICE_SHORE_WANDER = 7.0;
const float ICE_SHORE_BENDS = 1.3;
// The ice map reads 0.5 on the shore; frost reaches out past it to HALO,
// and the ice's lip runs in to LIP.
const float ICE_HALO = 0.36;
const float ICE_LIP = 0.56;
const vec3 ICE_LIP_TONE = vec3(0.68, 0.8, 0.94);
// The ice's plates, about this many pixels across, and how much of it is
// cracked between them.
const float ICE_PLATE = 30.0;
const float ICE_CRACKED = 0.36;
// A reflection: a few parallel dashes in one patch of this many pixels in
// so many.
const float ICE_PATCH = 26.0;
const float ICE_REFLECTED = 0.82;

// Sin-free (a fract-of-multiply hash): a sin hash lost precision on the GPU
// over the open lake's large coordinates and laid its cracks in long straight
// crosses (PIX-398's review).
vec2 ice_hash2(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

// How far `p` lies from the nearest edge between the plates (a Voronoi of
// one point a unit cell), in cells.
float ice_plate_edge(vec2 p) {
	vec2 n = floor(p);
	vec2 f = fract(p);
	vec2 nearest_cell = vec2(0.0);
	vec2 nearest = vec2(8.0);
	float best = 8.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 r = g + ice_hash2(n + g) * 0.8 + 0.1 - f;
			float d = dot(r, r);
			if (d < best) {
				best = d;
				nearest = r;
				nearest_cell = g;
			}
		}
	}
	float edge = 8.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = nearest_cell + vec2(float(i), float(j));
			vec2 r = g + ice_hash2(n + g) * 0.8 + 0.1 - f;
			if (dot(nearest - r, nearest - r) > 0.0001) {
				edge = min(edge, dot(0.5 * (nearest + r), normalize(r - nearest)));
			}
		}
	}
	return edge;
}

// Where the ice mask is read for the art pixel `px` (its centre): bent off
// the grid by a slow noise, so the shore wanders between the cells.
vec2 ice_shore_at(vec2 px) {
	vec2 cells = floor(px / 2.0) * 2.0 / ICE_CELL / ICE_SHORE_BENDS;
	vec2 bend = vec2(value_noise(cells), value_noise(cells + 17.3)) - 0.5;
	return px + bend * 2.0 * ICE_SHORE_WANDER;
}

// `ice` with its glints: a small cross of light that catches and goes out.
vec3 ice_glint(vec3 ice, vec2 px) {
	vec2 spot = floor(px / 7.0);
	float beat = floor(world_time * 0.7 + hash(spot) * 13.0);
	if (hash(spot + beat * 7.31) > 0.993) {
		vec2 at = mod(floor(px), 7.0) - 3.0;
		float off = abs(at.x) + abs(at.y);
		if ((at.x == 0.0 || at.y == 0.0) && off <= 2.0) {
			return mix(ice, vec3(1.0), off < 0.5 ? 0.9 : 0.5);
		}
	}
	return ice;
}

// The ice over `base` (display colours) at the art pixel `px`, `reach` the
// mask read at ice_shore_at(px), its body toned by `tone` (the snow under
// the open air's is bright, its ghost all but white): the colour, its alpha
// 0 where neither the ice nor its frost lies.
vec4 ice_over(vec3 base, vec2 px, float reach, vec3 tone) {
	if (reach < ICE_HALO) {
		return vec4(base, 0.0);
	}
	if (reach < 0.5) {
		// Frost by the shore, thinning out.
		float out_to = (reach - ICE_HALO) / (0.5 - ICE_HALO);
		if (out_to * out_to < hash(floor(px) + 0.6)) {
			return vec4(base, 0.0);
		}
		return vec4(mix(base, INK_ICE[4], 0.32), 1.0);
	}
	// Pale, flat ice, bluer where it lies deep and whiter where the snow has
	// blown over it, what lies under it only a ghost.
	float stroke = value_noise(vec2(px.x / 23.0, floor(px.y) / 3.0) + 11.4) - 0.5;
	float depth = value_noise(px / 44.0 + 3.7) + stroke * 0.22;
	float blown = value_noise(px / vec2(38.0, 17.0) + 27.3) + stroke * 0.3 + (0.62 - min(reach, 0.62)) * 2.2;
	vec3 ice = blown > 0.8 ? INK_ICE[4] : (depth > 0.6 ? mix(INK_ICE[2], INK_ICE[3], 0.35) : INK_ICE[3]);
	float luma = dot(base, vec3(0.299, 0.587, 0.114));
	ice *= (0.92 + 0.2 * luma) * tone;
	// Thin cracks between its plates, across some of it, broken off along
	// their way.
	if (value_noise(px / 70.0 + 9.1) > 1.0 - ICE_CRACKED && value_noise(px / 11.0 + 5.3) > 0.3
			&& ice_plate_edge(px / ICE_PLATE) * ICE_PLATE < 0.7) {
		ice = INK_ICE[1];
	}
	if (reach < ICE_LIP) {
		ice *= ICE_LIP_TONE;
	}
	// A reflection on its polish, here and there: two or three short
	// parallel dashes rising to the right.
	vec2 patch = floor(px / ICE_PATCH);
	if (hash(patch + 3.1) > ICE_REFLECTED) {
		vec2 q = floor(px) - patch * ICE_PATCH - floor(vec2(hash(patch + 5.7) * 8.0 + 2.0, hash(patch + 9.2) * 6.0 + 16.0));
		float run = 4.0 + floor(hash(patch + 1.3) * 5.0);
		for (int line = 0; line < 3; line++) {
			float x = q.x - float(line) * 3.0;
			float along = run - float(line) * 2.0;
			if (along > 1.0 && x >= 0.0 && x < along && q.y == -x) {
				ice = INK_ICE[5];
			}
		}
	}
	return vec4(ice_glint(ice, px), 1.0);
}

// The open lake's own (region_tint): where the wind has swept it bare one looks
// down into its dark water. What is swept lies well off the shore, in this much
// of it; its great cracks are white there and go down, and the breath of
// whatever is under it has frozen on its way up, some of it in so many squares.
const vec2 DEEP_ICE = vec2(0.4, 0.56);
const float DEEP_PLATE = 62.0;
const vec2 DEEP_BREATH = vec2(19.0, 0.84);

vec3 deep_ice(vec3 ice, vec2 px, float reach) {
	float swept = 0.66 * value_noise(px / vec2(104.0, 62.0) + 2.6) + 0.34 * value_noise(px / vec2(34.0, 9.0) + 8.8) - 1.3 * (1.0 - smoothstep(0.5, 1.0, reach));
	if (swept < DEEP_ICE.x) {
		return ice;
	}
	float luma = dot(ice, vec3(0.299, 0.587, 0.114));
	vec3 dark = swept < DEEP_ICE.x + 0.025 ? INK_ICE[2] : (swept < DEEP_ICE.y ? INK_ICE[1] : mix(INK_WATER[1], INK_ICE[1], 0.3));
	vec2 bent = px + 13.0 * vec2(value_noise(px / 19.0 + 6.1), value_noise(px / 19.0 + 47.0)) + 4.0 * vec2(value_noise(px / 5.0), value_noise(px / 5.0 + 23.0));
	float crack = ice_plate_edge(bent / DEEP_PLATE + 4.4) * DEEP_PLATE;
	if (crack < 1.5 && value_noise(px / 26.0 + 31.0) > 0.34) {
		return crack < 0.6 ? INK_ICE[4] : mix(dark, INK_ICE[3], 0.4);
	}
	vec2 square = floor(px / DEEP_BREATH.x);
	float held = hash(square + 41.0);
	if (held > DEEP_BREATH.y) {
		vec2 off = px - 0.5 - square * DEEP_BREATH.x - 9.0;
		for (float i = 0.0; i < 4.0; i++) {
			float wide = 3.6 - i * 0.8;
			float away = length((off - 7.0 * (vec2(hash(square + i), hash(square + i + 9.0)) - 0.5) * min(i, 1.6)) * vec2(1.0, 1.3));
			if (away < wide) {
				return mix(dark, INK_ICE[4], away > wide - 1.1 ? 0.55 : 0.25);
			}
		}
	}
	// What gleams on it gleams on it still.
	return luma > 0.93 ? mix(dark, INK_ICE[4], 0.55) : dark;
}

// Whether what lies on the lake's ice (its snow, its cracks) keeps the sky out
// of it there.
bool ice_marked(vec3 ice, vec2 px, float reach) {
	vec3 deep = deep_ice(ice, px, reach);
	float through = dot(deep, vec3(0.299, 0.587, 0.114));
	return through > 0.87 || (through < 0.5 && deep == ice);
}
