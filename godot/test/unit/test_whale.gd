extends GutTest
## The old whale off Saltmere (WhalePass): once or twice a day and never in a
## storm, far out until the lighthouse burns and into the bay with her calf
## after, over deep water from end to end.

## How far her sides reach off her middle, in pixels: heading along her way.
const REACH := {"bay": Rect2(-70, -17, 140, 34), "far": Rect2(-17, -52, 34, 118)}


func test_once_or_twice_a_day_and_never_in_a_storm() -> void:
	var seen := {}
	for step in range(0, DayNight.DAY_CYCLE_STEPS * 40, 10):
		var hour := WhalePass.hour_at(step)
		if hour != "":
			seen[hour] = seen.get(hour, 0) + 1
			assert_eq(Weather.storm_at(step), 0.0, "a storm at %d" % step)
	var days := {}
	for hour: String in seen:
		days[hour.get_slice(" ", 0)] = days.get(hour.get_slice(" ", 0), 0) + 1
	assert_between(days.size(), 30, 41, "most days have her")
	assert_eq(days.values().max(), 2)
	for hour: String in WhalePass.HOURS:
		assert_true(seen.keys().any(func(name: String) -> bool: return name.ends_with(hour)), hour)


func test_her_hours_are_the_clocks() -> void:
	# Step 0 is six in the morning (DayNight).
	var at := func(hour: float) -> float: return fposmod(hour - 6.0, 24.0) * 60
	for step in range(0, DayNight.DAY_CYCLE_STEPS * 12, 10):
		var hour := WhalePass.hour_at(step).get_slice(" ", 1)
		var now := fposmod(step, DayNight.DAY_CYCLE_STEPS)
		match hour:
			"dawn": assert_true(now >= at.call(4.5) or now < at.call(7.5), "dawn at %d" % now)
			"dusk": assert_between(now, at.call(17), at.call(20))
			"moon": assert_between(now, at.call(22.5), at.call(25.5))


func test_she_comes_in_once_the_lighthouse_burns() -> void:
	var post := PostState.new()
	assert_eq(WhalePass.way(post), "far")
	for mark: int in Hubs.marks():
		assert_eq(WhalePass.way(post), "far", "before her %dth letter" % mark)
		while Routes.count(post, "saltmere") < mark:
			Routes.tally(post, "saltmere", "bram", 1)
	assert_eq(WhalePass.way(post), "bay")


func test_never_over_the_land_nor_the_jetty() -> void:
	var map := MapData.load_by_id(WhalePass.MAP)
	for way: String in WhalePass.WAYS:
		var second := 0.0
		while not WhalePass.now(way, second).is_empty():
			var reach: Rect2 = REACH[way]
			var at: Vector2 = WhalePass.now(way, second)["at"]
			for corner: Vector2 in [Vector2.ZERO, Vector2(0.5, 0), Vector2(1, 0), Vector2(0, 1), Vector2(0.5, 1), Vector2(1, 1)]:
				var cell := Packs.cell_of(at + reach.position + reach.size * corner)
				if Rect2i(Vector2i.ZERO, map.size).has_point(cell):
					assert_true(map.tile_at(cell) in ["sea", "deep_sea"], "%s at %.1f s: %s is %s" % [way, second, cell, map.tile_at(cell)])
			second += 0.5
		assert_between(second, 30.0, 45.0, way)


func test_her_calf_comes_only_into_the_bay_and_breathes_twice_as_often() -> void:
	var breaths := Whale.breaths("bay")
	assert_eq(breaths.filter(func(each: Dictionary) -> bool: return each["calf"]).size(), 2 * breaths.filter(func(each: Dictionary) -> bool: return not each["calf"]).size())
	assert_true(Whale.breaths("far").all(func(each: Dictionary) -> bool: return not each["calf"]))
	assert_eq(WhalePass.calf("far", 5.0), {})
	assert_ne(WhalePass.calf("bay", 5.0), {})
