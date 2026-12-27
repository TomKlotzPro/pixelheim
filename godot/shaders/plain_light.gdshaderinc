// The light() of what has no form for a light to shape (a chimney's smoke,
// the far ridge's snow): as Godot's own by day and under a roof, and by the
// night sky's rule (moonlit.gdshaderinc's LAMP_SHOWS), which Godot's own
// doesn't know: under a lamp it would come out near black. After
// linear.gdshaderinc.
#include "res://shaders/moonlit.gdshaderinc"

void light() {
	LIGHT = vec4(LIGHT_COLOR.rgb * COLOR.rgb * LIGHT_ENERGY, LIGHT_IS_DIRECTIONAL ? 1.0 : LIGHT_COLOR.a);
	LAMP_SHOWS(COLOR.rgb * to_canvas(world_tone.rgb));
}
