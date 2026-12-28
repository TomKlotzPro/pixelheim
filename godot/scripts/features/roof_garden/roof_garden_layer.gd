class_name RoofGardenLayer
extends MapLayer
## areas: dungeon +seacave*
## The garden under a cave's fallen roof (RoofGarden), on the floor that has
## one.


func build(view: MapView, slices: Slicer) -> void:
	var garden: Dictionary = Depths.floor_of(view.data.id).get("garden", {})
	if not garden.is_empty():
		slices.add("roof_garden", func() -> void: RoofGarden.grow(view, garden))
