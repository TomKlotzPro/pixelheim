extends GutTest
## areas: town story rooms
## The ruler's afternoons (Afternoons): each answer given at court has its own,
## this morning's first, between two and seven, and the day it is missed it
## says so.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const Feature_ := preload("res://scripts/features/afternoon/feature.gd")
var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.new_game("Tom", "warrior")
	state.settlement.house.merge({"owned": true, "tier": Crowning.CASTLE}, true)
	state.settlement.town_tier = Town.MAX_TIER
	state.progression.prologue = Prologue.DONE
	state.mark_seen(Crowning.CROWNED)
	_at(3, 8)


func after_each() -> void:
	state.free()


func _at(day: int, hour: int) -> void:
	state.world.steps = day * DayNight.DAY_CYCLE_STEPS + (hour - 6) * DayNight.DAY_CYCLE_STEPS / 24.0


func test_every_answer_has_its_afternoon() -> void:
	for ruling: String in Court.answers():
		var row := Afternoons.about(ruling)
		assert_false(row.is_empty(), ruling)
		if row.is_empty():
			continue
		assert_true(row["do"] == "word" or Feature_.PLAYS.has(row["do"]), ruling)
		assert_eq(row["ends"].size(), 2 if row["do"] == "word" else 3, ruling)
		assert_eq(Afternoons.gathered(ruling, state).size(), row["folk"].size(), "all of them are somebody: %s" % ruling)
		for who: Dictionary in Afternoons.gathered(ruling, state):
			assert_ne(String(who.get("name", "")), "", ruling)
		for cheer: Dictionary in row.get("cheers", []):
			assert_true(row["folk"].any(func(at: Dictionary) -> bool: return at["who"] == cheer.keys()[0]), "%s is there to say it: %s" % [cheer, ruling])
	assert_eq(Afternoons.data()["afternoons"].size(), Court.answers().size(), "and no other")


func test_they_stand_on_open_ground() -> void:
	var map := MapData.load_tiered("town", Town.projects_through(Town.MAX_TIER), Crowning.CASTLE)
	for ruling: String in Court.answers():
		var cells := {}
		for who: Dictionary in Afternoons.about(ruling)["folk"]:
			var cell := Vector2i(int(who["x"]), int(who["y"]))
			assert_true(map.is_walkable(cell), "%s: %s" % [ruling, cell])
			assert_false(cells.has(cell), "%s: two on %s" % [ruling, cell])
			cells[cell] = true


func test_this_mornings_answer_is_todays() -> void:
	Court.rule(state, "goose", "ban")
	_at(4, 8)
	Court.rule(state, "tax", "cheese")
	assert_eq(Afternoons.on(state), "", "not in the morning")
	_at(4, 15)
	assert_eq(Afternoons.waits(state), "court:tax:cheese")
	assert_eq(CrownDay.waiting(state).filter(func(one: Dictionary) -> bool: return one["row"] == "afternoon").size(), 1, "told in the journal")
	Afternoons.begin(state)
	Afternoons.end(state, "court:tax:cheese", Afternoons.SUPERB)
	assert_eq(Afternoons.waits(state), "", "one a day")
	assert_true(Afternoons.done(state))
	_at(4, 20)
	assert_eq(Afternoons.missed(state), "", "somebody came")
	_at(5, 15)
	assert_eq(Afternoons.waits(state), "court:goose:ban", "then what was answered before")
	Afternoons.begin(state)
	_at(5, 20)
	assert_eq(Afternoons.missed(state), Afternoons.about("court:goose:ban")["missed"])
	assert_eq(Afternoons.missed(state), "", "said once")
	assert_false(state.has_seen(Afternoons.key("court:goose:ban")), "and it leaves nothing")
	_at(6, 15)
	assert_eq(Afternoons.waits(state), "court:tax:cheese", "the longest ago comes round")


func test_it_is_kept_in_the_save() -> void:
	Court.rule(state, "goose", "ban")
	_at(3, 15)
	Afternoons.begin(state)
	Afternoons.end(state, "court:goose:ban", Afternoons.SUPERB)
	var after := GameStateScript.new()
	after.apply(SaveCodec.normalize(state.to_dict()))
	assert_true(Afternoons.done(after))
	Afternoons.end(after, "court:goose:ban", Afternoons.POOR)
	assert_eq(int(Afternoons.held(after)["court:goose:ban"]["grade"]), Afternoons.SUPERB, "the best of them")
	assert_eq(Npcs.reaction(Npcs.by_id("kid_pip", []), after.last_deed), Afternoons.about("court:goose:ban")["talk"]["kid_pip"])
	after.free()


func test_who_is_there_is_nowhere_else() -> void:
	Court.rule(state, "goose", "ban")
	_at(3, 15)
	var folk := Npcs.on_map("town", Town.MAX_TIER, [], Town.projects_through(Town.MAX_TIER))
	var there := Afternoons.placed(folk, "town", state)
	assert_eq(there.filter(func(who: Dictionary) -> bool: return who["id"] == "kid_pip").size(), 1)
	_at(3, 20)
	assert_eq(Afternoons.placed(folk, "town", state), folk)


func test_nobody_is_wanted_in_two_places() -> void:
	Court.rule(state, "goose", "ban")
	Court.rule(state, "tax", "cheese")
	_at(4, 15)
	assert_eq(Afternoons.on(state), "court:goose:ban")
	# The Night Guard has begun: Pip is on its stones.
	state.settlement.tales["den"] = {"beat": "stones", "day": 4, "begun": 4}
	assert_eq(Afternoons.on(state), "court:tax:cheese", "the other meanwhile")
	state.settlement.tales["den"] = {"beat": "", "day": 4, "begun": 4}
	assert_eq(Afternoons.on(state), "court:goose:ban", "and his again once it is told")


func test_nothing_without_a_crown() -> void:
	Court.rule(state, "goose", "ban")
	state.progression.story_seen.erase(Crowning.CROWNED)
	_at(3, 15)
	assert_eq(Afternoons.on(state), "")
