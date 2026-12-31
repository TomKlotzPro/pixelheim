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
	var moon := func(hour: float) -> float: return NaveLight.along(hour * HOUR - DayNight.MORNING_MINUTE, NaveLight.MOONRISE, NaveLight.MOONSET)
	assert_eq(moon.call(20.0), 1.0, "no moon while the day lasts")
	assert_between(moon.call(23.0), -0.6, 0.0, "then the moon, the same way")
	for hour in [NaveLight.MOONRISE, NaveLight.MOONSET]:
		assert_almost_eq(Lights.darkness(Lights.outdoor(hour * DayNight.DAY_CYCLE_STEPS)), 1.0, 0.01, "nothing of the day left at %s" % hour)


## Godot lights a canvas item with the first Lights.PER_ITEM lights that reach
## it (test_night_light, which counts them at one hour): one left out of a block
## of the hall's shell stopped at its edge. The sun's walk, and at dusk the
## candles are lit before it is out: room is kept for the hero's lantern. With
## what the evening of the four gifts leaves there: two of them glow.
func test_no_block_of_the_floor_is_lit_by_too_many() -> void:
	var root: Node2D = add_child_autofree(Node2D.new())
	var actors := Node2D.new()
	root.add_child(actors)
	var view := MapView.new(MapData.load_tiered(RoomArt.HOME, [], Crowning.CASTLE), actors)
	var house: Dictionary = GameState.settlement.house
	GameState.settlement.house = {"owned": true, "tier": Crowning.CASTLE, FourGifts.GIVEN: 1}
	view.plan(view.data.spawn)
	view.build(root)
	GameState.settlement.house = house
	assert_eq(view.room["pieces"].filter(func(piece: Dictionary) -> bool: return piece.get("of", "") == FourGifts.GIVEN).size(), 4, "the four gifts")
	assert_eq(NaveLight.on(view).size(), NaveLight.ROWS.size(), "the high windows")
	var lights := root.find_children("*", "PointLight2D", true, false)
	var block := MapView.LIGHT_BLOCK * MapView.TILE
	for hour: float in [7.0, 10.0, 12.0, 18.5, 20.0, 23.0]:
		NaveLight.walk(view, hour * HOUR - DayNight.MORNING_MINUTE)
		for y in range(0, view.data.size.y * MapView.TILE, block):
			for x in range(0, view.data.size.x * MapView.TILE, block):
				var rect := Rect2(x, y - MapView.TILE, block, block)
				var reached := lights.filter(func(light: PointLight2D) -> bool:
					var reach := light.texture_scale * Lights.TEXTURE_PX / 2.0 * light.global_scale.y
					return Rect2(light.global_position - Vector2.ONE * reach, Vector2.ONE * reach * 2.0).intersects(rect))
				assert_lt(reached.size(), Lights.PER_ITEM, "%s at %s" % [rect, hour])


func test_what_is_read_there_can_be_walked_up_to() -> void:
	var map := MapData.load_tiered(RoomArt.HOME, [], Crowning.CASTLE)
	var blocked: Array = RoomArt.plan(Bearing.CASTLE, map.grid)["blocked"]
	for piece: String in preload("res://scripts/features/castle_hall/feature.gd").READS:
		var stands := RoomArt.placed(Bearing.CASTLE, piece)
		assert_true(stands.has_area(), "%s is there" % piece)
		assert_false(blocked.has(stands.position + Vector2i.UP) and blocked.has(Vector2i(stands.position.x, stands.end.y)), "%s: from behind or before" % piece)
