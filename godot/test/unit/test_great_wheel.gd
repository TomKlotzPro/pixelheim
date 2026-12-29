extends GutTest
## Blackiron's great wheel and its shift (PitShift, PitCrew): the hours they
## keep, and the way the miners walk, over open ground and past nobody's feet.

const DAY := DayNight.DAY_CYCLE_STEPS


## The step at which the clock says `hour`:`minute`, on the third day.
func _at(hour: int, minute := 0) -> float:
	return DAY * 2 + posmod(hour * 60 + minute - DayNight.MORNING_MINUTE, DAY)


func _way() -> Curve2D:
	var line := Curve2D.new()
	for at in PitCrew.HOME:
		line.add_point(at)
	return line


func test_the_wheel_turns_by_day_under_no_lamp_and_stands_the_night_under_one() -> void:
	for hour in 24:
		assert_eq(PitShift.turns(_at(hour, 30)), hour in range(6, 18), "%d:30" % hour)
		assert_ne(PitShift.turns(_at(hour, 30)), PitShift.lamp_lit(_at(hour, 30)), "%d:30" % hour)


func test_the_shift_walks_while_the_wheel_stands() -> void:
	for way: String in PitCrew.HOURS:
		for minute in PitCrew.TAKES:
			var at := int(PitCrew.HOURS[way]) + minute
			@warning_ignore("integer_division")
			assert_false(PitShift.turns(_at(at / 60, at % 60)), "%s, minute %d" % [way, minute])


func test_half_way_through_they_are_all_on_the_road() -> void:
	var length := _way().get_baked_length()
	var first := (length + PitCrew.tail()) / 2.0
	assert_between(first, 0.0, length)
	assert_between(first - PitCrew.tail(), 0.0, length)


func test_the_way_is_open_ground_and_no_door() -> void:
	var map := MapData.load_by_id(PitShift.MAP)
	var line := _way()
	for far in range(0, int(line.get_baked_length()), 2):
		var cell := Packs.cell_of(line.sample_baked(far))
		assert_true(map.is_walkable(cell), "%d px on, %s" % [far, cell])
		assert_false(map.portals.has(cell), "%s is a door" % cell)


func test_the_cart_stays_on_open_ground_before_the_gate() -> void:
	var map := MapData.load_by_id(PitShift.MAP)
	assert_gt(PitCart.LAST / 4.0, 2.0 * (PitCart.END - PitCart.MOUTH) / PitCart.PACE + PitCart.TIPS * PitCart.LOADS.size(), "back down, at four steps a second, before the wheel stops")
	for y in range(int(PitCart.MOUTH), int(PitCart.END) + 1):
		var cell := Packs.cell_of(Vector2(PitCart.RAIL, y))
		assert_true(map.is_walkable(cell) and not map.portals.has(cell), "%s" % cell)


func test_nobody_stands_in_their_way() -> void:
	var line := _way()
	for one: Dictionary in Npcs.on_map(PitShift.MAP, 0, []):
		var feet := MapView.center(Vector2i(one["x"], one["y"]))
		assert_gt(feet.distance_to(line.get_closest_point(feet)), PitCrew.STOPS, one["id"])


func test_every_miner_carries_a_lamp_seen_as_they_come() -> void:
	for one in PitCrew.WHO:
		assert_true(Figures.drawn(one[0]), one[0])
		var lit := FigureArt.lit(Figures.villager(one[0]))
		assert_true(lit.has_animation("walk_down") and lit.has_animation("walk_left"), one[0])
