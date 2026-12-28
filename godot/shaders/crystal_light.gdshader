shader_type canvas_item;
render_mode unshaded;
// The light inside a crystal (SingingCrystals), over its dark drawing: up
// from its foot as it's woken, brighter for a moment each time it sounds. A
// dark one has a glint now and then.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"

global uniform float world_time;
uniform float glow = 0.0;
uniform float flash = 0.0;
uniform float tall = 60.0;

varying vec2 from_foot;

void vertex() {
	from_foot = VERTEX;
}

void fragment() {
	vec2 px = floor(from_foot);
	vec3 c = to_display(COLOR.rgb);
	float light = dot(c, vec3(0.3, 0.55, 0.15));
	float ahead = glow * 1.3 + 0.001 - clamp(-px.y / tall, 0.0, 1.0) - 0.22 * hash(floor(px / 2.0)) - step(glow, 0.0);
	float glint = step(0.997, hash(px + floor(world_time * 4.0) * vec2(13.0, 7.0))) * step(0.55, light);
	c *= 0.8 + 0.22 * flash;
	c += vec3(0.25) * step(ahead, 0.07) * step(glow, 0.99);
	COLOR.rgb = to_canvas(mix(c, vec3(0.94, 0.97, 1.0), glint * 0.8));
	COLOR.a *= max(step(0.0, ahead), glint);
}
