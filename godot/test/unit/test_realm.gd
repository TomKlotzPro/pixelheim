extends GutTest
## areas: story travel field
## The crown's realm (Realm): every camp a real pack's, led by one of the
## guard; the company out one camp at a time, a small one free the next
## morning, a great one waiting for the hero; and all of it in the save.

const GameStateScript := preload("res://scripts/state/game_state.gd")
var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.new_game("Tom", "warrior")
	state.mark_seen(Crowning.CROWNED)
	state.pack.gold = 9000
	_at(3, 14)


func after_each() -> void:
	state.free()


func _at(day: int, hour: int) -> void:
	state.world.steps = day * 1440 + hour * 60 - 360


func test_every_camp_is_a_packs_and_every_place_has_one() -> void:
	for entry: Dictionary in Realm.camps():
		var spawn: Array = Bestiary.all_spawns().filter(func(row: Dictionary) -> bool: return row["id"] == entry["spawn"])
		assert_eq(spawn.size(), 1, entry["id"])
		assert_eq([spawn[0]["mapId"], spawn[0]["species"]], [entry["mapId"], entry["foe"]], entry["id"])
		assert_false(Guard.one(entry["lead"]).is_empty(), entry["id"])
	for entry: Dictionary in Realm.places():
		assert_eq(Realm.camp(entry["camp"])["mapId"], entry["mapId"], entry["id"])
		assert_false(Npcs.by_id(entry["envoy"], []).is_empty(), entry["id"])


func test_a_small_camp_is_free_by_the_morning() -> void:
	assert_eq(Realm.send("bones", state), "", "nobody to lead them")
	state.mark_seen(Guard.key("nan"))
	assert_ne(Realm.send("bones", state), "")
	assert_eq(state.pack.gold, 9000 - int(Realm.camp("bones")["cost"]))
	state.mark_seen(Guard.key("captain"))
	assert_eq(Realm.send("orcs", state), "", "one camp at a time")
	_at(4, 5)
	assert_eq(Realm.back(state), {}, "still dark")
	_at(4, 8)
	assert_eq(Realm.waiting(state), {}, "nobody waits for a hero there")
	assert_eq(Realm.back(state).get("id", ""), "bones")
	Realm.free_camp("bones", state)
	assert_true(Realm.is_free("bones", state.settlement))
	assert_eq(Realm.back(state), {}, "told once")
	assert_ne(Realm.send("orcs", state), "", "and off again")


func test_a_great_camp_waits_for_the_hero() -> void:
	state.mark_seen(Guard.key("captain"))
	Realm.send("orcs", state)
	assert_eq(Realm.waiting(state), {}, "on the road")
	_at(5, 8)
	assert_eq(Realm.waiting(state).get("id", ""), "orcs")
	assert_eq(Realm.back(state), {}, "never by itself")
	var purse := state.pack.gold
	Realm.recall(state)
	assert_eq(Realm.out(state.settlement), {}, "home again")
	assert_eq(state.pack.gold, purse, "their pay is spent")
	assert_false(Realm.is_free("orcs", state.settlement))


func test_the_realm_is_in_the_save_and_an_old_save_has_none() -> void:
	var old := state.to_dict()
	assert_false(old.has("realm"))
	state.settlement.realm["out"] = {"camp": "orcs", "since": 90}
	Realm.free_camp("goblins", state)
	Realm.join("saltmere", false, state)
	var after := GameStateScript.new()
	after.apply(SaveCodec.normalize(SaveCodec.reread(state.to_dict())))
	assert_eq(Realm.out(after.settlement)["camp"], "orcs")
	assert_true(MainQuest.holds({"kind": "freed", "campId": "goblins"}, after.progression, after.settlement))
	assert_true(MainQuest.holds({"kind": "joined", "placeId": "saltmere"}, after.progression, after.settlement))
	after.free()


func test_a_promise_is_paid_once_with_the_last_coin() -> void:
	Realm.join("saltmere", false, state)
	var cost := int(Realm.place("saltmere")["promise"]["cost"])
	state.pack.gold = cost - 1
	assert_eq(Realm.keep("saltmere", state), "", "one coin short")
	assert_true(Realm.owed("saltmere", state.settlement))
	state.pack.gold = cost
	assert_ne(Realm.keep("saltmere", state), "")
	state.pack.gold = cost
	assert_eq(Realm.keep("saltmere", state), "", "kept already")
	assert_eq(state.pack.gold, cost)
