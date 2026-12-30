class_name Basket
extends MapLayer
## areas: rooms +town_house*
## The iron basket before the great hearth of the castle, in the middle of its
## rug, and what is in it (Brood.piece): the egg, its fire going slowly round,
## then its shell. Nothing stands behind it, whatever the house has bought
## (it stood over the cooking pot).

const CELL := Vector2i(8, 5)
const GROUP := "egg_basket"


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == RoomArt.HOME:
		slices.add("egg", func() -> void: keep(view))


static func foot() -> Vector2:
	return Vector2(CELL * TILE) + Vector2(TILE / 2.0, TILE - 2.0)


## What stands there, null for nothing.
static func of(view: MapView) -> Node2D:
	for node in view.actors.get_children():
		if node.is_in_group(GROUP) and not node.is_queued_for_deletion():
			return node
	return null


## As it is today: a night slept in the room cracks it, a hatching leaves the
## shell.
static func keep(view: MapView) -> void:
	var wanted := Brood.piece(GameState.settlement)
	var stood := of(view)
	if view.data.id != RoomArt.HOME or wanted == ("" if stood == null else String(stood.get_meta("piece"))):
		return
	if stood == null:
		block(view, CELL)
	else:
		stood.queue_free()
	var stands := EggScene.burning(wanted) if Brood.sits(GameState.settlement) else WorldArt.sprite("things", wanted)
	stands.position = foot()
	stands.set_meta("piece", wanted)
	stands.add_to_group(GROUP)
	stands.add_to_group("decor")
	view.actors.add_child(stands)
