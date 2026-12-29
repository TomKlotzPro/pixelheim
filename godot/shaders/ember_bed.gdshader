shader_type canvas_item;
render_mode unshaded;
// The fire asleep under the ash (EmberBed): the cracks between its coals, a
// quad a cell of burnt land, redden and burn as a gust of the wind goes over
// them (wind.gdshaderinc's, so the ash and the trees feel the one wind) and
// dim behind it, over the glow they throw on the ash. With `sparks`, what the
// gust lifts off them: a quad each, whose corners all stand on its own place.
// Whole pixels, flat tones.

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"

// How dark the hour is, 0..1.
uniform float night = 0.0;
uniform bool sparks = false;

// A coal's size in pixels: wider than deep, as the land is seen.
const vec2 COAL = vec2(12.0, 8.0);
const vec3 WHITE = vec3(1.0, 0.88, 0.5);
const vec3 HOT = vec3(1.0, 0.6, 0.2);
const vec3 RED = vec3(0.86, 0.28, 0.1);
const vec3 DULL = vec3(0.5, 0.13, 0.1);
const vec3 LAST = vec3(0.27, 0.09, 0.12);

varying vec2 plane;
varying float deep;
varying flat float lit;

void vertex() {
	plane = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy + plane_origin;
	deep = UV.x;
	lit = 0.0;
	if (sparks) {
		vec2 place = VERTEX;
		float die = hash(place);
		float own = hash(place.yx + 11.7);
		// Seconds since the gust's crest went over it, each a little late.
		float since = mod(world_time * 0.55 - plane.x * 0.011 - plane.y * 0.004 - 1.1 - 0.9 * die, 6.2832) / 0.55;
		float life = 1.2 + 1.8 * own;
		lit = night * min(world_wind, 1.0) * max(1.0 - since / life, 0.0);
		vec2 off = vec2(30.0 + 34.0 * die, -10.0 - 22.0 * own) * since + vec2(0.0, 4.0 * sin(since * 6.0 + die * 40.0));
		VERTEX = floor(place + off) + UV * (lit > 0.02 ? (own > 0.75 ? 2.0 : 1.0) : 0.0);
	}
}

void fragment() {
	if (sparks) {
		COLOR = vec4(to_canvas(lit > 0.6 ? WHITE : (lit > 0.3 ? HOT : RED)), 1.0);
	} else {
		vec2 px = floor(plane);
		float ragged = value_noise(px / 9.0 + 3.0) - 0.5;
		float bed = smoothstep(0.44, 0.74, 0.7 * value_noise(px / 54.0) + 0.3 * value_noise(px / 21.0 + 9.0)) * smoothstep(0.3, 0.9, deep + 0.7 * ragged);
		float gust = 0.5 + 0.5 * sin(world_time * 0.55 - px.x * 0.011 - px.y * 0.004);
		float heat = bed * night * (0.14 + gust * gust * gust * min(world_wind, 1.4));
		vec4 shown = vec4(0.0);
		if (heat > 0.02) {
			// The nearest two coals: between them runs the crack.
			vec2 at = px / COAL;
			vec2 square = floor(at);
			float first = 9.0;
			float second = 9.0;
			float own = 0.0;
			for (int i = 0; i < 9; i++) {
				vec2 near = square + vec2(float(i % 3), float(i / 3)) - 1.0;
				vec2 off = near + 0.1 + 0.8 * vec2(hash(near), hash(near + 17.3)) - at;
				float far = dot(off, off);
				if (far < first) {
					second = first;
					first = far;
					own = hash(near + 5.1);
				} else {
					second = min(second, far);
				}
			}
			shown = vec4(HOT, 0.32 * min(heat, 1.0) * min(heat, 1.0));
			// The ash covers most of it: dots along what shows of the cracks,
			// and a coal here and there between them.
			float grain = hash(px + 0.5);
			bool crack = sqrt(second) - sqrt(first) < 0.1 && grain < 0.66 && value_noise(px / 7.0 + 40.0) > 0.46;
			heat *= 0.6 + 0.8 * hash(px + 3.7) + 0.2 * sin(world_time * (1.5 + 2.0 * own) + own * 40.0);
			if ((crack || grain > 0.978) && heat > 0.07) {
				shown = vec4(heat > 1.0 ? WHITE : (heat > 0.62 ? HOT : (heat > 0.32 ? RED : (heat > 0.14 ? DULL : LAST))), 1.0);
			}
		}
		COLOR = vec4(to_canvas(shown.rgb), haze(shown.a));
	}
}
