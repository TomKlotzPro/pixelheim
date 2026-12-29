shader_type canvas_item;
render_mode blend_mul, unshaded;
// What of the old whale lies under the sea (Whale): her sheets
// (tools/hand/whale.py) say how dark it is over each pixel of her, and the
// sea's own drawing is darkened by it, so the swell, the moon and a lamp's
// light go on over her, by any hour. Its rows slip aside a pixel as the waves
// go over.

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"

// How far she has come up into sight.
uniform float seen : hint_range(0.0, 1.0) = 1.0;

// The sea over her thin parts and her edge, her back, and her side.
const vec3 SUNK[4] = vec3[4](vec3(1.0), vec3(0.7, 0.79, 0.86), vec3(0.48, 0.59, 0.73), vec3(0.36, 0.47, 0.64));

varying vec2 plane_px;

void vertex() {
	plane_px = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy + plane_origin;
}

void fragment() {
	float slips = floor(1.2 * sin(floor(plane_px.y) * 0.8 + world_time * 1.3) + 0.5);
	int dark = int(texture(TEXTURE, UV + vec2(slips, 0.0) * TEXTURE_PIXEL_SIZE).r * 3.2);
	COLOR = vec4(to_canvas(mix(vec3(1.0), SUNK[dark], seen)), 1.0);
}
