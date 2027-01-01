shader_type canvas_item;
render_mode unshaded;
// A face of rock by lamplight (MineScreen): its picture says which facet each pixel is of, what it is
// made of and how light of itself (mine_faces.py), `facets` where each facet is and which way it looks,
// `ramps` the eight tones of each matter. A facet takes the lamp whole, in one flat tone, so the rock
// turns as the light goes by. `cut` says which pieces come away: each is drawn by itself, moved by
// `off`, and behind them is the niche, the same rock seen from its far end, deeper and full of ore.

#include "res://shaders/linear.gdshaderinc"

uniform sampler2D facets : filter_nearest, repeat_disable;
uniform sampler2D ramps : filter_nearest, repeat_disable;
uniform sampler2D cut : filter_nearest, repeat_disable;
// Which rock, as mine_faces.py has them in order.
uniform int rock = 0;
// -1 the niche, 0 what stays, 1 and on a piece that comes away.
uniform int piece = 0;
// Whether anything is cut yet.
uniform bool open = false;
uniform vec2 lamp = vec2(200.0, 100.0);
uniform float reach = 170.0;
uniform float glow = 1.0;
uniform vec2 off = vec2(0.0);

const ivec2 SIZE = ivec2(427, 240);
const int GAP = 1;
const int ORE = 2;
const int OAK = 4;

int cut_at(ivec2 at) {
	return open && at.x >= 0 && at.y >= 0 && at.x < SIZE.x && at.y < SIZE.y ? int(texelFetch(cut, at, 0).r * 255.0 + 0.5) : 0;
}

void fragment() {
	ivec2 at = ivec2(floor(UV * vec2(SIZE)));
	int gone = cut_at(at);
	ivec2 from = piece < 0 ? ivec2(SIZE.x - 1 - at.x, 20 + (at.y + 61) % 172) : at;
	vec3 told = floor(to_display(texelFetch(TEXTURE, from, 0).rgb) * 255.0 + 0.5);
	int facet = int(told.r) + int(told.g) * 256;
	int matter = int(told.b) / 32;
	float own = float((int(told.b) % 32) / 4);
	ivec2 row = ivec2((facet % 256) * 2, rock * 8 + facet / 256);
	vec2 middle = floor(texelFetch(facets, row, 0).rg * 255.0 + 0.5) * vec2(2.0, 1.0);
	vec2 slope = (floor(texelFetch(facets, row + ivec2(1, 0), 0).rg * 255.0 + 0.5) - 128.0) / 60.0;
	// A crack, a beam, the floor: too long to be one tone, it takes the light by steps of its own.
	if (matter == GAP || matter == OAK || matter == 5) {
		middle = floor(vec2(from) / vec2(6.0, 4.0)) * vec2(6.0, 4.0) + vec2(3.0, 2.0);
	}
	vec2 light_at = lamp - off;
	if (piece < 0) {
		light_at = vec2(float(SIZE.x - 1) - lamp.x, lamp.y + float(from.y - at.y));
		if (matter != GAP && fract(float(facet) * 0.381) < 0.3) {
			matter = ORE;
		}
		own -= 1.0;
	}
	vec2 to = (light_at - middle) * vec2(1.0, 1.15);
	float near = sqrt(clamp(1.0 - length(to) / reach, 0.0, 1.0)) * glow;
	vec3 looks = normalize(vec3(slope, 1.0));
	float lit = clamp(dot(looks, normalize(vec3(to, 52.0))), 0.0, 1.0);
	float sky = clamp(dot(looks, normalize(vec3(-0.5, -0.62, 0.6))), 0.0, 1.0);
	float level = (own - 3.0) * 0.8 + 0.6 + sky * 1.7 + lit * near * 5.9;
	// What came away has edges of its own, lit above and dark below; the niche lies in the shade
	// of its lip.
	if (piece > 0) {
		if (cut_at(at - ivec2(0, 1)) != piece || cut_at(at - ivec2(0, 2)) != piece) {
			level = max(level + 2.0, 4.0);
		} else if (cut_at(at - ivec2(2, 0)) != piece) {
			level += 1.5;
		} else if (cut_at(at + ivec2(0, 2)) != piece || cut_at(at + ivec2(1, 0)) != piece) {
			level = 0.0;
		}
	} else if (piece < 0) {
		for (int i = 1; i < 10; i++) {
			if (cut_at(at - ivec2(0, i)) == 0 || (i < 5 && cut_at(at - ivec2(i, 0)) == 0)) {
				level -= 3.5 - float(i / 3);
				break;
			}
		}
	}
	int tone = int(clamp(floor(level), 0.0, 7.0));
	COLOR = vec4(to_canvas(texelFetch(ramps, ivec2(tone, rock * 6 + matter), 0).rgb), piece < 0 ? step(0.5, float(gone)) : gone == piece ? 1.0 : 0.0);
}
