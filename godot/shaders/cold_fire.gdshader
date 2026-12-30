shader_type canvas_item;
render_mode unshaded;
// A fire's picture burning cold (the fox's): its red and its blue have changed
// places.

#include "res://shaders/linear.gdshaderinc"

void fragment() {
	COLOR.rgb = to_canvas(to_display(COLOR.rgb).bgr);
}
