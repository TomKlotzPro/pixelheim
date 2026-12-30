shader_type canvas_item;
render_mode unshaded;
// A frozen fall's ice with the hour behind it (FrozenFall): the drawing's own
// tones in the sky's light, and behind them the water that still runs, seen
// as threads of light going down, each at its own pace.

#include "res://shaders/linear.gdshaderinc"
#include "res://shaders/noise.gdshaderinc"

global uniform float world_time;
uniform vec3 sky = vec3(1.0);
// Whether water runs behind it: 1, or 0 in the ice on the floor.
uniform float runs = 0.0;

varying vec2 from_foot;

void vertex() {
	from_foot = VERTEX;
}

void fragment() {
	vec2 px = floor(from_foot);
	vec3 c = to_display(COLOR.rgb);
	// It wanders a little on its way.
	float along = floor((px.x + floor(1.6 * sin(px.y * 0.11 + 1.0) + 0.5)) / 2.0);
	float dice = hash(vec2(along, 4.0));
	float down = fract((px.y - world_time * mix(26.0, 54.0, hash(vec2(along, 9.0)))) / mix(46.0, 90.0, dice) + dice * 7.0);
	float wet = runs > 0.5 && dice > 0.55 && c.b > 0.6 ? (down > 0.93 ? 0.16 : (down > 0.8 ? 0.08 : 0.0)) : 0.0;
	// A low sun warms the ice itself: gold through its blue came out green.
	c = mix(c, vec3(dot(c, vec3(0.3, 0.5, 0.2))), 0.7 * clamp(sky.r - sky.b, 0.0, 1.0));
	COLOR.rgb = to_canvas((c + wet) * sky);
}
