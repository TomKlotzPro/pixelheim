// The open country's grass, for region_tint.gdshader (`meadow_life`): one
// lime green from end to end, Shade's one tuft stamped in every cell of it.
// Here it stands taller and shorter in broad natural shapes, each a step of
// one ramp of greens - his Medieval Age's own five, warm where the grass is
// short and dry, cool where it is deep - so two greens that meet are always
// neighbours. Where one ends the taller grass ends in blades: whole pixels,
// its tips lit, its foot in its own shade. His tufts grow in clumps and
// drifts, not a cell each. What the land holds pushes the shapes about
// (Meadow, `meadow_map`): deep by the trees and the water, short by a road
// and round a camp, trodden to bare earth where feet pass.
//
// Included by region_tint.gdshader after open_ground.gdshaderinc.

uniform bool meadow_life = false;
// The ground itself, drawn; off, what grows on it (a road's verge, clover),
// which only takes the green of the grass it stands in.
uniform bool meadow_ground = true;
// The shapes' noise (Meadow.noise(): one seamless sheet a session,
// NOISE_TEXEL pixels a texel, on the plane), and what the land holds, over
// the map and a margin past it: red how much taller (over a half) or
// shorter the grass stands, green how thick its tufts grow.
uniform sampler2D meadow_noise : filter_linear, repeat_enable;
uniform sampler2D meadow_map : filter_linear, repeat_disable;
uniform vec2 meadow_origin = vec2(0.0);
uniform vec2 meadow_pixels = vec2(1.0);

const float NOISE_TEXEL = 4.0;
// The grass's heights, over the base green Shade draws every tile in
// (#85a643): earth, dry, short, meadow, tall, deep.
const vec3 HEIGHTS[6] = vec3[6](
	vec3(1.361, 1.0, 1.134),
	vec3(1.165, 1.0, 1.239),
	vec3(1.023, 0.982, 1.119),
	vec3(0.887, 0.934, 1.03),
	vec3(0.759, 0.873, 1.075),
	vec3(0.632, 0.837, 1.119)
);
const float RISES[5] = float[5](0.06, 0.26, 0.42, 0.6, 0.76);
// How thick each height's tufts grow, of the lattice's places.
const float GROWS[6] = float[6](0.0, 0.3, 0.55, 0.85, 1.0, 0.8);
// Shade's grass and his tufts' three inks (display colours).
const vec3 GRASS = vec3(0.5216, 0.651, 0.2627);
const vec3 BLADE_LIT = vec3(0.6235, 0.7176, 0.2784);
const vec3 BLADE = vec3(0.5882, 0.6941, 0.2745);
const vec3 BLADE_DARK = vec3(0.4941, 0.6196, 0.2471);
// His four tufts, a row an int, two bits a pixel from the left (0 none,
// 1 lit, 2 blade, 3 dark), TUFT.x by TUFT.y; the lattice they grow on.
const ivec2 TUFT = ivec2(9, 4);
const int TUFTS[16] = int[16](
	3328, 15733, 6075, 14848,
	256, 3392, 7045, 254124,
	64, 92, 949, 39,
	4, 54, 94, 1000
);
const vec2 TUFT_LATTICE = vec2(11.0, 7.0);

// How tall the grass stands at an art pixel, 0..5: the noise and the land's
// push, each column of blades reaching up a pixel to three into the shorter
// grass above it, each pair of rows leaning a pixel either way.
int meadow_height(vec2 px, float push) {
	float up = floor(ground_hash(floor(px / vec2(2.0, 16.0)) + 0.5) * 2.99) + floor(ground_hash(vec2(px.x, floor(px.y / 16.0) + 9.0) + 0.5) * 1.99);
	float lean = floor(ground_hash(floor(px.yx / vec2(2.0, 16.0)) + vec2(3.5, 8.5)) * 2.99) - 1.0;
	// Never bare by the noise alone: only feet wear it to the earth.
	float n = max(texture(meadow_noise, (px + vec2(lean, up)) / (NOISE_TEXEL * 256.0)).r, 0.1) + push;
	int height = 0;
	for (int i = 0; i < 5; i++) {
		height += int(n > RISES[i]);
	}
	return height;
}

// The tuft's ink at an art pixel (0 none), `grows` thick there.
int meadow_tuft(vec2 px, float grows) {
	float row = floor(px.y / TUFT_LATTICE.y);
	float shift = floor(ground_hash(vec2(row, 4.5)) * TUFT_LATTICE.x);
	float column = floor((px.x + shift) / TUFT_LATTICE.x);
	float pick = ground_hash(vec2(column, row) + 0.5);
	vec2 middle = (vec2(column, row) + 0.5) * TUFT_LATTICE - vec2(shift, 0.0);
	// In clumps: the same noise read finer.
	float clump = texture(meadow_noise, middle / (NOISE_TEXEL * 150.0) + 0.37).r;
	if (pick > grows * clamp((clump - 0.48) * 6.0, 0.04, 1.0)) {
		return 0;
	}
	vec2 stray = floor(vec2(ground_hash(vec2(column + 17.5, row)), ground_hash(vec2(column, row + 41.5))) * (TUFT_LATTICE - vec2(TUFT) + 0.99));
	ivec2 at = ivec2(vec2(px.x + shift, px.y) - vec2(column, row) * TUFT_LATTICE - stray);
	if (at.x < 0 || at.y < 0 || at.x >= TUFT.x || at.y >= TUFT.y) {
		return 0;
	}
	float which = fract(pick * 57.31) * 8.0;
	if (fract(which) < 0.5) {
		at.x = TUFT.x - 1 - at.x;
	}
	return (TUFTS[int(which * 0.5) * 4 + at.y] >> (at.x * 2)) & 3;
}

// The meadow at an art pixel of the plane, `c` Shade's green there; `plain`
// on his plain grass, whose stamped tufts give way to the meadow's own.
vec3 meadow_at(vec3 c, vec2 px, bool plain) {
	vec2 land = texture(meadow_map, (px + 0.5 - map_origin - meadow_origin) / meadow_pixels).rg;
	float push = (land.r - 0.5) * 2.0;
	int height = meadow_height(px, push);
	if (!meadow_ground) {
		return min(c * HEIGHTS[height], vec3(1.0));
	}
	int above = meadow_height(px - vec2(0.0, 1.0), push);
	int beside = meadow_height(px - vec2(1.0, 0.0), push);
	if (plain) {
		int ink = meadow_tuft(px, GROWS[height] * land.g * 2.0);
		c = ink == 0 ? GRASS : (ink == 1 ? BLADE_LIT : (ink == 2 ? BLADE : BLADE_DARK));
	}
	float grain = ground_hash(vec2(px.x, floor(px.y / 3.0)) + 0.5);
	if (above < height && grain < 0.6) {
		c = BLADE_LIT;
	} else if (above > height || (beside > height && grain < 0.6)) {
		c = BLADE_DARK;
	}
	c *= HEIGHTS[height];
	if (height >= 4 && rippled(px)) {
		c = c * (1.0 + SHEEN) + vec3(0.01, 0.01, 0.0);
	}
	return min(c, vec3(1.0));
}
