extends GutTest
## The run down the glass mountain on Aske's old sledge (SledgeRun): a way
## through every stretch of it at full speed, the same steering at any number
## of ticks, a knock that costs ground, Rimefang that has whoever brakes or lets
## it go, and a gate to come back to.

var _map: MapData


func before_all() -> void:
	_map = MapData.load_by_id(SledgeRun.MAP)


## A run driven by one who knows the slope, at `ticks` a second, pushing
## `push`: how it went.
func _driven(ticks: int, push: float, company := "") -> SledgeRun:
	var run := SledgeRun.new(_map, company)
	run.met.connect(func(what: String, _where: Vector2, _how: String) -> void:
		if what == "caught":
			run.again())
	var ways := SledgeRun.ways_down(_map)
	while not run.done and run.seconds < 200.0:
		run.step(1.0 / ticks, run.steered(ways), push)
	return run


func test_every_stretch_has_a_way_through() -> void:
	var ways := SledgeRun.ways_down(_map)
	for y in range(_map.spawn.y, ways.size()):
		var open := 0
		for i in ways[y]:
			open += i
		if open < 2:
			fail_test("row %d: no way down from there" % y)
			return
	assert_eq(ways[_map.spawn.y][_map.spawn.x * 2], 1, "and one from the top")


func test_it_comes_down_at_every_pace_in_about_a_minute() -> void:
	for push: float in [-1.0, 0.0, 1.0]:
		var run := _driven(60, push)
		assert_true(run.done, "down, pushed %s" % push)
		assert_eq(run.falls, 0, "never caught, pushed %s" % push)
		assert_lt(run.knocks, 7, "few knocks for who knows the slope, pushed %s" % push)
	assert_between(_driven(60, 0.0).seconds, 55.0, 85.0, "a minute or so by itself")


## A hand that looks up every `slow` seconds and holds left, right or nothing;
## -1 for none on the keys.
func _chased(slow: float, push := 0.0, until := 200.0) -> SledgeRun:
	var run := SledgeRun.new(_map, "chase")
	run.met.connect(func(what: String, _where: Vector2, _how: String) -> void:
		if what == "caught":
			run.again())
	var ways := SledgeRun.ways_down(_map)
	var steer := 0.0
	var left := 0.0
	while not run.done and run.seconds < until:
		left -= 1.0 / 60.0
		if slow >= 0.0 and left <= 0.0:
			left = slow
			var way := run.steered(ways)
			steer = 0.0 if absf(way) < 0.4 else signf(way)
		run.step(1.0 / 60.0, steer, push)
	return run


func test_who_steers_gets_down_and_a_child_in_a_try_or_two() -> void:
	for slow: float in [0.0, 0.3, 0.5, 0.7]:
		var run := _chased(slow)
		assert_true(run.done, "down, looking up every %s s" % slow)
		assert_lt(run.falls, 3, "looking up every %s s" % slow)
	assert_eq(_chased(0.0).falls, 0, "Rimefang never has who steers well")


func test_it_has_whoever_lets_it_go_brakes_or_only_pushes() -> void:
	assert_gt(_chased(-1.0, 0.0, 30.0).falls, 0, "hands off the keys")
	assert_gt(_chased(-1.0, 1.0, 30.0).falls, 0, "pushing with the eyes shut")
	assert_eq(_chased(0.3, -1.0, 4.0).falls, 0, "a moment's braking is forgiven")
	assert_gt(_chased(0.3, -1.0, 12.0).falls, 0, "braking on and on is not")


## A crystal broken through: the sledge leaps on, and the beast slides.
func test_a_crystal_wins_ground() -> void:
	var run := SledgeRun.new(_map, "chase")
	run.at = MapView.center(_map.grid.find_key("ice_column"))
	run.gap = 60.0
	run.speed = SledgeRun.CRUISE
	run.step(1.0 / 60.0, 0.0, 0.0)
	assert_gt(run.speed, SledgeRun.PUSHED)
	assert_gt(run.gap, 85.0)
	assert_eq(run.does, "skids")


## Held left, then right, then let go, at 30 ticks and at 60: the same line.
func test_it_steers_the_same_at_any_number_of_ticks() -> void:
	var ends: Array[Vector2] = []
	for ticks: int in [30, 60]:
		var run := SledgeRun.new(_map, "")
		for i in ticks * 3:
			var t := float(i) / ticks
			run.step(1.0 / ticks, -1.0 if t < 0.6 else (1.0 if t < 1.4 else 0.0), 0.0)
		ends.append(run.at)
	assert_lt(ends[0].distance_to(ends[1]), 2.0, "%s and %s" % ends)


func test_a_knock_costs_speed_and_the_last_gate_takes_them_back() -> void:
	var run := SledgeRun.new(_map, "chase")
	run.speed = SledgeRun.CRUISE
	run.knock("rock", run.at)
	assert_lt(run.speed, SledgeRun.CRUISE * 0.5)
	run.knock("rock", run.at)
	assert_eq(run.knocks, 1, "not twice at once")
	assert_eq(run.gates.size(), 3)
	run.gate = 1
	watch_signals(run)
	run.at = MapView.center(Vector2i(_map.spawn.x, run.gates[1] + 6))
	run.gap = SledgeRun.CATCHES
	run.speed = 0.0
	run.step(1.0 / 60.0, 0.0, -1.0)
	assert_signal_emitted(run, "met")
	assert_eq(run.falls, 1)
	run.again()
	assert_almost_eq(run.at.y, (run.gates[1] + 1.5) * SledgeRun.CELL, 0.1, "back at the last gate")
	assert_gt(run.gap, SledgeRun.BEHIND)


func test_a_race_says_who_was_first() -> void:
	for first: bool in [true, false]:
		var run := SledgeRun.new(_map, "race")
		run.at = Vector2(MapView.center(_map.spawn).x, run.ends - 1.0)
		run.speed = SledgeRun.CRUISE
		run.beast = run.at + Vector2(80, -60 if first else 60)
		run.step(1.0 / 60.0, 0.0, 0.0)
		assert_true(run.done)
		assert_eq(run.won, first)


## Gunnar's medals: the tin one for whoever lets it go by itself, the gold one
## for whoever pushes all the way and knows the slope.
func test_every_medal_is_in_reach() -> void:
	var calm := _driven(60, 0.0).seconds
	var fast := _driven(60, 1.0).seconds
	assert_gte(SledgeWay.medal(calm), 0, "%.1f s by itself" % calm)
	assert_lt(SledgeWay.medal(calm), 2, "%.1f s by itself" % calm)
	assert_eq(SledgeWay.medal(fast), 2, "%.1f s pushed" % fast)
	assert_eq(SledgeWay.medal(0.0), -1, "none before the first")
	assert_eq(SledgeWay.watch(71.4), "1:11.4")


func test_the_first_gold_wins_a_tooth_and_a_slower_run_changes_nothing() -> void:
	GameState.new_game("Tester", "warrior")
	assert_true(Gains.is_empty(SledgeWay.keeps(70.0)), "tin wins its medal and nothing else")
	assert_false(Gains.is_empty(SledgeWay.keeps(55.0)))
	assert_eq(GameState.pack.items.get(SledgeWay.PRIZE, 0), 1)
	SledgeWay.keeps(54.0)
	SledgeWay.keeps(90.0)
	assert_eq(GameState.pack.items.get(SledgeWay.PRIZE, 0), 1, "he has the one gold tooth")
	assert_eq(GameState.world.sledge_best, 54.0)
	GameState.new_game("Tester", "warrior")
	GameState.dirty = false
