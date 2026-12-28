// Where a sea cave's pools lie, off the grid: for the ground that draws them
// (dungeon.gdshader), and for what grows round one and shows in it
// (turf.gdshader, sky_pool.gdshader). After noise.gdshaderinc.

// Where on a mask's 0..1 its water begins, how far its shore wanders off the
// grid, in pixels, and how wide its bends are.
const float CELL = 16.0;
const float SHORE = 0.42;
const float WANDER = 12.0;
const float BENDS = 19.0;

// How far the shore at `px` is off its cells, -0.5 to 0.5 of its WANDER.
vec2 shore_bend(vec2 px) {
	return vec2(value_noise(floor(px / 2.0) * 2.0 / BENDS), value_noise(floor(px / 2.0) * 2.0 / BENDS + 17.3)) - 0.5;
}

// How far in from its shore a pool is at `px`, in pixels, under none outside
// it; `pools`: a texel a cell, how deep each lies.
float pool_at(sampler2D pools, vec2 px, vec2 map_pixels) {
	return (texture(pools, (px + shore_bend(px) * WANDER) / map_pixels).r - SHORE) * CELL;
}
