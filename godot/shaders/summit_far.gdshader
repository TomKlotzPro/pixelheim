shader_type canvas_item;
render_mode unshaded;
// What lies beyond the mountain's top, at its hour (SummitView): a painting in
// the title's colours, each pixel's red the column of hours.png it is and each
// row there an hour (title_hours.gdshader), laid in the world's own canvas.

#include "res://shaders/linear.gdshaderinc"

uniform sampler2D hours : filter_nearest, repeat_disable;
// The two hours it is between, and how far from the first to the second.
uniform int from_row = 2;
uniform int to_row = 2;
uniform float turned = 0.0;

void fragment() {
	vec4 ink = texture(TEXTURE, UV);
	int column = int(to_display(ink.rgb).r * 255.0 + 0.5);
	vec3 hue = mix(texelFetch(hours, ivec2(column, from_row), 0).rgb, texelFetch(hours, ivec2(column, to_row), 0).rgb, turned);
	COLOR = vec4(to_canvas(hue), ink.a);
}
