class_name FoxfireLayer
extends MapLayer
## areas: field night +deepwood*
## The Deepwood's foxfire (FoxfireFloor), a few rows of cells a unit.


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id != FoxfireFloor.MAP:
		return
	slices.add("foxfire", func() -> void: FoxfireFloor.under(view))
	slices.add_each("foxfire", ceili(view.data.size.y / float(FoxfireFloor.ROWS)), func(i: int) -> void: FoxfireFloor.of(view).fill(i * FoxfireFloor.ROWS))
