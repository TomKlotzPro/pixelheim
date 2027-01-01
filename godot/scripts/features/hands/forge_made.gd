class_name ForgeMade
extends MapLayer
## areas: town rooms quest
## What was made at the forge with the hero's hand in it (Forging): each piece on its nail on
## Hilda's wall, and the best of the week in her window in town, on a red cloth, with its price.

const HAMMER := Vector2i(4, 4)
const ART := "hands_forge"
const GROUP := &"forge_made"
## The nails on her wall, in Forging.PIECES' order, where no rack nor window is; the middle of
## her window in town, and the line that house stands on.
const NAILS: Array[Vector2] = [Vector2(146, 11), Vector2(130, 11), Vector2(181, 9), Vector2(181, 18), Vector2(198, 13)]
const WINDOW := Vector2(829, 283)
const STANDS := 321.0


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id in ["town", "town_smith"]:
		slices.add("forge_made", func() -> void: hang(view))


## All of it as it is now, in place of what hung there.
static func hang(view: MapView) -> void:
	for node in view.actors.get_children():
		if node.is_in_group(GROUP):
			node.free()
	var hands := GameState.settlement.hands
	if view.data.id == "town":
		var best := Forging.best(Gathering.day_of(GameState.world.steps), hands)
		if best != "":
			_put(view, "cloth", 0, WINDOW, STANDS)
			_put(view, best + "_small", Forging.kept(best, hands), WINDOW, STANDS)
			_put(view, "tag", 0, WINDOW + Vector2(3, 5), STANDS)
		return
	for i in Forging.PIECES.size():
		var graded := Forging.kept(Forging.PIECES[i], hands)
		if graded >= 0:
			_put(view, Forging.PIECES[i] + "_small", graded, NAILS[i], NAILS[i].y)


## `what` on a wall, before all that is sorted above the line `stands`.
static func _put(view: MapView, what: String, graded: int, where: Vector2, stands: float) -> void:
	var sprite := WorldArt.sprite(ART, what)
	sprite.texture = WorldArt.texture(ART, what, graded)
	sprite.position = Vector2(where.x, stands)
	sprite.offset.y += where.y - stands
	sprite.add_to_group(GROUP)
	sprite.add_to_group("decor")
	view.actors.add_child(sprite)
