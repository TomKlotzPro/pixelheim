extends GutTest
## areas: town rooms story
## Auberon's play (PlayNight): which evenings it is given, who sits and who plays,
## none of them in two places; and every one of the 27 casts has all its beats.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## What PlayScene knows how to do, for each it may be asked of.
const DOES := {
	"house": ["still", "left", "laughs", "claps", "ovation", "buns"], "curtain": ["opens", "closes"], "moon": ["down", "up"], "fire": ["on", "off", "flares"],
	"sea": ["on", "off"], "mountain": ["on", "off", "falls"], "sign": ["passes"], "goose": ["enters", "honks", "bows", "leaves", "peeps"], "all": ["line", "bow", "left"],
	"goblins": ["run", "stop", "queue", "exit", "falls", "rises", "hop", "face"],
}
const ACTS := ["enter", "stand", "go", "exit", "face", "give", "hop", "sway", "rolls", "falls", "rises", "stars", "bow", "bows"]
const CAST := ["courier", "maren", "dragon", "auberon", "tilly", "g1", "g2", "g3"]

var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.new_game("Robin", "warrior", false)
	state.settlement.projects.append_array(Town.projects_through(4))
	state.settlement.town_tier = 4
	_at(3, 20)


func after_each() -> void:
	state.free()


func _at(day: int, hour: int) -> void:
	state.world.steps = day * 1440 + hour * 60 - 360


func _cast(courier: String, maren: String, dragon: String) -> void:
	for answer: Array in [["ask", "yes"], ["courier", courier], ["maren", maren], ["dragon", dragon]]:
		Tales.choose("play", answer[0], answer[1], state)


func test_it_waits_for_its_cast_then_for_its_hour_and_comes_back_one_evening_in_three() -> void:
	assert_false(PlayNight.on(state))
	_cast("pip", "hessa", "bram")
	assert_true(PlayNight.waits(state))
	_at(3, 18)
	assert_false(PlayNight.on(state))
	_at(3, 20)
	assert_eq(PlayNight.played("goose", state), 0, "the tale pays the first")
	assert_true(PlayNight.on(state) and not PlayNight.waits(state))
	assert_eq(Tales.beat("play", state)["id"], "verdict", "he asks for the truth, whenever the hero likes: the play goes on")
	assert_string_contains(PlayNight.bill(state), "GOOSE")
	assert_eq([4, 5, 6, 7].filter(func(day: int) -> bool:
		_at(day, 20)
		return PlayNight.waits(state)), [6])
	_at(6, 20)
	var gold := state.pack.gold
	PlayNight.played("", state)
	assert_eq(state.pack.gold, gold + PlayNight.SHARE)
	assert_true(Tales.at("play", "verdict", state), "still asked")
	assert_false(PlayNight.waits(state), "once an evening")


func test_an_answer_is_whoever_was_asked_and_thinking_it_over_puts_nothing_off() -> void:
	Tales.choose("play", "ask", "yes", state)
	Tales.choose("play", "courier", "odo_no", state)
	assert_true(Tales.at("play", "courier", state))
	assert_eq(["kid_pip", "shopkeeper", "prudence"].map(func(id: String) -> String: return Tales.mark_for(id, state)), ["ready", "ready", "ready"])
	assert_ne(Tales.mark_for("villager_bram", state), "ready", "whoever wasn't asked")
	_cast("odo", "perrine", "sela")
	assert_eq(PlayNight.cast(state), {"courier": "shopkeeper", "maren": "perrine", "dragon": "innkeeper"})


func test_nobody_is_in_two_places() -> void:
	_cast("pip", "mayor", "osmund")
	var sitting := PlayNight.house(state)
	assert_between(sitting.size(), 8, PlayNight.SEATS.size())
	for id: String in ["kid_pip", "mayor", "osmund", "auberon"]:
		assert_does_not_have(sitting, id)
	var street := PlayNight.placed([{"id": "kid_pip"}, {"id": "elder"}, {"id": "town_dog"}], "town", state)
	assert_eq(street, [{"id": "town_dog"}])
	assert_eq(PlayNight.placed([{"id": "elder"}], "saltmere", state), [{"id": "elder"}])


func test_every_cast_has_every_beat_and_the_stage_knows_them_all() -> void:
	var words := PlayNight.words()
	var beats: Array = words["play"].duplicate()
	for part: String in PlayNight.PARTS:
		var asked := Catalog.one(Tales.by_id("play")["beats"], part)
		for id: String in [asked["with"]] + asked["asks"].keys():
			for beat: Dictionary in words["play"]:
				if beat.get("part", "") == part:
					assert_true(words["parts"][part][id].has(beat["act"]), "%s, as %s: %s" % [id, part, beat["act"]])
			beats.append_array(words["parts"][part][id].values().reduce(func(all: Array, own: Array) -> Array: return all + own, []))
	assert_eq(beats.filter(func(beat: Dictionary) -> bool: return beat.has("ask")).map(func(beat: Dictionary) -> String: return beat["ask"]), ["maren", "courier", "auberon"], "in the order PlayScene asks")
	for prompt: Dictionary in words["prompts"].values():
		assert_eq(prompt["lines"].size(), 6)
		for line: Dictionary in prompt["lines"]:
			beats.append_array(line["then"])
	for beat: Dictionary in beats:
		for what: Array in beat.get("do", []):
			assert_has(DOES.get(what[0], ACTS), what[1], str(what))
		if beat.has("say"):
			assert_true(beat["say"][0] in CAST or beat["say"][0] == "house2" or words["house"].has(beat["say"][0]), str(beat["say"]))
			assert_lte(String(beat["say"][1]).length(), 125)


func test_the_bill_says_tonight_until_it_has_been_given() -> void:
	_cast("odo", "perrine", "sela")
	PlayNight.played("thursday", state)
	assert_string_contains(PlayNight.bill(state), "THURSDAY")
	assert_false(PlayNight.bill(state).contains(PlayNight.words()["tonight"]))
	_at(6, 10)
	assert_string_contains(PlayNight.bill(state), PlayNight.words()["tonight"])
