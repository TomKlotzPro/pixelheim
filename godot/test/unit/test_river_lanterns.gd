extends GutTest
## The lanterns on the village's river (RiverNight, RiverLanterns): out from
## dusk to the small hours, on the water all the way.


func test_lit_one_by_one_at_dusk_and_out_the_same_way() -> void:
	var at := func(hour: float) -> float: return RiverNight.share((hour * 60.0 - 360.0) + (DayNight.DAY_CYCLE_STEPS if hour < 6.0 else 0))
	assert_eq([14.0, 19.0, 19.5, 20.0, 23.0, 1.0, 1.75, 2.0, 5.0].map(at), [0.0, 0.0, 0.5, 1.0, 1.0, 1.0, 0.5, 0.0, 0.0])


func test_they_keep_to_the_water() -> void:
	var town := MapData.load_by_id(RiverNight.MAP)
	var way := Curve2D.new()
	for at in RiverLanterns.WAY:
		way.add_point(at)
	for i in int(way.get_baked_length() / MapView.TILE):
		for side: float in [-RiverLanterns.SIDE, RiverLanterns.SIDE]:
			var at := way.sample_baked(i * MapView.TILE) + Vector2(0, side)
			assert_eq(PunyTerrain.ground_of(str(town.grid.get(Packs.cell_of(at), ""))), "river", str(at))
