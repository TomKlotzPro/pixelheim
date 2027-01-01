class_name DuetLayer
extends MapLayer
## areas: rooms story
## What "One Coin Short" sets down (Duet): on a Thursday evening the screen in the
## baths' pool and a head either side of it; once it is told, the flat coin in the
## velvet box that was made for it.

const FAMILY := "tale_duet"
## The screen's foot in the pool and the two heads, in the room's pixels; and the
## box's velvet.
const SCREEN := Vector2(184, 134)
const HEADS := {"gudrun": Vector2(147, 110), "auberon": Vector2(221, 112)}
const VELVET := Vector2(59, 80)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == Duet.BATHS and Duet.singing(GameState):
		slices.add("duet", func() -> void: _bathe(view))
	elif view.data.id == "town_counting" and Tales.told(Duet.ID, GameState):
		slices.add("duet", func() -> void:
			var coin := WorldArt.sprite(FAMILY, "coin_boxed")
			_stand(view, coin, Vector2(VELVET.x, 96.5), VELVET.y - 96.5))


static func _bathe(view: MapView) -> void:
	_stand(view, WorldArt.sprite(FAMILY, "duet_screen"), Vector2(SCREEN.x, Bather.LIP), SCREEN.y - Bather.LIP)
	for who: String in Duet.TWO:
		var bather := Bather.new(who, HEADS[who])
		bather.add_to_group("decor")
		bather.add_to_group("bathers")
		view.actors.add_child(bather)


## `picture` sorted `at` the ground, drawn so much over it.
static func _stand(view: MapView, picture: Sprite2D, at: Vector2, over: float) -> void:
	var root := Node2D.new()
	root.position = at
	root.add_to_group("decor")
	picture.position.y = over
	root.add_child(picture)
	view.actors.add_child(root)


static func bather(world: World, who: String) -> Bather:
	for one: Bather in world.get_tree().get_nodes_in_group("bathers"):
		if one.who == who and not one.is_queued_for_deletion():
			return one
	return null
