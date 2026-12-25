class_name BellsLayer
extends MapLayer
## areas: dungeon +cellars*
## The watch bells hung on a floor that has any (WatchBells).


func build(view: MapView, slices: Slicer) -> void:
	if view.data.grid.values().has(WatchBells.BELL):
		slices.add("watch_bells", func() -> void: view.dungeon_objects.add_child(WatchBells.new(view)))
