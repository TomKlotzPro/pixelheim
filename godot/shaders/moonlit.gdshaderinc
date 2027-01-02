#ifndef MOONLIT_NIGHT
#define MOONLIT_NIGHT
// The night's blue over the world: under the open sky (`world_tone`'s w,
// LightRig.night: 0 in a room or underground; its rgb the night's tone over
// all) a thing gives up a share of its own colour for the moon's,
// what is pale in it paler and the deep darker (MOON_DEPTH). A green
// darkened by any tone of night stayed a grey green, a thatch an olive, and
// the land's shapes went flat. A road's dirt and a street's stones give up
// less than the grass (a pale ribbon, not a stream), and what stands less
// again.
global uniform vec4 world_tone;
const vec3 MOONLIT = vec3(0.76, 1.2, 1.4);
// On what is palest (a road, sand) it is silver.
const vec3 MOON_SILVER = vec3(1.2, 1.24, 1.0);
const float MOONLIT_SHARE = 0.55;
const float MOONLIT_DIRT = 0.38;
const float MOONLIT_STANDS = 0.3;
const float MOON_DEPTH = 1.1;

// Ground, in the screen's colours.
vec3 moonlit_land(vec3 c, float share) {
	float pale = dot(c, vec3(0.299, 0.587, 0.114));
	return mix(c, pale * (1.0 + MOON_DEPTH * (pale - 0.5)) * mix(MOONLIT, MOON_SILVER, smoothstep(0.5, 0.85, pale)), share);
}

// How much lighter a figure stands than the land at night, under the open
// sky, its own colours warmer than the blue ground: the hero and a wolf
// melted into it. White fur takes this much less of it than black (it stood
// out as it was, and burnt out by a fire). Skin is pale too, but warm
// (LIFT_WARM): taken for fur it turned to slate between its own brown shades.
// Its lift makes it a dusty rose. It counts from the first touch of warmth:
// from 0.1 on, a cool cream was slate beside a warm one on the same shirt.
const vec3 NIGHT_LIFT = vec3(1.4, 1.05, 0.5);
const vec3 LIFT_SKIN = vec3(1.4, 0.86, 0.32);
const vec2 LIFT_WARM = vec2(0.0, 0.2);
const float LIFT_PALE = 0.7;
const float LIFT_MOST = 0.9;

// A figure, in the screen's colours: never past its day's (at dusk, half
// lifted under a light half gone, a fair head glowed).
vec3 night_lifts(vec3 c) {
	float pale = smoothstep(0.6, 0.95, dot(c, vec3(0.299, 0.587, 0.114)));
	float skin = smoothstep(LIFT_WARM.x, LIFT_WARM.y, c.r - c.b);
	vec3 lift = mix(NIGHT_LIFT, mix(NIGHT_LIFT * (1.0 - LIFT_PALE), LIFT_SKIN, skin), pale);
	return c * min(1.0 + lift * world_tone.w, max(LIFT_MOST / world_tone.rgb, vec3(1.0)));
}

// The end of every light(): LIGHT.rgb is what the light adds to the item,
// `bare` the item as it shows with none. Every lamp mixes (Lights.make).
// Under the night's sky (LAMPS_MIX) it mixes what lies there towards what it
// shows: added, the six lamps of the City's avenue lit its flags six times
// over, one gold blur without a joint, and where two pools met each took the
// night's blue out of the ground again, down to mustard. In a room, under the
// ground and by day they add up, each leaving the less room for the others
// the stronger it is (LAMP_ROOM): between two torches a cave's rock burnt to
// salmon. And a shadow is a share of the light, only its alpha falling across
// the edge (NightShadows.left_in_shadow).
#ifndef LAMPS_MIX
#define LAMPS_MIX (world_tone.w > 0.0)
#endif
#define LAMP_ROOM(share) clamp(0.8 * (share), 1.0 / 1024.0, 1.0)
#define LAMP_SHOWS(bare) if (!LIGHT_IS_DIRECTIONAL) { LIGHT = LAMPS_MIX ? vec4(max(LIGHT.rgb + bare, vec3(0.0)), LIGHT.a) : vec4(LIGHT.rgb * LIGHT.a / LAMP_ROOM(LIGHT.a * LIGHT_ENERGY) + bare, LAMP_ROOM(LIGHT.a * LIGHT_ENERGY)); } SHADOW_MODULATE.rgb = LIGHT.rgb

// What stands, in the canvas's.
vec3 moonlit_thing(vec3 c) {
	return world_tone.w > 0.0 ? to_canvas(moonlit_land(to_display(c), MOONLIT_STANDS * world_tone.w)) : c;
}
#endif
