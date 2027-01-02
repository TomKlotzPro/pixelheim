shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// The northern lights of the Frostgate's clear nights (NorthernLights), as the
// ground has them: their light on the snow, and in the lake's ice their own
// picture upside down, with the sky's dark and a few stars. A curtain is a
// ribbon hung from its hem (Curtains lays one flat, a strip of quads); here it
// is bent, folded back on itself and drawn in tones, ray by ray, a pixel of
// the art at a time.

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"
#include "res://shaders/frozen.gdshaderinc"

// The ground as drawn so far: the light only brightens what lies there.
uniform sampler2D ground : hint_screen_texture, filter_nearest, repeat_disable;
// Where the ice lies, a texel a cell, and where its map lies in the plane.
uniform sampler2D ice_map : filter_linear, repeat_disable, hint_default_black;
uniform vec2 map_pixels = vec2(16.0);
uniform vec2 map_origin = vec2(0.0);
// How strong they are now, and the lake's middle in the map's pixels.
uniform float strength = 1.0;
uniform vec2 lake = vec2(0.0);

// Curtains.ICE: the ribbons from this one on hang in the ice; under 0, its sky.
const float IN_ICE = 10.0;
// Curtains.TALL, more or less along it. Never handed over in a vertex's
// colour: the desktop's canvas bends those.
const float TALL = 86.0;
// Its great folds and its pleats: how close (radians a pixel), how far each
// swings (at 1 / how close the ribbon doubles back) and how far back it goes,
// and how fast they run along it.
const vec2 FOLD = vec2(0.026, 0.083);
const vec2 SWING = vec2(48.0, 17.0);
const vec2 DEEP = vec2(24.0, 9.0);
const vec2 FOLD_RUNS = vec2(0.3, 0.47);
// The map's pixels their light on the snow goes over, down to none a cell
// from its foot: the line there is walked, and the land past it has none.
const vec2 GONE = vec2(690.0, 760.0);
// The sky in the ice moves with whoever looks, this much of the way.
const float FAR = 0.5;

// What each height of a curtain is, from its hem up: as light on the snow (a
// share more of its red, green and blue), and as itself.
const vec3 ON_SNOW[4] = vec3[4](vec3(0.3, 1.05, 0.12), vec3(0.0, 0.86, 0.3), vec3(0.0, 0.62, 0.5), vec3(1.15, 0.2, 0.66));
// The brightest it makes the snow: the ice's own lights lie along the shore.
const float SNOW_MOST = 0.7;
const vec3 ITSELF[4] = vec3[4](vec3(0.48, 0.88, 0.57), vec3(0.18, 0.78, 0.48), vec3(0.12, 0.62, 0.64), vec3(0.42, 0.28, 0.72));
const vec3 SKY = vec3(0.045, 0.075, 0.2);
const vec3 STAR = vec3(0.86, 0.95, 1.0);

varying vec2 world_pos;
varying float up;
varying float along;
varying float facing;
varying flat float ribbon;
varying vec2 sky_pos;

void vertex() {
	ribbon = UV.y;
	up = UV.x;
	along = VERTEX.x;
	facing = 1.0;
	vec2 camera = -(inverse(CANVAS_MATRIX) * vec4(0.0, 0.0, 0.0, 1.0)).xy;
	vec2 slid = ribbon < 0.0 || ribbon >= IN_ICE ? floor((-camera + vec2(213.0, 120.0) - lake) * FAR) : vec2(0.0);
	if (ribbon >= 0.0) {
		float t = world_time + 40.0;
		float own = ribbon * 2.7;
		float slow = sin(VERTEX.x * 0.0071 + own * 2.3 + t * 0.041);
		vec2 turn = VERTEX.x * FOLD + own * vec2(5.1, 8.3) + slow * vec2(1.5, 2.6) - t * FOLD_RUNS;
		// Some fold towards us, some away, and none where the one turns into the
		// other: a fold's hem comes round, never to a corner.
		vec2 leans = sin(VERTEX.x * vec2(0.0089, 0.021) + own * vec2(2.9, 1.3) + t * 0.03);
		vec2 folded = (0.6 + 0.4 * sin(VERTEX.x * vec2(0.0053, 0.0117) - own * vec2(1.7, 3.1) + t * vec2(0.047, 0.071))) * smoothstep(0.0, 0.45, abs(leans));
		facing = 1.0 + dot(folded * SWING * FOLD, cos(turn));
		float tall = TALL * (0.75 + 0.5 * value_noise(vec2(VERTEX.x / 64.0, own + t * 0.06)));
		VERTEX += vec2(dot(folded * SWING, sin(turn)), dot(folded * DEEP, sin(turn + 1.7 * leans / (abs(leans) + 0.2))) + 24.0 * slow);
		VERTEX.y += up * (ribbon < IN_ICE ? -tall : tall);
		VERTEX += slid;
	}
	sky_pos = -slid;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy + plane_origin;
}

void fragment() {
	vec2 px = floor(world_pos) + 0.5;
	float reach = texture(ice_map, (ice_shore_at(px) - map_origin) / map_pixels).r;
	COLOR = vec4(0.0);
	if ((reach >= 0.5) == (ribbon < 0.0 || ribbon >= IN_ICE)) {
		// The rays, upright, each a few pixels wide and all slowly changing; seen
		// edge on, at a fold, they run together. Its folds' backs are dimmer.
		float t = world_time * 0.21 + ribbon * 7.0;
		float rays = 0.45 * value_noise(vec2(along / 21.0, t)) + 0.55 * value_noise(vec2(floor(along / 3.0), t * 1.3 + 9.0));
		float turned = smoothstep(0.15, 0.7, abs(facing));
		rays = mix(0.5, rays, turned) * mix(0.55, 1.0, turned) * (facing < 0.0 ? 0.6 : 1.0);
		if (ribbon < 0.0) {
			// The sky.
			vec4 ice = ice_over(vec3(0.3), px, reach, vec3(1.0));
			vec2 at = floor(px + sky_pos);
			float star = hash(at);
			vec3 c = star > 0.9965 ? STAR * (0.55 + 0.45 * step(0.35, fract(world_time * 0.13 + star * 977.0))) : SKY;
			float through = dot(ice.rgb, vec3(0.299, 0.587, 0.114));
			float much = (through > 0.87 || through < 0.5 ? 0.3 : 0.84) * strength;
			COLOR = vec4(to_canvas(c) * much, much);
		} else {
			// In whole tones, fewer the higher, each ray as tall as it is bright.
			float left = (1.0 - up) * (0.3 + 1.15 * rays) * strength;
			float tone = floor(left * 5.0 + 0.5) / 5.0;
			int height = int(clamp(up * 4.4 + 0.6 - rays, 0.0, 3.0));
			vec3 shown;
			if (ribbon < IN_ICE) {
				vec3 lies = to_display(texture(ground, SCREEN_UV).rgb);
				// Where a flame lights the snow, it alone does.
				tone = min(tone, 0.8) * (1.0 - smoothstep(GONE.x, GONE.y, px.y - map_origin.y)) * (1.0 - smoothstep(-0.1, 0.06, lies.r - lies.b));
				shown = lies * (1.0 + ON_SNOW[height]);
				shown *= min(1.0, SNOW_MOST / max(shown.g, shown.b));
			} else {
				vec4 ice = ice_over(vec3(0.3), px, reach, vec3(1.0));
				float through = dot(ice.rgb, vec3(0.299, 0.587, 0.114));
				tone *= through > 0.87 || through < 0.5 ? 0.4 : 0.95;
				shown = ITSELF[height];
			}
			// Mixed in, not added: where a fold lies over itself it is no whiter.
			COLOR = vec4(to_canvas(shown) * haze(tone), haze(tone));
		}
	}
}
