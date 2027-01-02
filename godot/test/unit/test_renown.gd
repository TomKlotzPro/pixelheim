extends GutTest
## What the hero's name does on the roads (Renown): foes that can talk and are well under
## somebody feared run at the sight of them, one in two; and whoever a loved hero freed or
## carried for may throw a stone at their foe.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const FEARED := ["fenwick_locket:turn_in", "rook_captain:split", "court:wishes:lend", "court:goose:ban", "court:tax:cheese"]
const LOVED := ["fenwick_locket:spare", "rook_captain:return", "brann_goblin:hire", "court:mother:tea", "court:tax:none"]


func _state(deeds: Array) -> GameStateScript:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	for id: String in deeds:
		Pebbles.did(id, state)
	return state


func test_a_feared_name_frightens_those_who_can_talk_one_in_two() -> void:
	var state := _state(FEARED)
	assert_eq(Pebbles.side(state), -2)
	var goblin := Bestiary.spawn("goblin")
	var levels := int(Renown.data()["fear"]["levels"])
	assert_lt(levels, int(Packs.rules()["fleeLevels"]), "sooner than from anybody else")
	state.hero.level = Bestiary.level_of(goblin) + levels
	assert_true(Renown.cows(goblin, 0.0, state))
	assert_false(Renown.cows(goblin, float(Renown.data()["fear"]["odds"]), state), "and the other one stays")
	assert_false(Renown.cows(Bestiary.spawn("goblin", true), 0.0, state), "nor an elite, which counts higher")
	state.hero.level += 30
	assert_false(Renown.cows(Bestiary.spawn("wolf"), 0.0, state), "a wolf has heard nothing")
	state.hero.level = Bestiary.level_of(goblin) + levels - 1
	assert_false(Renown.cows(goblin, 0.0, state), "a match stays too")
	var loved := _state(LOVED)
	loved.hero.level = 40
	assert_false(Renown.cows(goblin, 0.0, loved))


func test_those_who_throw_a_stone_owe_the_hero_something() -> void:
	var state := _state(LOVED)
	assert_eq(Pebbles.side(state), 2)
	assert_eq(Renown.friends("overworld", state), [], "nobody freed yet, nobody carried for")
	state.settlement.settlers.append("settler_tomas")
	state.post.loads["stands"] = {"clock": {"day": 0, "hurt": 0, "at": {"mapId": "", "x": 0, "y": 0}}}
	Pebbles.did("mercy:mog:go", state)
	var who := func(map_id: String) -> Array: return Renown.friends(map_id, state).map(func(row: Dictionary) -> String: return row["who"])
	assert_eq(who.call("overworld"), ["settler_tomas", "saltmere_ola", "mercy_mog"])
	assert_eq(who.call("saltmere"), ["settler_tomas", "mercy_mog"], "nobody in two places")
	for id: String in FEARED:
		Pebbles.did(id, state)
	assert_eq(Renown.friends("overworld", state), [], "nor for a hero they've stopped loving")


func test_each_has_a_face_and_a_word_that_is_read_as_it_rises() -> void:
	for row: Dictionary in Renown.data()["stone"]["throws"]:
		assert_true(Figures.drawn(Npcs.by_id(row["who"], [row["who"]]).get("sprite", "")), "%s is drawn" % row["who"])
		assert_true(not row.has("load") or Loads.row(row["load"]).get("to", "") == row["who"], "%s: theirs" % row["who"])
		assert_true(not row["who"].begins_with("mercy_") or not Mercy.one(row["who"].trim_prefix("mercy_")).is_empty(), row["who"])
		assert_lte(String(row["line"]).length(), 40, row["who"])
	for said: String in Renown.data()["fear"]["cries"] + Renown.data()["stone"]["ows"]:
		assert_lte(said.length(), 40, said)
	var days := range(300).filter(Renown.stone_day).size()
	assert_between(days, 60, 140, "about one day in three")
