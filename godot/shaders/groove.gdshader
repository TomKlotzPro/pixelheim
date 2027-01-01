shader_type canvas_item;
// The groove round a medallion, filled from its foot as a clock's hand goes to
// `share` of the way round, in whole pixels of its art: the hero's, 54 `across`,
// or their animal's (HudAnimal).
uniform float share : hint_range(0.0, 1.0) = 0.0;
uniform float across = 54.0;

void fragment() {
	vec2 at = floor(UV * across) - (across - 1.0) / 2.0;
	if (share < 1.0 && mod(atan(-at.x, at.y), TAU) >= share * TAU) {
		discard;
	}
}
