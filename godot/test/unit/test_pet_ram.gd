extends "res://test/pet_case.gd"
## The hero's goat (scripts/features/pet/kinds/ram.gd): its charge, through its
## foe and never through the hero, a door or a wall, and its tricks.

const HERE := Vector2i(15, 15)


## The goat of `age` in the open, `shut` cells aside, the hero in the middle and
## at a foe `foe_at` from them.
func _goat(age: int, foe_at := Vector2(0, -20), shut: Array[Vector2i] = []) -> Array:
	var pet := _beside("ram", age)
	_world.map = MapData.new()
	_world.map.size = Vector2i(30, 30)
	for cell in 900:
		_world.map.grid[Vector2i(cell % 30, cell / 30)] = "grass"
	for cell in shut:
		_world.map.grid.erase(cell)
	_hero.global_position = Packs.middle(HERE)
	var foe := _foe(foe_at)
	pet.global_position = _hero.global_position + Vector2(-30, 12)
	pet.hero_fights(5, foe)
	return [pet, foe]


## Its ticks till it has charged, or for `most`, with what it did at each.
func _charge(pet: Pet, most := 6.0, each := Callable()) -> Array[String]:
	var did: Array[String] = []
	for tick in int(most / TICK):
		pet._physics_process(TICK)
		if did.is_empty() or did[-1] != pet.doing():
			did.append(pet.doing())
		if each.is_valid():
			each.call()
		if did[-1] == "skid" and pet._wind < 0.0:
			break
	return did


func test_it_lowers_its_head_and_runs_straight_through_its_foe() -> void:
	for age: int in [0, 2, 4]:
		for off: Vector2 in [Vector2(0, -20), Vector2(18, 0), Vector2(-60, 20)]:
			var both := _goat(age, off)
			var pet: Pet = both[0]
			var foe: Enemy = both[1]
			var said := "at %d, its foe %s off the hero" % [age, off]
			pet._spent = true
			var nearest := [INF]
			var did := _charge(pet, 6.0, func() -> void: nearest[0] = minf(nearest[0], pet.global_position.distance_to(foe.global_position)))
			assert_eq(did.slice(-3), ["windup", "charge", "skid"] as Array[String], said)
			assert_lt(nearest[0], 4.0, "through it, " + said)
			assert_gt(pet.global_position.distance_to(foe.global_position), pet.reach_of(foe), "and past it, " + said)
			assert_lt(int(foe.fighter["hp"]), int(foe.fighter["maxHp"]), said)
			foe.remove_from_group("mobs")


func test_it_never_runs_through_the_hero_wherever_they_stand() -> void:
	for nth in 8:
		var both := _goat(4, Vector2.from_angle(TAU * nth / 8.0) * 18.0)
		var pet: Pet = both[0]
		pet._spent = true
		var ran := [INF]
		_charge(pet, 6.0, func() -> void:
			if pet._left >= 0.0:
				ran[0] = minf(ran[0], pet.global_position.distance_to(_hero.global_position)))
		assert_between(ran[0], Pet.TOES, 1000.0, "its foe the %d. way round them" % nth)
		(both[1] as Enemy).remove_from_group("mobs")


func test_the_hero_in_its_way_it_stops_short_of_them() -> void:
	var both := _goat(1, Vector2(0, -40))
	var pet: Pet = both[0]
	var foe: Enemy = both[1]
	pet.global_position = foe.global_position - Vector2(pet.reach_of(foe) + 40, 0)
	pet._fight(foe, TICK)
	assert_eq(pet.doing(), "windup")
	for tick in 200:
		pet._physics_process(TICK)
		if pet._left > 0.0:
			_hero.global_position = foe.global_position + Vector2(30, 0)
		if pet.doing() == "skid":
			break
	assert_eq(pet.doing(), "skid")
	assert_lt(pet.global_position.x, _hero.global_position.x - Pet.TOES)


func test_a_foe_that_steps_aside_as_it_runs_is_struck_all_the_same() -> void:
	var both := _goat(0, Vector2(0, -40))
	var pet: Pet = both[0]
	var foe: Enemy = both[1]
	_charge(pet, 6.0, func() -> void:
		if pet._left > 0.0 and pet._met.is_empty():
			foe.global_position += pet._way.orthogonal() * 2.0)
	assert_lt(int(foe.fighter["hp"]), int(foe.fighter["maxHp"]))


func test_never_out_by_a_door_nor_into_a_wall() -> void:
	# Only a way out east of its foe: it runs the other way, or not at all.
	var both := _goat(3, Vector2(0, -40))
	var pet: Pet = both[0]
	var foe: Enemy = both[1]
	var at := Packs.cell_of(foe.global_position)
	for y in range(-2, 3):
		_world.map.portals[at + Vector2i(2, y)] = {"mapId": "town"}
	var out := [false]
	_charge(pet, 6.0, func() -> void: out[0] = out[0] or _world.map.portals.has(Packs.cell_of(pet.global_position)))
	assert_eq(pet.doing(), "skid")
	assert_false(out[0])


## In a passage two cells high and four wide it has no room to run: it butts from
## its foe's side, and is never in the rock.
func test_with_no_room_to_run_it_butts_from_its_foes_side() -> void:
	var rock: Array[Vector2i] = []
	for cell in 900:
		var spot := Vector2i(cell % 30, cell / 30)
		if spot.x < 14 or spot.x > 17 or spot.y < 15 or spot.y > 16:
			rock.append(spot)
	var both := _goat(2, Vector2(24, 0), rock)
	var pet: Pet = both[0]
	var foe: Enemy = both[1]
	pet.global_position = _hero.global_position + Vector2(-8, 8)
	var did := {}
	for tick in 240:
		pet._physics_process(TICK)
		did[pet.doing()] = true
		assert_true(_world.map.is_walkable(Packs.cell_of(pet.global_position)))
	await wait_seconds(0.2)
	assert_false(did.has("charge"))
	assert_true(did.has("attack"))
	assert_lt(int(foe.fighter["hp"]), int(foe.fighter["maxHp"]))


func test_its_blow_throws_its_foe_back_and_away_from_it() -> void:
	var both := _goat(0)
	var foe: Enemy = both[1]
	_charge(both[0])
	assert_gt(foe.wounds.knock.length(), EnemyWounds.KNOCK_PUSH * 2.0)
	assert_gt(foe.wounds.knock.dot(both[0]._way), 0.0)


func test_its_bags_carry_more_from_its_second_age_on_and_only_beside_them() -> void:
	var town := GameState.settlement
	var most := GameState.upkeep.carry_capacity()
	_beside("ram", 0)
	assert_eq(GameState.upkeep.carry_capacity(), most, "a kid carries nothing")
	_beside("ram", 1)
	assert_eq(GameState.upkeep.carry_capacity(), most + Pets.BAGS)
	assert_eq(Skills.carry_capacity(GameState.hero, GameState.pack), most + Pets.BAGS, "the pages say the same")
	Pets.take(town, "")
	assert_eq(GameState.upkeep.carry_capacity(), most, "sent home, its bags with it")


func test_a_blow_stops_it_till_it_is_stubborn() -> void:
	for age: int in [1, 2]:
		var both := _goat(age)
		var pet: Pet = both[0]
		for tick in 400:
			pet._physics_process(TICK)
			if pet._left > 0.0:
				break
		assert_eq(pet.take_hit(1), 1)
		assert_eq(pet.doing(), "skid" if age == 1 else "charge", "at %d" % age)
		(both[1] as Enemy).remove_from_group("mobs")


func test_a_raised_guard_is_no_use_against_a_stubborn_one() -> void:
	for age: int in [1, 2]:
		var both := _goat(age)
		var foe: Enemy = both[1]
		foe.set_guarding(true)
		both[0].land(foe.get_instance_id())
		assert_eq(foe.ailments.is_stunned(), age == 2, "at %d" % age)
		foe.remove_from_group("mobs")


func test_everybody_on_its_line_from_its_fourth_age_on() -> void:
	for age: int in [2, 3]:
		var both := _goat(age, Vector2(0, -40))
		var pet: Pet = both[0]
		var foe: Enemy = both[1]
		var next := _foe(Vector2(24, -40))
		var beside := _foe(Vector2(0, -76))
		pet.global_position = foe.global_position - Vector2(pet.reach_of(foe) + 40, 0)
		_charge(pet)
		var hurt := [foe, next, beside].map(func(one: Enemy) -> bool: return int(one.fighter["hp"]) < int(one.fighter["maxHp"]))
		assert_eq(hurt, [true, age == 3, false], "at %d" % age)
		for one: Enemy in [foe, next, beside]:
			one.remove_from_group("mobs")


func test_its_golden_horns_stun_everybody_about_it_once_a_fight() -> void:
	var both := _goat(4)
	var pet: Pet = both[0]
	var foe: Enemy = both[1]
	pet._fight(foe, TICK)
	assert_false(pet._heavy, "one of them")
	var second := _foe(Vector2(20, 0))
	var far := _foe(Vector2(90, 0))
	pet._next_blow = 0.0
	for tick in 200:
		pet._physics_process(TICK)
		if pet._heavy:
			break
	assert_true(pet._heavy)
	pet._bring_down(1.0)
	await wait_seconds(0.2)
	assert_eq([foe, second, far].map(func(one: Enemy) -> bool: return one.ailments.is_stunned()), [true, true, false])
	assert_true(pet._spent)
	(_world.foes as SomeFoes).fighting = false
	pet._physics_process(TICK)
	assert_false(pet._spent, "and again in the next one")


func test_its_storm_flares_now_and_then_and_never_with_reduce_motion() -> void:
	var pet := _beside("ram", 4)
	for still: bool in [false, true]:
		GameState.settings.reduce_motion = still
		pet._flares_in = 0.1
		var most := 0.0
		for tick in 30:
			pet._storm(TICK)
			most = maxf(most, pet._lightning.modulate.a)
		if still:
			assert_lt(most, 0.5, "calm with Reduce motion")
		else:
			assert_gt(most, 0.8, "lit from inside")
	GameState.settings.reduce_motion = false


func test_its_hooves_leave_frost_that_thaws() -> void:
	var pet: Pet = _goat(4)[0]
	for tick in 90:
		pet.walk_to(pet.global_position + Vector2(40, 0), 60.0, TICK)
		pet._tread()
	assert_gt(pet._frost.prints.size(), 1)
	pet._frost._process(20.0)
	assert_eq(pet._frost.prints.size(), 0)
