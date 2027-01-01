shader_type canvas_item;
render_mode unshaded;
// The storm on the way up to the Frostgate (Climb, Blizzard), a pass over the
// drawn world of its own: the sight closed to a round about the hero, billows
// of white crossing it, snow driven sideways in sheets near and far, a gust
// coming in from one side of the view; the storm standing back from the
// cairns' fires, which are seen through it from afar; and the frost that comes
// in from the edges of the picture as the cold does. Whole art pixels, the
// white in flat tones dithered two pixels at a time, as the air's.

#include "res://shaders/linear.gdshaderinc"

uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
// The world under the screen: its top-left corner and size, in pixels.
uniform vec2 view_origin;
uniform vec2 view_size = vec2(426.0, 240.0);
uniform vec2 hero;
// The storm's own clock, and how hard it blows, 0..1.
uniform float now = 0.0;
uniform float strength = 0.0;
// The gust: told, blowing, and the side it comes from (-1 the west).
uniform float told = 0.0;
uniform float gust = 0.0;
uniform float side = -1.0;
// The hero out of the wind, how far they see, and how cold they are.
uniform float calm = 0.0;
uniform float sight = 104.0;
uniform float cold = 0.0;
// The hour's light, and how many sheets of snow (fewer with Reduce motion).
uniform vec3 light = vec3(1.0);
uniform float sheets = 3.0;
// The cairns' fires: x, y, how lit, how much the storm stands back from it.
uniform vec4 fires[6];

const vec3 WHITE = vec3(0.86, 0.91, 0.97);
const vec3 FLAKE = vec3(1.0, 1.0, 0.98);
const vec3 AMBER = vec3(1.0, 0.56, 0.18);
const vec3 RIME = vec3(0.84, 0.93, 1.0);
const float TONES = 24.0;
// How far a fire holds the storm off, whole and at all, in pixels.
const vec2 HOLDS = vec2(30.0, 96.0);
// How far in from the edge of the view the tallest fern of frost stands.
const float FROST_REACH = 84.0;

const float BAYER[16] = float[16](
	0.0, 8.0, 2.0, 10.0,
	12.0, 4.0, 14.0, 6.0,
	3.0, 11.0, 1.0, 9.0,
	15.0, 7.0, 13.0, 5.0
);

float toned(float amount, float tones, vec2 px) {
	ivec2 block = ivec2(floor(px / 2.0)) & ivec2(3);
	float threshold = (BAYER[block.y * 4 + block.x] + 0.5) / 16.0;
	return floor(clamp(amount, 0.0, 1.0) * tones + threshold) / tones;
}

float dice(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

// Whether a sheet of snow driven to the east (`way` 1) or the west passes
// `px`: one streak at most to a box `box`, `dash` long and tall, falling
// `slope` pixels to each across, `share` of the boxes with one. The rows
// snake, as snow does over uneven ground.
float driven(vec2 px, vec2 box, vec2 dash, float speed, float slope, float way, float share, float own) {
	px.y += floor(3.0 * sin(px.x * 0.019 + now * 1.7 * way + own));
	px.x *= way;
	float across = floor(px.y - px.x * slope);
	float row = floor(across / box.y);
	float chance = dice(vec2(row, own));
	float along = px.x - floor(now * speed * (0.8 + 0.4 * chance)) + floor(chance * 977.0);
	float at = floor(along / box.x);
	float die = dice(vec2(at, row) + own * 17.3);
	if (die >= share) {
		return 0.0;
	}
	float down = across - row * box.y - floor(fract(die * 57.0) * (box.y - dash.y + 1.0));
	float in_box = along - at * box.x - floor(fract(die * 91.0) * (box.x - dash.x));
	return step(0.0, down) * step(down, dash.y - 1.0) * step(0.0, in_box) * step(in_box, floor(dash.x * (0.5 + 0.5 * fract(die * 23.0))) - 1.0);
}

// A row of ferns of frost along an edge, `wide` pixels each and `high` at most:
// a spine, and barbs off it that shorten to the tip.
float fern(float edge, float along, float wide, float high, float own) {
	float u = along / wide + own;
	float id = floor(u);
	float off = abs(fract(u) - 0.5) * 2.0;
	float up = edge / max(high * (0.4 + 0.6 * dice(vec2(id, own * 31.0))), 1.0);
	float barb = (edge - off * wide * 0.3) / 4.0;
	float reach = (1.0 - up) * (0.45 + 0.65 * dice(vec2(floor(barb) + 64.0, id + own)));
	return step(up, 1.0) * max(step(off * wide, 1.6), step(off, reach) * step(fract(barb), 0.5));
}

void fragment() {
	vec2 px = floor(view_origin + UV * view_size);
	vec2 on_screen = floor(UV * view_size);
	vec3 c = to_display(texture(screen, SCREEN_UV).rgb);
	float far = length((px - hero) * vec2(1.0, 1.1));

	// The white: thin near the hero, whole past their sight, in billows.
	vec2 blown = vec2(now * 130.0, now * 34.0);
	float puff = texture(noise, (px - blown) / vec2(430.0, 170.0)).r;
	float wisp = texture(noise, (px - blown * 1.9) / vec2(210.0, 74.0)).g;
	float closes = sight * (0.72 + 0.62 * puff);
	float white = smoothstep(closes * 0.42, closes * 1.2, far);
	white = max(white, (0.34 + 0.3 * max(told, gust)) * smoothstep(0.5, 0.86, 0.45 * puff + 0.62 * wisp) * (1.0 - 0.75 * calm * (1.0 - smoothstep(16.0, 60.0, far))));
	// A gust on its way: a wall of white rolls in from its side, and is on
	// whoever stands in the middle of the view as it blows.
	float from_side = (side < 0.0 ? on_screen.x : view_size.x - on_screen.x) / view_size.x;
	float wall = told * 0.5 + 0.22 * (texture(noise, vec2(0.37, px.y / 150.0 + now * 0.21)).r - 0.5) + 0.12 * (wisp - 0.5);
	float rolls = strength * min(told * 4.0, 1.0) * (1.0 - gust) * (1.0 - smoothstep(wall - 0.16, wall, from_side));
	white *= strength;

	// The fires, and the storm standing back from them.
	float glow = 0.0;
	for (int i = 0; i < 6; i++) {
		if (fires[i].z > 0.0) {
			float d = length((px - fires[i].xy) * vec2(1.0, 1.15));
			white *= 1.0 - fires[i].w * (1.0 - smoothstep(HOLDS.x, HOLDS.y, d));
			float halo = max(1.0 - d / 104.0, 0.0);
			float heart = max(1.0 - d / 26.0, 0.0);
			glow += fires[i].z * (0.42 * halo * halo * halo + 0.75 * heart * heart) * white;
		}
	}
	white = toned(white, TONES, px);
	glow = toned(glow, 20.0, px);
	// Pale whatever the hour's colour: a storm is grey before it is blue.
	vec3 lit = mix(vec3(dot(light, vec3(0.299, 0.587, 0.114))), light, 0.5);
	vec3 snow = WHITE * max(lit * 1.08, vec3(0.2));
	c = mix(c, snow * (0.93 + 0.1 * puff), min(white, 0.97));

	rolls = toned(rolls * (0.8 + 0.2 * smoothstep(0.3, 0.7, wisp)), 8.0, px);
	c = mix(c, FLAKE * clamp(lit * 1.5, vec3(0.55), vec3(1.0)), 0.9 * rolls);

	// The snow itself.
	float flakes = 0.5 * driven(px, vec2(40.0, 4.0), vec2(9.0, 1.0), 190.0, 0.17, 1.0, 0.7, 3.0);
	if (sheets > 1.5) {
		flakes = max(flakes, 0.8 * driven(px, vec2(84.0, 7.0), vec2(20.0, 1.0), 330.0, 0.2, 1.0, 0.72, 7.0));
	}
	if (sheets > 2.5) {
		flakes = max(flakes, driven(px, vec2(190.0, 19.0), vec2(42.0, 2.0), 560.0, 0.23, 1.0, 0.7, 13.0));
	}
	// The gust's, coming in over the view from its side.
	float rush = max(gust, told);
	if (rush > 0.0) {
		float in_yet = max(gust, 1.0 - smoothstep(wall - 0.1, wall + 0.04, from_side));
		// And the rest of the air holds its breath.
		flakes *= 1.0 - 0.75 * told * (1.0 - in_yet);
		if (in_yet > 0.0) {
			float share = in_yet * mix(0.4, 0.85, gust);
			flakes *= 1.0 - 0.85 * in_yet;
			flakes = max(flakes, 0.85 * driven(px, vec2(64.0, 5.0), vec2(20.0, 1.0), 620.0, 0.34, -side, share, 21.0));
			if (sheets > 1.5) {
				flakes = max(flakes, driven(px, vec2(170.0, 14.0), vec2(46.0, 2.0), 900.0, 0.34, -side, share, 29.0));
			}
		}
	}
	flakes *= strength * (1.0 - 0.85 * calm * (1.0 - smoothstep(14.0, 46.0, far)));
	c = mix(c, FLAKE * clamp(lit * 1.75, vec3(0.42), vec3(1.0)) + AMBER * glow * 0.6, flakes * 0.85);
	c += AMBER * glow * (1.0 - 0.6 * c);

	// The cold, from the edges in: the colour goes out of things, and frost
	// grows along the glass, never over the middle.
	if (cold > 0.0) {
		c = mix(c, vec3(dot(c, vec3(0.299, 0.587, 0.114))) * vec3(0.94, 1.0, 1.08), 0.4 * cold);
		vec2 in_from = min(on_screen, view_size - 1.0 - on_screen);
		bool upright = in_from.y < in_from.x;
		float edge = upright ? in_from.y : in_from.x;
		float along = (upright ? on_screen.x : on_screen.y + 571.0) + (on_screen.x + on_screen.y > view_size.x ? 213.0 : 0.0);
		along += 5.0 * sin(edge * 0.06 + along * 0.021);
		float ferns = max(fern(edge, along, 37.0, cold * FROST_REACH, 3.0), 0.75 * fern(edge, along, 23.0, cold * FROST_REACH * 0.62, 11.0));
		float whole = toned((cold * 30.0 - edge) / 22.0, 4.0, px);
		vec3 ice = RIME * clamp(lit * 1.6, vec3(0.5), vec3(1.0)) * mix(0.88, 1.0, ferns);
		c = mix(c, ice, max(0.82 * whole, 0.78 * ferns));
	}
	COLOR = vec4(to_canvas(c), 1.0);
}
