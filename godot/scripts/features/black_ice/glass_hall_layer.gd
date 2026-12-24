class_name GlassHallLayer
extends MapLayer
## areas: dungeon +icecave*
## Rimefang's hall (GlassHall) on the floor that has its bands, under everyone
## who fights there.


func build(view: MapView, slices: Slicer) -> void:
	if Depths.floor_of(view.data.id).has("bands"):
		slices.add("glass_hall", func() -> void: view.dungeon_objects.add_child(GlassHall.new(view)))
