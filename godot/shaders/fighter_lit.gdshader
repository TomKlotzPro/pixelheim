shader_type canvas_item;
render_mode unshaded;
// What shines of a great foe over its body (EnemyDrawing.shine_on): its own
// brightness at any hour, and open round the hero where its body is
// (fighter.gdshader), or its seams lay across them.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/see_through.gdshaderinc"

uniform float stands = 0.0;
varying vec2 canvas_pos;
varying float foot;

void vertex() {
	canvas_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	foot = MODEL_MATRIX[3].y + stands;
}

void fragment() {
	COLOR.a *= body_left(canvas_pos, foot);
}
