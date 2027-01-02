extends GutTest
## areas: travel save
## The glass island: what hands, breath and weight do to a piece (Glass), where it goes,
## and the ground it is blown on.


func _blown(seconds: float, turn: float, breath: bool, hung := false) -> Glass:
	var glass := Glass.gathered(0.8)
	for _tick in int(seconds * 60.0):
		glass.step(1.0 / 60.0, turn, breath, hung, false)
	return glass


func test_each_way_of_holding_it_makes_another_shape() -> void:
	assert_eq(Glass.kind(_blown(1.0, 1.0, true).piece()), "bulb")
	assert_eq(Glass.kind(_blown(5.0, 0.0, false).piece()), "crooked", "left alone it sags")
	assert_eq(Glass.kind(_blown(4.0, 1.0, false, true).piece()), "long", "let hang it runs")
	assert_eq(Glass.kind(_blown(9.0, 1.0, true).piece()), "hat", "nobody stopped")


func test_it_cools_on_its_own_and_the_fire_gives_it_back() -> void:
	var glass := _blown(16.0, 1.0, false)
	assert_true(glass.is_done())
	var was := glass.wide
	glass.step(1.0, 1.0, true, false, false)
	assert_eq(glass.wide, was, "cold, it takes no breath")
	glass.step(1.5, 1.0, false, false, true)
	assert_gt(glass.soft(), 0.5)


func test_a_cough_makes_it_jump_and_turning_mends_it() -> void:
	var glass := _blown(1.0, 1.0, false)
	glass.jolt()
	assert_gt(glass.sag.length(), Glass.CROOKED * 0.8)
	while not glass.is_done():
		glass.step(1.0 / 60.0, 1.0, false, false, false)
	assert_eq(Glass.kind(glass.piece()), "bulb", "turned on, it comes right again")


func test_what_hung_there_goes_to_the_tree_and_the_tree_keeps_the_last() -> void:
	var shelf := {}
	var first := {"c": 1, "r": 12, "l": 30, "d": 0, "b": 1}
	var then := {"c": 2, "r": 12, "l": 30, "d": 0, "b": 1}
	Glass.put(shelf, first, "mast", 3)
	assert_eq(Glass.at(shelf, "mast"), first)
	assert_false(shelf.has("kept"))
	Glass.put(shelf, then, "mast", 3)
	assert_eq(Glass.at(shelf, "mast"), then)
	assert_eq(shelf["kept"], [first])
	for i in 9:
		Glass.put(shelf, {"c": i % 6, "r": 30, "l": 30, "d": 0, "b": 0, "hat": 1}, "tree", 4 + i)
	assert_eq((shelf["kept"] as Array).size(), Glass.KEPT)
	assert_eq(Glass.made(shelf), 11)
	assert_eq(shelf["hat"], 4, "the first that went too far")
	assert_false(Glass.hat_worn(shelf, 4))
	assert_true(Glass.hat_worn(shelf, 5))


func test_she_likes_one_reading_a_day_and_each_in_its_turn() -> void:
	var liked := {}
	for day in 12:
		liked[Glass.likes(day, 3)] = true
	assert_eq(liked.size(), 3)
	assert_true(Glass.content({"read": 5}, 5))
	assert_false(Glass.content({"read": 5}, 6))
	assert_false(Glass.content({}, 0))


func test_there_is_a_word_for_everything() -> void:
	var said := Text.doc("isle_smoke")
	for kind: String in ["hat", "crooked", "long", "tear", "bulb"]:
		assert_true(said["kinds"].has(kind), kind)
	for place: String in Glass.PLACES:
		assert_true(said["places"].has(place), place)
	assert_eq((said["hints"] as Array).size(), (said["reads"] as Array).size())
	assert_eq(Glass.GRAINS.size(), Glass.LIGHTS.size())
	assert_eq(Glass.GRAINS.size(), GlassArt.TONES.size())


## Every place E answers, the cove behind the mountain and both landings are walked to.
func test_one_can_walk_to_all_of_it() -> void:
	var map := MapData.load_by_id(Offing.MAP)
	for cell in SmokeLayer.blocked():
		map.covered[cell] = true
	var start: Vector2i = Offing.ISLES["smoke"]["landings"][0]
	var reached := {start: true}
	var next: Array[Vector2i] = [start]
	while not next.is_empty():
		var cell: Vector2i = next.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if map.is_walkable(cell + step) and not reached.has(cell + step):
				reached[cell + step] = true
				next.append(cell + step)
	for cell: Vector2i in [Offing.ISLES["smoke"]["landings"][1], SmokeLayer.at(SmokeLayer.MOUTH + Vector2i.DOWN), SmokeLayer.at(SmokeLayer.STONE + Vector2i.DOWN), SmokeLayer.at(Vector2i(28, 11)), SmokeLayer.at(Vector2i(17, 4))]:
		assert_true(reached.has(cell), str(cell))
