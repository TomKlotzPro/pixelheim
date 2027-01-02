extends GutTest
## areas: travel
## The isle that won't hold still (Turtle): each of her haunts is clear sea a boat can
## reach, she is walked all over whichever way she points, what itches can be stood by and
## scratched, and she moves of a morning.


func before_each() -> void:
	GameState.new_game("Tom", "warrior")


func after_all() -> void:
	GameState.new_game("Tom", "warrior")


func _reached(from: Vector2i, goes: Callable) -> Dictionary:
	var out := {from: true}
	var next := [from]
	while not next.is_empty():
		var cell: Vector2i = next.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if not out.has(cell + step) and goes.call(cell + step):
				out[cell + step] = true
				next.append(cell + step)
	return out


func test_her_haunts_are_clear_and_reached_by_boat() -> void:
	var sea := MapData.load_by_id(Offing.MAP)
	for at in Turtle.HAUNTS:
		Turtle.moor(at, Turtle.ASLEEP, GameState)
		Turtle.lay(sea, GameState)
		for cell: Vector2i in sea.afoot:
			assert_true(sea.tile_at(cell) in Offing.WATER, "%s: %s is water" % [at, cell])
			assert_true(Offing.open_sea().has_point(cell), "%s: %s is out of the haze" % [at, cell])
			for id: String in Offing.ISLES:
				if Offing.box(id).has_point(cell):
					fail_test("%s lies on %s" % [at, id])
					return
		var afloat := _reached(Vector2i(86, 12), func(cell: Vector2i) -> bool: return Offing.floats(sea, cell))
		assert_true(afloat.keys().any(func(cell: Vector2i) -> bool: return sea.afoot.get(Offing.ashore(sea, cell), false)), "%s: one lands on her" % at)
		assert_eq(Offing.isle_at(at), Turtle.ID)


func test_she_is_one_piece_whichever_way_she_points() -> void:
	for way in 16:
		var cells := Turtle.cells(way)
		var stood := cells.keys().filter(func(cell: Vector2i) -> bool: return cells[cell])
		var walked := _reached(Turtle.DOOR, func(cell: Vector2i) -> bool: return cells.get(cell, false))
		assert_eq(walked.size(), stood.size(), "way %d" % way)
		var brow := Vector2i((Turtle.brow(way * TAU / 16.0) / 16.0).floor())
		assert_true(walked.has(brow), "way %d: her brow" % way)
		for itch in Turtle.ITCHES:
			assert_true(walked.has(itch), "the itch at %s" % itch)


func test_an_itch_is_found_by_warmer_and_colder() -> void:
	assert_eq(Turtle.beat(GameState), "meet")
	GameState.mark_seen(Turtle.TOLD)
	assert_eq(Turtle.scratch(Turtle.ITCHES[0] + Vector2i(-12, 0), GameState), 0)
	assert_eq(Turtle.scratch(Turtle.ITCHES[0] + Vector2i(-6, 0), GameState), 1)
	assert_eq(Turtle.scratch(Turtle.ITCHES[0] + Vector2i(-3, 0), GameState), 2)
	assert_eq(Turtle.itches(GameState), 0)
	for itch in Turtle.ITCHES:
		assert_eq(Turtle.beat(GameState), "itch")
		assert_eq(Turtle.scratch(itch, GameState), 3)
	assert_eq(Turtle.beat(GameState), "chain")
	Turtle.set_free(GameState)
	assert_eq(Turtle.beat(GameState), "wake")
	GameState.mark_seen(Turtle.FRIEND)
	assert_eq(Turtle.beat(GameState), "map")


## One key held, whichever way the bar goes by: a gesture, not a chore.
func test_the_capstan_takes_some_six_seconds() -> void:
	for each: Array in [[false, 6.0], [true, 5.0]]:
		var turned := 0.0
		var seconds := 0.0
		while turned < TAU * Turtle.TURNS:
			turned += Turtle.pushed(1.0 if each[0] else cos(turned), turned) / 60.0
			seconds += 1.0 / 60.0
		assert_almost_eq(seconds, each[1], 0.6)


func test_she_is_somewhere_else_tomorrow() -> void:
	assert_eq(Turtle.place(GameState), {"at": Turtle.HAUNTS[0], "way": Turtle.ASLEEP}, "an old save finds her at her first haunt")
	assert_false(Turtle.roam(GameState, 3))
	assert_false(Turtle.roam(GameState, 3))
	for day in range(4, 12):
		var was: Vector2i = Turtle.place(GameState)["at"]
		assert_true(Turtle.roam(GameState, day))
		assert_ne(Turtle.place(GameState)["at"], was)
