shader_type canvas_item;
render_mode unshaded;
// The iron run out of Blackiron's furnace (CastingFloor). Its picture says in red
// how far along the way each pixel is, in art pixels, and in green how soon it is
// cold (tools/hand/ironworks.py). White as it comes, gold, orange, red, then black,
// and nothing here: cold iron is the floor's own picture, under this. It skins over
// in flakes as it goes. From the world's clock alone, in flat tones.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"

global uniform float world_time;
// When it was let out, by that clock.
uniform float tapped = -1000.0;
// How fast it runs, in art pixels a second.
const float RUNS = 24.0;
const int TONES = 8;
// Until how many seconds after it came it shows each.
const float UNTIL[TONES] = {1.4, 5.0, 10.0, 17.0, 26.0, 36.0, 46.0, 56.0};
const vec3 HEAT[TONES] = {
	vec3(1.0, 0.984, 0.847), vec3(1.0, 0.878, 0.478), vec3(0.984, 0.706, 0.251), vec3(0.918, 0.478, 0.18),
	vec3(0.784, 0.325, 0.169), vec3(0.604, 0.204, 0.153), vec3(0.412, 0.137, 0.165), vec3(0.275, 0.106, 0.18)};

void fragment() {
	vec4 told = texture(TEXTURE, UV);
	vec2 px = floor(UV / TEXTURE_PIXEL_SIZE);
	vec2 way = floor(to_display(told.rgb).rg * 255.0 + 0.5);
	float since = world_time - tapped - way.r / RUNS;
	float skin = value_noise(px / 2.6) - 0.5;
	float age = since * (1.0 + 1.3 * way.g / 255.0) + skin * 22.0 * smoothstep(3.0, 16.0, since);
	// Brighter waves go down it while it still runs.
	age -= 2.5 * step(fract(way.r / 13.0 - world_time * 1.7), 0.25) * step(1.4, since) * (1.0 - smoothstep(4.0, 7.0, since));
	int tone = 0;
	while (tone < TONES && age > UNTIL[tone]) {
		tone++;
	}
	bool hot = told.a > 0.5 && since > 0.0 && tone < TONES;
	COLOR = vec4(to_canvas(HEAT[min(tone, TONES - 1)]), hot ? 1.0 : 0.0);
}
