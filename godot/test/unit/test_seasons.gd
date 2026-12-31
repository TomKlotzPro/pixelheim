extends GutTest
## The year (Seasons): which season a day falls in, where they hold, and how one
## comes in over its first day.


func before_each() -> void:
	Seasons.held = ""


func after_each() -> void:
	Seasons.held = Seasons.PLAIN
	Seasons.held_share = 1.0


func test_a_year_is_four_seasons_of_seven_days() -> void:
	for want: Array in [[0, "spring"], [1, "spring"], [7, "spring"], [8, "summer"], [14, "summer"], [15, "autumn"], [21, "autumn"], [22, "winter"], [28, "winter"], [29, "spring"], [50, "winter"], [57, "spring"]]:
		assert_eq(Seasons.of(want[0]), want[1], "day %d" % want[0])


func test_only_the_open_land_has_them() -> void:
	for map: String in Seasons.LANDS:
		assert_true(FileAccess.file_exists("res://assets/maps/%s.json" % map), map)
		assert_eq(Seasons.on(map, 22), "winter", map)
	for map: String in ["frostgate", "town_house", "castle_garden", "shafts", "vault_3"]:
		assert_eq(Seasons.on(map, 22), "summer", map)


func test_a_season_comes_in_over_its_first_day() -> void:
	assert_eq(Seasons.share(21, 1439.0), 1.0, "autumn whole to its last minute")
	assert_almost_eq(Seasons.share(22, 0.0), Seasons.WAKES, 0.001, "one wakes to the first snow")
	assert_between(Seasons.share(22, 720.0), 0.5, 0.6)
	assert_eq(Seasons.share(23, 0.0), 1.0)
	assert_eq(Seasons.share(1, 0.0), 1.0, "no winter before the first spring")
	assert_lt(Seasons.share(29, 0.0), 1.0, "one before the second")


func test_the_look_hands_over_from_one_to_the_next() -> void:
	var day := float(DayNight.DAY_CYCLE_STEPS)
	assert_eq(Seasons.look(10.5 * day), Vector4(0.0, 1.0, 0.0, 0.0))
	var turn := Seasons.look(22.5 * day)
	assert_almost_eq(turn.w, Seasons.share(22, day / 2.0), 0.001)
	assert_almost_eq(turn.z + turn.w, 1.0, 0.001, "autumn going, winter coming")
	assert_almost_eq(Seasons.look(29.0 * day).w, 1.0 - Seasons.WAKES, 0.001, "winter going, spring coming")


func test_a_held_season_holds_whatever_the_day() -> void:
	Seasons.held = "winter"
	Seasons.held_share = 0.4
	assert_eq(Seasons.on("town", 10), "winter")
	assert_eq(Seasons.on("frostgate", 10), "summer")
	var turn := Seasons.look(0.0)
	assert_almost_eq(turn.w, 0.4, 0.001)
	assert_almost_eq(turn.z, 0.6, 0.001)
