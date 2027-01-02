extends GutTest
## Side quests that follow the main (PIX-171): Pixelheim's folk send the hero
## out to the Reach once Maren has asked for the relics, a hub's side quests
## wait for its first word, every quest says where to go, and the map marks
## who is waiting.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")


func test_every_opening_names_a_real_step_or_quest() -> void:
	for quest: Dictionary in Quests.all():
		var after: String = quest.get("opensAfter", "")
		if after == "":
			continue
		assert_true(not MainQuest.step(after).is_empty() or not Quests.by_id(after).is_empty(), "%s opens after %s" % [quest["id"], after])


## Hilda thanked for the buckler, asked for iron from two chapters on and had a
## ploughshare to make, in one breath: each waits for its chapter.
func test_hilda_asks_for_black_iron_as_its_chapter_comes() -> void:
	state.progression.quests["hildas_buckler"] = {"progress": 1, "done": true}
	var quest := Quests.by_id("hildas_ore")
	state.questing.resolve_quests("elder")
	assert_false(state.questing.quest_open(quest), "Saltmere comes before Blackiron")
	assert_eq(state.questing.resolve_quests("smith"), "", "Hilda has nothing to ask")
	assert_false(Quests.awaits_word("smith", state.progression.quests, state.pack.items, state.questing.quest_open), "so she opens her counter")
	state.progression.hunted.append("tidecaller")
	assert_true(state.questing.quest_open(quest))
	assert_true(Quests.awaits_word("smith", state.progression.quests, state.pack.items, state.questing.quest_open))
	assert_string_contains(state.questing.resolve_quests("smith"), "Black Iron for the Forge")


## An errand down a road still shut sent the hero to a barricade (Ana's badge,
## three chapters early): each opens with the road it takes, or after it.
func test_an_errand_opens_no_sooner_than_its_road() -> void:
	var steps := MainQuest.steps().map(func(step: Dictionary) -> String: return step["id"])
	var roads := {"hildas_ore": "bridge", "bram_shaftcheese": "bridge", "ana_badge": "barricade", "mira_fur": "avalanche"}
	for id: String in roads:
		var gate := Gates.by_id(roads[id])
		var errand := Quests.by_id(id)
		assert_gte(steps.find(errand["opensAfter"]), steps.find(gate["opens"][0]["step"]), "%s waits for the %s" % [id, roads[id]])
		assert_eq(int(errand["orRank"]), int(gate["named"]["rank"]), "%s: or for the name that opens it" % id)


## Whoever lets the story wait is asked all the same, by the name the village
## gives them, as the roads there open to it.
func test_a_name_in_the_village_opens_a_favour_too() -> void:
	for quest: Dictionary in Quests.all().filter(func(each: Dictionary) -> bool: return each.has("orRank")):
		state.progression.story_seen.clear()
		for rank in range(1, int(quest["orRank"]) + 1):
			assert_false(state.questing.quest_open(quest), "%s: not at rank %d" % [quest["id"], rank - 1])
			state.mark_seen(Standing.seen_id(rank))
		assert_true(state.questing.quest_open(quest), quest["id"])


func test_a_hubs_side_quest_waits_for_its_first_word() -> void:
	assert_eq(state.questing.resolve_quests("saltmere_rook"), "", "Rook waits until Wenna's smugglers are dealt with")
	state.progression.quests["wenna_smugglers"] = {"progress": 3, "done": true}
	assert_string_contains(state.questing.resolve_quests("saltmere_rook"), "Quest accepted")


func test_bram_asks_for_the_shaft_cheese_before_the_imps() -> void:
	assert_eq(Quests.for_giver("villager_bram").map(func(q: Dictionary) -> String: return q["id"]), ["cheese_run", "bram_shaftcheese", "bram_imps"])


func test_what_the_town_wants_waits_in_the_regions_chests() -> void:
	for item_id: String in ["smugglers_rum", "shaft_cheese", "guard_badge"]:
		var chests: Array = Interactables._data()["chests"].filter(func(c: Dictionary) -> bool: return c.get("loot", {}).get("itemId", "") == item_id)
		assert_eq(chests.size(), 1, item_id)
		var chest: Dictionary = chests[0]
		assert_true(MapData.load_by_id(chest["mapId"]).is_walkable(Vector2i(int(chest["x"]), int(chest["y"]))), "%s's chest stands on floor" % item_id)
		assert_true(Catalog.item(item_id).get("quest", false))


func test_every_promise_says_where_to_go() -> void:
	assert_string_contains(Quests.where(Quests.by_id("garrick_seam")), "Black Seam")
	assert_string_contains(Quests.where(Quests.by_id("sela_rum")), "Sea Cave")
	assert_string_contains(Quests.where(Quests.by_id("slime_trouble")), "Past the north gate")
	assert_string_contains(Quests.where(Quests.by_id("wenna_smugglers")), "Where to look: ")
	assert_string_contains(Quests.where(Quests.by_id("maren_relics")), "Saltmere")
	# PIX-184: every promise, deliveries too (Linnea's icefin comes from a hole in the ice).
	for quest: Dictionary in Quests.all():
		# Bram's imps wait for the Night of Bells (PIX-253 step 9 writes it):
		# their old floors left play (PIX-257), and nothing offers them yet.
		var opens := MainQuest.step(String(quest.get("opensAfter", "")))
		if not opens.is_empty() and opens["when"]["kind"] == "unbuilt":
			assert_false(state.questing.quest_open(quest), "%s isn't offered before its step is written" % quest["id"])
			continue
		assert_ne(Quests.where(quest), "", "%s says where" % quest["id"])


func test_the_map_marks_who_is_waiting() -> void:
	var sela: Dictionary = Npcs.by_id("innkeeper", [])
	var bram: Dictionary = Npcs.by_id("villager_bram", [])
	var hilda: Dictionary = Npcs.by_id("smith", [])
	var waiting := func() -> Array: return state.questing.givers_waiting([sela, bram, hilda]).map(func(npc: Dictionary) -> String: return npc["id"])
	assert_eq(waiting.call(), ["innkeeper"], "Sela's slimes before anyone else's errand")
	state.questing.resolve_quests("innkeeper")
	assert_eq(waiting.call(), [], "a quest taken and not ready: nothing to say")
	state.progression.quests["slime_trouble"] = {"progress": 3, "done": true}
	assert_eq(waiting.call(), ["villager_bram"])
	state.progression.quests["herbs_for_vex"] = {"progress": 1, "done": true}
	assert_eq(waiting.call(), ["villager_bram", "smith"], "Hilda's reeds after the brew's")
	state.progression.quests.erase("herbs_for_vex")
	state.progression.quests["letter_wenna"] = {"progress": 1, "done": true}
	assert_has(waiting.call(), "smith", "or once the story went on without it")


## A first errand is asked in two pages, whole (a newcomer had four from Sela).
func test_the_first_errands_ask_in_two_pages() -> void:
	for id: String in ["slime_trouble", "herbs_for_vex", "hildas_buckler", "cheese_run"]:
		assert_eq(Array(Quests.by_id(id).get("ask", [])).size(), 2, id)


## PIX-202: a giver asks their quest themselves before it's taken.
func test_a_giver_speaks_their_ask() -> void:
	var state: Node = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	var offer: Dictionary = state.questing.quest_on_offer("innkeeper")
	assert_eq(offer.get("id"), "slime_trouble")
	assert_ne(String(offer.get("accepted", "")), "", "Sela's own words")
	var said: String = state.questing.resolve_quests("innkeeper")
	assert_string_contains(said, Quests.pay(Quests.by_id("slime_trouble")), "the accept says what it pays (PIX-446)")
	var where := Controls.say(" (press {key:journal}).")
	assert_string_contains(said, where, "and where it went, the journal's hint not seen yet")
	assert_false(where in Quests.accepted(Quests.by_id("slime_trouble")), "once it was, the hint has said it")
	assert_false(String(Quests.by_id("slime_trouble")["brief"]) in said, "not its story: the journal's (PIX-471)")
	assert_true(state.questing.quest_on_offer("innkeeper").is_empty(), "taken: nothing more to ask")
	for quest: Dictionary in Quests.all():
		# Maren's letters (PIX-253) aren't asked in talk: the tin gives them,
		# and their words are their recipients' answers.
		if quest["objective"]["kind"] == "deliverTo":
			assert_gt(quest["answer"].size(), 0, "%s has its answer" % quest["id"])
			continue
		assert_ne(String(quest.get("accepted", "")), "", "%s has its ask" % quest["id"])


## Wren's den holds two wolves by day, a pelt at evens each: the hero went home
## with one, and the den stood empty.
func test_what_somebody_asked_for_is_sure_until_there_is_enough() -> void:
	var hero: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	hero.roll = func() -> float: return 0.99
	hero.pack.items.erase("wolf_pelt")
	var wolf := Bestiary.spawn("wolf")
	hero.spoils.defeat_monster(wolf, "forest", "", 0)
	assert_eq(int(hero.pack.items.get("wolf_pelt", 0)), 0, "nobody asked: the die decides")
	hero.progression.quests["wren_leather"] = {"progress": 0, "done": false}
	for i in 3:
		hero.spoils.defeat_monster(wolf, "forest", "", 0)
	assert_eq(int(hero.pack.items["wolf_pelt"]), 2, "the two she asked for, then the die again")
