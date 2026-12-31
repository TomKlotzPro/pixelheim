class_name SledgeLayer
extends MapLayer
## areas: dungeon travel +icecave*
## The glass mountain drawn on its own map (SledgeSlope), which nothing else
## draws (MapView.SLOPE); Rimefang in its hall above it (SledgeHall), and by
## its fire below (SledgeFire).


func build(view: MapView, slices: Slicer) -> void:
	if view.data.style == MapView.SLOPE:
		slices.add("sledge_slope", func() -> void: view.under.add_child(SledgeSlope.new(view)))
	elif view.data.id == SledgeWay.HALL:
		slices.add("sledge_hall", func() -> void: view.under.add_child(SledgeHall.new(view)))
	elif view.data.id == SledgeWay.FOOT:
		slices.add("sledge_fire", func() -> void: view.under.add_child(SledgeFire.new(view)))
