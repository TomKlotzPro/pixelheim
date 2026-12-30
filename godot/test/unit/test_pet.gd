extends GutTest
## The hero's animal in the world (Pet): how it fights at each age, whom its
## bark turns, that it lies down and gets up but never dies, what it learns
## from what the hero earns, the moment it grows in, and each of its tricks.

const TICK := 1.0 / 60.0


class SomeFoes extends Foes:
	var fighting := true

	func in_fight(_linger := 0.0) -> bool:
		return fighting


class QuietLooks extends SkillFx:
	func _ready() -> void:
		pass

	func impact(_who: Node2D, _from: Vector2, _alpha := 1.0, _great := false) -> void:
		pass


class QuietFx extends WorldFx:
	var given: Array[Dictionary] = []

	func _init() -> void:
		skills = QuietLooks.new()
		add_child(skills)

	func _ready() -> void:
		pass

	func show_gains(gains: Dictionary, _at: Vector2, _tallied := true, _at_once := false) -> void:
		given.append(gains)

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


class StillCamera extends CameraRig:
	func shake(_strength: float, _seconds: float, _along := Vector2.ZERO) -> void:
		pass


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
	_world.camera_rig = autofree(StillCamera.new())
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
			assert_has(["guards", "pounces", "afar"], now["kind"], row["id"])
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
	add_child(_world)
	pet.grow()
	assert_true(pet.grows())
	assert_eq(pet.age, 0, "it shakes itself first")
	# Esc: at its end at once.
	pet._growing.close()
	assert_eq(pet.age, 1)
	assert_eq(pet.hp, pet.most(), "whole, and more of it")
	await wait_process_frames(2)
	assert_false(pet.grows())
	remove_child(_world)


func test_e_strokes_it_at_hand_and_never_in_a_fight() -> void:
	var pet := _beside("cat")
	pet.global_position = _hero.global_position + Vector2(20, 0)
	assert_false(pet.in_reach(), "a fight on")
	(_world.foes as SomeFoes).fighting = false
	assert_true(pet.in_reach())
	pet.global_position += Vector2(60, 0)
	assert_false(pet.in_reach(), "too far for a hand")


# --- Its tricks -----------------------------------------------------------------

## A foe of `kind`, `off` from the hero.
func _foe(off := Vector2(20, 0), kind := "wolf") -> Enemy:
	var foe := Enemy.new()
	foe.world = _world
	foe.fighter = Bestiary.spawn(kind)
	foe.fighter["hp"] = 100000
	foe.fighter["maxHp"] = 100000
	add_child_autofree(foe)
	foe.add_to_group("mobs")
	foe.set_physics_process(false)
	foe.set_process(false)
	foe.plain()
	foe.hunting = true
	foe.enter(EnemyState.CHASE)
	foe.global_position = _hero.global_position + off
	return foe


func test_each_has_five_tricks_and_the_game_knows_every_one() -> void:
	var known := FileAccess.get_file_as_string("res://scripts/pet.gd") + FileAccess.get_file_as_string("res://scripts/state/upkeep.gd")
	for id: String in ["dog", "cat", "dragonet"]:
		assert_eq(Pets.tricks(id, Pets.AGES - 1).size(), Pets.AGES, id)
		for age in Pets.AGES:
			var trick: Dictionary = Pets.tricks(id, age)[-1]
			# Its first is how it fights.
			if age > 0:
				assert_string_contains(known, '"%s"' % trick["id"])
			_beside(id, age)
			assert_true(Pets.knows(GameState.settlement, trick["id"]))
			assert_eq(Pets.tricks(id, age).size(), age + 1)
	Pets.take(GameState.settlement, "")
	assert_false(Pets.knows(GameState.settlement, "pounce"), "nobody beside them, nobody's tricks")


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
	pet._fetch(TICK)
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
	pet._land(foe.get_instance_id())
	assert_true(foe.ailments.is_stunned())
	foe.ailments.effects.clear()
	pet._land(foe.get_instance_id())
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


func test_its_claws_leave_a_foe_bleeding_and_its_first_blow_counts_double() -> void:
	GameState.roll = func() -> float: return 0.5
	var took: Array[int] = []
	for age: int in [2, 3]:
		var pet := _beside("cat", age)
		var foe := _foe()
		for blow in 2:
			var had := int(foe.fighter["hp"])
			pet._land(foe.get_instance_id())
			took.append(had - int(foe.fighter["hp"]))
		assert_eq(foe.ailments.kinds(), ["bleed"] as Array[String])
		assert_gt(int(foe.ailments.effects[0]["power"]), 0)
	assert_eq(took[0], took[1], "a cat of its third age")
	assert_gt(took[2], took[3], "from the dark")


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
			var pet: Pet = both[0]
			var foe: Enemy = both[1]
			pet._next_blow = GameClock.played() + 100.0
			for tick in 180:
				pet._physics_process(TICK)
			var said := "at %d, its foe %s off the hero" % [age, off]
			assert_true(pet._well_placed(pet.global_position, foe), said)
			assert_between(pet.global_position.distance_to(foe.global_position) - pet._girth(foe), Pet.STANDS.x, Pet.STANDS.y, said)
			assert_eq(pet.facing, "right" if foe.global_position.x > pet.global_position.x else "left", said)
			foe.remove_from_group("mobs")


func test_its_breath_burns_the_first_on_its_line_then_everybody() -> void:
	for age: int in [1, 2]:
		var both := _dragonet(age, Vector2(48, 0))
		var pet: Pet = both[0]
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
	var pet: Pet = _dragonet(3)[0]
	var had := pet.hp
	pet._physics_process(TICK)
	assert_eq(pet.doing(), "fly")
	assert_eq(pet.take_hit(5), 0)
	assert_eq(pet.hp, had)
	(_world.foes as SomeFoes).fighting = false
	pet._physics_process(TICK)
	assert_eq(pet.take_hit(5), 5, "on the ground again")


func test_its_light_is_out_while_it_is_down() -> void:
	assert_null(_beside("dragonet", 0)._glow, "not yet")
	var pet := _beside("dragonet", 1)
	assert_true(pet._glow.is_in_group("lights"))
	pet.take_hit(pet.hp)
	assert_true(pet._glow.get_meta("unlit"))
	pet.get_up(1.0)
	assert_false(pet._glow.get_meta("unlit"))


func test_its_great_fire_is_for_three_about_the_hero_and_once_a_fight() -> void:
	var both := _dragonet(4)
	var pet: Pet = both[0]
	var second := _foe(Vector2(-20, 0))
	pet.global_position = both[1].global_position + Vector2(48 + pet._girth(both[1]), 0)
	pet._keep_off(both[1], TICK)
	assert_false(pet._heavy, "two of them")
	var third := _foe(Vector2(0, 30))
	pet._next_blow = 0.0
	pet._keep_off(both[1], TICK)
	assert_true(pet._heavy)
	pet._bring_down(1.0)
	await wait_seconds(0.4)
	for foe: Enemy in [both[1], second, third]:
		assert_eq(foe.ailments.kinds(), ["burn"] as Array[String])
	pet._next_blow = 0.0
	pet._keep_off(both[1], TICK)
	assert_false(pet._heavy, "spent")
	(_world.foes as SomeFoes).fighting = false
	pet._physics_process(TICK)
	assert_false(pet._spent, "and another for the next fight")


func test_a_grown_cat_lends_a_life_a_day() -> void:
	_beside("cat", 4)
	GameState.hero.hp = 3
	assert_false(GameState.upkeep.hurt(50))
	assert_true(GameState.upkeep.lent)
	assert_eq(GameState.hero.hp, 1)
	assert_true(GameState.upkeep.hurt(50), "one, not nine")
	GameState.hero.hp = 3
	GameState.world.steps += 1440
	assert_false(GameState.upkeep.hurt(50), "another day, another life")


func test_it_points_at_a_chest_still_shut() -> void:
	var pet := _beside("cat", 1)
	var chest: Dictionary = Interactables.chests_on("overworld").filter(func(one: Dictionary) -> bool: return not one.has("quest"))[0]
	var at := Vector2i(int(chest["x"]), int(chest["y"]))
	_world.map = MapData.load_by_id("overworld")
	_hero.global_position = Packs.middle(at + Vector2i(3, 0))
	pet._sniff()
	assert_eq(pet._smells, at)
	pet._smells = Pet.NO_CELL
	for one: Dictionary in Interactables.chests_on("overworld"):
		GameState.world.opened_chests.append(one["id"])
	pet._sniff()
	assert_eq(pet._smells, Pet.NO_CELL, "nothing left to smell")


## Up against a counter or a wall, their feet a pixel in it, the hero still has
## it beside them, never hidden behind their back.
func test_it_keeps_its_place_when_the_hero_leans_on_a_wall() -> void:
	var pet := _beside("dog")
	var map := MapData.load_by_id("town")
	_world.map = map
	var leant := 0
	for y in range(1, map.size.y - 2):
		for x in range(2, map.size.x - 2):
			var cell := Vector2i(x, y)
			var open := range(-2, 3).all(func(off: int) -> bool: return map.is_walkable(cell + Vector2i(off, 0)) and map.is_walkable(cell + Vector2i(off, 1)))
			if not open or map.is_walkable(cell + Vector2i.UP) or leant == 20:
				continue
			leant += 1
			var hero := Vector2(cell) * MapView.TILE + Vector2(8, 3)
			assert_false(Packs.walks_straight(map, hero, hero), "%s: in the wall" % cell)
			assert_gt(pet._place(hero).distance_to(hero), Pet.TOES, "%s" % cell)
	assert_gt(leant, 5)
