class_name WaterMirrorLayer
extends MapLayer
## areas: travel field town night
## The mirror over a map's inland water (WaterMirror), laid on its ground
## once everything stands, under what grows in the water and under everyone.


func build(view: MapView, slices: Slicer) -> void:
	slices.add("water_mirror", func() -> void:
		var over := WaterMirror.over(view)
		if over.is_empty() or view.ground_layer == null:
			return
		var mirror := WaterMirror.new(view)
		mirror.over_water = over
		view.ground.add_child(mirror)
		view.ground.move_child(mirror, view.ground_layer.get_index() + 1))
