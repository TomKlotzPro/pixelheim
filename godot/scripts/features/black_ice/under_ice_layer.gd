class_name UnderIceLayer
extends MapLayer
## areas: dungeon +icecave*
## What swims under a floor's black ice (UnderIce), where the floor says
## something does.


func build(view: MapView, slices: Slicer) -> void:
	if Depths.floor_of(view.data.id).has("under"):
		slices.add("under_ice", func() -> void: view.dungeon_objects.add_child(UnderIce.new(view)))
