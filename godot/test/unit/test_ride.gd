extends "res://test/pet_case.gd"
## The hero on their dragon (Ride, RideBelow): when it says no, what its passing
## does to those below, and its fire: three breaths, one back every four seconds,
## never on people nor on what isn't open ground. Where it may go and come down
## is test_flight.gd's.

## Open grass of the Reach, all round.
const MEADOW := Vector2i(70, 39)


func _ride() -> Ride:
	GameState.mark_seen(Ride.SEEN)
	var pet := _beside("dragonet", Pets.AGES - 1)
	(_world.foes as SomeFoes).fighting = false
	_world.map = MapData.load_by_id("overworld")
	_hero.global_position = Packs.middle(MEADOW)
	pet.global_position = Packs.middle(MEADOW)
	_hero.gait = pet.gait
	var ride := Ride.new()
	ride.world = _world
	ride.pet = pet
	add_child_autofree(ride)
	ride.set_physics_process(false)
	ride.set_process(false)
	ride.phase = Ride.FLIES
	ride.way = "right"
	return ride


func after_each() -> void:
	Ride.now = null
	super()


func test_it_says_no_in_a_fight_and_only_the_grown_dragon_carries_out_of_doors() -> void:
	var pet := _beside("dragonet", Pets.AGES - 1)
	_world.map = MapData.load_by_id("overworld")
	assert_true(Ride.carries(pet), "grown, under the sky")
	pet.global_position = _hero.global_position
	assert_true(Ride.refuses(pet), "a fight is on")
	Ride.on(pet)
	assert_null(Ride.now, "it stayed on the ground")
	_world.map = MapData.load_by_id("town_inn")
	assert_false(Ride.carries(pet), "nor under a roof")
	_world.map = MapData.load_by_id("overworld")
	pet.age = Pets.AGES - 2
	assert_false(Ride.carries(pet), "nor before it is grown")


func test_three_breaths_then_one_every_four_seconds() -> void:
	var below := _ride().below
	for nth in 4:
		below.breathe()
	assert_eq(below.breaths, 0.0, "three, and the fourth is a cough")
	below.tick(RideBelow.BACK_S)
	assert_eq(below.breaths, 1.0, "one is back")
	below.tick(RideBelow.BACK_S * 9.0)
	assert_eq(below.breaths, 3.0, "never more than three")


## The fire falls ahead of it: on a foe there, once a breath, and it goes on
## burning; with somebody of the village by, it doesn't fall at all.
func test_its_fire_burns_a_foe_and_spares_people() -> void:
	var ride := _ride()
	var foe := _foe(Vector2(RideBelow.AHEAD, 0))
	var burnt := {}
	ride.below._flame(0, burnt)
	ride.below._flame(0, burnt)
	await wait_seconds(RideBelow.FALLS_S + 0.15)
	var hurt := int(foe.fighter["maxHp"]) - int(foe.fighter["hp"])
	assert_gt(hurt, 0, "burnt")
	assert_true(foe.ailments.effects.any(func(one: Dictionary) -> bool: return one["kind"] == "burn"), "and goes on burning")
	foe.fighter["hp"] = foe.fighter["maxHp"]
	var by: Node2D = autofree(Node2D.new())
	add_child(by)
	by.add_to_group("npcs")
	by.global_position = foe.global_position + Vector2(0, 20)
	ride.below._flame(0, {})
	await wait_seconds(RideBelow.FALLS_S + 0.15)
	assert_eq(foe.fighter["hp"], foe.fighter["maxHp"], "nobody of the village is ever near it")


func test_who_hunted_the_hero_goes_home() -> void:
	var ride := _ride()
	var foe := _foe()
	assert_eq(foe.state, EnemyState.CHASE)
	ride.below._foes()
	assert_eq(foe.state, EnemyState.HOMEWARD)


## It never comes down on somebody: their cell is no ground of its.
func test_it_comes_down_beside_people() -> void:
	var ride := _ride()
	assert_eq(Flight.nearest(_world.map, ride._free(), MEADOW), MEADOW, "right there, nobody by")
	var by: Node2D = autofree(Node2D.new())
	add_child(by)
	by.add_to_group("npcs")
	by.global_position = Packs.middle(MEADOW)
	var spot := Flight.nearest(_world.map, ride._free(), MEADOW)
	assert_gt(maxi(absi(spot.x - MEADOW.x), absi(spot.y - MEADOW.y)), Flight.ROOM, "clear of them")
