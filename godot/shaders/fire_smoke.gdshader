shader_type canvas_item;
// The smoke off a chimney (PIX-327, PIX-523), as our own hand draws it: puffs
// born in the pot's mouth, billowing out to either side as they climb, then
// drawing in until the last of them are dots and gone, never a see-through
// rag. Each is a solid round in whole art pixels and three tones of one light,
// the side facing up and left pale, and takes the air's colour as it climbs.
// It leans downwind, moves in steps, is lit as the world is and held still
// with the clock under Reduce motion. A cottage's thread is small (`swell`:
// they and their lean), a forge's darker (`soot`), a wet ruin's paler (under
// 0), all toned by the hour (global `sun`): gold on the side of a low sun,
// pale blue under the moon. A burning house's is shaders/fire_plume.gdshader.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/plain_light.gdshaderinc"
#include "res://shaders/see_through.gdshaderinc"

global uniform float world_time;
global uniform float world_wind;
global uniform vec4 sun;
// The quad's size, the mouth the smoke rises from in it (pixels), the room
// above the plume's top for a puff's round top (PIX-523), and a seed so no two
// chimneys smoke alike.
uniform vec2 size = vec2(84.0, 68.0);
uniform vec2 source = vec2(12.0, 66.0);
uniform float head = 10.0;
uniform float seed = 0.0;
uniform float swell = 1.0;
uniform float soot = 0.0;
// How much the fire it comes off lights its belly by night (a furnace's).
uniform float under = 0.0;
const int PUFFS = 13;
// Steps a second; how long a puff takes to climb the plume (seconds).
const float STEPS = 8.0;
const float CLIMB = 6.0;
// A puff as it is born and what it swells by, in pixels; the share of its
// climb it swells for, and the one it starts to draw in at.
const float BORN = 1.3;
const float SWELLS = 4.4;
const float GROWN = 0.45;
const float WANES = 0.55;
// Where the light is from (up, left and towards us), and how much of it makes
// a pixel its lit tone or its shade.
const vec3 LIT_FROM = vec3(-0.58, -0.66, 0.48);
const float LIT = 0.67;
const float SHADED = 0.0;
// Its lit side, its body and its shade: a hearth's, and a forge's. The air's.
const vec3 PALE[3] = {vec3(0.965, 0.937, 0.902), vec3(0.839, 0.808, 0.839), vec3(0.663, 0.631, 0.722)};
const vec3 SOOT[3] = {vec3(0.655, 0.624, 0.682), vec3(0.467, 0.439, 0.498), vec3(0.329, 0.306, 0.4)};
const vec3 AIR = vec3(0.62, 0.62, 0.74);
const vec3 GOLD = vec3(1.0, 0.8, 0.52);
const vec3 BY_MOON = vec3(0.88, 0.9, 0.92);
// What a fire under it makes of its belly, its sides and its top.
const vec3 FROM_BELOW = vec3(-0.25, 0.85, 0.46);
const vec3 BELLY[3] = {vec3(1.0, 0.706, 0.33), vec3(0.87, 0.45, 0.25), vec3(0.56, 0.27, 0.3)};

float hash(float n) {
	return fract(sin(n * 127.1 + seed * 311.7) * 43758.5453);
}

varying vec2 canvas_pos;

void vertex() {
	canvas_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 px = floor(UV * size) + 0.5;
	float t = floor(world_time * STEPS) / STEPS;
	float nearest = 0.0;
	float light = 0.0;
	float climbed = 0.0;
	float under_lit = 0.0;
	for (int i = 0; i < PUFFS; i++) {
		float clock = t / CLIMB + float(i) / float(PUFFS);
		float life = fract(clock);
		// Its own number, from its birth to its end.
		float n = mod(float(i) + floor(clock) * float(PUFFS), 997.0);
		float wanes = max((life - WANES) / (1.0 - WANES), 0.0);
		float radius = (BORN + SWELLS * pow(min(life / GROWN, 1.0), 0.7) * (0.55 + 0.75 * hash(n * 3.1))) * (1.0 - pow(wanes, 1.5)) * swell;
		radius = floor(radius * 2.0 + 0.5) / 2.0;
		if (radius < 1.0) {
			continue;
		}
		// Billowing out to one side, then to the other, further as it wanes.
		float side = (mod(n, 2.0) * 2.0 - 1.0) * (0.1 + 0.8 * hash(n * 5.3));
		float lean = ((4.0 + 30.0 * world_wind) * pow(life, 1.6) + sin(life * 6.0 + t * 0.6) * 2.2 * life) * swell;
		vec2 middle = vec2(source.x + lean + side * radius * (0.55 + 0.9 * wanes), source.y - 1.0 - (source.y - head - 1.0) * pow(life, 0.92));
		// On the art's pixels: a round is the same round all the way up.
		middle = floor(middle) + 0.5 * mod(radius * 2.0, 2.0);
		vec2 off = (px - middle) / radius;
		float far = dot(off, off);
		float up = sqrt(max(1.0 - far, 0.0));
		float front = up * radius + (1.0 - life) * 3.0 + 0.01;
		if (far <= 1.0 && front > nearest) {
			nearest = front;
			light = dot(vec3(off, up), LIT_FROM);
			climbed = life;
			under_lit = dot(vec3(off, up), FROM_BELOW);
		}
	}
	int tone = light > LIT ? 0 : (light > SHADED ? 1 : 2);
	vec3 smoke = mix(PALE[tone], SOOT[tone], max(soot, 0.0));
	smoke = mix(smoke, vec3(1.0), 0.6 * max(-soot, 0.0));
	smoke = mix(smoke, AIR, 0.55 * climbed);
	float low = smoothstep(0.6, 1.4, length(sun.xy)) * step(0.001, sun.z) * (1.0 - sun.w);
	smoke = mix(smoke, smoke * GOLD * 1.25, low * (tone == 0 ? 0.9 : 0.35));
	smoke = mix(smoke, BY_MOON * 1.1 * dot(smoke, vec3(1.0)) / dot(PALE[1], vec3(1.0)), 0.75 * clamp(sun.w, 0.0, 1.0));
	// Whoever stands there is before it: a tent's hid the hero's face.
	bool there = nearest > 0.0 && seen_at(floor(canvas_pos - seen_from.xy)).a < 0.1;
	COLOR = vec4(to_canvas(smoke), there ? 1.0 : 0.0);
	// (Over the night's own dark, which is laid on it after this.)
	vec3 fire = BELLY[under_lit > 0.72 ? 0 : (under_lit > 0.1 ? 1 : 2)];
	float lit = under * world_tone.w * clamp(1.25 - 1.5 * climbed, 0.0, 1.0);
	COLOR.rgb = mix(COLOR.rgb, to_canvas(fire) / max(to_canvas(world_tone.rgb), vec3(0.05)), lit);
}
