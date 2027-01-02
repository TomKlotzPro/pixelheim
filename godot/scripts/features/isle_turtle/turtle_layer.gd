class_name TurtleLayer
extends MapLayer
## areas: travel
## The isle that won't hold still, on whatever drawing of the Offing there is (IsleTurtle),
## and at home, Anselm's map of her on the wall.

## The cell of the wall it hangs on, by the room as the house has grown.
const HANGS := {"town_house": Vector2i(5, 0), "town_house@2": Vector2i(2, 0), "town_house@3": Vector2i(2, 0), "town_house@4": Vector2i(36, 0)}
## Two walls have no room left for the frame: pinned up bare, this far into the cell.
const PINNED := {"town_house": 17, "town_house@4": 4}


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == Offing.MAP:
		slices.add("isle_turtle", func() -> void:
			var isle := IsleTurtle.new()
			isle.view = view
			view.actors.add_child(isle))
	elif GameState.has_seen(Turtle.MAP_GIVEN) and HANGS.has(view.data.id + view.data.variant):
		slices.add("isle_turtle_map", func() -> void:
			var room := view.data.id + view.data.variant
			stand_on(view, IsleTurtle.thing("pinned" if PINNED.has(room) else "framed"), HANGS[room], Vector2(PINNED.get(room, 8), 26)))
