extends GutTest
## areas: trade
## The joiner's work (Joinery): a shaving whole, a line kept, one tenon in three.


func _planed(work: Joinery, minds_the_knots: bool) -> Array:
	var told := []
	for i in 4000:
		var near: bool = work.knots().any(func(knot: float) -> bool: return knot - Joinery.KNOT > work.far and knot - Joinery.KNOT - work.far < 0.14)
		var what := work.plane(not (minds_the_knots and near and work.speed > 0.2), 1.0 / 60.0)
		if what != Joinery.ON:
			told.append(what)
		if what == Joinery.DONE and not work.next_pass():
			return told
	return told


func _sawn(work: Joinery) -> void:
	while not work.saw((work.line_at(work.cut.size() + 8.0) - work.height()) / 5.0, 1.0 / 60.0):
		pass


func _made() -> Array:
	return Economy.recipes().filter(func(one: Dictionary) -> bool: return one["job"]["id"] == "joinery")


func test_a_breath_eased_over_the_knots_gives_one_shaving() -> void:
	for id: String in Text.doc("joinery")["pieces"]:
		var work := Joinery.new(id)
		assert_does_not_have(_planed(work, true), Joinery.TORN, id)
		assert_eq(work.planed(), 1.0, id)


func test_a_plane_in_a_hurry_tears_every_knot() -> void:
	var work := Joinery.new("tomas_chair")
	var knots := work.knots().size()
	_planed(work, false)
	assert_eq(work.torn[0].size(), knots)
	assert_lt(work.planed(), 0.6)


func test_letting_go_altogether_breaks_it_once() -> void:
	var work := Joinery.new("tomas_chair")
	for i in 30:
		work.plane(true, 1.0 / 60.0)
	var told := range(120).map(func(_i: int) -> int: return work.plane(false, 1.0 / 60.0))
	assert_eq(told.count(Joinery.STOPPED), 1)
	assert_eq(work.faults[0], 1)


func test_a_saw_that_looks_ahead_keeps_to_any_line() -> void:
	for entry: Dictionary in _made():
		var work := Joinery.new(entry["itemId"], entry["needs"])
		_sawn(work)
		assert_eq(work.cut.size(), Joinery.LONG, entry["id"])
		assert_lt(work.astray(), Joinery.UNSEEN, entry["id"])


func test_a_saw_left_to_itself_does_not() -> void:
	var work := Joinery.new("hunting_bow")
	while not work.saw(0.0, 1.0 / 60.0):
		pass
	assert_lt(work.kept(), 0.5)


func test_one_tenon_in_three_goes_in_and_one_way_round() -> void:
	for entry: Dictionary in _made():
		var work := Joinery.new(entry["itemId"], entry["needs"])
		var ways := 0
		for i in 3:
			work.hand = i
			assert_false(work.fits() and i == 1, "%s isn't given" % entry["id"])
			for n in 4:
				ways += int(work.fits())
				work.turn(1)
		assert_eq(ways, 1, entry["id"])


func test_every_piece_has_its_line_its_knots_and_a_wood_that_is_drawn() -> void:
	var table := Text.doc("joinery")
	assert_gt(_made().size(), 6)
	for entry: Dictionary in _made():
		var work := Joinery.new(entry["itemId"], entry["needs"])
		assert_has(table["lines"], work.piece["line"], entry["id"])
		assert_eq((work.piece["knots"] as Array).size(), Joinery.PASSES, entry["id"])
		for knot: float in work.piece["knots"][0]:
			assert_has(work.piece["knots"][1], knot, "%s: a knot goes all the way through" % entry["id"])
		assert_true(WorldArt.has("joinery", "plank_" + work.wood), entry["id"])


func test_what_it_comes_to() -> void:
	var work := Joinery.new("tomas_chair")
	_planed(work, true)
	_sawn(work)
	work.tries = 1
	assert_eq(work.grade(), Afternoons.SUPERB)
	work.tries = 3
	work.faults.fill(1)
	assert_eq(work.grade(), Afternoons.GOOD)
	# A first one: a knot torn and a breath taken in each pass, the line missed a little all along, a wrong tenon.
	work.tries = 2
	work.faults.fill(2)
	for x in work.cut.size():
		work.cut[x] += 2.5
	assert_eq(work.grade(), Afternoons.GOOD)
	work.cut.fill(Joinery.WIDE - 2.0)
	assert_eq(work.grade(), Afternoons.POOR)
