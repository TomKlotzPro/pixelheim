class_name FirefliesLayer
extends MapLayer
## areas: field night +mirefen*
## The Mirefen's fireflies (FireflySwarm), a few rows of cells a unit, once
## the reeds they keep to are laid (MireDressing).


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id != FireflyNights.MAP:
		return
	slices.add("fireflies", func() -> void: FireflySwarm.over(view))
	slices.add_each("fireflies", ceili(view.data.size.y / float(FireflySwarm.ROWS)), func(i: int) -> void: FireflySwarm.of(view).fill(i * FireflySwarm.ROWS))
