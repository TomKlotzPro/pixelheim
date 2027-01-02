extends GutTest
## The last of a band may put its hands up (Mercy): who it turns out to be, when a band
## gives up, what a blow and a wait do to it then, and how each is met again.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const EnemyScript := preload("res://scripts/enemy.gd")

var state: GameStateScript


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.world.steps = 0


func _on_day(day: int) -> void:
	while Gathering.day_of(state.world.steps) < day:
		state.world.steps += 50


func test_each_is_somebody_and_every_word_has_its_place() -> void:
	var looks: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world/foes/foes.json"))
	var people := Npcs.townsfolk().map(func(npc: Dictionary) -> String: return npc["id"])
	assert_eq(Mercy.folk().size(), 9)
	for each: Dictionary in Mercy.folk():
		for words: String in ["plea", "go", "robbed", "back", "off"]:
			assert_ne(String(each[words]), "", "%s has their %s" % [each["id"], words])
		for kind: String in each["kinds"]:
			assert_true(looks[kind]["columns"].has("yields"), "a %s can put its hands up" % kind)
		assert_has(people, "mercy_" + String(each["id"]))
		assert_eq(Mercy.person(each["id"])["sprite"], each["kinds"][0], "met again in the clothes they were met in")
		for way: String in [Mercy.GO, Mercy.ROBBED]:
			assert_eq(Pebbles.deed(Mercy.pebble(each["id"], way))["who"], "mercy_" + String(each["id"]))
		if each.has("leaves") and each["leaves"].has("item"):
			assert_false(Catalog.item(each["leaves"]["item"]).is_empty(), "%s leaves a thing that exists" % each["id"])


func test_each_gives_up_once() -> void:
	assert_eq(Mercy.next("orc", state)["id"], "dob")
	assert_eq(Mercy.next("slime", state), {}, "a slime says nothing")
	Pebbles.did("mercy:dob:go", state)
	assert_eq([Mercy.done("dob", state), Mercy.next("orc", state)["id"]], [Mercy.GO, "bo"])
	state.mark_seen("mercy:bo:felled")
	assert_eq([Mercy.done("bo", state), Mercy.next("orc", state)], [Mercy.FELLED, {}], "nobody left of that kind")


func test_the_first_band_gives_up_for_sure_and_never_two_in_a_day() -> void:
	assert_true(Mercy.may("ash_1", state), "the first to be beaten")
	state.sky_told["mercy"] = Gathering.day_of(state.world.steps)
	assert_false(Mercy.may("ash_2", state), "one today already")
	state.mark_seen("mercy:bo:felled")
	var gave := 0
	for day in range(2, 42):
		_on_day(day)
		gave += int(Mercy.may("ash_2", state))
	assert_between(gave, 12, 28, "then about one in two")


func test_those_let_go_are_met_from_the_next_day() -> void:
	Pebbles.did("mercy:crumb:go", state)
	Mercy.note(state)
	assert_false(state.has_seen("mercy:crumb:about"), "not the same day")
	_on_day(2)
	Mercy.note(state)
	assert_true(state.has_seen("mercy:crumb:about"))


func test_those_robbed_come_back_once_and_are_met_after() -> void:
	Pebbles.did("mercy:crumb:robbed", state)
	assert_eq(Mercy.comes_back(state), {}, "not the same day")
	_on_day(2)
	assert_eq(Mercy.comes_back(state)["id"], "crumb")
	Mercy.note(state)
	assert_false(state.has_seen("mercy:crumb:about"), "nobody waits by a road for who robbed them")
	state.mark_seen("mercy:crumb:back")
	Mercy.note(state)
	assert_eq(Mercy.comes_back(state), {}, "once")
	assert_true(state.has_seen("mercy:crumb:about"))


func test_a_present_waits_on_the_step_of_a_house_of_ones_own() -> void:
	Pebbles.did("mercy:mog:go", state)
	_on_day(2)
	assert_eq(Mercy.left_on_step(state), {}, "no step of their own")
	state.settlement.house["owned"] = true
	assert_eq(Mercy.left_on_step(state)["id"], "mog")
	var had := Catalog.held(state.pack.items, "gem")
	Mercy.take_in("mog", state)
	assert_eq([Catalog.held(state.pack.items, "gem"), Mercy.left_on_step(state)], [had + 1, {}], "taken in, once")
	Mercy.note(state)
	assert_false(state.has_seen("mercy:mog:about"), "who leaves things isn't met")


# --- The foe itself -------------------------------------------------------------------

## The game's own ledger, as it was before these.
var _seen: Array


func before_all() -> void:
	_seen = GameState.progression.story_seen.duplicate()


func after_all() -> void:
	GameState.progression.story_seen.assign(_seen)
	GameState.sky_told.erase("mercy")


func _foe(alive: int) -> Node:
	var foe: Node = EnemyScript.new()
	foe.fighter = Bestiary.spawn("orc")
	foe.spawn_id = "ash_1"
	foe.world = add_child_autofree(StubWorld.new())
	foe.world.foes.pack_alive["ash_1"] = alive
	foe.world.add_child(foe)
	foe.set_physics_process(false)
	foe.enter(EnemyState.CHASE)
	return foe


func test_only_the_last_struck_low_gives_up() -> void:
	GameState.sky_told.erase("mercy")
	var foe := _foe(2)
	foe.fighter["hp"] = 1
	assert_false(foe.wounds._had_enough(), "not while another stands")
	foe.world.foes.pack_alive["ash_1"] = 1
	assert_true(foe.wounds._had_enough())
	foe.fighter["hp"] = foe.fighter["maxHp"]
	assert_false(foe.wounds._had_enough(), "not whole")
	foe.fighter["hp"] = 1
	foe.woken = true
	assert_false(foe.wounds._had_enough(), "not one held to its fight")
	foe.woken = false
	foe.fighter["elite"] = true
	assert_false(foe.wounds._had_enough(), "nor a leader")


func test_with_its_hands_up_only_the_heros_next_blow_ends_it() -> void:
	var foe := _foe(1)
	foe.world.player.position = Vector2(-12, 0)
	foe.ailments.effects.append({"kind": "poison", "turnsLeft": 3, "power": 1})
	foe.hunting = true
	foe.fighter["hp"] = 5
	assert_true(foe.enter(EnemyState.YIELD))
	assert_eq([foe.hunting, foe.ailments.effects.is_empty(), foe.mode], [false, true, "yield"], "nobody hunts, nothing ails it")
	var back := Vector2.ZERO
	while foe.wounds.knock_left > 0.0:
		back += foe.wounds.shove(1.0 / 60.0) / 60.0
	assert_almost_eq(back.x, EnemyWounds.GIVES_UP_AT - 12.0, 3.0, "a step back from the hero, to where what it drops lies on neither")
	foe.take_hit(3, Vector2.ZERO)
	foe.wounds.chip(99, Color.WHITE)
	foe.wounds.seared(99, null, false)
	assert_eq([int(foe.fighter["hp"]), foe.dying], [5, false], "the swing on its way is let by, and nobody else's blow counts")


class StubFoes extends RefCounted:
	var pack_alive := {}


class StubWorld extends Node2D:
	var foes := StubFoes.new()
	var player := Node2D.new()

	func _init() -> void:
		add_child(player)
