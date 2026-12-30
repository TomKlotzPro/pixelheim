extends GutTest
## Soft doors (One Reach, PIX-269, step 2): a door dissolves the old place
## into the new one in a quarter of a second, no black between; going under
## the ground keeps a brief dark, and coming back up dissolves.


func test_the_old_picture_eases_out_in_a_quarter_of_a_second() -> void:
	assert_eq(Dissolve.SECONDS, 0.25)
	assert_eq(Dissolve.shown(0.0), 1.0, "all of the old place at first")
	assert_almost_eq(Dissolve.shown(Dissolve.SECONDS / 2.0), 0.5, 0.001, "half way, half and half")
	assert_eq(Dissolve.shown(Dissolve.SECONDS), 0.0, "none of it at the end")
	var last := 1.0
	for step in 26:
		var now := Dissolve.shown(step * 0.01)
		assert_lte(now, last, "it only ever fades (%.2f s)" % (step * 0.01))
		last = now


func test_a_hitch_counts_as_one_ordinary_frame() -> void:
	# The frame the new map is built in can take a tenth of a second or more.
	var picture: Dissolve = autofree(Dissolve.new())
	picture._process(0.15)
	assert_almost_eq(picture.elapsed, Dissolve.LONGEST_FRAME, 0.0001, "not a sixth of a second gone in one go")
	assert_gt(picture.modulate.a, 0.9, "the old place still all but whole")


func _place(style := "") -> MapData:
	var map := MapData.new()
	map.style = style
	return map


func test_going_under_the_ground_keeps_the_dark_and_coming_up_dissolves() -> void:
	var sky := _place()
	var cave := _place("cave")
	# The Kings' Vault's floors (PIX-257), one under the next.
	var floor_one := MapData.load_by_id("vault_1")
	var floor_two := MapData.load_by_id("vault_2")
	assert_true(Ways.goes_under(sky, cave), "into a cave or a cellar: the dark")
	assert_true(Ways.goes_under(sky, floor_one), "down to a dungeon's floor")
	assert_true(Ways.goes_under(floor_one, floor_two), "and the next one down")
	assert_true(Ways.goes_under(cave, floor_two), "from a cave down to a floor below it")
	assert_false(Ways.goes_under(cave, sky), "up out of the cave: a dissolve")
	assert_false(Ways.goes_under(floor_two, sky), "up the stairs and out")
	assert_false(Ways.goes_under(sky, _place()), "a door to a house, the town's gate: a dissolve")
	var room := MapData.load_by_id("keep")
	var cellars := MapData.load_by_id("cellars")
	assert_true(Ways.goes_under(room, cellars), "Captain Hale's stair down to the cellars")
	assert_false(Ways.goes_under(cellars, room), "and back up into his hall")


func test_the_gate_s_picture_is_the_view_and_no_more() -> void:
	# A dense screen's window (1500x900 at two pixels a point), its canvas kept 1280x720.
	var screen: SubViewport = add_child_autofree(SubViewport.new())
	screen.size = Vector2i(3000, 1688)
	screen.size_2d_override = Vector2i(1280, 720)
	screen.size_2d_override_stretch = true
	assert_almost_eq(Vector2(PlaceLeft.pixels(screen)), Vector2(3000, 1688), Vector2.ONE)


func test_the_place_left_melts_on_while_a_screen_holds_the_world() -> void:
	var left: PlaceLeft = autofree(PlaceLeft.new())
	assert_eq(left.process_mode, Node.PROCESS_MODE_ALWAYS)
