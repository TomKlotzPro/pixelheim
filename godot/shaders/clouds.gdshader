shader_type canvas_item;
render_mode blend_mul;
// Cloud shadows drifting over the open land by day (PIX-223): a seamless
// noise laid on the world (not the screen, so the shadows stay on the ground
// as the camera moves), drifting on the world's clock. Each art pixel is
// shaded whole, in two flat tones with an edge of whole pixels, as the art
// is drawn: a rim, then the shadow. Faded over a cell and dithered they
// lay on the grass as grey smudges. What lies under is multiplied by the
// sky's own blue, so the grass in shade is cooler, never greyer. LightRig
// passes the view and the shadows' `depth`, none indoors, underground or
// at night.

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"

uniform sampler2D clouds : filter_linear, repeat_enable;
// The world under the screen: its top-left corner and size, in pixels.
uniform vec2 view_origin;
uniform vec2 view_size = vec2(320.0, 180.0);
// How big the clouds are (pixels of world per noise tile) and how fast and
// which way they drift (pixels per second of the world's clock).
uniform float scale = 760.0;
uniform vec2 drift = vec2(7.0, 2.5);
// What the land under a shadow is multiplied by at its full `depth`, and the
// noise's level where its rim begins and where the shadow does.
uniform vec3 shade = vec3(0.8, 0.88, 0.99);
uniform float depth = 1.0;
uniform float rim_from = 0.61;
uniform float full_from = 0.635;

void fragment() {
	// The drift in whole pixels: the shadow steps over the art, its edge
	// never crawling between two pixels of it.
	vec2 px = floor(view_origin + UV * view_size) - floor(drift * world_time);
	float cover = texture(clouds, px / scale).r;
	float shadow = cover > full_from ? 1.0 : (cover > rim_from ? 0.5 : 0.0);
	COLOR = vec4(to_canvas(mix(vec3(1.0), shade, shadow * depth)), 1.0);
}
