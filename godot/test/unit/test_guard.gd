extends GutTest
## areas: town story rooms
## The crown's guard (Guard): the captain first, each paid once and at their
## post from then on, and a report each morning that is handed over once.

const GameStateScript := preload("res://scripts/state/game_state.gd")
var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.new_game("Tom", "warrior")
	state.mark_seen(Crowning.CROWNED)
	state.settlement.town_tier = Town.MAX_TIER
	state.pack.gold = 5000
	_at(3, 14)


func after_each() -> void:
	state.free()


func _at(day: int, hour: int) -> void:
	state.world.steps = day * 1440 + hour * 60 - 360


func test_the_captain_first_and_each_paid_once() -> void:
	assert_eq(Guard.sign_on("nan", state), "", "nobody gives her orders yet")
	assert_ne(Guard.sign_on(Guard.CAPTAIN, state), "")
	assert_ne(Guard.sign_on("nan", state), "")
	assert_eq(Guard.sign_on("nan", state), "", "serving already")
	assert_eq(state.pack.gold, 5000 - int(Guard.one(Guard.CAPTAIN)["cost"]) - int(Guard.one("nan")["cost"]))
	state.pack.gold = 0
	assert_eq(Guard.sign_on("john", state), "", "nobody works for nothing")


func test_a_report_a_morning_handed_over_once() -> void:
	Guard.sign_on(Guard.CAPTAIN, state)
	assert_eq(Guard.report(state), {}, "the first round is tonight's")
	_at(4, 5)
	assert_eq(Guard.report(state), {}, "still dark")
	_at(4, 8)
	Guard.sign_on("nan", state)
	var gold := state.pack.gold
	assert_eq(int(Guard.report(state)["gold"]), 2 * int(Town.guard()["each"]))
	Guard.take(state)
	assert_eq(state.pack.gold, gold + 2 * int(Town.guard()["each"]))
	var after := GameStateScript.new()
	after.apply(SaveCodec.normalize(state.to_dict()))
	assert_eq(Guard.report(after), {}, "told once, a game loaded again or not")
	after.world.steps += 1440
	assert_false(Guard.report(after).is_empty(), "and again the next morning")
	after.free()


## Tom: "more soldiers for my garrison".
func test_the_squads_come_once_there_is_a_yard_to_drill_them_in() -> void:
	state.pack.gold = 50000
	Guard.sign_on(Guard.CAPTAIN, state)
	assert_eq(Guard.sign_on("spears", state), "", "no yard yet")
	assert_false(CrownDay._to_sign(state).get("id", "") in ["spears", "bows", "shields"], "and the Next line names none of them")
	state.settlement.projects.append(Royal.YARD)
	assert_ne(Guard.sign_on("spears", state), "")
	assert_eq(Guard.squads(state.progression.story_seen), ["squad_ida", "squad_cob", "squad_wat"])
	Guard.sign_on("bows", state)
	Guard.sign_on("shields", state)
	var all := Guard.squads(state.progression.story_seen)
	assert_eq(all.size(), RealmBattle.SECOND_RANK.size(), "each has a place in the second rank")
	for id in all:
		assert_has(Soldier.SQUADS, id)


func test_everybody_hired_is_somebody_at_a_post() -> void:
	var map := MapData.load_tiered("town", Town.projects_through(Town.MAX_TIER), Crowning.CASTLE)
	for hire: Dictionary in Town.guard()["hires"]:
		for id: String in hire["who"]:
			var npc := Npcs.by_id(id, [])
			assert_false(npc.is_empty(), id)
			if npc.has("hired"):
				npc = npc.merged(npc["hired"]["as"], true)
			else:
				assert_eq(npc["when"], {"kind": "seen", "sceneId": Guard.key(hire["id"])}, id)
			assert_eq(npc["mapId"], "town", id)
			assert_not_null(Faces.of(npc["sprite"]), "%s has a face" % id)
			assert_true(map.is_walkable(Vector2i(int(npc["x"]), int(npc["y"]))), "%s's post" % id)


func test_no_report_from_a_captain_out_with_the_company() -> void:
	Guard.sign_on(Guard.CAPTAIN, state)
	Guard.sign_on("nan", state)
	_at(4, 8)
	state.settlement.realm["out"] = {"camp": "bones", "since": 0}
	assert_false(Guard.report(state).is_empty(), "somebody else leads it")
	state.settlement.realm["out"]["camp"] = "orcs"
	assert_eq(Guard.report(state), {}, "nobody at the captain's post")
	Realm.recall(state)
	assert_false(Guard.report(state).is_empty(), "home again")


## The night's round has a way from each corner to the next, over the bridge and
## round what stands before the castle.
func test_the_round_can_be_walked() -> void:
	var map := MapData.load_tiered("town", Town.projects_through(Town.MAX_TIER), Crowning.CASTLE)
	for one in Esplanade.laid(true):
		for cell in Esplanade.blocks(one):
			map.covered[cell] = true
	var ground := Packs.route_grid(map, Rect2i(Vector2i.ZERO, map.size))
	var corners: Array[Vector2i] = preload("res://scripts/features/guard/feature.gd").ROUND
	for i in corners.size():
		assert_gt(Packs.route(ground, corners[i], corners[(i + 1) % corners.size()]).size(), 1, str(corners[i]))
