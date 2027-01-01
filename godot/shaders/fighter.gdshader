shader_type canvas_item;
// A fighter's sprite (PIX-226): a hit flashes it white, its ink kept; about
// to strike, its outline heats; a death dissolves it pixel by pixel, the
// pixels about to go glowing like embers. All by the sprite's own texels, so
// the art stays crisp. The fighter sets `flash`, `heat` and `dissolve` (0..1)
// on its own copy of the material; the villagers share one, never
// flashed (Npc). On the desktop app's linear canvas (PIX-227) the flash fades
// as it does in the browser; `ember`, a colour, reaches it already linear.
// In the dark the lights rim its edge on the side facing them (PIX-531,
// relief.gdshaderinc's RELIEF_RIM); its normal stays flat, so the Light
// relief never shapes a face.

#include "res://shaders/linear.gdshaderinc"
#define RELIEF_RIM
#define FIGURE
#define LAMPS_MIX true
// The moon's edge is brighter on a figure than on what stands still, and a
// pixel less deep.
#define RIM_MOON_SHARE 0.65
#define RIM_DEEP 2.0
#include "res://shaders/relief.gdshaderinc"
// One drawn big enough to hide the hero shows them through it. `stands`: how
// far over its feet its sprite's middle is, in pixels; 0: it hides nobody.
// `seen_as`: its own number on the picture of who stands behind things.
uniform float stands = 0.0;
uniform float seen_as = -1.0;
#define SEEN_OWN seen_as
#include "res://shaders/see_through.gdshaderinc"

// Whether the lights rim it and the night lifts it: not a floor tile wearing
// it (StairRise), nor a hero on a screen no night reaches (RankupScreen).
uniform bool relief_rimmed = true;
// How far under its picture's middle a figure's feet are, near enough.
const float FEET = 14.0;
uniform float flash : hint_range(0.0, 1.0) = 0.0;
// Struck, a figure goes white and its ink stays: what is darker than INK
// keeps its colour, what is lighter pales the more the lighter it is, so it
// is a drawing still and no blot. A great foe (`stands`) is half the screen,
// and pales less.
const float INK = 0.215;
const float LIT = 0.75;
const float FLASHED = 0.95;
const float GREAT_FLASHED = 0.5;
// About to strike, a figure heats (Juice.heat): its outline goes from ink
// through ember to gold as the blow comes, its own fire at any hour, and
// lights what lies just inside it. A tint over it all hid the drawing.
uniform float heat : hint_range(0.0, 1.0) = 0.0;
const vec3 HEAT_DULL = vec3(0.66, 0.16, 0.14);
const vec3 HEAT_EMBER = vec3(0.98, 0.42, 0.14);
const vec3 HEAT_GOLD = vec3(1.0, 0.76, 0.28);
const vec3 HEAT_ON = vec3(1.35, 0.92, 0.72);
// Its outline in a colour of its own instead (Juice.sheens), as strong as its
// alpha: behind a raised guard, mending, about to fade. Over a guard's steel a
// `glint` runs from one corner to the other, again and again.
uniform vec4 sheen = vec4(0.0);
uniform float glint : hint_range(0.0, 1.0) = 0.0;
const float GLINTS = 0.8;
uniform float dissolve : hint_range(0.0, 1.0) = 0.0;
uniform vec3 ember : source_color = vec3(1.0, 0.55, 0.2);
// How wide the glowing rim of the dissolve is.
const float RIM = 0.14;
// Wading (PIX-548, Wading): drawn `wade` pixels of its art lower, its rows
// under the waterline gone and the row at it the water's lip, drawn on the
// row under where its soles stood: `wade_foot`, that row in the sprite's
// own pixels from its middle.
uniform float wade = 0.0;
uniform float wade_foot = 0.0;
uniform vec3 wade_lip : source_color = vec3(0.66, 0.7, 0.5);
// The week's legend's outline (PIX-678): the texels touching its figure
// (four taps on its frame) in this colour, its lair's gold on the map; none
// while its alpha is 0. Its quad then reaches a texel past its frame each
// way (a yeti's head, a crab's claws fill their frames), shown as air. Kept
// through a flash and a tell, gone with the dissolve. Its own colour at any
// hour: the world's tone (`world_tone`, the LightRig's CanvasModulate)
// undone and no light added (rim_sky), as the words over its head stay
// unshaded. A foe's sprite is centred and never flipped (its sheets are
// mirrored instead), so a corner grows away from the middle.
uniform vec4 outline : source_color = vec4(0.0);
varying float sprite_y;
varying float shown_alpha;
varying vec2 canvas_pos;
varying float foot;
// A texel's alpha on its frame, none past it; TEXTURE read inline, in
// fragment() (relief.gdshaderinc's rule).
#define FRAME_A(at) (all(equal(at, clamp(at, lo, hi))) ? texelFetch(TEXTURE, ivec2(at), 0).a : 0.0)

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void vertex() {
	if (outline.a > 0.0) {
		UV += sign(VERTEX) * TEXTURE_PIXEL_SIZE;
		VERTEX += sign(VERTEX);
	}
	sprite_y = VERTEX.y;
	VERTEX.y += wade;
	// The modulate's alpha: an outline texel has no texel's alpha to carry it.
	shown_alpha = COLOR.a;
	canvas_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	foot = MODEL_MATRIX[3].y + stands;
	rim_from = canvas_pos - vec2(MODEL_MATRIX[3].x, MODEL_MATRIX[3].y + max(stands, FEET));
	rim_zoom = CANVAS_MATRIX[0].x;
}

void fragment() {
	vec4 c = COLOR;  // already the texel times the modulate
	vec3 lifted = vec3(0.0);
	if (relief_rimmed && world_tone.w > 0.0) {
		// No lamp brightens this again (rim_sky): it lights the figure as it
		// would by day. What changes the colours below changes this share of
		// them too, or a lamp would light a guard's red robe green.
		lifted = to_canvas(night_lifts(to_display(c.rgb))) - c.rgb;
		c.rgb += lifted;
	}
	// Unflashed, untouched: on the linear canvas the round trip isn't exact.
	if (flash > 0.0) {
		vec3 shown = to_display(c.rgb);
		float light = max(shown.r, max(shown.g, shown.b));
		float white = flash * (stands > 0.0 ? GREAT_FLASHED : FLASHED) * smoothstep(INK, LIT, light);
		c.rgb = to_canvas(mix(shown, vec3(1.0), white));
		lifted *= 1.0 - white;
	}
	// Its own light: neither the night nor a lamp changes it.
	bool outlined = false;
	bool past = false;
	float lit = max(heat, sheen.a);
	if (lit > 0.0 && c.a > 0.5) {
		bool hot = heat > 0.0;
		vec3 fire = hot ? mix(mix(HEAT_DULL, HEAT_EMBER, smoothstep(0.0, 0.5, heat)), HEAT_GOLD, smoothstep(0.55, 1.0, heat)) : sheen.rgb;
		vec3 was = c.rgb;
		vec3 shown = to_display(was);
		if (glint > 0.0 && !hot) {
			// A broad line and a thin one behind it, in the drawing's pixels.
			vec2 frame = abs(REGION_RECT.zw) / TEXTURE_PIXEL_SIZE;
			vec2 across = floor((UV - REGION_RECT.xy) / TEXTURE_PIXEL_SIZE);
			float passed = fract(TIME * GLINTS) * 2.6 * (frame.x + frame.y * 0.5) - across.x - floor(across.y * 0.5);
			shown = mix(shown, mix(fire, vec3(1.0), 0.4), glint * sheen.a * (abs(passed) < 2.0 ? 0.5 : abs(passed - 5.0) < 1.0 ? 0.3 : 0.0));
			c.rgb = to_canvas(shown);
		}
		if (dot(RIM_SIDES(1.0, 0), vec4(1.0)) > 0.0) {
			outlined = true;
			vec3 tone = max(to_canvas(world_tone.rgb), vec3(0.05));
			c.rgb = to_canvas(mix(to_display(c.rgb * tone), fire, smoothstep(0.0, 0.3, lit))) / tone;
		} else {
			float near = dot(RIM_CORNERS(1.0, 0) + RIM_SIDES(2.0, 0), vec4(1.0)) > 0.0 ? 0.55 : 0.2;
			c.rgb = to_canvas(mix(shown, min(shown * (hot ? HEAT_ON : vec3(1.1)) + fire * 0.12, vec3(1.0)), lit * near));
			lifted *= c.rgb / max(was, vec3(0.001));
		}
	}
	if (outline.a > 0.0) {
		vec2 texel = floor(UV / TEXTURE_PIXEL_SIZE);
		vec2 lo = round(REGION_RECT.xy / TEXTURE_PIXEL_SIZE);
		vec2 hi = lo + round(abs(REGION_RECT.zw) / TEXTURE_PIXEL_SIZE) - 1.0;
		past = any(notEqual(texel, clamp(texel, lo, hi)));
		if (past) {
			c = vec4(0.0);
		}
		bool round_it = false;
		if (dissolve == 0.0 && FRAME_A(texel) < 0.5) {
			round_it = max(max(FRAME_A(texel + vec2(-1.0, 0.0)), FRAME_A(texel + vec2(1.0, 0.0))), max(FRAME_A(texel + vec2(0.0, -1.0)), FRAME_A(texel + vec2(0.0, 1.0)))) >= 0.5;
		}
		if (round_it) {
			outlined = true;
			c = vec4(outline.rgb / max(to_canvas(world_tone.rgb), vec3(0.05)), outline.a * shown_alpha);
		}
	}
	if (dissolve > 0.0) {
		float h = hash(floor(UV / TEXTURE_PIXEL_SIZE));
		if (h < dissolve) {
			c.a = 0.0;
		} else if (h < dissolve + RIM) {
			c.rgb = ember;
		}
	}
	if (wade > 0.0) {
		float under = floor(sprite_y) - (wade_foot - wade);
		if (under >= 1.0) {
			c.a = 0.0;
		} else if (under >= 0.0 && c.a > 0.5) {
			c.rgb = wade_lip;
		}
	}
	COLOR = c;
	NORMAL_MAP = RELIEF_FLAT;
	rim_out = vec3(0.0);
	rim_body = vec3(0.0);
	rim_piece = vec4(0.0);
	if (relief_rimmed && !past) {
		RIM_FIND(0);
	}
	RIM_SKY;
	rim_sky += lifted;
	if (outlined) {
		rim_sky = COLOR.rgb;
		rim_out.z = -1.0;
	}
	if (stands > 0.0) {
		SEE_THROUGH_RIMMED;
	}
}
