class_name SledgeLayer
extends MapLayer
## areas: dungeon travel +icecave*
## The glass mountain drawn on its own map (SledgeSlope), which nothing else
## draws (MapView.SLOPE).


func build(view: MapView, slices: Slicer) -> void:
	if view.data.style == MapView.SLOPE:
		slices.add("sledge_slope", func() -> void: view.under.add_child(SledgeSlope.new(view)))
