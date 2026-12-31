shader_type canvas_item;
render_mode unshaded;
// What lies over the ground round a room and the things standing on it
// (RoomYard): a blue dusk, so the room stays the bright, warm place of the
// picture, that goes to the dark by steps, their edges wandering, as a
// dungeon's rock does (dungeon.gdshader); the walls' own shade at their foot;
// and the rain or the snow falling out there.

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"
#define SPILL_DOOR
#include "res://shaders/light_pool.gdshaderinc"
#include "res://shaders/falling.gdshaderinc"

// The room's outer edge, in its own pixels: its corner and its end; and this
// picture's own corner.
uniform vec4 walls;
// How round its corners are, in pixels: a tower's.
uniform float bend = 0.0;
uniform vec2 corner;
// The dark it goes into; and the dusk over it by the walls, how thick, its
// colour (redder under a burning sky).
uniform vec3 dark;
uniform float dusk : hint_range(0.0, 1.0) = 0.5;
uniform vec3 shade = vec3(0.065, 0.095, 0.225);
// How hard it rains, a storm drives it, and snows; the hour's light on it.
uniform float rain = 0.0;
uniform float gale = 0.0;
uniform float snow = 0.0;
uniform vec3 light = vec3(1.0);
// The light its door throws out (RoomYard): the middle of its foot, how far it
// goes and how strong it burns, 0..1; the dusk gives way in it, by this much.
uniform vec3 door;
uniform float door_lit = 0.0;
const float DOOR_CLEARS = 0.85;
// How many of the night's fireflies are out, 0..1 (Motes.fireflies).
uniform float fireflies = 0.0;

const float CELL = 16.0;
const float SEEN_TO = 1.6;
const float GONE_BY = 7.6;
const float STEPS = 7.0;
// The shade the walls throw, the light from the upper left: how wide it lies,
// in pixels, all round and how much wider to their right and under them, and
// how much more dusk.
const float FOOT = 2.0;
const vec2 THROWN = vec2(5.0, 4.0);
const float FOOT_SHADE = 0.2;
const vec3 DROP = vec3(0.5, 0.6, 0.7);
const vec3 FLAKE = vec3(0.86, 0.93, 1.0);
// One to a square this wide, in two of five of them.
const float FLY = 41.0;
const vec3 FLY_GLOW = vec3(0.8, 0.95, 0.42);

varying vec2 room_pos;

void vertex() {
	room_pos = VERTEX + corner;
}

void fragment() {
	vec2 px = floor(room_pos) + 0.5;
	vec2 reach = (walls.zw - walls.xy) * 0.5 - bend;
	vec2 from = px - (walls.xy + walls.zw) * 0.5;
	float off = max(length(max(abs(from) - reach, vec2(0.0))) - bend, 0.0);
	float far = off / CELL + (value_noise(px / 27.0) - 0.5) * 2.2 + (value_noise(px / 5.0 + 9.0) - 0.5) * 0.5;
	float gone = floor(clamp((far - SEEN_TO) / (GONE_BY - SEEN_TO), 0.0, 1.0) * STEPS + 0.5) / STEPS;
	// Its edge is the grass's: two pixels here, four there.
	float ragged = value_noise(px / 3.0 + 31.0) * 3.0;
	vec2 thrown = step(reach, from) * THROWN;
	float over = mix(dusk + (off < FOOT + max(thrown.x, thrown.y) + ragged ? FOOT_SHADE : 0.0), 1.0, gone);
	over *= 1.0 - DOOR_CLEARS * door_lit * light_pool(px - door.xy, -door.z, floor(px));
	vec3 seen = mix(shade, dark, gone);
	if (world_wind > 0.0 && over < 1.0) {
		vec3 fallen = rain * raining(px, gale) * DROP;
		if (snow > 0.0) {
			float flakes = max(falling(px, vec2(19.0, 31.0), 0.5, 15.0, 0.3, 0.7), 0.6 * falling(px, vec2(11.0, 23.0), 0.5, 11.0, 0.45, 0.6));
			fallen = max(fallen, snow * flakes * FLAKE);
		}
		// Seen through the dusk as the ground is.
		seen += fallen * light * (1.0 - over) / over;
		if (fireflies > 0.0) {
			vec2 square = floor(px / FLY);
			float own = throw(square + 3.7);
			vec2 fly = square * FLY + FLY * 0.5 + 13.0 * vec2(sin(world_time * 0.31 + own * 40.0), cos(world_time * 0.23 + own * 71.0));
			vec2 away = abs(floor(px) - floor(fly));
			float glow = away.x + away.y < 0.5 ? 1.0 : (away.x + away.y < 1.5 ? 0.3 : 0.0);
			glow *= step(own, 0.4) * smoothstep(0.2, 0.9, sin(world_time * (0.7 + own) + own * 50.0));
			seen += FLY_GLOW * glow * fireflies * (1.0 - gone);
		}
	}
	// A veil's thickness is a black one's: half way there for this one.
	COLOR = vec4(to_canvas(seen), mix(over, veil(over), 0.5));
}
