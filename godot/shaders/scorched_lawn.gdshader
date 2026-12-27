shader_type canvas_item;
// The lawns the Night of Ash burnt (ScorchedLawns): one sprite over the town's
// grass, of how hard each cell burnt, scaled to the cells and filtered between
// them. Drawn in the land's own hand, from its sheets and as it is read there
// (meadow.gdshaderinc's words, of which this keeps the few it needs): the Ash's
// cinders by the walls, an ember breathing in them here and there, then charred
// stubble, then grass as dry as the south's; each lies in calm drifts, and its
// edge wanders and breaks into blades. Lit as the ground under it is.

#include "res://shaders/linear.gdshaderinc"

global uniform float world_time;
uniform sampler2D land_sheet : filter_nearest, repeat_disable;
uniform sampler2D land_shapes : filter_linear, repeat_enable;
uniform sampler2D land_grain : filter_nearest, repeat_enable;
const float CELL = 16.0;
const int LAND_CODE = 16;
const int INKS_ROW = 512;
const int LAND_DRY = 0;
const int LAND_ASH = 7;
const int LAND_MARKS = 13;
// kit.py's `blackstraw`.
const vec3 STUBBLE[6] = vec3[6](
	vec3(0.165, 0.125, 0.220),
	vec3(0.259, 0.204, 0.278),
	vec3(0.384, 0.314, 0.325),
	vec3(0.529, 0.439, 0.325),
	vec3(0.702, 0.604, 0.400),
	vec3(0.863, 0.784, 0.545));
// How hard a pixel must have burnt to be cinders, stubble and dry grass; how
// far the land's broad swings and its fray move those lines.
const vec3 BURNT = vec3(0.74, 0.36, 0.09);
const float WANDER = 0.55;
const float FRAY = 0.16;

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float ground_hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

vec3 land_ink(int land, int tone) {
	return texelFetch(land_sheet, ivec2(clamp(tone, 0, 7), INKS_ROW + land), 0).rgb;
}

vec4 land_block(vec2 px, float side) {
	float row = floor(px.y / side);
	float shift = floor(ground_hash(vec2(row, side + 4.5)) * side);
	float column = floor((px.x + shift) / side);
	return vec4(column, row, px.x + shift - column * side, px.y - row * side);
}

int land_mark(vec4 block, float side, vec2 at, float pick, int channel) {
	float x = fract(pick * 57.31) < 0.5 ? side - 1.0 - block.z : block.z;
	return int(texelFetch(land_sheet, ivec2(at * side + vec2(x, block.w)), 0)[channel] * 255.0 + 0.5) / LAND_CODE;
}

void fragment() {
	vec2 px = floor(world_pos);
	vec3 broad = texture(land_shapes, (px + 0.5) / 1024.0).rgb;
	vec3 fine = texelFetch(land_grain, ivec2(px) & ivec2(255), 0).rgb;
	int packed = int(fine.b * 255.0 + 0.5);
	// The blades of the ground below stand up over it.
	float burnt = texture(TEXTURE, UV + vec2(0.0, float(packed & 7)) * TEXTURE_PIXEL_SIZE / CELL).r;
	float at = burnt + ((broad.b - 0.5) * WANDER + (float(packed >> 3) / 31.0 - 0.5) * FRAY) * smoothstep(0.0, 0.2, burnt);
	float n = 0.62 * broad.r + 0.38 * fine.r;
	vec4 block = land_block(px, 32.0);
	float pick = ground_hash(block.xy + 0.5);
	int tuft = land_mark(block, 32.0, vec2(floor(pick * 8.0), 1.0 + floor(fract(pick * 13.7) * 5.0)), pick, 0);
	int tone = tuft > 0 && tuft < 8 ? tuft - 1 : (n < 0.37 ? 2 : (n > 0.6 ? 4 : 3));
	vec4 laid = vec4(0.0);
	if (at > BURNT.x) {
		// (What stood there is stalks.)
		tone = tuft > 4 && tuft < 8 ? 0 : (n < 0.45 ? 1 : (n > 0.62 ? 3 : 2));
		block = land_block(px, 128.0);
		pick = ground_hash(block.xy + 0.5);
		int code = land_mark(block, 128.0, vec2(floor(pick * 2.0), floor(fract(pick * 13.7) * 2.0)), pick, 1);
		if (code == 14 && fract(world_time * 0.13 + ground_hash(floor(px / 3.0))) < 0.3) {
			code = 15;
		}
		laid = vec4(code < 8 ? land_ink(LAND_ASH, code == 0 ? tone : max(code - 2, 0)) : land_ink(LAND_MARKS, code - 8), 1.0);
	} else if (at > BURNT.y) {
		laid = vec4(STUBBLE[min(tone, 5)], 1.0);
	} else if (at > BURNT.z) {
		laid = vec4(land_ink(LAND_DRY, tone), 1.0);
	}
	COLOR = vec4(to_canvas(laid.rgb), laid.a);
}
