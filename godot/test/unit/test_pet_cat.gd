extends "res://test/pet_case.gd"
## The cat's tricks (scripts/features/pet/kinds/cat.gd): its claws, its first blow,
## the life it lends and the chest it smells; and what shows of them, its late
## shadow and its nine lights.


func test_its_claws_leave_a_foe_bleeding_and_its_first_blow_counts_double() -> void:
	GameState.roll = func() -> float: return 0.5
	var took: Array[int] = []
	for age: int in [2, 3]:
		var pet := _beside("cat", age)
		var foe := _foe()
		for blow in 2:
			var had := int(foe.fighter["hp"])
			pet.land(foe.get_instance_id())
			took.append(had - int(foe.fighter["hp"]))
		assert_eq(foe.ailments.kinds(), ["bleed"] as Array[String])
		assert_gt(int(foe.ailments.effects[0]["power"]), 0)
	assert_eq(took[0], took[1], "a cat of its third age")
	assert_gt(took[2], took[3], "from the dark")


func test_a_grown_cat_lends_a_life_a_day() -> void:
	_beside("cat", 4)
	GameState.hero.hp = 3
	assert_false(GameState.upkeep.hurt(50))
	assert_true(GameState.upkeep.lent)
	assert_eq(GameState.hero.hp, 1)
	assert_true(GameState.upkeep.hurt(50), "one, not nine")
	GameState.hero.hp = 3
	GameState.world.steps += 1440
	assert_false(GameState.upkeep.hurt(50), "another day, another life")


func test_the_light_of_the_life_it_lent_is_out_till_the_next_day() -> void:
	var pet := _beside("cat", 4)
	var lives: Node2D = pet.sprite.get_children().filter(func(one: Node) -> bool: return one.has_method("lit"))[0]
	lives._physics_process(0.1)
	assert_eq(lives.lit(), 9)
	GameState.hero.hp = 3
	GameState.upkeep.hurt(50)
	lives._physics_process(0.1)
	assert_eq(lives.lit(), 8)
	GameState.world.steps += 1440
	lives._physics_process(0.1)
	assert_eq(lives.lit(), 9)


func test_its_shadow_comes_a_step_behind_it() -> void:
	var pet := _beside("cat", 2)
	var under := pet._shadow.position
	pet._trail(0.016)
	pet.global_position.x += 6.0
	pet._trail(0.016)
	assert_lt(pet._shadow.position.x, under.x - 4.0)
	for step in 120:
		pet._trail(0.016)
	assert_almost_eq(pet._shadow.position, under, Vector2(0.1, 0.1))


func test_it_points_at_a_chest_still_shut() -> void:
	var pet := _beside("cat", 1)
	var chest: Dictionary = Interactables.chests_on("overworld").filter(func(one: Dictionary) -> bool: return not one.has("quest"))[0]
	var at := Vector2i(int(chest["x"]), int(chest["y"]))
	_world.map = MapData.load_by_id("overworld")
	_hero.global_position = Packs.middle(at + Vector2i(3, 0))
	pet._nose_about()
	assert_eq(pet._points_at, at)
	pet._points_at = Pet.NO_CELL
	for one: Dictionary in Interactables.chests_on("overworld"):
		GameState.world.opened_chests.append(one["id"])
	pet._nose_about()
	assert_eq(pet._points_at, Pet.NO_CELL, "nothing left to smell")
