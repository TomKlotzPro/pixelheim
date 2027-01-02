class_name CourierSack
extends MapLayer
## areas: town story
## The sack at the courier's own door (CourierPost), across the mat from their purse; at
## the inn's for who never bought a house.

const ASIDE := Vector2(-15, -3)


func build(view: MapView, slices: Slicer) -> void:
	slices.add("courier_sack", func() -> void: lay(view))


## Put there, or taken away, as it is now.
static func lay(view: MapView) -> void:
	var there := view.actors.get_node_or_null("courier_sack")
	var lies := view.data.id == "town" and CourierPost.waits(GameState)
	if (there != null) == lies:
		return
	if there != null:
		there.name = "courier_sack_gone"
		there.queue_free()
		return
	var sprite := WorldArt.sprite("hands_post", "ready")
	sprite.name = "courier_sack"
	sprite.position = MapView.center(mat()) + ASIDE
	sprite.add_to_group("decor")
	view.actors.add_child(sprite)


static func mat() -> Vector2i:
	return PurseThings.mat() if GameState.household.owns_house() else Bearing.way_out("town", "town_inn") + Vector2i.DOWN
