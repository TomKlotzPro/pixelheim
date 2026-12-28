shader_type canvas_item;
render_mode unshaded, blend_mul;
// The shade under whoever stands there (EnemyDrawing.ground_shadow), of the
// colour everything else throws on that land (scenery_shade.gdshader): a
// black one was grey on the snow, among blue ones. As strong as its picture's
// alpha, at any hour.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/sky_shade.gdshaderinc"

void fragment() {
	COLOR = vec4(to_canvas(mix(vec3(1.0), sky_shade(SHADE), COLOR.a)), 1.0);
}
