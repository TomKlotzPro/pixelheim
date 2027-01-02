shader_type canvas_item;
// The haze round the Offing (features/boat): a bank of it on the sea past where one may
// sail, heaped in flat tones on whole art pixels, its edge drawn out level and drifting,
// with thinner veils of it before the bank. Lit by the hour like everything else.

#include "res://shaders/linear.gdshaderinc"

global uniform float world_time;
// In cells of the Offing, as all here: where this rectangle lies, the open sea inside
// it, and the way in from the bay. (x, y, width, height)
uniform vec4 lies;
uniform vec4 open_sea;
uniform vec4 way_in;
// Where it draws back for the turtle: her middle and how far round her, across (half as
// much again up and down).
uniform vec3 parted = vec3(0.0, 0.0, -999.0);

const vec3 TONES[4] = { vec3(0.66, 0.77, 0.83), vec3(0.76, 0.85, 0.88), vec3(0.86, 0.92, 0.92), vec3(0.95, 0.97, 0.94) };

// How far outside `box` the cell `at` is, in cells; less than nothing within.
float outside(vec2 at, vec4 box) {
	vec2 off = abs(at - box.xy - box.zw * 0.5) - box.zw * 0.5;
	return length(max(off, 0.0)) + min(max(off.x, off.y), 0.0);
}

float dice(vec2 at) {
	vec3 p = fract(vec3(at.xyx) * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

// -0.5 to 0.5, eased from one place to the next.
float drift(vec2 at) {
	vec2 cell = floor(at);
	vec2 in_ = at - cell;
	in_ = in_ * in_ * (3.0 - 2.0 * in_);
	return mix(mix(dice(cell), dice(cell + vec2(1, 0)), in_.x), mix(dice(cell + vec2(0, 1)), dice(cell + vec2(1, 1)), in_.x), in_.y) - 0.5;
}

void fragment() {
	vec2 cell = lies.xy + UV * lies.zw;
	vec2 art = floor(cell * 16.0);
	float far = min(outside(art / 16.0, open_sea), outside(art / 16.0, way_in));
	far = min(far, length((art / 16.0 - parted.xy) * vec2(1.0, 1.5)) - parted.z);
	// The open sea, which no veil comes as far in over: nothing to work out.
	if (far < -7.0) {
		discard;
	}
	// Heaps of it, and on them level strokes, each as long as it likes.
	float heaped = drift(art / vec2(97.0, 61.0) + world_time * 0.02) * 7.0 + drift(art / vec2(37.0, 21.0) - world_time * 0.03) * 3.0;
	float stroke = drift(vec2((art.x + world_time * 3.0) / 34.0, floor(art.y / 3.0) * 7.3)) * 1.6;
	float bank = far + heaped + stroke;
	float veil = far + 2.0 + drift(art / vec2(131.0, 47.0) + 9.0 - world_time * 0.04) * 7.0 + stroke * 1.6;
	if (bank > 0.0) {
		COLOR = vec4(TONES[bank > 4.5 ? 3 : bank > 2.4 ? 2 : bank > 0.9 ? 1 : 0], bank > 0.9 ? 1.0 : 0.85);
	} else {
		COLOR = vec4(TONES[2], veil > 2.0 ? 0.42 : veil > 0.0 ? 0.2 : 0.0);
	}
	COLOR.rgb = to_canvas(COLOR.rgb);
}
