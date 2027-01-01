extends "res://test/pet_case.gd"
## The owl (scripts/features/pet/kinds/owl.gd): how it falls on a foe and is up
## again, what it settles on, and its tricks: what the hero sees by it, how near a
## foe must be to see them, whom it points out, how many it strikes in a pass, and
## what they learn beside it.


## The owl of `age` beside the hero, in the middle of open ground.
func _owl(age: int) -> Pet:
	var pet := _beside("owl", age)
	_world.map = MapData.new()
	_world.map.size = Vector2i(30, 30)
	for cell in 900:
		_world.map.grid[Vector2i(cell % 30, cell / 30)] = "grass"
	_hero.global_position = Packs.middle(Vector2i(15, 15))
	pet.global_position = _hero.global_position + Vector2(-16, 0)
	return pet


## It goes for `foe` until it falls on it.
func _falls_on(pet: Pet, foe: Enemy) -> void:
	pet.hero_fights(5, foe)
	for tick in 120:
		if pet._pass == null:
			pet._physics_process(TICK)
	assert_not_null(pet._pass, "it falls on it")


func test_it_falls_on_its_foe_goes_through_and_is_up_again() -> void:
	for age: int in [0, 4]:
		var pet := _owl(age)
		var foe := _foe(Vector2(60, 0))
		var had := int(foe.fighter["hp"])
		_falls_on(pet, foe)
		assert_almost_eq(pet._high, pet.HIGH[age], 3.0, "from up there")
		assert_lt(pet.global_position.x, foe.global_position.x)
		assert_eq(int(foe.fighter["hp"]), had, "not yet")
		pet._pass.custom_step(pet.FALLS_S + 0.001)
		assert_almost_eq(pet._high, pet.CLAWS, 0.5)
		assert_lt(int(foe.fighter["hp"]), had)
		pet._pass.custom_step(pet.CLEARS_S)
		assert_almost_eq(pet._high, pet.HIGH[age], 0.5, "up again")
		assert_gt(pet.global_position.x, foe.global_position.x + 20.0, "on the other side")
		foe.remove_from_group("mobs")


func test_it_settles_on_a_fence_near_a_hero_who_stops_and_leaves_it_after_them() -> void:
	var pet := _owl(2)
	(_world.foes as SomeFoes).fighting = false
	var view: MapView = autofree(MapView.new(_world.map, null))
	view.outdoor_props = {"props": [{"kind": "stall", "cell": Vector2i(14, 15), "art": "crate_open"}, {"kind": "fence", "cell": Vector2i(17, 15), "art": "fence_10", "foot": Rect2(0, 6, 16, 10)}]}
	_world.view = view
	_world.map.shut = {Vector2i(17, 15): true}
	for tick in 240:
		pet._physics_process(TICK)
	assert_eq(Packs.cell_of(pet.global_position).x, 17)
	assert_eq(pet.doing(), "sit")
	assert_eq(pet.facing, "left", "its front to the hero")
	assert_gt(pet._high, 12.0, "on the top of it")
	assert_false(pet._shadow.visible)
	_hero.global_position += Vector2(-20, 0)
	pet._physics_process(TICK)
	assert_false(pet._perch.is_empty(), "still near enough")
	_hero.global_position += Vector2(-60, 0)
	for tick in 120:
		pet._physics_process(TICK)
	assert_true(pet._perch.is_empty())
	assert_lt(pet.global_position.distance_to(_hero.global_position), pet.LEAVES + pet.near)
	assert_almost_eq(pet._high, 0.0, 0.01, "on the ground beside them")
	_world.view = null


func test_the_hero_sees_by_it_in_the_dark_till_it_is_down() -> void:
	var pet := _owl(0)
	pet._physics_process(TICK)
	assert_true(pet._sees.is_in_group("lights"))
	assert_eq(pet._sees.global_position, _hero.global_position, "about them, not about it")
	pet.take_hit(0)
	pet._aloft = false
	pet.take_hit(pet.hp)
	assert_true(pet._sees.get_meta("unlit"))
	pet.get_up(1.0)
	assert_false(pet._sees.get_meta("unlit"))


func test_by_night_a_foe_must_be_nearer_to_see_the_hero() -> void:
	var sees := Packs.tiles("noticeTiles")
	for age: int in [0, 1]:
		var pet := _owl(age)
		var far := _hero.global_position + Vector2(sees * 0.9, 0)
		GameState.world.steps = DayNight.DAY_CYCLE_STEPS * 0.7
		assert_eq(pet.hushes(far), age == 1, "at %d" % age)
		assert_false(pet.hushes(_hero.global_position + Vector2(sees * 0.5, 0)), "so near, it does")
		GameState.world.steps = 0
		assert_false(pet.hushes(far), "by day")


func test_the_hero_hits_whom_it_points_out_harder_for_a_while() -> void:
	for age: int in [1, 2]:
		var pet := _owl(age)
		var foe := _foe()
		pet.land(foe.get_instance_id())
		var had := int(foe.fighter["hp"])
		foe.wounds.seared(100, null, false)
		assert_eq(had - int(foe.fighter["hp"]), 115 if age == 2 else 100, "at %d" % age)
		assert_eq(foe.get_node_or_null("beak") != null, age == 2, "its mark over it")
		foe.wounds.pointed_until = GameClock.played()
		had = int(foe.fighter["hp"])
		foe.wounds.seared(100, null, false)
		assert_eq(had - int(foe.fighter["hp"]), 100, "and no longer")
		foe.remove_from_group("mobs")


func test_its_storm_goes_through_three_of_them() -> void:
	for age: int in [2, 3]:
		var pet := _owl(age)
		var foes: Array[Enemy] = [_foe(Vector2(40, 0)), _foe(Vector2(56, 12)), _foe(Vector2(30, 30)), _foe(Vector2(20, -40)), _foe(Vector2(160, 0))]
		_falls_on(pet, foes[0])
		pet._pass.custom_step(1.0)
		var struck := foes.filter(func(foe: Enemy) -> bool: return int(foe.fighter["hp"]) < int(foe.fighter["maxHp"]))
		assert_eq(struck.size(), 3 if age == 3 else 1, "at %d" % age)
		assert_has(struck, foes[0])
		assert_does_not_have(struck, foes[4], "too far off")
		for foe in foes:
			foe.remove_from_group("mobs")


func test_a_wise_one_beside_them_the_hero_learns_a_tenth_more() -> void:
	var won := {}
	for age: int in [3, 4]:
		_owl(age)
		won[age] = int(GameState.spoils.defeat_monster(Bestiary.spawn("troll"), "", "", 1)["gains"]["xp"])
	assert_eq(won[4], roundi(Bestiary.xp_for(Bestiary.spawn("troll"), 1) * 1.1))
	assert_gt(won[4], won[3])


func test_the_last_one_sheds_sparks_that_go_out() -> void:
	var drawn: AnimatedSprite2D = autofree(AnimatedSprite2D.new())
	drawn.sprite_frames = Figures.frames(Pets.sheet("owl", 4, "brown"))
	drawn.play(Figures.pick(drawn.sprite_frames, "idle", "right"))
	var owl := Pet.script_of("owl")
	assert_null(owl.adorn(drawn, 2, "brown"))
	var moon: Node2D = owl.adorn(drawn, 4, "brown")
	add_child(drawn)
	for tick in 400:
		moon._physics_process(TICK)
	assert_between(moon._loose.size(), 3, 6, "a few at a time")
	drawn.play(Figures.pick(drawn.sprite_frames, "fallen", "right"))
	for tick in 200:
		moon._physics_process(TICK)
	assert_eq(moon._loose.size(), 0, "none while it is down")
	remove_child(drawn)
