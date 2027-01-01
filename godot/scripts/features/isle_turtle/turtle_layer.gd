class_name TurtleLayer
extends MapLayer
## areas: travel
## The isle that won't hold still, on whatever drawing of the Offing there is (IsleTurtle).


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == Offing.MAP:
		slices.add("isle_turtle", func() -> void:
			var isle := IsleTurtle.new()
			isle.view = view
			view.actors.add_child(isle))
