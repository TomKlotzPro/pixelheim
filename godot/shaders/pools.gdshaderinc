// Where a sea cave's pools lie, off the grid, and how far its sea has come in:
// for the ground that draws them (dungeon.gdshader), and for what grows round
// one and shows in it (turf.gdshader, sky_pool.gdshader, polished.gdshader).
// After noise.gdshaderinc.

// Where on a mask's 0..1 its water begins, how far its shore wanders off the
// grid, in pixels, and how wide its bends are.
const float CELL = 16.0;
const float SHORE = 0.42;
const float WANDER = 12.0;
const float BENDS = 19.0;
// The same of the sea's ways.
const float WAY_WANDER = 9.0;

// How far the shore at `px` is off its cells, -0.5 to 0.5 of its WANDER.
vec2 shore_bend(vec2 px) {
	return vec2(value_noise(floor(px / 2.0) * 2.0 / BENDS), value_noise(floor(px / 2.0) * 2.0 / BENDS + 17.3)) - 0.5;
}

// How far in from its shore a pool is at `px`, in pixels, under none outside
// it; `pools`: a texel a cell, how deep each lies.
float pool_at(sampler2D pools, vec2 px, vec2 map_pixels) {
	return (texture(pools, (px + shore_bend(px) * WANDER) / map_pixels).r - SHORE) * CELL;
}

// How high the coming or going sea stands at `px`, `way` its red there, in the
// mask's own measure: dry under none. It comes up from hollows, off the grid.
float risen_at(vec2 px, float way, float tide) {
	vec2 askew = mat2(vec2(0.85, 0.53), vec2(-0.53, 0.85)) * px;
	float hollow = 0.65 * value_noise(askew / vec2(21.0, 13.0) + 6.0) + 0.35 * value_noise(askew / vec2(9.0, 6.0) + 2.4);
	return way - mix(1.0, 0.5, tide) - 1.6 * tide * (1.0 - tide) * hollow;
}

// How far from the nearest bank the water at `px` is, in pixels, under none on
// the dry: a pool's, the sea's where it is always deep, or as it has come in.
float water_at(sampler2D pools, sampler2D tideway, vec2 px, vec2 map_pixels, float tide) {
	vec4 way = texture(tideway, (px + shore_bend(px) * WAY_WANDER) / map_pixels);
	float sea = way.g + way.r * step(0.98, tide) - 0.5;
	float risen = tide > 0.0 ? risen_at(px, way.r, tide) : -1.0;
	return max(pool_at(pools, px, map_pixels), max(sea, risen) * CELL);
}
