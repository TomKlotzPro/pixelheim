shader_type canvas_item;
// What grows, as our own hand drew it (Woods, WorldArt's "nature"): the oaks
// and the pines, the bushes, the ferns, the reeds and the wheat, one material
// for them all, so a wood is drawn in one go. In the wind the crown leans in
// whole art pixels, each row by how high it stands, over a trunk that stays
// (a low thing bends from its foot); each on its own beat, downwind in a gust
// (wind.gdshaderinc), still with Reduce motion. Whoever stands behind it is
// seen through it (see_through.gdshaderinc: its sprite's origin is its foot).
// It takes the night's blue, the moon's silver on its top and its left, and
// near a lamp the lamp's own colour down that side (relief.gdshaderinc's
// RELIEF_RIM, read where the wind has moved it); its light is painted in, so
// Light relief leaves it flat.

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/see_through.gdshaderinc"
#define RELIEF_RIM
#include "res://shaders/relief.gdshaderinc"

// A picture this many rows high or more is a tree: the lowest TRUNK of it
// stands still. Its top moves a pixel for every REACH rows, at a lean of 1.
// Many pieces drawn by one node, flat on the ground (`strewn`): each leans
// by where its own picture lies. A rock, a log, a mushroom is `still`.
uniform bool strewn = false;
uniform bool still = false;
// What is sown is waded into (`wade`): it hides whoever stands in it to the
// waist, no more, so it never opens round them.
uniform bool wade = false;
const float TREE = 30.0;
const float TRUNK = 0.33;
const float REACH = 34.0;

varying vec2 canvas_pos;
varying float foot;
varying float lean;
varying vec4 tint;

void vertex() {
	vec2 at = MODEL_MATRIX[3].xy;
	canvas_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	foot = at.y;
	lean = wind_lean(at, at.x * 0.37 + at.y * 0.11);
	tint = COLOR;
}

void fragment() {
	// This texel in its piece (its region of the sheet, in whole texels), and
	// the one the wind has put there.
	vec2 corner = round(REGION_RECT.xy / TEXTURE_PIXEL_SIZE);
	vec2 size = round(REGION_RECT.zw / TEXTURE_PIXEL_SIZE);
	vec2 at = floor(UV / TEXTURE_PIXEL_SIZE) - corner;
	float leans = still ? 0.0 : lean;
	if (strewn) {
		vec2 lies = round(canvas_pos - at - 0.5);
		leans = wind_lean(lies, lies.x * 0.37 + lies.y * 0.11);
	}
	float moves = size.y * (size.y < TREE ? 1.0 : 1.0 - TRUNK);
	at.x -= floor(leans * clamp(1.0 - at.y / moves, 0.0, 1.0) * max(size.y / REACH, 0.7) + 0.5);
	vec2 last = size - 1.0;
	COLOR = at.x < 0.0 || at.x > last.x ? vec4(0.0) : tint * texelFetch(TEXTURE, ivec2(corner + at), 0);
	COLOR.a *= wade ? 1.0 : see_through(canvas_pos, foot);
	NORMAL_MAP = RELIEF_FLAT;
	rim_open = vec4(0.0);
	if (light_rim > 0.0 && COLOR.a >= 0.5) {
		vec4 near = vec4(texelFetch(TEXTURE, ivec2(corner + clamp(at - vec2(1.0, 0.0), vec2(0.0), last)), 0).a,
			texelFetch(TEXTURE, ivec2(corner + clamp(at + vec2(1.0, 0.0), vec2(0.0), last)), 0).a,
			texelFetch(TEXTURE, ivec2(corner + clamp(at - vec2(0.0, 1.0), vec2(0.0), last)), 0).a,
			texelFetch(TEXTURE, ivec2(corner + clamp(at + vec2(0.0, 1.0), vec2(0.0), last)), 0).a);
		vec4 next = vec4(texelFetch(TEXTURE, ivec2(corner + clamp(at - vec2(2.0, 0.0), vec2(0.0), last)), 0).a,
			texelFetch(TEXTURE, ivec2(corner + clamp(at + vec2(2.0, 0.0), vec2(0.0), last)), 0).a,
			texelFetch(TEXTURE, ivec2(corner + clamp(at - vec2(0.0, 2.0), vec2(0.0), last)), 0).a, 1.0);
		rim_open = rim_sides(near, next, REGION_RECT);
	}
	MOONLIT_SKY;
}
