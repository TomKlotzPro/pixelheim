shader_type canvas_item;
// The map screen's page as a chart drawn by hand (MapGround): parchment, and
// on it a wash of colour over the ground the hero has seen, the water with
// its banks inked and its shore echoed out to sea, and the roads left as
// bare paper between two pen lines. Painted at the canvas's own pixels into a
// texture (MapGround.Sheet) when a page is turned to, and while new ground
// inks itself in: what it costs a pixel isn't paid every frame.
// Each map's cell is a texel (MapGround.chart), read through a cubic
// B-spline off a wavering hand (`hand`), so nothing drawn shows the grid it
// comes from. Every reading is divided by what's been seen under it: at the
// edge of the known the ink simply stops, with no shore drawn there.
// Drawn in a viewport of its own, never the HDR root: sRGB everywhere.

// The ground's wash, clear where the page holds no land.
uniform sampler2D washes : filter_linear, repeat_disable;
// Water, road, a cave's floor; land in its alpha.
uniform sampler2D masks : filter_linear, repeat_disable;
// How much of each cell the hero has seen, and had when the map last showed
// it: what's new bleeds into the paper as `ink` goes from 0 to 1.
uniform sampler2D known : filter_linear, repeat_disable;
uniform sampler2D before : filter_linear, repeat_disable;
uniform float ink = 1.0;
// `masks` at a quarter the size: how far out to sea a pixel is.
uniform sampler2D wide : filter_linear, repeat_disable;
// The page in cells and in px, and the pixels a cell takes on it.
uniform vec2 cells = vec2(96.0, 64.0);
uniform vec2 page = vec2(384.0, 256.0);
uniform float tile_px = 4.0;
// The sheet's rim round the page, px (MapGround.RIM).
const float RIM = 10.0;
// On a page of the courier's book (assets/ui/book/spread.png), its corner at
// `leaf_at` there: the book's own paper, fold and all, under the washes, which
// end in the brush's edge and not at a ruled line.
uniform bool bound = false;
uniform sampler2D leaf : filter_nearest, repeat_disable;
uniform vec2 leaf_at;
const vec3 LEAF = vec3(0.953, 0.890, 0.730);
// A cave: a plan of its floors, the rock round them hatched.
uniform bool plan = false;

const vec3 PAPER = vec3(0.925, 0.851, 0.678);
const vec3 INK = vec3(0.227, 0.141, 0.078);
const vec3 SEA_INK = vec3(0.16, 0.30, 0.38);

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float value(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float cloud(vec2 p) {
	return value(p) * 0.55 + value(p * 2.1 + 7.7) * 0.29 + value(p * 4.3 + 3.1) * 0.16;
}

// Cubic B-spline over four linear taps: a cell's corners rounded away.
vec4 smooth_at(sampler2D tex, vec2 at) {
	vec2 size = vec2(textureSize(tex, 0));
	vec2 p = at - 0.5;
	vec2 f = fract(p);
	p -= f;
	vec2 w0 = (1.0 - f) * (1.0 - f) * (1.0 - f) / 6.0;
	vec2 w1 = (4.0 - 6.0 * f * f + 3.0 * f * f * f) / 6.0;
	vec2 w2 = (1.0 + 3.0 * f + 3.0 * f * f - 3.0 * f * f * f) / 6.0;
	vec2 w3 = f * f * f / 6.0;
	vec2 g0 = w0 + w1;
	vec2 g1 = w2 + w3;
	vec2 a = (p + 0.5 + w1 / g0 - 1.0) / size;
	vec2 b = (p + 0.5 + w3 / g1 + 1.0) / size;
	return (textureLod(tex, a, 0.0) * g0.x + textureLod(tex, vec2(b.x, a.y), 0.0) * g1.x) * g0.y
		+ (textureLod(tex, vec2(a.x, b.y), 0.0) * g0.x + textureLod(tex, b, 0.0) * g1.x) * g1.y;
}

// A pen line where `field` crosses `level`, `width` px thick.
float line(float field, float level, float width) {
	return 1.0 - smoothstep(width * 0.5, width * 0.5 + 0.9, abs(field - level) / max(fwidth(field), 0.004));
}

// Strokes in threes, each three their own way: the rock round a cave.
float hatch(vec2 px) {
	vec2 at = px / 11.0;
	vec2 near = vec2(0.0);
	float best = 9.0;
	vec2 id = vec2(0.0);
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 c = floor(at) + vec2(float(x), float(y));
			vec2 p = c + 0.15 + 0.7 * vec2(hash(c), hash(c + 57.3)) - at;
			if (dot(p, p) < best) {
				best = dot(p, p);
				near = p;
				id = c;
			}
		}
	}
	float turn = hash(id + 11.9) * PI;
	float across = dot(near, vec2(cos(turn), sin(turn))) * 11.0;
	return 1.0 - smoothstep(0.35, 0.95, abs(fract(across / 3.4) - 0.5) * 3.4);
}

void fragment() {
	vec2 px = floor(UV * (page + 2.0 * RIM)) + 0.5 - RIM;
	vec2 cell = px / tile_px;
	// How far out of the page, on its rim.
	vec2 past = max(-px, px - page);
	float out_by = max(past.x, past.y);
	// The hand's waver, in cells: slow swells and a little tremble.
	vec2 hand = (vec2(cloud(px / 23.0), cloud(px / 23.0 + 41.3)) - 0.5) * 9.0 / tile_px
		+ (vec2(value(px / 5.0), value(px / 5.0 + 19.7)) - 0.5) * 2.4 / tile_px;

	// The sheet: mottled, its fibres lying across, folded in three and in
	// two, darker toward its edges.
	float mottle = cloud(px / 90.0 + 5.0);
	float fibre = value(px * vec2(0.09, 0.9)) * 0.5 + hash(px) * 0.5;
	vec3 paper = PAPER * (0.955 + 0.09 * mottle) * (0.985 + 0.03 * fibre);
	vec2 fold = abs(fract(px / page * vec2(3.0, 2.0) + 0.5) - 0.5) * page / vec2(3.0, 2.0);
	vec2 crease = vec2(1.0) - smoothstep(vec2(0.4), vec2(1.6), fold);
	paper *= 1.0 - 0.055 * max(crease.x, crease.y) * smoothstep(0.25, 0.7, cloud(px / 31.0 + 13.0));
	float edge = min(min(px.x, page.x - px.x), min(px.y, page.y - px.y));
	float worn = 1.0 - smoothstep(0.0, 26.0, edge + 22.0 * (cloud(px / 19.0) - 0.5));
	paper = mix(paper, paper * vec3(0.86, 0.76, 0.62), worn * 0.8);
	vec3 bare = PAPER;
	if (bound) {
		paper = texelFetch(leaf, ivec2((px + leaf_at) / 3.0), 0).rgb;
		bare = LEAF;
	}

	vec4 wash = smooth_at(washes, cell + hand);
	vec4 mask = smooth_at(masks, cell + hand * 0.55);
	vec4 far = smooth_at(wide, (cell + hand * 0.4) * vec2(textureSize(wide, 0)) / vec2(textureSize(masks, 0)));
	float seen = smooth_at(known, cell + hand).r;
	if (ink < 1.0) {
		seen = mix(smooth_at(before, cell + hand).r, seen, smoothstep(0.0, 0.5, ink * 1.5 - cloud(px / 40.0 + 77.0)));
	}
	seen *= step(0.02, wash.a) * (bound ? smoothstep(-2.0, 20.0, edge + 9.0 * (cloud(px / 17.0 + 3.0) - 0.5)) : step(out_by, 0.0));
	vec3 tint = wash.rgb / max(wash.a, 0.004);
	float water = mask.r / max(mask.a, 0.004);
	float road = mask.g / max(mask.a, 0.004);
	float open = far.r / max(far.a, 0.004);

	// The wash: laid on wet, pooling at its own edge, thinner here and there.
	float blot = cloud(px / 13.0 + 2.0);
	float laid = smoothstep(0.34, 0.60, seen + (blot - 0.5) * 0.5);
	float pool = laid * (1.0 - smoothstep(0.55, 0.95, seen + (blot - 0.5) * 0.4));
	float pigment = 0.86 + 0.28 * (cloud(px / 37.0 + 8.0) - 0.5) + 0.10 * (blot - 0.5);
	vec3 painted = tint * (paper / bare);
	vec3 color = mix(paper, painted, laid * clamp(pigment, 0.0, 1.0));
	color *= 1.0 - 0.10 * pool;

	// The water: deeper from its bank out, the bank in the pen's ink, and
	// out at sea the shore drawn again, fainter each time.
	float wet = smoothstep(0.47, 0.53, water) * laid;
	color *= 1.0 - 0.12 * wet * (1.0 - smoothstep(0.5, 0.85, water));
	float gap = smoothstep(0.30, 0.42, value(px / 7.0 + 3.0));
	float echoes = 0.0;
	echoes += line(open, 0.60, 0.7) * 0.60 * gap;
	echoes += line(open, 0.74, 0.6) * 0.42 * smoothstep(0.36, 0.5, value(px / 8.0 + 31.0));
	echoes += line(open, 0.87, 0.6) * 0.28 * smoothstep(0.42, 0.56, value(px / 9.0 + 57.0));
	color = mix(color, SEA_INK, echoes * wet * smoothstep(0.55, 0.75, water));
	float bank = line(water, 0.5, 1.3) * laid;
	color = mix(color, mix(INK, SEA_INK, 0.35), bank * 0.85);

	// The roads: bare paper between two pen lines, broken where the hand
	// lifted.
	float way = smoothstep(0.36, 0.46, road) * laid;
	color = mix(color, paper * vec3(1.03, 1.02, 0.98), way * 0.82);
	float verge = line(road, 0.40, 0.8) * laid * smoothstep(0.26, 0.40, value(px / 6.0 + 71.0));
	color = mix(color, INK, verge * 0.55);

	if (plan) {
		// The floor, squared faintly in the pen, its walls' line heavier, and
		// the rock bare round it, hatched as far as the hand went.
		float hall = texture(masks, (cell + hand * 0.45) / cells).b;
		float inside = smoothstep(0.46, 0.54, hall);
		color = mix(paper, color, inside);
		vec2 square = abs(fract(cell + 0.5) - 0.5) * tile_px;
		color = mix(color, INK, (1.0 - smoothstep(0.3, 0.8, min(square.x, square.y))) * inside * laid * 0.10);
		float shade = texture(masks, (cell + hand * 0.45 - vec2(2.5, 3.5) / tile_px) / cells).b;
		color *= 1.0 - 0.14 * inside * laid * (1.0 - smoothstep(0.3, 0.6, shade));
		float reach = smooth_at(masks, cell + hand).b;
		float rough = step(0.05 + 0.10 * cloud(px / 6.0 + 21.0), reach) * (1.0 - inside) * laid;
		color = mix(color, INK, hatch(px) * rough * 0.62);
		color = mix(color, INK, line(hall, 0.5, 2.0) * laid * 0.95);
	}

	// The rim: a ruled border, its measure told off in dark and bare.
	if (out_by > 0.0 && !bound) {
		color = paper;
		float along = past.x > past.y ? px.y - page.y * 0.5 : px.x - page.x * 0.5;
		bool corner = past.x > 0.0 && past.y > 0.0;
		float dark = step(out_by, 1.0) + step(2.0, out_by) * step(out_by, 7.0) * (corner || fract(along / 48.0) < 0.5 ? 1.0 : 0.0);
		dark += step(2.0, out_by) * step(out_by, 3.0) + step(6.0, out_by) * step(out_by, 7.0);
		color = mix(color, INK, min(dark, 1.0) * 0.86);
	}

	COLOR = vec4(color, 1.0);
}
