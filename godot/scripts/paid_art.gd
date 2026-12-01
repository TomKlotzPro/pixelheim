class_name PaidArt
## areas: all
## The paid packs the game requires, and what it says at boot without them
## (PIX-558). Every build players get carries them (fetched from the private
## pixelheim-assets repo by scripts/fetch-private-art.sh, never committed),
## so nothing is drawn or played in their stead: a checkout without them
## names the script and stops.

## A file of each pack, by whose it is. The web build fetches the packs'
## audio after it starts (Sound.packs_of), but the lists come with the page.
const NEEDS := {
	"Shade's Medieval Age": "res://assets/puny/medieval/punyworld-atlas.png",
	"Shade's icon packs": "res://assets/puny/shade/puny-skills",
	"GegX's UI kit": "res://assets/puny/gegx/window.png",
	"ninth-jedi's farm animals": "res://assets/puny/animals/cow_walk1.png",
	"Leohpaz's sounds and music": "res://assets/audio/paid/takes.json",
}
const FETCH := "scripts/fetch-private-art.sh"
## The notice's words stand this far in from the screen's edges.
const MARGIN := 80


## The packs that aren't here, by name (none: the game may start).
static func missing() -> Array[String]:
	var out: Array[String] = []
	for pack: String in NEEDS:
		var path: String = NEEDS[pack]
		if not (ResourceLoader.exists(path) or FileAccess.file_exists(path) or DirAccess.dir_exists_absolute(path)):
			out.append(pack)
	return out


## What the game says instead of starting: to whoever built it, never to a
## player, so in English only.
static func error(packs: Array[String]) -> String:
	return "Pixelheim needs its paid packs, and these aren't installed: " + ", ".join(packs) + ".\nRun " + FETCH + " (it reads the private pixelheim-assets repo), then start the game again."


## The error on the screen, over everything.
static func notice(packs: Array[String]) -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.layer = 100
	var back := ColorRect.new()
	back.color = Color.BLACK
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(back)
	var words := Label.new()
	words.text = error(packs)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, MARGIN)
	margin.add_child(words)
	layer.add_child(margin)
	return layer
