extends GutTest
## areas: travel
## Undertow (Undertow): its sea goes out and comes back over the whole of it, twice a
## day, and everything one goes there for is reached on foot while it is out.


func before_each() -> void:
	GameState.new_game("Tom", "warrior")


func after_all() -> void:
	GameState.new_game("Tom", "warrior")


func test_the_sea_goes_out_and_comes_back() -> void:
	assert_eq(Undertow.level(0.0), Undertow.HIGH)
	assert_almost_eq(Undertow.level(Undertow.EBB_S), 0.0, 0.01)
	assert_eq(Undertow.level(Undertow.EBB_S + Undertow.DRY_S * 0.5), 0.0)
	var was := 0.0
	for tick in range(int(Undertow.EBB_S + Undertow.DRY_S), 400):
		var now := Undertow.level(tick)
		assert_gte(now, was, "it only comes back, at %d" % tick)
		was = now
	assert_eq(was, Undertow.HIGH)
	assert_true(Undertow.over(400.0))


func test_two_tides_a_day_and_each_waits_for_company() -> void:
	var day := 3 * DayNight.DAY_CYCLE_STEPS
	assert_eq(Undertow.tide_of(day + 1439.0) - Undertow.tide_of(day - 1.0), 2)
	GameState.world.steps = day + 120.0
	assert_true(Undertow.waits(GameState))
	Undertow.spend(GameState)
	assert_false(Undertow.waits(GameState))
	GameState.world.steps = Undertow.next_tide(GameState.world.steps)
	assert_true(Undertow.waits(GameState), "the evening's")


func test_they_come_back_the_first_night_of_winter() -> void:
	GameState.world.steps = 22 * DayNight.DAY_CYCLE_STEPS + Undertow.EVENING + 60
	assert_false(Undertow.they_come(GameState), "Marin hasn't spoken of it")
	GameState.mark_seen(Undertow.SIGN)
	assert_true(Undertow.they_come(GameState))
	assert_false(Undertow.waits(GameState), "the sea stays in for them")
	GameState.world.steps += DayNight.DAY_CYCLE_STEPS
	assert_false(Undertow.they_come(GameState))


## From the green to every window, over the canal.
func test_every_window_is_walked_to() -> void:
	var sea := MapData.load_by_id(Offing.MAP)
	for box: Rect2i in Undertow.HOUSES.values() + [Undertow.BELFRY]:
		for y in range(box.position.y, box.end.y):
			for x in range(box.position.x, box.end.x):
				sea.covered[Undertow.at(Vector2i(x, y))] = true
	var from: Vector2i = Offing.ISLES[Undertow.ISLE]["landings"][0]
	var out := {from: true}
	var next := [from]
	while not next.is_empty():
		var cell: Vector2i = next.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if not out.has(cell + step) and sea.is_walkable(cell + step):
				out[cell + step] = true
				next.append(cell + step)
	for id: String in Undertow.HOUSES:
		var block: Rect2i = Undertow.HOUSES[id]
		assert_true(out.has(Undertow.at(Vector2i(block.position.x + 1, block.end.y))), id)
		assert_eq(Undertow.house_at(Undertow.at(Vector2i(block.position.x + 1, block.end.y - 1))), id)
	for cell in Undertow.streets():
		assert_true(sea.tile_at(cell) == "sand", "a street is sand in the sketch: %s" % cell)
