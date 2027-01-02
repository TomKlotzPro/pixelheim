shader_type canvas_item;
// Undertow seen through its sea (features/isle_drowned): its ground, or a house on it,
// painted dry, under `level` pixels of water. What is under is bent a pixel by the
// swell, goes green then blue with the depth, in whole tones, and has the light's net
// play over it; where the sea cuts a wall there is a line of foam. Everything moves by
// whole pixels. Still with Reduce motion (`seconds` stands).

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/plain_light.gdshaderinc"

uniform float level = 112.0;
uniform float seconds = 0.0;
// A house's foot, in the same heights; the ground has each pixel's own in `deep`.
uniform float stands = 0.0;
uniform bool flat_ground = false;
uniform sampler2D deep : filter_nearest, repeat_disable;

const float SINK = 64.0;
const vec3 FOAM = vec3(0.776, 0.937, 0.816);
const vec3 SHALLOW = vec3(0.275, 0.647, 0.643);
const vec3 DEEP_SEA = vec3(0.118, 0.353, 0.514);

varying vec2 at;
varying float foot;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	foot = MODEL_MATRIX[3].y;
}

// The light's net on the bottom: where two slow swells cross.
float net(vec2 p, float t) {
	float a = p.x * 0.135 + 1.7 * sin(p.y * 0.071 + t * 0.55);
	float b = p.y * 0.19 + 1.7 * sin(p.x * 0.058 - t * 0.43);
	return abs(sin(a) + sin(b));
}

void fragment() {
	vec2 p = floor(at);
	float swell = sin(p.x * 0.11 + seconds * 1.9) + sin(p.x * 0.043 - seconds * 1.1);
	float high = flat_ground ? floor(texture(deep, UV).r * 255.0 + 0.5) - SINK : stands + foot - p.y;
	float under = level - high + (flat_ground ? 0.0 : floor(swell * 0.8 + 0.5));
	vec2 uv = UV;
	if (under > 3.0) {
		uv.x += floor(sin(p.y * 0.21 + seconds * 1.6) * 1.2 + 0.5) * TEXTURE_PIXEL_SIZE.x;
	}
	vec4 c = texture(TEXTURE, uv);
	vec3 rgb = to_display(c.rgb);
	// A pool is only one while it is out.
	if (flat_ground && under > 2.0 && texture(deep, UV).b > 0.5) {
		rgb = vec3(0.27, 0.32, 0.435);
	}
	if (under > 0.0) {
		float k = under < 4.0 ? 0.22 : under < 12.0 ? 0.34 : under < 40.0 ? 0.42 : under < 80.0 ? 0.5 : 0.57;
		vec3 sea = mix(SHALLOW, DEEP_SEA, under < 12.0 ? 0.0 : under < 40.0 ? 0.3 : under < 80.0 ? 0.55 : 0.75);
		rgb = mix(rgb * vec3(0.78, 0.98, 1.0), sea, k);
		float lit = net(p, seconds);
		rgb += (lit < 0.1 ? 0.13 : lit < 0.2 ? 0.055 : 0.0) * vec3(0.75, 1.0, 0.9) * (under < 4.0 ? 0.4 : 1.0);
		if (under < (flat_ground ? 1.0 : 1.5)) {
			rgb = mix(rgb, FOAM, flat_ground ? 0.55 : 0.85);
		}
	} else if (flat_ground && under > -4.0) {
		// Wet where it has just been.
		rgb *= 0.86;
	}
	float seen = flat_ground ? texture(deep, UV).g : 1.0;
	COLOR = vec4(to_canvas(rgb), c.a * seen) * vec4(1.0);
}
