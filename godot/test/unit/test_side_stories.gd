extends GutTest
## A side story worth taking in every region (PIX-584): one quest in each of
## the seven, told by someone who lives there, with a twist or a choice; it
## is offered with a "!", shows in the journal and leads somewhere, pays no
## more than the story around it, and is remembered once it's done.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const SIDE := preload("res://scripts/features/side_stories/feature.gd")
const PACING := preload("res://test/unit/test_pacing.gd")
## The seven regions, by the map their teller stands on.
const REGIONS := ["overworld", "saltmere", "blackiron", "deepwood", "greyhold", "frostgate", "mirefen"]

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")


func test_each_region_has_one_told_by_its_own() -> void:
	var maps: Array = SIDE.QUESTS.map(func(quest_id: String) -> String:
		return String(Npcs.by_id(String(Quests.by_id(quest_id)["giver"]), []).get("mapId", "")))
	assert_eq(maps, REGIONS, "a teller in each region, in the story's order")


## The twist is a question at the hand-in (each answer remembered by who
## asked it), or what the find or the thanks give away (said of again by
## someone, once it's done); a find always says what it is.
func test_each_has_its_twist_and_is_remembered() -> void:
	for quest_id: String in SIDE.QUESTS:
		var quest := Quests.by_id(quest_id)
		if quest["objective"]["kind"] == "deliver":
			assert_ne(String(_find(quest).get("said", "")), "", "%s's find says what it is" % quest_id)
		if quest.has("choice"):
			for option: Dictionary in quest["choice"]["options"]:
				assert_ne(String(option.get("after", "")), "", "%s's %s is remembered" % [quest_id, option["id"]])
			continue
		var heard: bool = Npcs._data()["npcs"].any(func(npc: Dictionary) -> bool:
			return npc.get("linesWhen", []).any(func(beat: Dictionary) -> bool: return beat["when"].get("questId", "") == quest_id))
		assert_true(heard, "someone speaks of %s once it's done" % quest_id)


func test_each_is_offered_then_shows_in_the_journal_and_leads() -> void:
	for quest_id: String in SIDE.QUESTS:
		var quest := Quests.by_id(quest_id)
		_open(quest)
		assert_eq(Quests.mark_for(quest["giver"], state.progression.quests, state.pack.items, state.questing.quest_open), "offer", "%s: a \"!\" over its teller" % quest_id)
		assert_string_contains(state.questing.resolve_quests(quest["giver"]), quest["name"])
		var rows := Journal.rows(state.progression, state.settlement, state.pack.items)
		var row: Array = rows.filter(func(each: Dictionary) -> bool: return each["id"] == quest_id)
		assert_eq(row.size(), 1, "%s in the journal" % quest_id)
		if row.is_empty():
			continue
		assert_eq(row[0]["group"], "people", "%s is a side quest, not the story's" % quest_id)
		var lead: Dictionary = row[0]["lead"]
		assert_ne(String(lead["map_id"]), "", "%s leads somewhere" % quest_id)
		assert_ne(lead["cell"], Bearing.NOWHERE, "%s has a mark to point at" % quest_id)


## No side story pays more gold or XP, whatever is answered, than the
## quests of its stretch of the story (test_pacing's stages, with the one
## before and the one after) pay at best; a quest that ends in a choice
## pays one of its answers, never its own reward (Questing.choose).
func test_each_pays_as_the_story_around_it() -> void:
	for quest_id: String in SIDE.QUESTS:
		var at := -1
		for i in PACING.STAGES.size():
			if quest_id in PACING.STAGES[i]["quests"]:
				at = i
		assert_gt(at, -1, "%s is in the pacing model" % quest_id)
		var best := {"gold": 0, "xp": 0}
		for i in range(maxi(0, at - 1), mini(PACING.STAGES.size(), at + 2)):
			for other: String in PACING.STAGES[i]["quests"]:
				if other in SIDE.QUESTS:
					continue
				for reward: Dictionary in PACING.answers(Quests.by_id(other)):
					best["gold"] = maxi(int(best["gold"]), int(reward.get("gold", 0)))
					best["xp"] = maxi(int(best["xp"]), int(reward.get("xp", 0)))
		for reward: Dictionary in PACING.answers(Quests.by_id(quest_id)):
			assert_between(int(reward.get("gold", 0)), 0, int(best["gold"]), "%s's gold" % quest_id)
			assert_between(int(reward.get("xp", 0)), 1, int(best["xp"]), "%s's XP" % quest_id)


## A find that would give its twist away (the watchword's pies, Rook's name
## in the comb) or start no clock (the wisp) lies out only once its quest is
## taken: before, nobody's asked, and it isn't drawn nor can it be opened.
func test_a_find_lies_out_once_its_quest_is_taken() -> void:
	for quest_id: String in SIDE.QUESTS:
		var quest := Quests.by_id(quest_id)
		if quest["objective"]["kind"] != "deliver":
			continue
		var find := _find(quest)
		assert_false(Interactables.lies_out(find, state.progression.quests), "%s's find waits for its ask" % quest_id)
		state.progression.quests[quest_id] = {"progress": 0, "done": false}
		assert_true(Interactables.lies_out(find, state.progression.quests), "%s's find lies out once it's taken" % quest_id)


## Pike's wisp fades as Pell's canary does: 20 s from the reeds (about
## twice the walk to Pike), then back in its jar there, to fetch again.
func test_the_wisp_fades_back_to_its_reeds() -> void:
	var quest := Quests.by_id("pike_wisp")
	state.progression.quests["pike_wisp"] = {"progress": 0, "done": false}
	assert_true(state.spoils.open_chest(_find(quest))["opened"])
	assert_string_contains(String(state.questing.tick_runs(0.1)["message"]), "20 seconds")
	assert_true(Quests.is_ready(quest, state.progression.quests, state.pack.items))
	var lapse: Dictionary = state.questing.tick_runs(21.0)
	assert_eq(lapse["message"], quest["timed"]["lapse"])
	assert_eq(lapse["rearmed"], ["reeds_wisp"], "back in the reeds")
	assert_eq(int(state.pack.items.get("wisp_jar", 0)), 0)


## The chest a delivery's find lies in, {} for none.
func _find(quest: Dictionary) -> Dictionary:
	for chest: Dictionary in Interactables._data()["chests"]:
		if chest.get("loot", {}).get("itemId", "") == quest["objective"].get("itemId", "-"):
			return chest
	return {}


## What a quest waits on, met: its step or quest, and its teller's quests
## before it handed in.
func _open(quest: Dictionary) -> void:
	var after := String(quest.get("opensAfter", ""))
	if after != "":
		var step := MainQuest.step(after)
		var asked := String(step["when"].get("questId", after)) if not step.is_empty() else after
		state.progression.quests[asked] = {"progress": 1, "done": true}
	for earlier: Dictionary in Quests.for_giver(quest["giver"]):
		if earlier["id"] == quest["id"]:
			break
		state.progression.quests[earlier["id"]] = {"progress": 1, "done": true}
