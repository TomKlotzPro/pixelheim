extends GutTest
## The Mirefen's fireflies that light together (features/fireflies): which
## nights they do and how many are out at what hour, and where they keep.


## The clock at `hour` of `day`'s night (the hours past midnight are its too).
func _at(day: int, hour: float) -> float:
	return day * DayNight.DAY_CYCLE_STEPS + fposmod(hour * 60.0 - DayNight.MORNING_MINUTE, DayNight.DAY_CYCLE_STEPS)


## A night that has them, or not, once the book has its stamp; no shower.
func _day(lit: bool) -> int:
	for day in range(1, 200):
		if FireflyNights.on_night(day, 0) == lit and range(21, 28).all(func(hour: int) -> bool: return Weather.rain_at(_at(day, hour)) == 0.0):
			return day
	return -1


func test_they_come_out_and_go_with_the_night() -> void:
	var day := _day(true)
	for hour: float in [3.0, 5.0, 6.0, 12.0, 18.0, 21.0]:
		assert_eq(FireflyNights.at(_at(day, hour), 0), 0.0, "none at %s" % hour)
	for hour: float in [22.0, 23.99, 0.0, 2.0]:
		assert_almost_eq(FireflyNights.at(_at(day, hour), 0), 1.0, 0.001, "all out at %s" % hour)
	assert_between(FireflyNights.at(_at(day, 21.5), 0), 0.3, 0.7, "coming out")


func test_a_heros_first_night_then_about_one_in_two() -> void:
	var without := _day(false)
	assert_eq(FireflyNights.at(_at(without, 23.0), 0), 0.0)
	assert_eq(FireflyNights.at(_at(without, 23.0), -1), 1.0, "before the first stamp")
	assert_eq(FireflyNights.at(_at(without, 1.0), without), 1.0, "and the night of it")
	var nights := range(1, 1001).filter(func(day: int) -> bool: return FireflyNights.on_night(day, 0)).size()
	assert_between(nights, 500, 600)


func test_none_while_a_shower_crosses() -> void:
	var rained := 0
	for day in range(1, 200):
		for hour in range(22, 26):
			var steps := _at(day, hour)
			assert_almost_eq(FireflyNights.at(steps, -1), 1.0 - Weather.rain_at(steps), 0.001)
			rained += int(Weather.rain_at(steps) == 1.0)
	assert_gt(rained, 0, "some night it pours")


## The shader's own numbers are the script's.
func test_the_shader_runs_its_waves_as_the_script_does() -> void:
	var code := FileAccess.get_file_as_string("res://shaders/fireflies.gdshader")
	assert_string_contains(code, "const float SPEED = %.1f;" % FireflySwarm.SPEED)
	assert_string_contains(code, "const float BEAT = %.1f;" % FireflySwarm.BEAT)
	assert_string_contains(code, "uniform vec3 wake[%d];" % FireflySwarm.MARKS)
