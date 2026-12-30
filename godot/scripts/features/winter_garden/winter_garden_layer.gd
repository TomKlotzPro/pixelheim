class_name WinterGardenLayer
extends MapLayer
## areas: rooms +castle_garden*
## The winter garden's glass (Glasshouse), over the room it closes.


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == Glasshouse.MAP:
		slices.add("winter_garden", func() -> void: Glasshouse.glaze(view))
