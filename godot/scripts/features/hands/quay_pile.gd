class_name QuayPile
extends MapLayer
## areas: rooms quest
## The cart by Saltmere's crane, with as many crates as the hero's hand has put on it today
## (Unloading), in a pile.

## Between the jetty and the lighthouse, whose tower hides what stands behind it.
const CRANE := Vector2i(33, 25)
const CART := Vector2(544, 442)
const NAMED := "quay_pile"


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == "saltmere" and Hands.there("quay", GameState):
		slices.add("quay_pile", func() -> void: stand(view))


## As it is now, in place of what stood there.
static func stand(view: MapView) -> void:
	var was := view.actors.get_node_or_null(NAMED)
	if was != null:
		was.free()
	var cart := WorldArt.sprite("hands_quay", "pile")
	cart.texture = WorldArt.texture("hands_quay", "pile", maxi(0, Unloading.kept(Gathering.day_of(GameState.world.steps), GameState.settlement.hands)))
	cart.name = NAMED
	cart.position = CART
	cart.add_to_group("decor")
	view.actors.add_child(cart)
