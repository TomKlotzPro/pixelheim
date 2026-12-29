extends GutTest
## The Frostgate's northern lights (features/northern_lights): which nights
## have them, how strong they are at what hour, and what they lay on whoever
## stands under them.


## The clock at `hour` of `day`'s night (the hours past midnight are its too).
func _at(day: int, hour: float) -> float:
	return day * DayNight.DAY_CYCLE_STEPS + fposmod(hour * 60.0 - DayNight.MORNING_MINUTE, DayNight.DAY_CYCLE_STEPS)


## A day with them, or without, once the book has its stamp; no shower over it.
func _day(lit: bool) -> int:
	for day in range(1, 200):
		if NorthernLights.on_night(day, 0) == lit and range(21, 29).all(func(hour: int) -> bool: return Weather.rain_at(_at(day, hour)) == 0.0):
			return day
	return -1


func test_they_come_up_and_go_with_the_night() -> void:
	var day := _day(true)
	for hour: float in [6.0, 12.0, 21.5, 4.0, 5.0]:
		assert_eq(NorthernLights.at(_at(day, hour), 0), 0.0, "none at %s" % hour)
	for hour: float in [22.25, 23.99, 0.0, 3.25]:
		assert_almost_eq(NorthernLights.at(_at(day, hour), 0), 1.0, 0.001, "whole at %s" % hour)
	var last := 0.0
	for minute in range(0, 46, 5):
		var strong := NorthernLights.at(_at(day, 21.5 + minute / 60.0), 0)
		assert_between(strong - last, 0.0, 0.2, "coming up slowly")
		last = strong


func test_a_heros_first_night_then_two_in_three() -> void:
	var without := _day(false)
	assert_eq(NorthernLights.at(_at(without, 23.0), 0), 0.0)
	assert_eq(NorthernLights.at(_at(without, 23.0), -1), 1.0, "before the first stamp")
	assert_eq(NorthernLights.at(_at(without, 2.0), without), 1.0, "and the night of it")
	var nights := range(1, 1001).filter(func(day: int) -> bool: return NorthernLights.on_night(day, 0)).size()
	assert_between(nights, 620, 710, "about two in three")


func test_none_behind_a_shower() -> void:
	var rained := 0
	for day in range(1, 200):
		for hour in range(23, 27):
			var steps := _at(day, hour)
			assert_almost_eq(NorthernLights.at(steps, -1), 1.0 - Weather.rain_at(steps), 0.001)
			rained += int(Weather.rain_at(steps) == 1.0)
	assert_gt(rained, 0, "some night it pours")


## Their colour on whoever stands there goes with the band overhead: whole at
## the hem, a share of it between two.
func test_what_they_lay_on_a_hero() -> void:
	var lit := 0
	for y in range(0, 700, 10):
		var glow := Curtains.glow_at(Vector2(300, y), 12.0)
		assert_between(glow.a, Curtains.BETWEEN, 1.0)
		lit += int(glow.a > Curtains.BETWEEN)
	assert_between(lit, 30, 55, "bands, with the night between them")
