extends GutTest
## Small builds between the ages (PIX-642): each age the town stands at
## offers three small wishes from the townsfolk on the projects board, each
## somebody's, who is in town by then and has a line for it, funded with a
## little gold and built overnight; its piece is laid by design (Yards), and
## the morning it stands is the village's news. test_yards and test_square
## lay every wish with the town's yards at each age.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const TownYards := preload("res://test/unit/test_yards.gd")


func _wishes() -> Array:
	return Town.works().filter(func(entry: Dictionary) -> bool: return entry.has("wish"))


func test_three_wishes_an_age_each_somebodys() -> void:
	var owners := {}
	for age in range(1, Town.MAX_TIER):
		var of_age := _wishes().filter(func(entry: Dictionary) -> bool: return int(entry["wish"]) == age)
		assert_eq(of_age.size(), 3, "three wishes in the %s" % Town.tier(age)["name"])
		var cheapest: int = Town.age(age + 1)["projects"].map(func(project: Dictionary) -> int: return int(project["cost"]["gold"])).min()
		for entry: Dictionary in of_age:
			var said := "%s (%s)" % [entry["id"], Town.tier(age)["name"]]
			assert_false(owners.has(entry["owner"]), "%s: one wish each" % said)
			owners[entry["owner"]] = true
			var owner: Array = Npcs.townsfolk().filter(func(npc: Dictionary) -> bool: return npc["id"] == entry["owner"])
			assert_eq(owner.size(), 1, "%s: somebody's" % said)
			assert_true(String(owner[0]["mapId"]).begins_with("town"), "%s: somebody in town" % said)
			assert_lte(int(owner[0].get("minTownTier", 0)), age, "%s: whose owner is in town by then" % said)
			assert_true(owner[0].get("deedLines", {}).has("wish:" + String(entry["id"])), "%s: its owner's line" % said)
			assert_eq(entry["cost"]["items"], {}, "%s: gold alone" % said)
			assert_lt(int(entry["cost"]["gold"]), cheapest, "%s: a little gold, less than the age's projects ask" % said)
			assert_ne(String(entry.get("said", "")), "", "%s: named mid-sentence for the gossip" % said)
			assert_true(Yards.WISHES.any(func(piece: Dictionary) -> bool: return piece["wish"] == entry["id"]), "%s: a piece laid for it" % said)
	for piece: Dictionary in Yards.WISHES:
		assert_true(Town.work(piece["wish"]).has("wish"), "%s: a wish's piece" % piece["wish"])
	assert_eq(_wishes().size(), 9, "the City waits on nothing: no wishes of its own")


func test_offered_once_the_town_stands_at_its_age() -> void:
	var state: GameStateScript = autofree(GameStateScript.new())
	var offered := func() -> int:
		return _wishes().filter(func(entry: Dictionary) -> bool: return Town.work_offered(entry["id"], state.progression, state.settlement)).size()
	for age in Town.MAX_TIER + 1:
		state.settlement.town_tier = age
		assert_eq(offered.call(), mini(age, 3) * 3, "age %d" % age)
	state.settlement.town_tier = 1
	assert_eq(Town.work_blocker("wish_pip_swing", state.progression, state.settlement, 999, {}), "Finish the Village first.", "a later age's waits")


func test_funded_it_stands_the_next_morning() -> void:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.settlement.town_tier = 1
	state.pack.gold = 100
	var today := Gathering.day_of(state.world.steps)
	assert_eq(state.holdings.fund_work("wish_bram_fence"), String(Town.work("wish_bram_fence")["built"]), "funded at the board")
	assert_eq(state.pack.gold, 70, "for its gold")
	assert_eq(state.settlement.wishes, {"wish_bram_fence": today}, "kept by the day it was funded")
	assert_false("wish_bram_fence" in state.settlement.projects, "no project of an age")
	assert_eq(Town.wishes_standing(state.settlement, today), [] as Array[String], "not up tonight")
	assert_eq(Town.wishes_standing(state.settlement, today + 1), ["wish_bram_fence"] as Array[String], "up the next morning")
	assert_eq(Town.work_blocker("wish_bram_fence", state.progression, state.settlement, 100, {}), "Already built.")
	assert_eq(state.holdings.fund_work("wish_bram_fence"), "", "funded once")
	assert_eq(Town.wish_news("wish_bram_fence"), {"kind": "wish", "of": "wish_bram_fence", "wish": "Bram's fence"}, "the village's news")


## Each wish's piece lies by its owner's haunt and never takes a yard's
## place: laid with every yard of its age and the ages after (test_yards
## holds them clear of everyone's way), and the cat's box takes its
## window's flowered one away.
func test_each_piece_stands_at_every_age_from_its_own() -> void:
	for age in range(1, Town.MAX_TIER + 1):
		var town := TownYards._town(age)
		var laid := {}
		for piece: Dictionary in town["planned"]["pieces"]:
			if piece.has("wish"):
				laid[piece["wish"]] = true
		assert_eq(laid.keys().size(), TownYards.wishes_through(age).size(), "age %d: every wish of its ages laid" % age)
		var cat: Array = town["planned"]["pieces"].filter(func(piece: Dictionary) -> bool: return piece["cell"] == Vector2i(59, 10) and piece["kind"] == "wall")
		assert_eq(cat.map(func(piece: Dictionary) -> String: return piece.get("art", "")), ["window_box_cat"], "age %d: one box under the cat's window" % age)
