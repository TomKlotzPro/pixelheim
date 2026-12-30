class_name DeepHallsLayer
extends MapLayer
## areas: dungeon +icecave* +shafts*
## A dungeon's one great sight, on the floor that has one (depths.json): the
## ice cave's `fall` (FrozenFall), the upper shafts' `chasm` (Chasm).


func build(view: MapView, slices: Slicer) -> void:
	var about := Depths.floor_of(view.data.id)
	if about.has("fall"):
		slices.add("frozen_fall", func() -> void: FrozenFall.stand(view, about["fall"]))
	if about.has("chasm"):
		slices.add("chasm", func() -> void: Chasm.cut(view, about["chasm"]))
