extends GutTest
## Sheep as they go (Flock): a shepherd who walks well has them all in without one running, within
## the minute or so it is meant to last; who runs at them scatters them; the odd one is led in.

const PEN := Rect2(912, 528, 104, 46)
const FIELD := Rect2(800, 416, 216, 158)
const PACE := 78.0


func _flock(count: int, seed: int) -> Flock:
	var dice := RandomNumberGenerator.new()
	dice.seed = seed
	var spots := PackedVector2Array()
	for i in count:
		spots.append(Vector2(dice.randf_range(812, 1000), dice.randf_range(426, 506)))
	# (There is room to walk all round the meadow, as there is in the village.)
	return Flock.new(spots, 0, FIELD, PEN, Vector2(PEN.position.x, 554), 30.0, func(spot: Vector2) -> bool: return FIELD.grow(40.0).has_point(spot), seed)


static func walks(flock: Flock, hero: Vector2, delta: float) -> Vector2:
	return (hero + flock.shepherded(hero) * PACE * delta).clamp(FIELD.position - Vector2(16, 16), FIELD.end)


func test_walked_well_they_all_go_in_and_none_ran() -> void:
	var superb := 0
	for seed in 12:
		var flock := _flock(6 + seed % 4, seed + 1)
		var hero := Vector2(896, 548)
		var took := 0.0
		while not flock.all_in() and took < 150.0:
			hero = walks(flock, hero, 1.0 / 60.0)
			flock.step(1.0 / 60.0, hero)
			took += 1.0 / 60.0
		gut.p("seed %d: %d sheep, %.0f s, %d ran, %s" % [seed + 1, flock.at.size(), took, flock.ran, "all in" if flock.all_in() else "still out %s" % [flock.loose()]])
		assert_true(flock.all_in(), "all in (seed %d)" % (seed + 1))
		assert_lt(took, 90.0, "in a minute and a half at most (seed %d)" % (seed + 1))
		superb += int(flock.grade() == Afternoons.SUPERB)
	assert_gt(superb, 7, "walking well is superb more often than not")


func test_with_no_room_behind_them_they_are_pressed_from_the_side() -> void:
	# A cart in the corner, and they stand against it.
	var cart := Rect2(790, 406, 75, 45)
	var flock := Flock.new(PackedVector2Array([Vector2(960, 500), Vector2(838, 472), Vector2(852, 480), Vector2(866, 474), Vector2(850, 496)]), 0, FIELD, PEN, Vector2(PEN.position.x, 554), 30.0,
		func(spot: Vector2) -> bool: return FIELD.grow(40.0).has_point(spot) and not cart.has_point(spot))
	var hero := Vector2(900, 440)
	var took := 0.0
	while not flock.all_in() and took < 60.0:
		var goes := flock.shepherded(hero) * PACE / 60.0
		for way: Vector2 in [goes, Vector2(goes.x, 0), Vector2(0, goes.y)]:
			if not cart.has_point(hero + way):
				hero += way
				break
		flock.step(1.0 / 60.0, hero)
		took += 1.0 / 60.0
	assert_true(flock.all_in(), "still out %s, hero %s" % [flock.loose(), hero])


func test_from_over_the_hurdles_the_way_in_is_round_by_the_gate() -> void:
	var flock := Flock.new(PackedVector2Array([Vector2(940, 500)]), 0, FIELD, PEN, Vector2(PEN.position.x, 554), 30.0, func(_spot: Vector2) -> bool: return true)
	var hero := Vector2(960, 516)
	for i in 60 * 8:
		var to := hero + flock.shepherded(hero) * PACE / 60.0
		if not flock.passes(hero, to):
			fail_test("over a hurdle at %s" % hero)
			return
		hero = to
		flock.step(1.0 / 60.0, hero)
	assert_true(flock.all_in(), "she is at %s, hero %s" % [flock.at[0], hero])


func test_pushed_straight_at_something_they_go_round_it() -> void:
	var den := [Rect2(900, 440, 24, 24)]
	var flock := Flock.new(PackedVector2Array([Vector2(820, 430), Vector2(912, 466)]), 0, FIELD, PEN, Vector2(PEN.position.x, 554), 30.0,
		func(spot: Vector2) -> bool: return not (den[0] as Rect2).has_point(spot))
	for i in 60 * 3:
		flock.step(1.0 / 60.0, flock.at[1] * Vector2(0, 1) + Vector2(912, 30))
	assert_false(Rect2(896, 436, 32, 32).has_point(flock.at[1]), "it is at %s" % flock.at[1])
	# Under something that touches the pen's corner, the one way out is back.
	den[0] = Rect2(903, 512, 18, 17)
	flock.at[1] = Vector2(910, 529)
	for i in 60 * 2:
		flock.step(1.0 / 60.0, Vector2(906, 561))
	assert_false(Rect2(900, 510, 24, 24).has_point(flock.at[1]), "out of the corner: %s" % flock.at[1])


func test_run_at_one_bolts_and_it_is_known() -> void:
	var flock := _flock(6, 3)
	flock.step(1.0 / 60.0, flock.at[2] + Vector2(5, 0))
	assert_gt(flock.ran, 0)
	assert_eq(flock.grade(), Afternoons.POOR, "shut with some still out")
	var was := flock.at[2]
	for i in 30:
		flock.step(1.0 / 60.0, was + Vector2(5, 0))
	assert_gt(was.distance_to(flock.at[2]), 30.0, "off it goes")


func test_left_alone_they_graze_and_keep_together() -> void:
	var flock := _flock(8, 5)
	for i in 60 * 40:
		flock.step(1.0 / 60.0, Vector2(2000, 2000))
	var mid := Vector2.ZERO
	for spot in flock.at:
		mid += spot / flock.at.size()
	for spot in flock.at:
		assert_lt(spot.distance_to(mid), 110.0)
	assert_eq(flock.ran, 0)


func test_the_odd_one_comes_along_behind() -> void:
	var flock := _flock(6, 7)
	var hero := flock.at[0] + Vector2(-70, 0)
	for i in 60 * 4:
		flock.step(1.0 / 60.0, hero)
	assert_lt(flock.at[0].distance_to(hero), Flock.HEEL + 6.0)


func test_one_that_begins_shut_in_steps_out() -> void:
	var flock := Flock.new(PackedVector2Array([Vector2(810, 430), Vector2(880, 470)]), 0, FIELD, PEN, Vector2(PEN.position.x, 554), 30.0,
		func(spot: Vector2) -> bool: return not Rect2(872, 462, 16, 16).has_point(spot))
	for i in 60 * 2:
		flock.step(1.0 / 60.0, flock.at[1] + Vector2(-30, 0))
	assert_gt(flock.at[1].x, 888.0, "off the scarecrow's feet")


func test_the_dog_by_the_gate_lets_the_odd_one_by() -> void:
	var flock := Flock.new(PackedVector2Array([Vector2(858, 548)]), 0, FIELD, PEN, Vector2(PEN.position.x, 554), 30.0, func(spot: Vector2) -> bool: return FIELD.has_point(spot))
	var hero := Vector2(884, 552)
	for i in 60 * 6:
		hero = hero.move_toward(PEN.get_center(), 1.0)
		flock.step(1.0 / 60.0, hero, Vector2(890, 572))
	assert_true(flock.all_in(), "she is at %s" % flock.at[0])
