shader_type canvas_item;
render_mode unshaded;
// The hero's animal as it grows (GrowthScreen): its whole drawing gone to light
// (`white`), and the rim of card it stands cut out in, a pixel of the art wide.
// Its colours reach it already linear on the app's canvas (linear.gdshaderinc).

#include "res://shaders/linear.gdshaderinc"

uniform float white : hint_range(0.0, 1.0) = 0.0;
uniform vec4 light : source_color = vec4(1.0, 0.96, 0.84, 1.0);
uniform vec4 card : source_color = vec4(0.0);

void fragment() {
	vec4 here = texture(TEXTURE, UV);
	if (here.a > 0.5) {
		COLOR = vec4(to_canvas(mix(to_display(here.rgb), to_display(light.rgb), white)), 1.0);
	} else {
		float beside = 0.0;
		for (int side = 0; side < 8; side++) {
			vec2 way = round(vec2(cos(float(side) * 0.7854), sin(float(side) * 0.7854)));
			beside = max(beside, texture(TEXTURE, UV + way * TEXTURE_PIXEL_SIZE).a);
		}
		COLOR = vec4(card.rgb, card.a * step(0.5, beside));
	}
}
