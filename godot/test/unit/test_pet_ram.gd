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
