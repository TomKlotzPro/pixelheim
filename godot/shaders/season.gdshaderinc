// A year in one sheet (tools/hand/kit.py's pack): what stands in the land is
// drawn once a season, the same pieces in the same places, autumn's
// SEASON_BAND pixels to the right of summer's, winter's as far again, and
// spring's where it has one of its own (what grows: nature). A shader that
// draws such a piece asks season_px() in its vertex() how far right to read,
// and reads there: its outline, its rim and who is seen through it follow, at
// no read more. 0 for a sheet of any other width, and wherever there are no
// seasons.
// Over a season's first day each thing turns at its own moment, by the cell it
// stands in, and once only: whatever two looks the day lies between, the
// one that goes keeps the lower cells.
#include "res://shaders/wind.gdshaderinc"

// How much of spring, summer, autumn and winter there is (Seasons.now), and
// whether the hero is under the sky: the Frostgate too, whose own things are
// drawn under their snow in every season, and past whose line stand others'.
// LightRig sets both.
global uniform vec4 season;
global uniform float seasoned;

const float SEASON_BAND = 1024.0;
const float SEASON_CELL = 16.0;
// One broad-leaved tree in so many never turns: it is still green at the first snow.
const float SEASON_LATE = 0.1;

// `at`: the piece's own origin in the canvas, `pixel`: TEXTURE_PIXEL_SIZE.
float season_px(vec2 at, vec2 pixel) {
	float bands = 1.0 / (pixel.x * SEASON_BAND);
	bool grows = abs(bands - 4.0) < 0.001;
	if (seasoned < 0.5 || !(grows || abs(bands - 3.0) < 0.001)) {
		return 0.0;
	}
	vec3 p = fract(vec3(floor((at + plane_origin) / SEASON_CELL).xyx) * 0.1031);
	p += dot(p, p.yzx + 33.33);
	float turns = fract((p.x + p.y) * p.z);
	if (turns < season.x) {
		return grows ? 3.0 * SEASON_BAND : 0.0;
	}
	if (turns < season.x + season.y) {
		return 0.0;
	}
	if (turns < season.x + season.y + season.z) {
		return grows && fract(turns * 37.0) < SEASON_LATE ? 0.0 : SEASON_BAND;
	}
	return 2.0 * SEASON_BAND;
}
