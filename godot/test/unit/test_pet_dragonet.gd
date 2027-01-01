extends "res://test/pet_case.gd"
## The crown's dragonet (scripts/features/pet/kinds/dragonet.gd): where it stands
## to breathe from, what its fire does, its light, and that nothing reaches it in
## the air.


## The dragonet of `age` on the way between the hero and the foe they fight, over
## open ground.
func _dragonet(age: int, foe_at := Vector2(16, 0)) -> Array:
	var pet := _beside("dragonet", age)
	_world.map = MapData.new()
	_world.map.size = Vector2i(30, 30)
	for cell in 900:
		_world.map.grid[Vector2i(cell % 30, cell / 30)] = "grass"
	_hero.global_position = Packs.middle(Vector2i(15, 15))
	var foe := _foe(foe_at)
	pet.global_position = _hero.global_position + foe_at / 2.0
	pet.hero_fights(5, foe)
	return [pet, foe]


func test_from_afar_it_keeps_off_its_foe_and_out_of_the_heros_way() -> void:
	for age: int in [0, 2, 4]:
		for off: Vector2 in [Vector2(16, 0), Vector2(0, -20), Vector2(-90, 10)]:
			var both := _dragonet(age, off)
			var pet: Winged = both[0]
			var foe: Enemy = both[1]
			pet._next_blow = GameClock.played() + 100.0
			for tick in 180:
				pet._physics_process(TICK)
			var said := "at %d, its foe %s off the hero" % [age, off]
			assert_true(pet._well_placed(pet.global_position, foe), said)
			assert_between(pet.global_position.distance_to(foe.global_position) - pet._girth(foe), pet.STANDS.x, pet.STANDS.y, said)
			assert_eq(pet.facing, "right" if foe.global_position.x > pet.global_position.x else "left", said)
			foe.remove_from_group("mobs")


func test_its_breath_burns_the_first_on_its_line_then_everybody() -> void:
	for age: int in [1, 2]:
		var both := _dragonet(age, Vector2(48, 0))
		var pet: Winged = both[0]
		pet.global_position = _hero.global_position
		var next := _foe(Vector2(68, 0))
		var beside := _foe(Vector2(48, 40))
		pet._breathe(both[1])
		await wait_seconds(0.5)
		assert_eq(both[1].ailments.kinds(), ["burn"] as Array[String])
		assert_eq(next.ailments.kinds().size(), 1 if age == 2 else 0, "the one behind it, at %d" % age)
		assert_eq(beside.ailments.kinds().size(), 0, "off its line")
		for foe: Enemy in [both[1], next, beside]:
			foe.remove_from_group("mobs")


func test_in_a_fight_it_stays_in_the_air_where_no_blow_reaches_it() -> void:
	var pet: Winged = _dragonet(3)[0]
	var had := pet.hp
	pet._physics_process(TICK)
	assert_eq(pet.doing(), "fly")
	assert_eq(pet.take_hit(5), 0)
	assert_eq(pet.hp, had)
	(_world.foes as SomeFoes).fighting = false
	pet._physics_process(TICK)
	assert_eq(pet.take_hit(5), 5, "on the ground again")


func test_its_light_is_out_while_it_is_down() -> void:
	assert_null(_beside("dragonet", 0).get("_glow"), "not yet")
	var pet := _beside("dragonet", 1)
	assert_true(pet._glow.is_in_group("lights"))
	pet.take_hit(pet.hp)
	assert_true(pet._glow.get_meta("unlit"))
	pet.get_up(1.0)
	assert_false(pet._glow.get_meta("unlit"))


func test_its_great_fire_is_for_three_about_the_hero_and_once_a_fight() -> void:
	var both := _dragonet(4)
	var pet: Winged = both[0]
	var second := _foe(Vector2(-20, 0))
	pet.global_position = both[1].global_position + Vector2(48 + pet._girth(both[1]), 0)
	pet._fight(both[1], TICK)
	assert_false(pet._heavy, "two of them")
	var third := _foe(Vector2(0, 30))
	pet._next_blow = 0.0
	pet._fight(both[1], TICK)
	assert_true(pet._heavy)
	pet._bring_down(1.0)
	await wait_seconds(0.4)
	for foe: Enemy in [both[1], second, third]:
		assert_eq(foe.ailments.kinds(), ["burn"] as Array[String])
	pet._next_blow = 0.0
	pet._fight(both[1], TICK)
	assert_false(pet._heavy, "spent")
	(_world.foes as SomeFoes).fighting = false
	pet._physics_process(TICK)
	assert_false(pet._spent, "and another for the next fight")


func test_grown_it_stands_before_nobody() -> void:
	var pet := _beside("dragonet")
	pet.wear(Pets.AGES - 1)
	assert_gte(pet.half, Pet.LARGE)
	_world.map = MapData.load_tiered("town_house", [], Crowning.CASTLE)
	add_child(_world)
	var hero := Packs.middle(Vector2i(19, 9))
	for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		pet._ahead = way
		assert_true(pet._has_room(pet._place(hero), hero), "the hero in sight, going %s" % way)
	assert_false(pet._has_room(hero + Vector2(4, 8), hero))
	remove_child(_world)
