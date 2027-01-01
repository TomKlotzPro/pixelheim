extends "res://test/pet_case.gd"
## The dog's tricks (scripts/features/pet/kinds/dog.gd): what it fetches, whom its
## growl throws back, whom its bite holds, and the blow it takes for the hero.


func test_it_fetches_one_more_of_what_a_foe_carries_now_and_then() -> void:
	var pet := _beside("dog", 1)
	var had := int(GameState.pack.items.get("wolf_pelt", 0))
	GameState.roll = func() -> float: return 0.99
	pet.sent_for(_foe())
	assert_eq(int(GameState.pack.items.get("wolf_pelt", 0)), had, "not every time")
	GameState.roll = func() -> float: return 0.0
	pet.sent_for(_foe(Vector2(3, 0)))
	assert_eq(int(GameState.pack.items.get("wolf_pelt", 0)), had + 1, "in the pack at once")
	(_world.foes as SomeFoes).fighting = false
	pet.global_position = _hero.global_position
	assert_true(pet._errand(TICK))
	assert_eq((_world.fx as QuietFx).given.size(), 1, "and shown once it has got to it")
	var scale := int(GameState.pack.items.get("dragon_scale", 0))
	pet.sent_for(_foe(Vector2.ZERO, "dragon"))
	assert_eq(int(GameState.pack.items.get("dragon_scale", 0)), scale, "never what is had but once")


func test_its_growl_throws_back_whoever_is_too_near_the_hero() -> void:
	for age: int in [1, 2]:
		var pet := _beside("dog", age)
		var near := _foe(Vector2(16, 0))
		var far := _foe(Vector2(60, 0))
		assert_true(pet._bark())
		assert_eq(near.wounds.knock_left > 0.0, age == 2, "at %d" % age)
		assert_almost_eq(far.wounds.knock_left, 0.0, 0.001)
		near.remove_from_group("mobs")
		far.remove_from_group("mobs")


func test_its_first_bite_holds_a_foe_and_no_other() -> void:
	var pet := _beside("dog", 3)
	var foe := _foe()
	pet.land(foe.get_instance_id())
	assert_true(foe.ailments.is_stunned())
	foe.ailments.effects.clear()
	pet.land(foe.get_instance_id())
	assert_false(foe.ailments.is_stunned())


func test_the_blows_are_for_it_when_the_hero_is_badly_hurt() -> void:
	var pet := _beside("dog", 4)
	pet.global_position = _hero.global_position
	assert_false(pet.steps_in(5), "they can take it themselves")
	GameState.hero.hp = 1
	var had := pet.hp
	assert_true(pet.steps_in(5))
	assert_eq(pet.hp, had - 5)
	assert_false(pet.steps_in(5), "not every one of them")
	pet._next_step_in = 0.0
	pet.global_position += Vector2(200, 0)
	assert_false(pet.steps_in(5), "too far off")


func test_every_head_barks_in_its_turn() -> void:
	for age: int in [1, 4]:
		var pet := _beside("dog", age)
		Sound._played_at.clear()
		var barks := Sound.asked
		pet.speak()
		assert_eq(Sound.asked - barks, 1, "never two at once")
		await wait_seconds(pet.IN_TURN * 4.0)
		assert_eq(Sound.asked - barks, pet.HEADS[age], "at %d" % age)
