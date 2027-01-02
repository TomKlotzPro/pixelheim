extends GutTest
## Blackiron's ironworks (Ironworks, CastingFloor, SlagPot): the heap's heat by the
## clock, the iron by how long ago it was let out, and the ways they stand by.

const DAY := DayNight.DAY_CYCLE_STEPS


## The step at which the clock says `hour`:`minute`, on the third day.
func _at(hour: int, minute := 0) -> float:
	return DAY * 2 + posmod(hour * 60 + minute - DayNight.MORNING_MINUTE, DAY)


func test_the_heap_is_red_as_night_falls_and_dead_by_dawn() -> void:
	assert_eq(SlagPot.heat(_at(12)), 0.0)
	assert_eq(SlagPot.heat(_at(18)), 1.0)
	var last := 1.0
	for hour: int in [19, 20, 21, 22, 23, 0, 1, 2, 3, 4, 5]:
		var now := SlagPot.heat(_at(hour))
		assert_lt(now, last, "%d:00" % hour)
		assert_gt(now, 0.0, "%d:00" % hour)
		last = now
	assert_eq(SlagPot.heat(_at(6)), 0.0)


func test_the_iron_runs_then_cools_then_lies_cold_until_somebody_comes() -> void:
	var root := Node2D.new()
	add_child_autofree(root)
	var standing := Node2D.new()
	root.add_child(standing)
	var map := MapData.load_by_id(Ironworks.MAP)
	var view := MapView.new(map, standing)
	view.plan(map.spawn)
	view.build(root)
	var iron := Ironworks.of(view) as CastingFloor
	var near := CastingFloor.AT
	iron.keep(100.0, near + Vector2(CastingFloor.NEAR * 2, 0), false)
	assert_eq(iron.describe(100.0), "cold", "nobody there to see it")
	iron.keep(100.0, near, false)
	assert_eq(iron.describe(100.0), "runs")
	assert_eq(iron.describe(100.0 + CastingFloor.SPARKS), "cools")
	assert_eq(iron.describe(100.0 + CastingFloor.COLD), "cold")
	iron.keep(100.0 + CastingFloor.COLD, near, false)
	assert_eq(iron.tapped, 100.0, "not again before it is due")
	iron.keep(101.0 + CastingFloor.EVERY, near, false)
	assert_eq(iron.tapped, 101.0 + CastingFloor.EVERY)


func test_it_stands_on_open_ground_and_closes_no_way() -> void:
	var map := MapData.load_by_id(Ironworks.MAP)
	var theirs := {}
	for one: Dictionary in Npcs.on_map(Ironworks.MAP, 0, []):
		theirs[Vector2i(one["x"], one["y"])] = one["id"]
	for cell in Ironworks.taken():
		assert_true(map.is_walkable(cell) and not map.portals.has(cell) and cell != map.spawn, "%s" % cell)
		assert_false(Hamlet.is_way(map.id, map.tile_at(cell)), "%s is the road" % cell)
		assert_does_not_have(theirs, cell)
	assert_true(Ways.kept_open(map, Ironworks.taken()))


func test_his_rails_end_where_he_tips_it() -> void:
	var ends := [Ironworks.RAILS[0], Ironworks.RAILS[-1]].map(func(cell: Vector2i) -> Vector2: return Vector2(cell * MapView.TILE))
	assert_between(SlagPot.HEAD, ends[0].y, ends[0].y + MapView.TILE)
	assert_between(SlagPot.END, ends[1].y, ends[1].y + MapView.TILE)
	for end: Vector2 in ends:
		assert_eq(SlagPot.RAIL, end.x + MapView.TILE / 2.0)
