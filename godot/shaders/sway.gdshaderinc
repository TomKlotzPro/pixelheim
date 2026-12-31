// Cloth and reeds in the wind (PIX-521: only crowns, grass, water, smoke and
// clouds read the world's wind; the Mirefen's reed beds, a washing line, a
// net on a wall, Greyhold's banners and a camp's tent never moved). A
// sprite's rows sheared by how far each stands from where it is held, in
// whole art pixels: a reed bed from its foot (the sprite's origin,
// MapLayer.see_through), cloth from where it hangs (`hung`: its top, or the
// top of the `part` of it that moves, the rest held still: a line's wash
// under its rope, a tent's door flap). Each piece on its own beat, leaning
// downwind in a gust (wind.gdshaderinc), cloth fluttering down its length.
// Still with Reduce motion (world_wind is then 0) and while the world's
// clock is. A hero behind a reed bed or a tent is seen through it
// (`see`, PIX-429).
// Cloth and reeds are plain in Light relief: lit flat, as every cloth.
// sway.gdshader draws it lit as the world is, sway_lit.gdshader what glows in
// it at night.

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/season.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/see_through.gdshaderinc"
#include "res://shaders/relief.gdshaderinc"

uniform bool hung = false;
uniform bool see = false;
// How far the far end moves at a lean of 1, in art pixels, and how many rows
// from where it is held it takes to get there (0: the moving part's height,
// each of two by its own: a tent's flap and its pennant).
uniform float reach = 2.0;
uniform float span = 16.0;
// The rows of cloth already hanging above this sprite (a banner's lower tile).
uniform float from_row = 0.0;
// The part of the sprite that moves, in its own pixels (x, y, width,
// height); all of it when its width is 0.
uniform vec4 part = vec4(0.0);
// A second part moving on its own beside the first, the same way (a rack's
// two nets, the post between them held: PIX-581); none when its width is 0.
uniform vec4 part_too = vec4(0.0);

// How much of the lean a cloth's flutter adds, and how fast it runs down it.
const float FLUTTER = 0.35;
const float FLUTTER_SPEED = 3.1;
const float FLUTTER_ROWS = 0.7;

varying vec4 tint;
varying float lean;
varying float beat;
varying vec2 canvas_pos;
varying float foot;
// How far right in the sheet its season lies (season.gdshaderinc).
varying flat float season_at;

bool inside(vec2 at, vec4 rect) {
	return all(greaterThanEqual(at, rect.xy)) && all(lessThan(at, rect.xy + rect.zw));
}

void vertex() {
	vec2 origin = MODEL_MATRIX[3].xy;
	// Where it is held: two tiles of one banner lean as one.
	vec2 held = origin - vec2(0.0, hung ? from_row : 0.0);
	beat = held.x * 0.37 + held.y * 0.11;
	lean = wind_lean(held, beat);
	tint = COLOR;
	canvas_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	foot = origin.y;
	season_at = season_px(origin, TEXTURE_PIXEL_SIZE);
}

void fragment() {
	// This texel in its piece (its region of the sheet, in whole texels).
	vec2 corner = round(REGION_RECT.xy / TEXTURE_PIXEL_SIZE);
	vec2 size = round(abs(REGION_RECT.zw) / TEXTURE_PIXEL_SIZE);
	vec2 at = floor(UV / TEXTURE_PIXEL_SIZE) - corner;
	corner.x += season_at;
	vec4 moving = part.z > 0.0 ? part : vec4(0.0, 0.0, size);
	if (part_too.z > 0.0 && inside(at, part_too)) {
		moving = part_too;
	}
	vec2 from = at;
	if (world_wind > 0.0 && inside(at, moving)) {
		float rows = hung ? at.y - moving.y + from_row : moving.y + moving.w - 1.0 - at.y;
		float flutter = hung ? FLUTTER * world_wind * sin(world_time * FLUTTER_SPEED + beat - rows * FLUTTER_ROWS) : 0.0;
		// A flipped piece is mirrored on the screen, never in its UV.
		from.x -= floor((lean + flutter) * reach * min(rows / (span > 0.0 ? span : moving.w), 1.5) + 0.5) * sign(REGION_RECT.z);
		// A part keeps to itself, its own edge drawn on; a whole piece is
		// clear past its sides.
		if (part.z > 0.0) {
			from.x = clamp(from.x, moving.x, moving.x + moving.z - 1.0);
		}
	}
	vec4 texel = from.x < 0.0 || from.x > size.x - 1.0 ? vec4(0.0) : texelFetch(TEXTURE, ivec2(corner + from), 0);
	COLOR = tint * texel;
#ifndef SWAY_SHINES
	if (see) {
		SEE_THROUGH;
	}
#endif
	NORMAL_MAP = RELIEF_FLAT;
}
