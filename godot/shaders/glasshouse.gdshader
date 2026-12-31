shader_type canvas_item;
render_mode unshaded;
// The winter garden's glass (Glasshouse): what its panes show under the sky
// there is, its stars and its moon at night, each star on a beat of its own,
// and the rain running down it, a drop to a column of pixels.

#include "wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"

uniform sampler2D lit : source_color, filter_nearest;
uniform vec4 sky : source_color = vec4(1.0);
uniform float night = 0.0;
uniform float rain = 0.0;

varying vec2 at;

float dice(float n) {
	return fract(sin(n * 12.9898) * 43758.5453);
}

void vertex() {
	at = VERTEX;
}

void fragment() {
	vec4 seen = texture(TEXTURE, UV);
	seen.rgb = to_display(seen.rgb);
	vec3 above = to_display(sky.rgb);
	float bright = dot(seen.rgb, vec3(0.3, 0.6, 0.1));
	// A shower takes the blue out of the day.
	vec3 look = mix(seen.rgb, vec3(bright) * vec3(0.92, 0.98, 1.04), rain * 0.65) * above;
	vec2 dot_at = floor(at);
	float own = dice(dot_at.x + dot_at.y * 57.0);
	vec4 star = texture(lit, UV);
	look = mix(look, to_display(star.rgb) * (0.8 + 0.2 * sin(world_time * (0.7 + own * 1.8) + own * 40.0)), star.a * night);
	// Only on the glass: the iron and the vine are on this side of it.
	float column = dice(dot_at.x);
	float round_ = 30.0 + 34.0 * dice(dot_at.x + 31.0);
	float below = mod(floor(world_time * (12.0 + 26.0 * column)) + column * 199.0 - dot_at.y, round_);
	float drop = step(below, 1.0) + 0.45 * step(below, 2.0 + 4.0 * column);
	look += vec3(0.2, 0.24, 0.27) * drop * step(dice(dot_at.x + 77.0), rain * 0.5) * step(0.3, bright) * (0.35 + 0.65 * above.g);
	COLOR = vec4(to_canvas(look), seen.a);
}
