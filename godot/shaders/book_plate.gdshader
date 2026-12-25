shader_type canvas_item;
// A chapter's plate painting itself in on its page (ChapterScreen): the
// washes first, in strokes of a broad brush laid from the top down, then the
// ink close behind, in short strokes of the pen. A wash is the plate without
// its pen: each pixel the lightest of the nine round it, which leaves no
// line a pixel or two wide.

#include "res://shaders/linear.gdshaderinc"

// How far it has come, 0 to 1.
uniform float painted = 1.0;
// How tall a stroke of each is, in the plate's pixels, and the share of the
// time each takes: the ink starts before the last wash is down.
const float BRUSH = 17.0;
const float PEN = 4.0;
const float SHARE = 0.62;

float grain(vec2 cell) {
	return fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
}

// When strokes `tall` high come to the pixel `at` of the plate, 0 to 1: each
// from the left, a little after the one above, its end `ragged`.
float comes(vec2 at, vec2 size, float tall, float ragged) {
	float stroke = floor(at.y / tall);
	float way = 0.45 * at.x / size.x + 0.55 * stroke * tall / size.y;
	return way * (1.0 - ragged) + grain(vec2(floor(at.y / min(tall, 2.0)), stroke)) * ragged;
}

void fragment() {
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 at = floor(UV * size);
	if (painted < SHARE * comes(at, size, BRUSH, 0.16)) {
		COLOR.a = 0.0;
	} else if (painted < 1.0 - SHARE + SHARE * comes(at, size, PEN, 0.3)) {
		float lightest = -1.0;
		for (int y = -1; y <= 1; y++) {
			for (int x = -1; x <= 1; x++) {
				vec4 near = texture(TEXTURE, UV + vec2(float(x), float(y)) * TEXTURE_PIXEL_SIZE);
				float light = dot(to_display(near.rgb), vec3(0.3, 0.6, 0.1));
				if (near.a > 0.5 && light > lightest) {
					lightest = light;
					COLOR.rgb = near.rgb;
				}
			}
		}
	}
}
