// The colour of shade out of doors, for every shadow laid on the open land
// (clouds, a forest's canopy, what the sun throws): lit by the sky and not
// by the sun, it keeps its noon blue while the sun's light turns the land
// gold and rose (`world_tone`, LightRig), so a low sun's long shadows lie
// cool across a warm field.
//
// Included after linear.gdshaderinc.

global uniform vec4 world_tone;

vec3 sky_shade(vec3 shade) {
	float gold = sqrt(max(world_tone.r / max(world_tone.b, 0.01), 1.0));
	return min(shade * vec3(1.0 / gold, 1.0, gold), vec3(1.0));
}
