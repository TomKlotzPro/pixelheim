shader_type canvas_item;
render_mode unshaded, blend_disabled;
// A hero's fall (fall.gd), over the world and under the HUD: its colours run
// out of it, all but the red of the scarf on the one who lies there, it comes
// a little nearer round them, and the dark closes in from its edges.

#include "res://shaders/linear.gdshaderinc"

uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
// The hero on the screen, 0 to 1 each way; how wide it is for its height.
uniform vec2 hero = vec2(0.5);
uniform float wide = 1.78;
// How far each has come, 0 to 1: the grey, the dark (whole at 1), the look.
uniform float gone = 0.0;
uniform float dark = 0.0;
uniform float nearer = 0.0;
uniform vec3 night = vec3(0.02);
// As far as the scarf reaches round the hero, in screens' heights.
const float SCARF = 0.055;

void fragment() {
	vec2 at = hero + (SCREEN_UV - hero) / (1.0 + 0.12 * nearer);
	float far = length((at - hero) * vec2(wide, 1.0));
	vec3 seen = to_display(texture(screen, at).rgb);
	// Red cloth, not the warm of sand or of lamplight on stone.
	float red = smoothstep(0.44, 0.36, seen.g / max(seen.r, 0.01)) * smoothstep(0.7, 0.85, seen.b / max(seen.g, 0.01)) * (1.0 - step(SCARF, far));
	vec3 grey = dot(seen, vec3(0.3, 0.59, 0.11)) * vec3(0.8, 0.85, 0.97);
	seen = mix(seen, grey, gone * (1.0 - red));
	float edge = mix(2.1, -0.5, dark);
	COLOR = vec4(to_canvas(mix(seen, night, smoothstep(edge, edge + 0.5, far))), 1.0);
}
