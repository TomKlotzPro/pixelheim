// The sea and its beaches (Saltmere's), in the paintbox: from the same mask
// as the rock (cliffs.gdshaderinc: its green the sea's cells, its blue how
// deep they are), read some way round each pixel, so a beach runs in one long
// line off its cells' stair, wandered by a slow noise and always on their
// land's side. Two lines of surf come in on it: one breaking a way out, one
// run up the sand, thinning out and drawing back over wet sand. Past them the
// shallows, the sea and the deep in flat tones that meet in level strokes, a
// long swell going over all three. By rock the sea stands at its foot and
// slaps it. Then the sand: wet as far as the wash runs, a line of weed where
// the last tide stopped, combed by the wind in a few places, a shell here and
// there.
//
// Included by region_tint.gdshader after cliffs.gdshaderinc.

uniform bool sea_life = false;

// What sea_at made of a pixel: nothing, the sea, or its beach.
const int SEA_NONE = 0;
const int SEA_WATER = 1;
const int SEA_BEACH = 2;

// Where the water lies at rest, in pixels in over the land's cells, how far
// its line wanders either way and over how many pixels.
const float SEA_REST = 3.0;
const float SEA_WANDER = 2.0;
const float SEA_BENDS = 33.0;
// The wash (PIX-532): a wave a beat (SWELL_SPEED), each stretch of shore
// SWELL_LATE sooner or later over SWELL_BENDS pixels. It breaks SURF_FROM
// pixels out and comes in over one beat; over the next it runs RUN_UP pixels
// up the sand by RUN_IN of it and draws back over the rest.
const float SWELL_SPEED = 1.1;
const float SWELL_LATE = 2.0;
const float SWELL_BENDS = 56.0;
const float SURF_FROM = 12.0;
const float RUN_UP = 6.0;
const float RUN_IN = 0.3;
// A storm whitens every shore (STORM_SURF a wind above 1).
const float STORM_SURF = 0.5;
// How far up the beach the weed lies, and how far the sea draws the land.
const float WEED_AT = 9.0;
const float BEACH = 13.0;
// The swell: this many pixels from crest to crest, so many crests a second,
// and how far along one a crest holds.
const float ROLL = 27.0;
const float ROLL_PACE = 0.09;
const float ROLL_LONG = 46.0;
// A pier's posts: one each POST_EVERY pixels under each side, a half-gap
// from the cell's ends so no ring is cut there. A post froths only near its
// swell's top (past POST_PEAK), and on each swell only some do (POST_QUIET
// of them stay still): a broken arc POST_RING round, POST_LIFT more with
// the wind at the top. All of them at once read as a ruled row of beads.
const float POST_EVERY = 8.0;
const float POST_PEAK = 0.6;
const float POST_QUIET = 0.5;
const float POST_RING = 2.0;
const float POST_LIFT = 1.5;
// The lighthouse's beam (PIX-521, Beacon): its lantern in the canvas (xy),
// the angle it points (z) and its reach (w: 0, none). Where it passes the
// sea's glints answer: BEACON_GLINTS times as many catch the light, warm.
global uniform vec4 beacon;
const float BEACON_HALF = 0.21;
const float BEACON_GLINTS = 14.0;

// How squarely the beam falls on canvas pixel `at`, 0 (off it) to 1.
float beacon_on(vec2 at) {
	if (beacon.w <= 0.0) {
		return 0.0;
	}
	vec2 to = at - beacon.xy;
	float far = length(to) / beacon.w;
	if (far >= 1.0) {
		return 0.0;
	}
	float off = abs(mod(atan(to.y, to.x) - beacon.z + PI, TAU) - PI);
	return (1.0 - smoothstep(0.0, BEACON_HALF, off)) * (1.0 - far);
}

// The swell's beat at `px` (plane pixels): one wash a TAU, each stretch of
// shore a little sooner or later than the next.
float wash_beat(vec2 px) {
	return world_time * SWELL_SPEED + (value_noise(px / SWELL_BENDS) - 0.5) * 2.0 * SWELL_LATE;
}

// The sea round a pier's posts (PIX-532): now and then, near the top of its
// own swell, a post froths, a broken arc on the water's side, white at its
// height; a different few on each swell, most of them still.
bool pier_posts(vec2 px, vec2 local_px) {
	ivec2 cell = ivec2(floor(local_px / CELL));
	vec2 into = local_px - vec2(cell) * CELL;
	for (int side = 0; side < 4; side++) {
		ivec2 toward = side == 0 ? ivec2(-1, 0) : (side == 1 ? ivec2(1, 0) : (side == 2 ? ivec2(0, -1) : ivec2(0, 1)));
		if (!span_at(cell + toward)) {
			continue;
		}
		float edge = toward.x < 0 ? into.x : (toward.x > 0 ? CELL - into.x : (toward.y < 0 ? into.y : CELL - into.y));
		float along = toward.x != 0 ? into.y : into.x;
		float off = mod(along, POST_EVERY) - POST_EVERY * 0.5;
		float post = floor(along / POST_EVERY) + dot(vec2(cell), vec2(7.1, 3.3)) + float(side) * 1.7;
		float phase = wash_beat(px) + hash(vec2(post, 4.2)) * TAU;
		// Which swell this is turns over while the post is still (sin 0,
		// under POST_PEAK), never while it froths.
		if (hash(vec2(post, floor(phase / TAU))) < POST_QUIET) {
			continue;
		}
		float rise = (sin(phase) - POST_PEAK) / (1.0 - POST_PEAK);
		float reach = POST_RING + POST_LIFT * clamp(world_wind, 0.0, 1.0) * rise;
		if (rise > 0.0 && abs(length(vec2(off, edge)) - reach) < 0.5 && hash(floor(px) + floor(phase * 2.0)) > 0.35) {
			return true;
		}
	}
	return false;
}

// Dry sand at the plane pixel `px`: broad flat tones, the wind's combing on
// some of it, a shell or a pebble in a few places.
vec3 sand_at(vec2 px) {
	vec2 place = floor(px / vec2(26.0, 19.0));
	float found = hash(place + 5.3);
	if (found > 0.8) {
		vec2 off = px - place * vec2(26.0, 19.0) - vec2(5.0) - floor(vec2(hash(place + 1.1), hash(place + 8.9)) * vec2(15.0, 9.0));
		if (abs(off.x) <= 2.0 && off.y >= -1.0 && off.y <= 2.0) {
			if (found > 0.94) {
				// A scallop, its ribs from its foot.
				if (off.y < 2.0 && abs(off.x) <= (off.y < 0.0 ? 1.0 : 2.0)) {
					return INK_PETAL[off.y > 0.0 ? 1 : (abs(off.x) == 1.0 ? 2 : 3)];
				}
				if (off.y == 2.0 && off.x == 0.0) {
					return INK_PETAL[1];
				}
			} else if (found > 0.87) {
				if (abs(off.x) <= 1.0 && off.y >= 0.0 && off.y < 2.0) {
					return INK_STONE[off.y > 0.0 ? 2 : (off.x < 0.0 ? 5 : 4)];
				}
			} else if (off.y == 0.0 && off.x <= 0.0) {
				return INK_PLASTER[off.x < -1.0 ? 5 : 3];
			}
			if (off.y == 2.0 && abs(off.x) <= 1.0) {
				return INK_SAND[2];
			}
		}
	}
	float broad = value_noise(px / vec2(61.0, 37.0) + 8.8);
	int tone = broad > 0.62 ? 4 : 3;
	float combed = value_noise(px / vec2(47.0, 31.0) + 41.3) - 0.56;
	if (combed > 0.0) {
		float line = px.y + 2.2 * sin(px.x * 0.13 + value_noise(px / 23.0) * 6.0);
		float row = floor(line / 5.0);
		float into = floor(line - row * 5.0);
		// Each furrow starts and ends where it likes near the patch's edge.
		if (combed > 0.12 * hash(vec2(row, floor((px.x + row * 7.0) / 11.0)))) {
			tone = into < 1.0 ? 2 : (into < 2.0 ? 4 : tone);
		}
	} else if (hash(floor(px / vec2(2.0, 1.0)) + 0.9) > 0.988) {
		tone -= 1;
	}
	return INK_SAND[tone];
}

// The sea's ink at the plane pixel `px`, `shore` pixels out from the water's
// line at rest, `deep` 0 (the shallows) to 1.
int sea_tone(vec2 px, float shore, float deep) {
	// Level strokes where two depths meet.
	float band = value_noise(vec2((px.x - floor(world_time * 1.5)) / 29.0, px.y / 3.0) + 17.7) - 0.5;
	float level = deep * 2.0 + band * 0.75;
	int tone = level > 1.45 ? 1 : (level > 0.55 ? 2 : 3);
	if (tone == 3 && shore + band * 9.0 < 6.0) {
		tone = 4;
	}
	// The swell, its crests long and bent, each a while and then the next.
	float line = px.y + 9.0 * value_noise(px / vec2(90.0, 60.0) + 3.1) + 5.0 * sin(px.x * 0.031 + 1.7);
	float at = line / ROLL - world_time * ROLL_PACE;
	float row = floor(at);
	float behind = floor((at - row) * ROLL);
	float holds = value_noise(vec2((px.x + row * 37.0) / ROLL_LONG, row * 5.3)) - 0.52;
	if (holds > 0.0 && shore > 14.0) {
		float thick = 1.0 + floor(holds * 7.0);
		if (behind < thick) {
			tone += 1;
		} else if (behind >= ROLL - 2.0 - thick && behind < ROLL - 1.0 && tone > 1) {
			tone -= 1;
		}
	}
	return tone;
}

// Saltmere's sea and its beach at map pixel `p` (`px` its place in the
// plane), `base` the ground as Shade drew it, then as it is now.
int sea_at(vec2 p, vec2 px, inout vec3 base) {
	vec3 here = plan_read(rock_plan, (p - rock_origin) / rock_pixels).rgb;
	vec4 east = vec4(plan_read(rock_plan, (p + vec2(8.0, 8.0) - rock_origin) / rock_pixels).rg, plan_read(rock_plan, (p + vec2(8.0, -8.0) - rock_origin) / rock_pixels).rg);
	vec4 west = vec4(plan_read(rock_plan, (p + vec2(-8.0, 8.0) - rock_origin) / rock_pixels).rg, plan_read(rock_plan, (p - vec2(8.0, 8.0) - rock_origin) / rock_pixels).rg);
	// How much sea lies round the pixel, and rock.
	float sea = (east.y + east.w + west.y + west.w) * 0.25;
	if (sea <= 0.0) {
		return SEA_NONE;
	}
	float rock = (east.x + east.z + west.x + west.z) * 0.25;
	bool drawn = is_water(base);
	bool steep = rock > (1.0 - sea) * 0.5 && here.g > 0.0;
	float bend = (value_noise(px / SEA_BENDS + 3.3) - 0.5) * 2.0 * SEA_WANDER + (value_noise(px / 7.0 + 21.9) - 0.5) * 1.5;
	float shore = steep ? (here.g - 0.5) * CELL + 2.0 : (sea - 0.5) * CELL * 2.0 + SEA_REST + bend;
	float wind = clamp(world_wind, 0.0, 2.0);
	float run = min(wind, 1.0);
	float white = clamp((wind - 1.0) * STORM_SURF, 0.0, 1.0);
	float beat = wash_beat(px) / TAU;
	float wave = floor(beat);
	float c = beat - wave;
	// How far up the wash stands, and how much of it this wave is.
	float swept = c < RUN_IN ? 1.0 - (1.0 - c / RUN_IN) * (1.0 - c / RUN_IN) : 1.0 - smoothstep(RUN_IN, 1.0, c);
	float much = 0.55 + 0.45 * value_noise(vec2(px.x / 19.0 + wave * 3.7, px.y / 19.0));
	float up = steep ? 0.0 : RUN_UP * run * swept * much;
	float grain = hash(px + wave * 3.7);
	float broken = value_noise(px / vec2(5.0, 3.0) + wave * 1.9);
	if (shore >= -up || (steep && drawn)) {
		float edge = shore + up;
		bool foam = false;
		int tone;
		if (shore < 0.0 && !steep) {
			// The wash on the sand: its lip, a lace behind it, thin water.
			foam = edge < 1.0 + float(c < RUN_IN) && broken > (c < RUN_IN ? 0.12 : 0.3 + c * 0.35);
			tone = edge < 4.0 && grain < 0.25 * (1.0 - c) ? 5 : 4;
		} else {
			tone = sea_tone(px, shore, plan_read(rock_plan, (p + (vec2(value_noise(px / 41.0 + 13.1), value_noise(px / 41.0 + 71.9)) - 0.5) * 22.0 - rock_origin) / rock_pixels).b);
			if (steep) {
				// It slaps the rock and falls back.
				foam = shore < 1.5 + 2.0 * swept * run + 2.0 * white && broken > 0.3;
				tone = !foam && shore < 4.0 && grain < 0.4 * swept ? 4 : tone;
			} else {
				// The next wave: a pale back a way out, breaking as it comes.
				float front = SURF_FROM * (1.0 - c) * run + (broken - 0.5) * 2.0;
				float off = shore - front;
				float holds = value_noise(vec2((px.x + px.y) / 13.0, wave * 7.1));
				if (run > 0.0 && holds > 0.42 - 0.4 * c - 0.3 * white) {
					foam = off >= 0.0 && off < 0.8 + 1.4 * c + 2.0 * white && c > 0.25;
					if (!foam && off >= -1.0 && off < 2.5 + 2.0 * c) {
						tone = off < 0.0 ? max(tone - 1, 1) : (c > 0.25 && grain < 0.3 ? 5 : 4);
					}
				}
				foam = foam || (up < 0.5 && shore < 1.0 && broken > 0.3);
			}
		}
		// Glints: a short streak catches the light for a moment, here and
		// there, brightest in its middle; a crowd of them under the beam.
		vec2 streak = vec2(floor(px.x / 3.0), px.y);
		float slot = floor(world_time * 1.8 + hash(streak) * 9.0);
		float beam = beacon_on(px - plane_origin);
		bool glint = hash(streak + slot * 13.7) > 1.0 - 0.0025 * (1.0 + BEACON_GLINTS * beam);
		if (!foam && !steep) {
			foam = pier_posts(px, p - mask_origin);
		}
		base = foam ? moonlit(INK_ICE[5]) : (glint ? (beam > 0.0 ? INK_FLAME[4] : INK_WATER[5]) : INK_WATER[tone]);
		return SEA_WATER;
	}
	bool sand = drawn || distance(base, SAND_INKS[3]) < 0.03 || shore > -BEACH * 0.5;
	if (shore < -BEACH || !sand) {
		return SEA_NONE;
	}
	float wet = -shore - (broken - 0.5) * 1.5;
	if (wet < RUN_UP * run * much + 1.0) {
		// Wet as far as the wash runs, shining where it has just been.
		base = INK_SAND[wet < up + 2.0 + 2.0 * swept ? 1 : 2];
		return SEA_BEACH;
	}
	// The last tide's line of weed, in a few long wisps.
	float lies = -shore - WEED_AT - (value_noise(px / 11.0 + 31.3) - 0.5) * 3.0;
	float wisp = value_noise(px / vec2(9.0, 7.0) + 53.1);
	if (abs(lies) < 1.0 && wisp > 0.52 && hash(floor(px / vec2(2.0, 1.0)) + 2.2) > 0.4) {
		base = INK_FEN[lies > 0.0 ? 2 : 3];
		return SEA_BEACH;
	}
	base = lies < 0.0 && lies > -2.0 && wisp > 0.52 ? INK_SAND[2] : sand_at(px);
	return SEA_BEACH;
}
