extends GutTest
## The town hall's clock tells the hour the sky does, and stands at the
## Night of Ash's while the village lies in ruins.


func before_each() -> void:
	GameState.settlement.town_tier = 1


func after_all() -> void:
	GameState.settlement.town_tier = 0
	GameState.world.steps = 0.0


func test_its_hands_follow_the_hour() -> void:
	GameState.world.steps = 0.0
	assert_eq(ClockHands.says(), 6 * 60, "six in the morning")
	GameState.world.steps = 183.0
	assert_eq(ClockHands.says(), 9 * 60, "five minutes at a time")
	assert_has(ClockHands.hand(3 / 12.0, ClockHands.HOUR_HAND), Vector2i(3, 0), "three o'clock points right")
	assert_has(ClockHands.hand(0.5, ClockHands.MINUTE_HAND), Vector2i(0, 4), "half past points down")
	for minute in range(0, 720, ClockHands.TICK):
		for pixel: Vector2i in ClockHands.hand(minute / 720.0, ClockHands.HOUR_HAND) + ClockHands.hand(minute % 60 / 60.0, ClockHands.MINUTE_HAND):
			assert_lte(Vector2(pixel).length(), 5.0, "inside its face at %d" % minute)


func test_it_stopped_on_the_night_of_ash() -> void:
	GameState.settlement.town_tier = 0
	GameState.world.steps = 200.0
	assert_eq(ClockHands.says(), DayNight.minute_of(Prologue.night_steps()) / ClockHands.TICK * ClockHands.TICK)


func test_the_hall_wears_them() -> void:
	assert_true(HouseArt.about("hall").has("clock"), "where its face is")
