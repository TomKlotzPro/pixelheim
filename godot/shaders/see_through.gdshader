shader_type canvas_item;
// A prop drawn as it is, the hero it stands over seen through it (PIX-429,
// see_through.gdshaderinc): the roofed well and the other
// props of tiles, the mire's reeds. Its sprite's origin is its foot
// (MapLayer.see_through). The lamps and the lantern shape it, domed from its
// outline (Light relief, PIX-528, PIX-529, relief.gdshaderinc), and in the
// dark rim its side facing them (PIX-531, RELIEF_RIM).

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/see_through.gdshaderinc"
#define RELIEF_RIM
#include "res://shaders/relief.gdshaderinc"

// A length of something that goes on behind it, away from us (a rampart up the
// screen): its far side is no edge, so it is neither rounded nor rimmed there.
uniform bool goes_on = false;

varying vec2 canvas_pos;
varying float foot;

void vertex() {
	canvas_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	foot = MODEL_MATRIX[3].y;
}

void fragment() {
	if (relief > 0.0 && !goes_on) {
		NORMAL_MAP = RELIEF_SHAPE(RELIEF_DOMED, false);
	} else {
		NORMAL_MAP = RELIEF_FLAT;
	}
	RIM_FIND(0);
	if (goes_on && rim_out.y < -0.3) {
		rim_out = vec3(0.0);
	}
	MOONLIT_SKY;
	SEE_THROUGH_RIMMED;
}
