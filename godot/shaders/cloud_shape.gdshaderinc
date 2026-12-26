// Where the clouds' shadows lie on the land: by day clouds.gdshader's, by
// night the shade between the moon's patches (atmosphere.gdshader). A
// seamless noise laid on the world (not the screen, so the shadows stay on
// the ground as the camera moves), drifting on the world's clock. Each art
// pixel is shaded whole, in two flat tones with an edge of whole pixels, as
// the art is drawn: a rim, then the shadow. Faded over a cell and dithered
// they lay on the grass as grey smudges.
//
// Included after wind.gdshaderinc.

// How big the clouds are (pixels of world per noise tile) and how fast and
// which way they drift (pixels per second of the world's clock).
const float CLOUD_SCALE = 760.0;
const vec2 CLOUD_DRIFT = vec2(7.0, 2.5);
// The noise's level where a shadow's rim begins and where the shadow does.
const float CLOUD_RIM = 0.6;
const float CLOUD_FULL = 0.625;
const float RAGS = 150.0;
const float RAGGED = 0.07;
// And its last pixels, broken into strokes as the grass's drifts are: three
// times as tall as they are wide.
const vec2 STROKES = vec2(29.0, 87.0);
const float STROKED = 0.05;
// How far under its shapes' level the masses they lie in may fall.
const float ALOFT = 0.02;

// How shaded the world's pixel `at` is, 0, a half or 1, the sky clouded
// `lower` more than by day.
float cloud_shadow(sampler2D clouds, vec2 at, float lower) {
	// The drift in whole pixels: the shadow steps over the art, its edge
	// never crawling between two pixels of it.
	vec2 px = floor(at) - floor(CLOUD_DRIFT * world_time);
	// The noise's broad shapes, where a mass of them lies, its small ones only
	// to break their edge: a crumb no cloud throws read as a stain on a road.
	float rags = (textureLod(clouds, px / RAGS, 0.0).r - 0.5) * RAGGED + (textureLod(clouds, px / STROKES, 0.0).r - 0.5) * STROKED;
	float cover = min(textureLod(clouds, px / CLOUD_SCALE, 3.0).r + rags, textureLod(clouds, px / CLOUD_SCALE, 4.5).r + ALOFT + rags * 0.4) + lower;
	return cover > CLOUD_FULL ? 1.0 : (cover > CLOUD_RIM ? 0.5 : 0.0);
}
