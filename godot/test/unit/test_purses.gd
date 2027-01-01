extends GutTest
## A purse by the road with a name on it (Purses): where the six lie, when, and what
## keeping one or handing it back does.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const Farmlands := preload("res://test/unit/test_farmland.gd")

var state: GameStateScript


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.progression.pebbles.clear()


func test_six_each_with_an_owner_who_lives_there() -> void:
	var places := {}
	for purse: Dictionary in Purses.data()["purses"]:
		var owner_of := Npcs.by_id(purse["of"], [])
		assert_eq(owner_of["mapId"], purse["mapId"], "%s is lost where its owner lives" % purse["id"])
		places[purse["mapId"]] = true
		assert_gt(int(purse["gold"]), 0)
		for line: String in purse["back"] + [purse["tag"]]:
			assert_lte(line.length(), 180, "short: %s" % line)
		for way: String in [Purses.KEPT, Purses.BACK]:
			assert_eq(Pebbles.deed(Purses.key(purse["id"], way))["who"], purse["of"])
		assert_eq(int(Pebbles.deed(Purses.key(purse["id"], Purses.KEPT))["right"]["gold"]), int(purse["gold"]), "what was in it puts it right")
	assert_eq(places.size(), 6, "one in each region")


func test_each_lies_by_a_road_on_clear_ground() -> void:
	for purse: Dictionary in Purses.data()["purses"]:
		var map := MapData.load_by_id(purse["mapId"])
		MapView.new(map, null).plan(map.spawn)
		var cell := PurseByRoad.cell_of(purse)
		var where := "%s's, at %s" % [purse["id"], cell]
		assert_true(map.is_walkable(cell), where + " on open ground")
		assert_does_not_have(Hamlet.WAYS, map.tile_at(cell), where + " off the road itself")
		assert_true(Npcs.SIDES.any(func(side: Vector2i) -> bool: return map.tile_at(cell + side) == "path"), where + " beside one")
		assert_false(Hamlet.kept_on(map, {}).has(cell), where + " clear of the packs, the chests and the ways in")
		assert_false(Farmlands._spots(map).has(cell), where + " off the story's spots")


func test_now_and_then_till_it_is_found() -> void:
	var found := 0
	for day in 60:
		state.world.steps = day * DayNight.DAY_CYCLE_STEPS
		found += int(not Purses.lies("saltmere", state).is_empty())
	assert_between(found, 10, 30, "about one day in three")
	assert_eq(Purses.lies("town", state), {}, "never in the village")
	assert_eq(Purses.lies("saltmere", state, "ola")["id"], "ola", "the harness's own, any day")
	Purses.keep("ola", state)
	assert_eq(Purses.lies("saltmere", state, "ola"), {}, "found once")


func test_kept_is_gold_and_handed_back_is_thanks() -> void:
	var gold: int = state.pack.gold
	Purses.keep("ola", state)
	assert_eq([state.pack.gold - gold, Purses.done("ola", state), Pebbles.colour("purse:ola:kept", state)], [60, Purses.KEPT, "black"])
	assert_eq(Purses.needs(state), [] as Array[Dictionary], "nothing to hand back")
	state.mark_seen(Purses.key("pike", Purses.CARRIED))
	assert_eq(Purses.needs(state).map(func(need: Dictionary) -> String: return need["who"]), ["mire_pike"], "the journal says whose")
	gold = state.pack.gold
	Purses.give_back("pike", state)
	assert_eq([state.pack.gold, Purses.done("pike", state), Pebbles.colour("purse:pike:back", state)], [gold, Purses.BACK, "white"])
	assert_eq(int(state.settlement.thanks["purse"]), 1)
	assert_eq(Thanks.last(state)[0]["who"], "mire_pike")
