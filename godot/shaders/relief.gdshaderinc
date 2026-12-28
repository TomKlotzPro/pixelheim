// Light relief (PIX-528, PIX-529): the lamps and the lantern shape the art
// they light, its depth from the forms drawn, never from its pattern (a
// pixel's own light and dark turned the snow, the City's basket paving and
// a stall's stripes into grain). Three forms:
// - carved (RELIEF_CARVED): great flags and stone walls, each
//   stone bevelled from its joints, rising from the joint to a flat top
//   within two pixels; a course's top and foot fade towards the stone's
//   ends, while an end bevels the stone's full height, only its corner pixel
//   at half (a stone's top its own, never a course's ruled line). A joint is a short run of pixels
//   a step darker than this one (RELIEF_OTHER_JOINT, none unless the shader
//   asks); a dark band wider than that (a wall's face, the dark beyond a room, the
//   air) is none. A stone five pixels or less across (a wall's thin
//   course) is a pillow instead. Only great stones carve: the cobbles and
//   every set's edge stones (a mottle: hatch strokes round a paving's rim)
//   and the 3-px brick rows (the basket, a room's floor: a corrugation)
//   lie flat;
// - domed (RELIEF_DOMED): what stands (props, lamps, stalls, crates, trees),
//   rounded from its outline: low by an edge (a texel under half alpha
//   within six pixels), high in the middle;
// - plain (RELIEF_PLAIN): the open ground, water, ice, plaster and cloth,
//   a flat normal and no tap at all.
// Over the form, the art's own tone adds a little (RELIEF_TONE). A shader
// with the relief includes linear.gdshaderinc first, then this, and in its
// fragment() writes
//     NORMAL_MAP = <relief here> ? RELIEF_SHAPE(<form>, <a tile layer>) : RELIEF_FLAT;
// always, both ways: a NORMAL_MAP left unwritten decodes to a skewed normal.
// Writing NORMAL_MAP turns Godot's normal mapping on for good, so light()
// is ours: with the relief off it lights as Godot lights an item with no
// normal map, and every shader writing NORMAL_MAP has it. Its shadows take
// the art's colour (below), as on every floor (frozen, puddles, stair_frost).
//
// The rim (a shader that defines RELIEF_RIM before its include: the figures,
// what grows, the domed props, the see-through ones): each lamp, torch, fire
// or lantern in the dark, the moon at night, the sun by day and a storm's
// lightning light the edge of what stands on the side that faces them, as a
// brush would: a crescent, bright where the outline faces the light, deeper
// and thinner as it turns away, gone past that, and just inside it the
// thing's own colours under that light. The way the outline faces is read
// from the air three texels round (RIM_FIND(keep), in fragment()): one pale
// line of one width lay on every open side before, stair steps and notches
// too, and a figure wore it all round like a sticker's edge. It needs none
// of the relief's normals and shows with Light relief on or off.

// 0 with Light relief off, Lights.RELIEF on (LightRig).
global uniform float relief;
#include "res://shaders/moonlit.gdshaderinc"
// How steep one tone's step makes the surface.
const float RELIEF_K = 20.0;
// Steps of tone under this are the drawing's grain, not its shape: cored out.
const float RELIEF_GRAIN = 0.05;
// A step over the grain shapes up to RELIEF_STEP where it goes down into a
// dark (under RELIEF_DARK: an outline, a beam, a crate's frame), and no more
// than RELIEF_SOFT_STEP between two lit tones (a painted stripe, a speck).
const float RELIEF_STEP = 0.15;
const float RELIEF_SOFT_STEP = 0.02;
const float RELIEF_DARK = 0.10;
// The relief is whole where the light's own falloff (its texture's alpha, 1
// at its heart, 0 at its edge) is over this, and gone at its edge: each light
// by its own reach, the same at any window size.
const float RELIEF_FADE = 0.2;
const vec3 RELIEF_FLAT = vec3(0.5, 0.5, 1.0);
// The forms, as Relief.PLAIN, CARVED and DOMED say them.
const int RELIEF_PLAIN = 0;
const int RELIEF_CARVED = 1;
const int RELIEF_DOMED = 2;
// A tile's pitch in a TileSet's padded copy of its sheet: 16 pixels and a
// copy of its edge each side (use_texture_padding, test_relief).
const float RELIEF_PITCH = 18.0;
// A joint is this much darker than the stone by it (the sandstone's 10%, the
// floors' more): the CC0 dungeons' stone's (dungeon.gdshader).
const float RELIEF_JOINT = 0.08;
// The joint step of what carves: none, so tile layers lie flat, unless the
// shader defines it before its include (dungeon.gdshader: the dungeons' stone).
#ifndef RELIEF_OTHER_JOINT
#define RELIEF_OTHER_JOINT 0.0
#endif
// How steep a stone's bevel is at its joint (half that a pixel further in):
// at 0.45 a lamp 20 px off moved 0.4% of the City's pixels, unseen; at 1.5
// with its courses whole they read as ruled lines.
const float RELIEF_CARVE = 1.2;
// A course's joint runs on across the paving: its bevels (a stone's top and
// foot) a third as steep as a stone's ends, or the courses read as stripes
// (0.7: a course's top +7 levels over half the City's square; 0.5: the gate
// road's one-stone strip under the lantern a ladder's rungs).
const float RELIEF_COURSE = 0.35;
// How steep a small stone's pillow is by its joints (a wall's thin course;
// the basket's and the floors' 3-px rows were a corrugation at 0.4, ruled
// stripes at 0.8: they lie flat).
const float RELIEF_PILLOW = 0.4;
// How steep a prop's dome is at its outline: its outline is dark, so the
// slope shows a pixel or two inside it, a gentle roundness.
const float RELIEF_DOME = 2.0;
// How much of the old depth from the tone stays over the form.
const float RELIEF_TONE = 0.1;
// The least light a slope turned away keeps: a lamp grazing a bevel far off
// left it black, grain on the cobbles.
const float RELIEF_SHADE_MIN = 0.5;

// A pixel's height: its luminance in linear light, times its alpha.
float relief_h(vec4 c) {
	return dot(to_light(c.rgb), vec3(0.299, 0.587, 0.114)) * c.a;
}

// The texel `off` from the pixel at `uv`, kept on its piece: a sprite's on
// its region on the sheet (`keep` 0; the region snapped to whole texels, as
// the desktop renderer hands it over in half floats), a tile's on its tile of
// the TileSet's padded sheet, clamped (1: a tap past its edge reads the edge,
// so a piece's cut is no outline) or, carved (2), clamped across (its
// tiles are laid at random, and at the paving's edge the column wrapped
// round drew a joint that isn't there) and wrapped down (its courses run
// on: a joint on its top row is the row under the tile above's too).
ivec2 relief_texel(vec2 uv, vec2 px, vec4 region, vec2 off, int keep) {
	vec2 texel = floor(uv / px);
#ifdef RELIEF_WHOLE_SHEET
	// One picture laid in blocks (dungeon.gdshader): what lies beside the
	// pixel there lies beside it on the screen.
	return ivec2(clamp(texel + off, vec2(0.0), round(1.0 / px) - 1.0));
#endif
	if (keep == 0) {
		vec2 lo = round(region.xy / px);
		return ivec2(clamp(texel + off, lo, lo + round(abs(region.zw) / px) - 1.0));
	}
	vec2 lo = floor(texel / RELIEF_PITCH) * RELIEF_PITCH + 1.0;
	if (keep == 1) {
		return ivec2(clamp(texel + off, lo, lo + 15.0));
	}
	return ivec2(vec2(clamp(texel.x + off.x, lo.x, lo.x + 15.0), lo.y + mod(texel.y + off.y - lo.y, 16.0)));
}

// The step from height `b` to `a`, its grain cored out and capped by how dark
// its darker side is.
float relief_step(float a, float b, float grain, float dark) {
	float d = a - b;
	float cap = mix(RELIEF_STEP, RELIEF_SOFT_STEP, smoothstep(0.5 * dark, dark, min(a, b)));
	return clamp(d - clamp(d, -grain, grain), -cap, cap);
}

// The little the tone adds, from the heights left, right, up and down.
vec2 relief_tone(float l, float r, float u, float d) {
	return vec2(relief_step(l, r, RELIEF_GRAIN, RELIEF_DARK), relief_step(d, u, RELIEF_GRAIN, RELIEF_DARK)) * RELIEF_K * RELIEF_TONE;
}

// The normal of a slope (a flipped piece is mirrored on the screen, never in
// its UV: its region's size is negative).
vec3 relief_slope(vec2 slope, vec4 region) {
	return normalize(vec3(slope * sign(region.zw) * relief, 1.0)) * 0.5 + 0.5;
}

// One way out from a pixel of height `c`, the heights 1, 2 and 3 pixels off:
// x how far it bevels down that way (1 by a joint, 0.5 a pixel in), y 1 when
// anything darker by `joint` lies within those 3. A joint is a run of one or
// two pixels darker by `joint` that ends; a longer one is a face or the air.
vec2 relief_ray(float c, vec3 q, float joint) {
	float under = c * (1.0 - joint);
	bool d1 = q.x < under;
	bool d2 = q.y < under;
	bool d3 = q.z < under;
	if (d1 && !(d2 && d3)) {
		return vec2(1.0, 1.0);
	}
	if (!d1 && d2 && !d3) {
		return vec2(0.5, 1.0);
	}
	return vec2(0.0, d1 || d2 || d3 ? 1.0 : 0.0);
}

// A stone's pixel, bevelled from its joints (the heights out left, right,
// up and down): only on a stone's top, never where a neighbour is lighter
// by a step (inside a joint, by its darker corner, on a darker stone by a
// lighter one: specks once). A stone no more than five pixels across either
// way (a brick's 3-px row) is a pillow: each pixel sloped from the nearest
// joint on each axis, whole, at RELIEF_PILLOW, but not across a stone of two
// pixels or less (carved as a big stone, only each brick's end showed, a
// mark; left flat, the bricks were; every pixel of a tiny stone sloped was
// grain). On a bigger stone an end's bevel runs the stone's whole height,
// only its corner pixel faded (faded two pixels in from each course, a
// 2-3 px pill was left mid-height: rows of rivets on the squares), and a
// course's fades towards the stone's ends, so its tops are each stone's,
// never one bright line.
vec3 relief_carved(float c, vec3 l, vec3 r, vec3 u, vec3 d, float joint, vec4 region) {
	vec2 form = vec2(0.0);
	if (max(max(l.x, r.x), max(u.x, d.x)) * (1.0 - joint) <= c) {
		vec2 rl = relief_ray(c, l, joint);
		vec2 rr = relief_ray(c, r, joint);
		vec2 ru = relief_ray(c, u, joint);
		vec2 rd = relief_ray(c, d, joint);
		vec2 bevel = vec2(rr.x - rl.x, ru.x - rd.x);
		if ((rl.y > 0.0 && rr.y > 0.0) || (ru.y > 0.0 && rd.y > 0.0)) {
			form = bevel * vec2(min(rl.x, rr.x) < 0.5 ? RELIEF_PILLOW : 0.0, min(ru.x, rd.x) < 0.5 ? RELIEF_PILLOW : 0.0);
		} else {
			form = bevel * vec2(max(ru.x, rd.x) < 1.0 ? 1.0 : 0.5, (1.0 - max(rl.x, rr.x)) * RELIEF_COURSE) * RELIEF_CARVE;
		}
	}
	return relief_slope(form + relief_tone(l.x, r.x, u.x, d.x), region);
}

// How low a prop lies by its outline one way: the alphas 1, 2, 4 and 6
// pixels off; the nearer the first one under half, the lower.
float relief_rim(float a1, float a2, float a4, float a6) {
	return a1 < 0.5 ? 6.0 / 7.0 : (a2 < 0.5 ? 5.0 / 7.0 : (a4 < 0.5 ? 3.0 / 7.0 : (a6 < 0.5 ? 1.0 / 7.0 : 0.0)));
}

// A prop's pixel `c`, domed from its outline: its neighbours `l`, `r`, `u`,
// `d`, and the alphas 2, 4 and 6 pixels out each way.
vec3 relief_domed(vec4 c, vec4 l, vec4 r, vec4 u, vec4 d, vec3 la, vec3 ra, vec3 ua, vec3 da, vec4 region) {
	if (c.a < 0.5) {
		return RELIEF_FLAT;
	}
	vec2 rim = vec2(relief_rim(r.a, ra.x, ra.y, ra.z) - relief_rim(l.a, la.x, la.y, la.z), relief_rim(u.a, ua.x, ua.y, ua.z) - relief_rim(d.a, da.x, da.y, da.z));
	return relief_slope(rim * RELIEF_DOME + relief_tone(relief_h(l), relief_h(r), relief_h(u), relief_h(d)), region);
}

// TEXTURE is read here, in the fragment() the macro is written in, never in a
// function of our own (land.md). `keep` as relief_texel's.
#define RELIEF_TAP(dx, dy, keep) texelFetch(TEXTURE, relief_texel(UV, TEXTURE_PIXEL_SIZE, REGION_RECT, vec2(dx, dy), keep), 0)
#define RELIEF_H(dx, dy, keep) relief_h(RELIEF_TAP(dx, dy, keep))
#define RELIEF_RUN(dx, dy, keep) vec3(RELIEF_H(dx, dy, keep), RELIEF_H(2.0 * (dx), 2.0 * (dy), keep), RELIEF_H(3.0 * (dx), 3.0 * (dy), keep))
#define RELIEF_ALPHAS(dx, dy, keep) vec3(RELIEF_TAP(2.0 * (dx), 2.0 * (dy), keep).a, RELIEF_TAP(4.0 * (dx), 4.0 * (dy), keep).a, RELIEF_TAP(6.0 * (dx), 6.0 * (dy), keep).a)
#define RELIEF_CARVE_NORMAL(tiles) relief_carved(RELIEF_H(0.0, 0.0, (tiles) ? 2 : 0), RELIEF_RUN(-1.0, 0.0, (tiles) ? 2 : 0), RELIEF_RUN(1.0, 0.0, (tiles) ? 2 : 0), RELIEF_RUN(0.0, -1.0, (tiles) ? 2 : 0), RELIEF_RUN(0.0, 1.0, (tiles) ? 2 : 0), RELIEF_OTHER_JOINT, REGION_RECT)
#define RELIEF_DOME_NORMAL(tiles) relief_domed(RELIEF_TAP(0.0, 0.0, (tiles) ? 1 : 0), RELIEF_TAP(-1.0, 0.0, (tiles) ? 1 : 0), RELIEF_TAP(1.0, 0.0, (tiles) ? 1 : 0), RELIEF_TAP(0.0, -1.0, (tiles) ? 1 : 0), RELIEF_TAP(0.0, 1.0, (tiles) ? 1 : 0), RELIEF_ALPHAS(-1.0, 0.0, (tiles) ? 1 : 0), RELIEF_ALPHAS(1.0, 0.0, (tiles) ? 1 : 0), RELIEF_ALPHAS(0.0, -1.0, (tiles) ? 1 : 0), RELIEF_ALPHAS(0.0, 1.0, (tiles) ? 1 : 0), REGION_RECT)
// The normal for `form` (`tiles`: a tile layer), carved only where the sheet
// has a joint step there; only the branch taken is read.
#define RELIEF_SHAPE(form, tiles) ((form) == RELIEF_DOMED ? RELIEF_DOME_NORMAL(tiles) : ((form) == RELIEF_CARVED && RELIEF_OTHER_JOINT > 0.0 ? RELIEF_CARVE_NORMAL(tiles) : RELIEF_FLAT))

#ifdef RELIEF_RIM
// 0 by day, Lights.RIM in the dark (LightRig.rim_strength). Not `rim`:
// relief_domed's local of that name then read the global, and the web's
// shader failed to compile.
global uniform float light_rim;
// The sun's by day (LightRig.sun_rim): 0 under cloud, a roof or the night.
global uniform float sun_rim;
// The sun's shadows (xy: longer as it sinks), the moon (w), and the
// lightning's flash now (LightRig.flash_rim).
global uniform vec4 sun;
global uniform float rim_flash;
// From fragment() to light(): the way out of the figure at this texel, as
// the screen shows it (x right, y down), and how deep in from its outline it
// lies (z: 1 on it, 2 and 3 inside, 0: no rim here); and what the sky has
// added to COLOR, for a lamp to leave out: it brightens the thing, never
// the moon's light on it.
varying vec3 rim_out;
// And on the outline, the thing's own colour just inside it: what the light
// falls on, or a dark outline under the sun went a muddy grey.
varying vec3 rim_body;
varying vec3 rim_sky;
// A notch keeps its dark: less than this share of the ring round it is air.
const float RIM_AIR = 0.3;
// The outline takes a light from where it turns to it to where it faces it
// (the cosine between them), in three tones.
const float RIM_TURN = 0.22;
const float RIM_FACES = 0.92;
// How far in from the outline its own colour is read.
const float RIM_IN = 1.9;
// How far in from the outline the light goes: a figure 2, a tree or a prop 3.
#ifndef RIM_DEEP
#define RIM_DEEP 3.0
#endif
// A lamp's line is whole where its falloff (its texture's alpha, 1 at its
// heart, 0 at its edge) is over RIM_NEAR and gone under RIM_FAR; none at its
// heart, light from all round (a lamp's own glass, the hero's own lantern).
const float RIM_FAR = 0.08;
#ifdef FIGURE
// Whoever stands there wears it from further off, and more of the flame's
// gold in it: it is what lifts them off the dark. What the other lamps have
// made of them stays under this one's line (RIM_KEEPS).
const float RIM_NEAR = 0.2;
const float RIM_GOLD = 1.15;
const float RIM_KEEPS = 1.0;
#else
const float RIM_NEAR = 0.3;
const float RIM_GOLD = 1.6;
const float RIM_KEEPS = 0.0;
#endif
const float RIM_HEART = 0.85;
// Where the sky's lights fall from (the painted light's side), the moon's
// two tones and the sun's, at noon and low, as the screen shows them, and
// how much of each an edge takes.
const vec2 RIM_SKY_WAY = vec2(-0.62, -0.78);
const vec3 RIM_MOON = vec3(0.72, 0.83, 1.0);
const vec3 RIM_MOON_DEEP = vec3(0.33, 0.43, 0.78);
const vec3 RIM_NOON = vec3(1.0, 0.97, 0.84);
const vec3 RIM_NOON_DEEP = vec3(0.6, 0.55, 0.52);
const vec3 RIM_LOW = vec3(1.0, 0.78, 0.42);
const vec3 RIM_LOW_DEEP = vec3(0.86, 0.4, 0.24);
#ifndef RIM_MOON_SHARE
#define RIM_MOON_SHARE 0.6
#endif
#ifndef RIM_SUN_SHARE
#define RIM_SUN_SHARE 0.9
#endif
// How much of the line is the thing's own colour under the light, the rest
// the light's; and how bright the light makes it. At noon all of it: the sun
// thins an outline to the thing's own tone. Low, it gilds it.
const vec2 RIM_OWN = vec2(0.4, 1.7);
const vec2 RIM_OWN_NOON = vec2(1.0, 1.0);
// How much of the moon's edge a lamp near by leaves it.
const float RIM_SILVER = 0.7;
// The lightning's share of its own colour on an edge that looks up, at the
// flash's height.
const float RIM_FLASH = 0.8;

// Which of the texels `r` off are air: left, right, up, down; and at the
// corners: up left, up right, down left, down right. TEXTURE is read inline,
// in fragment(), its taps kept on its piece (`keep` as relief_texel's): a
// frame's or a piece's cut is no edge.
#define RIM_SIDES(r, keep) (1.0 - step(0.5, vec4(RELIEF_TAP(-(r), 0.0, keep).a, RELIEF_TAP(r, 0.0, keep).a, RELIEF_TAP(0.0, -(r), keep).a, RELIEF_TAP(0.0, r, keep).a)))
#define RIM_CORNERS(r, keep) (1.0 - step(0.5, vec4(RELIEF_TAP(-(r), -(r), keep).a, RELIEF_TAP(r, -(r), keep).a, RELIEF_TAP(-(r), r, keep).a, RELIEF_TAP(r, r, keep).a)))

// The way out and how deep, from the air one, two and three texels off (the
// corners of the first two are the same texels). A flipped piece is mirrored
// on the screen, never in its UV: its region's size is negative.
vec3 rim_bend(vec4 near, vec4 corners, vec4 next, vec4 far, vec4 far_corners, vec4 region) {
	vec4 s = near + next + far;
	vec4 d = 2.0 * corners + far_corners;
	vec2 way = vec2(s.y - s.x, s.w - s.z) + vec2(d.y + d.w - d.x - d.z, d.z + d.w - d.x - d.y) * 0.707;
	float bends = length(way);
	if (dot(s + d, vec4(1.0)) < RIM_AIR * 24.0 || bends < 0.5) {
		return vec3(0.0);
	}
	float deep = dot(near, vec4(1.0)) > 0.0 ? 1.0 : (dot(corners + next, vec4(1.0)) > 0.0 ? 2.0 : 3.0);
	return vec3(way / bends * sign(region.zw), deep);
}

// In fragment(): `rim_out` for this texel; inside, four sides and corners
// three off say so and no more is read.
#define RIM_FIND(keep) rim_out = vec3(0.0); rim_body = vec3(0.0); if (light_rim + sun_rim > 0.0 && RELIEF_TAP(0.0, 0.0, keep).a >= 0.5) { vec4 rim_far = RIM_SIDES(3.0, keep); vec4 rim_corners = RIM_CORNERS(2.0, keep); if (dot(rim_far + rim_corners, vec4(1.0)) > 0.0) { rim_out = rim_bend(RIM_SIDES(1.0, keep), RIM_CORNERS(1.0, keep), RIM_SIDES(2.0, keep), rim_far, rim_corners, REGION_RECT); vec2 rim_in = -round(RIM_IN * rim_out.xy * sign(REGION_RECT.zw)); rim_body = to_display(RELIEF_TAP(rim_in.x, rim_in.y, keep).rgb); } }

// How much of a light lying `way` this texel's edge takes: none, a third,
// two thirds or all, a brush's tones and no smear.
float rim_takes(vec2 way) {
	float faces = rim_out.z > 0.0 ? smoothstep(RIM_TURN, RIM_FACES, dot(rim_out.xy, way)) : 0.0;
	return faces > 0.78 ? 1.0 : (faces > 0.48 ? 0.66 : (faces > 0.2 ? 0.33 : 0.0));
}

// How much of the texel a rim is, by how deep it lies.
float rim_share(float takes, float share) {
	if (rim_out.z < 1.5) {
		return (0.45 + 0.5 * takes) * share;
	}
	return share * (rim_out.z < 2.5 ? (takes > 0.5 ? 0.75 * takes : 0.0) : (takes > 0.9 && RIM_DEEP > 2.5 ? 0.4 : 0.0));
}

// The texel shown as `c`, `own` its colour by day, with a rim on it: on the
// outline the light itself, `bright` where it is faced and `deep` where it
// turns away; inside, the thing's own colour under that light, less and less.
vec3 rim_paint(vec3 c, vec3 own, vec3 bright, vec3 deep, float takes, float share, vec2 body) {
	vec3 line = min(own * bright * 1.6 + bright * 0.2, vec3(1.0));
	if (rim_out.z < 1.5) {
		line = mix(deep, bright, takes);
		line = mix(line, min(rim_body * line * body.y, vec3(1.0)), body.x);
	}
	return mix(c, line, rim_share(takes, share));
}

// What the sky adds to the texel `c`: the sun by day, the moon by night, as
// the night's own tone will show it (`world_tone`, over all the canvas).
vec3 rim_by_sky(vec3 c) {
	float moon = RIM_MOON_SHARE * light_rim * clamp(sun.w, 0.0, 1.0);
	float day = RIM_SUN_SHARE * sun_rim;
	float takes = moon + day > 0.0 ? rim_takes(RIM_SKY_WAY) : 0.0;
	if (takes <= 0.0) {
		return vec3(0.0);
	}
	vec3 tone = max(to_canvas(world_tone.rgb), vec3(0.05));
	vec3 own = to_display(c);
	vec3 shown = to_display(c * tone);
	float low = smoothstep(0.9, 1.4, length(sun.xy));
	if (rim_out.z < 1.5 || low > 0.0) {
		shown = rim_paint(shown, own, mix(RIM_NOON, RIM_LOW, low), mix(RIM_NOON_DEEP, RIM_LOW_DEEP, low), takes, day * (rim_out.z < 1.5 ? 1.0 : low), mix(RIM_OWN_NOON, RIM_OWN, low));
	}
	shown = rim_paint(shown, own, RIM_MOON, RIM_MOON_DEEP, takes, moon, RIM_OWN);
	return to_canvas(shown) / tone - c;
}

// In fragment(), once RIM_FIND is done and COLOR is final.
#define RIM_SKY rim_sky = rim_by_sky(COLOR.rgb); COLOR.rgb += rim_sky
// As RIM_SKY, of a thing the night turns blue, so a lamp brings its own
// colours back.
#define MOONLIT_SKY vec3 by_day = COLOR.rgb; COLOR.rgb = moonlit_thing(by_day); RIM_SKY; rim_sky = COLOR.rgb - by_day
#endif

// A lamp's energy (Lights.LAMP_ENERGY) to how far it brings the day back.
const float LAMP_STRENGTH = 2.4;
// How near the day it comes, and the brightest it shows any ground: over
// either the ground under it bloomed, dirt gold and snow white.
const float LAMP_DAY = 0.9;
const float LAMP_MOST = 0.76;
// How much deeper an amber a flame's light is where it is almost spent (red
// alone turned pale dirt salmon pink there).
const vec3 LAMP_EMBER = vec3(1.2, 0.97, 0.85);
// Snow has no colour of its own to come back: it takes the flame's, pale gold
// by the lamp and a deeper amber the less of it is left, or the blue it mixes
// with made dishwater of it. How deep, by the lamp and at its light's edge;
// how white in every channel a ground is that takes it; and the brightest, the
// desktop's wide glow adding the rest there (over it, whoever stood by the
// lamp was in a fog).
const vec2 LAMP_ON_SNOW = vec2(0.8, 2.6);
const vec2 LAMP_SNOW = vec2(0.6, 0.8);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
const float LAMP_SNOW_MOST = 0.86;
#else
const float LAMP_SNOW_MOST = 0.82;
#endif
// A figure by a lamp (FIGURE) keeps every tone it is drawn in: it comes as
// near its own day as the lamp is, as warm as the flame, and no nearer
// however many burn there: added, two torches and a stair made one lemon blot
// of a face. Under a roof or the rock a lamp's energy goes less far than under
// the sky (FIGURE_STRENGTH); its outline takes a share of it (FIGURE_LINE).
const float FIGURE_WARM = 0.4;
const float FIGURE_STRENGTH = 1.25;
const float FIGURE_LINE = 0.35;

// Off, or the lightning's flat sky: the light as Godot gives it with no
// normal map (a directional light's alpha is its energy again, as in
// puddles.gdshader). On, a lamp lights each pixel by its slope towards the
// lamp: more on a slope facing it, less on one turned away (never under
// RELIEF_SHADE_MIN), a slope across its light as a flat pixel, so the light
// shapes the art and never dims it as a whole; whole near the lamp and none
// at its light's edge.
void light() {
	float shade = 1.0;
	// Towards the light and up, whichever way Godot hands it over.
	vec3 to_light = LIGHT_DIRECTION * (LIGHT_DIRECTION.z < 0.0 ? -1.0 : 1.0);
	if (relief > 0.0 && !LIGHT_IS_DIRECTIONAL) {
		float lit = 1.0 + dot(NORMAL.xy, to_light.xy) / max(NORMAL.z * to_light.z, 0.05);
		float near = smoothstep(0.0, RELIEF_FADE, LIGHT_COLOR.a);
		shade = clamp(mix(1.0, lit, near * min(relief, 1.0)), RELIEF_SHADE_MIN, 2.0);
	}
#ifdef RELIEF_RIM
	// The art without the moon's tone: no light brightens that.
	vec3 art = COLOR.rgb - rim_sky;
	// An edge in a light of its own (rim_out.z below 0): no lamp dims it.
	bool own_light = rim_out.z < 0.0;
#else
	vec3 art = COLOR.rgb;
	bool own_light = false;
#endif
	vec3 lamp = LIGHT_COLOR.rgb;
	// What shows here before any light.
	vec3 by_night = COLOR.rgb * to_canvas(world_tone.rgb);
	LIGHT = vec4(lamp * art * LIGHT_ENERGY * shade, LIGHT_IS_DIRECTIONAL ? 1.0 : LIGHT_COLOR.a);
	// Under the night's sky a light gives things back their own colours, as
	// warm as its flame, out of the night's blue: added onto the blue, a lamp
	// turned green to olive and never lit a wall or a face beside it.
	if (!LIGHT_IS_DIRECTIONAL) {
		vec3 glass = to_display(lamp);
		glass /= max(max(glass.r, glass.g), max(glass.b, 0.01));
		// A night red with fires (the Night of Ash) gives the ground no day
		// back: its light stays the fire's.
		vec3 flame = LAMP_DAY * mix(pow(glass, vec3(0.3)), glass, smoothstep(1.4, 1.6, world_tone.r / max(world_tone.g, 0.01)));
		float burn = min(LIGHT_ENERGY * LAMP_STRENGTH, 1.0);
		bool flat_ground = false;
#ifdef LIGHT_POOL
		flat_ground = flat_here > 0.5;
		float reach = (LIGHT_POSITION.z / view_of.x - LIGHT_HEIGHT) * LIGHT_PACK;
		if (flat_ground && abs(reach) > 0.5) {
			// It breathes with its flame, as wide as that burns.
			reach *= 0.9 + 0.1 * min(LIGHT_ENERGY * LAMP_STRENGTH, 1.6);
			float share = light_pool((LIGHT_VERTEX.xy - LIGHT_POSITION.xy) / view_of.xy, reach, floor(pool_at)) * burn;
			vec3 ember = glass.r > glass.b * 1.25 ? mix(LAMP_EMBER, vec3(1.0), share) : vec3(1.0);
			vec3 lit = own_land * flame * ember * min(shade, 1.3);
			float snow = smoothstep(LAMP_SNOW.x, LAMP_SNOW.y, min(own_land.r, own_land.b));
			lit = mix(lit, own_land * pow(glass, vec3(mix(LAMP_ON_SNOW.y, LAMP_ON_SNOW.x, share))), snow);
			lit *= min(1.0, mix(LAMP_MOST, LAMP_SNOW_MOST, snow) / max(max(lit.r, max(lit.g, lit.b)), 0.01));
			if (flat_here > 1.5) {
				// On open water its pool is faint, and the lamp itself lies on it.
				float heat = reach > 0.0 ? lamp_stroke(floor((LIGHT_VERTEX.xy - LIGHT_POSITION.xy) / view_of.xy), reach, floor(pool_at), flat_here - 2.0) : -1.0;
				share *= WATER_POOL;
				if (heat >= 0.0) {
					// A flame's own inks, gold to ember; another light's own hue.
					lit = glass.r > glass.b * 1.25 && glass.g > 0.45 ? INK_FLAME[int(heat * 3.99)] : pow(glass, vec3(mix(2.4, 0.8, heat))) * mix(0.6, 1.05, heat);
					share = burn;
				}
			}
			vec3 shown = mix(night_land, lit, share);
			LIGHT = share > 0.0 ? vec4((to_canvas(shown) - by_night) / share, share) : vec4(0.0);
		}
#endif
#ifdef FIGURE
		if (!own_light) {
			vec3 bare = to_display(by_night);
			vec3 lit = max(to_display(art) * pow(glass, vec3(FIGURE_WARM)), bare);
			float share = LIGHT_COLOR.a * (2.0 - LIGHT_COLOR.a) * min(LIGHT_ENERGY * mix(FIGURE_STRENGTH, LAMP_STRENGTH, world_tone.w), 1.0);
			// As far on either canvas.
			vec3 whole = to_canvas(lit) - by_night;
			vec3 some = to_canvas(mix(bare, lit, share)) - by_night;
			LIGHT = vec4(whole, dot(some, vec3(1.0)) / max(dot(whole, vec3(1.0)), 0.001));
			// Its outline is the rims' first: lit whole, one lamp put out another's.
			LIGHT.a *= light_rim > 0.0 && rim_out.z == 1.0 ? FIGURE_LINE : 1.0;
		}
#else
		if (!flat_ground && !own_light && world_tone.w > 0.0) {
			LIGHT.rgb = mix(LIGHT.rgb, (art * to_canvas(flame) * shade - by_night) * burn, world_tone.w);
			LIGHT.a *= 2.0 - LIGHT.a;
		}
#endif
	}
#ifdef RELIEF_RIM
	if (light_rim > 0.0 && !LIGHT_IS_DIRECTIONAL && rim_out.z > 0.0) {
		// Its crescent. A light lower on the screen stands in front, between
		// us and what it lights: it lights the face, and little of the edge
		// (a lamp's own lanterns took a ruled line along their feet from
		// their pool below them).
		vec2 way = to_light.xy / max(length(to_light.xy), 0.0001);
		float behind = 1.0 - 0.85 * smoothstep(0.35, 0.95, way.y);
		way = vec2(way.x, min(way.y, 0.15));
		float takes = rim_takes(way / max(length(way), 0.0001));
		float share = light_rim * behind * smoothstep(RIM_FAR, RIM_NEAR, LIGHT_COLOR.a) * (1.0 - smoothstep(RIM_HEART - 0.1, RIM_HEART, LIGHT_COLOR.a)) * min(LIGHT_ENERGY * LAMP_STRENGTH, 1.0);
		// The moon's side by a lamp keeps its silver: a figure there is drawn
		// in two lights.
		float silver = rim_out.z < 1.5 ? RIM_SILVER * clamp(sun.w, 0.0, 1.0) * rim_takes(RIM_SKY_WAY) : 0.0;
		LIGHT.rgb *= 1.0 - silver;
		if (takes > 0.0 && share > 0.0) {
			// Its own colour, whatever lies under it: what it takes the texel
			// to, over what the night and its pool have made of it.
			vec3 glass = to_display(LIGHT_COLOR.rgb);
			glass /= max(max(glass.r, glass.g), max(glass.b, 0.01));
			vec3 lit = by_night + LIGHT.rgb * LIGHT.a;
			float kept = RIM_KEEPS * (1.0 - LIGHT.a) * (1.0 - rim_share(takes, share));
			LIGHT = vec4(to_canvas(rim_paint(to_display(lit), to_display(art), pow(glass, vec3(RIM_GOLD)), pow(glass, vec3(3.4)) * 0.9, takes, share, RIM_OWN)) - by_night, 1.0);
			LIGHT = vec4(LIGHT.rgb / max(1.0 - kept, 0.001), 1.0 - kept);
		}
	}
	// The lightning (PIX-545): its sky lights every edge that looks up, as
	// bright as the flash is now.
	if (LIGHT_IS_DIRECTIONAL && rim_flash > 0.0 && rim_out.z == 1.0) {
		LIGHT.rgb += LIGHT_COLOR.rgb * RIM_FLASH * rim_flash * rim_takes(vec2(0.0, -1.0)) * COLOR.a;
	}
#endif
	LAMP_SHOWS(by_night);
}
