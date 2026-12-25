shader_type canvas_item;
// The class's tree on the Skills page, painted as far as its skills are
// learned (SkillsScreen): the finished picture, let through where `owner`
// says the pixel is a learned skill's. Its red is ten times the skill's
// number (branch * 6 + tier + 1, 0 for what is always painted), its green
// the order the pixel comes in as that skill is learned: the wood, the
// leaves outward from the skill, then what grows among them.

#include "res://shaders/linear.gdshaderinc"

uniform sampler2D owner : filter_nearest, repeat_disable;
// How far each skill's part has come in, 0 to 1, by its number.
uniform float grown[19];

void fragment() {
	vec2 mark = texture(owner, UV).rg * 255.0;
	float come = grown[int(mark.r / 10.0 + 0.5)] * 256.0 - mark.g;
	// Its edge still wet as it comes: a breath paler, then dry.
	float wet = 0.6 * (1.0 - smoothstep(1.0, 26.0, come)) * step(mark.g, 254.0) * step(0.001, 1.0 - grown[int(mark.r / 10.0 + 0.5)]);
	COLOR = vec4(to_canvas(mix(to_display(COLOR.rgb), vec3(0.96, 0.90, 0.62), wet)), COLOR.a * step(1.0, come));
}
