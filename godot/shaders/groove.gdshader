shader_type canvas_item;
// The groove round the hero's medallion, filled from its foot as a clock's hand
// goes to `share` of the way round, in whole pixels of its art (54 across).
uniform float share : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 at = floor(UV * 54.0) - 26.5;
	if (share < 1.0 && mod(atan(-at.x, at.y), TAU) >= share * TAU) {
		discard;
	}
}
