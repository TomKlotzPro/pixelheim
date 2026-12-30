shader_type canvas_item;
render_mode unshaded;
// A fire's picture burning cold (the fox's foxfire): its red and its blue have
// changed places.

void fragment() {
	COLOR.rgb = COLOR.bgr;
}
