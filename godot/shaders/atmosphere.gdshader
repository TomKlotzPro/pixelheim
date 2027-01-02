shader_type canvas_item;
// Each region's air over the drawn world (PIX-224), a pass between the world
// and the HUD: heat haze shivering the Ash a pixel at a time, low fog rolling
// over the Mire, frost creeping in from the edges of the view in the
// Frostgate, a sea mist on the coast, the sun or the moon in shafts between
// the trees of the woods, the rain itself, its light cold and
// clear, and last the colour
// mood (Weather.MOODS: a tint, saturation and contrast); and at night the
// moon through the clouds, the land in shade but for its patches of light.
// Each air comes in
// by its weight, so crossing into a region fades it in. Fog and frost take
// the hour's light, so they darken at night. Art pixels stay whole: the
// frost's ragged rim is dithered in 2px blocks like the clouds', the fog is
// in four whole tones. The Atmosphere node sets it all; with reduced motion
// the haze stops and the fog stands still.

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/cloud_shape.gdshaderinc"
#include "res://shaders/falling.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"

global uniform vec4 sun;
uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform sampler2D clouds : filter_linear, repeat_enable;
// The world under the screen: its top-left corner and size, in pixels.
uniform vec2 view_origin;
uniform vec2 view_size = vec2(320.0, 180.0);
// How much of each air, and of the rain, 0..1; the hour's light.
uniform float ash = 0.0;
uniform float frost = 0.0;
uniform float mire = 0.0;
uniform float coast = 0.0;
uniform float rain = 0.0;
// The light that comes down in shafts between the trees, black for none, and
// which way on the screen.
uniform vec3 shaft_light = vec3(0.0);
uniform vec2 shaft_way = vec2(0.47, 0.883);
// Or through the one hole in a cave's roof (RoofGarden): the middle of where
// it falls, half its breadth and how high it is seen, in pixels, none at 0;
// and how hard it rains in with it.
uniform vec4 well = vec4(0.0);
uniform float well_rain = 0.0;
// How hard a storm drives it.
uniform float gale = 0.0;
uniform vec3 light = vec3(1.0);
// How strong the Frostgate's northern lights are, and where its map lies.
uniform float northern = 0.0;
uniform vec2 northern_from = vec2(0.0);
// The colour mood.
uniform vec3 tint = vec3(1.0);
uniform float saturation = 1.0;
uniform float contrast = 1.0;

const vec3 FOG = vec3(0.8, 0.88, 0.8);
const vec3 RIME = vec3(0.7, 0.83, 0.98);
const vec3 MIST = vec3(0.9, 0.95, 1.0);
const vec3 LUMA = vec3(0.299, 0.587, 0.114);
// How much wider the clouds are at night, in pixels, and what the land is
// multiplied by under them; a lamp's light, warmer than any moonlit thing by
// WARM, takes none of it, nor its flame's white heart, brighter than any by
// BRIGHT (the browser's lanterns had a cold blue pane).
const float NIGHT_WIDER = 45.0;
const vec3 NIGHT_SHADE = vec3(0.64, 0.7, 0.84);
const vec2 WARM = vec2(0.0, 0.16);
const vec2 BRIGHT = vec2(0.8, 0.95);
// Rain takes the land's shades toward a deep teal and its lights toward a
// pale sky, by this much, and wets its colours by that; never to grey, which
// made mud of every green.
const vec3 RAIN_DEEP = vec3(0.02, 0.1, 0.16);
const vec3 RAIN_PALE = vec3(0.75, 0.94, 1.06);
const float RAIN_SHARE = 0.13;
const float RAIN_WET = 0.14;
// A drop's streak against the hour's light, and how much of what it falls
// past (a lamp's pool) shines in it.
const vec3 DROP = vec3(0.4, 0.5, 0.6);
const float DROP_LIT = 0.4;
// How far frost reaches in from the edges, in pixels, at most.
const float FROST_REACH = 36.0;
// The light between the trees comes down in shafts:
// how far apart the canopy's gaps are and how wide, in art pixels across the
// light, broad ones and thin ones; how long a shaft stays open along it; in
// how many tones; and how much of it hangs in the air whatever is behind.
const vec2 GAPS = vec2(82.0, 38.0);
const vec2 SLITS = vec2(47.0, 9.0);
const float SHAFT_LONG = 620.0;
const float SHAFT_TONES = 3.0;
const float SHAFT_AIR = 0.12;
// How far either side of the line between two tones it is dithered.
const float SHAFT_DITHER = 0.24;
// Through a hole its shafts are this much closer; the round it falls on is
// this flat; what of it has no shaft in it; and in how many tones it goes.
const float WELL_CLOSER = 3.4;
const float WELL_FLAT = 0.56;
const float WELL_EVEN = 0.22;
const float WELL_TONES = 5.0;
// How much of what it falls past it brightens, and how much of it hangs in
// the cave's air: the ground under it has a light of its own.
const vec2 WELL_AIR = vec2(0.25, 0.5);
// The dust that shines in them: one speck at most to a square of so many art
// pixels, how many of the squares have one, and how it drifts.
const float DUST = 15.0;
const float DUST_SHARE = 0.4;
const vec2 DUST_DRIFT = vec2(2.6, -1.7);
// The northern lights come down on all that is pale under them, on the roofs
// and the firs as on the snow: where each curtain hangs (Curtains' APART, RISE
// and TALL), how much higher its light goes than it does and how soon it is gone
// under its hem, what it makes of a thing from the hem up, in how many tones,
// and over which of the map's rows it goes, past its foot.
const float HEMS = 142.0;
const float HEMS_RISE = 0.16;
const float HEMS_TALL = 86.0;
const vec2 SHED_OVER = vec2(1.5, 0.42);
const vec3 SHED[4] = vec3[4](vec3(0.76, 1.52, 0.84), vec3(0.76, 1.4, 1.0), vec3(0.96, 1.14, 1.16), vec3(1.42, 0.95, 1.24));
const float SHED_TONES = 7.0;
const vec2 SHED_GONE = vec2(700.0, 900.0);
// What a lamp has lit keeps its own colour well before it is warm (how much
// bluer than red a thing is), and what the curtains have lit already, theirs.
const vec2 SHED_COLD = vec2(0.12, 0.4);
const vec2 SHED_LIT = vec2(0.48, 0.7);
// How strong a haze band must be to shift its row: most rows hold still.
const float HAZE = 0.72;

const float BAYER[16] = float[16](
	0.0, 8.0, 2.0, 10.0,
	12.0, 4.0, 14.0, 6.0,
	3.0, 11.0, 1.0, 9.0,
	15.0, 7.0, 13.0, 5.0
);

// `amount` in four steps, dithered between them at `px`.
float stepped(float amount, vec2 px) {
	ivec2 block = ivec2(floor(px / 2.0)) & ivec2(3);
	float threshold = (BAYER[block.y * 4 + block.x] + 0.5) / 16.0;
	return floor(clamp(amount, 0.0, 1.0) * 4.0 + threshold) / 4.0;
}

// How much of a shaft is at `across` and `along` the light: one through each
// of a row of gaps `row.x` pixels apart and up to `row.y` wide, open along
// part of the way, in whole tones (`rounds` up from what is left of one); it
// breathes as the leaves stir.
float shafts(float across, float along, vec2 row, float own, float rounds) {
	float best = 0.0;
	for (float i = -1.0; i <= 1.0; i++) {
		float id = floor(across / row.x) + i;
		float chance = hash(vec2(id, own));
		float middle = (id + 0.15 + 0.7 * chance) * row.x;
		if (abs(across - middle) < 0.5 * row.y * (0.4 + 0.6 * fract(chance * 17.0))) {
			float open = textureLod(noise, vec2(along / SHAFT_LONG + chance * 5.0, chance * 31.0), 1.0).r;
			float tone = floor(smoothstep(0.38, 0.56, open) * SHAFT_TONES + rounds) / SHAFT_TONES;
			best = max(best, tone * (0.86 + 0.14 * sin(world_time * (0.4 + 0.6 * chance) + id)));
		}
	}
	return best;
}

// How much of the light through the hole is at `px`, `shaft` of it in its
// shafts: a column leaning as it falls, gone by its height, on a flat round.
float through_hole(vec2 px, float shaft, float rounds) {
	vec2 off = px - well.xy;
	float up = max(-off.y, 0.0);
	vec2 round_ = vec2(off.x + up * shaft_way.x / shaft_way.y, max(off.y, 0.0) / WELL_FLAT) / well.z;
	float edge = length(round_) + 0.3 * (value_noise(px / vec2(7.0, 11.0)) - 0.5);
	float much = (WELL_EVEN + (1.0 - WELL_EVEN) * shaft) * smoothstep(1.0, 0.55, edge) * (1.0 - smoothstep(0.25, 1.0, up / well.w));
	return floor(much * WELL_TONES + rounds) / WELL_TONES;
}

// What the northern lights make of a pale thing at `px` of the plane.
vec3 shed(vec2 px) {
	vec2 at = px - northern_from;
	float t = world_time + 40.0;
	float first = floor((at.y + HEMS_RISE * at.x) / HEMS - 0.5);
	float much = 0.0;
	float height = 0.0;
	for (float i = first; i < first + 2.5; i++) {
		// The curtains' own slow bends (northern_lights.gdshader), its folds left out.
		float hem = (i + 0.5) * HEMS - HEMS_RISE * at.x + 24.0 * sin(at.x * 0.0071 + i * 6.21 + t * 0.041) + 11.0 * sin(at.x * 0.026 + i * 5.1 - t * 0.3);
		float up = (hem - at.y) / HEMS_TALL;
		float here = 1.0 - (up < 0.0 ? -up / SHED_OVER.y : up / SHED_OVER.x);
		if (here > much) {
			much = here;
			height = clamp(up / SHED_OVER.x, 0.0, 1.0) * 3.99;
		}
	}
	// In rays, leaning with it, slow ones and quick ones.
	float across = at.x + at.y * 0.2;
	float rays = 0.6 * value_noise(vec2(across / 34.0, t * 0.11)) + 0.4 * value_noise(vec2(across / 9.0, 7.0 + t * 0.19));
	much *= (0.55 + 0.9 * rays) * northern * (1.0 - smoothstep(SHED_GONE.x, SHED_GONE.y, at.y));
	return mix(vec3(1.0), SHED[int(height)], floor(clamp(much, 0.0, 1.0) * SHED_TONES + 0.5) / SHED_TONES);
}

void fragment() {
	// Screen UV per rect UV (the canvas may sit letterboxed in the window),
	// and per pixel of the world.
	vec2 per_uv = vec2(dFdx(SCREEN_UV.x) / dFdx(UV.x), dFdy(SCREEN_UV.y) / dFdy(UV.y));
	vec2 per_px = per_uv / view_size;
	vec2 px = floor(view_origin + UV * view_size);
	vec2 at = SCREEN_UV;
	// Heat haze: here and there a thin band of the world shivers a pixel
	// sideways, the bands rising.
	if (ash > 0.5 && world_wind > 0.0) {
		float band = sin(px.y * 0.35 + world_time * 3.0) * sin(px.y * 0.07 + world_time * 0.9 + px.x * 0.013);
		at.x += (band > HAZE ? 1.0 : (band < -HAZE ? -1.0 : 0.0)) * per_px.x;
	}
	vec3 c = to_display(texture(screen, at).rgb);
	// The moon (`sun`'s w, LightRig.moon) comes through the clouds in patches,
	// and where the sky is lit there are none.
	if (sun.w > 0.0 || northern > 0.0) {
		float cold = (1.0 - smoothstep(WARM.x, WARM.y, c.r - c.b)) * (1.0 - smoothstep(BRIGHT.x, BRIGHT.y, c.g));
		c *= mix(vec3(1.0), NIGHT_SHADE, cloud_shadow(clouds, px, NIGHT_WIDER) * sun.w * cold * (1.0 - northern));
		if (northern > 0.0) {
			c *= mix(vec3(1.0), shed(px), smoothstep(SHED_COLD.x, SHED_COLD.y, (c.b - c.r) / max(c.b, 0.05)) * (1.0 - smoothstep(SHED_LIT.x, SHED_LIT.y, c.g)));
		}
	}
	// Low fog rolling over the Mire, longer than it is tall.
	if (mire > 0.0) {
		vec2 drift = vec2(world_time * 5.0, world_time * 1.2);
		float thick = texture(noise, (px + drift) / vec2(460.0, 200.0)).r;
		thick *= 0.7 + 0.3 * texture(noise, (px - drift * 0.6) / vec2(170.0, 110.0)).g;
		// In four whole tones, banks of it over one another: smoothed, it lay
		// on the art as a smear.
		float fog = floor(smoothstep(0.3, 0.72, thick) * 4.0 + 0.5) / 4.0;
		c = mix(c, FOG * light, fog * 0.3 * mire);
	}
	// The light between the trees; the moon's off whatever a lamp lights.
	if (shaft_light.g > 0.0) {
		float closer = well.z > 0.0 ? WELL_CLOSER : 1.0;
		float across = dot(px, vec2(-shaft_way.y, shaft_way.x)) * closer;
		float along = dot(px, shaft_way);
		ivec2 block = ivec2(floor(px / 2.0)) & ivec2(3);
		float rounds = 0.5 + SHAFT_DITHER * ((BAYER[block.y * 4 + block.x] + 0.5) / 16.0 - 0.5);
		float shaft = min(0.72 * shafts(across, along, GAPS, 1.0, rounds) + 0.42 * shafts(across, along, SLITS, 11.0, rounds), 1.0);
		shaft *= 1.0 - sun.w * smoothstep(WARM.x, WARM.y, c.r - c.b);
		vec2 air = vec2(1.0, SHAFT_AIR);
		if (well.z > 0.0) {
			air = WELL_AIR;
			shaft = through_hole(px, shaft, rounds);
			c += well_rain * step(0.05, shaft) * raining(px, 0.0) * (0.5 * shaft_light + DROP_LIT * c);
		}
		vec2 dust = px - floor(DUST_DRIFT * world_time);
		vec2 square = floor(dust / DUST);
		float speck = hash(square);
		bool shines = speck < DUST_SHARE && dust - square * DUST == floor(vec2(fract(speck * 91.0), fract(speck * 57.0)) * DUST);
		// The brighter a thing is already, the less: pale stone never burns out.
		c += shaft * shaft_light * (air.x * c + air.y + (shines ? 0.5 + 0.5 * sin(world_time * 1.3 + speck * 60.0) : 0.0)) * max(1.0 - c, 0.0);
	}
	// A sea mist off the coast.
	if (coast > 0.0) {
		c = mix(c, MIST * light, 0.07 * coast);
	}
	// Frost on the edges of the view, ragged and crystalline.
	if (frost > 0.0) {
		vec2 on_screen = floor(UV * view_size);
		float edge = min(min(on_screen.x, view_size.x - on_screen.x), min(on_screen.y, view_size.y - on_screen.y));
		float reach = FROST_REACH * (0.45 + 0.55 * texture(noise, on_screen / 90.0).r);
		float rim = 1.0 - edge / reach;
		rim *= 0.65 + 0.7 * texture(noise, on_screen / 13.0).g;
		// Never on what is warm: it took the fire out of a campfire.
		c = mix(c, RIME * max(light, vec3(0.35)), stepped(rim, on_screen) * 0.8 * frost * (1.0 - smoothstep(WARM.x, WARM.y, c.r - c.b)));
	}
	if (rain > 0.0) {
		float shown = dot(c, LUMA);
		c = mix(vec3(shown), c, 1.0 + RAIN_WET * rain);
		c = max(mix(c, mix(RAIN_DEEP, RAIN_PALE, shown), RAIN_SHARE * rain), vec3(0.0));
		if (world_wind > 0.0) {
			c += raining(px, gale) * min(rain, 1.0) * (DROP * dot(light, LUMA) + DROP_LIT * c);
		}
	}
	// The colour mood.
	c = mix(vec3(dot(c, LUMA)), c, saturation);
	c = (c - 0.5) * contrast + 0.5;
	COLOR = vec4(to_canvas(c * tint), 1.0);
}
