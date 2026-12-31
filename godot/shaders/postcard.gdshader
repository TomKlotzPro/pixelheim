shader_type canvas_item;
// A postcard's picture (Postcard): seen through the great letters of `mask`, or `old`, in the browns of an old print.
render_mode unshaded;

uniform sampler2D mask : filter_nearest, hint_default_white;
uniform bool old = false;
const vec3 INKS[8] = {
	vec3(0.165, 0.102, 0.075), vec3(0.275, 0.176, 0.125), vec3(0.392, 0.267, 0.188), vec3(0.518, 0.369, 0.263),
	vec3(0.651, 0.490, 0.353), vec3(0.776, 0.624, 0.459), vec3(0.878, 0.757, 0.584), vec3(0.957, 0.894, 0.753)
};

void fragment() {
	vec3 seen = texture(TEXTURE, UV).rgb;
	if (old) {
		float light = pow(dot(seen, vec3(0.3, 0.59, 0.11)), 0.8);
		seen = INKS[int(clamp(light * 9.0, 0.0, 7.0))];
	}
	COLOR = vec4(seen, texture(mask, UV).a);
}
