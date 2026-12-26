shader_type canvas_item;
// A fighter's sprite (PIX-226): a hit flashes it pure white, a clean
// silhouette rather than a brightened tint; a death dissolves it pixel by
// pixel, the pixels about to go glowing like embers. Both by the sprite's own
// texels, so the art stays crisp. The fighter sets `flash` and `dissolve`
// (0..1) on its own copy of the material; the villagers share one, never
// flashed (Npc). On the desktop app's linear canvas (PIX-227) the flash fades
// as it does in the browser; `ember`, a colour, reaches it already linear.
// In the dark the lights rim its edge on the side facing them (PIX-531,
// relief.gdshaderinc's RELIEF_RIM); its normal stays flat, so the Light
// relief never shapes a face.

#include "res://shaders/linear.gdshaderinc"
#define RELIEF_RIM
// The moon's edge on a figure: brighter than on what stands still, and
// silver where the night turns that to blue.
#define RIM_MOON_GLOW vec3(2.5, 2.1, 1.3)
#define RIM_SUN_MOST 0.66
#include "res://shaders/relief.gdshaderinc"
#include "res://shaders/see_through.gdshaderinc"

// One drawn big enough to hide the hero (Rimefang: they vanished behind it,
// level with it or north) opens round them as a tree does, this share of its
// body gone there: enough to read them by, too little for a ghost. `stands`:
// how far over its feet its sprite's middle is, in pixels; 0: it never opens.
uniform float stands = 0.0;
const float OPENS = 0.7;
// Level with it the hero is under it too: it opens this many pixels early.
const float LEVEL = 4.0;

// Whether the lights rim it and the night lifts it: not a floor tile wearing
// it (StairRise), nor a hero on a screen no night reaches (RankupScreen).
uniform bool relief_rimmed = true;
uniform float flash : hint_range(0.0, 1.0) = 0.0;
// Texels darker than this keep their colour through a flash (PIX-497: the
// hero's outline, so they read under a bite's spark); 0 flashes all.
uniform float keep : hint_range(0.0, 1.0) = 0.0;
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
// How much lighter a figure stands than the land at night, under the open
// sky (`world_tone`'s w, LightRig), its own colours warmer than the blue
// ground: the hero and a wolf melted into it. White fur takes this much less
// of it than black (it stood out as it was, and burnt out by a fire), and no
// lamp brightens it again (rim_sky): it lights the figure as it would by day.
const vec3 NIGHT_LIFT = vec3(1.4, 1.05, 0.5);
const float LIFT_PALE = 0.7;
const float LIFT_MOST = 0.9;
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
	foot = MODEL_MATRIX[3].y + stands + LEVEL;
}

void fragment() {
	vec4 c = COLOR;  // already the texel times the modulate
	vec3 lifted = vec3(0.0);
	if (relief_rimmed && world_tone.w > 0.0) {
		vec3 shown = to_display(c.rgb);
		float dark = 1.0 - LIFT_PALE * smoothstep(0.6, 0.95, dot(shown, vec3(0.299, 0.587, 0.114)));
		// Never past its day's colours: at dusk, half lifted under a light
		// half gone, a fair head glowed.
		lifted = to_canvas(shown * min(1.0 + NIGHT_LIFT * dark * world_tone.w, max(LIFT_MOST / world_tone.rgb, vec3(1.0)))) - c.rgb;
		c.rgb += lifted;
	}
	// Unflashed, untouched: on the linear canvas the round trip isn't exact.
	if (flash > 0.0) {
		vec3 shown = to_display(c.rgb);
		c.rgb = to_canvas(mix(shown, vec3(1.0), flash * step(keep, max(shown.r, max(shown.g, shown.b)))));
	}
	bool outlined = false;
	bool past = false;
	if (outline.a > 0.0) {
		vec2 texel = floor(UV / TEXTURE_PIXEL_SIZE);
		vec2 lo = round(REGION_RECT.xy / TEXTURE_PIXEL_SIZE);
		vec2 hi = lo + round(abs(REGION_RECT.zw) / TEXTURE_PIXEL_SIZE) - 1.0;
		past = any(notEqual(texel, clamp(texel, lo, hi)));
		if (past) {
			c = vec4(0.0);
		}
		if (dissolve == 0.0 && FRAME_A(texel) < 0.5) {
			outlined = max(max(FRAME_A(texel + vec2(-1.0, 0.0)), FRAME_A(texel + vec2(1.0, 0.0))), max(FRAME_A(texel + vec2(0.0, -1.0)), FRAME_A(texel + vec2(0.0, 1.0)))) >= 0.5;
		}
		if (outlined) {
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
	if (stands > 0.0) {
		c.a *= 1.0 - OPENS * see_through_round(canvas_pos, foot, hero_at);
	}
	COLOR = c;
	NORMAL_MAP = RELIEF_FLAT;
	rim_open = relief_rimmed && !past ? RIM_OPEN(0) : vec4(0.0);
	RIM_SKY;
	rim_sky += lifted;
	if (outlined) {
		rim_sky = COLOR.rgb;
	}
}
