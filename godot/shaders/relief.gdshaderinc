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
// what grows, the domed props, the see-through ones): each lamp, torch, fire,
// spell or lantern in the dark, the moon at night, the sun by day, a burning
// village's sky and a storm's lightning light the edge of what stands on the side that faces
// them, each in its own colour: one unbroken line, bright where the outline
// faces the light, deeper as it turns away, gone past that, and just inside
// it the thing's own colours under that light. The way the outline faces is
// read from the air three texels round (RIM_FIND(keep), in fragment()), and
// light() looks for air on the light's side (RIM_TAKES): a feather or a hilt
// too thin to face anywhere has a lit side too, and what stands in an arm's
// or a satchel's shade has none. The sky's side is where the shadows come
// from, so it turns with the hours; a flame's flickers. A figure (FIGURE) is
// lit as a whole from one side: darker on the far one, its front dimmer with
// the lamp behind it; and no line is drawn round it: its ink stays ink, and the
// light lies on the cloth and the hair just within, sinking as the form turns
// (WRAPS). It needs none of the relief's normals and shows with
// Light relief on or off.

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

// Where the piece lies in its sheet: its region, or what a shader whose pieces
// have their seasons says before its include (season.gdshaderinc).
#ifndef PIECE_RECT
#define PIECE_RECT REGION_RECT
#endif
// TEXTURE is read here, in the fragment() the macro is written in, never in a
// function of our own (land.md). `keep` as relief_texel's.
#define RELIEF_TAP(dx, dy, keep) texelFetch(TEXTURE, relief_texel(UV, TEXTURE_PIXEL_SIZE, PIECE_RECT, vec2(dx, dy), keep), 0)
#define RELIEF_H(dx, dy, keep) relief_h(RELIEF_TAP(dx, dy, keep))
#define RELIEF_RUN(dx, dy, keep) vec3(RELIEF_H(dx, dy, keep), RELIEF_H(2.0 * (dx), 2.0 * (dy), keep), RELIEF_H(3.0 * (dx), 3.0 * (dy), keep))
#define RELIEF_ALPHAS(dx, dy, keep) vec3(RELIEF_TAP(2.0 * (dx), 2.0 * (dy), keep).a, RELIEF_TAP(4.0 * (dx), 4.0 * (dy), keep).a, RELIEF_TAP(6.0 * (dx), 6.0 * (dy), keep).a)
#define RELIEF_CARVE_NORMAL(tiles) relief_carved(RELIEF_H(0.0, 0.0, (tiles) ? 2 : 0), RELIEF_RUN(-1.0, 0.0, (tiles) ? 2 : 0), RELIEF_RUN(1.0, 0.0, (tiles) ? 2 : 0), RELIEF_RUN(0.0, -1.0, (tiles) ? 2 : 0), RELIEF_RUN(0.0, 1.0, (tiles) ? 2 : 0), RELIEF_OTHER_JOINT, PIECE_RECT)
#define RELIEF_DOME_NORMAL(tiles) relief_domed(RELIEF_TAP(0.0, 0.0, (tiles) ? 1 : 0), RELIEF_TAP(-1.0, 0.0, (tiles) ? 1 : 0), RELIEF_TAP(1.0, 0.0, (tiles) ? 1 : 0), RELIEF_TAP(0.0, -1.0, (tiles) ? 1 : 0), RELIEF_TAP(0.0, 1.0, (tiles) ? 1 : 0), RELIEF_ALPHAS(-1.0, 0.0, (tiles) ? 1 : 0), RELIEF_ALPHAS(1.0, 0.0, (tiles) ? 1 : 0), RELIEF_ALPHAS(0.0, -1.0, (tiles) ? 1 : 0), RELIEF_ALPHAS(0.0, 1.0, (tiles) ? 1 : 0), PIECE_RECT)
// The normal for `form` (`tiles`: a tile layer), carved only where the sheet
// has a joint step there; only the branch taken is read.
#define RELIEF_SHAPE(form, tiles) ((form) == RELIEF_DOMED ? RELIEF_DOME_NORMAL(tiles) : ((form) == RELIEF_CARVED && RELIEF_OTHER_JOINT > 0.0 ? RELIEF_CARVE_NORMAL(tiles) : RELIEF_FLAT))

#ifdef RELIEF_RIM
#include "res://shaders/wind.gdshaderinc"
// 0 by day, Lights.RIM in the dark (LightRig.rim_strength). Not `rim`:
// relief_domed's local of that name then read the global, and the web's
// shader failed to compile.
global uniform float light_rim;
// The sun's by day (LightRig.sun_rim): 0 under cloud, a roof or the night.
global uniform float sun_rim;
// The burning village's sky, on the Night of Ash (LightRig.ash_rim).
global uniform float ash_rim;
// The sun's shadows (xy: longer as it sinks; the moon's by night), the moon
// (w), and the lightning's flash now (LightRig.flash_rim).
global uniform vec4 sun;
global uniform float rim_flash;
// The northern lights' colour in the moon's line, and how much of it is theirs
// (Curtains); none but under them.
global uniform vec4 sky_glow;
// From fragment() to light(): the way out of the figure at this texel, as
// the screen shows it (x right, y down; none on a thing too thin to have
// one), and how deep in from its outline it lies (z: 1 on it, 2 and 3
// inside, 0: no rim here); and what the sky has added to COLOR, for a lamp
// to leave out: it brightens the thing, never the moon's light on it.
varying vec3 rim_out;
// And on the outline, the thing's own colour just inside it: what the light
// falls on, or a dark outline under the sun went a muddy grey.
varying vec3 rim_body;
varying vec3 rim_sky;
// How much of the moon's light this edge wears: a lamp near by leaves it.
varying float rim_moonlit;
// For light() to look for the air on its side of the thing (RIM_OPEN): this
// texel on its sheet, its piece's first and last texel there, and which way
// its picture is turned (a mirrored piece's region has a negative size).
varying vec2 rim_at;
varying vec4 rim_piece;
varying vec2 rim_turned;
// An edge takes a light from RIM_TURN (the cosine between the way out and the
// light's), in its deep tone, and whole from RIM_FACES.
const float RIM_TURN = 0.08;
const float RIM_FACES = 0.55;
// How far in from the outline its own colour is read.
const float RIM_IN = 1.9;
// How far in from the outline the light goes: a figure 2, a tree or a prop 3.
#ifndef RIM_DEEP
#define RIM_DEEP 3.0
#endif
// A lamp's line is whole where its falloff (its texture's alpha, 1 at its
// heart, 0 at its edge) is over RIM_NEAR and gone under RIM_FAR; none at its
// heart, light from all round (a lamp's own glass).
const float RIM_FAR = 0.03;
const float RIM_NEAR = 0.28;
const float RIM_HEART = 0.85;
#ifdef FIGURE
// What the other lamps have made of a figure stays under this one's line.
const float RIM_KEEPS = 1.0;
#else
const float RIM_KEEPS = 0.0;
#endif
// How deep a flame's colour is in its line, and where it turns away.
const float RIM_GOLD = 1.0;
const float RIM_EMBER = 1.8;
// The moon's two tones and the sun's, at noon and low, as the screen shows
// them, and how much of each an edge takes. The sky's light comes a little
// from over the thing as well (RIM_OVER).
const float RIM_OVER = 0.4;
const vec3 RIM_MOON = vec3(0.62, 0.8, 1.0);
const vec3 RIM_MOON_DEEP = vec3(0.26, 0.4, 0.84);
const vec3 RIM_GLOW_DEEP = vec3(0.3, 0.52, 0.72);
const vec3 RIM_NOON = vec3(1.0, 0.97, 0.84);
const vec3 RIM_NOON_DEEP = vec3(0.6, 0.55, 0.52);
const vec3 RIM_LOW = vec3(1.0, 0.65, 0.2);
const vec3 RIM_LOW_DEEP = vec3(0.84, 0.38, 0.12);
// The sky red over the burning village.
const vec3 RIM_ASH = vec3(1.0, 0.5, 0.2);
const vec3 RIM_ASH_DEEP = vec3(0.66, 0.22, 0.1);
#ifndef RIM_MOON_SHARE
#define RIM_MOON_SHARE 0.6
#endif
#ifndef RIM_SUN_SHARE
#define RIM_SUN_SHARE 0.9
#endif
// How much of the line is the thing's own colour under the light, the rest
// the light's; and how bright the light makes it. At noon all of it: the sun
// thins an outline to the thing's own tone. Low, it gilds it.
#ifdef FIGURE
// (A figure's: how much of the light itself its edge wears, how far it lifts.)
const vec2 RIM_OWN = vec2(1.0, 1.7);
const vec2 RIM_OWN_NOON = vec2(0.0, 0.3);
const vec2 RIM_OWN_MOON = vec2(0.4, 0.9);
#else
const vec2 RIM_OWN = vec2(0.2, 1.7);
const vec2 RIM_OWN_NOON = vec2(1.0, 1.0);
const vec2 RIM_OWN_MOON = RIM_OWN;
#endif
// How far the moon takes the colour out of what it lights on a figure.
#ifdef FIGURE
const float RIM_SILVERS = 0.3;
#else
const float RIM_SILVERS = 0.0;
#endif
#ifdef FIGURE
// A figure's ink under a light: how much of it gives way to the cloth it
// bounds, how bright that is in the light's deep tone, and how much of that
// tone lies on it. Within: how far the light lifts the cloth, and how much of
// the light itself lies there.
const float WRAP_CLOTH = 0.6;
const float WRAP_INK = 1.0;
const float WRAP_TINTS = 0.05;
const float WRAP_LIFTS = 0.5;
const float WRAP_LAYS = 0.52;
#endif
// A figure's side away from a low sun or the moon; and how much of the noon
// sun's light lies just inside an edge that faces it.
const vec3 RIM_SHADE = vec3(0.74, 0.72, 0.86);
const float RIM_NOON_IN = 0.35;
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
// Whether it is air `off` texels away, as the screen shows it.
#define RIM_OPEN(off) (texelFetch(TEXTURE, ivec2(clamp(rim_at + rim_turned * (off), rim_piece.xy, rim_piece.zw)), 0).a < 0.5)

// The way out and how deep, from the air one, two and three texels off (the
// corners of the first two are the same texels).
vec3 rim_bend(vec4 near, vec4 corners, vec4 next, vec4 far, vec4 far_corners, vec4 region) {
	vec4 s = near + next + far;
	vec4 d = 2.0 * corners + far_corners;
	vec2 way = vec2(s.y - s.x, s.w - s.z) + vec2(d.y + d.w - d.x - d.z, d.z + d.w - d.x - d.y) * 0.707;
	float bends = length(way);
	float deep = dot(near, vec4(1.0)) > 0.0 ? 1.0 : (dot(corners + next, vec4(1.0)) > 0.0 ? 2.0 : 3.0);
	return vec3(bends < 0.5 ? vec2(0.0) : way / bends * sign(region.zw), deep);
}

// Where light() reads this piece's air.
#define RIM_PLACE(keep) rim_at = floor(UV / TEXTURE_PIXEL_SIZE); rim_piece = rim_bounds(rim_at, TEXTURE_PIXEL_SIZE, PIECE_RECT, keep); rim_turned = (keep) == 0 ? sign(PIECE_RECT.zw) : vec2(1.0)

vec4 rim_bounds(vec2 texel, vec2 px, vec4 region, int keep) {
	vec2 lo = keep == 0 ? round(region.xy / px) : floor(texel / RELIEF_PITCH) * RELIEF_PITCH + 1.0;
	return vec4(lo, lo + (keep == 0 ? round(abs(region.zw) / px) - 1.0 : vec2(15.0)));
}

// In fragment(): `rim_out` for this texel; inside, four sides and corners
// three off say so and no more is read.
#define RIM_FIND(keep) rim_out = vec3(0.0); rim_body = vec3(0.0); RIM_PLACE(keep); if (light_rim + sun_rim > 0.0 && RELIEF_TAP(0.0, 0.0, keep).a >= 0.5) { vec4 rim_far = RIM_SIDES(3.0, keep); vec4 rim_corners = RIM_CORNERS(2.0, keep); if (dot(rim_far + rim_corners, vec4(1.0)) > 0.0) { rim_out = rim_bend(RIM_SIDES(1.0, keep), RIM_CORNERS(1.0, keep), RIM_SIDES(2.0, keep), rim_far, rim_corners, PIECE_RECT); vec2 rim_in = -round(RIM_IN * rim_out.xy * sign(PIECE_RECT.zw)); rim_body = to_display(RELIEF_TAP(rim_in.x, rim_in.y, keep).rgb); } }

// From texel to texel towards a light.
vec2 rim_step(vec2 way) {
	return way / max(max(abs(way.x), abs(way.y)), 0.001);
}

#ifdef FIGURE
// On a figure a light lies on the form and draws no line round it (Tom found
// that line ugly). Its ink stays ink, warmed or silvered (1 where the light
// strikes it, half a texel further in); the light itself is just within,
// whole there and sinking over the texels behind (WRAPS), less and less as the
// form turns away, and a third of it where a part of the figure stands a
// texel further off (an arm over the side it hangs by).
const float WRAPS[5] = { 0.9, 0.9, 0.5, 0.22, 0.08 };
const float WRAP_HID = 0.35;
const float WRAP_TURNS = 0.9;
#define WRAP_AIR(way, far) RIM_OPEN(round(rim_step(way) * far))
#define RIM_TAKES(way) (rim_piece.z <= 0.0 ? 0.0 : rim_wraps(WRAP_AIR(way, 1.0), WRAP_AIR(way, 2.0), WRAP_AIR(way, 3.0), WRAP_AIR(way, 4.0), WRAP_AIR(way, 5.0), WRAP_AIR(way, 6.0)) * smoothstep(0.0, WRAP_TURNS, rim_faces(way)))

float rim_wraps(bool a, bool b, bool c, bool d, bool e, bool f) {
	if (rim_out.z == 1.0) {
		return a ? (b ? 1.0 : WRAP_HID) : (b ? 0.5 : 0.0);
	}
	return a ? WRAPS[0] * (b ? 1.0 : WRAP_HID) : (b ? WRAPS[1] * (c ? 1.0 : WRAP_HID) : (c ? WRAPS[2] * (d ? 1.0 : WRAP_HID) : (d ? WRAPS[3] * (e ? 1.0 : WRAP_HID) : (e && f ? WRAPS[4] : 0.0))));
}
#else
// How much of a light lying `way` this texel takes: 1 where its edge faces it,
// 0.5 where it turns away, 0 past that, inside, or where a part of the thing
// itself (an arm, a satchel) stands between them. A thing too thin to face
// anywhere takes it on its first texel that side.
#define RIM_TAKES(way) (rim_out.z < 0.5 ? 0.0 : (rim_faces(way) > RIM_TURN && RIM_OPEN(round(rim_step(way) * rim_past())) && RIM_OPEN(round(rim_step(way) * (rim_past() + 2.0))) ? (rim_faces(way) > RIM_FACES ? 1.0 : 0.5) : 0.0))
#endif

float rim_faces(vec2 way) {
	return dot(rim_out.xy, rim_out.xy) < 0.25 ? 1.0 : dot(rim_out.xy, way);
}

// How many texels off the air it is lit from lies.
float rim_past() {
	return rim_out.z + (dot(rim_out.xy, rim_out.xy) < 0.25 ? 0.0 : 1.0);
}

// How much of the texel a rim is, by how deep it lies.
float rim_share(float takes, float share) {
#ifdef FIGURE
	return share * (rim_out.z == 1.0 ? takes : sqrt(takes));
#endif
	if (rim_out.z < 1.5) {
		return (0.6 + 0.4 * takes) * share;
	}
	return share * (rim_out.z < 2.5 ? (takes > 0.75 ? 0.75 : 0.3) : (takes > 0.75 && RIM_DEEP > 2.5 ? 0.4 : 0.0));
}

// As bright as the screen goes, in its own hue: cut off channel by channel, a
// white feather in a golden light went lemon.
vec3 rim_hue(vec3 c) {
	return c / max(max(c.r, max(c.g, c.b)), 1.0);
}

// The texel shown as `c`, `own` its colour by day, with a rim on it: on the
// outline the light itself, `bright` where it is faced and `deep` where it
// turns away; inside, the thing's own colour under that light, less and less.
vec3 rim_paint(vec3 c, vec3 own, vec3 bright, vec3 deep, float takes, float share, vec2 body) {
#ifdef FIGURE
	if (rim_out.z == 1.0) {
		return mix(c, rim_hue(mix(own, rim_body, WRAP_CLOTH) * deep * WRAP_INK + deep * WRAP_TINTS), rim_share(takes, share));
	}
	// The light deeper as it sinks in.
	vec3 hue = mix(deep, bright, takes);
	return mix(c, rim_hue(own * hue * (1.0 + WRAP_LIFTS * body.y * takes) + hue * WRAP_LAYS * body.x * takes * takes), rim_share(takes, share));
#endif
	vec3 line = rim_hue(own * bright * 1.6 + bright * 0.14);
	if (rim_out.z < 1.5) {
		line = takes > 0.75 ? bright : deep;
		line = mix(line, rim_hue(rim_body * line * body.y), body.x);
	}
	return mix(c, line, rim_share(takes, share));
}

// Where the sky's light comes from: against the shadows it throws, and a
// little from over the thing.
vec2 rim_sky_way() {
	return normalize(vec2(0.0, -RIM_OVER) - normalize(sun.xy + vec2(0.0001, 0.0)));
}

// What the sky makes of the texel `c`, less what it was: `takes` that much of
// the sun's line by day, of the moon's by night, of the burning village's sky
// on its own (it breathes with the fires), and `away` that much out of a low
// sun or the moon, on its far side; as the night's own tone will show it
// (`world_tone`, over all the canvas).
vec3 rim_by_sky(vec3 c, vec3 by_day, float takes, float away) {
	float moon = RIM_MOON_SHARE * light_rim * smoothstep(0.0, 0.7, sun.w);
	float day = RIM_SUN_SHARE * sun_rim;
	float low = smoothstep(0.6, 1.2, length(sun.xy));
	if (takes <= 0.0) {
		return away <= 0.0 ? vec3(0.0) : to_canvas(to_display(c) * mix(vec3(1.0), RIM_SHADE, away * max(day * low, moon))) - c;
	}
	vec3 tone = max(to_canvas(world_tone.rgb), vec3(0.05));
	vec3 own = to_display(by_day);
	vec3 shown = to_display(c * tone);
	shown = rim_paint(shown, own, mix(RIM_NOON, RIM_LOW, low), mix(RIM_NOON_DEEP, RIM_LOW_DEEP, low), takes, day * (rim_out.z < 1.5 ? 1.0 : max(low, RIM_NOON_IN)), mix(RIM_OWN_NOON, RIM_OWN, low));
	vec3 silver = mix(own, vec3(dot(own, vec3(0.3, 0.59, 0.11))), RIM_SILVERS);
	shown = rim_paint(shown, silver, mix(RIM_MOON, sky_glow.rgb, sky_glow.a), mix(RIM_MOON_DEEP, sky_glow.rgb * RIM_GLOW_DEEP, sky_glow.a), takes, moon, RIM_OWN_MOON);
	shown = rim_paint(shown, own, RIM_ASH, RIM_ASH_DEEP, takes, RIM_MOON_SHARE * ash_rim * (0.8 + 0.2 * sin(world_time * 1.7)), RIM_OWN);
	return to_canvas(shown) / tone - c;
}

// In fragment(), once RIM_FIND is done and COLOR is final.
#ifdef FIGURE
// Its colours by day, not as the night lifts them (`lifted`, its shader's):
// the moon turned brown hair fair.
#define RIM_DAY (COLOR.rgb - lifted)
#define RIM_SILVERED 1.0
#define RIM_HERE (rim_piece.z > 0.0 && rim_out.z >= 0.0)
// How far on a figure's side away from `way` this texel is (none on one no
// light rims: RIM_PLACE never ran).
#define RIM_AWAY(way) (rim_piece.z <= 0.0 ? 0.0 : (RIM_OPEN(round(rim_step(way) * -2.0)) ? 1.0 : (RIM_OPEN(round(rim_step(way) * -4.0)) ? 0.5 : 0.0)))
#else
#define RIM_DAY COLOR.rgb
#define RIM_SILVERED (rim_out.z < 1.5 ? 1.0 : 0.0)
#define RIM_HERE (rim_out.z > 0.0)
#define RIM_AWAY(way) 0.0
#endif
#define RIM_SKY float skies = light_rim * sun.w + sun_rim + ash_rim > 0.0 ? RIM_TAKES(rim_sky_way()) : 0.0; rim_moonlit = RIM_SILVERED * skies * clamp(sun.w, 0.0, 1.0); rim_sky = rim_by_sky(COLOR.rgb, RIM_DAY, skies, skies > 0.0 ? 0.0 : RIM_AWAY(rim_sky_way())); COLOR.rgb += rim_sky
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
const vec2 LAMP_ON_SNOW = vec2(0.8, 2.4);
const vec2 LAMP_SNOW = vec2(0.6, 0.8);
// (Its hollows are snow too, bluer than any stone: past how blue, and how far
// that makes up for the white they lack.)
const vec2 LAMP_SNOW_BLUE = vec2(0.12, 2.2);
// Snow throws a light far back: its pool sinks slower there, or its outer
// tones lay on the blue like bare earth.
const float LAMP_SNOW_THROWS = 0.6;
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
#ifdef FIGURE
// And it is lit from one side, one way for the whole of it, from its feet to
// the lamp's (`rim_from`: this pixel from its feet, in art pixels; the view's
// scale): with the lamp behind it (up the screen) its front keeps
// FIGURE_BEHIND of the light, and what turns away from the lamp, two texels
// and four in from its far side, FIGURE_AWAY.
varying vec2 rim_from;
varying flat float rim_zoom;
const float FIGURE_BEHIND = 0.5;
const vec2 FIGURE_AWAY = vec2(0.4, 0.7);
#endif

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
	// The way to the lamp, as the screen shows it.
	vec2 way = to_light.xy / max(length(to_light.xy), 0.0001);
	float form = 1.0;
#ifdef RELIEF_RIM
	// None at a lamp's own glass: light from all round draws no line.
	float beside = 1.0 - smoothstep(RIM_HEART - 0.1, RIM_HEART, LIGHT_COLOR.a);
#endif
#ifdef FIGURE
	beside = 1.0;
	if (!LIGHT_IS_DIRECTIONAL && rim_piece.z > 0.0) {
		vec2 off = (LIGHT_POSITION.xy - LIGHT_VERTEX.xy) / rim_zoom + rim_from;
		way = off / max(length(off), 0.0001);
		vec2 away = -rim_step(way);
		form = mix(FIGURE_BEHIND, 1.0, smoothstep(-0.8, 0.2, way.y));
		form *= RIM_OPEN(round(away * 2.0)) ? FIGURE_AWAY.x : (RIM_OPEN(round(away * 4.0)) ? FIGURE_AWAY.y : 1.0);
		// Its own lantern, at its feet, lights it from all round.
		beside = smoothstep(4.0, 10.0, length(off));
		form = mix(1.0, form, beside);
	}
#endif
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
			float blue = own_land.r > 0.45 ? max(own_land.b - own_land.r - LAMP_SNOW_BLUE.x, 0.0) * LAMP_SNOW_BLUE.y : 0.0;
			float snow = smoothstep(LAMP_SNOW.x, LAMP_SNOW.y, min(own_land.r + blue, own_land.b));
			lit = mix(lit, own_land * pow(glass, vec3(mix(LAMP_ON_SNOW.y, LAMP_ON_SNOW.x, share))), snow);
			lit *= min(1.0, mix(LAMP_MOST, LAMP_SNOW_MOST, snow) / max(max(lit.r, max(lit.g, lit.b)), 0.01));
			share = mix(share, pow(share, LAMP_SNOW_THROWS), snow);
			if (flat_here > 1.5) {
				// On open water its pool is faint, and the lamp itself lies on it.
				float heat = reach > 0.0 ? lamp_stroke(floor((LIGHT_VERTEX.xy - LIGHT_POSITION.xy) / view_of.xy), reach, floor(pool_at), flat_here - 2.0) : -1.0;
				share *= WATER_POOL;
				if (heat >= 0.0) {
					// A flame's own inks, gold to ember; another light's own hue, a green one's too.
					lit = glass.r > glass.b * 1.25 && glass.r >= glass.g && glass.g > 0.45 ? INK_FLAME[int(heat * 3.99)] : pow(glass, vec3(mix(2.4, 0.8, heat))) * mix(0.6, 1.05, heat);
					share = burn;
				}
			}
			vec3 shown = to_canvas(mix(night_land, lit, share));
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
			// In linear light a small share can't take enough of the night's blue
			// away: a fire's edge lay plum on the snow, salmon on a road.
			vec3 less = 1.0 - shown / max(by_night, vec3(0.0001));
			share = share > 0.0 ? max(share, max(less.r, max(less.g, less.b))) : 0.0;
#endif
			LIGHT = share > 0.0 ? vec4((shown - by_night) / share, share) : vec4(0.0);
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
			LIGHT.a *= form;
		}
#else
		if (!flat_ground && !own_light && world_tone.w > 0.0) {
			LIGHT.rgb = mix(LIGHT.rgb, (art * to_canvas(flame) * shade - by_night) * burn, world_tone.w);
			LIGHT.a *= 2.0 - LIGHT.a;
		}
#endif
	}
#ifdef RELIEF_RIM
	if (light_rim > 0.0 && !LIGHT_IS_DIRECTIONAL && RIM_HERE) {
		// Its line, down the side that faces it. A light lower on the screen
		// stands in front, between us and what it lights: it lights the face,
		// and little of the edge (a lamp's own lanterns took a ruled line along
		// their feet from their pool below them).
		float behind = 1.0 - 0.85 * smoothstep(0.55, 1.0, way.y);
		way = vec2(way.x, min(way.y, 0.15));
		way /= max(length(way), 0.0001);
		float takes = RIM_TAKES(way);
		float share = light_rim * behind * beside * smoothstep(RIM_FAR, RIM_NEAR, LIGHT_COLOR.a) * min(LIGHT_ENERGY * LAMP_STRENGTH, 1.0);
		// The moon's side by a lamp keeps its silver: a figure there is drawn
		// in two lights.
		LIGHT.rgb *= 1.0 - RIM_SILVER * rim_moonlit;
		if (takes > 0.0 && share > 0.0) {
			// Its own colour, whatever lies under it: what it takes the texel
			// to, over what the night and its pool have made of it.
			vec3 glass = to_display(LIGHT_COLOR.rgb);
			glass /= max(max(glass.r, glass.g), max(glass.b, 0.01));
			if (glass.r > glass.b * 1.25 && rim_out.z > 1.5) {
				// A flame's comes and goes on the thing as it burns.
				share *= 0.8 + 0.2 * sin(world_time * 8.3) + 0.1 * sin(world_time * 21.7);
			}
			vec3 lit = by_night + LIGHT.rgb * LIGHT.a;
			float kept = RIM_KEEPS * (1.0 - LIGHT.a) * (1.0 - rim_share(takes, share));
			LIGHT = vec4(to_canvas(rim_paint(to_display(lit), to_display(art), pow(glass, vec3(RIM_GOLD)), pow(glass, vec3(RIM_EMBER)) * 0.92, takes, share, RIM_OWN)) - by_night, 1.0);
			LIGHT = vec4(LIGHT.rgb / max(1.0 - kept, 0.001), 1.0 - kept);
		}
	}
	// The lightning (PIX-545): its sky lights every edge that looks up, as
	// bright as the flash is now.
	if (LIGHT_IS_DIRECTIONAL && rim_flash > 0.0 && rim_out.z == 1.0) {
		LIGHT.rgb += LIGHT_COLOR.rgb * RIM_FLASH * rim_flash * RIM_TAKES(vec2(0.0, -1.0)) * COLOR.a;
	}
#endif
	LAMP_SHOWS(by_night);
}
