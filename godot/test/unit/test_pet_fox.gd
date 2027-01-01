extends "res://test/pet_case.gd"
## The fox's tricks (scripts/features/pet/kinds/fox.gd): the side it comes from,
## the coins it leaves with, the once it is only pretending, the foe it leads
## round, the one it burns, and the two that come out of its tails.


class StillSounds extends Soundscape:
	func _ready() -> void:
		pass


## A fox of `age` at the hero's right, on open ground.
func _fox(age: int) -> Pet:
	var pet := _beside("fox", age)
	_world.map = MapData.load_by_id("overworld")
	_world.soundscape = autofree(StillSounds.new())
	_world.actors = Node2D.new()
	add_child_autofree(_world.actors)
	_hero.world = _world
	_hero.global_position = Packs.middle(Vector2i(70, 40))
	pet.global_position = _hero.global_position + Vector2(30, 0)
	return pet


func after_each() -> void:
	GameState.settings.reduce_motion = false
	super()


func test_it_goes_round_a_foe_and_bites_it_from_behind() -> void:
	var pet := _fox(2)
	pet.global_position = _hero.global_position + Vector2(-20, 0)
	var foe := _foe(Vector2(24, 0))
	var nearest := INF
	var toes := INF
	for tick in 90:
		pet._fight(foe, TICK)
		nearest = minf(nearest, pet.global_position.distance_to(foe.global_position))
		toes = minf(toes, pet.global_position.distance_to(_hero.global_position))
		if pet._wind >= 0.0:
			break
	assert_gt(pet._wind, 0.0, "it has got there")
	assert_gt(pet.global_position.x, foe.global_position.x, "at its back")
	assert_gt(nearest, pet.reach_of(foe) * 0.7, "round it, not through")
	assert_gt(toes, Pet.TOES, "nor through the hero")


func test_each_bite_comes_back_with_a_coin_till_the_foe_has_no_more() -> void:
	GameState.settings.reduce_motion = true
	var pet := _fox(0)
	var foe := _foe()
	foe.fighter["gold"] = 3
	var had := GameState.pack.gold
	GameState.roll = func() -> float: return 0.9
	pet.land(foe.get_instance_id())
	assert_eq(GameState.pack.gold, had + 2)
	assert_eq((_world.fx as QuietFx).given.size(), 1, "seen")
	for bite in 3:
		pet.land(foe.get_instance_id())
	assert_eq(GameState.pack.gold, had + 3, "no more than it had on it")


func test_struck_down_it_is_only_pretending_and_only_once() -> void:
	var pet := _fox(1)
	pet.take_hit(pet.hp)
	assert_true(pet.down())
	assert_eq(pet.doing(), "dead")
	assert_eq((_world.messages as QuietWords).said, [] as Array[String], "not a word")
	pet._physics_process(pet.DEAD_S - TICK)
	_hero.dead = true
	pet._physics_process(TICK * 2.0)
	assert_true(pet.down(), "not over a fallen hero")
	_hero.dead = false
	pet._physics_process(TICK * 2.0)
	assert_false(pet.down(), "up, with foes about")
	assert_eq([pet.hp, pet.falls], [roundi(pet.most() * 0.5), 0])
	pet._safe_until = 0.0
	pet.take_hit(pet.hp)
	assert_eq(pet.doing(), "fallen", "nobody falls for it twice")
	(_world.foes as SomeFoes).fighting = false
	pet._physics_process(TICK)
	assert_false(pet._fooled, "but the next ones will")


func test_a_foe_runs_after_it_and_leaves_the_hero_be() -> void:
	var pet := _fox(2)
	var foe := _foe(Vector2(20, 0))
	pet.hero_fights(1, foe)
	assert_false(pet._calls_off(), "they are at that one")
	GameState.hero.hp = 1
	pet._next_bark = 0.0
	pet._next_blow = GameClock.played() + 60.0
	pet._fight(foe, TICK)
	assert_eq(foe.attack.target(), pet as Node2D, "and in trouble")
	var turned := 0.0
	var was := (pet.global_position - foe.global_position).angle()
	for tick in 60:
		pet._fight(foe, TICK)
		var now := (pet.global_position - foe.global_position).angle()
		turned += absf(angle_difference(was, now))
		was = now
	assert_gt(turned, PI / 2.0, "round and round")
	pet._runs_till = 0.0
	assert_false(pet._leads_on(TICK))
	foe.attack.friend = null
	assert_false(pet._calls_off(), "not again at once")


func test_whoever_strikes_it_burns_and_nobody_else() -> void:
	for age: int in [2, 3]:
		var pet := _fox(age)
		var foe := _foe()
		var other := _foe(Vector2(30, 0))
		Fought.hurt(_world, pet, foe.fighter, 1.0, foe.global_position)
		assert_eq(foe.ailments.kinds(), (["burn"] if age == 3 else []) as Array[String])
		assert_eq(other.ailments.kinds(), [] as Array[String])
		assert_eq(pet._glow != null, age == 3, "its light with it")
		foe.remove_from_group("mobs")
		other.remove_from_group("mobs")


func test_two_foxes_of_light_come_once_a_fight() -> void:
	GameState.settings.reduce_motion = true
	var pet := _fox(4)
	var foe := _foe()
	var called := _hero.lasting.called
	pet.land(foe.get_instance_id())
	assert_eq(called.size(), 2)
	for one in called:
		one.set_physics_process(false)
		var had := int(foe.fighter["hp"])
		one.land(foe.get_instance_id())
		assert_lt(int(foe.fighter["hp"]), had, "they bite")
	pet.land(foe.get_instance_id())
	assert_eq(called.size(), 2, "once")
	called[0].until = 0.0
	called[0]._physics_process(TICK)
	assert_eq(called.size(), 1, "and are gone")


func test_the_last_ones_feet_leave_a_light_that_goes_out() -> void:
	var pet := _fox(3)
	pet._treads()
	assert_null(pet._prints, "no other leaves any")
	pet.wear(4)
	for step in 6:
		pet._treads()
		pet.global_position.x += pet._prints.EVERY
	var prints: Node2D = pet._prints
	assert_eq(prints._left.size(), 5, "one a step, but for where it began")
	pet.global_position.x += 200.0
	pet._treads()
	assert_eq(prints._left.size(), 5, "none across a door")
	prints._process(prints.LASTS + TICK)
	assert_eq(prints._left.size(), 0)
