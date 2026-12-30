extends "res://test/pet_case.gd"
## The cat's tricks (scripts/features/pet/kinds/cat.gd): its claws, its first blow,
## the life it lends and the chest it smells.


func test_its_claws_leave_a_foe_bleeding_and_its_first_blow_counts_double() -> void:
	GameState.roll = func() -> float: return 0.5
	var took: Array[int] = []
	for age: int in [2, 3]:
		var pet := _beside("cat", age)
		var foe := _foe()
		for blow in 2:
			var had := int(foe.fighter["hp"])
			pet._land(foe.get_instance_id())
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
