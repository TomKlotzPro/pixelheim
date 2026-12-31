shader_type canvas_item;
// The glass mountain's side (SledgeSlope), drawn under the view as it goes
// down: blown snow, blue ice, deep powder, crevasses seen down into their
// near wall, black rock on either side, and the frozen river as it breaks up.
// `slope` has a texel a cell (red rock, green ice, blue powder, alpha a
// crevasse), read smoothly and bent off the grid, so every edge runs between
// the cells; the colours are the land's own flat tones.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/moonlit.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"

global uniform float world_time;

#include "res://shaders/frozen.gdshaderinc"

uniform sampler2D slope : filter_linear, repeat_disable;
uniform vec2 cells;
// ground.py's snowdrifts (meadow.gdshaderinc's snow_crest).
uniform sampler2D land_shapes : filter_linear, repeat_enable;
// The rows the frozen river lies in, and how far down it has broken, in pixels.
uniform vec2 river;
uniform float broken = -1000.0;
// The strips a breath has frozen or is about to (their w: the wait, 0..1).
uniform vec4 strips[4];
uniform float chilled[4];
// Where the pines and the valley's own snow begin, in pixels: warmer.
uniform float valley = 7600.0;

const vec3 SNOW[6] = vec3[6](vec3(0.373, 0.431, 0.639), vec3(0.51, 0.588, 0.769), vec3(0.663, 0.749, 0.875), vec3(0.796, 0.863, 0.933), vec3(0.902, 0.937, 0.961), vec3(0.984, 0.988, 0.973));
const vec3 ROCK[6] = vec3[6](vec3(0.106, 0.094, 0.18), vec3(0.149, 0.153, 0.267), vec3(0.212, 0.243, 0.38), vec3(0.318, 0.376, 0.518), vec3(0.443, 0.525, 0.639), vec3(0.6, 0.678, 0.753));
const vec3 DEEP = vec3(0.075, 0.106, 0.231);
const float CELL = 16.0;
const float FACET = 25.0;

varying vec2 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

vec4 lies(vec2 px) {
	return texture(slope, px / (cells * CELL));
}

float crest(vec2 px) {
	return (texture(land_shapes, (px + 0.5) / 1024.0).a - 0.125) / 0.875 * 2.0 - 1.0;
}

// The rock's face at `px`: great flat facets, each lit by the way it leans,
// a lit edge on their upper left and snow lying on the flat ones. `inside`:
// 0.5 at its foot, 1 well in.
vec3 rock(vec2 px, float inside) {
	vec2 p = px / vec2(FACET, FACET * 1.35);
	vec2 cell = floor(p);
	float first = 9.0;
	float second = 9.0;
	vec2 whose = vec2(0.0);
	vec2 to_first = vec2(0.0);
	vec2 to_second = vec2(0.0);
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 one = cell + vec2(float(i), float(j));
			vec2 off = one + 0.12 + 0.76 * ice_hash2(one) - p;
			float far = length(off);
			if (far < first) {
				second = first;
				to_second = to_first;
				first = far;
				to_first = off;
				whose = one;
			} else if (far < second) {
				second = far;
				to_second = off;
			}
		}
	}
	float pick = hash(whose + 3.7);
	float edge = (second - first) * FACET * 0.5;
	// The way over the nearest edge: up and to the left it is the lit one.
	vec2 over = to_second - to_first;
	int tone = pick < 0.5 ? 1 : (pick < 0.88 ? 2 : 3);
	// Snow lies in fields over the flat of it, facet by facet at its hem.
	vec2 middle = whose * vec2(FACET, FACET * 1.35);
	float field = value_noise(middle / vec2(74.0, 118.0) + 7.7) * 0.75 + value_noise(middle / 31.0) * 0.25;
	if (field > 0.56 && inside > 0.7) {
		float hem = value_noise(px / vec2(74.0, 118.0) + 7.7);
		float lies = crest(px * 1.35 + 90.0) + (hash(px) - 0.5) * 0.16;
		if (edge < 0.8 && field < 0.63) {
			return SNOW[1];
		}
		return lies < -0.4 ? SNOW[1] : (lies < 0.05 || hem < 0.5 ? SNOW[2] : (lies > 0.62 ? SNOW[4] : SNOW[3]));
	}
	if (edge < 0.9) {
		return over.x + over.y < 0.0 ? ROCK[tone + 1] : ROCK[0];
	}
	return edge < 2.0 && over.x + over.y < 0.0 && pick > 0.3 ? ROCK[min(tone + 1, 3)] : ROCK[tone];
}

void fragment() {
	vec2 px = floor(place) + 0.5;
	vec2 bends = floor(px / 2.0) * 2.0 / 19.0;
	vec2 at = px + (vec2(value_noise(bends), value_noise(bends + 17.3)) - 0.5) * 13.0;
	vec4 here = lies(at);
	vec4 light_side = lies(at - vec2(8.0, 6.0));
	float fine = hash(px);

	// The snow, its crests lit and blue behind them.
	float lie = crest(px) + (fine - 0.5) * 0.2 + (value_noise(px / 90.0) - 0.5) * 0.5;
	int tone = lie < -0.56 ? 2 : (lie < -0.22 ? 3 : (lie > 0.5 ? 5 : 4));
	vec3 c = SNOW[tone];
	// Deep powder: soft heaps, each its own little shade.
	if (here.b > 0.5) {
		float heap = value_noise(px / vec2(9.0, 6.0) + 4.0) - value_noise((px + vec2(2.0, 3.0)) / vec2(9.0, 6.0) + 4.0);
		c = heap > 0.075 ? SNOW[5] : (heap < -0.1 ? SNOW[2] : (heap < -0.04 ? SNOW[3] : SNOW[4]));
	}
	// The ice, and what a breath makes of the snow.
	float ice = here.g;
	for (int i = 0; i < 4; i++) {
		vec4 s = strips[i];
		if (s.z > 0.0) {
			vec2 off = (at - (s.xy + s.zw * 0.5)) / (s.zw * 0.5);
			float in_it = 1.0 - max(abs(off.x), abs(off.y));
			float rows = (at.y - s.y) / s.w;
			ice = max(ice, rows < chilled[i] ? clamp(0.5 + in_it * 1.6, 0.0, 1.0) : 0.0);
		}
	}
	vec4 over = ice_over(c, px, ice, vec3(0.93, 0.98, 1.04));
	c = over.a > 0.0 ? over.rgb : c;
	// The frozen river, gone where the sledge has been: floes, and the dark
	// water between them.
	if (here.g > 0.5 && px.y > river.x && px.y < river.y && px.y < broken + 26.0) {
		float going = clamp((broken + 26.0 - px.y) / 60.0, 0.0, 1.0);
		float gap = ice_plate_edge((px + vec2(sin(world_time + px.y * 0.02), 0.0) * going * 2.0) / 26.0) * 26.0;
		if (gap < 0.7 + going * 4.0) {
			c = gap < 0.7 ? DEEP : (gap > going * 4.0 - 0.6 ? INK_ICE[4] : INK_ICE[0] * 0.7);
		}
	}
	// The rock's shadow over the slope, to the lower right.
	if (light_side.r > 0.5 && here.r <= 0.5) {
		c *= vec3(0.66, 0.73, 0.9);
	}
	// A crevasse: its lip, then the far wall going down in bands.
	if (here.a > 0.5) {
		float down = 0.0;
		for (int i = 1; i <= 8; i++) {
			if (lies(at - vec2(0.0, float(i) * 3.0)).a <= 0.5) {
				break;
			}
			down = float(i) * 3.0;
		}
		down += (value_noise(vec2(px.x / 5.0, 3.0)) - 0.5) * 7.0;
		c = down < 2.0 ? INK_ICE[4] : (down < 6.0 ? INK_ICE[3] : (down < 11.0 ? INK_ICE[2] : (down < 16.0 ? INK_ICE[1] : (down < 21.0 ? INK_ICE[0] : DEEP))));
		if (down >= 2.0 && down < 16.0 && value_noise(vec2(px.x / 2.5, px.y / 11.0)) > 0.72) {
			c = mix(c, DEEP, 0.3);
		}
	} else if (here.a > 0.36) {
		c = SNOW[5];
	}
	if (here.r > 0.5) {
		// Its foot: a dark face where it stands over the snow, a drift against it
		// on the side the wind comes from.
		float below = lies(at + vec2(0.0, 9.0)).r;
		c = below <= 0.5 ? ROCK[value_noise(vec2(px.x / 3.5, px.y / 14.0)) > 0.56 ? 1 : 0] : rock(px, here.r);
	} else if (here.r > 0.4) {
		c = SNOW[light_side.r > 0.5 ? 2 : 5];
	}
	c = moonlit_land(c, MOONLIT_SHARE * world_tone.w);
	// So much snow in a low sun went the colour of custard: it keeps some blue.
	c *= mix(vec3(1.0), vec3(0.93, 0.99, 1.1), clamp((world_tone.r - world_tone.b) * 3.0, 0.0, 1.0));
	COLOR = vec4(to_canvas(c), 1.0);
}

// A lamp takes the snow back towards its own colour in that light (as
// relief.gdshaderinc has it), and never past it: added, it burned out white.
void light() {
	vec3 by_night = COLOR.rgb * to_canvas(world_tone.rgb);
	LIGHT = vec4(LIGHT_COLOR.rgb * COLOR.rgb * LIGHT_ENERGY, LIGHT_IS_DIRECTIONAL ? 1.0 : LIGHT_COLOR.a);
	if (!LIGHT_IS_DIRECTIONAL) {
		vec3 flame = LIGHT_COLOR.rgb / max(max(LIGHT_COLOR.r, LIGHT_COLOR.g), max(LIGHT_COLOR.b, 0.01));
		LIGHT.rgb = (COLOR.rgb * flame - by_night) * min(LIGHT_ENERGY * 1.1, 0.5);
	}
	LAMP_SHOWS(by_night);
}
