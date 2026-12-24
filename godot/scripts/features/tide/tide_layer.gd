class_name TideLayer
extends MapLayer
## areas: dungeon +seacave*
## The tide laid on a floor that has its channels or its rafts (Tide), under
## everyone who walks there.


func build(view: MapView, slices: Slicer) -> void:
	if String(Depths.idea(view.data.id).get("kind", "")) == "tide" and Tide.mask(view.data) != null:
		slices.add("tide", func() -> void: view.dungeon_objects.add_child(Tide.new(view)))
