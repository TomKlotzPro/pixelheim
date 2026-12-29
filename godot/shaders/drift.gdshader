shader_type canvas_item;
// What drifts by in the air (snow, ash, leaves, petals: Motes.over_view()),
// lit as what stands beside it, in a few lines: relief.gdshader, which it wore,
// was compiled whole a second time for particles, in the frame of the first
// flake. What turns over as it falls (Motes.tumble()) has its pictures side by
// side in a strip, and each particle shows the next as its animation runs: the
// turn is drawn, and no pixel is ever turned.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/moonlit.gdshaderinc"

// How many pictures its texture has.
uniform float pictures = 1.0;

void vertex() {
	VERTEX.x /= pictures;
	UV.x = (UV.x + floor(fract(INSTANCE_CUSTOM.z) * pictures)) / pictures;
}

void fragment() {
	COLOR.rgb = moonlit_thing(COLOR.rgb);
}

// relief.gdshaderinc's, for what has no shape of its own.
void light() {
	vec3 bare = COLOR.rgb * to_canvas(world_tone.rgb);
	LIGHT = vec4(COLOR.rgb * LIGHT_COLOR.rgb * LIGHT_ENERGY, LIGHT_IS_DIRECTIONAL ? 1.0 : LIGHT_COLOR.a);
	if (!LIGHT_IS_DIRECTIONAL && world_tone.w > 0.0) {
		vec3 glass = to_display(LIGHT_COLOR.rgb);
		glass /= max(max(glass.r, glass.g), max(glass.b, 0.01));
		LIGHT.rgb = mix(LIGHT.rgb, (COLOR.rgb * to_canvas(0.9 * glass) - bare) * min(LIGHT_ENERGY * 2.4, 1.0), world_tone.w);
		LIGHT.a *= 2.0 - LIGHT.a;
	}
	LAMP_SHOWS(bare);
}
