extends "res://test/pet_case.gd"
## The hero's animal in the world (Pet): how it fights at each age, whom its
## bark turns, that it lies down and gets up but never dies, what it learns
## from what the hero earns, the moment it grows in, and that the game knows
## each of its tricks. A kind's own are in test_pet_<kind>.gd.


class HeardFx extends QuietFx:
	var said: Array[String] = []

	func float_text(text: String, _at: Vector2, _color: Color, _big := false, _who: Node2D = null, _rise := -1.0) -> void:
		said.append(text)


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
	var map := MapData.load_by_id("seacave")
	_world.map = map
	for at in map.size.x * map.size.y:
		var cell := Vector2i(at % map.size.x, at / map.size.x)
		_hero.global_position = Packs.middle(cell)
		if map.is_walkable(cell) and is_equal_approx(pet._place(_hero.global_position).distance_to(_hero.global_position), Pet.TOES):
			break
	assert_true(map.is_walkable(Packs.cell_of(_hero.global_position)), "such a place")
	pet.global_position = _hero.global_position + Vector2(-Pet.TOES, 0)
	for step in 120:
		pet._follow(TICK)
	assert_almost_eq(pet.global_position.distance_to(_hero.global_position), Pet.TOES, 2.5)
	assert_string_starts_with(pet.sprite.animation, "idle")


## Wherever they stop, out on the Reach or at Odo's, whichever way they came, the
## largest of them never stand before the hero, wings and all; and where one does
## pass before them in a fight, its body shows them, as a great foe's does.
func test_the_largest_hide_the_hero_nowhere() -> void:
	for kind: String in ["bear", "griffin", "fox"]:
		var pet := _beside(kind, Pets.AGES - 1)
		for place: String in ["overworld", "town_shop", "town_inn"]:
			var map := MapData.load_by_id(place)
			_world.map = map
			for at in range(0, map.size.x * map.size.y, 97 if place == "overworld" else 1):
				var cell := Vector2i(at % map.size.x, at / map.size.x)
				if not map.is_walkable(cell):
					continue
				var hero := Packs.middle(cell)
				pet.global_position = hero
				pet._further_from = Pet.NO_CELL
				pet._ahead = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT][at % 4]
				var stands := pet._place(hero)
				if stands.y > hero.y:
					assert_false(pet._hides(stands, hero, hero), "%s in %s at %s" % [kind, place, cell])
		assert_gt(pet.number, 0)
		pet.sprite.position.y -= 6.0
		pet._process(TICK)
		assert_eq(float((pet.sprite.material as ShaderMaterial).get_shader_parameter("stands")) + pet.sprite.global_position.y, pet.global_position.y, "%s: from its feet, leaping too" % kind)
	assert_eq(_beside("cat", 0).number, 0, "a little one hides nobody")


## Nor at its work: its nose to a chest, close to them or well behind in a
## fight, whichever way the chest or the foe lies.
func test_the_largest_hide_the_hero_no_more_at_their_work() -> void:
	for kind: String in ["bear", "griffin", "cat"]:
		var pet := _beside(kind, Pets.AGES - 1)
		(_world.foes as SomeFoes).fighting = false
		_open_ground()
		var hero := _hero.global_position
		for way in 8:
			var off := Vector2.from_angle(TAU * way / 8.0) * 6.0 * MapView.TILE
			pet._points_at = Packs.cell_of(hero + off)
			pet.global_position = pet._place(hero)
			pet._quiet = 0.0
			pet._stand(TICK)
			assert_false(pet._hides(pet.global_position, hero, pet.global_position + (Vector2.LEFT if pet.facing == "left" else Vector2.RIGHT)), "%s, a chest at %s" % [kind, off])
			pet._points_at = Pet.NO_CELL
			var foe := _foe(off)
			for order: String in [Pets.CLOSE, Pets.BACK]:
				Pets.ask(GameState.settlement, kind, order)
				var post := pet._asked_to(hero)
				assert_ne(post, Vector2.INF, "%s, %s, a foe at %s" % [kind, order, off])
				assert_false(pet._hides(post, hero, foe.global_position), "%s, %s, a foe at %s" % [kind, order, off])
			Pets.ask(GameState.settlement, kind, "")
			foe.free()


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


func _open_ground() -> void:
	_world.map = MapData.new()
	for y in 20:
		for x in 20:
			_world.map.grid[Vector2i(x, y)] = "grass"
	_hero.global_position = Packs.middle(Vector2i(10, 10))


## What is asked of it on its page (AnimalScreen). To keep back: it is at nobody
## and nobody is at it, and it holds itself behind the hero.
func test_asked_to_keep_back_it_is_out_of_the_fight() -> void:
	var pet := _beside("dog", 4)
	_open_ground()
	var foe := _foe(Vector2(20, 0))
	pet.hero_fights(1, foe)
	assert_eq(pet._pick_foe(), foe, "its nature")
	Pets.ask(GameState.settlement, "dog", Pets.BACK)
	assert_null(pet._pick_foe())
	assert_false(Fought.up(pet), "nobody's to strike")
	assert_false(pet.minded())
	GameState.hero.hp = 1
	assert_false(pet.steps_in(50), "not even then")
	var post := pet._asked_to(_hero.global_position)
	assert_lt(post.x, _hero.global_position.x, "behind them")
	assert_gt(post.distance_to(_hero.global_position), pet.near)
	pet._bristle()
	assert_eq(pet.doing(), "sit")


## To stay close: only those about the hero, and between the two.
func test_asked_to_stay_close_it_fights_who_comes_near() -> void:
	var pet := _beside("cat", 2)
	_open_ground()
	Pets.ask(GameState.settlement, "cat", Pets.CLOSE)
	var foe := _foe(Vector2(Pet.RING + 20.0, 0))
	pet.hero_fights(1, foe)
	assert_null(pet._pick_foe(), "too far off for it")
	assert_between(pet._asked_to(_hero.global_position).x, _hero.global_position.x + 1.0, foe.global_position.x - 1.0, "in between")
	foe.global_position = _hero.global_position + Vector2(20, 0)
	assert_eq(pet._pick_foe(), foe)


## A treat given on its page is in the one that walks: as hale as it was.
func test_what_it_is_given_it_has_at_once() -> void:
	var pet := _beside("dog", 2)
	var most := pet.most()
	pet.hp = most / 2
	for nth in Pets.MOST:
		Pets.give(GameState.settlement, "dog", "coat")
	pet.heed()
	assert_almost_eq(float(pet.most()), most * 1.24, 1.0)
	assert_almost_eq(pet.share(), 0.5, 0.05)


## Said over its head; the one it grows with has a scene to itself.
func test_a_level_it_gains_is_said_once() -> void:
	var pet := _beside("dog")
	var heard: HeardFx = autofree(HeardFx.new())
	_world.fx = heard
	pet._tell_level()
	assert_eq(heard.said.size(), 0)
	Pets.earn(GameState.settlement, HeroState.xp_to_next_for(1))
	pet._tell_level()
	pet._tell_level()
	assert_eq(heard.said, ["Biscuit, level 2"] as Array[String])
	Pets.earn(GameState.settlement, _xp_of(1))
	pet._tell_level()
	assert_eq(heard.said.size(), 1)
