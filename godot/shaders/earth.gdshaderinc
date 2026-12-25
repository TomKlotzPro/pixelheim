// The earth people, carts and rain have made, for region_tint.gdshader: the
// roads and the squares, where Shade's dirt was one flat ochre between two
// ruled, dithered rims. How far a pixel lies in from the road's edge is
// worked out from its cells (Earth's mask, `earth_map`: exact, a turn
// rounded outside and filled inside), and everything follows from that: grass
// and earth meet in tongues and blades, the turf throwing a line of shade;
// the earth is soft and dark at the sides, packed pale where feet pass
// (Meadow's land map, blue); a cart's two ruts run round the bends and hold
// the rain's water; and what's trodden in lies in clusters by the sides. A
// few whole tones of one ramp, no dither. Each map its own earth
// (`earth_inks`), blown over the Reach's loam from its edges in.
//
// Included by region_tint.gdshader after meadow.gdshaderinc.

// The tone of every layer follows the road's edge; the ground draws it.
uniform bool earth_life = false;
uniform bool earth_ground = false;
// A cell a texel from cell (-earth_ring, -earth_ring) (Earth.rows).
uniform sampler2D earth_map : filter_nearest, repeat_disable;
uniform float earth_ring = 0.0;
// The map's own earth, palest to deepest, and how many cells in from its
// edges it has covered the loam (0: it is the loam).
uniform vec3 earth_inks[6];
uniform float earth_over = 0.0;
// Country roads grow grass on their crown; the fire's ash trodden in, 0..1.
uniform bool earth_country = true;
uniform float earth_ash = 0.0;

global uniform vec4 ground_wet;

// The Reach's loam, and ash trodden into any earth.
const vec3 LOAM[6] = vec3[6](
	vec3(0.878, 0.773, 0.553),
	vec3(0.816, 0.682, 0.459),
	vec3(0.737, 0.588, 0.388),
	vec3(0.631, 0.482, 0.325),
	vec3(0.494, 0.373, 0.294),
	vec3(0.361, 0.267, 0.267)
);
const vec3 ASHES[6] = vec3[6](
	vec3(0.78, 0.737, 0.686),
	vec3(0.69, 0.639, 0.6),
	vec3(0.584, 0.533, 0.51),
	vec3(0.475, 0.424, 0.42),
	vec3(0.369, 0.325, 0.345),
	vec3(0.247, 0.212, 0.247)
);
// The corner's round, the fill of a turn's inside, and how far past its
// cells a road reaches (Shade's own dirt did, some 5 pixels).
const float EARTH_ROUND = 16.0;
const float EARTH_FILL = 10.0;
const float EARTH_REACH = 4.5;
// How far in from its cells' edge a rut lies: a track's, a road's.
const vec2 RUT_AT = vec2(4.0, 9.0);

vec4 earth_texel(vec2 p) {
	return texelFetch(earth_map, ivec2(floor(p / CELL) + earth_ring), 0);
}

// How far in from its cells' edge the map pixel `p` lies, in pixels (under 0
// outside), at most EARTH_ROUND; and what carts run there (Earth.CART, 0
// none).
vec2 earth_depth(vec2 p) {
	vec4 cell = earth_texel(p);
	if (cell.a < 0.25) {
		return vec2(-EARTH_FILL, 0.0);
	}
	vec2 at = p - floor(p / CELL) * CELL;
	int bits = int(cell.r * 255.0 + 0.5);
	if (cell.a > 0.75) {
		vec4 runs = vec4(ivec4(bits, bits >> 2, bits >> 4, bits >> 6) & 3) * CELL;
		vec2 side = vec2(min(runs.w + at.x, runs.y + CELL - at.x), min(runs.x + at.y, runs.z + CELL - at.y));
		float depth = EARTH_ROUND - length(max(EARTH_ROUND - side, 0.0));
		int corners = int(cell.g * 255.0 + 0.5);
		for (int i = 0; i < 4; i++) {
			if ((corners >> i & 1) == 1) {
				vec2 corner = vec2(i < 2 ? CELL : 0.0, i == 0 || i == 3 ? 0.0 : CELL);
				depth = min(depth, distance(at, corner));
			}
		}
		return vec2(depth, float(int(cell.b * 255.0 + 0.5) & 3));
	}
	vec4 off = vec4(at.y, CELL - at.x, CELL - at.y, at.x);
	vec2 side = vec2(EARTH_FILL);
	float corner_off = EARTH_FILL;
	for (int i = 0; i < 4; i++) {
		if ((bits >> (i * 2) & 1) == 1) {
			side[1 - (i & 1)] = min(side[1 - (i & 1)], off[i]);
		}
		if ((bits >> (i * 2 + 1) & 1) == 1) {
			vec2 corner = vec2(i < 2 ? CELL : 0.0, i == 0 || i == 3 ? 0.0 : CELL);
			corner_off = min(corner_off, distance(at, corner));
		}
	}
	return vec2(max(length(max(EARTH_FILL - side, 0.0)) - EARTH_FILL, -corner_off), 0.0);
}

// The meadow's noise read `size` times finer, moved by `off`.
float earth_noise(vec2 px, float size, float off) {
	return texture(meadow_noise, px * size / (NOISE_TEXEL * 256.0) + off).r - 0.5;
}

// How the road's edge bends at an art pixel of the plane, broad and then in
// tongues, and how far its crown is from growing grass.
vec2 earth_slow(vec2 px) {
	return vec2(earth_noise(px, 3.3, 0.21) * 11.0 + earth_noise(px, 9.0, 0.64) * 8.0 + EARTH_REACH,
		earth_country ? (0.13 - earth_noise(px, 6.0, 0.52)) * 40.0 : 99.0);
}

// The blades at an art pixel: each column of grass reaches up a pixel to
// three, each pair of rows leans one.
vec2 earth_fray(vec2 px) {
	float up = floor(ground_hash(floor(px / vec2(2.0, 24.0)) + 3.5) * 2.99) + floor(ground_hash(vec2(px.x, floor(px.y / 24.0) + 5.5)) * 1.99);
	float lean = floor(ground_hash(floor(px.yx / vec2(2.0, 24.0)) + vec2(7.5, 2.5)) * 2.99) - 1.0;
	return vec2(lean, up);
}

// How far in from the drawn edge an art pixel of the plane lies (under 0:
// grass), the crown between a country road's ruts grown over in patches.
float earth_in(vec2 px, vec2 slow) {
	vec2 depth = earth_depth(px + 0.5 - map_origin + earth_fray(px));
	float in_px = depth.x + slow.x;
	return depth.y > 0.0 ? min(in_px, max(slow.y, RUT_AT[int(depth.y) - 1] + 2.5 - depth.x)) : in_px;
}

// The tone of the earth at an art pixel, 0 the palest: `walked` how packed.
int earth_tone(vec2 px, float walked) {
	float lean = floor(ground_hash(vec2(floor(px.y / 2.0), floor(px.x / 40.0)) + 0.5) * 4.99) - 2.0;
	vec2 at = px + vec2(lean, 0.0);
	float worn = walked + earth_noise(at, 2.6, 0.43) * 1.5 + earth_noise(at, 7.0, 0.09) * 0.7;
	return worn > 0.66 ? 0 : (worn > 0.36 ? 1 : (worn > 0.06 ? 2 : 3));
}

// What lies trodden in, a pebble to a flat stone: STAMP.x pixels by STAMP.y
// each, a row an int, two bits a pixel from the left (0 none, 1 lit, 2 its
// own colour, 3 dark). Four pebbles, two flat stones, a boot's print and a
// hoof's, three straws, two leaves, two bits of char.
const ivec2 STAMP = ivec2(8, 6);
const ivec2 PEBBLES = ivec2(0, 4);
const ivec2 FLATS = ivec2(4, 2);
const ivec2 PRINTS = ivec2(6, 2);
const ivec2 STRAWS = ivec2(8, 3);
const ivec2 LEAVES = ivec2(11, 2);
const ivec2 CHARS = ivec2(13, 2);
const int STAMPS[90] = int[90](
	0, 20, 165, 233, 60, 0,
	0, 0, 4, 57, 60, 0,
	0, 20, 233, 316, 3648, 768,
	0, 336, 10900, 3753, 1020, 0,
	1360, 27284, 43685, 60074, 64171, 16380,
	1364, 10917, 10921, 64170, 65195, 4080,
	0, 60, 60, 40, 60, 0,
	0, 60, 195, 195, 195, 0,
	0, 1, 20, 640, 0, 0,
	64, 16, 4, 8, 0, 0,
	0, 65, 68, 144, 128, 0,
	0, 36, 233, 12, 0, 0,
	0, 4, 57, 8, 0, 0,
	0, 60, 127, 12, 0, 0,
	0, 63, 444, 0, 0, 0
);
const vec3 STONE_INKS[2] = vec3[2](vec3(0.8, 0.757, 0.686), vec3(0.627, 0.58, 0.553));
const vec3 STRAW_INKS[2] = vec3[2](vec3(0.941, 0.831, 0.506), vec3(0.745, 0.58, 0.31));
const vec3 LEAF_INKS[3] = vec3[3](vec3(0.878, 0.604, 0.255), vec3(0.733, 0.388, 0.216), vec3(0.482, 0.251, 0.227));
const vec3 CHAR_INKS[3] = vec3[3](vec3(0.706, 0.682, 0.678), vec3(0.424, 0.384, 0.42), vec3(0.212, 0.173, 0.231));

// The ink at an art pixel of what lies there: at most one of `kinds` a cell
// of `lattice`, in `thick` of its cells, never two alike in a row.
int earth_stamp(vec2 px, vec2 lattice, float salt, ivec2 kinds, float thick) {
	float row = floor(px.y / lattice.y);
	float shift = floor(ground_hash(vec2(row, salt)) * lattice.x);
	vec2 place = vec2(floor((px.x + shift) / lattice.x), row);
	float pick = ground_hash(place + salt);
	if (pick >= thick) {
		return 0;
	}
	vec2 stray = floor(vec2(ground_hash(place + salt + 17.5), ground_hash(place + salt + 41.5)) * (lattice - vec2(STAMP) + 0.99));
	ivec2 at = ivec2(vec2(px.x + shift, px.y) - place * lattice - stray);
	if (at.x < 0 || at.y < 0 || at.x >= STAMP.x || at.y >= STAMP.y) {
		return 0;
	}
	float which = fract(pick * 91.7) * float(kinds.y);
	if (fract(which) < 0.5) {
		at.x = STAMP.x - 1 - at.x;
	}
	return (STAMPS[(kinds.x + int(which)) * STAMP.y + at.y] >> (at.x * 2)) & 3;
}

// Which earth lies at an art pixel: ash trodden in, the map's own, or loam.
vec3 earth_ink(int tone, vec2 px, float ash) {
	if (ash + earth_noise(px, 5.0, 0.87) * 0.9 + earth_noise(px, 14.0, 0.11) * 0.4 > 0.5) {
		return ASHES[tone];
	}
	if (earth_over > 0.0) {
		vec2 inside = min(px - map_origin, map_pixels + 2.0 * mask_origin - (px - map_origin));
		float over = min(inside.x, inside.y) / CELL / earth_over;
		if (over + earth_noise(px, 4.0, 0.71) * 1.4 > 0.5) {
			return earth_inks[tone];
		}
	}
	return LOAM[tone];
}

// The earth at an art pixel of the plane, in from the edge that `slow`
// bends (earth_slow).
vec3 earth_at(vec2 px, vec2 slow) {
	vec2 p = px + 0.5 - map_origin;
	int trod = int(earth_texel(p).b * 255.0 + 0.5);
	vec4 land = texture(meadow_map, (p - meadow_origin) / meadow_pixels);
	float depth = earth_in(px, slow);
	float side = 1.0 - smoothstep(2.0, 11.0, depth);
	float walked = land.b * 0.85 - 0.3 * side;
	int tone = earth_tone(px, walked);
	// A packed patch stands a hair over the softer earth under it.
	if (tone < 3 && earth_tone(px - vec2(0.0, 1.0), walked) < tone && ground_hash(px + 2.5) < 0.7) {
		tone += 1;
	}
	float ash = max(earth_ash, land.a) * (0.6 + 0.4 * side);
	int cart = trod & 3;
	bool wet = false;
	if (cart > 0) {
		float line = RUT_AT[cart - 1] + earth_noise(px, 5.0, 0.33) * 5.0;
		bool rut = abs(earth_depth(p).x - line) < 1.5;
		bool wall = abs(earth_depth(p - 1.0).x - line) >= 1.5;
		float holds = earth_noise(px, 4.0, 0.77);
		if (holds > -0.1) {
			if (rut) {
				tone = wall ? 4 : 3;
				wet = !wall && holds + 0.35 * pow(ground_wet.y, 0.4) > 0.3;
			} else if (!wall) {
				tone = max(tone - 1, 0);
			}
		} else if (rut) {
			tone = min(tone + 1, 3);
		}
	}
	// The turf's line of shade, under the grass and beside it.
	if (earth_in(px - vec2(0.0, 1.0), slow) <= 0.0) {
		return earth_ink(4, px, ash);
	}
	if (earth_in(px - vec2(0.0, 2.0), slow) <= 0.0 || earth_in(px - vec2(1.0, 0.0), slow) <= 0.0) {
		tone = max(tone, 3);
	}
	if (wet && ground_wet.y > 0.0) {
		return vec3(0.44, 0.53, 0.67) * mix(1.0, 0.3, ground_wet.w);
	}
	float heap = earth_noise(px, 6.0, 0.58);
	int ink = earth_stamp(px, vec2(13.0, 9.0), 3.5, PEBBLES, (0.06 + 0.5 * side) * clamp(heap * 5.0, 0.0, 1.0));
	if (ink == 0) {
		ink = earth_stamp(px, vec2(61.0, 37.0), 8.5, FLATS, 0.3);
	}
	if (ink > 0) {
		return ink == 3 ? earth_ink(4, px, ash) : STONE_INKS[ink - 1];
	}
	int litter = (trod >> 2) & 3;
	if (litter > 0) {
		ink = earth_stamp(px, vec2(10.0, 8.0), 5.5, litter == 1 ? STRAWS : LEAVES, 0.4);
		if (ink > 0) {
			return litter == 1 ? STRAW_INKS[ink - 1] : LEAF_INKS[ink - 1];
		}
	}
	if (ash > 0.2) {
		ink = earth_stamp(px, vec2(17.0, 11.0), 6.5, CHARS, ash * 0.5);
		if (ink > 0) {
			return CHAR_INKS[ink - 1];
		}
	}
	ink = earth_stamp(px, vec2(12.0, 9.0), 7.5, PRINTS, 0.5 * clamp(-heap * 5.0, 0.0, 1.0));
	if (ink > 0) {
		tone = clamp(tone + (ink == 3 ? 1 : -1), 0, 4);
	}
	return earth_ink(tone, px, ash);
}

// What an art pixel's tone is read from (region_tint's region_tone): where
// the road's edge puts it on the other side from its cell, the nearest cell
// there. `texel` the cell read in the masks, `off` theirs from the map's.
vec2 earth_toned(vec2 texel, vec2 px, vec2 off) {
	vec2 cell = texel + off / CELL;
	vec4 here = earth_texel(cell * CELL);
	if (here.a < 0.25) {
		return texel;
	}
	bool road = earth_in(px, earth_slow(px)) > 0.0;
	if (road == here.a > 0.75) {
		return texel;
	}
	vec2 p = px + 0.5 - map_origin;
	float nearest = 1e9;
	vec2 picked = texel;
	for (int i = 0; i < 9; i++) {
		vec2 step = vec2(float(i % 3), float(i / 3)) - 1.0;
		vec2 corner = floor(cell + step) * CELL;
		float away = distance(p, clamp(p, corner, corner + CELL));
		if (away < nearest && road == earth_texel(corner + 1.0).a > 0.75) {
			nearest = away;
			picked = texel + step;
		}
	}
	return picked;
}
