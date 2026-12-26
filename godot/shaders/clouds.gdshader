shader_type canvas_item;
render_mode blend_mul;
// Cloud shadows drifting over the open land by day (PIX-223, their shapes
// cloud_shape.gdshaderinc). What lies under is multiplied by the sky's own
// blue, so the grass in shade is cooler, never greyer. LightRig passes the
// view and the shadows' `depth`, none indoors, underground or at night,
// when the air's pass lays them (atmosphere.gdshader).

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/sky_shade.gdshaderinc"
#include "res://shaders/cloud_shape.gdshaderinc"

uniform sampler2D clouds : filter_linear_mipmap, repeat_enable;
// The world under the screen: its top-left corner and size, in pixels.
uniform vec2 view_origin;
uniform vec2 view_size = vec2(320.0, 180.0);
// What the land under a shadow is multiplied by at its full `depth`.
uniform vec3 shade = vec3(0.8, 0.88, 0.99);
uniform float depth = 1.0;

void fragment() {
	float shadow = cloud_shadow(clouds, view_origin + UV * view_size, 0.0);
	COLOR = vec4(to_canvas(mix(vec3(1.0), sky_shade(shade), shadow * depth)), 1.0);
}
