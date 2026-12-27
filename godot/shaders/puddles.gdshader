shader_type canvas_item;
// What the rain leaves on the ground (PIX-491, PuddlesLayer): one sheet
// over a map's ground. While the ground is wet it is darker and cooler
// (`ground_wet.x`); puddles gather in its hollows as they fill
// (`ground_wet.y`): a hollow is two ovals run together on the plane's own
// pixels, bent as the land's own shapes swing, no two alike (one oval each,
// they were dots on a cloth); the sheet's texture (a cell a texel, read
// softly: red) says how readily water gathers there, so a puddle grows from
// the middle of its hollow as it rains and shrinks back as it dries, in whole
// art pixels, the earth sodden round it. Its far bank throws a
// soft shadow and the sky lies in it, darker under that bank, paler toward
// the near one, a cloud drifting by; rings open where drops land while it
// rains (`ground_wet.z`). Two noises crossed made the hollows before: hard,
// pointed slivers a newcomer took for broken glass. Still water is a mirror:
// by day the storm's grey sky, paler than the ground; at night (`ground_wet.w`) the night's, darker
// than the wet ground round it, and in it a flame's own colour (`light()`)
// in a few broken dashes close under the lamp or the lantern, never the
// whole puddle gone pale. Lightning only glints on it. Nothing is wet
// where no rain falls (the texture's blue: not the Ash, the snow, open
// water).

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/moonlit.gdshaderinc"

// How wet the ground is, how full its puddles, how hard it rains and how
// dark the hour is, 0..1 (the Storm node sets it each frame).
global uniform vec4 ground_wet;

// The sheet's own texture again: a function may not be handed TEXTURE.
uniform sampler2D mask : filter_linear, repeat_disable;
// The land's own broad shapes (meadow.gdshaderinc), 4 pixels a texel.
uniform sampler2D land_shapes : filter_linear, repeat_enable;

// Where the pixel lies in the plane, so puddles run on across a line.
varying vec2 world_pos;
// Whether a pixel mirrors a light (a puddle's open water), 0 or 1.
varying float mirror;

// Wet ground: a dark, cool veil, this opaque when soaked.
const vec3 WET = vec3(0.03, 0.05, 0.11);
const float WET_DEPTH = 0.32;
// A puddle: the sky in still water, the bank's shadow, the sky's line.
// By day the storm's sky is the palest thing there is, so the water is
// paler than the ground round it (PIX-582: it mirrored the night under a
// storm's clouds at noon, Storm, and at 0.4-0.58 it was no paler than the
// wet ground: every puddle read as a hole or a tar stain).
const vec3 WATER = vec3(0.44, 0.53, 0.67);
const vec3 BANK = vec3(0.09, 0.1, 0.13);
const vec3 SKYLINE = vec3(0.76, 0.82, 0.9);
const float WATER_DEPTH = 0.84;
const float BANK_DEPTH = 0.42;
// At night the sky in the water is a deep blue, darker than the wet ground
// round it, for a flame to show in, and its line a pale one: grey, a puddle
// was a hole.
const vec3 NIGHT_WATER = vec3(0.1, 0.16, 0.33);
const vec3 NIGHT_SKYLINE = vec3(0.45, 0.6, 0.95);
// The sky in it: its darker tone this many art pixels under the far bank,
// its paler one this many over the near one (a thin line: three made a
// slab of it), and clouds of that tone drifting this many a second.
const float SHADED = 3.0;
const float LIT = 1.0;
const float CLOUD_DRIFT = 1.6;
// A flame mirrored: its own colour, deepened (to the power 2.5: a lamp's pale
// amber comes back as amber through the storm's grey), this bright at most (never white), at full
// strength from a light of 1 / MIRROR energy up, only this near it (its
// texture's own falloff), and only in a streak straight under it: whole
// for its first STREAK_WHOLE of the way (the flame itself, upside down),
// then short dashes on every other row, STREAK.x art pixels to each side
// and up to STREAK.y more by the row's own throw, fading and breaking up
// (rows missing) over STREAK_LONG pixels down: a gleam, not a ladder.
const float GLEAM = 0.95;
const float MIRROR = 2.2;
const vec2 GLEAM_NEAR = vec2(0.27, 0.45);
const float STREAK_WHOLE = 0.3;
const vec2 STREAK = vec2(1.5, 2.0);
const float STREAK_LONG = 26.0;
// The sky's light (the lightning's fill) is everywhere at once: at night
// a cold sheen over the water, brighter on its dashes, well under white.
const float SKY_SHEEN = 0.2;
const float SKY_GLINT = 0.6;
// The hollows: at most one a SQUARE of art pixels, SOME of the squares, an
// oval at most OVAL to each side (LEAST of that for the smallest), wider than
// deep (seen from above at a slant, as the land is), and a lesser one run into
// its side; their place and size their own, their banks BENT, a swing some
// 1024 / BENDS pixels of the shapes' long. Sodden earth lies SODDEN of the
// oval round it.
const vec2 SQUARE = vec2(76.0, 40.0);
const vec2 OVAL = vec2(20.0, 9.0);
const float LEAST = 0.3;
const float SOME = 0.8;
const vec2 BENT = vec2(15.0, 8.0);
const float BENDS = 2.6;
const float SODDEN = 0.15;
const float DRY_SIDE = 0.2;
// Round a street lamp's foot the ground is trodden hollow: the water fills
// the cell before it, so every lamp has a puddle to shine in, LAMP_OVAL from
// LAMP_AT in that cell.
const vec2 LAMP_OVAL = vec2(14.0, 7.5);
const vec2 LAMP_AT = vec2(8.0, 6.5);
// Rings: one drop a RING_CELL square at a time, RING_BEAT a second, its
// ring opening to RING_WIDE pixels.
const float RING_CELL = 18.0;
const float RING_BEAT = 1.2;
const float RING_WIDE = 7.0;

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

// How far inside a puddle an art pixel lies, over 0 where there is water.
// `uv` is the pixel's on the mask, `cell` a map cell's size there, `full`
// how far the puddles have filled, 0..1.
float inside(vec2 px, vec2 uv, vec2 cell, float full) {
	vec2 ground = texture(mask, uv).rg;
	// Every other row of squares half a square along: no grid to see.
	float row = floor(px.y / SQUARE.y);
	vec2 at = px + vec2(SQUARE.x * 0.5 * mod(row, 2.0), 0.0);
	vec2 square = floor(at / SQUARE);
	vec2 oval = OVAL * mix(LEAST, 1.0, hash(square + 3.7));
	vec2 room = SQUARE * 0.5 - oval * 1.5 - BENT * 0.4 - 1.0;
	vec2 middle = (square + 0.5) * SQUARE + (2.0 * vec2(hash(square + 11.3), hash(square + 23.9)) - 1.0) * room;
	vec2 bent = (texture(land_shapes, (px + 0.5) * BENDS / 1024.0).br - 0.5) * BENT;
	vec2 off = at + 0.5 - middle + bent;
	vec2 beside = oval * vec2(hash(square + 31.1) < 0.5 ? -0.85 : 0.85, hash(square + 17.3) * 1.4 - 0.7);
	float out_of_it = min(length(off / oval), length((off - beside) / (oval * mix(0.35, 0.7, hash(square + 41.9)))));
	// As full as the ground at its middle lets it, whole up to a wall's foot
	// or a stall's (filled by each pixel's own ground, it frayed there).
	float gathers = texture(mask, uv + (middle - at - 0.5) * cell / 16.0).r;
	float water = hash(square + 5.1) < SOME ? min(full * gathers - out_of_it, ground.r - DRY_SIDE) : -1.0;
	if (ground.g > 0.0) {
		// Of the four cells nearest, the one before a lamp: hollow, and the one over it.
		for (int i = 0; i < 4; i++) {
			vec2 near = floor(uv / cell + vec2(float(i & 1), float(i >> 1)) - 0.5);
			if (min(texelFetch(mask, ivec2(near), 0).g, texelFetch(mask, ivec2(near) - ivec2(0, 1), 0).g) > 0.5) {
				water = max(water, full - length(((uv / cell - near) * 16.0 - LAMP_AT + bent) / LAMP_OVAL));
			}
		}
	}
	return water;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy + plane_origin;
}

void fragment() {
	vec2 px = floor(world_pos);
	// They shrink slowly as they dry, then go.
	float full = pow(ground_wet.y, 0.4);
	mirror = 0.0;
	// Whether rain falls here at all.
	vec4 over = vec4(to_canvas(WET), veil(WET_DEPTH * ground_wet.x * texture(TEXTURE, UV).b));
	vec2 step_down = vec2(0.0, TEXTURE_PIXEL_SIZE.y / 16.0);
	float water_in = full > 0.0 ? inside(px, UV, TEXTURE_PIXEL_SIZE, full) : -1.0;
	if (water_in <= 0.0 && water_in > -SODDEN * full) {
		over.a = veil(WET_DEPTH * 1.5 * ground_wet.x * texture(TEXTURE, UV).b);
	}
	if (water_in > 0.0) {
		vec3 skyline = mix(SKYLINE, NIGHT_SKYLINE, ground_wet.w);
		vec3 water = mix(WATER, NIGHT_WATER, ground_wet.w);
		if (inside(px - vec2(0.0, 1.0), UV - step_down, TEXTURE_PIXEL_SIZE, full) <= 0.0) {
			over = vec4(to_canvas(BANK), veil(BANK_DEPTH));
		} else {
			mirror = 1.0;
			vec3 c = water;
			vec2 drift = vec2(floor(world_time * CLOUD_DRIFT), 0.0);
			if (inside(px - vec2(0.0, SHADED), UV - SHADED * step_down, TEXTURE_PIXEL_SIZE, full) <= 0.0) {
				c = water * 0.78;
			} else if (inside(px + vec2(0.0, LIT), UV + LIT * step_down, TEXTURE_PIXEL_SIZE, full) <= 0.0) {
				c = mix(water, skyline, 0.75);
			} else if (noise((px + drift) / vec2(14.0, 4.0)) > 0.52) {
				c = mix(water, skyline, 0.4);
			}
			if (ground_wet.z > 0.05) {
				vec2 cell = floor(px / RING_CELL);
				float beat = world_time * RING_BEAT + hash(cell) * 5.0;
				float drop = floor(beat);
				float age = fract(beat);
				// Far enough in for the ring to open whole.
				vec2 middle = (cell + vec2(0.38, 0.2) + vec2(0.24, 0.6) * vec2(hash(cell + drop * 3.1), hash(cell + drop * 7.7))) * RING_CELL;
				vec2 off = (px + 0.5 - middle) * vec2(1.0, 1.9);
				if (abs(length(off) - age * RING_WIDE) < 0.8 && hash(cell + drop * 1.3) < ground_wet.z) {
					c = mix(c, skyline, 1.0 - 0.7 * age);
				}
			}
			over = vec4(to_canvas(c), WATER_DEPTH);
		}
	}
	COLOR = over;
}

void light() {
	bool sky = LIGHT_IS_DIRECTIONAL;
	vec3 got = LIGHT_COLOR.rgb * COLOR.rgb * LIGHT_ENERGY;
	// Every other row of art pixels, each on its own slow beat.
	vec2 px = floor(world_pos);
	// Out here, not in the branch below: derivatives need every pixel alike.
	float per_px = abs(dFdx(world_pos.x));
	float row = step(0.5, fract(px.y * 0.5));
	float shift = floor(world_time * 1.3 + hash(px.yy) * 4.0);
	if (mirror > 0.0) {
		float share;
		if (sky) {
			// Broken dashes all over the water.
			float dash = row * step(0.6, hash(vec2(floor((px.x + shift) / 3.0), px.y)));
			share = mix(SKY_SHEEN, SKY_GLINT, dash) * ground_wet.w;
		} else {
			// Where the art pixel lies from the light, in art pixels: the
			// streak hangs straight down the screen from it. The bolt's
			// flat light is no flame to mirror (its texture's alpha is
			// under GLEAM_NEAR, storm.gd): the sky's glint is the flash's.
			vec2 from = (LIGHT_VERTEX.xy - LIGHT_POSITION.xy) * per_px + px + 0.5 - world_pos;
			float far = clamp(from.y / STREAK_LONG, 0.0, 1.0);
			float wide = STREAK.x + STREAK.y * hash(vec2(px.y, shift));
			float off = from.x + 2.0 * (hash(vec2(shift, px.y)) - 0.5);
			float kept = step(far * 0.8, hash(vec2(px.y + 3.7, shift)));
			share = max(row * kept, step(far, STREAK_WHOLE)) * (1.0 - far * far) * step(-1.0, from.y) * step(abs(off), wide) * smoothstep(GLEAM_NEAR.x, GLEAM_NEAR.y, LIGHT_COLOR.a);
		}
		// The light's own colour, however strong it is.
		vec3 own = LIGHT_COLOR.rgb / max(max(LIGHT_COLOR.r, max(LIGHT_COLOR.g, LIGHT_COLOR.b)), 0.001);
		got += pow(own, vec3(2.5)) * to_canvas(vec3(GLEAM)).r * min(LIGHT_ENERGY * MIRROR, 1.0) * share;
	}
	// A directional light's alpha is its energy again, not a falloff.
	LIGHT = vec4(got, sky ? 1.0 : LIGHT_COLOR.a);
	LAMP_SHOWS(COLOR.rgb * to_canvas(world_tone.rgb));
}
