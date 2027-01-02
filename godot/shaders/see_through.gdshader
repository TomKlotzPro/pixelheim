shader_type canvas_item;
// A prop drawn as it is, the hero behind it a line of light in it (PIX-429,
// see_through.gdshaderinc): the roofed well and the other
// props of tiles, the mire's reeds. Its sprite's origin is its foot
// (MapLayer.see_through). The lamps and the lantern shape it, domed from its
// outline (Light relief, PIX-528, PIX-529, relief.gdshaderinc), and in the
// dark rim its side facing them (PIX-531, RELIEF_RIM).

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/see_through.gdshaderinc"
#include "res://shaders/season.gdshaderinc"
// How far right in the sheet its season lies.
varying flat float season_at;
#define PIECE_RECT (REGION_RECT + vec4(season_at * TEXTURE_PIXEL_SIZE.x, 0.0, 0.0, 0.0))
#define RELIEF_RIM
#include "res://shaders/relief.gdshaderinc"

// As wide as a year's sheet, with no year in it (the courier's boat): read where it lies.
uniform bool yearless = false;
// A length of something that goes on behind it, away from us (a rampart up the
// screen): where its picture ends is no edge, so it is neither rounded nor rimmed.
uniform bool goes_on = false;
// A figure of stone no wider than they are (DungeonLayer): whoever goes behind
// it is out of sight for the second it takes.
uniform bool hides = false;

varying vec2 canvas_pos;
varying float foot;

void vertex() {
	canvas_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	foot = MODEL_MATRIX[3].y;
	season_at = yearless ? 0.0 : season_px(MODEL_MATRIX[3].xy, TEXTURE_PIXEL_SIZE);
	UV.x += season_at * TEXTURE_PIXEL_SIZE.x;
}

void fragment() {
	if (relief > 0.0 && !goes_on) {
		NORMAL_MAP = RELIEF_SHAPE(RELIEF_DOMED, false);
	} else {
		NORMAL_MAP = RELIEF_FLAT;
	}
	RIM_FIND(0);
	if (goes_on) {
		rim_out = vec3(0.0);
	}
	MOONLIT_SKY;
	if (!hides) {
		SEE_THROUGH_RIMMED;
	}
}
