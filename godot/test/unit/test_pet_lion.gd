extends "res://test/pet_case.gd"
## The lion's tricks (scripts/features/pet/kinds/lion.gd): whom its roars stop, what
## the hero's blows count with it there, and the beasts that lie down for them.


class NoStops extends StillCamera:
	func hit_stop(_seconds: float, _scale := 0.08) -> void:
		pass

	func punch(_direction: Vector2) -> void:
		pass


func test_it_goes_for_the_foe_the_hero_struck_and_stays_at_it() -> void:
	var pet := _lion(0)
	var near := _foe(Vector2(16, 0))
	var struck := _foe(Vector2(60, 0))
	pet.hero_fights(1, struck)
	assert_eq(pet._pick_foe(), struck, "not the one that is nearest")
	assert_ne(pet._pick_foe(), near)


func test_one_foe_hesitates_when_it_tries_to_roar_and_not_at_once_again() -> void:
	var pet := _lion(0)
	var foe := _foe()
	pet.global_position = foe.global_position + Vector2(pet.reach_of(foe), 0)
	assert_true(pet._roars(foe))
	assert_eq(pet.doing(), "roar")
	pet._tried(foe.get_instance_id())
	assert_true(foe.ailments.is_stunned())
	foe.ailments.effects.clear()
	assert_false(pet._roars(foe))
	pet._next_roar = 0.0
	pet.global_position += Vector2(80, 0)
	assert_false(pet._roars(foe), "only once it is before it")


func test_the_heros_blows_count_a_tenth_more_while_it_stands() -> void:
	for age: int in [0, 1]:
		var pet := _lion(age)
		var foe := _foe()
		foe.take_hit(100, _hero.global_position)
		assert_eq(_taken(foe), 110 if age == 1 else 100, "at %d" % age)
		foe.wounds.seared(100, null, false)
		assert_eq(_taken(foe), 220 if age == 1 else 200, "a field's too")
		pet._sit_down()
		foe.take_hit(100, _hero.global_position)
		assert_eq(_taken(foe), 320 if age == 1 else 300, "none once it is down")


func test_the_blow_after_its_own_counts_half_as_much_again_once() -> void:
	var pet := _lion(2)
	var foe := _foe()
	var other := _foe(Vector2(30, 0))
	var struck := func(whom: Enemy) -> int:
		var had := int(whom.fighter["hp"])
		whom.take_hit(100, _hero.global_position)
		return had - int(whom.fighter["hp"])
	pet._land(foe.get_instance_id())
	assert_eq((foe.sprite.material as ShaderMaterial).get_shader_parameter("outline"), UiStyle.GOLD, "and it shows")
	assert_eq(struck.call(other), 110, "not on another")
	assert_eq(struck.call(foe), 165)
	assert_ne((foe.sprite.material as ShaderMaterial).get_shader_parameter("outline"), UiStyle.GOLD)
	assert_eq(struck.call(foe), 110, "once")
	pet._land(foe.get_instance_id())
	pet._open_until = 0.0
	pet._physics_process(TICK)
	assert_eq(struck.call(foe), 110, "nor long after")


func test_its_great_roar_stops_them_all_once_a_fight() -> void:
	var pet := _lion(3)
	var foe := _foe()
	var far := _foe(Vector2(90, 0))
	pet.global_position = _hero.global_position
	pet._next_roar = INF
	assert_false(pet._roars(foe), "not for one alone")
	GameState.hero.hp = 1
	assert_true(pet._roars(foe), "but for a hero badly hurt")
	pet._great_roar()
	assert_eq([foe.ailments.is_stunned(), far.ailments.is_stunned()], [true, false], "as far as it is heard")
	_foe(Vector2(-20, 0))
	assert_false(pet._roars(foe), "once")
	(_world.foes as SomeFoes).fighting = false
	pet._physics_process(TICK)
	assert_true(pet._roars(foe), "and in the next fight again")


func test_wild_beasts_lie_down_for_the_king_until_struck() -> void:
	for age: int in [3, 4]:
		var pet := _lion(age)
		var wolf := _at_home("wolf")
		assert_eq(pet.awes(wolf), age == 4, "at %d" % age)
		if age == 4:
			assert_eq(wolf.peace.pose, "lie")
			wolf.hunting = true
			pet._let_up()
			assert_eq([wolf.peace.pose, wolf.peace.feeding], ["idle", false], "struck")
	var king := _world.pet
	assert_false(king.awes(_at_home("orc")), "an orc is no beast")
	assert_false(king.awes(_foe()), "nor is one of a story's its to stop")
	var named := _at_home("wolf")
	named.boss_like = true
	assert_false(king.awes(named), "nor one of a name")


func test_a_mates_shout_does_not_bring_them_but_a_blow_does() -> void:
	_lion(4)
	var goblin := _at_home("goblin")
	var wolf := _at_home("wolf")
	wolf.peace.camp = CampLife.new()
	_world.foes.world = _world
	_world.foes.set_process(false)
	add_child(_world.foes)
	goblin._state = EnemyState.ALERT
	_world.foes.call_pack(goblin)
	assert_eq(wolf.peace.comes_in, INF, "it has seen the hero")
	goblin._state = EnemyState.IDLE
	_world.foes.call_pack(goblin)
	assert_eq(wolf.peace.comes_in, EnemyPeace.BREATH, "it was struck")


func test_they_get_up_once_the_hero_has_gone_by() -> void:
	var pet := _lion(4)
	var wolf := _at_home("wolf")
	pet.awes(wolf)
	pet._let_up()
	assert_eq(wolf.peace.pose, "lie")
	_hero.global_position += Vector2(200, 0)
	pet._let_up()
	assert_eq(wolf.peace.pose, "idle")


func _lion(age: int) -> Pet:
	var pet := _beside("lion", age)
	_world.camera_rig = autofree(NoStops.new())
	_world.map = MapData.load_by_id("overworld")
	return pet


## One of a pack of the wilds, home and at peace.
func _at_home(kind: String) -> Enemy:
	var foe := _foe(Vector2(40, 0), kind)
	foe.spawn_id = "forest_3"
	foe._state = EnemyState.IDLE
	foe.hunting = false
	return foe


func _taken(foe: Enemy) -> int:
	return 100000 - int(foe.fighter["hp"])
