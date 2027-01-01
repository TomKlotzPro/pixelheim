extends GutTest
## The climb to the Frostgate (Climb): what shelters from the storm, how long a
## flame lasts, when a gust comes, and that every cairn is within a flame's
## reach of the one before it.

const Hero := preload("res://scripts/player_moves.gd")

var map: MapData


func before_all() -> void:
	map = MapData.load_by_id(Climb.MAP)


func before_each() -> void:
	map.shut = {}
	for cell in Climb.banked():
		map.shut[cell] = true
	for cell in Climb.CAIRNS:
		map.covered[cell] = true


## The steps of the shortest way from one cell to another, [] where there is
## none.
func _way(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	return Climb.ground(map).get_id_path(from, to)


func test_the_lee_of_a_rock_a_fir_and_a_cairn() -> void:
	assert_false(Climb.sheltered(map, Vector2i(28, 45)), "the open road")
	assert_true(Climb.sheltered(map, Climb.CAIRNS[1] + Vector2i.DOWN), "under a cairn")
	assert_true(Climb.sheltered(map, Vector2i(33, 35)), "under the rock by the road")
	for y in map.size.y:
		for x in map.size.x:
			if map.tile_at(Vector2i(x, y)) == "forest":
				assert_true(Climb.sheltered(map, Vector2i(x, y)), "among firs")
				return


func test_a_bank_of_snow_shelters_nobody() -> void:
	for cell in Climb.banked():
		var under := cell + Vector2i.DOWN
		if map.is_walkable(under) and not Climb.stands_tall(map, under + Vector2i(0, -2)) and not Climb.stands_tall(map, under + Vector2i(-1, -1)) and not Climb.stands_tall(map, under + Vector2i(1, -1)) and map.tile_at(under) != "forest":
			assert_false(Climb.sheltered(map, under), "%s" % under)
			return


func test_a_flame_lasts_its_time_in_the_open_and_for_ever_in_the_lee() -> void:
	assert_almost_eq(Climb.burn(1.0, Climb.FLAME_S, false, false), 0.0, 0.001)
	assert_gt(Climb.burn(1.0, Climb.FLAME_S * 0.9, false, false), 0.0)
	assert_eq(Climb.burn(0.4, 100.0, true, true), 0.4, "a gust takes nothing in the lee")
	assert_lt(Climb.burn(1.0, 1.0, false, true), Climb.burn(1.0, 1.0, false, false), "it does in the open")


func test_the_cold_comes_in_the_open_and_goes_in_the_lee() -> void:
	assert_eq(Climb.chill(0.0, Climb.COLD_S, false, true), 1.0)
	assert_eq(Climb.chill(0.0, Climb.COLD_DARK_S, false, false), 1.0, "sooner with no flame")
	assert_eq(Climb.chill(1.0, Climb.WARM_S, true, false), 0.0)


func test_every_cairn_is_within_a_flames_reach_of_the_one_before() -> void:
	var pace := Hero.SPEED * Climb.PACE / MapView.TILE
	for i in Climb.CAIRNS.size() - 1:
		var way := _way(Climb.CAIRNS[i] + Vector2i.DOWN, Climb.CAIRNS[i + 1] + Vector2i.DOWN)
		assert_false(way.is_empty(), "a way from cairn %d" % i)
		var open := way.filter(func(cell: Vector2i) -> bool: return not Climb.sheltered(map, cell)).size()
		assert_lt(open / pace, Climb.FLAME_S * 0.75, "cairn %d: %d cells in the open, a flame has a quarter of it to spare for the gusts" % [i + 1, open])
		assert_between(way.size() / pace, 6.0, 25.0, "cairn %d: a walk, not a journey (%d cells)" % [i + 1, way.size()])
		assert_gt(way.size() - open, 3, "cairn %d: somewhere to stand out of the wind on the way" % (i + 1))


func test_the_storm_is_for_whoever_carries_the_letter_and_nobody_else() -> void:
	var progression := ProgressionState.new()
	assert_false(Climb.on(progression), "nothing to deliver up there yet")
	progression.quests[Climb.LETTER] = {"done": false, "progress": 0}
	assert_true(Climb.on(progression))
	progression.cairns = Climb.CAIRNS.size()
	assert_false(Climb.on(progression), "every cairn lit")
	progression.cairns = 0
	progression.quests[Climb.LETTER]["done"] = true
	assert_false(Climb.on(progression), "an older save's letter, delivered already")
	assert_eq(Climb.lit(progression), Climb.CAIRNS.size(), "and its cairns lit")


func test_a_fall_wakes_by_the_last_fire() -> void:
	var progression := ProgressionState.new()
	assert_eq(Climb.waking(progression), Climb.CAIRNS[0] + Vector2i.DOWN)
	progression.cairns = 3
	assert_eq(Climb.waking(progression), Climb.CAIRNS[2] + Vector2i.DOWN)


func test_a_gust_is_the_same_each_time_and_comes_from_both_sides() -> void:
	assert_eq(Climb.gust(4), Climb.gust(4))
	var sides := {}
	for n in 12:
		var gust := Climb.gust(n)
		sides[gust["from"]] = true
		assert_between(float(gust["lull"]), Climb.LULL.x, Climb.LULL.y)
	assert_eq(sides.size(), 2)


## Read as arrows, they have to be: each rag flies where the road goes next.
func test_a_wands_rag_flies_where_the_way_goes() -> void:
	var west: Array[Vector2i] = []
	for x in 8:
		west.append(Vector2i(20 - x, 30))
	assert_eq(ClimbLayer.wand_at(west, 1), "wand_west")
	west.reverse()
	assert_eq(ClimbLayer.wand_at(west, 1), "wand")
	assert_eq(ClimbLayer.wand_at([Vector2i(5, 9), Vector2i(5, 8), Vector2i(5, 7)], 0), "wand_up")
	for i in Climb.CAIRNS.size() - 1:
		var way := _way(Climb.CAIRNS[i] + Vector2i.DOWN, Climb.CAIRNS[i + 1] + Vector2i.DOWN)
		for n in way.size() - ClimbLayer.WANDS:
			var on := way[n + ClimbLayer.WANDS].x - way[n].x
			var said := ClimbLayer.wand_at(way, n)
			if said != "wand_up":
				assert_eq(said, "wand_west" if on < 0 else "wand", "cairn %d, step %d" % [i, n])


func test_a_gust_is_seen_two_seconds_before_it_blows() -> void:
	assert_gte(Climb.TOLD_S, 2.0)
