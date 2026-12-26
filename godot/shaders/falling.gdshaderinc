// What falls through the air, drawn in whole pixels of the world: the rain
// of the open country (atmosphere.gdshader), and the rain and the snow round
// a room (room_dusk.gdshader). After wind.gdshaderinc, whose clock it reads.

float throw(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

// Whether one of a sheet of falling drops passes the world's pixel `px`: one
// to a column `size.x` wide and `size.y` tall, a streak `tall` pixels long and
// one wide, `share` of them, all leaning `lean` pixels to each one down.
float falling(vec2 px, vec2 size, float tall, float speed, float lean, float share) {
	float across = floor(px.x - px.y * lean);
	float column = floor(across / size.x);
	float down = px.y - floor(world_time * speed) + floor(throw(vec2(column, size.x)) * 512.0);
	vec2 own = vec2(column, floor(down / size.y));
	return step(throw(own), share) * step(mod(down, size.y), tall)
		* (1.0 - step(0.5, abs(across - column * size.x - floor(throw(own.yx + 7.3) * size.x))));
}

// How hard it rains on `px`, 0..1, a storm's `gale` driving it: in two
// sheets, the far one finer.
float raining(vec2 px, float gale) {
	float lean = mix(0.2, 0.55, gale);
	float drops = 0.5 * falling(px, vec2(7.0, 40.0), 4.0 + 3.0 * gale, 230.0 + 90.0 * gale, lean, 0.5 + 0.4 * gale);
	return max(drops, falling(px, vec2(13.0, 66.0), 7.0 + 6.0 * gale, 320.0 + 120.0 * gale, lean, 0.45 + 0.5 * gale));
}
