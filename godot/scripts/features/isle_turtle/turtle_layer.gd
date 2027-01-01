class_name TurtleLayer
extends MapLayer
## areas: travel
## The isle that won't hold still, on whatever drawing of the Offing there is (IsleTurtle),
## and at home, Anselm's map of her on the wall.

## The cell of the wall it hangs on, by the room as the house has grown; the castle's is
## in its library.
const HANGS := {"town_house": Vector2i(6, 0), "town_house@2": Vector2i(12, 0), "town_house@3": Vector2i(13, 0), "castle_library": Vector2i(22, 0)}


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == Offing.MAP:
		slices.add("isle_turtle", func() -> void:
			var isle := IsleTurtle.new()
			isle.view = view
			view.actors.add_child(isle))
	elif GameState.has_seen(Turtle.MAP_GIVEN) and HANGS.has(view.data.id + view.data.variant):
		slices.add("isle_turtle_map", func() -> void:
			stand_on(view, IsleTurtle.thing("framed"), HANGS[view.data.id + view.data.variant], Vector2(8, 26)))
