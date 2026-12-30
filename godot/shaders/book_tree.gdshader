shader_type canvas_item;
// The class's tree on the Skills page, painted as far as its skills are
// learned (SkillsScreen): the finished picture, let through where `owner`
// says the pixel is a learned skill's. Its red is ten times the skill's
// number (branch * 6 + tier + 1, 0 for what is always painted), its green
// the order the pixel comes in as that skill is learned: the wood, the
// leaves outward from the skill, then what grows among them; its blue says
// it is wood. The two side boughs are the path's: once it is walked their
// wood comes in from the trunk out, and a breath of their leaves' colour
// lies in the pencil until each skill is learned.

#include "res://shaders/linear.gdshaderinc"

uniform sampler2D owner : filter_nearest, repeat_disable;
// How far each skill's part has come in, 0 to 1, by its number.
uniform float grown[19];
// How far the path's own boughs have, 0 to 1, and how much of the leaves'
// colour is in the pencil.
uniform float wood = 0.0;
uniform float pale = 0.0;

void fragment() {
	vec3 mark = texture(owner, UV).rgb * 255.0;
	int part = int(mark.r / 10.0 + 0.5);
	float come = grown[part] * 256.0 - mark.g;
	// Its edge still wet as it comes: a breath paler, then dry.
	float wet = 0.6 * (1.0 - smoothstep(1.0, 26.0, come)) * step(mark.g, 247.0) * step(0.001, 1.0 - grown[part]) * step(1.0, come);
	float there = step(1.0, come);
	if (part > 0 && (part < 7 || part > 12)) {
		if (mark.b > 128.0) {
			// From the trunk out: one stretch of the bough a skill, in their order.
			float grows = wood * 6.6 - float((part - 1) % 6) - mark.g / 128.0;
			wet = max(wet, there < 1.0 ? 0.6 * (1.0 - smoothstep(0.0, 0.5, grows)) * step(wood, 0.999) : 0.0);
			there = max(there, step(0.0, grows) * step(0.001, wood));
		} else {
			there = max(there, pale * step(mark.g, 247.0));
		}
	}
	COLOR = vec4(to_canvas(mix(to_display(COLOR.rgb), vec3(0.96, 0.90, 0.62), wet)), COLOR.a * there);
}
