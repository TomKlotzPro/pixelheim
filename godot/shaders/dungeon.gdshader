shader_type canvas_item;
// A dungeon's stone, as its place has worn it (PIX-310, DungeonLook): on its
// floor and walls (and the Medieval Age's floor laid over them), from a mask
// a texel a cell (`cells`: red what the cell is, rock, a wall's top, its
// face or open ground; green how deep the sea lies there; blue how near a
// wall, full in one; alpha how near a room, less the deeper in the rock).
// Past the walls is the rock the rooms were cut in, stone by stone into the
// dark, broken into a cave's walls where nobody built them. Every floor is
// trodden pale and smooth in the middle, grimed toward its walls, in shade
// at their foot, and cracked between its slabs here and there, a lit lip
// under each crack. Then each look:
// 1 the sea cave: rock in place of cut brick, wet and greened at its foot,
//   drops running down it; damp flags by the walls; shallow pools of the
//   sea seeped in, their shore bent off the grid, stone under the shallows,
//   ripples and glints on them, foam at the edge, rings where drops fall;
// 2 the shafts: rock in its strata, veins of copper and iron in its faces
//   that glint now and then; soot and grit underfoot;
// 3 the cellars: damp and moss along the walls' feet, dust drifted by them;
// 4 the ice cave: rime on the walls' tops, icicles off their faces, frost
//   creeping out over the floor from every wall, a glint here and there;
// 5 the Kings' Vault: gold trim along the walls' faces and studs between,
//   the floor polished in long bands of light, a coin dropped by a wall.
// All in whole pixels of the art; a patch's edge thins in the 2px Bayer
// dither the sea and the ice use, over a narrow band, so it reads as drawn,
// never smudged nor a field of checks.

#include "res://shaders/linear.gdshaderinc"
// Light relief carves the CC0 dungeons' stone, the one CC0 stone that reads
// clean carved (PIX-529); every other CC0 tile layer lies flat.
#define RELIEF_OTHER_JOINT RELIEF_JOINT
#include "res://shaders/relief.gdshaderinc"

global uniform float world_time;
uniform sampler2D cells : filter_nearest, repeat_disable;
uniform sampler2D cells_soft : filter_linear, repeat_disable;
uniform vec2 map_pixels;
uniform int look = 0;
// The sea cave's tide (Tide): red its channels, green its always deep water
// (Tide.mask), and how high the sea stands, 0 to 1.
uniform sampler2D tideway : filter_linear, repeat_disable, hint_default_black;
uniform float tide = 0.0;
// The dark round the map (DungeonLayer): only the rock past its edge shows.
uniform bool beyond = false;

varying vec2 world_pos;

const float CELL = 16.0;
const float BAYER[16] = float[16](
	0.0, 8.0, 2.0, 10.0,
	12.0, 4.0, 14.0, 6.0,
	3.0, 11.0, 1.0, 9.0,
	15.0, 7.0, 13.0, 5.0
);
// By look (0 plain stone). The rock past the walls: how much lighter than the
// void's tile it stands beside a room, and how big its stones are, in pixels.
const vec3 ROCK[6] = vec3[6](
	vec3(2.8, 2.8, 2.9), vec3(1.2, 1.8, 2.2), vec3(2.3, 2.1, 2.4),
	vec3(2.5, 2.4, 2.9), vec3(1.9, 2.7, 3.7), vec3(3.3, 2.6, 1.8)
);
const vec2 ROCK_STONE[6] = vec2[6](
	vec2(11.0, 9.0), vec2(12.0, 10.0), vec2(17.0, 8.0),
	vec2(10.0, 8.0), vec2(11.0, 15.0), vec2(16.0, 10.0)
);
// The void's tile (PunyDungeon.VOID).
const float VOID = 0.09;
// How many cells into the rock its stones show (DungeonLook.ROCK_REACH).
const float ROCK_REACH = 4.0;
// What the shade at a wall's foot leaves of the floor; and the dust trodden
// into its joints where people walk, its stone's own colour, paler.
const vec3 SHADE[6] = vec3[6](
	vec3(0.56), vec3(0.42, 0.58, 0.64), vec3(0.6, 0.48, 0.42),
	vec3(0.52, 0.5, 0.62), vec3(0.5, 0.62, 0.8), vec3(0.6, 0.5, 0.44)
);
const vec3 TRODDEN[6] = vec3[6](
	vec3(0.45), vec3(0.27, 0.34, 0.31), vec3(0.44, 0.33, 0.2),
	vec3(0.71, 0.7, 0.62), vec3(0.45, 0.6, 0.68), vec3(0.72, 0.7, 0.58)
);
// The sea's shallows and its deeper water, its foam; ripples' light.
const vec3 SHALLOW = vec3(0.34, 0.62, 0.64);
const vec3 DEEP = vec3(0.14, 0.34, 0.44);
const vec3 FOAM = vec3(0.86, 0.95, 0.94);
const vec3 SHEEN = vec3(0.78, 0.94, 0.96);
// How far a pool's shore wanders off the grid, in pixels, and how wide its
// bends; where on the mask's 0..1 its water begins and its foam ends.
const float SHORE_WANDER = 6.0;
const float SHORE_BENDS = 1.2;
const float SHORE = 0.42;
const float FOAM_TO = 0.48;
// Where its shallows dither into its deeps (DungeonLook.SHALLOWEST lies past
// it: a pool resting in it was one checker of the two, PIX-588).
const float DEEP_FROM = 0.66;
const float DEEP_TO = 0.84;
// A channel's bed at low tide, and the wrack left along its edge; the dark
// water nobody wades.
const vec3 SAND = vec3(0.56, 0.52, 0.42);
const vec3 WRACK = vec3(0.16, 0.27, 0.15);
const vec3 DROWNED = vec3(0.05, 0.15, 0.25);
// Ore in the mine's rock: copper and black iron.
const vec3 COPPER = vec3(0.8, 0.5, 0.26);
const vec3 IRON = vec3(0.44, 0.5, 0.62);
// Moss on the crypt's walls, its dust.
const vec3 MOSS = vec3(0.3, 0.42, 0.3);
const vec3 DUST = vec3(0.8, 0.78, 0.73);
// The ice cave's frost and ice.
const vec3 FROST = vec3(0.9, 0.96, 1.0);
const vec3 ICE = vec3(0.74, 0.88, 0.98);
// The Vault's gold, light, mid and dark.
const vec3 GOLD_LIGHT = vec3(0.98, 0.88, 0.54);
const vec3 GOLD = vec3(0.84, 0.65, 0.33);
const vec3 GOLD_DARK = vec3(0.59, 0.42, 0.23);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

vec2 hash2(vec2 p) {
	return vec2(hash(p), hash(p + 41.7));
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// The nearest of a Voronoi's points to `p` (one a unit cell): its cell (x,
// y) and how far `p` lies from the edge with the next (z), in units.
vec3 voronoi(vec2 p) {
	vec2 n = floor(p);
	vec2 f = fract(p);
	vec2 nearest_cell = vec2(0.0);
	vec2 nearest = vec2(8.0);
	float best = 8.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 r = g + hash2(n + g) * 0.8 + 0.1 - f;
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
			vec2 r = g + hash2(n + g) * 0.8 + 0.1 - f;
			if (dot(nearest - r, nearest - r) > 0.0001) {
				edge = min(edge, dot(0.5 * (nearest + r), normalize(r - nearest)));
			}
		}
	}
	return vec3(n + nearest_cell, edge);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

// Whether `v` has passed `at`, its edge thinned over a narrow band in the
// dither (`th`): patches whole inside, never a field of checks.
bool inside(float v, float at, float th) {
	return smoothstep(at - 0.035, at + 0.035, v) > th;
}

// Whether a crack runs through pixel `px` (the slabs' edges, in some stretches
// of floor, broken off along their way).
bool cracked(vec2 px) {
	if (value_noise(px / 60.0 + 5.0) < 0.64 || value_noise(px / 7.0 + 2.0) < 0.4) {
		return false;
	}
	return voronoi(px / 24.0).z * 24.0 < 0.7;
}

// Rough rock in place of cut brick: stones of about `size` pixels, each its
// own shade, dark between them.
vec3 rock(vec3 c, vec2 px, float size) {
	vec3 stone = voronoi(px / size);
	c *= mix(0.86, 1.08, hash(stone.xy + 3.3));
	if (stone.z * size < 0.65) {
		c *= 0.74;
	}
	return c;
}

// The rock the rooms are cut in: lumps of stone, each in one tone, darker the
// further from a room, until the dark has them. `c` is the void's tile.
vec3 bedrock(vec3 c, vec2 px) {
	vec2 size = ROCK_STONE[look];
	vec2 inland = clamp(px, vec2(0.5 * CELL), map_pixels - 0.5 * CELL);
	if (texture(cells_soft, inland / map_pixels).a < length(px - inland) / (ROCK_REACH * CELL) - 0.2) {
		return c;
	}
	vec3 stone = voronoi(px / size);
	vec2 middle = (stone.xy + hash2(stone.xy) * 0.8 + 0.1) * size;
	inland = clamp(middle, vec2(0.5 * CELL), map_pixels - 0.5 * CELL);
	float near = texture(cells_soft, inland / map_pixels).a - length(middle - inland) / (ROCK_REACH * CELL);
	float tone = floor((near + (hash(stone.xy + 3.3) - 0.5) * 0.3) * 5.0) / 5.0;
	if (tone <= 0.0) {
		return c;
	}
	// Lit on its upper left, its edge there brightest; in shade on its lower
	// right, down into the crack before the next.
	float slope = dot((px - middle) / size, vec2(-0.5, -0.85));
	float lump = slope > 0.2 ? 1.2 : (slope < -0.2 ? 0.74 : 1.0);
	if (stone.z * min(size.x, size.y) < 1.1) {
		lump = slope > 0.05 ? 1.5 : 0.36;
	}
	// The mine's ore runs on through it.
	if (look == 2 && value_noise(px / 9.0 + 40.0) > 0.78 && hash(floor(px)) > 0.62) {
		return mix(c, value_noise(px / 30.0) > 0.5 ? COPPER : IRON, tone * 0.6);
	}
	return c * mix(vec3(1.0), ROCK[look] * lump, tone);
}

// Whether the rock has broken into the outer edge of a cave's wall at `px`
// (never where the ice cave's icicles hang).
bool broken(vec2 px, bool face) {
	if (look == 3 || look == 5 || (look == 4 && face)) {
		return false;
	}
	vec2 bend = vec2(value_noise(px / 7.0), value_noise(px / 7.0 + 17.3)) - 0.5;
	ivec2 cell = clamp(ivec2(floor((px + bend * 10.0) / CELL)), ivec2(0), textureSize(cells, 0) - 1);
	return texelFetch(cells, cell, 0).r < 0.2;
}

// The sea seeped into a cave: `w` how deep it lies (the mask, read smoothly
// and bent off the grid). The colour of `c` (the stone) under it.
vec3 sea(vec3 c, vec2 px, float w, float th) {
	float luma = dot(c, vec3(0.299, 0.587, 0.114));
	if (w < FOAM_TO) {
		// A rim of foam at the edge, lapping: a pixel of it goes and comes.
		float lap = hash(floor(px) + floor(world_time * 1.4 + hash(floor(px / 3.0)) * 5.0) * 3.1);
		return lap > 0.22 ? FOAM : mix(c, SHALLOW, 0.55);
	}
	bool deep = smoothstep(DEEP_FROM, DEEP_TO, w) > th;
	vec3 water = deep ? mix(c * 0.45, DEEP, 0.8) : mix(c * 0.75, SHALLOW, 0.72);
	water *= 0.92 + 0.2 * luma;
	// The lip just inside the foam, lighter: the shallows.
	if (w < FOAM_TO + 0.05) {
		water = mix(water, SHALLOW * 1.15, 0.5);
	}
	// Ripples running over it.
	float swell = sin(dot(px, vec2(0.11, 0.29)) * 1.6 - world_time * 1.5 + value_noise(px / 13.0) * 5.0);
	if (swell > 0.9 && hash(floor(px / 2.0) + 7.7) > 0.25) {
		water = mix(water, SHEEN, 0.5);
	}
	// A drop from the roof: a ring spreading where it fell, then gone.
	vec2 spot = floor(px / 24.0);
	float beat = fract(world_time / 3.3 + hash(spot + 1.9));
	vec2 fell = spot * 24.0 + 4.0 + floor(hash2(spot + 5.1) * 16.0);
	float ring = abs(length(floor(px) - fell) - beat * 7.0);
	if (beat < 0.55 && ring < 0.5 && hash(spot + 9.9) > 0.45) {
		water = mix(water, SHEEN, 0.7 * (1.0 - beat / 0.55));
	}
	// A glint: a small cross of light that catches and goes out.
	vec2 at_spot = floor(px / 7.0);
	float flash = floor(world_time * 0.8 + hash(at_spot) * 13.0);
	if (hash(at_spot + flash * 7.31) > 0.99) {
		vec2 at = mod(floor(px), 7.0) - 3.0;
		float off = abs(at.x) + abs(at.y);
		if ((at.x == 0.0 || at.y == 0.0) && off <= 2.0) {
			water = mix(water, vec3(1.0), off < 0.5 ? 0.85 : 0.45);
		}
	}
	return water;
}

// Water too deep to wade: dark, nothing seen under it, a hard rim of foam
// and crests running across it, so it never reads as a pool.
vec3 deep_sea(vec2 px, float w) {
	if (w < 0.58) {
		return hash(floor(px) + floor(world_time * 1.4) * 3.1) > 0.12 ? FOAM : SHALLOW;
	}
	vec3 water = w < 0.68 ? mix(DROWNED, DEEP, 0.6) : DROWNED;
	float row = floor(px.y / 6.0);
	float run = px.x + world_time * 5.0 * (hash(vec2(row, 2.0)) - 0.3) + hash(vec2(row, 5.0)) * 40.0;
	if (mod(floor(px.y), 6.0) == 2.0 && hash(vec2(floor(run / 7.0), row)) > 0.62) {
		water = mix(water, SHEEN, 0.42);
	}
	return water;
}

// The sea's way through a cave (Tide): at low tide wet sand in ripples with
// a line of wrack along its edge, the water coming up it from the middle,
// shallow, and at high tide too deep to wade.
vec3 sea_way(vec3 c, vec2 px, vec2 way, float th) {
	if (way.g > 0.5) {
		return deep_sea(px, way.g);
	}
	float reach = way.r - value_noise(px / 14.0 + 6.0) * 0.4 * step(0.62, way.r);
	if (tide > 0.98) {
		return deep_sea(px, way.r);
	}
	if (tide > 0.0 && reach > mix(1.0, 0.44, tide)) {
		return sea(c, px, mix(FOAM_TO + 0.02, 0.62, clamp((reach - mix(1.0, 0.44, tide)) * 5.0, 0.0, 1.0)), th);
	}
	if (way.r < 0.68) {
		float left = hash(floor(px / vec2(3.0, 2.0)) + 4.4);
		return left > 0.5 ? WRACK : (hash(floor(px) + 8.8) > 0.8 ? FOAM * 0.8 : mix(c, SAND, 0.35));
	}
	c = mix(c, SAND, 0.6);
	float ripple = sin((px.y + value_noise(px / 9.0) * 7.0) * 1.05);
	return ripple > 0.75 ? c * 0.8 : (ripple < -0.85 ? c * 1.12 : c);
}

// How near a wall pixel `px` lies, read smoothly off the mask (1 in a
// wall, falling away over a cell or so) and bent off the grid.
float nearness(vec2 px) {
	vec2 bend = vec2(value_noise(px / 11.0), value_noise(px / 11.0 + 17.3)) - 0.5;
	return texture(cells_soft, (px + bend * 8.0) / map_pixels).b;
}

vec3 floor_of(vec3 c, vec2 px, float th, vec4 m) {
	// Trodden in the middle, paler, its joints filled; grimed by the walls.
	float rim = nearness(px) + (value_noise(px / 23.0 + 11.0) - 0.5) * 0.45;
	if (inside(1.0 - rim, 0.76, th)) {
		c = mix(c, TRODDEN[look], 0.35);
	} else if (inside(rim, 0.52, th)) {
		c *= mix(SHADE[look], vec3(1.0), 0.65);
	}
	// A crack, and the lit lip under it.
	if (cracked(px)) {
		c *= 0.7;
	} else if (cracked(px - vec2(0.0, 1.0))) {
		c *= 1.08;
	}
	if (look == 1) {
		// Damp by the walls, darker and greener.
		if (inside(nearness(px) + value_noise(px / 18.0) * 0.4, 0.78, th)) {
			c *= vec3(0.8, 0.9, 0.92);
		}
		vec2 cells_at = floor(px / 2.0) * 2.0 / CELL / SHORE_BENDS;
		vec2 bend = vec2(value_noise(cells_at), value_noise(cells_at + 17.3)) - 0.5;
		float w = texture(cells_soft, (px + bend * 2.0 * SHORE_WANDER) / map_pixels).g;
		vec2 way = texture(tideway, (px + bend * SHORE_WANDER) / map_pixels).rg;
		// At high tide a channel and the deep water beside it are one sea.
		if (tide > 0.98) {
			way.g += way.r;
		}
		if (max(way.r, way.g) > 0.5) {
			return sea_way(c, px, way, th);
		} else if (w > SHORE) {
			return sea(c, px, w, th);
		}
	} else if (look == 2) {
		// Soot, and grit.
		if (inside(value_noise(px / 26.0 + 3.0), 0.66, th)) {
			c *= vec3(0.76, 0.72, 0.7);
		}
		if (hash(floor(px)) > 0.975) {
			c *= 0.74;
		}
	} else if (look == 3) {
		// Dust drifted along the walls.
		if (inside(nearness(px) + value_noise(px / 12.0 + 8.0) * 0.4, 0.8, th)) {
			c = mix(c, DUST * dot(c, vec3(0.3, 0.6, 0.1)) * 1.5, 0.3);
		}
	} else if (look == 4) {
		// Frost creeping out from the walls, flecked at its edge.
		float reach = nearness(px) + value_noise(px / 9.0 + 4.0) * 0.45;
		if (inside(reach, 0.78, th)) {
			c = mix(c, FROST, 0.42);
		} else if (inside(reach, 0.66, th) && hash(floor(px)) > 0.6) {
			c = mix(c, FROST, 0.3);
		}
		if (hash(floor(px) + 0.7) > 0.992) {
			c = mix(c, FROST, 0.7);
		}
	} else if (look == 5) {
		// Polish: long bands of light across the slabs.
		float band = fract((px.x - px.y * 0.5) / 96.0);
		if (band < 0.07 && hash(floor(px / 2.0) + 2.2) > 0.25) {
			c *= 1.1;
		}
		// A coin dropped by a wall, glinting now and then.
		if (m.b > 0.4 && hash(floor(px / 3.0) + 6.6) > 0.985 && hash(floor(px)) > 0.5) {
			c = sin(world_time * 2.0 + hash(floor(px / 3.0)) * 30.0) > 0.85 ? GOLD_LIGHT : GOLD;
		}
	}
	// The walls stand on it: in shade at their foot, deepest under a face.
	float foot = texture(cells_soft, (px - vec2(0.0, 3.0)) / map_pixels).b;
	if (inside(foot, 0.71, th)) {
		c *= SHADE[look];
	} else if (inside(foot, 0.56, th)) {
		c *= mix(SHADE[look], vec3(1.0), 0.5);
	}
	return c;
}

vec3 wall_of(vec3 c, vec2 px, vec2 in_cell, bool face, float th) {
	if (look == 1) {
		c = rock(c, px, 5.0);
		c *= vec3(0.78, 0.98, 1.0);
		if (face) {
			// Greened and wet at its foot.
			if (in_cell.y > 10.0 && inside(value_noise(px / 6.0), 0.5, th)) {
				c = mix(c, MOSS * 1.1, 0.4);
			}
			// Wet streaks down it, and a drop sliding down one now and then.
			if (value_noise(vec2(px.x / 2.5, px.y / 30.0)) > 0.66) {
				c *= vec3(0.8, 0.9, 0.95);
				float column = floor(px.x);
				float slide = fract(world_time * 0.3 + hash(vec2(column, 3.0)));
				if (hash(vec2(column, 8.0)) > 0.8 && floor(in_cell.y) == floor(slide * CELL)) {
					c = mix(c, SHEEN, 0.6);
				}
			}
		}
	} else if (look == 2) {
		c = rock(c, px, 6.0);
		// The rock's strata, band over band.
		c *= mix(0.92, 1.06, value_noise(vec2(px.x / 70.0, px.y / 5.0)));
		c *= vec3(1.03, 0.98, 0.92);
		// Veins of ore in its faces, and a glint off one.
		if (face && value_noise(px / 9.0 + 40.0) > 0.78 && hash(floor(px)) > 0.62) {
			c = value_noise(px / 30.0) > 0.5 ? COPPER : IRON;
			vec2 nugget = floor(px / 3.0);
			if (hash(nugget) > 0.9 && sin(world_time * 2.3 + hash(nugget + 4.0) * 40.0) > 0.93) {
				c = vec3(1.0, 0.96, 0.84);
			}
		}
	} else if (look == 3) {
		if (face && in_cell.y > 9.0 && inside(value_noise(px / 8.0 + 1.0), 0.58, th)) {
			c = mix(c, MOSS, 0.45);
		}
	} else if (look == 4) {
		c = mix(c, c * vec3(0.9, 0.97, 1.08), 0.6);
		if (!face && inside(value_noise(px / 9.0), 0.6, th)) {
			c = mix(c, FROST, 0.36);
		}
		if (face) {
			// Icicles off the top of the face, each its own length.
			float column = floor(px.x);
			float cell_row = floor(px.y / CELL);
			float hangs = hash(vec2(column, cell_row)) > 0.4 ? floor(hash(vec2(column + 0.5, cell_row)) * 7.0) : 0.0;
			if (in_cell.y < hangs) {
				bool lit = hash(vec2(column - 1.0, cell_row)) <= 0.4 || in_cell.y < 1.0;
				c = floor(in_cell.y) == hangs - 1.0 ? FROST : (lit ? FROST * 0.95 : ICE);
			} else if (in_cell.y < 2.0) {
				c = mix(c, FROST, 0.5);
			}
		}
	} else if (look == 5) {
		c *= vec3(1.04, 1.0, 0.94);
		if (face) {
			// The trim: gold along the face's top and over its plinth, studs
			// between.
			float row = floor(in_cell.y);
			if (row == 1.0 || row == 9.0) {
				c = mod(floor(px.x), 6.0) == 0.0 ? GOLD_LIGHT : GOLD;
			} else if (row == 2.0 || row == 10.0) {
				c = GOLD_DARK;
			} else if (row == 5.0 && mod(floor(px.x) + 4.0, 8.0) == 0.0) {
				c = GOLD;
			}
		}
	}
	return c;
}

void fragment() {
	vec4 base = COLOR;  // already the texel times the modulate
	vec3 c = to_display(base.rgb);
	vec2 px = floor(world_pos) + 0.5;
	ivec2 cell = ivec2(floor(px / CELL));
	bool off_map = any(lessThan(cell, ivec2(0))) || any(greaterThanEqual(cell, textureSize(cells, 0)));
	if (beyond && !off_map) {
		discard;  // the map's own tiles lie over it
	}
	vec4 m = off_map ? vec4(0.0) : texelFetch(cells, cell, 0);
	vec2 in_cell = px - vec2(cell) * CELL - 0.5;
	ivec2 block = ivec2(floor(world_pos / 2.0)) & ivec2(3);
	float th = (BAYER[block.y * 4 + block.x] + 0.5) / 16.0;
	bool rock_here = m.r < 0.2;
	if (rock_here) {
		c = bedrock(c, px);
	} else if (look > 0) {
		if (m.r > 0.9) {
			c = floor_of(c, px, th, m);
		} else if (broken(px, m.r > 0.5)) {
			// The void's tile in the map's tint, which the grey wall wears.
			c = bedrock(VOID * c / max(dot(c, vec3(0.299, 0.587, 0.114)), 0.01), px);
			rock_here = true;
		} else {
			c = wall_of(c, px, in_cell, m.r > 0.5, th);
		}
	}
	// Light relief (PIX-528, PIX-529): the torches shape the stone, carved
	// from its joints, never the sea's pools (a cell the sea reaches stays
	// flat), nor the Medieval Age's floor blocks (no stone in Relief.joints()).
	if (relief > 0.0 && !rock_here && m.g == 0.0 && texelFetch(tideway, cell, 0).rg == vec2(0.0)) {
		NORMAL_MAP = RELIEF_SHAPE(RELIEF_CARVED, true);
	} else {
		NORMAL_MAP = RELIEF_FLAT;
	}
	COLOR = vec4(to_canvas(c), base.a);
}
