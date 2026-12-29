shader_type canvas_item;
render_mode unshaded;
// The scenery's shadows (PIX-449), each drawn as coverage alone (white,
// opaque or clear) into its map's group of shadows (ShadowsLayer's
// CanvasGroup), where shadows that meet are one: scenery_shade.gdshader
// darkens the ground under all of them once, in the group's colour.
// A shadow is four vertices on the middle of its footprint, their UVs
// carrying its size and its caster's height (ShadowsLayer._quad): the
// vertex shader spreads them over the footprint and the footprint carried
// along the sun's cast (global `sun`, LightRig, DayNight.sun), and the
// fragment shader asks of each art pixel, at its middle, whether the
// footprint passes over it on its way, so the edges are whole art pixels
// at any zoom. A blob (`walls` off: a tree, a bush, a lamp's foot) is an
// oval with a crown's ragged edge, in two flat tones: whole, then half a
// shade round its rim, wider as it reaches away. A wall (a house) is its
// footprint up to its eaves, then its roof, which narrows to its ridge or its
// point (CUSTOM0), its edge half a shade for a pixel; a round tower is an oval
// of stone.
// It writes coverage, not a colour, so it reads the same on the browser's
// canvas and the app's linear one.

#include "res://shaders/linear.gdshaderinc"

global uniform vec4 sun;
uniform bool walls = false;
// How deep the sea lies (KeptGround.bed_image, `sea_cell` pixels a texel from
// `sea_origin`), where a map has one: water shows the sky, and holds a shadow
// only where its bed is seen. Whole, a lighthouse's ended in a dark fin.
uniform sampler2D sea : filter_linear, repeat_disable, hint_default_black;
uniform vec2 sea_origin = vec2(0.0);
uniform vec2 sea_size = vec2(1.0);
const float SEA_HALF = 0.1;
const float SEA_NONE = 0.45;

// A footprint's depth and its caster's height share the UV's y (PACK in
// ShadowsLayer).
const float PACK = 1024.0;
// The oval's half-shaded rim, a share of its radius: at the foot, and at the
// far end of its cast; and how far leaves break its edge, LEAF pixels each.
const float RIM_NEAR = 0.2;
const float RIM_FAR = 0.45;
const float RAGGED = 0.34;
const float LEAF = 3.0;

// The footprint's middle in the canvas, its half size and where the sun
// carries it, the same over the whole shadow; and where the pixel lies.
varying flat vec2 middle;
varying flat vec2 half_size;
varying flat vec2 cast;
// The roof over the walls: how far its top's middle lies from the footprint's,
// across; its top's half size; and where the sun carries it from the eaves.
varying flat vec3 top;
varying flat vec2 rise;
// Whether it is a round tower's: an oval, with no roof of its own.
varying flat float tower;
varying vec2 canvas_px;

void vertex() {
	vec2 corner = sign(UV);
	float packed = abs(UV.y) - 1.0;
	float tall = floor(packed / PACK);
	half_size = vec2(abs(UV.x) - 1.0, packed - tall * PACK) * 0.5;
	cast = sun.xy * tall;
	top = CUSTOM0.xyz;
	tower = walls && CUSTOM0.w < 0.0 ? 1.0 : 0.0;
	rise = walls ? sun.xy * max(CUSTOM0.w, 0.0) : vec2(0.0);
	middle = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	// Over the footprint where it stands and where the sun carries it, and
	// a pixel round: an art pixel on the edge is drawn whole.
	vec2 low = min(vec2(0.0), cast + rise) - half_size - 1.0;
	vec2 high = max(vec2(0.0), cast + rise) + half_size + 1.0;
	VERTEX += mix(low, high, corner * 0.5 + 0.5);
	canvas_px = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

// Narrows [low, high], the part of the way along `c` the footprint (from
// -h to h on this axis) covers `p`.
void slab(float p, float h, float c, inout float low, inout float high) {
	if (abs(c) < 0.001) {
		if (abs(p) > h) {
			low = 2.0;
		}
		return;
	}
	float a = (p - h) / c;
	float b = (p + h) / c;
	low = max(low, min(a, b));
	high = min(high, max(a, b));
}

// Whether a box `h` either side of its middle, carried along `c`, passes
// over `p` (from its middle where it stands).
bool swept(vec2 p, vec2 h, vec2 c) {
	float low = 0.0;
	float high = 1.0;
	slab(p.x, h.x, c.x, low, high);
	slab(p.y, h.y, c.y, low, high);
	return low <= high;
}

// Narrows [low, high] to where a >= share * b.
void bound(float a, float b, inout float low, inout float high) {
	if (abs(b) < 0.001) {
		low = a < 0.0 ? 2.0 : low;
	} else if (b > 0.0) {
		high = min(high, a / b);
	} else {
		low = max(low, a / b);
	}
}

// Whether the roof over a box `h` passes over `p`: on its way from the eaves
// to its top it narrows from the one's size to the other's.
bool roofed(vec2 p, vec2 h, vec2 at_top) {
	vec2 off = p - cast;
	vec2 way = rise + vec2(top.x, 0.0);
	vec2 less = h - at_top;
	float low = 0.0;
	float high = 1.0;
	bound(h.x - off.x, less.x - way.x, low, high);
	bound(h.x + off.x, less.x + way.x, low, high);
	bound(h.y - off.y, less.y - way.y, low, high);
	bound(h.y + off.y, less.y + way.y, low, high);
	return low <= high;
}

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

// Smooth noise over that hash, 0..1.
float leaves(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 pixel = floor(canvas_px);
	vec2 p = pixel + 0.5 - middle;
	// Coverage in whole pixels of two tones, never dithered (Tom,
	// 2026-11-18: a dithered rim read as a checkerboard on long shadows) nor
	// faded (a smudge beside the art); scenery_shade darkens by it.
	float cover;
	if (walls && tower < 0.5) {
		vec2 within = half_size - 1.0;
		if (swept(p, within, cast) || roofed(p, within, max(top.yz - 1.0, vec2(0.0)))) {
			cover = 1.0;
		} else {
			cover = swept(p, half_size, cast) || roofed(p, half_size, top.yz) ? 0.5 : 0.0;
		}
	} else {
		// The oval nearest `p` on its way, and how far `p` lies from its
		// middle there, in its radii.
		vec2 r = max(half_size, vec2(0.5));
		vec2 q = p / r;
		vec2 v = cast / r;
		float t = clamp(dot(q, v) / max(dot(v, v), 0.0001), 0.0, 1.0);
		// Each caster's leaves its own, still while its shadow turns; stone has
		// none, and its edge half a shade for a pixel.
		float d = length(q - t * v) + (walls ? 0.0 : (leaves((p + middle) / LEAF) - 0.5) * RAGGED);
		cover = d < 1.0 - (walls ? 1.0 / r.x : mix(RIM_NEAR, RIM_FAR, t)) ? 1.0 : (d < 1.0 ? 0.5 : 0.0);
	}
	float deep = texture(sea, (pixel + 0.5 - sea_origin) / sea_size).r;
	cover = deep > SEA_NONE ? 0.0 : (deep > SEA_HALF ? min(cover, 0.5) : cover);
	COLOR = vec4(1.0, 1.0, 1.0, cover);
}
