extends Feature
## areas: rooms quest
## What E reads in the castle's bedchamber and its library: a line a thing, and
## Maren's letters in their frames (LetterFrames), each opened in the journal.
## Its flows are in tools/flows.d/castle_reads.txt.

const ROOMS := ["castle_chamber", LetterFrames.ROOM]


func prompt_at(world: World, cell: Vector2i) -> Variant:
	var at := _at(world, cell)
	return Rect2(at["cells"].position * MapView.TILE, at["cells"].size * MapView.TILE) if not at.is_empty() else null


func interact(world: World, cell: Vector2i) -> bool:
	var at := _at(world, cell)
	if at.has("frame"):
		_read_frame(world, at["frame"])
	elif not at.is_empty():
		world.messages.flash(at["line"])
	return not at.is_empty()


## What there is to read facing `cell`: its `cells`, and its `line` or which `frame` it is; {} for nothing.
static func _at(world: World, cell: Vector2i) -> Dictionary:
	if world.map.id not in ROOMS:
		return {}
	if world.map.id == LetterFrames.ROOM:
		var places := LetterFrames.places()
		for i in places.size():
			if places[i].has_point(cell):
				return {"cells": places[i], "frame": i}
	for piece: Dictionary in world.view.room.get("pieces", []):
		if (piece["cells"] as Rect2i).has_point(cell) and line(piece["name"]) != "":
			return {"cells": piece["cells"], "line": line(piece["name"])}
	return {}


static func line(piece: String) -> String:
	match piece:
		"wardrobe":
			return Text.t("Eleven hangers and one coat. The coat looks nervous.")
		"bath_copper":
			return Text.t("Still hot. Somebody has left a cork boat in it, and nobody will say who.")
		"table_reading":
			return Text.t("The book lies open at the page on soup. It has never been open anywhere else.")
		"globe_great":
			return Text.t("The world, as far as anyone has walked it. Past Saltmere, the painter wrote: and so on.")
	return ""


static func _read_frame(world: World, frame: int) -> void:
	if not LetterFrames.delivered(frame, GameState.progression):
		world.messages.flash(Text.t("An empty frame, already dusted. Somebody is sure of you."))
		return
	var journal := preload("res://scripts/journal_screen.gd").new()
	journal.tab = "letters"
	world.add_child(journal)
	var id: String = LetterFrames.quests()[frame]["id"]
	journal.choose(journal.pages.find_custom(func(page: Dictionary) -> bool: return page["quest"]["id"] == id))
	Sound.play("letter_read")


# --- The report's fields, by name ---------------------------------------------

func field_letterframes(report: HarnessReport) -> String:
	if report.world.map == null or report.world.map.id != LetterFrames.ROOM:
		return ""
	return "%d of 5" % report.world.view.room["pieces"].filter(func(piece: Dictionary) -> bool: return piece["name"] == LetterFrames.FRAMED).size()
