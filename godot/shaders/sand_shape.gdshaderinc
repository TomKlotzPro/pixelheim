// Where Saltmere's sand meets its grass and its road (PIX-551), for
// region_tint.gdshaderinc: the sand's cells in SandShape's mask (`sand_map`, a
// cell a texel from `sand_origin`, a map pixel), smoothed into one field by
// the road's cubic B-spline and read where a slow noise bends it, so the
// dunes' edge rounds its cells' stair and wanders off the grid. The ground
// layer (`sand_ground`) draws Shade's sand and grass again to it, whole art
// pixels; the green strip his dual grid leaves between a road and the sand
// goes, the road's own edge (road_edge) lying on the sand. His water and his
// waterline are never touched, and the grid, and where the hero walks, stay.
//
// Included by region_tint.gdshaderinc after road_shape.gdshaderinc.

#include "res://shaders/paintbox.gdshaderinc"

uniform sampler2D sand_map : filter_nearest, repeat_disable;
#ifndef sand_ground
uniform bool sand_ground = false;
#endif
uniform vec2 sand_origin = vec2(0.0);
uniform vec2 sand_texels = vec2(1.0);

// Where the field's edge falls: Shade's sand meets his grass some 4.5 art
// pixels past a straight run of its cells (the field's value there), so an
// edge that doesn't wander lies where his does.
const float SAND_EDGE = 0.2965;
// How far the edge wanders either way (art pixels) and how far apart its
// bends are (cells); a smaller, quicker one over it, as his own edge frays.
const float SAND_WANDER = 6.0;
const float SAND_BENDS = 2.3;
const float SAND_FRAY = 1.5;
const float SAND_FRAYS = 0.45;
// Shade's grass, the two inks of his sand's edge from the grass in, and his
// sand (display colours); the two more his edge is flecked with.
const vec3 SAND_INKS[4] = vec3[4](
	vec3(0.522, 0.651, 0.263),
	vec3(0.616, 0.655, 0.278),
	vec3(0.722, 0.686, 0.286),
	vec3(0.788, 0.698, 0.400)
);
const vec3 SAND_FLECKS[2] = vec3[2](vec3(0.718, 0.635, 0.282), vec3(0.776, 0.678, 0.353));
// The mask's texel for map cell `cell` (zero off it).
vec4 sand_texel(ivec2 cell) {
	ivec2 at = cell + ivec2(round(-sand_origin / CELL));
	if (at.x < 0 || at.y < 0 || at.x >= int(sand_texels.x) || at.y >= int(sand_texels.y)) {
		return vec4(0.0);
	}
	return texelFetch(sand_map, at, 0);
}

// The mask at map pixel `p` read between the four cells round it: how much of
// the beach lies there (red), and how far its edge may wander (blue), so it
// eases to Shade's own by rock.
vec4 sand_between(vec2 p) {
	vec2 at = p / CELL - 0.5;
	ivec2 base = ivec2(floor(at));
	vec2 f = at - floor(at);
	vec4 top = mix(sand_texel(base), sand_texel(base + ivec2(1, 0)), f.x);
	vec4 bottom = mix(sand_texel(base + ivec2(0, 1)), sand_texel(base + ivec2(1, 1)), f.x);
	return mix(top, bottom, f.y);
}

// The sand's field at map pixel `p`, and its slope per art pixel.
vec3 sand_field(vec2 p) {
	vec2 at = p / CELL - 0.5;
	vec2 base = floor(at);
	vec2 f = at - base;
	vec4 wx = road_spline(f.x);
	vec4 wy = road_spline(f.y);
	vec4 sx = road_slope(f.x);
	vec4 sy = road_slope(f.y);
	vec3 sum = vec3(0.0);
	for (int j = 0; j < 4; j++) {
		for (int i = 0; i < 4; i++) {
			float w = sand_texel(ivec2(base) + ivec2(i - 1, j - 1)).r;
			sum += w * vec3(wx[i] * wy[j], sx[i] * wy[j], wx[i] * sy[j]);
		}
	}
	return vec3(sum.x, sum.yz / CELL);
}

// Shade's ground pixel `ground` at map pixel `p` drawn again to the sand's
// field: sand inside, grass outside, a dark hem between them. Anything not
// his land (water, his waterline, rock) is left alone. A road (`on_road`,
// road_edge's word) stays earth right up to the sand: his grid put a ruled
// green strip between them.
vec3 sand_ground_at(vec3 ground, vec2 p, bool on_road) {
	float zone = sand_texel(ivec2(floor(p / CELL))).g;
	bool grass = is_grass(ground);
	bool edging = distance(ground, SAND_INKS[1]) < 0.03 || distance(ground, SAND_INKS[2]) < 0.03
		|| distance(ground, SAND_FLECKS[0]) < 0.03 || distance(ground, SAND_FLECKS[1]) < 0.03;
	bool by_road = zone < 0.75;
	if (zone < 0.125 || !(grass || edging || distance(ground, SAND_INKS[3]) < 0.03 || (by_road && is_land(ground)))) {
		return ground;
	}
	if (on_road) {
		return ROAD_INKS[5];
	}
	// On the plane's pixels, so it would run on into a map beside.
	vec2 cells = (p + map_origin) / CELL;
	vec2 bend = (vec2(value_noise(cells / SAND_BENDS + 31.7), value_noise(cells / SAND_BENDS + 47.1)) - 0.5) * 2.0 * SAND_WANDER
		+ (vec2(value_noise(cells / SAND_FRAYS + 3.9), value_noise(cells / SAND_FRAYS + 12.3)) - 0.5) * 2.0 * SAND_FRAY;
	vec3 field = sand_field(p + bend * sand_between(p).b);
	// By a road, the sand's share of what the road leaves.
	float carted;
	field /= by_road ? max(1.0 - road_cells_field(p, carted).x, 0.2) : 1.0;
	float out_px = (SAND_EDGE - field.x) / max(length(field.yz), 0.002);
	// The turf ends in blades, its dark hem over the sand in their shade.
	float edge = out_px + (hash(vec2(floor(p.x), floor(p.y / 4.0))) - 0.5) * 2.6;
	int ink = edge > 2.0 ? 0 : edge > 1.0 ? 1 : edge > 0.0 ? 2 : 3;
	return ink == 0 && grass ? ground : (ink == 1 ? INK_GRASS[1] : (ink == 2 ? INK_SAND[2] : SAND_INKS[ink]));
}
