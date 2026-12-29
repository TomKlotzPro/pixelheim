extends GutTest
## The Deepwood's foxfire (features/foxfire): at what hours it wakes, where it
## grows, how the light runs on from a hero who stands still, and the owl that
## crosses it then.


func test_it_wakes_after_dark_and_only_grows_by_day() -> void:
	var at := func(hour: float) -> float: return FoxfireFloor.at(3 * DayNight.DAY_CYCLE_STEPS + fposmod(hour * 60.0 - DayNight.MORNING_MINUTE, DayNight.DAY_CYCLE_STEPS))
	assert_eq([12.0, 18.0, 20.5, 21.5, 0.0, 4.5, 5.5, 6.0].map(at), [0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.0, 0.0])
	assert_between(at.call(21.0), 0.3, 0.7, "waking")


func test_it_keeps_to_the_moss() -> void:
	var land := MapData.load_by_id(FoxfireFloor.MAP).grid
	var seen := {}
	for cell: Vector2i in land:
		var clump := FoxfireFloor.grows(land, cell)
		if clump.is_empty():
			continue
		seen[clump[1]] = true
		assert_true(land[cell] in ["forest", "grass", "floor"], "%s on %s" % [cell, land[cell]])
		assert_eq(Packs.cell_of(clump[0]), cell, "on its own cell")
		assert_eq(FoxfireFloor.grows(land, cell), clump, "the same twice")
	assert_eq(seen.size(), FoxfireFloor.PIECES.size(), "some of every kind")


## The shader holds as many marks and pieces as the script gives it.
func test_the_shader_holds_what_it_is_given() -> void:
	var code := FileAccess.get_file_as_string("res://shaders/foxfire.gdshader")
	assert_string_contains(code, "uniform vec4 marks[%d];" % FoxfireFloor.MARKS)
	assert_string_contains(code, "uniform vec4 pieces[%d];" % FoxfireFloor.PIECES.size())


func test_the_light_runs_on_from_who_stands_still() -> void:
	var under: FoxfireFloor = autofree(FoxfireFloor.new())
	under.out = 1.0
	var run := func(hero: Vector2, seconds: float, fighting := false) -> void:
		for i in int(seconds * 10):
			under._run_on(hero, fighting, 0.1)
	run.call(Vector2.ZERO, FoxfireFloor.WAIT - 0.3)
	assert_eq(under._bloom.w, 0.0, "not at once")
	run.call(Vector2.ZERO, FoxfireFloor.FAR / FoxfireFloor.RUNS + 1.0)
	assert_true(under.whole(), "all that is in sight")
	run.call(Vector2(20, 0), 0.5)
	assert_between(under._bloom.w, 0.1, 0.9, "a step, and it goes")
	run.call(Vector2(20, 0), 30.0, true)
	assert_eq(under._bloom.w, 0.0, "and never in a fight")


func test_the_owl_goes_over_and_is_gone() -> void:
	var view := MapView.new(MapData.load_by_id(FoxfireFloor.MAP), null)
	view.ground = add_child_autofree(Node2D.new())
	view.props = add_child_autofree(Node2D.new())
	var sight := Rect2(100, 100, 400, 240)
	var owl := Owl.over(view, sight, 60.0)
	assert_eq(owl._shade.get_parent(), view.ground, "its shadow lies on the ground")
	assert_gt(owl.position.y - Owl.HIGH, sight.end.y, "from under what is in sight")
	var frames := {}
	for i in 600:
		if owl.is_queued_for_deletion():
			break
		frames[owl._sprite.texture] = true
		owl._process(1.0 / 60.0)
	assert_lt(owl.position.y, sight.position.y, "to over it")
	assert_true(owl.is_queued_for_deletion(), "and gone")
	assert_eq(frames.size(), 7, "a glide and six frames of a beat")
