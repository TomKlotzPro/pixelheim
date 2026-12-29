extends GutTest
## Greyhold's starlings (features/starlings): which evenings the flock comes,
## between which hours, and that a flight ends with every bird gone down.


## The clock at `hour` of `day`.
func _at(day: int, hour: float) -> float:
	return day * DayNight.DAY_CYCLE_STEPS + hour * 60.0 - DayNight.MORNING_MINUTE


func test_they_come_between_the_afternoon_and_the_lamps() -> void:
	var dry := -1
	for day in range(1, 200):
		if range(6, 24).all(func(hour: int) -> bool: return Weather.rain_at(_at(day, hour)) == 0.0) and StarlingDusk.on_evening(day, 0):
			dry = day
			break
	for hour: float in [7.0, 12.0, 17.5, 19.0, 22.0]:
		assert_eq(StarlingDusk.day_at(_at(dry, hour), 0), -1, "none at %s" % hour)
	for hour: float in [17.75, 18.25, 18.8]:
		assert_eq(StarlingDusk.day_at(_at(dry, hour), 0), dry, "there at %s" % hour)


func test_a_heros_first_evening_then_about_two_in_three() -> void:
	var evenings := range(1, 1001).filter(func(day: int) -> bool: return StarlingDusk.on_evening(day, 0)).size()
	assert_between(evenings, 600, 700)
	assert_true(range(1, 50).all(func(day: int) -> bool: return StarlingDusk.on_evening(day, -1)), "every one before the first stamp")
	assert_true(range(1, 50).all(func(day: int) -> bool: return StarlingDusk.on_evening(day, day)), "and the evening of it")


func test_never_in_the_rain() -> void:
	var rained := 0
	for day in range(1, 300):
		if Weather.rain_at(_at(day, 18.25)) > 0.0:
			rained += 1
			assert_eq(StarlingDusk.day_at(_at(day, 18.25), -1), -1)
	assert_gt(rained, 0, "some evening it rains")


## The shader's hours are the script's.
func test_the_shader_flies_by_the_scripts_clock() -> void:
	var code := FileAccess.get_file_as_string("res://shaders/starlings.gdshader")
	assert_string_contains(code, "const float COME = %.1f;" % Starlings.COME)
	assert_string_contains(code, "const float ROOST = %.1f;" % Starlings.ROOST)
	assert_gt(Starlings.LASTS, Starlings.ROOST + 5.5 + 7.0 + 3.0, "the last late one is down")
