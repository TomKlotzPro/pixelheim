shader_type canvas_item;
// Light relief on a plain piece (PIX-528, PIX-529, Relief.material()): a
// prop, a lamp post, a crate, a stall, a room's furniture domed from its
// outline; a tile layer (a square's great flags, stone walls, the rampart)
// carved from its stones' joints, where its sheet has stone
// there (relief.gdshaderinc). Its colour is the texel's, untouched. In the
// dark a domed piece takes the lights' rim on its side facing them (PIX-531,
// RELIEF_RIM), relief on or off; a carved or plain one never does, nor a
// lamp's post (Relief.lamp_post()). By night a paving takes the moon's blue
// and a lamp's pool as the land beside it does (light_pool.gdshaderinc).

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/light_pool.gdshaderinc"
#include "res://shaders/season.gdshaderinc"
// How far right in the sheet its season lies.
varying flat float season_at;
#define PIECE_RECT (REGION_RECT + vec4(season_at * TEXTURE_PIXEL_SIZE.x, 0.0, 0.0, 0.0))
#define RELIEF_RIM
#include "res://shaders/relief.gdshaderinc"

// Relief.PLAIN, CARVED or DOMED, and whether it draws a tile layer.
uniform int relief_form = 1;
uniform bool relief_tiles = false;
// Whether the lights rim it when domed (PIX-531).
uniform bool relief_rimmed = true;

void vertex() {
	POOL_VERTEX;
	season_at = season_px(MODEL_MATRIX[3].xy, TEXTURE_PIXEL_SIZE);
	UV.x += season_at * TEXTURE_PIXEL_SIZE.x;
}

void fragment() {
	flat_here = 0.0;
	if (relief_tiles && relief_form != RELIEF_DOMED && world_tone.w > 0.0) {
		vec3 own = to_display(COLOR.rgb);
		vec3 night = moonlit_land(own, MOONLIT_DIRT * world_tone.w);
		COLOR.rgb = to_canvas(night);
		POOL_FRAGMENT(own, night * world_tone.rgb);
	}
	if (relief > 0.0) {
		NORMAL_MAP = RELIEF_SHAPE(relief_form, relief_tiles);
	} else {
		NORMAL_MAP = RELIEF_FLAT;
	}
	rim_out = vec3(0.0);
	rim_body = vec3(0.0);
	rim_piece = vec4(0.0);
	if (relief_form == RELIEF_DOMED && relief_rimmed) {
		RIM_FIND(relief_tiles ? 1 : 0);
	}
	if (flat_here > 0.5) {
		rim_sky = vec3(0.0);
	} else {
		MOONLIT_SKY;
	}
}
