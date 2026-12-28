shader_type canvas_item;
render_mode unshaded, blend_disabled;
// A figure on SeenThrough's picture: its shape, in what COLOR says of it
// (SeenThrough.said).

varying vec4 said;

void vertex() {
	said = COLOR;
}

void fragment() {
	if (texture(TEXTURE, UV).a < 0.5) {
		discard;
	}
	COLOR = said;
}
