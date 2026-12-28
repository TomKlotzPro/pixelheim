shader_type canvas_item;
render_mode unshaded;
// Somebody who was here once (WatchFloor): their shape in lamplight, coming
// and going a pixel at a time, never quite all there.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"

global uniform float world_time;
uniform float there = 0.0;

const vec3 LOW = vec3(0.34, 0.15, 0.13);
const vec3 HIGH = vec3(0.90, 0.68, 0.36);

void fragment() {
	vec3 c = to_display(COLOR.rgb);
	float light = smoothstep(0.1, 0.9, dot(c, vec3(0.3, 0.55, 0.15)));
	vec2 px = floor(UV / TEXTURE_PIXEL_SIZE);
	COLOR.rgb = to_canvas(mix(LOW, HIGH, floor(light * 5.0 + 0.5) / 5.0));
	COLOR.a *= 0.86 * step(hash(px + floor(world_time * 4.0) * 7.0) * 0.35 + hash(px) * 0.65, there * 0.93);
}
