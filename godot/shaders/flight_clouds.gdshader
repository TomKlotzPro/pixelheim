shader_type canvas_item;
// The clouds a flight on the dragon goes among (features/ride): wisps under them
// and over them, each at its own speed, and the bank that closes on them between
// two maps. They are the drawn clouds whose shadows cross the land
// (cloud_shapes.png: how far each texel lies from a cloud's edge), cut on whole
// art pixels in four flat tones, lit from the upper left. The night darkens them
// with everything else.

#include "res://shaders/linear.gdshaderinc"

uniform sampler2D clouds : filter_linear, repeat_enable;
// Where the view stands in that sky, in art pixels, and how many of the screen's
// go to one.
uniform vec2 at;
uniform float pixel = 2.0;
// How far past their drawn edge they reach, in art pixels: from -64, a clear
// sky, to 64, nothing but cloud.
uniform float reach = -64.0;
uniform float thick = 1.0;
// How long and how flat they lie: the wisps are drawn out by the wind.
uniform vec2 drawn = vec2(1.0);

const float SHEET = 1280.0;
const float REACH = 64.0;

float away(vec2 art) {
	return (textureLod(clouds, art * drawn / SHEET, 0.0).r - 0.5) * 2.0 * REACH;
}

void fragment() {
	vec2 art = floor(FRAGCOORD.xy / pixel) + floor(at) + 0.5;
	float here = away(art);
	if (here >= reach) {
		// Clear sky, most of it: read once.
		discard;
	}
	// What turns up and to the left is in the light.
	float slope = away(art + vec2(4.0, 6.0) / drawn) - here;
	vec3 tone = vec3(0.90, 0.94, 0.95);
	if (slope < -3.2) {
		tone = vec3(1.0, 0.99, 0.95);
	} else if (slope > 5.4) {
		tone = vec3(0.68, 0.77, 0.88);
	} else if (slope > 2.4) {
		tone = vec3(0.80, 0.88, 0.94);
	}
	// Thin at their edge, in one step.
	COLOR = vec4(to_canvas(tone), here < reach - 7.0 ? thick : thick * 0.5);
}
