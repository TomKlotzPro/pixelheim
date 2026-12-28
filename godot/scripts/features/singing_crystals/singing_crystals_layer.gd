class_name SingingCrystalsLayer
extends MapLayer
## areas: dungeon +shafts*
## The crystals that sing (SingingCrystals), on the floor that has them.


func build(view: MapView, slices: Slicer) -> void:
	var laid: Dictionary = Depths.floor_of(view.data.id).get("singers", {})
	if not laid.is_empty():
		slices.add("singing_crystals", func() -> void: SingingCrystals.grow(view, laid))
