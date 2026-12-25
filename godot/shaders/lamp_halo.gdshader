shader_type canvas_item;
render_mode blend_add, unshaded;
// A lamp's halo in the open (its texture) and the moths that come to its
// glass (Lights.lamp_halo): one with its wings, two more only specks, each
// on loops of its own that never close, in to the glass and off again. From
// the world's clock alone (no dice: a stepped run draws them the same); none
// in the rain, nor under reduced motion.

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"

// How hard it rains is its z (puddles.gdshader).
global uniform vec4 ground_wet;

const int MOTHS = 3;
const vec3 WING = vec3(0.7, 0.62, 0.48);

varying flat vec2 lamp_at;

void vertex() {
	lamp_at = MODEL_MATRIX[3].xy + plane_origin;
}

void fragment() {
	if (world_wind > 0.0 && ground_wet.z <= 0.0) {
		// From the glass, in art pixels.
		vec2 px = floor(UV / TEXTURE_PIXEL_SIZE) - floor(0.5 / TEXTURE_PIXEL_SIZE);
		for (int i = 0; i < MOTHS; i++) {
			float own = fract(sin(dot(lamp_at, vec2(0.127, 0.311)) + float(i) * 2.7) * 437.5);
			float t = world_time * (0.8 + 0.5 * own) + own * 60.0;
			float turn = t * 2.1 + 1.4 * sin(t * 0.57);
			vec2 at = floor(vec2(cos(turn), 0.7 * sin(turn)) * (7.0 + 2.5 * sin(t * 0.83) + sin(t * 2.9)) + 0.5);
			vec2 off = px - at;
			bool open = fract(t * 5.0) < 0.5;
			bool wings = i == 0 && open ? off.y == -1.0 && abs(off.x) == 1.0 : off == vec2(0.0, -1.0) && (i == 0 || open);
			if (off == vec2(0.0) || wings) {
				COLOR = vec4(to_canvas(WING), 1.0);
			}
		}
	}
}
