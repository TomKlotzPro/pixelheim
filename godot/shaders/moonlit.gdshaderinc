// The night's blue over the world: under the open sky (`world_tone`'s w,
// LightRig.night: 0 in a room or underground; its rgb the night's tone over
// all) a thing gives up a share of its own colour for the moon's,
// what is pale in it paler and the deep darker (MOON_DEPTH). A green
// darkened by any tone of night stayed a grey green, a thatch an olive, and
// the land's shapes went flat. A road's dirt and a street's stones give up
// less than the grass (a pale ribbon, not a stream), and what stands less
// again.
global uniform vec4 world_tone;
const vec3 MOONLIT = vec3(0.66, 1.03, 1.22);
const float MOONLIT_SHARE = 0.55;
const float MOONLIT_DIRT = 0.38;
const float MOONLIT_STANDS = 0.3;
const float MOON_DEPTH = 1.1;

// Ground, in the screen's colours.
vec3 moonlit_land(vec3 c, float share) {
	float pale = dot(c, vec3(0.299, 0.587, 0.114));
	return mix(c, pale * (1.0 + MOON_DEPTH * (pale - 0.5)) * MOONLIT, share);
}

// What stands, in the canvas's.
vec3 moonlit_thing(vec3 c) {
	return world_tone.w > 0.0 ? to_canvas(moonlit_land(to_display(c), MOONLIT_STANDS * world_tone.w)) : c;
}
