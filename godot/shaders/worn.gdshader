shader_type canvas_item;
// The arms of whoever plays, seen from close by (ReapingScreen): drawn in one cloth and one skin,
// shown in theirs (HeroArt.arm), each tone for its own.
uniform vec3 drawn[10] : source_color;
uniform vec3 worn[10] : source_color;

void fragment() {
	vec4 tone = texture(TEXTURE, UV);
	for (int i = 0; i < 10; i++) {
		if (distance(tone.rgb, drawn[i]) < 0.005) {
			tone.rgb = worn[i];
			break;
		}
	}
	COLOR = tone;
}
