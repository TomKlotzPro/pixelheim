// Where the clouds' shadows lie on the land: by day clouds.gdshader's, by
// night the shade between the moon's patches (atmosphere.gdshader). A sheet
// of drawn clouds, billowed and seamless (tools/hand/clouds.py: how far each
// spot is from an edge), laid on the world (not the screen, so the shadows
// stay on the ground as the camera moves), drifting on the world's clock. Each
// art pixel is shaded whole, in two flat tones, as the art is drawn: a rim,
// then the shadow. Cut out of a noise, they were stains with ragged edges, and
// one beside a house read as a second, broken shadow of it.
//
// Included after wind.gdshaderinc.

// How much of the world the sheet covers, how far from an edge it tells, and
// how fast and which way the clouds drift (pixels, and pixels per second of the
// world's clock).
const float CLOUD_SHEET = 1280.0;
const float CLOUD_REACH = 64.0;
const vec2 CLOUD_DRIFT = vec2(7.0, 2.5);
const float CLOUD_RIM = 5.0;

// How shaded the world's pixel `at` is, 0, a half or 1, every cloud `wider`
// on all sides than by day, in pixels.
float cloud_shadow(sampler2D clouds, vec2 at, float wider) {
	// The drift in whole pixels: the shadow steps over the art, its edge
	// never crawling between two pixels of it.
	vec2 px = floor(at) - floor(CLOUD_DRIFT * world_time) + 0.5;
	float away = (textureLod(clouds, px / CLOUD_SHEET, 0.0).r - 0.5) * 2.0 * CLOUD_REACH - wider;
	return away < -CLOUD_RIM ? 1.0 : (away < 0.0 ? 0.5 : 0.0);
}
