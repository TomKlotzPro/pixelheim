shader_type canvas_item;
render_mode unshaded;
// The starlings over Greyhold (Starlings): a quad a bird and one for its
// shadow, each knowing only its number. The flock is a sheet drawn along the
// path its leader flies: a bird is so late behind it and so far aside, and the
// sheet turns about itself as it goes, so it spreads, thins to a dark line,
// folds where the path turns. At the end each lets go in its turn and goes
// down by one road behind the keep. Whole pixels, two tones.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"

uniform float seconds = 0.0;
uniform vec2 home = vec2(0.0);
// How much of the flock there is.
uniform float share = 1.0;

const float COME = 9.0;
const float ROOST = 50.0;
// Where they come from; where they gather before the end, over the yard, and
// where they go down: between the keep and its west tower, behind the wall
// that joins the two.
const vec2 FAR = vec2(-430.0, -210.0);
const vec2 YARD = vec2(530.0, 134.0);
const vec2 KEEP = vec2(565.5, 127.0);
// How high they fly, and how far off their shadows fall for that, at dusk.
const float HIGH = 74.0;
const vec2 SHADE_WAY = vec2(0.62, 1.5);
const vec3 DARK = vec3(0.1, 0.092, 0.13);
const vec3 PALER = vec3(0.21, 0.19, 0.25);

varying vec2 at;
varying flat float wings;
varying flat float shade;
varying flat float pale;

vec2 leader(float t) {
	return vec2(128.0 * sin(0.41 * t + 2.4) + 66.0 * sin(0.93 * t + 0.3), 58.0 * sin(0.66 * t + 1.9) + 30.0 * sin(1.27 * t + 0.4));
}

void vertex() {
	float number = VERTEX.x;
	float own = hash(vec2(number, 1.7));
	float die = hash(vec2(number, 5.3));
	float along = 0.5 * (hash(vec2(number, 9.1)) + hash(vec2(number, 13.9)));
	float across = (hash(vec2(number, 17.3)) + hash(vec2(number, 21.7)) + hash(vec2(number, 27.1))) / 1.5 - 1.0;
	float t = seconds - along * (1.6 + 0.5 * sin(0.37 * seconds + 0.5) + 1.5 * (1.0 - smoothstep(0.0, COME, seconds)));
	float last = smoothstep(ROOST - 9.0, ROOST - 1.0, t);
	vec2 bird = mix(home, YARD, last) + leader(t) * mix(1.0, 0.3, last) + (1.0 - smoothstep(0.0, COME, t)) * FAR;
	float turn = 0.95 * t + 2.4 * along;
	bird += vec2(cos(turn), 0.62 * sin(turn)) * (43.0 + 23.0 * sin(0.61 * t + 1.0)) * across;
	// Now and then a wing of it leaves, and comes back.
	float gone = own < 0.3 ? 70.0 * pow(clamp(sin(0.23 * t - 0.6), 0.0, 1.0), 2.0) : 0.0;
	bird += vec2(cos(0.8 * t), 0.55 * sin(0.8 * t)) * gone;
	bird += vec2(8.0 * die + 3.0 * sin(1.3 * seconds + die * 40.0), 7.0 * own + 2.0 * sin(1.7 * seconds + own * 40.0)) - 4.0;
	float into = clamp((seconds - ROOST - 5.5 * along - step(0.965, die) * (3.0 + 4.0 * own)) / 3.0, 0.0, 1.0);
	float left = 1.0 - into;
	bird = left * left * left * bird + 3.0 * left * left * into * (KEEP + vec2(-46.0, -62.0)) + 3.0 * left * into * into * (KEEP + vec2(1.0, -78.0))
			+ into * into * into * (KEEP + vec2(8.0 * own - 4.0, 16.0));
	bool down = into > 0.5 && bird.y > KEEP.y;
	vec2 corner = UV;
	shade = step(2.0, UV.x);
	corner.x -= 2.0 * shade;
	bird += shade * left * HIGH * SHADE_WAY;
	// Two beats of the wings; those that bank as a wave runs down the flock
	// show both wings, the others one.
	wings = step(0.5, fract(seconds * 5.5 + die * 7.0)) + 2.0 * step(0.1, sin(5.5 * (along - seconds * 0.33)));
	pale = step(0.75, own);
	at = corner * 3.0;
	VERTEX = down || hash(vec2(number, 31.3)) > share ? vec2(0.0) : floor(bird) + at - 1.0;
}

void fragment() {
	vec2 px = floor(at);
	bool up = mod(wings, 2.0) < 0.5;
	bool there = up ? px.y == (px.x == 1.0 ? 1.0 : 0.0) : px.y == 1.0;
	there = there && (px.x < 2.0 || wings > 1.5);
	if (shade > 0.5) {
		COLOR = vec4(to_canvas(vec3(0.05, 0.07, 0.12)), px.y == 1.0 && px.x < 2.0 ? veil(0.28) : 0.0);
	} else {
		COLOR = vec4(to_canvas(mix(DARK, PALER, pale)), there ? 1.0 : 0.0);
	}
}
