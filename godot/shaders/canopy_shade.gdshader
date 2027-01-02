shader_type canvas_item;
render_mode blend_mul, unshaded;
// The ground darker under a forest's canopy (PIX-309: the Deepwood's trees
// stood on the same bright lawn as its glades). Drawn over the ground as one
// sprite of the forest's mask (Woods.shade_rows: a cell a texel, scaled to
// the cells and filtered between them), so the shade runs soft from cell to
// cell; a slow noise bends its edge off the grid, a quick one breaks it into
// leaves, and it is laid in two flat steps of whole art pixels: under the
// trees, and deeper where the forest is thickest. It multiplies what lies
// under it by a shade picked in the screen's colours, so the ground darkens
// alike on the browser's canvas and the app's linear one (an alpha blend
// toward black there lost most of its darkening).
// Unshaded (PIX-330): the ground under it is lit and darkened by the night
// already, so the night's dark (the CanvasModulate) and the lights stay off
// the shade itself. Shaded, it took the dark a second time over the whole
// map, and at a line between two maps the strip of ground one map draws
// past its sprite's edge stood out across the screen, lighter.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/sky_shade.gdshaderinc"

// What each step multiplies the ground by: cooler, never greyer; on the snow
// the sky's own blue.
const vec3 UNDER = vec3(0.78, 0.86, 0.88);
const vec3 DEEP = vec3(0.64, 0.75, 0.8);
const vec3 UNDER_SNOW = vec3(0.77, 0.83, 0.93);
const vec3 DEEP_SNOW = vec3(0.62, 0.7, 0.88);
// Firs that stand apart in the snow, each with its own shadow on it: so much of this.
const float APART = 0.45;
uniform bool snowy = false;
// Whether the map follows the year (Seasons): in winter its snow's blue too.
uniform bool year_life = false;
global uniform vec4 season;
// How much of the forest a pixel must have round it for each step (the
// mask reads 1 inside, a half on its edge), and how far the noise bends it.
const float UNDER_AT = 0.42;
const float DEEP_AT = 0.86;
const float BEND = 0.32;
// The noise's scale, in art pixels; the leaves' and how far they reach.
const float BENDS = 21.0;
const float LEAF = 3.5;
const float LEAVES = 0.13;
// A texel of the mask, in art pixels.
const float CELL = 16.0;

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	// The forest's share round this pixel, filtered between cells: read at an
	// art pixel's middle, or its edge ran across them in a fine comb.
	vec2 px = floor(world_pos);
	float cover = texture(TEXTURE, UV + (px + 0.5 - world_pos) / CELL * TEXTURE_PIXEL_SIZE).r;
	cover += (value_noise(px / BENDS) - 0.5) * 2.0 * BEND + (value_noise(px / LEAF) - 0.5) * 2.0 * LEAVES;
	float white = snowy ? 1.0 : (year_life ? season.w : 0.0);
	vec3 shade = cover > UNDER_AT ? sky_shade(cover > DEEP_AT ? mix(DEEP, DEEP_SNOW, white) : mix(UNDER, UNDER_SNOW, white)) : vec3(1.0);
	COLOR = vec4(to_canvas(snowy ? mix(vec3(1.0), shade, APART) : shade), 1.0);
}
