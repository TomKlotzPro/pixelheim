shader_type canvas_item;
render_mode unshaded;
// A piece of blown glass (Glass, GlassArt), worked out from the five numbers that keep
// it, a pixel at a time: on the bench as it is turned, white hot to clear, and wherever
// it hangs afterwards, lit from within.

#include "res://shaders/linear.gdshaderinc"

uniform vec2 box = vec2(32.0);
// Where the pipe or the cord holds it, in the box's pixels, and which way it points from there.
uniform vec2 from = vec2(16.0, 2.0);
uniform vec2 ahead = vec2(0.0, 1.0);
// How wide, how long, how far its weight has gone to its foot, how far its end is off its line.
uniform vec4 shape = vec4(8.0, 16.0, 0.0, 0.0);
uniform float hat = 0.0;
uniform float spin = 0.0;
uniform float heat = 0.0;
// Its grain's four tones, from dark to light.
uniform vec3 tones[4];

float across(float t) {
	if (hat > 0.5) {
		return t < 0.72 ? 0.52 + 0.06 * t : 1.0;
	}
	float x = pow(t, 1.0 + shape.z * 1.3) * 2.0 - 1.0;
	return max(sqrt(max(0.0, 1.0 - x * x)), 0.24 * (1.0 - t * 3.0));
}

void fragment() {
	vec2 at = floor(UV * box) + 0.5 - from;
	vec2 side = vec2(-ahead.y, ahead.x);
	if (side.y < 0.0) {
		side = -side;
	}
	float t = dot(at, ahead) / shape.y;
	float wide = shape.x * across(clamp(t, 0.0, 1.0));
	float d = (dot(at, side) - shape.w * t * t) / max(wide, 0.5);
	if (t < 0.0 || t > 1.0 || abs(d) > 1.0) {
		COLOR = vec4(0.0);
	} else {
		float lies = hat > 0.5 ? (t > 0.72 ? 0.5 : -0.1) : clamp(pow(t, 1.0 + shape.z * 1.3) * 2.0 - 1.0, -1.0, 1.0) * 0.85;
		vec2 faces = ahead * lies + side * d;
		float light = dot(faces, vec2(-0.6, -0.8));
		float rim = (1.0 - abs(d)) * wide;
		float end = (1.0 - t) * shape.y;
		int tone = light > 0.5 ? 3 : light > 0.0 ? 2 : light > -0.55 ? 1 : 2;
		// Its colour went in as grain: it runs round it, and turns with it.
		float runs = sin((asin(clamp(d, -1.0, 1.0)) + spin) * 2.0 + t * 5.0);
		if (shape.x > 9.0 && runs > 0.72) {
			tone = min(tone + 1, 3);
		}
		if (rim < max(1.0, shape.x * 0.07) || end < 1.0) {
			tone = light > 0.0 ? 1 : 0;
		}
		vec3 c = tones[tone];
		// White, straw, orange, and the last of the red, cooling from its skin in.
		float hot = heat + light * 0.06 + (rim < 2.0 ? -0.06 : 0.0);
		if (hot > 0.74) {
			c = tone == 3 ? vec3(1.0, 0.984, 0.847) : tone == 2 ? vec3(1.0, 0.93, 0.6) : tone == 1 ? vec3(1.0, 0.82, 0.38) : vec3(0.95, 0.62, 0.22);
		} else if (hot > 0.5) {
			c = tone == 3 ? vec3(1.0, 0.878, 0.478) : tone == 2 ? vec3(0.984, 0.706, 0.25) : tone == 1 ? vec3(0.918, 0.478, 0.18) : vec3(0.66, 0.25, 0.18);
		} else if (hot > 0.28) {
			vec3 red = tone == 3 ? vec3(0.984, 0.706, 0.25) : tone == 2 ? vec3(0.918, 0.478, 0.18) : vec3(0.66, 0.25, 0.18);
			c = mix(c, red, hot > 0.38 ? 0.7 : 0.4);
		}
		// The day, or the fire, caught in its shoulder.
		vec2 glint = faces - vec2(-0.42, -0.5);
		if (dot(glint, glint) < (shape.x > 9.0 ? 0.03 : 0.07)) {
			c = vec3(1.0, 0.984, 0.925);
		}
		COLOR = vec4(to_canvas(c), 1.0);
	}
}
