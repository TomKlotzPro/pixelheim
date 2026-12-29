shader_type canvas_item;
render_mode unshaded;
// The Deepwood's foxfire (FoxfireFloor): a quad a clump, whose corners all
// stand on its foot, from which come its dice and its lateness. It wakes as
// the marks of whoever walked by reach it, goes out slowly, and is held awake
// by the light that runs on from a hero standing still. The clump as it shines
// (its picture's second frame), in three tones, over a pool of its light on
// the moss; its threads show from its foot outwards, and some run with no
// clump over them. Whole pixels.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"

uniform float seconds = 0.0;
// How many can be woken, 0..1; how lit they all are with Reduce motion, else
// 0; and how hard it rains.
uniform float share = 0.0;
uniform float steady = 0.0;
uniform float rain = 0.0;
// Where somebody trod: x, y, when, and how far it is felt.
uniform vec4 marks[28];
// The light that runs on: from where, how far by now, how strong.
uniform vec4 bloom = vec4(0.0);
// Where each kind's bonnets, lit, are in the sheet (under 0: it has none), and
// its threads; how big a picture is, and where its foot is in it.
uniform vec4 pieces[10];
uniform vec2 size = vec2(40.0, 24.0);
uniform vec2 foot = vec2(20.0, 17.0);

const float SPEED = 170.0;
const vec2 POOL = vec2(48.0, 32.0);
const vec3 MOSS = vec3(0.26, 0.86, 0.74);
const vec3 EMBER = vec3(0.1, 0.36, 0.4);

varying flat float lit;
varying flat float die;
varying flat vec4 piece;
varying vec2 at;

// How lit one is, `since` it was woken: up at once, held, let go slowly.
float wake(float since) {
	return smoothstep(0.0, 0.2, since) * (1.0 - smoothstep(0.9 + die, 3.8 + die, since));
}

void vertex() {
	vec2 place = VERTEX;
	vec2 says = floor(UV * 0.5);
	vec2 corner = UV - says * 2.0;
	piece = pieces[int(says.x)];
	die = hash(place);
	float own = hash(place.yx + 17.3);
	lit = steady;
	for (int i = 0; i < 28; i++) {
		vec2 off = (place - marks[i].xy) * vec2(1.0, 1.25);
		float far = length(off);
		if (marks[i].w > 0.0 && far < marks[i].w) {
			lit = max(lit, wake(seconds - marks[i].z - far / SPEED - 0.12 * own) * (1.0 - 0.55 * smoothstep(marks[i].w * 0.4, marks[i].w, far)));
		}
	}
	// The light that runs on comes in a crest, not a ruled one, and breathes
	// once it is there.
	float since = bloom.z - distance(place, bloom.xy) - 26.0 * sin(place.y * 0.05) - 18.0 * sin(place.x * 0.061 + place.y * 0.03) - 24.0 * own;
	lit = max(lit, bloom.w * smoothstep(0.0, 26.0, since) * (0.82 + 0.16 * sin(seconds * (0.7 + 0.5 * own) + die * 40.0) + 0.5 * (1.0 - smoothstep(26.0, 110.0, since))));
	// A few never sleep, and a drop wakes one.
	lit = max(lit, (1.0 - steady) * step(0.9, own) * (0.3 + 0.12 * sin(seconds * 0.8 + die * 40.0)));
	lit = max(lit, rain * wake(mod(seconds + die * 11.0, 5.0 + 6.0 * own)));
	lit *= smoothstep(die * 0.7, die * 0.7 + 0.3, share);
	at = corner * POOL;
	VERTEX = lit < 0.04 ? place : place + at - vec2(POOL.x * 0.5, POOL.y * 0.62);
}

void fragment() {
	vec2 px = floor(at);
	vec2 off = (px + 0.5 - POOL * 0.5) / (POOL * 0.5);
	float pool = max(1.0 - dot(off, off), 0.0);
	vec4 shown = vec4(MOSS, pool * pool * 0.34 * lit);
	vec2 on = px - vec2(POOL.x * 0.5, floor(POOL.y * 0.62)) + foot;
	if (min(on.x, on.y) >= 0.0 && on.x < size.x && on.y < size.y) {
		vec4 bonnet = piece.x < 0.0 ? vec4(0.0) : texelFetch(TEXTURE, ivec2(piece.xy + on), 0);
		vec4 thread = texelFetch(TEXTURE, ivec2(piece.zw + on), 0);
		float tone = lit > 0.7 ? 1.0 : (lit > 0.36 ? 0.66 : 0.34);
		if (bonnet.a > 0.5) {
			shown = vec4(mix(EMBER, bonnet.rgb, tone), 1.0);
		} else if (thread.a > 0.5 && lit > 0.12 + 0.03 * length(on - foot)) {
			shown = vec4(mix(EMBER, thread.rgb, tone), 0.5 + 0.4 * tone);
		}
	}
	COLOR = vec4(to_canvas(shown.rgb), haze(shown.a));
}
