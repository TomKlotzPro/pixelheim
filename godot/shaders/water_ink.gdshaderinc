// How our water is inked, a river's (inland_water.gdshaderinc) and a cave's
// (dungeon.gdshader) alike: flat tones that meet in level strokes, and long
// level strokes of light on them. Its shader has its world_time, its noise
// (noise.gdshaderinc) and its BANK_FACE, how high its bank stands over it.

const vec2 STROKES = vec2(23.0, 3.0);

// The water's ink at `w` (whole pixels, moving with the current), `d` pixels
// out from its bank, `deep` 0 to 1. Its streaks are a pixel tall: where two
// tones meet they meet in level strokes, never in a dither.
int water_tone(vec2 w, float d, float deep) {
	// The quickest of the three is a noise along its own row alone.
	vec2 dash = vec2(floor(w.x / 7.0), w.y + 3.1);
	float ragged = mix(hash(dash), hash(dash + vec2(1.0, 0.0)), smoothstep(0.0, 1.0, fract(w.x / 7.0)));
	float drift = 0.5 * value_noise(w / vec2(46.0, 9.0) + 51.3) + 0.3 * value_noise(w / vec2(17.0, 3.0) + 7.7) + 0.2 * ragged;
	if (d < BANK_FACE * 1.5 + 5.0 && drift > 0.36) {
		if (d < BANK_FACE * 1.5 + 5.0 * value_noise(w / vec2(9.0, 2.0) + 5.6)) {
			return 3;
		}
	}
	return drift > 0.53 + 0.12 * deep ? 3 : (drift < 0.28 + 0.15 * deep ? 1 : 2);
}

// A long level stroke of light on the water at `w` (moving with the
// current): 0 none, 1 light, 2 its bright heart, 3 white. They lie in
// families, and each lengthens, holds and thins away in its own time.
int water_stroke(vec2 w) {
	float lane = floor(w.y / STROKES.y);
	if (w.y - lane * STROKES.y != floor(hash(vec2(lane, 2.7)) * STROKES.y)) {
		return 0;
	}
	float along = w.x + floor(hash(vec2(lane, 9.1)) * 97.0);
	vec2 id = vec2(floor(along / STROKES.x), lane);
	if (value_noise(vec2(id.x * STROKES.x, w.y) / vec2(58.0, 15.0) + 8.4) < 0.56) {
		return 0;
	}
	float life = smoothstep(-0.4, 0.5, sin(world_time * (0.4 + 0.5 * hash(id + 1.3)) + hash(id) * TAU));
	float most = 4.0 + floor(hash(id + 4.4) * 9.0);
	float half_long = floor(most * life * 0.5);
	float off = along - id.x * STROKES.x - floor(STROKES.x * 0.5) - floor((hash(id + 7.7) - 0.5) * (STROKES.x - most));
	if (off < -half_long || off >= half_long) {
		return 0;
	}
	float pick = hash(id + 5.9);
	return abs(off + 0.5) < half_long - 1.0 ? (pick > 0.9 ? 3 : (pick > 0.62 ? 2 : 1)) : 1;
}
