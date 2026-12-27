shader_type canvas_item;
render_mode unshaded;
// The place left, held as a picture (PlaceLeft): `kept` of it over the new
// map's own land, all of it past that, and none of it over the hero.

// Where it stands, and the land the new map draws (map pixels: a corner and
// a size, two corners).
uniform vec4 shown;
uniform vec4 land;
uniform float kept = 1.0;
uniform vec2 hero;

// Round the hero's middle, `hero` their feet: clear to NEAR, whole from FAR.
const float RISE = 9.0;
const float NEAR = 17.0;
const float FAR = 27.0;

void fragment() {
	vec2 at = shown.xy + UV * shown.zw;
	bool own = all(greaterThanEqual(at, land.xy)) && all(lessThan(at, land.zw));
	if (own) {
		COLOR.a *= kept * smoothstep(NEAR, FAR, length(at - hero + vec2(0.0, RISE)));
	}
}
