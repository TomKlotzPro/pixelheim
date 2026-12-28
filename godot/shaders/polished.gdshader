shader_type canvas_item;
render_mode blend_add;
// What the Kings' Vault's polished stone throws back (PolishedFloor): light,
// added to the floor's own, so its joints and its cracks stay. The walls, whole,
// from each one's foot out; and whoever stands on it, drawn upside down by the
// node. Nothing on a carpet.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"
#include "res://shaders/plain_light.gdshaderinc"

// The dungeon's picture, a texel a pixel: red, how many pixels out from the
// foot of the wall over it (0: none near); green, whether it is polished.
uniform sampler2D feet : filter_nearest, repeat_disable, hint_default_black;
// How far up and left of the map its first pixel lies.
uniform float edge = 0.0;
// PolishedFloor.HIGH.
uniform float high = 40.0;

// How much of a wall shows at its very foot.
const float WALLS = 0.8;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
// Added to the screen's own colours as much shows more than added to light.
const float ADDS = 0.6;
#else
const float ADDS = 1.0;
#endif

varying vec2 world_pos;
varying vec4 strip;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	strip = COLOR;
}

void fragment() {
	vec2 px = floor(world_pos + edge) + 0.5;
	vec2 here = texture(feet, px / vec2(textureSize(feet, 0))).rg;
	vec4 seen = texture(TEXTURE, UV);
	float much = strip.a;
	if (strip.r < 0.5) {
		// The walls: a hair out of true from one course of stones to the next.
		float out_from = floor(here.r * 255.0 + 0.5);
		float slips = floor(value_noise(vec2(px.x / 31.0, px.y / 4.0)) * 3.0) - 1.0;
		seen = texture(TEXTURE, (px + vec2(slips, 1.0 - 2.0 * out_from)) * TEXTURE_PIXEL_SIZE);
		much = out_from < 0.5 ? 0.0 : WALLS * (1.0 - out_from / high);
	}
	COLOR = vec4(seen.rgb, seen.a * much * ADDS * step(0.5, here.g));
}
