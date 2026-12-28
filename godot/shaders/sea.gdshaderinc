// The sea and its beaches (Saltmere's), in the paintbox: from the same mask
// as the rock (cliffs.gdshaderinc: its green the sea's cells), read some way
// round each pixel, so a beach runs in one long line off its cells' stair,
// wandered by a slow noise and always on their land's side. Two lines of surf
// come in on it: one breaking a way out, one run up the sand, thinning out and
// drawing back over wet sand. Past them the bed falls away (KeptGround's
// bed_image), seen through the shallows, then lost under flat tones that meet
// in level strokes, the swell going over them. By rock the sea stands at its foot and
// slaps it. Then the sand: wet as far as the wash runs, a line of weed where
// the last tide stopped, combed by the wind in a few places, a shell here and
// there.
//
// Included by region_tint.gdshaderinc after cliffs.gdshaderinc.

#ifndef sea_life
uniform bool sea_life = false;
#endif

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
// The sea's depth in tones from the beach to the deep, how far (in tones) its
// long bends move them, and at which the bed is lost to sight.
const float SEA_LEVELS = 3.2;
const float SEA_BENT = 0.9;
const float BED_SEEN = 1.3;
// Weed and stones: one or the other, or bare sand, to a patch of the bed, with
// room in it for the tallest and the widest.
const vec2 BED_PLACE = vec2(41.0, 26.0);
// The swell: this many pixels from crest to crest and so many crests a
// second, coming in to the land; and the long one of the deep.
const float ROLL = 29.0;
const float ROLL_PACE = 0.09;
const float ROLL_FAR = 47.0;
const float ROLL_FAR_PACE = 0.045;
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
// sea's glints answer: a share of BEACON_GLINTS more catch the light, warm.
global uniform vec4 beacon;
const float BEACON_HALF = 0.21;
const float BEACON_GLINTS = 0.035;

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

// The wind's combing of sand, the water's under it: which row of a furrow the
// plane pixel `px` lies on (0 its dark, 1 its light), -1 for flat sand;
// `share` more of it combed than on the beach.
int furrow(vec2 px, float share) {
	float combed = value_noise(px / vec2(47.0, 31.0) + 41.3) - 0.56 + share;
	if (combed <= 0.0) {
		return -1;
	}
	float line = px.y + 2.2 * sin(px.x * 0.13 + value_noise(px / 23.0) * 6.0);
	float row = floor(line / 5.0);
	// Each furrow starts and ends where it likes near the patch's edge.
	return combed > 0.12 * hash(vec2(row, floor((px.x + row * 7.0) / 11.0))) ? int(line - row * 5.0) : 5;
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
	int combed = furrow(px, 0.0);
	if (combed == 0) {
		tone = 2;
	} else if (combed == 1) {
		tone = 4;
	} else if (combed < 0 && hash(floor(px / vec2(2.0, 1.0)) + 0.9) > 0.988) {
		tone -= 1;
	}
	return INK_SAND[tone];
}

// What lies on the bed at `px`, seen through `level` of water (0 by the shore,
// BED_SEEN where it is lost), over which the water's own tone is `tone`.
vec3 bed_ink(vec2 px, float level, int tone) {
	// The light the water draws on it, over all that lies there.
	if (furrow(px, 0.04 - 0.1 * level) == 0) {
		return INK_WATER[min(tone + 1, 5)];
	}
	bool near = level < 0.8;
	px.y += floor(hash(vec2(floor(px.x / BED_PLACE.x), 4.7)) * BED_PLACE.y);
	vec2 place = floor(px / BED_PLACE);
	float found = hash(place + 61.7);
	vec2 off = floor(px - (place + vec2(0.42, 0.6) + vec2(0.16, 0.12) * vec2(hash(place + 1.9), hash(place + 7.3))) * BED_PLACE);
	if (found > 0.45 && value_noise(place / 2.3 + 77.1) > 0.35) {
		// A clump of weed, its fronds side by side, leaning further towards
		// their tips.
		float up = 3.0 - off.y;
		float frond = off.x - floor(up * 0.4 * sin(world_time * 0.9 + place.x * 2.1 + off.x * 0.12) + 0.5);
		float across = abs(frond) / (6.0 + 10.0 * hash(place + 3.1));
		float one = hash(vec2(frond, place.y));
		if (across < 1.0 && up >= floor(across * 2.5) && up < (4.0 + 7.0 * found) * (1.0 - across * across) * (0.3 + 0.9 * one)) {
			return near && fract(one * 7.0) > 0.2 ? INK_GRASS[0] : INK_WATER[max(tone - 1, near ? 2 : 1)];
		}
	} else if (found > 0.25) {
		// A stone and a smaller by it, lit from the upper left.
		vec2 size = vec2(3.0, 2.0) + 5.5 * (found - 0.25);
		vec2 by = off - vec2(size.x + 1.0, 1.0);
		bool small = length((by + 0.5) / size) < 0.55;
		if (small || length((off + 0.5) / size) < 1.0) {
			float down = small ? (by.x * 0.5 + by.y) / 0.55 : off.x * 0.5 + off.y;
			vec3 stone = INK_STONE[down < -0.7 * size.y ? 4 : (down > 0.4 * size.y ? 0 : 2)];
			return near ? mix(stone, INK_WATER[2], 0.45) : INK_WATER[max(tone - 1, 1)];
		}
	}
	return INK_WATER[tone];
}

// How a crest of the swell stands at `px`: 1 on its shoulder, where the light
// lies, 2 at its height, 3 where it breaks white (`white` of a storm on it),
// -1 in the trough under it, 0 between crests. They come in one behind the
// other, `apart` pixels, at `pace` crests a second, each long and bent and
// thinning out at its ends, as many as `most` lets be (0 to 1), its trough
// ending in level strokes (`stroke`, -0.5 to 0.5).
float crest_at(float line, float along, float apart, float pace, float most, float stroke, float white) {
	float at = line / apart + world_time * pace;
	float row = floor(at);
	float under = floor((at - row) * apart);
	float holds = value_noise(vec2((along + row * 37.0) / (apart * 1.6), row * 5.3)) - 1.0 + most + 0.5 * white;
	if (holds <= 0.0) {
		return 0.0;
	}
	float full = sqrt(holds * 2.0);
	if (white > 0.0 && under < floor(white * full * apart * 0.36 * value_noise(vec2(along / 6.0 + floor(world_time * 3.0) * 0.3, row * 3.1)))) {
		return 3.0;
	}
	float light = 1.0 + floor(full * apart * 0.05);
	if (under < light) {
		return under < 1.0 && full > 0.6 ? 2.0 : 1.0;
	}
	return under < light + full * apart * (0.17 + 0.25 * stroke) ? -1.0 : 0.0;
}

// Once in a while, far out, the shadow of something large and slow goes by
// under the deep: out past the pier's end, then north along the coast. The
// first comes two minutes into a game (PASSER_FIRST), never as it opens.
const float PASSER_PACE = 7.0;
const float PASSER_ROUND = 2900.0;
const float PASSER_FIRST = 2000.0;
const float PASSER_SIZE = 1.5;
bool passes_under(vec2 p) {
	float gone = mod(world_time * PASSER_PACE + PASSER_FIRST, PASSER_ROUND);
	float turn = clamp((gone - 520.0) / 100.0, 0.0, PI * 0.5);
	vec2 ahead = vec2(cos(turn), -sin(turn));
	vec2 off = p - vec2(790.0, 424.0) - 100.0 * vec2(-ahead.y, ahead.x) - ahead * (gone - 520.0 - turn * 100.0);
	off /= PASSER_SIZE;
	if (dot(off, off) > 1000.0) {
		return false;
	}
	float along = dot(off, ahead);
	float behind = max(4.0 - along, 0.0) / 30.0;
	float across = abs(dot(off, vec2(-ahead.y, ahead.x)) + 5.0 * behind * behind * sin(world_time * 0.8));
	// Its back, blunt before and long behind; its flippers; its flukes.
	float back = along > 4.0 ? 6.5 * sqrt(max(1.0 - (along - 4.0) * (along - 4.0) / 196.0, 0.0)) : max(6.5 * (1.0 - behind) - 0.5, along > -24.0 ? 1.2 : 0.0);
	return across < back || (along > 1.0 && along < 8.0 && across < 15.0 - 1.6 * along && across > 11.0 - 3.0 * along)
		|| (along < -21.0 && along > -29.0 + 0.35 * across && across < 9.0 && across > (along + 24.0) * 2.0 && across < (-19.0 - along) * 2.4);
}

// The sea's ink at map pixel `p` (`px` its place in the plane), `shore` pixels
// out from the water's line at rest, over a bed `deep` down (0 to 1), and how
// the swell stands there (`lift`: crest_at's), `white` of a storm on it.
vec3 sea_ink(vec2 p, vec2 px, float shore, float deep, float white, out float lift) {
	lift = 0.0;
	// The bed falls away in long bends, and one depth meets the next in level
	// strokes.
	float bent = value_noise(px / vec2(83.0, 57.0) + 5.7) - 0.5;
	float stroke = value_noise(vec2((px.x - floor(world_time * 1.5)) / 29.0, px.y / 3.0) + 17.7) - 0.5;
	float level = deep * SEA_LEVELS + bent * min(deep * 6.0, 1.0) * SEA_BENT + stroke * 0.5;
	int tone = level > 2.0 ? 1 : (level > 0.9 ? 2 : (level > 0.25 || shore + stroke * 9.0 > 20.0 ? 3 : 4));
	if (level < BED_SEEN) {
		// Through the shallows: the sand still combed, a stone, weed. What lies
		// there slips a pixel aside and back as the water moves over it.
		return bed_ink(px + vec2(floor(1.2 * sin(px.y * 0.45 + world_time * 1.1) + 0.5), 0.0), level, tone);
	}
	float line = px.y + px.x * 0.05 + 9.0 * value_noise(px / vec2(120.0, 70.0) + 3.1) + 5.0 * sin(px.x * 0.043 + 1.7);
	// The long swell where it is deep, a shorter one nearer in.
	lift = level > 1.7 ? crest_at(line, px.x, ROLL_FAR, ROLL_FAR_PACE, min(0.6, (level - 1.7) * 1.2), stroke, white) : 0.0;
	if (lift == 0.0) {
		lift = crest_at(line + 4.0 * sin(px.x * 0.071), px.x, ROLL, ROLL_PACE, level > 2.0 ? 0.3 : 0.52, stroke, white);
	}
	if (lift > 2.0) {
		return moonlit(INK_ICE[5]);
	}
	if (level > 2.0 && lift <= 0.0) {
		// Its darkest ink is kept for what goes by down there.
		return world_wind > 0.0 && passes_under(p) ? INK_WATER[0] : (lift < 0.0 ? mix(INK_WATER[0], INK_WATER[1], 0.4) : INK_WATER[1]);
	}
	return INK_WATER[clamp(tone + int(lift), 1, 5)];
}

// Saltmere's sea and its beach at map pixel `p` (`px` its place in the
// plane), `base` the ground as Shade drew it, then as it is now, `lift` how
// the swell stands there (crest_at).
int sea_at(vec2 p, vec2 px, inout vec3 base, out float lift) {
	lift = 0.0;
	vec2 here = plan_read(rock_plan, (p - rock_origin) / rock_pixels).rg;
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
		vec3 ink;
		if (shore < 0.0 && !steep) {
			// The wash on the sand: its lip, a lace behind it, thin water.
			foam = edge < 1.0 + float(c < RUN_IN) && broken > (c < RUN_IN ? 0.12 : 0.3 + c * 0.35);
			ink = INK_WATER[edge < 4.0 && grain < 0.25 * (1.0 - c) ? 5 : 4];
		} else {
			ink = sea_ink(p, px, shore, plan_read(bed_plan, (p - rock_origin) / rock_pixels).r, white, lift);
			if (steep) {
				// It slaps the rock and falls back.
				foam = shore < 1.5 + 2.0 * swept * run + 2.0 * white && broken > 0.3;
				ink = !foam && shore < 4.0 && grain < 0.4 * swept ? INK_WATER[4] : ink;
			} else {
				// The next wave: a pale back a way out, breaking as it comes.
				float front = SURF_FROM * (1.0 - c) * run + (broken - 0.5) * 2.0;
				float off = shore - front;
				float holds = value_noise(vec2((px.x + px.y) / 13.0, wave * 7.1));
				if (run > 0.0 && holds > 0.42 - 0.4 * c - 0.3 * white) {
					foam = off >= 0.0 && off < 0.8 + 1.4 * c + 2.0 * white && c > 0.25;
					if (!foam && off >= -1.0 && off < 2.5 + 2.0 * c) {
						ink = INK_WATER[off < 0.0 ? 3 : (c > 0.25 && grain < 0.3 ? 5 : 4)];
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
		bool glint = hash(streak + slot * 13.7) > 1.0 - (lift > 0.0 ? 0.02 : 0.0004) - BEACON_GLINTS * beam;
		if (!foam && !steep) {
			foam = pier_posts(px, p - mask_origin);
		}
		base = foam ? moonlit(INK_ICE[5]) : (glint ? (beam > 0.0 ? INK_FLAME[4] : INK_WATER[5]) : ink);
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
