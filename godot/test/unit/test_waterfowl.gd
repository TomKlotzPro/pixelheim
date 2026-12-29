extends GutTest
## The birds of the inland waters (Waterfowl): on the water and nowhere else,
## back where the ash fell as the village grows, the heron off before the hero
## is on it, the ducks in line behind their mother.


func _ground(id: String, at: Vector2) -> String:
	return PunyTerrain.ground_of(str(MapData.load_by_id(id).grid.get(Packs.cell_of(at), "")))


func test_the_heron_has_its_feet_in_the_water() -> void:
	for id: String in Waterfowl.HERONS:
		var places := Waterfowl.places(id)
		for at in places:
			assert_eq(_ground(id, at), "river", "%s %s" % [id, at])
		var heron: Heron = autofree(Heron.new(places))
		assert_ne(heron.next_place(places[0] + Vector2(20, 0)), places[0], "%s: somewhere else to go" % id)


func test_the_ducks_water_is_all_water() -> void:
	for id: String in Waterfowl.DUCKS:
		var cells: Rect2 = Waterfowl.DUCKS[id]
		var theirs := Rect2(cells.position * MapView.TILE, cells.size * MapView.TILE).grow(Ducks.LEEWAY)
		for y in 5:
			for x in 9:
				var at := theirs.position + theirs.size * Vector2(x / 8.0, y / 4.0)
				assert_eq(_ground(id, at), "river", "%s %s" % [id, at])


func test_back_where_the_ash_fell_as_the_village_grows() -> void:
	assert_false(Waterfowl.back("heron", "overworld", 0) or Waterfowl.back("heron", "town", 0), "none over the ash")
	assert_true(Waterfowl.back("heron", "overworld", 1) and not Waterfowl.back("ducks", "overworld", 1), "the heron first")
	assert_true(Waterfowl.back("ducks", "town", 2) and not Waterfowl.back("young", "town", 2) and Waterfowl.back("young", "town", 3), "a pair, then a family")
	assert_true(Waterfowl.back("young", "deepwood", 0) and Waterfowl.back("heron", "mirefen", 0), "the woods and the mire never lost them")


func test_the_heron_is_off_before_the_hero_is_on_it() -> void:
	var heron := Heron.new(Waterfowl.places("overworld"))
	add_child_autofree(heron)
	heron.set_physics_process(false)
	var hero: Node2D = add_child_autofree(Node2D.new())
	hero.position = heron.position + Vector2(Heron.SHY + 4, 0)
	heron.hero = hero
	heron._physics_process(0.1)
	assert_eq(heron.doing, "stand", "a hero further off is let be")
	hero.position.x -= 8
	heron._physics_process(0.1)
	assert_eq([heron.doing, heron.height], ["fly", Heron.LOW])
	var from := heron.position
	var steps := 0
	while heron.doing == "fly" and steps < 400:
		heron._physics_process(1.0 / 60)
		steps += 1
	assert_eq([heron.position, heron.height], [Waterfowl.places("overworld")[1], 0.0], "down at its next place, away from the hero")
	assert_gt(heron.position.distance_to(from), Heron.SHY)
	heron.sleep(true)
	assert_eq(String(heron.sprite.animation).get_slice("_", 0), "sleep")


func test_the_young_swim_in_line_on_their_own_water() -> void:
	var water := Rect2(100, 100, 160, 30)
	var actors: Node2D = add_child_autofree(Node2D.new())
	var ducks: Ducks = autofree(Ducks.new(Waterfowl.FAMILY, water, actors))
	var hero: Node2D = add_child_autofree(Node2D.new())
	ducks.birds[0].hero = hero
	for corner: Vector2 in [water.position, water.end, water.get_center()]:
		hero.position = corner
		var fled := ducks._furthest(corner)
		assert_true(water.grow(0.01).has_point(fled), "never ashore")
		ducks.goal = fled
		for i in 900:
			if ducks.birds[0].position.distance_to(fled) <= Ducks.TURN:
				break
			ducks._go(Ducks.HURRY / 60)
			for k in range(1, ducks.birds.size()):
				if ducks.birds[k].position.distance_to(ducks.birds[k - 1].position) > ducks._behind[k] - ducks._behind[k - 1] + 4.0:
					fail_test("bird %d is left behind" % k)
					return
			for one in ducks.birds:
				if not water.grow(Ducks.LEEWAY + 0.01).has_point(one.position):
					fail_test("out of their water at %s" % one.position)
					return
		assert_lt(ducks.birds[0].position.distance_to(fled), Ducks.TURN + 0.01, "the duck is where she wanted to be")
	pass_test("in line the whole way")


func test_the_duck_talks_now_and_then_to_who_is_near() -> void:
	var actors: Node2D = add_child_autofree(Node2D.new())
	var ducks: Ducks = autofree(Ducks.new(Waterfowl.FAMILY, Rect2(100, 100, 160, 30), actors))
	ducks.birds[0].hero = add_child_autofree(Node2D.new())
	var heard: Array[int] = [0, 0]
	for far in 2:
		ducks.birds[0].hero.position = ducks.birds[0].position + Vector2(20 + far * Ducks.EARSHOT, 0)
		for second in 300:
			Sound._played_at.erase("sfx/duck")
			ducks._rest(1.0)
			heard[far] += int(Sound._played_at.has("sfx/duck"))
	assert_between(heard[0], 5, 45, "now and then, in five minutes at rest")
	assert_eq(heard[1], 0, "nobody there to hear it")
