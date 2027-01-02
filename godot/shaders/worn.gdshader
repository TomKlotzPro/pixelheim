shader_type canvas_item;
render_mode unshaded;
// The arms of whoever plays, seen from close by (GestureScreen.arms): drawn in one cloth and one skin,
// shown in theirs (HeroArt.arm), each tone for its own; all else in the same picture is left as it is.
// A picture over the world: no lamp is in it.

#include "res://shaders/linear.gdshaderinc"

uniform vec3 drawn[10];
uniform vec3 worn[10];

void fragment() {
	vec3 shown = to_display(texture(TEXTURE, UV).rgb);
	for (int i = 0; i < 10; i++) {
		if (distance(shown, drawn[i]) < 0.006) {
			COLOR.rgb = to_canvas(worn[i]);
			break;
		}
	}
}
