extends "res://test/pet_case.gd"
## The hero's animal in the world (Pet): how it fights at each age, whom its
## bark turns, that it lies down and gets up but never dies, what it learns
## from what the hero earns, the moment it grows in, and that the game knows
## each of its tricks. A kind's own are in test_pet_<kind>.gd.


func test_it_fights_as_its_age_says_and_never_worse_as_it_grows() -> void:
	for row: Dictionary in Pets.data()["kinds"]:
		var was := {"health": 0.0, "blow": 0.0, "draws": 0}
		for age in Pets.AGES:
			var now := Pets.fights(row["id"], age)
			assert_has(["guards", "pounces", "afar", "dives", "charges", "hunts"], now["kind"], row["id"])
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


## Its first is how it fights; the four others are somewhere: in its own script,
## or in the rules that ask for them (Pets.knows).
func test_each_has_five_tricks_and_the_game_knows_every_one() -> void:
	var rules := ""
	for folder: String in ["res://scripts", "res://scripts/state"]:
		for file in DirAccess.get_files_at(folder):
			if file.ends_with(".gd"):
				rules += FileAccess.get_file_as_string("%s/%s" % [folder, file])
	for row: Dictionary in Pets.data()["kinds"]:
		var id: String = row["id"]
		var known := rules + FileAccess.get_file_as_string("res://scripts/features/pet/kinds/%s.gd" % id)
		assert_eq(Pets.tricks(id, Pets.AGES - 1).size(), Pets.AGES, id)
		for age in Pets.AGES:
			var trick: Dictionary = Pets.tricks(id, age)[-1]
			if age > 0:
				assert_true(known.contains('"%s")' % trick["id"]), "%s: nobody asks for %s" % [id, trick["id"]])
			_beside(id, age)
			assert_true(Pets.knows(GameState.settlement, trick["id"]))
			assert_eq(Pets.tricks(id, age).size(), age + 1)
	Pets.take(GameState.settlement, "")
	assert_false(Pets.knows(GameState.settlement, "pounce"), "nobody beside them, nobody's tricks")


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


## Nowhere about the hero is there room for one so large: it comes right behind
## them and stands there, never walking on the spot.
func test_one_too_large_for_the_place_still_comes_to_a_stand() -> void:
	var pet := _beside("dog", Pets.AGES - 1)
	(_world.foes as SomeFoes).fighting = false
	var map := MapData.load_by_id("overworld")
	_world.map = map
	for at in map.size.x * map.size.y:
		var cell := Vector2i(at % map.size.x, at / map.size.x)
		_hero.global_position = Packs.middle(cell)
		if map.is_walkable(cell) and is_equal_approx(pet._place(_hero.global_position).distance_to(_hero.global_position), Pet.TOES):
			break
	pet.global_position = _hero.global_position + Vector2(-Pet.TOES, 0)
	for step in 120:
		pet._follow(TICK)
	assert_almost_eq(pet.global_position.distance_to(_hero.global_position), Pet.TOES, 2.5)
	assert_string_starts_with(pet.sprite.animation, "idle")


## A person a step off, or a board at hand, has E before a pat.
func test_e_is_for_somebody_near_before_their_animal() -> void:
	var pet := _beside("cat", 0)
	(_world.foes as SomeFoes).fighting = false
	pet.global_position = _hero.global_position + Vector2(-14, 0)
	_hero.face(Vector2.DOWN)
	var e := Interaction.new()
	autofree(e)
	e.world = _world
	assert_true(e.for_pet(), "nobody else about")
	var by := Npc.new()
	autofree(by)
	by.data = {"id": "x", "x": 0, "y": 0, "sprite": "villager", "name": "X", "wander": false, "lines": ["X"]}
	by.add_to_group("npcs")
	by.world = _world
	_world.map = MapData.load_by_id("town")
	_hero.add_sibling(by)
	by.position = _hero.position + Vector2(0, 2.0 * MapView.TILE)
	assert_false(e.for_pet(), "somebody two steps off")
