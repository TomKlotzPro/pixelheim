shader_type canvas_item;
render_mode unshaded;
// What seven crystals throw about their hall (SingingCrystals): specks of
// their light going slowly round it, over the floor, the walls and whoever
// stands there, in whole pixels.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"

global uniform float world_time;
// Where it's open or a wall's face, a pixel a cell, and its size in cells.
uniform sampler2D hall : filter_nearest, repeat_disable;
uniform vec2 cells = vec2(18.0, 14.0);
uniform vec3 colours[7];
uniform float there = 0.0;

const float TILE = 16.0;
const float APART = 25.0;

varying vec2 from_middle;

void vertex() {
	from_middle = VERTEX;
}

// The speck of the turning grid's `cell`, where it is now, in pixels from
// the middle: the floor's a circle seen aslant.
vec2 speck(vec2 cell, float turn, float layer) {
	vec2 at = (cell + 0.2 + 0.6 * vec2(hash(cell + layer), hash(cell.yx + layer * 3.0 + 5.0))) * APART;
	at = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * at;
	return floor(at * vec2(1.0, 0.7));
}

void fragment() {
	vec2 px = floor(from_middle);
	vec4 shown = vec4(0.0);
	for (int i = 0; i < 2; i++) {
		float layer = float(i) * 17.0;
		float turn = world_time * (i == 0 ? 0.034 : -0.021);
		vec2 flat_px = (px + 0.5) / vec2(1.0, 0.7);
		vec2 cell = floor(mat2(vec2(cos(turn), -sin(turn)), vec2(sin(turn), cos(turn))) * flat_px / APART);
		vec2 by = px - speck(cell, turn, layer);
		float die = hash(cell * 1.7 + layer);
		float twinkle = 0.55 + 0.45 * sin(world_time * (0.8 + die) + die * 40.0);
		float big = step(0.72, die);
		float arm = abs(by.x) + abs(by.y);
		float on = max(step(max(abs(by.x - 0.5), abs(by.y - 0.5)), 0.6), big * step(arm, 1.5 + step(0.8, twinkle)) * step(min(abs(by.x), abs(by.y)), 0.1));
		float strong = on * step(die * 0.98 + 0.01, there) * (0.35 + 0.5 * floor(twinkle * 3.0) / 3.0);
		if (strong > shown.a) {
			shown = vec4(mix(colours[int(die * 97.0) % 7], vec3(1.0, 0.98, 0.92), 0.35), strong);
		}
	}
	shown.a *= texture(hall, (from_middle / TILE + cells * 0.5) / cells).r;
	COLOR = vec4(to_canvas(shown.rgb), haze(shown.a));
}
