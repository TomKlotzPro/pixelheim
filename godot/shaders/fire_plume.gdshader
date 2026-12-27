shader_type canvas_item;
render_mode unshaded;
// The smoke off a burning house (FireArt.air): one column of it rolling up from
// the heart of the fire, heavy and close at its foot, wider and torn into
// rags as it climbs, all of it carried by the one wind. It is made of
// lumps, each a ball with a side of its own: the nearest is drawn, its crown
// caught by the night, its belly by the fire, red and orange while it is low,
// going out as it climbs. Whole art pixels, a few flat tones, no gradient.
// Where somebody stands behind it (see_through's picture) it is thin, so it
// never hides the hero nor a foe. Drawn from the world's clock, held still
// with it under Reduce motion.

#include "res://shaders/linear.gdshaderinc"

global uniform float world_time;
global uniform float world_wind;
global uniform sampler2D seen;
global uniform vec4 seen_from;

// The quad's size and where the smoke is born in it, in pixels; how wide the
// fire under it is; a seed, so no two houses smoke alike.
uniform vec2 size = vec2(176.0, 150.0);
uniform vec2 source = vec2(52.0, 138.0);
uniform float girth = 1.0;
uniform float seed = 0.0;

varying vec2 canvas_pos;

const float STEPS = 8.0;
// Pixels a second it climbs, and how far apart its lumps are.
const float CLIMB = 17.0;
const float APART = 12.0;
const vec3 SOOT = vec3(0.140, 0.085, 0.120);
const vec3 DUSK = vec3(0.205, 0.130, 0.160);
const vec3 SMOKE = vec3(0.275, 0.185, 0.200);
const vec3 CROWN = vec3(0.370, 0.265, 0.260);
const vec3 GLOW = vec3(0.400, 0.130, 0.130);
const vec3 LIT = vec3(0.640, 0.230, 0.130);
const vec3 HOT = vec3(0.900, 0.440, 0.170);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7)) + seed * 17.13) * 43758.5453);
}

// The same, smooth between its points.
float torn(vec2 p) {
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	p = floor(p);
	return mix(mix(hash(p), hash(p + vec2(1.0, 0.0)), f.x), mix(hash(p + vec2(0.0, 1.0)), hash(p + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	canvas_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 px = floor(UV * size) + 0.5;
	float t = floor(world_time * STEPS) / STEPS;
	float tall = source.y - 8.0;
	float up = (source.y - px.y) / tall;
	// The column's own line: leaning ever more downwind, swaying a little.
	float lean = (16.0 + 34.0 * world_wind) * pow(max(up, 0.0), 1.5) + sin(up * 6.0 - t * 0.7 + seed) * 5.0 * up;
	vec2 at = vec2(px.x - source.x - lean, px.y + t * CLIMB) / APART;
	vec2 home = floor(at);
	float near = -1.0;
	vec2 face = vec2(0.0);
	float high = 0.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 cell = home + vec2(float(x), float(y));
			float own = hash(cell);
			vec2 middle = cell + 0.5 + (vec2(hash(cell + 7.3), hash(cell + 3.1)) - 0.5) * 0.7;
			float climbed = (source.y - middle.y * APART + t * CLIMB) / tall;
			// How wide the column is there: a thread at its foot.
			float wide = (6.0 + 24.0 * sqrt(clamp(climbed, 0.0, 1.0))) * girth;
			float edge = abs(middle.x * APART) / wide;
			float radius = (0.55 + 0.7 * own) * smoothstep(-0.08, 0.22, climbed) * (1.0 - smoothstep(0.55, 1.15, edge));
			vec2 off = at - middle;
			float far = dot(off, off);
			if (radius < 0.16 || far >= radius * radius) {
				continue;
			}
			// The one that stands furthest out is seen; the younger before the older.
			float out_by = sqrt(radius * radius - far) + own * 0.35 - climbed * 0.6 + 1.0;
			if (out_by > near) {
				near = out_by;
				face = off / radius;
				high = climbed;
			}
		}
	}
	vec4 smoke = vec4(0.0);
	// It frays as it climbs, in rags that ride with it, gone before the top.
	if (near > 0.0 && 0.72 * torn(at * 2.1) + 0.28 * torn(at * 4.7) > 0.95 * smoothstep(0.22, 0.95, up)) {
		// Each is a ball: what catches light on it is a crescent, not a band.
		float bulge = sqrt(max(1.0 - dot(face, face), 0.0));
		float crown = dot(vec3(face, bulge), vec3(-0.55, -0.84, -0.3));
		vec3 tone = crown > 0.5 ? CROWN : (crown > -0.05 ? SMOKE : (crown > -0.62 ? DUSK : SOOT));
		// The fire on their bellies, less and less of it as they climb.
		float belly = dot(vec3(face, bulge), vec3(-0.25, 0.97, -0.45)) + 0.45 - high * 1.8;
		tone = belly > 0.95 ? HOT : (belly > 0.62 ? LIT : (belly > 0.22 ? GLOW : tone));
		float thin = 0.86 - 0.5 * smoothstep(0.12, 0.75, high);
		vec2 who = floor(canvas_pos - seen_from.xy);
		if (all(greaterThanEqual(who, vec2(0.0))) && all(lessThan(who, seen_from.zw)) && texelFetch(seen, ivec2(who + vec2(seen_from.z, 0.0)), 0).a > 0.1) {
			thin *= 0.3;
		}
		smoke = vec4(tone, thin);
	}
	COLOR = vec4(to_canvas(smoke.rgb), smoke.a);
}
