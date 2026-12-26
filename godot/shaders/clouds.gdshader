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
#include "res://shaders/sky_shade.gdshaderinc"

uniform sampler2D clouds : filter_linear_mipmap, repeat_enable;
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
uniform float rim_from = 0.6;
uniform float full_from = 0.625;
const float RAGS = 150.0;
const float RAGGED = 0.07;
// And its last pixels, broken into strokes as the grass's drifts are: three
// times as tall as they are wide.
const vec2 STROKES = vec2(29.0, 87.0);
const float STROKED = 0.05;
// How far under its shapes' level the masses they lie in may fall.
const float ALOFT = 0.02;

void fragment() {
	// The drift in whole pixels: the shadow steps over the art, its edge
	// never crawling between two pixels of it.
	vec2 px = floor(view_origin + UV * view_size) - floor(drift * world_time);
	// The noise's broad shapes, where a mass of them lies, its small ones only
	// to break their edge: a crumb no cloud throws read as a stain on a road.
	float rags = (textureLod(clouds, px / RAGS, 0.0).r - 0.5) * RAGGED + (textureLod(clouds, px / STROKES, 0.0).r - 0.5) * STROKED;
	float cover = min(textureLod(clouds, px / scale, 3.0).r + rags, textureLod(clouds, px / scale, 4.5).r + ALOFT + rags * 0.4);
	float shadow = cover > full_from ? 1.0 : (cover > rim_from ? 0.5 : 0.0);
	COLOR = vec4(to_canvas(mix(vec3(1.0), sky_shade(shade), shadow * depth)), 1.0);
}
