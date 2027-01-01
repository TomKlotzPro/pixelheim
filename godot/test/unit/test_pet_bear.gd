extends "res://test/pet_case.gd"
## The bear's tricks (scripts/features/pet/kinds/bear.gd): the honey it goes
## for, whom its paws strike and knock down, what its coat takes, its winter's
## sleep; and that the cub falls over its own feet.


## The bear of `age` beside the hero, open ground about them and a wood to the
## right.
func _bear(age: int) -> Pet:
	var pet := _beside("bear", age)
	_world.map = MapData.new()
	_world.map.size = Vector2i(30, 30)
	for cell in 900:
		_world.map.grid[Vector2i(cell % 30, cell / 30)] = "forest" if cell % 30 > 18 else "grass"
	_hero.global_position = Packs.middle(Vector2i(15, 15))
	pet.come_up()
	return pet


func test_once_a_day_it_goes_for_honey_for_a_hero_who_is_hurt() -> void:
	var pet := _bear(0)
	(_world.foes as SomeFoes).fighting = false
	assert_false(pet._errand(TICK), "nothing hurts")
	GameState.hero.hp = 1
	var furthest := pet.global_position
	var carried := false
	for tick in 600:
		pet._physics_process(TICK)
		carried = carried or pet.doing() == "carry"
		if pet.global_position.x > furthest.x:
			furthest = pet.global_position
		if GameState.hero.hp > 1:
			break
	assert_eq(_world.map.tile_at(Packs.cell_of(furthest)), "forest", "where bees are")
	assert_true(carried, "seen coming back with it")
	assert_eq(GameState.hero.hp, 1 + ceili(int(GameState.hero.stats["maxHp"]) / 3.0))
	GameState.hero.hp = 1
	assert_false(pet._errand(TICK), "once a day")
	GameState.world.steps = DayNight.next_morning(GameState.world.steps)
	assert_true(pet._errand(TICK), "and tomorrow again")


func test_honey_waits_for_the_fight_to_be_over_and_comes_through_a_door() -> void:
	var pet := _bear(0)
	GameState.hero.hp = 1
	assert_false(pet._errand(TICK), "they are about")
	(_world.foes as SomeFoes).fighting = false
	for tick in 600:
		pet._physics_process(TICK)
		if pet._honey.has("comb"):
			break
	pet.come_up()
	assert_gt(GameState.hero.hp, 1, "in its jaws, so with them")
	assert_eq(pet._honey, {})


func test_its_paws_strike_all_in_front_of_it() -> void:
	for age: int in [0, 1]:
		var pet := _bear(age)
		pet.global_position = _hero.global_position
		pet.facing = "right"
		var foes: Array[Enemy] = [_foe(Vector2(20, 0)), _foe(Vector2(24, 14)), _foe(Vector2(-20, 0))]
		pet._throw(foes[0])
		await wait_seconds(0.2)
		var struck := foes.map(func(foe: Enemy) -> bool: return int(foe.fighter["hp"]) < 100000)
		assert_eq(struck, [true, age == 1, false], "at %d" % age)
		for foe in foes:
			foe.remove_from_group("mobs")


func test_its_coat_takes_half_of_a_blow() -> void:
	assert_eq(_bear(1).take_hit(10), 10)
	assert_eq(_bear(2).take_hit(10), 5)


func test_rearing_it_knocks_two_foes_off_their_feet() -> void:
	var pet := _bear(3)
	pet.global_position = _hero.global_position
	pet.facing = "right"
	var foes: Array[Enemy] = [_foe(Vector2(20, 0)), _foe(Vector2(24, 14)), _foe(Vector2(24, -14))]
	var down := func() -> int: return foes.filter(func(foe: Enemy) -> bool: return foe.ailments.is_stunned()).size()
	pet._throw(foes[0])
	await wait_seconds(0.2)
	assert_eq(down.call(), 2)
	for foe in foes:
		foe.ailments.effects.clear()
	pet._throw(foes[0])
	await wait_seconds(0.2)
	assert_eq(down.call(), 1, "the third, and nobody twice in a row")


func test_struck_down_it_sleeps_and_gets_up_whole_once_a_fight() -> void:
	var pet := _bear(4)
	pet.take_hit(pet.hp * 3)
	assert_true(pet.down())
	assert_eq(pet.doing(), "sleep")
	for tick in 60 * 6:
		pet._physics_process(TICK)
	assert_false(pet.down())
	assert_eq(pet.hp, pet.most())
	pet._safe_until = 0.0
	pet.take_hit(pet.hp * 3)
	assert_eq(pet.doing(), "fallen", "once a fight")


func test_the_cub_falls_over_its_feet_on_the_road_and_never_in_a_fight() -> void:
	var pet := _bear(0)
	_hero.global_position += Vector2(60, 0)
	pet._trips_in = 0.0
	pet._physics_process(TICK)
	assert_ne(pet.doing(), "trip", "a fight on")
	(_world.foes as SomeFoes).fighting = false
	pet._physics_process(TICK)
	assert_eq(pet.doing(), "trip")


func test_the_forest_on_its_back_has_the_years_seasons() -> void:
	var pet := _bear(4)
	_world.map.id = "town"
	for season: String in Seasons.NAMES:
		Seasons.held = season
		pet.come_up()
		var worn := (pet.sprite.sprite_frames.get_frame_texture("idle_right", 0) as AtlasTexture).atlas.resource_path
		assert_eq(worn.get_file(), "bear_4_brown%s.png" % ("" if season == Seasons.PLAIN else "_" + season))
	Seasons.held = Seasons.PLAIN
