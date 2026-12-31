shader_type canvas_item;
// The ground round a room (RoomYard), its roof and its walls cut away: the open
// country's own, laid from the same sheets (meadow.gdshaderinc), the way to
// its door trodden and paved as its streets are, and the light from its door
// on it as a window's lies on them (light_pool.gdshaderinc).
// room_dusk.gdshader lies over it.

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"
#define SPILL_DOOR
#include "res://shaders/light_pool.gdshaderinc"
#include "res://shaders/relief.gdshaderinc"

const float CELL = 16.0;
const float BAYER[16] = float[16](
	0.0, 8.0, 2.0, 10.0,
	12.0, 4.0, 14.0, 6.0,
	3.0, 11.0, 1.0, 9.0,
	15.0, 7.0, 13.0, 5.0
);
// Its plans on one sheet (GroundPlans), a cell of the yard a texel or more:
// how the grass stands and where it is worn, and which paving lies where. No
// marsh nor floor painted whole lies in a yard.
uniform sampler2D plans : filter_linear, repeat_disable;
uniform vec4 meadow_plan;
uniform vec4 paved_plan;
const vec4 floor_plan = vec4(0.0);
const bool mire_patches = false;
const bool canopy = false;
// Its snow's crests throw noon's short shade, whatever the hour.
const vec4 sun = vec4(0.0);
const float FEN_POOL = 1.0;

float fen_depth(vec2 at) {
	return 0.0;
}

// The plan `at` at `uv` of its own size, as texture() would read it alone.
vec4 plan_read(vec4 at, vec2 uv) {
	return texture(plans, (at.xy + clamp(uv, vec2(0.0), vec2(1.0)) * at.zw) / vec2(textureSize(plans, 0)));
}

// The year over its grass (Seasons), as over the country's.
global uniform vec4 season;
uniform bool year_life = false;

// The yard's own corner, in the room's pixels.
uniform vec2 map_origin = vec2(0.0);

#include "res://shaders/open_ground.gdshaderinc"
#include "res://shaders/meadow.gdshaderinc"

// Which land it is (meadow.gdshaderinc's LAND_*; 0 the grass); under 0 the
// rock a room was cut in (`rock`, tools/hand/dungeon_deep.py's forge), whose
// joints are still hot.
uniform int land = 0;
uniform sampler2D rock : filter_nearest, repeat_enable, hint_default_black;
const vec3 COLD = vec3(0.17, 0.12, 0.23);

varying vec2 room_pos;

void vertex() {
	room_pos = VERTEX + map_origin;
	POOL_VERTEX;
}

void fragment() {
	vec2 px = floor(room_pos);
	vec3 broad = land_broad(px);
	vec4 fine = land_fine(px);
	vec3 ink;
	bool bare;
	float slow = 0.0;
	int year = SUMMER;
	int lies = land;
	if (year_life && season.y < 1.0) {
		slow = year_slow(px, fine);
		year = year_at(slow);
		lies = season.w > 0.0 && snow_deep(px, fine.b, slow) > 0.0 ? LAND_SNOW : land;
	}
	if (land < 0) {
		ink = texture(rock, (px + 0.5) / vec2(textureSize(rock, 0))).rgb;
		if (ink.r > ink.b * 1.6) {
			// Hot here and gone cold there, so no vein of it comes twice; and it
			// breathes, never all of it at once.
			float hot = smoothstep(0.4, 0.56, ground_noise(px / 41.0 + 5.0));
			ink = mix(COLD, ink * (1.7 + 0.4 * sin(world_time * 0.9 + ground_noise(px / 17.0) * 9.0)), hot);
		}
	} else if (!paved_ink(px, broad, fine, slow, ink)) {
		ink = land_at(px, ink.r < 0.0 ? LAND_SNOW : lies, broad, fine, 99.0, vec2(0.0), year, bare);
	}
	if (year == AUTUMN) {
		int fell = fallen_at(px);
		ink = fell > 7 ? land_ink(LAND_LEAVES, fell - 8) : (fell > 0 ? ink * LEAF_BY : ink);
	}
	COLOR.rgb *= to_canvas(ink);
	POOL_FRAGMENT(ink, to_display(COLOR.rgb * to_canvas(world_tone.rgb)));
	NORMAL_MAP = RELIEF_FLAT;
}
