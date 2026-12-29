shader_type canvas_item;
render_mode unshaded;
// A layer of the title's painting at its hour (TitlePicture). Its red says
// which column of hours.png each pixel is, and each row there is an hour, so
// the evening falls on every colour as the painter chose it, not by one
// multiply. The grass leans with the wind, by whole pixels.
// Drawn in a viewport of its own, never the HDR root: sRGB everywhere.

uniform sampler2D hours : filter_nearest, repeat_disable;
// The two hours it is between, and how far from the first to the second.
uniform int from_row = 0;
uniform int to_row = 0;
uniform float turned = 0.0;
// How far the wind bends a blade's tip now, in pixels (0: no blades), the row
// the tallest reaches, and the picture's seconds.
uniform float wind = 0.0;
uniform float tips = 0.0;
uniform float seconds = 0.0;
// How overcast it is (HillWeather): how grey and cold the colours, how dark.
uniform vec2 overcast = vec2(0.0);

void fragment() {
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 at = floor(UV * size);
	if (wind != 0.0) {
		float up = clamp((size.y - at.y) / (size.y - tips), 0.0, 1.0);
		// A gust walks across, and each tuft trembles in it.
		float gust = 0.5 + 0.5 * sin(seconds * 0.9 + at.x * 0.02) + 0.3 * sin(seconds * 2.7 + at.x * 0.17);
		at.x -= floor(wind * gust * up * up + 0.5);
	}
	vec4 ink = texture(TEXTURE, (at + 0.5) / size);
	int column = int(ink.r * 255.0 + 0.5);
	vec3 hue = mix(texelFetch(hours, ivec2(column, from_row), 0).rgb, texelFetch(hours, ivec2(column, to_row), 0).rgb, turned);
	float grey = dot(hue, vec3(0.3, 0.59, 0.11));
	hue = mix(hue, mix(vec3(grey), hue, 0.46) * vec3(0.68, 0.76, 0.86) * (1.0 - 0.3 * grey), overcast.x) * (1.0 - overcast.y);
	COLOR = vec4(hue, ink.a);
}
