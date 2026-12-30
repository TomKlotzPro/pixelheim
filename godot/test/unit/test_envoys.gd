extends GutTest
## areas: story town rooms travel
## The places that join the crown (Realm, heard by Court): each sends somebody
## once its camp is free, who is away from home that morning; both answers are
## a yes, one paid at once and one owed until the council table keeps it; and
## the crown's standard and what was promised really stand there.

const GameStateScript := preload("res://scripts/state/game_state.gd")
var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.new_game("Tom", "warrior")
	state.settlement.house.merge({"owned": true, "tier": Crowning.CASTLE}, true)
	state.settlement.town_tier = Town.MAX_TIER
	Crowning.crown(state, "king")
	_at(3, 8)


func after_each() -> void:
	state.free()
	GameState.new_game("Robin", "warrior")


func _at(day: int, hour: int) -> void:
	state.world.steps = day * 1440 + hour * 60 - 360
	GameState.world.steps = state.world.steps


func _next() -> String:
	return Court.waiting(state).get("id", "nobody")


func _holds(kind: String, days := 0) -> bool:
	return MainQuest.holds({"kind": kind, "placeId": "saltmere", "days": days}, state.progression, state.settlement)


func test_a_place_asks_once_its_camp_is_free_and_before_the_village() -> void:
	assert_eq(_next(), "taster")
	Realm.free_camp("pirates", state)
	Realm.free_camp("diggers", state)
	assert_eq(_next(), "saltmere")
	var folk := Npcs.on_map("saltmere", 1, [], [])
	var brin := func(who: Dictionary) -> bool: return who["id"] == "saltmere_brin"
	assert_true(folk.any(brin))
	assert_false(Court.placed(folk, "saltmere", state).any(brin), "he is on the carpet")
	_at(3, 13)
	assert_true(Court.placed(folk, "saltmere", state).any(brin), "and home for his dinner")
	_at(4, 8)
	Court.rule(state, "saltmere", "word")
	_at(5, 8)
	assert_eq(_next(), "blackiron", "heard once")
	Realm.join("blackiron", true, state)
	assert_eq(_next(), "taster", "and not at all once it has joined")


func test_done_is_paid_for_at_once() -> void:
	var hearing: Dictionary = Town.court()["hearings"][0]
	state.pack.gold = 1499
	assert_eq(Court.offered(hearing, state).map(func(option: Dictionary) -> String: return option["id"]), ["word"], "not to a purse without it")
	state.pack.gold = 1600
	assert_string_contains(Court.offered(hearing, state)[0]["says"], Text.coins(1500))
	Court.rule(state, "saltmere", "done")
	assert_eq(state.pack.gold, 100)
	assert_true(_holds("joined") and _holds("kept") and not _holds("owed"))
	assert_eq("%s:%s" % [state.last_deed["kind"], state.last_deed["of"]], "joined:saltmere", "what the village speaks of")


func test_a_word_is_owed_until_it_is_kept() -> void:
	state.pack.gold = 1400
	Court.rule(state, "saltmere", "word")
	assert_eq(state.pack.gold, 1400)
	assert_true(_holds("joined") and _holds("owed") and not _holds("kept"))
	_at(5, 8)
	assert_true(_holds("owed", 2), "two days on")
	assert_false(_holds("owed", 3), "but not three")
	assert_eq(Realm.keep("saltmere", state), "", "not for less")
	assert_true(_holds("owed"))
	state.pack.gold = 1500
	assert_ne(Realm.keep("saltmere", state), "")
	assert_eq(state.pack.gold, 0)
	assert_true(_holds("kept") and not _holds("owed"))


func test_the_crowns_colours_and_what_it_promised_stand_in_every_place() -> void:
	GameState.progression.prologue = Prologue.DONE
	for place: Dictionary in Realm.places():
		var id: String = place["id"]
		# Its hub grown all the way (Hubs), which takes its room first.
		if id in Hubs.places():
			Routes.tally(GameState.post, id, "bram", Hubs.marks()[-1])
		var heard: Array = Town.court()["hearings"].filter(func(hearing: Dictionary) -> bool: return hearing["id"] == id)
		assert_eq(heard.size(), 1, id)
		assert_eq([heard[0]["npc"], heard[0]["when"]["campId"]], [place["envoy"], place["camp"]], id)
		assert_eq(heard[0]["options"].map(func(option: Dictionary) -> String: return option["id"]), [Court.DONE, "word"], id)
		assert_between(int(place["promise"]["cost"]), 1500, 3000, id)
		var promised: Dictionary = place["promise"]["piece"]
		assert_eq(_standing(place), [], "%s: nothing before it joins" % id)
		Realm.join(id, false, GameState)
		var flown := _standing(place)
		assert_eq(flown.size(), place["standards"].size(), "%s: every standard has its room, %s" % [id, flown])
		assert_false(flown.any(func(piece: Dictionary) -> bool: return piece["art"] == promised["art"]), "%s: nor the crown's word yet" % id)
		GameState.settlement.realm["joined"][id]["kept"] = true
		assert_true(_standing(place).any(func(piece: Dictionary) -> bool: return piece["art"] == promised["art"]), "%s: the %s has its room" % [id, promised["art"]])


## The crown's own pieces standing on `place`'s map, as a visit plans it.
func _standing(place: Dictionary) -> Array:
	var map := MapData.load_by_id(place["mapId"])
	var actors := Node2D.new()
	add_child_autofree(actors)
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	var arts: Array = [place["promise"]["piece"]["art"], "standard_crown"]
	return view.hamlet.get("pieces", []).filter(func(piece: Dictionary) -> bool: return piece.get("art", "") in arts)
