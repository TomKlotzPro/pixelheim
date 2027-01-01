extends GutTest
## The day/night wheel: its clock, when night falls, where the sun stands
## and when the evening's windows light.


func test_the_evenings_windows_light_one_by_one_before_the_lamps() -> void:
	# PIX-526: each window at its own minute through the dusk.
	var cells: Array[Vector2i] = []
	for i in 200:
		cells.append(Vector2i(i % 23 + 3, 5 + 2 * floori(i / 23.0)))
	var lit := func(share: float) -> int:
		return cells.filter(func(cell: Vector2i) -> bool: return DayNight.lit_before_night(share * DayNight.DAY_CYCLE_STEPS, cell)).size()
	assert_gt(DayNight.WINDOWS_FIRST, 0.47, "inside the dusk")
	assert_eq(lit.call(DayNight.WINDOWS_FIRST - 0.002), 0, "none before the first")
	assert_eq(lit.call(DayNight.WINDOWS_LAST + 0.001), cells.size(), "all by the last")
	assert_false(DayNight.is_night((DayNight.WINDOWS_LAST + 0.001) * DayNight.DAY_CYCLE_STEPS), "before the lamps")
	var half: int = lit.call((DayNight.WINDOWS_FIRST + DayNight.WINDOWS_LAST) / 2.0)
	assert_between(half, 50, 150, "about half by the halfway minute")
	var before := 0
	for minute in range(0, 91, 10):
		var now: int = lit.call(DayNight.WINDOWS_FIRST + minute / 1440.0)
		assert_gte(now, before, "none goes out again")
		before = now
	for share: float in [0.25, 0.7, 0.95]:
		assert_eq(lit.call(share), 0, "none by day, at night (is_night's) or at dawn: %s" % share)
	var steps := (DayNight.WINDOWS_FIRST + DayNight.WINDOWS_LAST) / 2.0 * DayNight.DAY_CYCLE_STEPS
	for cell in cells:
		assert_eq(DayNight.lit_before_night(steps, cell), DayNight.lit_before_night(steps, cell), "each its own minute, every time")


func test_a_day_is_a_day_of_minutes() -> void:
	# A step walked is a minute (PIX-246): the day starts at six.
	assert_eq(DayNight.DAY_CYCLE_STEPS, 1440)
	assert_eq(DayNight.clock(0.0), Vector2i(6, 0))
	assert_eq(DayNight.clock(90.0), Vector2i(7, 30))
	assert_eq(DayNight.clock(18 * 60.0), Vector2i(0, 0), "midnight")
	assert_eq(DayNight.clock(DayNight.DAY_CYCLE_STEPS + 1.0), Vector2i(6, 1), "the next day")
	assert_true(DayNight.is_night(DayNight.DAY_CYCLE_STEPS * 0.7), "night by the evening's end")


func test_a_night_sleeps_till_the_next_morning() -> void:
	var evening := DayNight.DAY_CYCLE_STEPS * 2.6
	assert_eq(DayNight.next_morning(evening), DayNight.DAY_CYCLE_STEPS * 3.0)
	assert_eq(DayNight.clock(DayNight.next_morning(evening)), Vector2i(6, 0))
	assert_false(DayNight.is_night(DayNight.next_morning(evening)), "it's day")
	# Dozing off just after dawn still sleeps a whole day round.
	assert_eq(DayNight.next_morning(DayNight.DAY_CYCLE_STEPS * 3.0), DayNight.DAY_CYCLE_STEPS * 4.0)


## A bed wakes the hero when they ask it to: the next time the clock shows it,
## today if it is still to come, tomorrow if not.
func test_a_sleeper_wakes_at_the_hour_they_asked_for() -> void:
	assert_eq(Upkeep.WAKES.map(func(until: int) -> Vector2i: return DayNight.clock(until)), [Vector2i(6, 0), Vector2i(12, 0), Vector2i(18, 0), Vector2i(22, 0)])
	var ten := 4.0 * 60.0
	var midnight := 18.0 * 60.0
	assert_eq(DayNight.next_at(ten, 360), 360.0, "a nap till noon")
	assert_eq(DayNight.next_at(360.0, 360), 1800.0, "at noon, till noon: tomorrow's")
	assert_eq(DayNight.next_at(midnight, 360), 1800.0, "the night, and the morning after it")
	assert_eq(DayNight.next_at(midnight, 960), 1440.0 + 960.0, "past ten already: tomorrow's night")
	assert_eq(DayNight.next_at(midnight, 0), DayNight.next_morning(midnight))


## The sun of the scenery's shadows (PIX-449): highest at noon, low and
## faint at dawn and dusk, gone through the lamps' night.
func test_the_sun_is_highest_at_noon_and_gone_at_night() -> void:
	var day := float(DayNight.DAY_CYCLE_STEPS)
	var noon := DayNight.sun(0.25 * day)
	assert_almost_eq(noon.z, 1.0, 0.001, "full strength at noon")
	assert_almost_eq(Vector2(noon.x, noon.y).length(), DayNight.SHADOW_NOON, 0.001, "and shortest")
	var dusk := DayNight.sun(0.5 * day)
	assert_between(dusk.z, 0.1, 0.9, "fainter at dusk")
	assert_gt(Vector2(dusk.x, dusk.y).length(), Vector2(noon.x, noon.y).length(), "and longer")
	assert_lte(Vector2(dusk.x, dusk.y).length(), DayNight.SHADOW_LONGEST + 0.001, "never past the longest")
	for night: float in [0.59, 0.7, 0.85, 0.91]:
		assert_eq(DayNight.sun(night * day), Vector3.ZERO, "none at %.2f of the day" % night)
		assert_true(DayNight.is_night(night * day), "%.2f is the lamps' night" % night)
	assert_gt(DayNight.sun(0.95 * day).z, 0.0, "up again after the night's end")
	assert_almost_eq(DayNight.sun(0.3 * day).z, DayNight.sun(3.3 * day).z, 0.001, "every day alike")


## The moon's shadows come in after the sun's have gone, and go before the
## sun's are back: neither pops.
func test_the_moons_shadows_come_after_the_suns() -> void:
	for minute in range(DayNight.DAY_CYCLE_STEPS):
		var dark := Lights.darkness(Lights.outdoor(minute))
		if DayNight.sun(minute).z == 0.0 and DayNight.sun(minute - 1).z > 0.0 or DayNight.sun(minute + 1).z > 0.0 and DayNight.sun(minute).z == 0.0:
			assert_almost_eq(DayNight.moon_cast(dark).z, 0.0, 0.01, "none yet at %s" % DayNight.clock(minute))
	var deep := DayNight.moon_cast(1.0)
	assert_almost_eq(deep.z, DayNight.MOON_SHADE, 0.001, "whole in the night")
	assert_almost_eq(Vector2(deep.x, deep.y).normalized().dot(DayNight.SHADOW_WAY.normalized()), 1.0, 0.001, "the way the sun's fall")


## Round with the hours as a sundial's, and never to the west or the north: our
## art is lit from the upper left.
func test_the_shadows_turn_with_the_hours() -> void:
	var last := -INF
	for share: float in [-0.05, 0.0, 0.1, 0.25, 0.4, 0.55]:
		var sun := DayNight.sun(share * DayNight.DAY_CYCLE_STEPS)
		var way := Vector2(sun.x, sun.y).angle()
		assert_between(way, 0.0, PI / 4.0, "between east and south-east at %.2f" % share)
		assert_gt(way, last, "further round at %.2f" % share)
		last = way
	var noon := DayNight.sun(0.25 * DayNight.DAY_CYCLE_STEPS)
	assert_almost_eq(Vector2(noon.x, noon.y).angle(), DayNight.SHADOW_WAY.angle(), 0.001, "halfway at noon")
