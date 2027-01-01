shader_type canvas_item;
render_mode unshaded;
// An iron on Hilda's anvil (ForgeScreen): its picture says in red how light each pixel is, in
// steps of 32, and in green how soon it cools, in steps of 64; `heats` has the colour of each
// tone at each heat, a row a heat (hands_forge.py). In quarters of a heat, flat as all we draw.

#include "res://shaders/linear.gdshaderinc"

uniform sampler2D heats : filter_nearest, repeat_disable;
uniform float heat = 0.0;

vec3 tone_at(int tone, int row) {
	return texelFetch(heats, ivec2(tone, clamp(row, 0, 6)), 0).rgb;
}

void fragment() {
	vec4 told = texture(TEXTURE, UV);
	vec3 raw = to_display(told.rgb) * 255.0;
	int tone = int(raw.r / 32.0 + 0.5);
	float cools = floor(raw.g / 64.0 + 0.5) * 0.45 * min(1.0, heat * 0.5);
	float now = floor(clamp(heat - cools, 0.0, 6.0) * 4.0 + 0.5) / 4.0;
	int row = int(now);
	COLOR = vec4(to_canvas(mix(tone_at(tone, row), tone_at(tone, row + 1), fract(now))), step(0.5, told.a));
}
