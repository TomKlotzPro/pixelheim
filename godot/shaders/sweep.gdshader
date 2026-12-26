shader_type canvas_item;
render_mode unshaded;
// What a swung blade leaves in the air (Sweep): a crescent on the world's own
// pixels, its head where the blade's tip is, a bright edge outside and the
// weapon's tones within; what the blade has left behind thins and frays into
// lines, and is gone.

#include "res://shaders/linear.gdshaderinc"

// The picture's side, in the world's pixels.
const float SIDE = 80.0;
// The tip is all the way round by this share of the sweep's life; its tail sets
// off at once and has caught up by the end.
const float THERE = 0.3;
// The crescent is broadest this far along from its tail.
const float BROAD = 0.72;
// How far up from the tail each row in from the edge frays.
const float FRAY[14] = float[14](0.0, 0.30, 0.10, 0.46, 0.22, 0.58, 0.36, 0.66, 0.5, 0.72, 0.6, 0.8, 0.7, 0.85);

// The tip's way about the middle, in degrees from the right, turning up: from
// and to; and how much of its width shows (a blow seen edge on is narrow).
uniform vec2 turn = vec2(138.0, -46.0);
uniform float seen = 1.0;
// How far along its way it is as the blow lands.
uniform float lands = 0.5;
uniform float radius = 24.0;
uniform float broad = 9.0;
// 0 as the blow lands, 1 once it is gone.
uniform float age = 0.0;
// Light to dark.
uniform vec3 edge = vec3(1.0);
uniform vec3 light = vec3(0.85);
uniform vec3 body = vec3(0.7);
uniform vec3 deep = vec3(0.5);

void fragment() {
	vec2 at = floor(UV * SIDE) + 0.5 - SIDE * 0.5;
	at.x /= seen;
	float in_from = radius - length(at);
	// How far along its way, 0 to 1; the turn is counted from where it starts.
	float span = turn.y - turn.x;
	float along = mod((degrees(atan(-at.y, at.x)) - turn.x) * sign(span), 360.0) / abs(span);
	float reached = min(1.0, age / THERE);
	float head = mix(lands, 1.0, 1.0 - (1.0 - reached) * (1.0 - reached));
	float tail = 1.08 * pow(age, 1.25);
	float left = (along - tail) / max(head - tail, 0.001);
	float shape = left < BROAD ? pow(max(left, 0.0) / BROAD, 0.8) : 1.0 - (left - BROAD) / (1.0 - BROAD) * 0.35;
	float thick = broad * shape * (1.0 - 0.35 * age - 0.5 * age * age * age);
	float frays = FRAY[clamp(int(in_from), 0, 13)] * (0.5 + 0.55 * age);
	if (tail >= head || along > head || left < frays || in_from < 0.0 || in_from >= thick) {
		discard;
	}
	int tone = in_from < 1.6 + 1.8 * left ? 0 : in_from < thick * 0.66 ? 1 : 2;
	tone += left < 0.35 ? 1 : 0;
	vec3 paint = tone == 0 ? edge : tone == 1 ? light : tone == 2 ? body : deep;
	COLOR = vec4(to_canvas(paint), 1.0);
}
