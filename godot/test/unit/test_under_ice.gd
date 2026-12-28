extends GutTest
## What lives under the frozen lake (UnderIce) passes under whoever is out on
## the black ice: from beyond one shore, right under them, beyond the other,
## then away for a while.


func test_it_passes_under_the_hero_from_shore_to_shore() -> void:
	var view: MapView = autofree(MapView.new(MapData.load_by_id("icecave_lake"), null))
	view.frozen = ShaderMaterial.new()
	view.frozen.shader = preload("res://shaders/frozen.gdshader")
	var under: UnderIce = autofree(UnderIce.new(view))
	for cell: Vector2i in [Vector2i(29, 17), Vector2i(24, 13), Vector2i(36, 12), Vector2i(29, 17)]:
		var spot := MapView.center(cell)
		assert_true(BlackIce.on(view.data, spot), "%s is black ice" % cell)
		under.come(spot)
		assert_almost_eq(under._way.get_closest_point(spot).distance_to(spot), 0.0, 1.0, "right under them")
		for end: int in [0, 2]:
			assert_false(BlackIce.on(view.data, under._way.get_point_position(end)), "from beyond one shore to beyond the other")
		var seconds := 0.0
		while under.gone >= 0.0 and seconds < 60.0:
			under.swim(0.25)
			seconds += 0.25
		assert_between(seconds, 8.0, 40.0, "it takes its time, and goes")
		assert_gt(under.waits, 5.0, "for a while")


func test_the_ice_draws_as_many_points_of_it_as_it_has() -> void:
	assert_string_contains(FileAccess.get_file_as_string("res://shaders/frozen.gdshader"), "const int UNDER_POINTS = %d;" % UnderIce.POINTS)
