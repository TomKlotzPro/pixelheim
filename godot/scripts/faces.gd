class_name Faces
## areas: town story
## The cast's faces, drawn by hand for the talk box: 64 art pixels square, by
## the speaker's `sprite` (assets/ui/faces), looking right to where the words
## are, the foot cut straight for the window's frame to hide. They are ours,
## so they live in git, unlike the packs the small figures come from.

const ART := "res://assets/ui/faces/%s.png"


## `sprite`'s face as they say `line`, null while nobody has drawn them.
## `<sprite>-2` is a second mood, for a line that laughs or shouts (« ! »).
static func of(sprite: String, line := "") -> Texture2D:
	# Old Pell's canary nests in his hair, and he speaks first while she is
	# lost: she is there once he has come home to Pixelheim.
	if sprite == "pell" and "mines_pell" not in GameState.settlement.settlers:
		sprite = "pell-alone"
	var second := ART % (sprite + "-2")
	var path := second if "!" in line and ResourceLoader.exists(second) else ART % sprite
	return load(path) as Texture2D if ResourceLoader.exists(path) else null
