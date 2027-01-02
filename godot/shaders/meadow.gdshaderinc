// The land, drawn by our own hand, for region_tint.gdshaderinc (`meadow_life`:
// the ground, and the tops of the cliffs standing in it). The plan's tiles say
// what lies where, a region's tone which country it is; every colour is
// kit.py's, from the sheets tools/hand/ground.py makes (land_*.png). Calm
// stretches of one tone, lighter and darker drifts across them whose edges
// break into blades, tufts in families where the land holds them (Meadow,
// `meadow_plan`); a road lies a little lower than its turf, its far lip in
// shadow, the near one's blades standing over it. The grass is spring's by
// the town, dry in the south, blue-green by the Deepwood (land_climate);
// the mire and the ash are drawn the same way, each in its inks. The snow has
// no blades: it lies as the wind left it, in crests lit on the side it blew
// from and blue behind (snow_at).
//
// Included by region_tint.gdshaderinc after open_ground.gdshaderinc.

#ifndef meadow_life
uniform bool meadow_life = false;
#endif
// The drawings read texel by texel, on one sheet: the marks, under them the
// stones (STONES_ROW), under those the inks (INKS_ROW: a row a country, a
// column a tone, dark to light; then the rows of marks).
uniform sampler2D land_sheet : filter_nearest, repeat_disable;
const int STONES_ROW = 256;
const int INKS_ROW = 512;
// What the drawing is laid from, on the plane's pixels: the broad shapes,
// SHAPE_TEXEL pixels a texel (red the drifts, green how trodden, blue how an
// edge swings, alpha the snow's crests), the fine ones, a pixel each (red the drifts' borders, green
// clods, blue an edge's fray and how tall the blade there stands), and the
// marks lying on it, dealt in blocks (a code a texel, LAND_CODE apart).
uniform sampler2D land_shapes : filter_linear, repeat_enable;
uniform sampler2D land_grain : filter_nearest, repeat_enable;
// What the land holds, over the map and a margin past it: red how much
// taller (over a half) or shorter the grass stands, green how thick its
// tufts grow.
uniform vec2 meadow_origin = vec2(0.0);
uniform vec2 meadow_pixels = vec2(1.0);

const float SHAPE_TEXEL = 4.0;
const float LAND_SHEET = 256.0;
const int LAND_CODE = 16;
// The rows of the inks (ground.py's LANDS): the grass's five climates lead.
const int LAND_MIRE = 5;
const int LAND_SNOW = 6;
const int LAND_ASH = 7;
const int LAND_EARTH = 8;
const int LAND_RIME = 9;
const int LAND_CINDER = 10;
const int LAND_SOIL = 11;
const int LAND_POOL = 12;
const int LAND_MINE = 13;
const int LAND_WOOD = 14;
// What stains Blackiron's: its ore, its coal, what its pool leaves.
const int LAND_ORE = 15;
const int LAND_COAL = 16;
const int LAND_OCHRE = 17;
const int LAND_MARKS = 18;
const int LAND_BURNT = 20;
const int LAND_MINED = 21;
const int LAND_PAVED = 22;
const int LAND_MOSS = 30;
const int LAND_STUBBLE = 31;
const int LAND_CHAR = 32;
// The grass's through the year, and autumn's leaves.
const int LAND_SPRING = 33;
const int LAND_AUTUMN = 34;
const int LAND_WINTERED = 35;
const int LAND_LEAVES = 36;
// The stone of a cliff the fire went over (cliffs.gdshaderinc).
const int LAND_CRAG = 37;
// Grass as dry as the south's, whatever its climate.
const int LAND_DRY = -1;
// Under this the drifts' noise is the darker tone, over that the lighter;
// what the grass's height moves it by; and worn this far down, bare earth.
const float DRIFT_DARK = 0.37;
const float DRIFT_LIGHT = 0.6;
const float DRIFT_PUSH = 0.25;
const float WORN_BARE = -0.4;
// The road's: trodden pale over WORN_PALE, dull under WORN_DULL and duller
// under WORN_DARK, more so over its last WORN_EDGE pixels; its ruts lie where
// the road's field reads these, a lane of one cell's and a wider road's (some
// 6 pixels either side of its middle).
const float WORN_PALE = 0.66;
const float WORN_DULL = 0.45;
const float WORN_DARK = 0.28;
const float WORN_EDGE = 11.0;
const float RUT_LANE = 0.553;
const float RUT_ROAD = 0.888;

vec3 land_broad(vec2 px) {
	return texture(land_shapes, (px + 0.5) / (SHAPE_TEXEL * LAND_SHEET)).rgb;
}

// How the snow lies at an art pixel: 1 on a crest's lit side, 0 where it lies
// flat, -1 in the shade right behind a crest (ground.py's snowdrifts, whose
// least alpha is SNOW_LEAST).
const float SNOW_LEAST = 0.125;

float snow_crest(vec2 px) {
	return (texture(land_shapes, (px + 0.5) / (SHAPE_TEXEL * LAND_SHEET)).a - SNOW_LEAST) / (1.0 - SNOW_LEAST) * 2.0 - 1.0;
}

// Red and green as they are; blue the fray, 0..1, and alpha the blade.
vec4 land_fine(vec2 px) {
	vec3 fine = texelFetch(land_grain, ivec2(px) & ivec2(int(LAND_SHEET) - 1), 0).rgb;
	int packed = int(fine.b * 255.0 + 0.5);
	return vec4(fine.rg, float(packed >> 3) / 31.0, float(packed & 7));
}

vec3 land_ink(int land, int tone) {
	return texelFetch(land_sheet, ivec2(clamp(tone, 0, 7), INKS_ROW + land), 0).rgb;
}

vec3 land_grown(vec2 px) {
	return plan_read(meadow_plan, (px + 0.5 - map_origin - meadow_origin) / meadow_pixels).rgb;
}

// The grass's climate, 0..1: a half is spring's, by the town; to 0 as it
// dries down the south to Saltmere, to 1 as it deepens east to the Deepwood
// (Greyhold's moor half as much).
float land_climate(vec2 px) {
	vec2 at = px / CELL;
	float deep = smoothstep(82.0, 104.0, at.x) * mix(0.45, 1.0, smoothstep(8.0, 28.0, at.y));
	return 0.5 + 0.5 * deep - 0.42 * smoothstep(40.0, 62.0, at.y) * (1.0 - deep);
}

// How much taller the grass stands (under 0, shorter), -1..1.
float land_push(vec2 px) {
	return (land_grown(px).r - 0.5) * 2.0;
}

// The year over the land (Seasons). A season takes it over its first day by
// patches a few cells wide, the last to leave where it came first: how late an
// art pixel is in that (year_slow, 0 to 1 and a little), and which season it
// has come to.
// (In the order of its grass's inks, from LAND_SPRING.)
const int SUMMER = 0;
const int SPRING = 1;
const int AUTUMN = 2;
const int WINTER = 3;
const float YEAR_PATCH = 0.36;
const float YEAR_OVER = 1.3;

float year_slow(vec2 px, vec4 fine) {
	return smoothstep(0.26, 0.74, land_broad(px * YEAR_PATCH + 61.0).r) + fine.b * 0.12;
}

int year_at(float slow) {
	if (season.w * YEAR_OVER > slow) {
		return WINTER;
	}
	if ((season.z + season.w) * YEAR_OVER > slow) {
		return AUTUMN;
	}
	return (season.x + season.w) * YEAR_OVER > slow ? SPRING : SUMMER;
}

// How deep the winter's snow lies at an art pixel, none under 0: thin where
// feet pass and by what stands (the land's plan), where the grass comes through
// it in patches.
const vec2 SNOW_THIN = vec2(1.35, 0.9);
const float SNOW_BEND = 20.0;
const vec3 SNOW_BY = vec3(0.72, 0.75, 0.86);

float snow_deep(vec2 px, float fray, float slow) {
	// (Read off its cells by a slow bend, or it ends on their straight sides.)
	float push = meadow_life && !canopy ? land_push(px + (land_broad(px * 2.3 + 90.0).rg - 0.5) * SNOW_BEND) : 0.0;
	float thin = push < 0.0 ? -push * SNOW_THIN.x : max(push - 0.1, 0.0) * SNOW_THIN.y;
	float lies = 0.92 - thin - (0.72 * land_broad(px * 1.7 + 19.0).r + 0.28 * fray);
	return min(lies, season.w * YEAR_OVER - slow + max(push, 0.0) * 0.3);
}

// The block of side `side` an art pixel lies in (each row of them shifted
// by its own hash), and where in it.
vec4 land_block(vec2 px, float side) {
	float row = floor(px.y / side);
	float shift = floor(ground_hash(vec2(row, side + 4.5)) * side);
	float column = floor((px.x + shift) / side);
	return vec4(column, row, px.x + shift - column * side, px.y - row * side);
}

// The code at `block`'s pixel in the marks' sheet: the block `at` (in
// blocks) of its own size, mirrored by the hash `pick`.
int land_mark(vec4 block, float side, vec2 at, float pick, int channel) {
	float x = fract(pick * 57.31) < 0.5 ? side - 1.0 - block.z : block.z;
	return int(texelFetch(land_sheet, ivec2(at * side + vec2(x, block.w)), 0)[channel] * 255.0 + 0.5) / LAND_CODE;
}

// The ink of a mark's code over `land` (none: `tone`'s own).
vec3 land_marked(int code, int land, int tone, int marks) {
	if (code == 0) {
		return land_ink(land, tone);
	}
	return code < 8 ? land_ink(land, code - 1) : land_ink(marks, code - 8);
}

// An autumn leaf's code at an art pixel, or its shade's (under 8), 0 for none: a
// few blown over the land, more of them under the trees and where a wall stops
// them (the plan's blue), thick in the drifts the wind left.
const vec3 LEAF_BY = vec3(0.74, 0.7, 0.8);

int fallen_at(vec2 px) {
	vec4 block = land_block(px + 11.0, 32.0);
	float pick = ground_hash(block.xy + 3.5);
	float row = floor(land_grown(px).b * (0.1 + 1.6 * land_broad(px * 1.3 + 140.0).g) * 9.5 - 0.5);
	return row < 0.0 ? 0 : land_mark(block, 32.0, vec2(16.0 + floor(pick * 8.0), min(row, 7.0)), pick, 0);
}

// The ash's drifts are the snow's own, this much smaller and laid elsewhere.
// Of its squares of 128 pixels so many in a hundred have cracked, of
// Blackiron's so many have been worked, and of those of 64 so many keep
// something the fire left.
const float ASH_DRIFTS = 1.45;
const float ASH_CRACKED = 0.3;
const float ASH_WORKED = 0.5;
const float ASH_LEFT = 0.5;
// Worn this far down, Blackiron's is a path.
const float MINE_TROD = -0.38;

// Whose ash lies at an art pixel of the plane: west of the Reach's line it is
// Blackiron's, over red earth, and what lies on it miners left.
int ash_of(vec2 px, vec3 broad) {
	return px.x + (broad.b - 0.5) * 90.0 < 0.0 ? LAND_MINE : LAND_ASH;
}

// What lies on the ash at an art pixel, dealt in squares of `side` from the
// marks' sheet, `from` which of its squares on: `share` of them hold one of
// `kinds` (so many across, so many down), never the one beside it's. Never
// mirrored: it is lit from the upper left.
int ash_mark(vec2 px, float side, vec2 from, vec2 kinds, float share, int channel) {
	vec4 block = land_block(px, side);
	float pick = ground_hash(block.xy + 0.5);
	if (fract(pick * 17.3) > share) {
		return 0;
	}
	vec2 at = from + vec2(mod(block.x + block.y * kinds.x * 0.5, kinds.x), floor(fract(pick * 13.7) * kinds.y));
	return int(texelFetch(land_sheet, ivec2(at * side + block.zw), 0)[channel] * 255.0 + 0.5) / LAND_CODE;
}

// The ash at an art pixel, or Blackiron's red earth under it (`land`): low
// drifts as the wind left them, their crests in the sun and a narrow shade
// behind, long quiet flats between. `out_px` out of a road (land_at's): what
// folk tread by it has gone out.
vec3 ash_at(vec2 px, int land, vec3 broad, vec4 fine, float out_px, float push) {
	bool mine = land == LAND_MINE || (land > LAND_WOOD && land < LAND_MARKS);
	if (mine && push + (fine.b - 0.5) * 0.14 + (broad.b - 0.5) * 0.2 < MINE_TROD) {
		// A way the shift has trodden, of cinders.
		float worn = 0.7 * broad.g + 0.3 * fine.g;
		return land_ink(LAND_CINDER, worn > WORN_PALE ? 5 : (worn < WORN_DULL ? 3 : 4));
	}
	int code = mine ? ash_mark(px, 128.0, vec2(2.0, 0.0), vec2(2.0), ASH_WORKED, 1) : ash_mark(px, 128.0, vec2(0.0), vec2(2.0), ASH_CRACKED, 1);
	if (code > 0) {
		if (!mine && code > 7) {
			// It breathes, now dull, now bright.
			code = out_px < 9.0 + fine.g * 6.0 ? 2 : code + int(code < 11 && code > 8 && fract(world_time * 0.11 + broad.g * 3.0) < 0.35);
		}
		return land_marked(code, land, 0, mine ? LAND_MINED : LAND_BURNT);
	}
	code = ash_mark(px, 64.0, vec2(4.0, mine ? 2.0 : 0.0), vec2(4.0, mine ? 2.0 : 4.0), ASH_LEFT, 2);
	float lies = snow_crest(px * ASH_DRIFTS + 300.0) + (fine.g - 0.5) * 0.2;
	int tone = lies > 0.86 ? 5 : (lies > 0.3 ? 4 : (lies < -0.8 ? 1 : (lies < -0.24 ? 2 : 3)));
	return land_marked(code, land, tone, LAND_BURNT);
}

// How long the shade behind the snow's crests lies, by how low the sun (the
// moon, by night) stands: short at noon, twice as long in the golden hours.
const vec2 SNOW_SHADE = vec2(0.75, 1.75);

// The Frostgate's, which no summer takes: how much larger its great ridges are
// than the others and how far they wander, in pixels, where one tone of it gives way to the next from the crests
// down, what a low sun makes of its crests and of its hollows, and how often
// its crust glitters under a high one (squares of so many pixels, one in so many).
const float CARVED_WIDE = 0.4;
const float CARVED_BENT = 90.0;
const vec4 CARVED = vec4(0.5, 0.17, -0.2, -0.52);
const vec3 SNOW_GOLD = vec3(1.0, 0.91, 0.74);
const vec3 SNOW_DUSK = vec3(0.9, 0.93, 1.06);
const vec2 CRUST_GLINT = vec2(6.0, 0.988);
// The wind never lets it lie: threads of it run along the ground in the gusts that
// bend the firs (wind_lean). How far apart they start, how few do, how fast they go
// and how they lean, in pixels.
const vec4 BLOWN = vec4(56.0, 0.982, 44.0, 0.3);

bool blown_at(vec2 px) {
	float row = floor(px.y) - floor(px.x * BLOWN.w);
	float along = floor(px.x) - floor(world_time * BLOWN.z * (0.8 + 0.4 * ground_hash(vec2(row, 3.7))));
	float at = mod(along, BLOWN.x);
	return at < 22.0 && mod(at, 9.0) > 1.0 && ground_hash(vec2(floor(along / BLOWN.x), row)) > BLOWN.y && world_wind * sin(world_time * 0.55 - px.x * 0.011 - px.y * 0.004) > 0.2;
}

// The snow where the wind has all year to carve it: great ridges, the small ones
// on them, the flats between already blue, and deep in their lee.
vec3 carved_at(vec2 px, vec3 broad, vec4 fine, float low) {
	float ridge = snow_crest((px + (broad.br - 0.5) * CARVED_BENT) * CARVED_WIDE + 100.0);
	float lies = ridge * 0.85 + snow_crest(px) * 0.5 + (fine.g - 0.5) * 0.16 + (broad.r - 0.5) * 0.5;
	float gold = smoothstep(1.0, SNOW_SHADE.y, low) * (1.0 - sun.w) * step(0.01, sun.z);
	if (lies > CARVED.y) {
		return land_ink(LAND_SNOW, lies > CARVED.x ? 5 : 4) * mix(vec3(1.0), SNOW_GOLD, gold * (lies > CARVED.x ? 1.0 : 0.5));
	}
	vec3 dusk = mix(vec3(1.0), SNOW_DUSK, gold);
	if (blown_at(px)) {
		return land_ink(LAND_SNOW, 5) * dusk;
	}
	if (lies < CARVED.z / low) {
		return land_ink(LAND_SNOW, lies < CARVED.w / low ? 2 : 3) * dusk;
	}
	vec2 spot = floor(px / CRUST_GLINT.x);
	float beat = floor(world_time * 0.9 + ground_hash(spot) * 17.0);
	vec2 off = abs(px - 0.5 - spot * CRUST_GLINT.x - 2.0);
	if (off.x + off.y < 1.5 && ground_hash(spot + beat * 7.31) > CRUST_GLINT.y + (1.0 - CRUST_GLINT.y) * gold) {
		return land_ink(LAND_SNOW, 5) * (off.x + off.y < 0.5 ? 1.15 : 1.0);
	}
	vec4 block = land_block(px, 64.0);
	float pick = ground_hash(block.xy + 0.5);
	int code = land_mark(block, 64.0, vec2(floor(pick * 4.0), floor(fract(pick * 13.7) * 4.0)), pick, 2);
	return code > 0 ? land_marked(code, LAND_SNOW, 4, LAND_MARKS) : mix(land_ink(LAND_SNOW, 3), land_ink(LAND_SNOW, 4), 0.5) * dusk;
}

// The snow at an art pixel (`out_px` and `way`: land_at's; `high`: the Frostgate's).
vec3 snow_at(vec2 px, vec3 broad, vec4 fine, float out_px, vec2 way, bool high) {
	// Its bank over a road, on either side, catches the light.
	if (out_px < 1.2) {
		return land_ink(LAND_SNOW, 5);
	}
	float low = clamp(length(sun.xy) * 1.6, SNOW_SHADE.x, SNOW_SHADE.y);
	if (high) {
		return carved_at(px, broad, fine, max(low, 1.0));
	}
	float lies = snow_crest(px) + (fine.g - 0.5) * 0.26 + (broad.r - 0.5) * 0.24;
	if (lies < -0.2 / low) {
		return land_ink(LAND_SNOW, lies < -0.54 / low ? 2 : 3);
	}
	if (lies > 0.48) {
		return land_ink(LAND_SNOW, 5);
	}
	vec4 block = land_block(px, 64.0);
	float pick = ground_hash(block.xy + 0.5);
	int code = land_mark(block, 64.0, vec2(floor(pick * 4.0), floor(fract(pick * 13.7) * 4.0)), pick, 2);
	return land_marked(code, LAND_SNOW, 4, LAND_MARKS);
}

// Open country at an art pixel: `land` its inks (under LAND_MIRE, grass,
// of its climate), `out_px` how far out of a road's edge it
// lies and `way` which way that road is; `year` the season it has come to.
// `bare` becomes whether feet have worn it to the earth.
vec3 land_at(vec2 px, int land, vec3 broad, vec4 fine, float out_px, vec2 way, int year, out bool bare) {
	vec3 grown = land_grown(px);
	float push = (grown.r - 0.5) * 2.0;
	bool grass = land < LAND_MIRE;
	bare = false;
	// (In winter a road's whole verge is its mud, where no snow lies on it.)
	float trod = WORN_BARE + (year == WINTER ? 0.42 : 0.0);
	if (grass && push < trod + 0.3) {
		// Trodden to the earth, its edges the road's: the turf's shadow on the
		// far side, its blades up over the near one.
		float edge = trod + (fine.b - 0.5) * 0.16 + (broad.b - 0.5) * 0.2;
		float below = land_push(px + vec2(0.0, 1.0 + fine.a));
		if (push < edge && below < edge) {
			bare = true;
			float worn = 0.7 * broad.g + 0.3 * fine.g;
			int tone = worn > WORN_PALE ? 5 : (worn < WORN_DULL ? 3 : 4);
			if (land_push(px - vec2(0.0, 1.0)) >= edge) {
				tone = 2;
			} else if (land_push(px - vec2(0.0, 2.0)) >= edge) {
				tone = 3;
			}
			return land_ink(year == WINTER ? LAND_SOIL : LAND_EARTH, tone);
		}
		if (push < edge) {
			out_px = land_push(px + vec2(0.0, fine.a)) < edge ? 0.5 : out_px;
			way = vec2(0.0, -1.0);
		} else if (below < edge && land_push(px + vec2(0.0, 1.0)) < edge) {
			out_px = 0.5;
			way = vec2(0.0, 1.0);
		}
	}
	if (grass) {
		land = land == LAND_DRY ? 0 : clamp(int(floor(land_climate(px) * 4.0 + (0.66 * broad.b + 0.34 * fine.r - 0.5) * 1.6 + 0.5)), 0, 4);
		if (year == WINTER) {
			land = LAND_WINTERED;
		} else if (year == AUTUMN) {
			land = 0.7 * land_broad(px * 0.9 + 33.0).r + 0.3 * fine.r > 0.47 + 0.05 * float(max(land - 2, 0)) ? LAND_AUTUMN : max(land - (land > 2 ? 2 : 1), 0);
		} else if (year == SPRING) {
			land = land == 2 ? LAND_SPRING : min(land + 1, 4);
		}
	} else if (land == LAND_MIRE && year == AUTUMN && 0.7 * land_broad(px * 0.9 + 33.0).r + 0.3 * fine.r > 0.54) {
		land = LAND_AUTUMN;  // its sedge gone over, in patches
	}
	float n = 0.62 * broad.r + 0.38 * fine.r;
	if (land == LAND_SNOW) {
		if (year == WINTER) {
			// The tallest of last summer's grass, up through it.
			vec4 stands = land_block(px, 32.0);
			float which = ground_hash(stands.xy + 0.5);
			float tall = land_grown(px - stands.zw + 16.0).g * 5.0 * (0.4 + 1.2 * land_broad(px - stands.zw + 316.0).g) + fract(which * 13.7) * 3.0 - 4.4;
			int tuft = tall < 1.0 ? 0 : land_mark(stands, 32.0, vec2(floor(which * 8.0), min(floor(tall), 3.0)), which, 0);
			if (tuft > 0 && tuft < 8) {
				return land_ink(LAND_WINTERED, tuft - 1);
			}
		}
		// (The season's lies over a road's verge too: no lip at its edge.)
		return snow_at(px, broad, fine, year == WINTER ? 99.0 : out_px, way, year != WINTER);
	}
	if (land == LAND_ASH || land == LAND_MINE || land == LAND_CHAR || (land > LAND_WOOD && land < LAND_MARKS)) {
		return ash_at(px, land, broad, fine, out_px, push);
	}
	n -= max(push, 0.0) * DRIFT_PUSH + min(push, 0.0) * DRIFT_PUSH * 0.5;
	int tone = land == LAND_STUBBLE ? (n < 0.46 ? 3 : 4) : (n < DRIFT_DARK ? 2 : (n > DRIFT_LIGHT ? 4 : 3));
	// The turf over a road's far side ends in its own shadow; past its near
	// one the blades catch the light.
	if (out_px < 2.0 && way.y > 0.3) {
		return land_ink(land, out_px < 1.0 ? 1 : 2);
	}
	if (out_px < 1.0 && way.x > 0.3) {
		return land_ink(land, 2);
	}
	if (out_px < 1.0 && (way.y < -0.3 || (way.x < -0.3 && fine.g > 0.45))) {
		return land_ink(land, fine.a > 1.5 && way.y < -0.3 ? 5 : 4);
	}
	vec4 block = land_block(px, 32.0);
	float pick = ground_hash(block.xy + 0.5);
	// In families: rich where the ground's broad green is, bare elsewhere.
	vec2 middle = px - block.zw + 16.0;
	// (What the snow leaves bare is full of dry blades, by a road as well.)
	float thick = land == LAND_STUBBLE ? 2.6 : (year == WINTER ? 0.65 : land_grown(middle).g) * 2.0 * (0.4 + 1.2 * land_broad(middle + 300.0).g);
	float row = clamp(floor(thick * 3.2 + fract(pick * 13.7) * 3.0 - 1.0), 0.0, 7.0);
	int code = land_mark(block, 32.0, vec2(floor(pick * 8.0), row), pick, 0);
	if ((land == LAND_MIRE || land == LAND_STUBBLE || year >= AUTUMN) && code > 7) {
		code = 0;  // no meadow flower in the mire, nor in what burnt, nor late in the year
	}
	if (year == SPRING && (grass || land == LAND_MIRE) && code == 0) {
		// The new flowers, in drifts of one kind.
		float blown = land_broad(middle * 0.62 + 210.0).r * 2.6 - 1.2 + fract(pick * 7.3) * 0.5;
		code = blown < 0.0 ? 0 : land_mark(block, 32.0, vec2(16.0 + floor(land_broad(floor(middle / 160.0) * 47.0).g * 7.99), min(floor(blown * 8.0), 7.0)), pick, 1);
	}
	if (code == 0 && tone == 2 && rippled(px)) {
		tone = 3;
	}
	return land_marked(code, land, tone, LAND_MARKS);
}

// The leaves along a wood's edge, one a square, each leaning its own way and
// some of them missing: 0 for none, 1 its under side, 2 the side the light is
// on. `off`: how far from its middle.
const vec2 WOOD_LEAF = vec2(8.0, 5.0);

int wood_leaf(vec2 px, out vec2 off) {
	px += vec2(0.5 + mod(floor(px.y / WOOD_LEAF.y), 2.0) * 4.0, 0.5);
	vec2 square = floor(px / WOOD_LEAF);
	off = px - (square + 0.5) * WOOD_LEAF;
	float pick = ground_hash(square + 0.5);
	float across = off.y - (floor(pick * 5.0) - 2.0) * 0.24 * off.x;
	float wide = 2.9 + fract(pick * 17.3) * 1.2;
	if (fract(pick * 41.7) < 0.2 || abs(off.x) / wide + across * across / 3.4 > 1.0) {
		return 0;
	}
	return across < -0.2 ? 2 : 1;
}

// The floor of a wood where its crowns close (Woods.DEPTHS), `edge.x` pixels
// in from its edge, which looks at the light as far as `edge.y` is over 0:
// its leaves (wood_leaf, 2 more for one in the light), their shade under
// them, then what grows in the dark, in families. `white`, the snow that
// sifted through, in a deep blue shade.
vec3 wood_floor(vec2 px, vec3 broad, vec4 fine, vec2 edge, int leaf, bool white) {
	if (white) {
		return land_ink(LAND_SNOW, snow_crest(px) + (fine.g - 0.5) * 0.4 + (broad.g - 0.5) * 0.6 > 0.16 ? 1 : 0);
	}
	if (leaf > 0) {
		return land_ink(LAND_WOOD, leaf + 1);
	}
	float lip = edge.y > 0.15 ? edge.x : 99.0;
	if (edge.x < 1.4) {
		return land_ink(LAND_WOOD, lip < 99.0 ? 3 : 0);
	}
	vec4 block = land_block(px, 32.0);
	float pick = ground_hash(block.xy + 0.5);
	int code = land_mark(block, 32.0, vec2(floor(pick * 8.0), 4.0 + floor(fract(pick * 13.7) * 4.0)), pick, 0);
	if (code > 0 && code < 8) {
		return land_ink(LAND_WOOD, code > 5 ? 3 : (code > 3 ? 2 : 0));
	}
	return land_ink(LAND_WOOD, lip < 6.0 ? 2 : (0.62 * broad.r + 0.38 * fine.r < DRIFT_DARK + 0.06 ? 0 : 1));
}

// A road trodden through the snow (road_at's words): packed grey between two
// banks, the far one's shade on it, blue; two ruts, and the frozen ground
// through it where the most feet pass.
vec3 snow_road_at(vec2 px, vec3 broad, vec4 fine, float deep, vec2 way, vec2 field) {
	float shade = 3.4 * max(way.y, 0.0) + 2.2 * max(way.x, 0.0) + (fine.b - 0.5) * 2.0;
	if (deep < shade) {
		return land_ink(LAND_SNOW, deep < shade * 0.55 ? 2 : 3);
	}
	float worn = 0.74 * broad.g + 0.26 * fine.g;
	float edge = max(1.0 - deep / WORN_EDGE, 0.0);
	worn += edge * edge * 0.3;
	if (field.y > 0.0) {
		float rut = (field.x - (field.x < 0.72 && field.y < 0.04 ? RUT_LANE : RUT_ROAD)) / field.y + (broad.g - 0.5) * 5.0;
		if (abs(rut) < 1.6 && broad.b < 0.66 && fine.g > 0.3) {
			return abs(rut) < 0.9 ? land_ink(LAND_RIME, worn < WORN_DULL ? 3 : 4) : land_ink(LAND_SNOW, rut * sign(way.x + way.y) > 0.0 ? 3 : 5);
		}
	}
	if (worn > WORN_PALE) {
		return land_ink(LAND_SNOW, 4);
	}
	return land_ink(LAND_RIME, worn > WORN_DULL ? 6 : (worn > WORN_DARK ? 5 : 4));
}

// A puddle's pixel: the bank's shadow along its top, the sky along its near
// edge and in a streak under the bank, and now and then a glint.
vec3 puddle_color(vec2 px) {
	if (!puddled(px - vec2(0.0, 2.0))) {
		return land_ink(LAND_POOL, 0);
	}
	if (!puddled(px + vec2(0.0, 1.0))) {
		return land_ink(LAND_POOL, 4);
	}
	vec3 puddle = puddle_of(px);
	vec2 off = px + 0.5 - puddle.xy;
	if (abs(off.y) < 0.6 && off.x < 0.0 && off.x > -puddle.z * 0.55) {
		return land_ink(LAND_POOL, 5);
	}
	float slot = floor(world_time * 0.9 + ground_hash(px) * 7.0);
	if (ground_hash(px + slot * 3.1) > 0.993) {
		return land_ink(LAND_POOL, 5);
	}
	return land_ink(LAND_POOL, off.y > 0.6 ? 3 : 2);
}

// What is laid over the land (streets.gd): `paved_plan`, a cell a texel, red
// which paving (its row of inks from LAND_PAVED, counted from 1; 0 none),
// green how far it is worn (2 the middle of a way; where nothing is laid, 1
// for the open land its edge breaks up on), blue what lies in its joints (1 grass,
// 2 snow). A stone is laid whole where its own middle lies on its paving, so
// a street ends on its stones, and two pavings meet stone by stone.
#ifndef paved_life
uniform bool paved_life = false;
#endif
const int STONES = 128;
// The gravel, the great flags and Farmland's soil among them (Streets.LOOKS).
const int GRAVEL_LOOK = 1;
const int FLAGS_LOOK = 3;
const int MOSSY_LOOK = 5;
const int SOIL_LOOK = 8;
// A floor laid as one picture over them all (Streets.floor_of: the town's
// square, tools/hand/square.py), its corner `floor_origin` pixels from the
// map's: clear where the ground shows between its stones and past the last.
#ifndef floor_life
uniform bool floor_life = false;
#endif
uniform vec2 floor_origin = vec2(0.0);

ivec3 paved_at(ivec2 cell) {
	if (any(lessThan(cell, ivec2(0))) || any(greaterThanEqual(cell, ivec2(paved_plan.zw)))) {
		return ivec3(0);
	}
	return ivec3(texelFetch(plans, ivec2(paved_plan.xy) + cell, 0).rgb * 255.0 + 0.5);
}

// Along the open land a paving's stones have gone, fewer or more on a slow walk
// (FRAYED pixels in from it at most), one here and there behind them, and its
// corners are round (ROUNDED): no kerb there is a ruled line.
const float FRAYED = 9.0;
const float FRAYED_ONES = 0.14;
const float ROUNDED = 11.0;

bool open_at(ivec2 cell) {
	return paved_at(cell).rg == ivec2(0, 1);
}

// Great flags, their middles further in, go as easily as cobbles, each by
// itself, and from the second row too.
bool great(int look) {
	return look == FLAGS_LOOK || look == MOSSY_LOOK;
}

// How far the map's pixel `p` lies in from the open land beside its cell, or
// (`far`) beside the next one, 99 for none.
vec2 from_open(ivec2 p, bool far) {
	ivec2 cell = ivec2(floor(vec2(p) / CELL));
	vec2 into = vec2(p - cell * int(CELL));
	vec2 off = vec2(99.0);
	for (int i = far ? 1 : 0; i >= 0; i--) {
		float in_by = float(i) * CELL;
		off.x = open_at(cell - ivec2(1 + i, 0)) ? into.x + in_by : off.x;
		off.x = open_at(cell + ivec2(1 + i, 0)) ? min(off.x, CELL - 1.0 - into.x + in_by) : off.x;
		off.y = open_at(cell - ivec2(0, 1 + i)) ? into.y + in_by : off.y;
		off.y = open_at(cell + ivec2(0, 1 + i)) ? min(off.y, CELL - 1.0 - into.y + in_by) : off.y;
	}
	return off;
}

// Whether the stone whose middle is the map's pixel `heart` has gone.
bool stone_gone(ivec2 heart) {
	bool flag = great(paved_at(ivec2(floor(vec2(heart) / CELL))).r);
	vec2 off = from_open(heart, flag) / (flag ? 3.0 : 1.0);
	if (min(off.x, off.y) > CELL) {
		return false;
	}
	float deep = ROUNDED - length(max(ROUNDED - off, 0.0));
	float walk = land_broad((vec2(heart) + map_origin) * 3.0).g + (land_broad((vec2(heart) + map_origin) * 1.1).r - 0.5) * 0.6;
	walk += flag ? ground_hash(vec2(heart) + 7.5) - 0.5 : 0.0;
	return deep < FRAYED * smoothstep(0.42, 0.78, walk) || (deep < FRAYED && ground_hash(vec2(heart) + 0.5) < FRAYED_ONES);
}

// How deep the snow lies over paving, 0..1, at the map's pixel `p`, in the
// wind's own shapes: over SNOWED a stone's face is under it, by a street's
// verge (its last cells) sooner.
const float SNOWED = 0.52;
const float SNOWED_VERGE = 0.1;

float snowed(vec2 p) {
	vec2 px = p + map_origin;
	return 0.9 * land_broad(px * 1.7).r + 0.1 * land_fine(px).b;
}

// Paving under the snow: a stone's joints lie under it first, its sides next,
// its face last, so a street comes up through it stone by stone and goes down
// again, no two buried to the same line. `code` what the pixel is of its
// stone, `to` where that stone's middle is (paved_ink).
bool snowed_stone(ivec2 p, int code, ivec2 to, int row, out vec3 ink) {
	ivec2 middle = p + to / 8 - 16;
	ivec2 home = ivec2(floor(vec2(middle) / CELL));
	ivec2 into = middle - home * int(CELL);
	bool verge = paved_at(home + ivec2(into.x < 8 ? -1 : 1, 0)).r == 0 || paved_at(home + ivec2(0, into.y < 8 ? -1 : 1)).r == 0;
	float stands = SNOWED - (verge ? SNOWED_VERGE : 0.0) + (ground_hash(vec2(middle) + 0.5) - 0.5) * 0.1;
	ink = vec3(0.0);
	// (One whose middle is gone shows no scrap of itself.)
	float over = snowed(vec2(p)) - stands;
	if (over > 0.0 || snowed(vec2(middle)) > stands - 0.02) {
		return false;
	}
	if (code == 1) {
		ink = land_ink(LAND_SNOW, over > -0.12 ? 4 : 3);
		return true;
	}
	// Where the snow lies up on it, its lip shades the stone.
	bool lip = snowed(vec2(p) - vec2(1.0, 2.0)) > stands;
	ink = land_ink(row, lip ? 2 : code);
	return true;
}

// The sheet's stone of paving `look` at the map's pixel `p`: what the pixel is of it, and where its middle is.
ivec3 stone_at(ivec2 p, int look) {
	return ivec3(texelFetch(land_sheet, (p & ivec2(STONES - 1)) + ivec2((look - 1) & 3, (look - 1) >> 2) * STONES + ivec2(0, STONES_ROW), 0).rgb * 255.0 + 0.5);
}

// The winter's snow over what is laid (a painted floor, a street, a field's
// furrows) at an art pixel: whether it lies under it, `ink` then under 0; else
// with the snow in its joints and the shade of the snow beside it. `stands` how
// far up it has come through (more where folk walk), `code` what the pixel is
// of its stone.
const float JOINT_DEEP = 0.4;
const float FLOOR_STANDS = 0.54;
const float STREET_STANDS[4] = float[4](0.46, 0.54, 0.6, 0.42);

bool snowed_under(vec2 px, float stands, int code, float slow, inout vec3 ink) {
	vec2 p = px - map_origin;
	stands = max(stands, 1.0 - (season.w * YEAR_OVER - slow));
	bool joint = code == 1 || (code == 0 && ink.g > max(ink.r, ink.b));
	float over = snowed(p) - stands + (joint ? JOINT_DEEP : (code == 2 ? 0.06 : 0.0));
	if (over > 0.0) {
		ink = joint && over < JOINT_DEEP ? land_ink(LAND_SNOW, over < 0.14 ? 3 : 4) : vec3(-1.0);
		return ink.r < 0.0;
	}
	if (snowed(p - vec2(1.0, 2.0)) > stands) {
		ink *= SNOW_BY;
	}
	return false;
}

// Whether paving lies over the art pixel `px`, in `ink` (under 0: it does, but
// under the winter's snow; `slow` as year_slow has it).
bool paved_ink(vec2 px, vec3 broad, vec4 fine, float slow, out vec3 ink) {
	ink = vec3(0.0);
	if (floor_life) {
		ivec2 at = ivec2(px - map_origin - floor_origin);
		if (all(greaterThanEqual(at, ivec2(0))) && all(lessThan(at, ivec2(floor_plan.zw)))) {
			vec4 set = texelFetch(plans, ivec2(floor_plan.xy) + at, 0);
			if (set.a > 0.5) {
				ink = set.rgb;
				return !(year_life && season.w > 0.0 && snowed_under(px, FLOOR_STANDS, 0, slow, ink));
			}
		}
	}
	if (!paved_life) {
		return false;
	}
	ivec2 p = ivec2(px - map_origin);
	ivec2 cell = ivec2(floor(vec2(p) / CELL));
	ivec2 into = p - cell * int(CELL);
	ivec2 near = ivec2(into.x < 8 ? -1 : 1, into.y < 8 ? -1 : 1);
	bool aside = abs(into.x * 2 - 15) > abs(into.y * 2 - 15);
	ivec3 own = paved_at(cell);
	ivec3 laid = own;
	ivec3 stone = ivec3(0);
	bool whole = false;
	// Its own cell's stones, then those that hang over from the nearest; where
	// neither reaches, its own cut to fit (i 4), as a mason cuts them.
	for (int i = 0; i < 5 && !whole; i++) {
		ivec2 step = i == 3 ? near : ((i == 1) == aside ? ivec2(near.x, 0) : ivec2(0, near.y));
		int look = i == 0 || i == 4 ? own.r : paved_at(cell + step).r;
		if (look == 0) {
			continue;
		}
		stone = stone_at(p, look);
		ivec2 middle = ivec2(floor(vec2(p + stone.gb / 8 - 16) / CELL));
		laid = i == 4 ? own : paved_at(middle);
		whole = laid.r == look && stone.r >= LAND_CODE;
		if (i == 4 && whole && paved_at(middle).r == 0) {
			// Cut along a wall's foot only: a street's end is left as its stones
			// fall, and so is its side by the open land.
			ivec2 across = middle.x == cell.x ? ivec2(1, 0) : ivec2(0, 1);
			whole = !open_at(middle) && paved_at(cell + across).r > 0 && paved_at(cell - across).r > 0;
		}
		if (i == 4 && floor_life) {  // but none cut on the line where the painted floor's ground begins
			vec2 in_floor = (vec2(middle) + 0.5) * CELL - floor_origin;
			whole = whole && (paved_at(middle).r > 0 || any(lessThan(in_floor, vec2(0.0))) || any(greaterThan(in_floor, floor_plan.zw)));
		}
	}
	if (!whole) {
		return false;
	}
	if (laid.r == GRAVEL_LOOK && 0.74 * broad.g + 0.26 * fine.g > WORN_PALE) {
		return false;  // trodden into the dirt
	}
	int row = LAND_PAVED + laid.r - 1;
	int code = stone.r / LAND_CODE;
	if (laid.b == 2) {
		return snowed_stone(p, code, stone.gb, row, ink);
	}
	ivec2 heart = p + stone.gb / 8 - 16;
	vec2 off = from_open(heart, great(laid.r));
	bool verge = laid.r != SOIL_LOOK && min(off.x, off.y) < 2.0 * CELL;
	if (verge) {
		if (stone_gone(heart)) {
			return false;
		}
		// The joint round its last stones is the land's own.
		for (int i = 0; i < 4 && code == 1; i++) {
			ivec2 by = p + ivec2(i < 2 ? i * 4 - 2 : 0, i < 2 ? 0 : i * 4 - 10);
			ivec3 next = stone_at(by, laid.r);
			ivec2 middle = by + next.gb / 8 - 16;
			if (next.r < LAND_CODE || paved_at(ivec2(floor(vec2(middle) / CELL))).r == 0 || stone_gone(middle)) {
				return false;
			}
		}
	}
	// What has blown or grown in: thickest where the land's drifts lie.
	float grown = 0.55 * broad.r + 0.45 * fine.r;
	bool edge = code == 1 || ((code == 2 || code == 6) && grown > 0.62);
	if (laid.r == SOIL_LOOK) {
		// Dug a little lower than its turf, whose blades stand over its near side.
		if (into.y + int(fine.a) + 1 >= int(CELL) && paved_at(cell + ivec2(0, 1)).r != SOIL_LOOK) {
			return false;
		}
		// Each furrow ends where the hoe turned, no two on a line.
		int in_from = into.x < 8 ? into.x : 15 - into.x;
		if (own.r != SOIL_LOOK || (paved_at(cell + ivec2(near.x, 0)).r != SOIL_LOOK && in_from < int(ground_hash(vec2(float(cell.x * 2 + near.x), floor(float(p.y) / 4.0))) * 5.0))) {
			return false;
		}
		if (paved_at(cell - ivec2(0, 1)).r != SOIL_LOOK) {
			// The turf hangs ragged over its far side, and shades it.
			int under = into.y - int(ground_hash(vec2(floor(float(p.x) / 3.0), float(cell.y) + 0.3)) * 4.0);
			if (under < 2) {
				ink = land_ink(row, max(under, 0));
				return under >= 0;
			}
		}
	}
	if (code > 2 && code < 6) {
		// No two of a kind side by side, and the walked ones polished.
		float pick = ground_hash(vec2(heart + 16) + 0.5);
		code = clamp(code + int(pick > 0.75) - int(pick < 0.2) + int(laid.g > 0 && fract(pick * 7.7) < 0.35) + int(laid.g > 1), 3, 6);
	}
	ink = land_ink(row, code);
	if ((laid.b == 1 || (verge && min(off.x, off.y) < 6.0 && code == 1 && fine.r > 0.4)) && edge && grown > 0.53) {
		ink = land_ink(LAND_MOSS, code == 1 && laid.b == 1 ? 2 : 3);
	} else if (laid.g > 0 && code == 1 && fine.g > 0.5) {
		// Dust trodden into the joints.
		ink = land_ink(row, 2);
	}
	return !(year_life && season.w > 0.0 && snowed_under(px, STREET_STANDS[laid.r == SOIL_LOOK ? 3 : min(laid.g, 2)] - (verge ? SNOWED_VERGE : 0.0), code, slow, ink));
}
