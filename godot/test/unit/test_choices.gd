extends GutTest
## Choices that show (PIX-623): each side story's answer puts
## one thing in the world, worked out from the answer the save keeps: a
## mark on a map that says a new line each week, Odile and Bram on the
## square's bench on market day, Snikt at Blackiron or in a pack with
## Brann's lunch, a red cloak home in Saltmere, and a Post thread only for
## the hero who gave that answer; and each answer's row says what it pays.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## The quests that end in a choice.
const ASKED := ["rook_captain", "fenwick_locket", "odile_letters", "brann_goblin", "bertil_tree", "loras_verse"]

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.settlement.town_tier = 1


func _choose(quest_id: String, option: String) -> void:
	state.progression.quests[quest_id] = {"progress": 0, "done": true, "choice": option}


func _ids(folk: Array) -> Array:
	return folk.map(func(npc: Dictionary) -> String: return npc["id"])


func _folk(map_id: String) -> Array:
	return Npcs.on_map(map_id, 1, [], null, true, false, Npcs.beat_met.bind(state.progression, state.settlement, state.post))


## What each answer shows, by "quest:option": a mark, the bench, a villager
## or a pack's guest. None is left with only its line.
func test_every_answer_puts_something_in_the_world() -> void:
	var shown := {}
	for npc: Dictionary in Npcs.townsfolk():
		if npc.get("when", {}).get("kind", "") == "choice":
			shown["%s:%s" % [npc["when"]["questId"], npc["when"]["option"]]] = true
	for spawn: Dictionary in Bestiary.spawns_on("blackiron"):
		if spawn.has("guest"):
			shown["%s:%s" % [spawn["guest"]["when"]["questId"], spawn["guest"]["when"]["option"]]] = true
			assert_false(Catalog.item(String(spawn["guest"]["carries"])).is_empty(), "the guest carries a thing the game has")
	for quest_id: String in ASKED:
		for option: Dictionary in Quests.by_id(quest_id)["choice"]["options"]:
			var key := "%s:%s" % [quest_id, option["id"]]
			assert_true(option.has("mark") or option.has("bench") or shown.has(key), "%s shows in the world" % key)


func test_a_mark_stands_on_open_ground_and_says_a_line_a_week() -> void:
	for quest_id: String in ASKED:
		for option: Dictionary in Quests.by_id(quest_id)["choice"]["options"]:
			if not option.has("mark"):
				continue
			_choose(quest_id, option["id"])
			var mark: Dictionary = option["mark"]
			var map := MapData.load_by_id(String(mark["mapId"]))
			var cell := Vector2i(int(mark["x"]), int(mark["y"]))
			var where := "%s:%s" % [quest_id, option["id"]]
			assert_true(map.is_walkable(cell) and not map.portals.has(cell), "%s stands on open ground" % where)
			assert_true(map.is_walkable(cell + Vector2i.DOWN), "%s can be faced from the south" % where)
			for spawn: Dictionary in Bestiary.spawns_on(map.id):
				assert_does_not_have(Packs.stands(map, spawn), cell, "%s is clear of the packs" % where)
			for npc: Dictionary in Npcs.on_map(map.id, 4, []):
				assert_ne(Vector2i(int(npc["x"]), int(npc["y"])), cell, "%s is nobody's spot" % where)
			var at := Choices.mark_at(map.id, cell, state.progression)
			assert_eq(String(at.get("option", "")), String(option["id"]), "%s is the mark there" % where)
			var lines: Array = mark["lines"]
			assert_gte(lines.size(), 3, "%s has a few weeks' lines" % where)
			assert_eq(Choices.line(at, 0), String(lines[0]))
			assert_eq(Choices.line(at, Choices.WEEK - 1), String(lines[0]), "the same line all week")
			assert_eq(Choices.line(at, Choices.WEEK), String(lines[1]), "a new one the week after")
			assert_eq(Choices.line(at, Choices.WEEK * lines.size()), String(lines[0]), "and round again")
			state.progression.quests.erase(quest_id)


func test_bertils_oak_stands_before_the_answer_and_is_a_stump_once_felled() -> void:
	var before := Choices.marks_on("deepwood", state.progression)
	assert_eq(before.size(), 1, "the oak with the little door, before the question")
	assert_eq(String(before[0]["look"]), "oak")
	assert_true(Choices.mark_at("deepwood", Vector2i(21, 7), state.progression).is_empty(), "and it says nothing yet")
	_choose("bertil_tree", "fell")
	var after := Choices.marks_on("deepwood", state.progression)
	assert_eq(after.map(func(mark: Dictionary) -> String: return mark["look"]), ["stump"], "felled: its stump alone")
	_choose("bertil_tree", "spare")
	assert_string_contains(Choices.line(Choices.mark_at("deepwood", Vector2i(21, 7), state.progression), 0), "Not today")


func test_odile_and_bram_sit_on_the_bench_on_market_day_once_she_is_told() -> void:
	var town := _folk("town")
	var reach := _folk("overworld")
	assert_eq(Choices.seated(town, "town", state.progression, true), town, "nobody told, nobody seated")
	_choose("odile_letters", "keep")
	assert_eq(Choices.seated(town, "town", state.progression, true), town, "his secret kept: no bench")
	_choose("odile_letters", "tell")
	assert_eq(Choices.seated(town, "town", state.progression, false), town, "no market, no bench")
	var seated := Choices.seated(town, "town", state.progression, true)
	var sat := seated.filter(func(npc: Dictionary) -> bool: return npc.get("seated", false))
	assert_eq(_ids(sat), ["villager_bram", "reach_odile"])
	assert_eq(_ids(seated).count("villager_bram"), 1, "Bram once, on the bench")
	assert_eq([sat[0]["face"], sat[1]["face"]], ["right", "left"], "facing each other")
	assert_eq(int(sat[1]["x"]), int(sat[0]["x"]) + 2, "a cell clear of each other, no bench between (PIX-627)")
	assert_eq(int(sat[1]["y"]), int(sat[0]["y"]))
	var map := MapData.load_by_id("town")
	for npc: Dictionary in sat:
		assert_true(map.is_walkable(Vector2i(int(npc["x"]), int(npc["y"]))), "%s sits on open ground" % npc["id"])
		assert_false(npc["wander"], "and stays sat")
		assert_string_contains(String(npc["lines"][0]), "market" if npc["id"] == "reach_odile" else "Market day")
	assert_does_not_have(_ids(Choices.seated(reach, "overworld", state.progression, true)), "reach_odile", "and she's not by the river that day")
	assert_has(_ids(Choices.seated(reach, "overworld", state.progression, false)), "reach_odile")


## Whatever the hero did on the way to him: the inn rebuilt between, his word on it was
## lost, and he still wrote in secret to one who knew.
func test_bram_knows_whether_odile_was_told() -> void:
	var bram := Npcs.by_id("villager_bram", [])
	var met := Npcs.beat_met.bind(state.progression, state.settlement, state.post)
	var writes := func() -> bool: return String(Npcs.lines_when(bram["linesWhen"], bram["lines"], met)[0]).begins_with("I've taken up writing.")
	assert_false(writes.call(), "no letter found yet")
	for answer: Array in [["tell", "You TOLD her.", false], ["keep", "There was an answer in the oak.", true]]:
		_choose("odile_letters", answer[0])
		assert_string_contains(Npcs.once_line(bram, [], met)["line"], answer[1])
		assert_eq(writes.call(), answer[2], "told, he has nothing left to hide")


func test_snikt_is_hired_or_turns_up_in_a_pack_with_branns_lunch() -> void:
	var pack: Dictionary = Bestiary.spawns_on("blackiron").filter(func(spawn: Dictionary) -> bool: return spawn.has("guest"))[0]
	assert_does_not_have(_ids(_folk("blackiron")), "mines_snikt", "nobody hired yet")
	assert_true(Choices.guest(pack, state.progression).is_empty(), "nor chased")
	_choose("brann_goblin", "hire")
	assert_has(_ids(_folk("blackiron")), "mines_snikt", "hired: he digs at Blackiron")
	assert_true(Choices.guest(pack, state.progression).is_empty())
	_choose("brann_goblin", "chase")
	assert_does_not_have(_ids(_folk("blackiron")), "mines_snikt")
	assert_eq(Choices.guest(pack, state.progression).get("name", ""), "Snikt")
	var before := int(state.pack.items.get("branns_lunch", 0))
	var fighter := Bestiary.wild(Bestiary.spawn("goblin_digger", false, 0), "mines")
	fighter.merge({"name": "Snikt", "carries": "branns_lunch"}, true)
	state.spoils.defeat_monster(fighter, "mines", "", 1)
	assert_eq(int(state.pack.items.get("branns_lunch", 0)), before + 1, "and Brann's lunch is on him")


func test_a_red_cloak_is_home_in_saltmere_once_fenwicks_secret_is_kept() -> void:
	assert_does_not_have(_ids(_folk("saltmere")), "saltmere_hob")
	_choose("fenwick_locket", "turn_in")
	assert_does_not_have(_ids(_folk("saltmere")), "saltmere_hob")
	_choose("fenwick_locket", "spare")
	assert_has(_ids(_folk("saltmere")), "saltmere_hob")


func test_an_answers_thread_is_only_for_the_hero_who_gave_it() -> void:
	var biscuits := Post.thread("biscuits")
	assert_false(Post.for_hero(biscuits, state.progression), "not before the question")
	assert_false(Post.waits_over(biscuits["pieces"][0], state.progression, state.settlement))
	_choose("brann_goblin", "chase")
	assert_false(Post.for_hero(biscuits, state.progression), "nor chased off")
	_choose("brann_goblin", "hire")
	assert_true(Post.for_hero(biscuits, state.progression), "hired: he writes for biscuits")
	assert_true(Post.waits_over(biscuits["pieces"][0], state.progression, state.settlement))
	assert_false(Post.for_hero(Post.thread("north_stair"), state.progression))
	assert_true(Post.for_hero(Post.thread("cheese_club"), state.progression), "the others as ever")


func test_each_answers_row_says_what_it_pays() -> void:
	assert_eq(Choices.pay({"gold": 40, "xp": 12}), "40 gold, 12 XP")
	assert_eq(Choices.pay({"gold": 60, "xp": 25, "itemId": "pearl"}), "60 gold, 25 XP, Pearl")
	assert_eq(Choices.pay({"xp": 5, "stamp": true}), "5 XP, a postmark", "a wayside answer's stamp (PIX-625)")
	for quest_id: String in ASKED:
		for option: Dictionary in Quests.by_id(quest_id)["choice"]["options"]:
			assert_ne(Choices.pay(option["reward"]), "", "%s:%s pays something, and says so" % [quest_id, option["id"]])


## The three new deeds, recorded where they happen (a record catch already
## was, test_fishing).
func test_a_house_a_rank_and_a_whole_set_are_deeds() -> void:
	state.pack.gold = Town.deed_cost()
	state.household.buy_house()
	assert_eq(state.last_deed, {"kind": "house"})
	state.hero.xp += 100000
	state.spoils.grant_levels()
	assert_eq(state.last_deed, {"kind": "rank", "title": Ranks.title("warrior", state.hero.level)})
	var pieces: Array = Catalog.armour_set("oilskin")["pieces"]
	for i in pieces.size():
		state.pack.gear.append({"uid": "set_%d" % i, "itemId": pieces[i], "rarity": "common"})
		assert_ne(String(state.last_deed.get("kind", "")), "outfit", "not before the last piece")
		state.upkeep.equip("set_%d" % i)
	assert_eq(state.last_deed, {"kind": "outfit", "of": "oilskin", "set": "Saltmere Oilskin"})
	var brin := Npcs.by_id("saltmere_brin", [])
	assert_string_contains(Npcs.reaction(brin, state.last_deed), "The full Saltmere Oilskin")
	var mira := Npcs.by_id("settler_mira", [])
	assert_string_contains(Npcs.reaction(mira, state.last_deed), "The whole Saltmere Oilskin")
