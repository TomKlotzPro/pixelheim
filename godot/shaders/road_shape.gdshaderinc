// A road's edge (PIX-404), for region_tint.gdshaderinc: the road's cells, each
// by its weight in RoadShape's mask (`road_map`, a cell a texel from
// `road_origin`, a map pixel), smoothed into one field by a cubic B-spline a
// cell wide. Its edge rounds a turn's outside, fills its inside and narrows a
// road's last cells to a tip; it swings and frays as the land's sheets say
// (meadow.gdshaderinc), and the turf's blades stand over it from the near
// side. The ground is drawn to it (`road_life`), and the tone of every layer
// toned as the ground is follows it.
//
// Included by region_tint.gdshaderinc after its CELL and meadow.gdshaderinc.

uniform sampler2D road_map : filter_nearest, repeat_disable;
uniform bool road_life = false;
uniform vec2 road_origin = vec2(0.0);
uniform vec2 road_texels = vec2(1.0);
// Whether grass takes between its wheels (not in the village's streets).
uniform bool road_turf = false;
// The Reach's long straight roads wander (PIX-397: seen whole they were a
// ruler-drawn grid): up to `road_wander` pixels out off their cells
// (RoadShape.WANDERS, 0 elsewhere), or ROAD_IN in, on the land's broad swing.
// Easing to nothing over ROAD_STILL cells by the map's edges (the road runs
// on straight into the map beside) and round each of `road_still` (map
// pixels: a bridge, the town's gate), where it meets what's drawn straight;
// and as RoadShape's calm says (road_calm): none round a turn, a junction or
// an end. The grid, and where the hero walks, stay.
uniform float road_wander = 0.0;
uniform vec2 road_still[4];
uniform int road_stills = 0;
const float ROAD_IN = 3.0;
const float ROAD_STILL = 3.0;

// Where the field's edge falls: Shade's dirt meets his grass some 5.5 art
// pixels past a straight road's cells (the field's value there).
const float ROAD_GROUND_EDGE = 0.2557;
// How far a road is bent off its cells, its ruts with it, from end to end.
const float ROAD_BEND = 16.0;
// How far the edge swings, is bitten and frays, in art pixels from end to end, never
// past ROAD_OUT with its wander (the next cell's middle row, where the mask
// ends); and what road_edge says where no road's edge is near.
const float ROAD_SWING = 14.0;
const float ROAD_BITTEN = 5.0;
const float ROAD_FRAY = 3.4;
const float ROAD_OUT = 7.0;
const float ROAD_FAR = 64.0;
// No more than this in from either side: a lane a cell wide keeps its middle.
const float ROAD_SHRINKS = 5.0;
// How much of its field a road's end loses where the grass has come back.
const float ROAD_LOST = 0.45;
// How many pixels its ruts sway.
const float RUTS_SWAY = 5.0;
// Shade's grass, the greens and yellows of his dirt's edge from the grass
// in, and his dirt (display colours): what sand_shape reads his tiles by.
const vec3 ROAD_INKS[6] = vec3[6](
	vec3(0.522, 0.651, 0.263),
	vec3(0.616, 0.655, 0.278),
	vec3(0.722, 0.686, 0.286),
	vec3(0.718, 0.635, 0.282),
	vec3(0.753, 0.671, 0.290),
	vec3(0.769, 0.698, 0.325)
);

// The mask's texel for map cell `cell` (zero off it).
vec4 road_texel(ivec2 cell) {
	ivec2 at = cell + ivec2(round(-road_origin / CELL));
	if (at.x < 0 || at.y < 0 || at.x >= int(road_texels.x) || at.y >= int(road_texels.y)) {
		return vec4(0.0);
	}
	return texelFetch(road_map, at, 0);
}

// The cubic B-spline's four weights at `f` (0..1 past the second texel) and
// their slopes.
vec4 road_spline(float f) {
	float g = 1.0 - f;
	return vec4(g * g * g, 3.0 * f * f * f - 6.0 * f * f + 4.0, -3.0 * f * f * f + 3.0 * f * f + 3.0 * f + 1.0, f * f * f) / 6.0;
}

vec4 road_slope(float f) {
	return vec4(-(1.0 - f) * (1.0 - f) * 0.5, 1.5 * f * f - 2.0 * f, -1.5 * f * f + f + 0.5, f * f * 0.5);
}

// How far the road may wander at cell `cell`: the mask's alpha's low seven
// bits (its top bit says the road meets open ground there).
float road_calm_at(ivec2 cell) {
	return mod(round(road_texel(cell).a * 255.0), 128.0) / 127.0;
}

// How far the road may wander at map pixel `p`, read between the four cells
// round it, so it eases in and out.
float road_calm(vec2 p) {
	vec2 at = p / CELL - 0.5;
	ivec2 base = ivec2(floor(at));
	vec2 f = at - floor(at);
	float top = mix(road_calm_at(base), road_calm_at(base + ivec2(1, 0)), f.x);
	float bottom = mix(road_calm_at(base + ivec2(0, 1)), road_calm_at(base + ivec2(1, 1)), f.x);
	return mix(top, bottom, f.y);
}

// How free the road is to leave its cells at map pixel `p`, read between the
// four cells round it: all of it among cells where it meets open ground, none
// against one where it doesn't (a cliff's foot, a wall), which keeps its own.
float road_free(vec2 p) {
	vec2 at = p / CELL - 0.5;
	ivec2 base = ivec2(floor(at));
	vec2 f = at - floor(at);
	vec4 open;
	for (int i = 0; i < 4; i++) {
		open[i] = road_texel(base + ivec2(i & 1, i >> 1)).a;
	}
	open = floor(open * 1.99);
	return smoothstep(0.5, 1.0, mix(mix(open.x, open.y, f.x), mix(open.z, open.w, f.x), f.y));
}

// How far the road's edge wanders out at map pixel `p` (road_wander; less
// than 0, in) where the land's broad swing is `swing`.
float road_worn(vec2 p, float swing) {
	if (road_wander <= 0.0) {
		return 0.0;
	}
	// The map's own size: its masks may be laid past its edges (mask_origin).
	vec2 inside = min(p, map_pixels + 2.0 * mask_origin - p);
	float away = min(inside.x, inside.y);
	for (int i = 0; i < road_stills; i++) {
		away = min(away, max(distance(p, road_still[i]) - CELL, 0.0));
	}
	float still = smoothstep(0.0, ROAD_STILL * CELL, away) * smoothstep(0.0, 1.0, road_calm(p));
	return mix(-ROAD_IN, road_wander, smoothstep(0.3, 0.72, swing)) * still;
}

// The green of a road's cell where it runs down the screen
// (RoadShape.RUNS_DOWN).
const float RUNS_DOWN = 0.4;

// How trodden a cell is that feet neither keep to nor leave alone.
const float TROD_HALF = 0.55;

// How trodden a cell of the mask is, 0..1 (RoadShape._tread: its blue's low
// six bits).
float tread_of(vec4 cell) {
	return mod(round(cell.b * 255.0), 64.0) / 63.0;
}

// How the road is worn at art pixel `px`: how trodden it is, 0..1, how much
// it runs down the screen there and how much of a rutted lane it is, all read
// between its cells, `stray` pixels off so that no way across a square
// keeps to them.
vec3 road_wear(vec2 px, vec2 stray) {
	vec2 at = (px + 0.5 + stray - map_origin) / CELL - 0.5;
	vec2 f = at - floor(at);
	vec4 wear = vec4(TROD_HALF, 0.0, 0.0, 1.0) * 0.001;
	for (int i = 0; i < 4; i++) {
		ivec2 step = ivec2(i & 1, i >> 1);
		vec4 cell = road_texel(ivec2(floor(at)) + step);
		float near = cell.r * (step.x == 1 ? f.x : 1.0 - f.x) * (step.y == 1 ? f.y : 1.0 - f.y);
		wear += near * vec4(tread_of(cell), cell.g / RUNS_DOWN, cell.b > 0.75 ? 1.0 : 0.0, 1.0);
	}
	return wear.xyz / wear.w;
}

// The road's field at map pixel `p` as its cells lie, and its slope per art
// pixel; last how much of what lies round it is a road's end (0..1). `carted`
// becomes how much of the road round it carts run on (the mask's blue).
vec4 road_cells_field(vec2 p, out float carted) {
	vec2 at = p / CELL - 0.5;
	vec2 base = floor(at);
	vec2 f = at - base;
	vec4 wx = road_spline(f.x);
	vec4 wy = road_spline(f.y);
	vec4 sx = road_slope(f.x);
	vec4 sy = road_slope(f.y);
	vec4 sum = vec4(0.0);
	vec2 all = vec2(0.0, 0.001);
	for (int j = 0; j < 4; j++) {
		for (int i = 0; i < 4; i++) {
			vec4 cell = road_texel(ivec2(base) + ivec2(i - 1, j - 1));
			float w = cell.r;
			all += w > 0.0 ? wx[i] * wy[j] * vec2(step(0.5, cell.b), 1.0) : vec2(0.0);
			sum += vec4(w * vec3(wx[i] * wy[j], sx[i] * wy[j], wx[i] * sy[j]), w > 0.0 && w < 0.95 ? wx[i] * wy[j] : 0.0);
		}
	}
	carted = all.x / all.y;
	return vec4(sum.x, sum.yz / CELL, sum.w);
}

// How far off the art pixel `px` a road's field is read: its bends.
vec2 road_bend(vec2 px) {
	return (land_broad(px * 0.8 + 211.0).br - 0.5) * ROAD_BEND;
}

// How far out of a road's edge the art pixel `px` of the plane lies, in
// pixels (under 0: on the road), and which way the road's middle is from
// there; `level` becomes its field and its slope per pixel where carts run
// (the mask's blue), and how surely they do (0 where their way ends). `swing` and `fine` are the land's there (land_broad,
// land_fine); `soft`: nothing leans over it from the sides (the snow).
vec3 road_edge(vec2 px, float swing, vec4 fine, bool soft, out vec3 level) {
	level = vec3(0.0);
	vec2 p = px + 0.5 - map_origin;
	vec4 here = road_life ? road_texel(ivec2(floor(p / CELL))) : vec4(0.0);
	bool carts = here.b > 0.5;
	if (here.a < 0.5 && !(carts && here.r > 0.0)) {
		return vec3(here.r > 0.0 ? -ROAD_FAR : ROAD_FAR, 0.0, 0.0);
	}
	float free = road_free(p);
	vec2 bend = road_bend(px) * free;
	float carted;
	vec4 field = road_cells_field(p + bend, carted);
	// Where it ends it is lost in patches, the grass coming back over it.
	float lost = land_broad(px * 2.3 + 131.0).g;
	field.x -= field.w * ROAD_LOST * smoothstep(0.42, 0.62, 0.7 * lost + 0.3 * fine.g);
	float slope = max(length(field.yz), 0.002);
	vec2 way = field.yz / slope;
	float bitten = land_broad(px * 2.7 + 90.0).b - 0.5;
	level = carts ? vec3(field.x + bitten * slope * RUTS_SWAY, slope, clamp((carted - 0.5) * 2.4, 0.0, 1.0)) : vec3(0.0);
	if (here.a < 0.5) {
		return vec3(-ROAD_FAR, way);
	}
	float out_px = (ROAD_GROUND_EDGE - field.x) / slope;
	// The field falls off ever slower: brought back to pixels past its edge.
	out_px /= 1.0 + 0.06 * max(out_px, 0.0);
	out_px -= clamp(road_worn(p, swing) + (land_broad(px * 1.7 + 53.0).r - 0.5) * ROAD_SWING * free + bitten * ROAD_BITTEN + (fine.b - 0.5) * ROAD_FRAY, -ROAD_SHRINKS, ROAD_OUT - dot(bend, way));
	// Blades stand over it from the near side, and lean over it from the sides.
	float lean = soft ? 0.0 : max(land_fine(px.yx).a - 1.0, 0.0) * abs(way.x) * 0.8;
	return vec3(out_px + fine.a * max(-way.y, 0.0) + lean, way);
}

// The cell whose tone the tint mask's texel `texel` (read at map pixel `p`)
// gives way to where the road's edge says otherwise (`on_road`), or where the
// land is a pool's or a bridge's (RoadShape.WET): the nearest cell of the
// road's, or of the open ground's, beside it; `texel` as it is where the road
// doesn't meet open ground there.
vec2 road_toned(vec2 texel, vec2 p, bool on_road) {
	if (!road_life) {
		return texel;
	}
	ivec2 cell = ivec2(floor(p / CELL));
	vec4 here = road_texel(cell);
	if (here.a < 0.5 || (on_road ? here.r > 0.0 || here.g < 0.5 : here.g > 0.9)) {
		return texel;
	}
	float nearest = 1e9;
	vec2 picked = texel;
	for (int dy = -1; dy <= 1; dy++) {
		for (int dx = -1; dx <= 1; dx++) {
			ivec2 step = ivec2(dx, dy);
			vec4 next = road_texel(cell + step);
			if (on_road ? next.r <= 0.0 : next.g < 0.9) {
				continue;
			}
			vec2 corner = vec2(cell + step) * CELL;
			float away = distance(p, clamp(p, corner, corner + CELL));
			if (away < nearest) {
				nearest = away;
				picked = texel + vec2(step);
			}
		}
	}
	return picked;
}

// A road's tones: pale where it is trodden bare (over ROAD_PALE of how worn it
// is), its dirt, then dull and dark where the earth lies loose.
const float ROAD_PALE = 0.83;
const float ROAD_DIRT = 0.52;
const float ROAD_DULL = 0.25;
// How far feet and wheels (road_wear) tell in that.
const float TROD_TELLS = 0.5;
// Where grass takes between a country road's wheels: a narrow road's middle
// (this far in of its ruts by its field), a wide one's where that field is
// over TURF_WIDE; over stretches where the land's drifts are over TURF_FROM.
const float TURF_IN = 6.2;
const float TURF_NARROW = 0.9585;
const float TURF_WIDE = 0.986;
const float TURF_FROM = 0.4;
// Carts keep now to one pair of ruts, now to another a little off.
const float RUTS_TURN = 0.52;

// How worn a road is at art pixel `px`: the land's own strokes, that lay
// across a road running down the screen in ruled bands, so there (`down`)
// they are turned along it, and half as long: whole, they poured down it
// like water.
float road_worn_at(vec2 px, float down) {
	float worn = 0.74 * land_broad(px).g + 0.26 * land_fine(px).g;
	return down > 0.0 ? mix(worn, 0.74 * land_broad(px.yx * vec2(2.0, 1.0)).g + 0.26 * land_fine(px.yx).g, down) : worn;
}

// A road of the green lands in winter at an art pixel: the snow that fell on it
// banked along its sides and lying on between its wheels, slush where that meets
// the earth feet have trodden bare. Under 0 for that earth, dark and wet. (`slow`
// as year_slow has it, `trod` how trodden, the rest road_at's.)
vec3 winter_road(vec2 px, vec4 fine, float slow, float deep, vec2 way, vec2 field, float trod) {
	float edge = max(1.0 - deep / 9.0, 0.0);
	float strip = field.y > 0.0 && field.x > TURF_NARROW ? 0.14 : 0.0;
	float kept = min(0.44 + 0.4 * edge + strip + (TROD_HALF - trod) * 0.5, season.w * YEAR_OVER - slow);
	float over = kept - (0.84 * land_broad(px * 2.1 + 19.0).r + 0.16 * fine.g);
	if (over > 0.08) {
		// The far bank's shade on it, blue.
		return land_ink(LAND_SNOW, over < 0.11 ? 3 : (deep < 2.6 * max(way.y, 0.0) + 1.6 * max(way.x, 0.0) ? 3 : 4));
	}
	return over > 0.0 ? land_ink(LAND_RIME, fine.g > 0.5 ? 4 : 3) : vec3(-1.0);
}

int road_tone(float worn) {
	return worn > ROAD_PALE ? 6 : (worn > ROAD_DIRT ? 5 : (worn > ROAD_DULL ? 4 : 3));
}

// A road at an art pixel, `deep` pixels in from its edge, `way` its middle's
// side, `field` the road's field there and its slope; `land` its inks;
// `wear` as road_wear has it.
vec3 road_at(vec2 px, int land, vec3 broad, vec4 fine, float slow, float deep, vec2 way, vec3 field, vec3 wear) {
	if (land == LAND_RIME) {
		return snow_road_at(px, broad, fine, deep, way, field.xy);
	}
	bool wet = year_life && season.w > 0.0;
	if (wet) {
		vec3 lies = winter_road(px, fine, slow, deep, way, field.xy, wear.x);
		if (lies.r >= 0.0) {
			return lies;
		}
		land = land == LAND_EARTH && season.w * YEAR_OVER > slow ? LAND_SOIL : land;
	}
	// The far turf's shadow on it, and a thinner one from the west.
	if (deep < 2.0 * max(way.y, 0.0) + 1.2 * max(way.x, 0.0)) {
		return land_ink(land, way.y > 0.5 && deep < 1.0 ? 2 : 3);
	}
	float edge = max(1.0 - deep / WORN_EDGE, 0.0);
	float told = (wear.x - TROD_HALF) * TROD_TELLS - edge * edge * (0.24 + 0.16 * max(way.x + way.y, 0.0));
	told -= wet ? 0.12 * season.w : 0.0;
	int tone = road_tone(road_worn_at(px, wear.y) + told);
	// Its packed crust stands a little over the loose earth: a lip's shade.
	if (road_tone(road_worn_at(px - vec2(0.0, 1.0), wear.y) + told) > tone) {
		tone--;
	}
	if (field.y > 0.0) {
		bool lane = field.x < 0.72 && field.y < 0.04;
		float line = (field.x - (lane ? RUT_LANE : RUT_ROAD)) / field.y;
		// Grass between its wheels, its blades up over the far ones, thinning to
		// nothing where more folk pass and before a crossing. (Never ash: a strip
		// of it read as a crack down the road.)
		float turf = min(line - TURF_IN, field.x > TURF_NARROW ? (field.x - TURF_WIDE) / field.y : 99.0) - (fine.b - 0.5) * 4.0 + (fine.a - 1.0) * max(way.y, 0.0) + (fine.r - 0.5) * 5.0 * abs(way.x);
		turf -= max(TURF_FROM - broad.r, 0.0) * 40.0 + (1.0 - wear.z) * 40.0 + (1.0 - field.z) * 9.0;
		// In clumps along it, never a ruled band.
		turf += turf > -4.0 ? (land_broad(px * 4.3 + 17.0).b - 0.5) * 11.0 : 0.0;
		if (road_turf && !wet && !lane && land != LAND_CINDER && turf > 0.0) {
			bool bare;
			return land_at(px, land == LAND_SOIL ? LAND_MIRE : 0, broad, fine, turf, -way, year_life && season.y < 1.0 ? year_at(slow) : SUMMER, bare);
		}
		// The ruts: a groove, darkest under its near lip, the light on its far
		// side, thinning out where the next pair takes over and where the carts
		// go their own ways.
		float worn_in = min(min(abs(broad.b - RUTS_TURN) * 14.0, 1.1), (field.z - fine.b * 0.6) * 4.0) * step(0.12, fine.g);
		float rut = line + (broad.b > RUTS_TURN ? 1.6 : -0.6);
		float side = way.x + way.y > 0.0 ? 1.0 : -1.0;
		if (abs(rut) < worn_in) {
			return land_ink(land, max(tone - (rut * side < 0.0 && wear.y < 0.5 ? 2 : 1), 1));
		}
		if (worn_in > 0.6 && fine.g > 0.35 + 0.3 * wear.y && abs(rut - 1.6 * side) < 0.5) {
			return land_ink(land, min(tone + 1, 6));
		}
	}
	vec4 block = land_block(px, 32.0);
	float pick = ground_hash(block.xy + 7.5);
	// Their steps where feet pass, what they leave alone beside.
	vec4 middle = road_life ? road_texel(ivec2(floor((px - block.zw + 16.0 - map_origin) / CELL))) : vec4(0.0);
	float row = floor(fract(pick * 13.7) * 4.0) + (tread_of(middle) > TROD_HALF ? 0.0 : 4.0);
	int code = land_mark(block, 32.0, vec2(8.0 + floor(pick * 8.0), row), pick, 0);
	return code > 7 ? land_ink(LAND_MARKS + 1, code - 8) : land_ink(land, code == 0 ? tone : clamp(tone + code - 4, 1, 7));
}
