class_name WatchFloorLayer
extends MapLayer
## areas: dungeon +cellars*
## The picture in the crypt's floor (WatchFloor), on the floor that has one.


func build(view: MapView, slices: Slicer) -> void:
	var laid: Dictionary = Depths.floor_of(view.data.id).get("watch", {})
	if not laid.is_empty():
		slices.add("watch_floor", func() -> void: WatchFloor.lay(view, laid))
