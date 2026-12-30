extends GutTest
## The hero's animal in the world (Pet): how it fights at each age, whom its
## bark turns, that it lies down and gets up but never dies, what it learns
## from what the hero earns, and the moment it grows in.

const TICK := 1.0 / 60.0


class SomeFoes extends Foes:
	var fighting := true

	func in_fight(_linger := 0.0) -> bool:
		return fighting


class QuietFx extends WorldFx:
	func _ready() -> void:
		pass

	func float_text(_text: String, _at: Vector2, _color: Color, _big := false, _who: Node2D = null, _rise := -1.0) -> void:
		pass

	func float_number(_value: int, _at: Vector2, _color: Color, _crit := false, _who: Object = null) -> void:
		pass

	func dust(_at: Vector2, _held := false) -> void:
		pass

	func skill_flash(_at: Vector2, _color: Color, _glow := true, _under: Node2D = null, _linger := 0.0) -> void:
		pass


class QuietWords extends Messages:
	var said: Array[String] = []

	func _ready() -> void:
		pass

	func log_now(line: String, _while := Callable()) -> void:
		said.append(line)


class SomeFoe extends Enemy:
	func _ready() -> void:
		add_to_group("mobs")
		hunting = true
		fighter = Bestiary.spawn("wolf")
		set_physics_process(false)
		set_process(false)


var _world: World
var _hero: Player


func before_each() -> void:
	GameState.new_game("Robin", "warrior")


func after_each() -> void:
	GameState.new_game("Robin", "warrior")


## A bare world with the hero in its middle and their `id` beside them.
func _beside(id: String, age := 0) -> Pet:
	Pets.adopt(GameState.settlement, id, "Biscuit", Pets.kind(id)["coats"][0]["id"])
	Pets.kept(GameState.settlement, id)["xp"] = _xp_of(age)
	_world = autofree(preload("res://test/bare_world.gd").new())
	_hero = autofree(preload("res://test/bare_hero.gd").new())
	add_child(_hero)
	_world.player = _hero
	_world.foes = autofree(SomeFoes.new())
	_world.fx = autofree(QuietFx.new())
	_world.messages = autofree(QuietWords.new())
	var pet := Pet.new()
	pet.world = _world
	pet.id = id
	add_child_autofree(pet)
	pet.set_physics_process(false)
	_world.pet = pet
	return pet


func _xp_of(age: int) -> int:
	var xp := 0
	for at in range(1, age * int(Pets.data()["every"])):
		xp += HeroState.xp_to_next_for(at)
	return xp


func test_it_fights_as_its_age_says_and_never_worse_as_it_grows() -> void:
	for row: Dictionary in Pets.data()["kinds"]:
		var was := {"health": 0.0, "blow": 0.0, "draws": 0}
		for age in Pets.AGES:
			var now := Pets.fights(row["id"], age)
			assert_has(["guards", "pounces"], now["kind"], row["id"])
			assert_between(float(now["every"]), 1.0, 5.0, row["id"])
			for figure: String in was:
				assert_gte(float(now[figure]), float(was[figure]), "%s at %d: its %s" % [row["id"], age, figure])
			assert_between(float(now["health"]), 0.2, 1.5, "a friend, not a wall")
			assert_between(float(now["blow"]) / float(now["every"]), 0.3, 1.0, "nor what does the hero's fighting")
			was = now


func test_no_paw_slides_however_fast_it_walks() -> void:
	for row: Dictionary in Pets.data()["kinds"]:
		var pet := _beside(row["id"])
		for age in Pets.AGES:
			pet.wear(age)
			var frames := Gait.frames_for(Companion.HURRY * TICK, pet.gait.stride, TICK, pet.gait.quickest)
			assert_almost_eq(frames * pet.gait.stride, Companion.HURRY * TICK, 0.01, "%s at %d" % [row["id"], age])


func test_a_bark_turns_a_foe_on_the_one_that_guards() -> void:
	var pet := _beside("dog")
	var foe := SomeFoe.new()
	foe.world = _world
	add_child_autofree(foe)
	assert_eq(foe.attack.target(), _hero as Node2D)
	assert_true(foe.attack.turned_on(pet, 4.0))
	assert_eq(foe.attack.target(), pet as Node2D)
	pet.take_hit(pet.hp)
	foe.attack._keeps_until = 0.0
	foe.attack.pick()
	assert_eq(foe.attack.target(), _hero as Node2D, "it lies down: theirs again")
	foe.called = true
	assert_false(foe.attack.turned_on(pet, 4.0), "one called up by another came for the hero")


func test_it_lies_down_till_the_fight_is_over_and_never_dies() -> void:
	var pet := _beside("dog")
	var foes: SomeFoes = _world.foes
	pet.take_hit(pet.hp + 50)
	assert_true(pet.down())
	assert_eq(pet.doing(), "fallen")
	assert_false(Fought.up(pet), "nobody's to fight")
	assert_eq((_world.messages as QuietWords).said.size(), 1, "one line")
	pet._physics_process(TICK)
	assert_true(pet.down(), "while they are about")
	foes.fighting = false
	pet._physics_process(TICK)
	assert_false(pet.down())
	assert_eq(pet.hp, roundi(pet.most() * Companion.UP_WITH))


func test_it_learns_what_the_hero_earns_and_grows_once_it_is_calm() -> void:
	Pets.adopt(GameState.settlement, "cat", "Soot", "grey")
	var pet := _beside("dog")
	Pets.kept(GameState.settlement, "cat")["xp"] = _xp_of(1) - 1
	watch_signals(GameState)
	GameState.spoils.earn_xp(_xp_of(1))
	assert_eq(Pets.age(GameState.settlement, "dog"), 1)
	assert_signal_emit_count(GameState, "noted", 1, "the one at home is only heard of")
	assert_eq(pet.age, 0, "still what it was")
	assert_false(pet._may_grow(), "in a fight, it waits")
	(_world.foes as SomeFoes).fighting = false
	assert_true(pet._may_grow())
	pet.grow()
	assert_true(pet.grows())
	assert_eq(pet.age, 0, "it shakes itself first")
	# Esc: at its end at once.
	var esc := InputEventAction.new()
	esc.action = "menu"
	esc.pressed = true
	pet._unhandled_input(esc)
	assert_eq(pet.age, 1)
	assert_false(pet.grows())
	assert_eq(pet.hp, pet.most(), "whole, and more of it")


func test_e_strokes_it_at_hand_and_never_in_a_fight() -> void:
	var pet := _beside("cat")
	pet.global_position = _hero.global_position + Vector2(20, 0)
	assert_false(pet.in_reach(), "a fight on")
	(_world.foes as SomeFoes).fighting = false
	assert_true(pet.in_reach())
	pet.global_position += Vector2(60, 0)
	assert_false(pet.in_reach(), "too far for a hand")
