class_name ForgeMade
extends MapLayer
## areas: town rooms quest
## What was made at the forge with the hero's hand in it (Forging): each piece on its nail on
## Hilda's wall, and the best of the week in her window in town, its price on a string.

const HAMMER := Vector2i(4, 4)
const ART := "hands_forge"
const GROUP := &"forge_made"
## The first nail on her wall and the way to the next, and the middle of her window's sill.
const WALL := Vector2(174, 10)
const STEP := Vector2(9, 9)
const WINDOW := Vector2(829, 299)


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
			_put(view, best, Forging.kept(best, hands), WINDOW)
		return
	for i in Forging.PIECES.size():
		var graded := Forging.kept(Forging.PIECES[i], hands)
		if graded >= 0:
			_put(view, Forging.PIECES[i], graded, WALL + STEP * Vector2(i % 3, i / 3))


static func _put(view: MapView, piece: String, graded: int, where: Vector2) -> void:
	var sprite := WorldArt.sprite(ART, piece + "_small")
	(sprite as Sprite2D).texture = WorldArt.texture(ART, piece + "_small", graded)
	sprite.position = where
	sprite.add_to_group(GROUP)
	sprite.add_to_group("decor")
	view.actors.add_child(sprite)
