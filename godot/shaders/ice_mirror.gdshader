shader_type canvas_item;
// What black ice shows of who stands on it (IceMirror): their picture, drawn
// upside down by the node, in the ice's own dark blue, and only where the
// black ice lies (frozen.gdshader's glaze_map).

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/plain_light.gdshaderinc"

uniform sampler2D glaze_map : filter_linear, repeat_disable, hint_default_black;
uniform vec2 map_pixels = vec2(16.0);

// The ice in between: it takes the red first, and some of every colour.
const vec3 THROUGH = vec3(0.5, 0.72, 0.9);
const float GREYED = 0.35;
// The ice's bright edge shows nothing.
const float INSIDE = 0.62;

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec3 seen = to_display(COLOR.rgb);
	seen = mix(seen, vec3(dot(seen, vec3(0.299, 0.587, 0.114))), GREYED) * THROUGH;
	COLOR.rgb = to_canvas(seen);
	COLOR.a *= step(INSIDE, texture(glaze_map, (floor(world_pos) + 0.5) / map_pixels).r);
}
