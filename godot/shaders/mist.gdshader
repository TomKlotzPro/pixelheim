shader_type canvas_item;
// Dawn's mist: a long low bank of it, drawn on a quad by the Atmosphere (its
// modulate's alpha how far it has risen). Thick at its heart, heaped along
// its crown, flat at its foot and torn into strands at its ends by a slow
// noise it drifts through, so no two banks are alike and none keeps its
// shape. In three whole tones, an art pixel at a time: no blur, no straight
// side. As the sun climbs (`thick`) it burns off from its edges in, to its
// hearts' last strands. The sun catches the edge of its crown, the sky's
// blue lies in its foot.

#include "res://shaders/wind.gdshaderinc"
#include "res://shaders/linear.gdshaderinc"

uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
// How much of it the sun has left, 0..1.
uniform float thick = 1.0;
// How opaque its three tones are, and its crown's lit edge.
uniform vec4 tones = vec4(0.2, 0.36, 0.52, 0.7);

const vec3 CROWN = vec3(1.0, 0.98, 0.92);
const vec3 HEART = vec3(0.93, 0.95, 0.94);
const vec3 FOOT = vec3(0.76, 0.86, 0.97);
// The art pixels one turn of the noise runs over: its strands, long and
// thin, and the puffs of its crown; read from a small copy of it, or its
// finest grain drew the strands as scan lines.
const vec2 STRANDS = vec2(270.0, 34.0);
const vec2 PUFFS = vec2(170.0, 80.0);
const float STRAND_LOD = 4.0;
const float PUFF_LOD = 2.0;
// How far into it each tone begins.
const vec3 DEEP = vec3(0.12, 0.42, 0.78);
// How many art pixels of the crown the sun lights at its heart, one further
// out and none on its torn ends (lit whole, its strands read as an outline).
const float CROWN_THICK = 2.0;

varying vec2 plane_at;

void vertex() {
	plane_at = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy + plane_origin;
}

// How deep in the bank the art pixel `px` (plane pixels) lies, `at` across
// it and down it (-1..1), risen this far. Whole at its heart, torn only
// toward its ends; the last term keeps it off its quad's straight sides.
float depth(vec2 px, vec2 at, float risen) {
	float strand = textureLod(noise, (px + vec2(-1.5, 0.0) * world_time) / STRANDS, STRAND_LOD).r - 0.5;
	float puff = textureLod(noise, (px + vec2(-3.0, 0.4) * world_time) / PUFFS + 0.37, PUFF_LOD).r - 0.5;
	float ends = abs(at.x);
	float body = 1.0 - ends * ends - pow(abs(at.y), at.y < 0.0 ? 1.4 : 2.4);
	float torn = strand * mix(0.7, 3.4, ends * ends) + puff * mix(1.9, 0.4, smoothstep(-0.5, 0.3, at.y));
	return body + torn - (1.0 - risen) * 1.2 - 4.0 * pow(max(ends, abs(at.y)), 9.0);
}

void fragment() {
	vec2 px = floor(plane_at) + 0.5;
	vec2 per_px = vec2(dFdx(UV.x) / dFdx(plane_at.x), dFdy(UV.y) / dFdy(plane_at.y)) * 2.0;
	vec2 at = UV * 2.0 - 1.0 + (px - plane_at) * per_px;
	float risen = COLOR.a * thick;
	float deep = depth(px, at, risen);
	int tone = int(deep > DEEP.x) + int(deep > DEEP.y) + int(deep > DEEP.z);
	if (tone == 0) {
		discard;
	}
	vec3 lit = tone == 3 ? HEART : FOOT;
	float opaque = tones[tone - 1];
	// The sun on the crown of its heaped part.
	float crown = floor(CROWN_THICK * (1.4 - abs(at.x)));
	if (tone > 1 && depth(px - vec2(0.0, crown), at - vec2(0.0, crown * per_px.y), risen) < DEEP.y) {
		lit = CROWN;
		opaque = tones.w;
	}
	COLOR = vec4(to_canvas(lit), haze(opaque));
}
