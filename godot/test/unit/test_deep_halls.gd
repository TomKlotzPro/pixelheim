extends GutTest
## The dungeons' great sights: the ice cave's frozen fall (FrozenFall) lets
## the hour through, and the shafts' chasm (Chasm) lies where nobody walks,
## its bridge where they do, somebody far below it waving at who stops there.


## The steps of `hour` on day 3, a dry one.
static func _at(hour: float) -> float:
	return 3 * float(DayNight.DAY_CYCLE_STEPS) + (hour - 6.0) * 60.0


func test_the_hour_comes_through_the_fall() -> void:
	var fall: FrozenFall = autofree(FrozenFall.new(Depths.floor_of("icecave")["fall"]))
	var seen := {}
	for hour: float in [12.0, 17.5, 23.5]:
		fall.turn(_at(hour))
		seen[hour] = fall._shows.get_shader_parameter("sky")
	assert_gt(seen[12.0].z, seen[12.0].x, "cold at noon")
	assert_gt(seen[17.5].x, seen[17.5].z * 1.5, "gold in the evening")
	assert_gt(seen[23.5].z, seen[23.5].x * 2.0, "blue by night")
	assert_lt(seen[23.5].y, seen[12.0].y, "and dimmer")


## The hero meets it on their way: rock behind its whole foot, open floor
## before it.
func test_the_fall_comes_down_where_the_wall_is() -> void:
	var map := MapData.load_by_id("icecave")
	var laid: Dictionary = Depths.floor_of("icecave")["fall"]
	var foot := Vector2i(int(laid["x"]), int(laid["y"]))
	for x in range(foot.x - 3, foot.x + 4):
		assert_true(DungeonLook.solid(map.grid, Vector2i(x, foot.y - 1)), "rock at %d" % x)
		assert_true(map.is_walkable(Vector2i(x, foot.y)), "floor at %d" % x)
	# A hero saved where the wall came forward for it wakes beside it.
	for was: Vector2i in [Vector2i(28, 22), Vector2i(31, 21), Vector2i(33, 21), Vector2i(33, 22)]:
		var woke := Ways.standing(map, was)
		assert_true(map.is_walkable(woke) and Vector2(woke - was).length() < 3.0, "%s wakes at %s" % [was, woke])


func test_the_bridge_is_walked_and_the_dark_round_it_is_not() -> void:
	var map := MapData.load_by_id("shafts")
	var dark := map.grid.keys().filter(func(cell: Vector2i) -> bool: return map.grid[cell] == "chasm")
	assert_gt(dark.size(), 50)
	var picture := Rect2i(Chasm.FROM, Vector2i(Chasm.SIZE) / MapView.TILE)
	for cell: Vector2i in dark:
		assert_false(map.is_walkable(cell))
		assert_true(picture.has_point(cell), "%s is drawn" % cell)
	for y in range(13, 19):
		for x in [36, 37]:
			assert_true(map.is_walkable(Vector2i(x, y)), "%d, %d" % [x, y])
			assert_true(Chasm.BRIDGE.has_point(MapView.center(Vector2i(x, y))) == (y in range(14, 18)), "the bridge's own cells, %d, %d" % [x, y])


func test_somebody_below_waves_once_at_who_stops_on_the_bridge() -> void:
	var chasm: Chasm = autofree(Chasm.new(Depths.floor_of("shafts")["chasm"]))
	chasm.walker = autofree(AnimatedSprite2D.new())
	chasm.walker.sprite_frames = WorldArt.frames("dungeon_halls", "walker", 6.0)
	var on := MapView.center(Vector2i(36, 15))
	var from := chasm.along
	chasm.live(1.0, Vector2.ZERO)
	assert_ne(chasm.along, from, "it goes about its work")
	chasm.live(Chasm.SEES / 2.0, on)
	assert_eq(chasm.waving, 0.0, "not yet")
	chasm.live(Chasm.SEES, on)
	assert_gt(chasm.waving, 0.0, "it has seen them")
	from = chasm.along
	chasm.live(1.0, on)
	assert_eq(chasm.along, from, "it stands to wave")
	chasm.live(Chasm.WAVES, on)
	chasm.live(5.0, on)
	assert_lt(chasm.waving, 0.0, "once a crossing")
	chasm.live(0.1, Vector2.ZERO)
	chasm.live(1.0, on)
	assert_gt(chasm.waving, 0.0, "and again at the next")
	for i in 2000:
		chasm.live(0.05, Vector2.ZERO)
		assert_between(chasm.along, float(chasm._boards[0]), float(chasm._boards[2]))
