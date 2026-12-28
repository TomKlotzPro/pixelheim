// The colour of shade out of doors, for every shadow laid on the open land
// (clouds, a forest's canopy, what the sun throws): lit by the sky and not
// by the sun, it is spared part of the hour's tint (`world_tone`, LightRig)
// while the sun turns the land gold and rose, so a low sun's long shadows lie
// cool across a warm field, and warm earth in shade is still that earth (taken
// from its red alone, it went green).
//
// Included after linear.gdshaderinc.

global uniform vec4 world_tone;

// What the ground is multiplied by in the strongest shadow: soft, and a
// little violet, the sky's light in it (bluer, it made pale earth grey).
const vec3 SHADE = vec3(0.66, 0.66, 0.8);
// How much of the hour's warmth a shade is spared.
const float SPARED = 0.55;

vec3 sky_shade(vec3 shade) {
	vec3 tone = max(world_tone.rgb, vec3(0.01));
	vec3 white = vec3(dot(tone, vec3(0.299, 0.587, 0.114))) / tone;
	return min(shade * mix(vec3(1.0), white, SPARED * smoothstep(1.0, 1.15, tone.r / tone.b)), vec3(1.0));
}
