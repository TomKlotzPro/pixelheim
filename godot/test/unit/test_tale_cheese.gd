extends GutTest
## The cheese's course and its rules (CheeseRun): open ground at every age, a
## wheel that never loses its runner nor waits for one, and every ending reached.

const Sq := preload("res://test/unit/test_square.gd")
const TICK := 1.0 / 60.0
const PACE := 95.0


## The course run by somebody who keeps to it (`cuts` ahead of them), as well as
## `skill` of a hero's own pace; one who `dives` rolls at it a third of a second
## after the cap comes up.
func _run(skill: float, dives := false, cuts := 26.0) -> CheeseRun:
	var run := CheeseRun.new()
	var hero := run.at() + Vector2(-20, 0)
	var sees := 0.0
	var rolls := 0.0
	while not run.done and run.seconds < 120.0:
		var to := run.at() + run.way() * minf(cuts, hero.distance_to(run.at()))
		rolls -= TICK
		sees = sees + TICK if dives and rolls <= 0.0 and run.in_a_dive(hero) else 0.0
		if sees > 0.33:
			rolls = 0.2
		hero = hero.move_toward(to, (250.0 if rolls > 0.0 else PACE * skill) * TICK)
		run.tick(TICK, hero, PACE, rolls > 0.0)
	return run


func test_the_course_is_open_ground_at_every_age() -> void:
	var sq := Sq.new()
	var run := CheeseRun.new()
	for age in [2, 3, 4]:
		for market in [false, true]:
			var map: MapData = sq._town(age, market, false)
			var shut := {}
			for px in range(0, int(run.far), 4):
				var cell := Packs.cell_of(run.curve.sample_baked(px))
				if not map.is_walkable(cell):
					shut[cell] = true
			assert_eq(shut, {}, "age %d, market %s" % [age, market])
	sq.free()


func test_every_ending_is_somebodys() -> void:
	assert_eq(CheeseRun.ending(0), "arms")
	assert_eq(CheeseRun.ending(3), "gate")
	assert_eq(CheeseRun.ending(6), "river")
	assert_eq(CheeseRun.ending(12), "caught")


func test_it_neither_loses_its_runner_nor_waits() -> void:
	var said := []
	for skill: float in [0.0, 0.75, 0.9, 1.0]:
		var run := _run(skill)
		said.append([skill, run.hands, snappedf(run.seconds, 0.1), run.lost])
	gut.p(said)
	assert_true(said[0][3], "nobody after it: it stops cleanly")
	for row: Array in said.slice(1):
		assert_false(row[3], "%s: run to its end" % row[0])
		assert_between(float(row[2]), 32.0, 70.0, "%s: as long as a good run" % row[0])
	assert_gte(int(said[3][1]), 5, "a good runner has hands on it")
	assert_gt(int(said[3][1]), int(said[1][1]), "and more than a slow one")


func test_a_dive_every_few_steps_catches_it() -> void:
	for skill: float in [0.8, 0.9, 1.0]:
		var run := _run(skill, true)
		gut.p([skill, run.hands, snappedf(run.seconds, 0.1)])
		assert_between(run.hands, 9 if skill > 0.85 else 7, 15, "%s: caught, and it bolted after each" % skill)
		assert_between(run.seconds, 32.0, 70.0, "%s: as long as a good run" % skill)


func test_what_it_meets_comes_in_the_streets_order() -> void:
	var run := CheeseRun.new()
	var met: PackedStringArray = []
	while not run.done:
		met.append_array(run.tick(TICK, run.at() + Vector2(30, 0), PACE))
	assert_eq(Array(met).filter(func(what: String) -> bool: return CheeseRun.MEETS.has(what)), CheeseRun.MEETS.keys())


func test_the_others_hands_hold_all_day() -> void:
	assert_eq(CheeseRun.others(12), CheeseRun.others(12))
	for day in 40:
		assert_between(int(CheeseRun.others(day)["kid_pip"]), 3, 6)
