extends "res://test/pet_case.gd"
## The griffin's tricks (scripts/features/pet/kinds/griffin.gd): whom it trips,
## what it turns up, whom its wings throw back, whom its landing stuns, and
## where it carries the hero.


func test_it_walks_till_it_has_wings_worth_the_name() -> void:
	for age: int in [0, 1, 2]:
		assert_eq((_beside("griffin", age) as Winged).dives(), age == 2, "at %d" % age)


func test_whoever_is_about_it_as_it_pecks_slows_down() -> void:
	var pet := _beside("griffin")
	var foe := _foe()
	var by := _foe(Vector2(30, 0))
	var far := _foe(Vector2(200, 0))
	_strikes(pet, foe)
	assert_eq([foe, by, far].map(func(one: Enemy) -> String: return one.ailments.of("chill").get("by", "")), ["weight", "weight", ""])


func test_it_turns_up_a_herb_of_the_place_or_a_coin_and_not_every_time() -> void:
	var pet := _beside("griffin", 1)
	_world.map = MapData.load_by_id("overworld")
	var woods: Vector2i = _world.map.regions.find_key("forest")
	pet.global_position = Packs.middle(woods)
	var gold := GameState.pack.gold
	var herbs := int(GameState.pack.items.get("forest_herb", 0))
	for roll: float in [0.0, 0.99]:
		GameState.roll = func() -> float: return roll
		pet._next_scratch = 0.0
		pet._nose_about()
		while pet._errand(TICK):
			pass
	assert_eq(int(GameState.pack.items["forest_herb"]), herbs + 1)
	assert_eq(GameState.pack.gold, gold + Pets.level(GameState.settlement, "griffin"))
	assert_eq((_world.fx as QuietFx).given.size(), 2, "and both are shown")
	pet._nose_about()
	assert_false(pet._errand(TICK), "now and then")
	_world.map = MapData.load_by_id("town_inn")
	pet._next_scratch = 0.0
	pet._nose_about()
	assert_false(pet._errand(TICK), "never at a floor")


func test_its_wings_throw_back_a_crowd_and_leave_one_foe_be() -> void:
	for age: int in [2, 4]:
		var pet := _beside("griffin", age)
		pet.global_position = _hero.global_position - Vector2(pet.near * 1.1, 0)
		var near := _foe(Vector2(20, 0))
		var far := _foe(Vector2(60, 0))
		assert_false(pet._flap(), "one is no crowd")
		var other := _foe(Vector2(-12, 34))
		assert_true(pet._flap(), "from its place at %d" % age)
		assert_eq([near, other, far].map(func(foe: Enemy) -> bool: return foe.wounds.knock_left > 0.0), [true, true, false])
		assert_false(pet._flap(), "not twice running")
		for foe: Enemy in [near, other, far]:
			foe.remove_from_group("mobs")


func test_it_lands_among_them_and_they_see_stars() -> void:
	for age: int in [2, 3, 4]:
		var pet := _beside("griffin", age)
		var foe := _foe()
		var by := _foe(Vector2(30, 0))
		var far := _foe(Vector2(200, 0))
		_strikes(pet, foe)
		assert_eq([foe, by, far].map(func(one: Enemy) -> bool: return one.ailments.is_stunned()), [age > 2, age > 2, false], "at %d" % age)
		for one: Enemy in [foe, by, far]:
			one.ailments.effects.clear()
			one.remove_from_group("mobs")


func test_grown_it_finds_any_lit_waystation_from_the_air() -> void:
	_beside("griffin", 4)
	GameState.settlement.projects.assign(Town.done_projects(GameState.settlement) + ["waystation_blackiron"])
	var halt: Dictionary = Routes.waypoints(GameState.settlement)[-1]
	GameState.world.map_id = "overworld"
	assert_true(Interactables.waypoint_usable(halt, {}, []), "never seen, and lit")
	assert_false(Interactables.waypoint_usable(Interactables.waypoints()[1], {}, []), "no lamp there")
	GameState.world.map_id = "town_inn"
	assert_false(Interactables.waypoint_usable(halt, {}, []), "not from under a roof")
	GameState.world.map_id = "overworld"
	Pets.kept(GameState.settlement, "griffin")["xp"] = _xp_of(3)
	assert_false(Interactables.waypoint_usable(halt, {}, []), "not before it is grown")


## Its blow on `foe`, from the side of them it strikes from.
func _strikes(pet: Pet, foe: Enemy) -> void:
	pet.global_position = foe.global_position - Vector2(pet.reach_of(foe), 0)
	pet.land(foe.get_instance_id())


func test_what_shines_of_its_wings_lights_the_ground_and_its_last_shadow_is_wider_than_it_is() -> void:
	for age in Pets.AGES:
		var pet := _beside("griffin", age)
		assert_eq(pet._glow != null, age >= pet.WIDE, "at %d" % age)
		assert_eq(pet._shadow.texture.get_width() > pet.half * 3.0, age == Pets.AGES - 1, "its shadow at %d" % age)
		assert_not_null(pet.head(), "its face at %d" % age)
