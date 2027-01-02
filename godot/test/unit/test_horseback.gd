extends GutTest
## Tomorrow's rules (Horseback): where he goes, when he canters, how his hooves fall.

var reach := MapData.load_by_id("overworld")


func test_he_goes_over_the_land_and_stops_at_a_roof() -> void:
	for map_id: String in ["overworld", "frostgate", "mirefen", "deepwood", "saltmere", "mountain_road"]:
		assert_true(Horseback.goes(map_id), map_id)
	for map_id: String in ["town", "town_inn", "offing", "crypt_1", "summit"]:
		assert_false(Horseback.goes(map_id), map_id)


func test_the_villages_gate_is_shut_to_him_and_the_next_country_is_not() -> void:
	var gates := reach.portals.keys().filter(func(cell: Vector2i) -> bool: return reach.portals[cell]["mapId"] == "town")
	assert_gt(gates.size(), 0)
	for cell: Vector2i in reach.portals:
		assert_eq(Horseback.shut(reach, cell), not Horseback.goes(reach.portals[cell]["mapId"]), str(cell))
	assert_false(Horseback.open(reach, gates[0] + Vector2i(0, -2), Vector2i.DOWN))


func test_he_keeps_a_gait_he_is_in_down_to_a_little_under_it() -> void:
	assert_eq(Horseback.gait("walk", Horseback.TROT), "trot")
	assert_eq(Horseback.gait("trot", Horseback.CANTER), "canter")
	var between := Horseback.CANTERS_AT * (Horseback.KEEPS + 1.0) / 2.0
	assert_eq([Horseback.gait("trot", between), Horseback.gait("canter", between)], ["trot", "canter"])
	assert_eq(Horseback.gait("trot", 0.1), "walk")


func test_a_trot_is_two_beats_a_canter_three_and_then_nothing() -> void:
	for gait: String in Horseback.BEATS:
		var heard: Array[int] = []
		for frame in int(Horseback.FRAMES):
			heard.append(Horseback.beats(gait, frame, 1.0))
		assert_eq(heard.reduce(func(a: int, b: int) -> int: return a + b), Horseback.BEATS[gait].size(), gait)
		if gait == "canter":
			assert_eq(heard.slice(4), [0, 0, 0, 0], "nothing of him on the ground")


func test_from_wherever_he_comes_there_is_a_way_to_them() -> void:
	var to := Vector2i(Horseback.HOME["x"], Horseback.HOME["y"])
	assert_true(reach.is_walkable(to))
	var ways := Horseback.ways_to(reach, to, 20)
	assert_gt(ways.size(), 200)
	for from: Vector2i in [ways.keys()[-1], ways.keys()[ways.size() / 2]]:
		var at := from
		for _step in ways.size():
			at = ways[at]
			assert_true(reach.is_walkable(at))
			if at == to:
				break
		assert_eq(at, to)


func test_he_waits_beside_the_gate_not_in_it() -> void:
	for cell: Vector2i in reach.portals:
		if Horseback.shut(reach, cell):
			var beside := Horseback.beside(reach, cell)
			assert_true(reach.is_walkable(beside) and not reach.portals.has(beside), "%s: %s" % [cell, beside])
			assert_true(reach.is_walkable(beside + Vector2i(0, 2)), "no wall before him: %s" % beside)
