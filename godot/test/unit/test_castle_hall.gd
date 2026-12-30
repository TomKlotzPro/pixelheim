extends GutTest
## areas: rooms night +town_house*
## The hall of the castle (scripts/features/castle_hall/): the sun that walks
## over its red cloth, its lights few enough for every block of its floor, and
## the things E reads there within reach.

const HOUR := DayNight.DAY_CYCLE_STEPS / 24.0


func test_the_sun_walks_from_one_side_to_the_other() -> void:
	var at := func(hour: float) -> float: return NaveLight.along(hour * HOUR - DayNight.MORNING_MINUTE)
	assert_lt(at.call(7.0), -0.5, "in from the east, onto the west side")
	assert_between(at.call(12.0), -0.15, 0.15, "on the red cloth at noon")
	assert_gt(at.call(18.5), 0.5, "on the east side at evening")
	assert_eq(at.call(23.0), 1.0, "and gone by night, no further")


## Godot lights a canvas item with the first Lights.PER_ITEM lights that reach
## it (test_night_light, whose rooms are no tile layers): one left out of a
## block of the shell stopped at its edge. By day the sun's and by night the
## candles' leave room for what moves, the hero's lantern and a pet's glow; at
## dusk both are there.
func test_no_block_of_the_floor_is_lit_by_too_many() -> void:
	var root: Node2D = add_child_autofree(Node2D.new())
	var actors := Node2D.new()
	root.add_child(actors)
	var view := MapView.new(MapData.load_tiered(RoomArt.HOME, [], Crowning.CASTLE), actors)
	view.plan(view.data.spawn)
	view.build(root)
	var lights := root.find_children("*", "PointLight2D", true, false)
	assert_gt(lights.size(), 12, "lit")
	assert_eq(NaveLight.on(view).size(), NaveLight.ROWS.size(), "the high windows")
	var block := MapView.LIGHT_BLOCK * MapView.TILE
	for y in range(0, view.data.size.y * MapView.TILE, block):
		for x in range(0, view.data.size.x * MapView.TILE, block):
			var rect := Rect2(x, y - MapView.TILE, block, block)
			var reached := lights.filter(func(light: PointLight2D) -> bool:
				var reach := light.texture_scale * Lights.TEXTURE_PX / 2.0
				return Rect2(light.global_position - Vector2.ONE * reach, Vector2.ONE * reach * 2.0).intersects(rect))
			var by_day := reached.filter(func(light: PointLight2D) -> bool: return light.get_meta("by_day", false)).size()
			assert_lte(reached.size(), Lights.PER_ITEM, "%s: at dusk" % rect)
			assert_lte(maxi(by_day, reached.size() - by_day), Lights.PER_ITEM - 2, "%s: by day and by night" % rect)


func test_what_is_read_there_can_be_walked_up_to() -> void:
	var map := MapData.load_tiered(RoomArt.HOME, [], Crowning.CASTLE)
	var blocked: Array = RoomArt.plan(Bearing.CASTLE, map.grid)["blocked"]
	for piece: String in preload("res://scripts/features/castle_hall/feature.gd").READS:
		var stands := RoomArt.placed(Bearing.CASTLE, piece)
		assert_true(stands.has_area(), "%s is there" % piece)
		assert_false(blocked.has(stands.position + Vector2i.UP) and blocked.has(Vector2i(stands.position.x, stands.end.y)), "%s: from behind or before" % piece)
