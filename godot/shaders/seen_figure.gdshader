shader_type canvas_item;
render_mode unshaded, blend_disabled;
// A figure on SeenThrough's picture: its own colours (all white as a blow
// lands: COLOR's red) while COLOR's alpha is 0, else what COLOR says of it
// (SeenThrough.said).

varying vec4 said;

void vertex() {
	said = COLOR;
}

void fragment() {
	vec4 texel = texture(TEXTURE, UV);
	if (texel.a < 0.5) {
		discard;
	}
	COLOR = said.a > 0.0 ? said : vec4(mix(texel.rgb, vec3(1.0), said.r), 1.0);
}
