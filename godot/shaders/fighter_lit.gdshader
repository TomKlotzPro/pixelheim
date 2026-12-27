shader_type canvas_item;
render_mode unshaded;
// What shines of a great foe over its body (EnemyDrawing.shine_on): its own
// brightness at any hour, but where it shows who stands behind it, as its
// body does (fighter.gdshader), or its seams lay across them.

#include "res://shaders/linear.gdshaderinc"
uniform float stands = 0.0;
uniform float seen_as = -1.0;
#define SEEN_OWN seen_as
#include "res://shaders/see_through.gdshaderinc"

varying vec2 canvas_pos;
varying float foot;

void vertex() {
	canvas_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	foot = MODEL_MATRIX[3].y + stands;
}

void fragment() {
	COLOR.a *= shows_someone(canvas_pos, foot) ? 0.0 : 1.0;
}
