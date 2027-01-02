extends GutTest
## areas: town story quest
## The villagers' tales (Tales). Every file of them can be told: its beats well
## formed, its people with a face and there by then, its places walked to and past
## no shut gate, its end reached whatever is answered. And the rules, on two tales
## made up for them: one offered a morning, not now, a beat's days, hours and
## conditions, the answers kept, the reward paid once, all of it through a save.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## What each thing to do must have, and what any beat may.
const DOES := {
	"talk": ["with", "lines"], "give": ["with", "lines", "item"], "look": ["at", "lines"], "reach": ["at"],
	"scene": ["scene"], "wait": ["days"], "own": [],
}
const MAY := ["id", "do", "with", "lines", "choices", "text", "made", "hint", "at", "hours", "days", "when", "needs", "item", "count", "says", "again", "scene", "asks", "left"]
const LONGEST := 125

const MADE_UP: Array[Dictionary] = [
	{
		"id": "last_bucket", "title": "The First", "who": "villager_bram", "order": 1, "when": {"kind": "townTier", "tier": 1},
		"beats": [
			{"id": "ask", "do": "talk", "with": "villager_bram", "lines": ["Well?"], "choices": [
				{"id": "yes", "label": "Yes", "line": "Good.", "to": "dusk"},
				{"id": "quick", "label": "Quickly", "line": "Ah.", "to": "bring"},
				{"id": "later", "label": "Later", "line": "Later.", "to": ""}]},
			{"id": "dusk", "do": "reach", "text": "Be there", "at": {"mapId": "town", "cell": [40, 30], "within": 2}, "days": 1, "hours": [18, 21], "when": {"kind": "seen", "sceneId": "rain"}},
			{"id": "slow", "do": "wait", "text": "Wait", "days": 2, "needs": {"beat": "ask", "answer": "yes"}},
			{"id": "bring", "do": "give", "text": "Bring it", "with": "villager_ana", "lines": ["Thanks."], "item": "herb", "count": 2},
		],
		"talk": {"dusk": {"villager_ana": ["He's nervous."]}}, "after": {"villager_bram": ["One.", "Two."]},
		"kept": "Told.", "reward": {"xp": 10, "gold": 25},
	},
	{
		"id": "leaning_house", "title": "The Second", "who": "elder", "order": 2,
		"beats": [{"id": "ask", "do": "talk", "with": "elder", "lines": ["And?"]}, {"id": "see", "do": "look", "text": "See", "at": {"mapId": "town", "cell": [40, 30], "cells": [[41, 30]]}, "lines": ["Seen."]}],
		"kept": "Told.", "reward": {},
	},
]

var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.new_game("Robin", "warrior", false)
	state.settlement.town_tier = 1
	_at(3, 11)


func after_each() -> void:
	state.free()
	Tales.forget()
	Tales.held = ""


func _at(day: int, hour: int) -> void:
	state.world.steps = day * 1440 + hour * 60 - 360


# --- The files --------------------------------------------------------------------

## The condition or conditions of `when`, a list.
static func _each(when: Variant) -> Array:
	return when if when is Array else [when]


func test_the_ids_are_sorted_and_each_file_is_its_own_tale() -> void:
	var ids := Tales.IDS.duplicate()
	ids.sort()
	assert_eq(Tales.IDS, ids)
	for file in DirAccess.get_files_at("res://assets/data"):
		if file.begins_with("tale_") and file.ends_with(".json"):
			var id := file.trim_prefix("tale_").trim_suffix(".json")
			assert_has(Tales.IDS, id, "Tales.IDS names every file")
			assert_eq(Tales.by_id(id)["id"], id)
	assert_gt(Tales.all().size(), 0)


func test_every_beat_is_well_formed() -> void:
	for tale in Tales.all():
		var ids: Array = tale["beats"].map(func(beat: Dictionary) -> String: return beat["id"])
		assert_eq(tale["beats"][0]["do"], "talk", "%s begins by a talk" % tale["id"])
		# A lesson (Trades) is asked for, and shown.
		assert_between(ids.size(), 2 if tale.has("trade") else 3, 8, "%s: a few beats" % tale["id"])
		for beat: Dictionary in tale["beats"]:
			var where := "%s:%s" % [tale["id"], beat["id"]]
			assert_eq(ids.count(beat["id"]), 1, where + ", one of its name")
			assert_has(DOES, beat["do"], where)
			for key: String in DOES.get(beat["do"], []):
				assert_true(beat.has(key), "%s: %s wants its %s" % [where, beat["do"], key])
			# What an `own` beat holds more is its feature's.
			for key: String in beat if beat["do"] != "own" else {}:
				assert_has(MAY, key, where)
			for option: Dictionary in Tales.options(beat):
				if option.get("to", "") != "":
					assert_has(ids, option["to"], "%s, %s leads to a beat" % [where, option["id"]])
			if beat.has("hours"):
				assert_ne(beat["hours"][0], beat["hours"][1], where)
				assert_true(beat["hours"].all(func(hour: float) -> bool: return hour >= 0 and hour <= 24), where)
			if beat.has("needs"):
				var asked: int = ids.find(beat["needs"]["beat"])
				assert_between(asked, 0, ids.find(beat["id"]) - 1, where + " needs an answer given before it")
				if tale["beats"][asked].has("choices"):
					assert_false(Catalog.one(tale["beats"][asked]["choices"], beat["needs"]["answer"]).is_empty(), where + " needs a real answer")
			if beat["do"] == "give":
				assert_false(Catalog.item(beat["item"]).is_empty(), "%s: %s" % [where, beat["item"]])
			if beat["do"] == "scene":
				assert_true(Text.doc("story")["scenes"].has(beat["scene"]), "%s: %s" % [where, beat["scene"]])
		for beat_id: String in tale.get("talk", {}):
			assert_has(ids, beat_id, "%s: talk" % tale["id"])


## Whichever way it goes: every beat is come to, and from each the end is.
func test_the_end_is_reached_from_every_answer() -> void:
	for tale in Tales.all():
		var beats: Array = tale["beats"]
		var on := {}
		for i in beats.size():
			var next: Array = [i + 1] if not beats[i].has("choices") else []
			for option: Dictionary in Tales.options(beats[i]):
				if option.get("to", "next") != "":
					next.append(i + 1 if not option.has("to") else beats.find(Catalog.one(beats, option["to"])))
			# One stepped over goes on to the next.
			on[i] = next + ([i + 1] if beats[i].has("needs") else [])
		for i in beats.size():
			assert_true(_leads(on, 0, i), "%s: %s is come to" % [tale["id"], beats[i]["id"]])
			for next: int in on[i]:
				assert_true(_leads(on, next, beats.size()), "%s: the end from %s" % [tale["id"], beats[i]["id"]])


static func _leads(on: Dictionary, from: int, to: int) -> bool:
	var seen := {from: true}
	var queue := [from]
	while not queue.is_empty():
		for next: int in on.get(queue.pop_back(), []):
			if not seen.has(next):
				seen[next] = true
				queue.append(next)
	return seen.has(to)


func test_what_is_read_can_be_read() -> void:
	var hard := RegEx.create_from_string("\\b[A-Z]{2,}[a-z]*\\b.*\\b[A-Z]{2,}\\b|—|…")
	for tale in Tales.all():
		var lines: Array = [tale["title"], tale["kept"]]
		var spoken: Array = tale.get("talk", {}).values().reduce(func(all: Array, of: Dictionary) -> Array: return all + of.values(), []) + tale.get("after", {}).values()
		for beat: Dictionary in tale["beats"]:
			spoken.append(beat.get("lines", []))
			for asked: Dictionary in beat.get("asks", {}).values():
				spoken.append(asked["lines"])
			for option: Dictionary in Tales.options(beat):
				lines.append(option["line"])
				assert_lte(String(option["label"]).length(), 40, option["label"])
			if beat != tale["beats"][0]:
				var text: String = beat.get("text", "")
				assert_ne(text, "", "%s:%s says what to do" % [tale["id"], beat["id"]])
				assert_eq(text.left(1), text.left(1).to_upper(), text)
				assert_false(text.ends_with(".") or " - " in text, "an objective: no full stop, a colon between its parts: %s" % text)
				lines.append_array([text, beat.get("hint", "")])
		for said: Array in spoken:
			assert_lte(said.size(), 4, "four lines at most: %s" % [said])
			lines.append_array(said)
		for line: String in lines:
			assert_lte(line.length(), LONGEST, line)
			assert_null(hard.search(line), line)


func test_everybody_in_it_has_a_face() -> void:
	for tale in Tales.all():
		var who: Array = [tale["who"]] + tale.get("after", {}).keys()
		for beat: Dictionary in tale["beats"]:
			who.append_array([beat["with"]] if beat.has("with") else [])
			who.append_array(beat.get("asks", {}).keys())
		for told: Dictionary in tale.get("talk", {}).values():
			who.append_array(told.keys())
		for id: String in who:
			var npc: Dictionary = Catalog.one(Npcs.people(), id)
			assert_false(npc.is_empty(), "%s: %s" % [tale["id"], id])
			if not npc.is_empty():
				assert_not_null(Faces.of(npc["sprite"]), "%s: %s has a face" % [tale["id"], id])


## With no more than what the tale waits for so, its people are there and no gate
## is shut on its way; and each place is one the hero walks to, on the map as drawn.
func test_its_people_are_there_and_its_places_are_walked_to() -> void:
	var maps := {}
	for tale in Tales.all():
		var hero: GameStateScript = autofree(GameStateScript.new())
		hero.new_game("Robin", "warrior", false)
		for when: Dictionary in _each(tale.get("when", [])):
			_make_so(when, hero)
		for when: Dictionary in _each(tale.get("when", [])):
			assert_true(Npcs.beat_met(when, hero.progression, hero.settlement, hero.post), "%s waits for something this test can make so (_make_so): %s" % [tale["id"], when])
		for beat: Dictionary in tale["beats"]:
			var where := "%s:%s" % [tale["id"], beat["id"]]
			if beat.has("with"):
				assert_false(Npcs.by_id(beat["with"], hero.settlement.settlers, Town.done_projects(hero.settlement)).is_empty(), "%s: %s lives here by then (`when`)" % [where, beat["with"]])
				# A settler settled is there whatever the age.
				for later in range(hero.settlement.town_tier + 1, Town.MAX_TIER + 1):
					assert_false(beat["with"] not in hero.settlement.settlers and Npcs.newcomers(later).has(Npcs.by_id(beat["with"], hero.settlement.settlers).get("name")), "%s: %s only moves into the village at its age %d, after `when`" % [where, beat["with"], later])
			if not beat.has("at"):
				continue
			var cell := Tales.cell(beat)
			var map_id: String = beat["at"]["mapId"]
			assert_eq(Gates.in_the_way(map_id, cell, hero.progression, hero.settlement, {}), {}, "%s: no gate shut on the way by then (`when`)" % where)
			if not maps.has(map_id):
				var map := MapData.load_tiered("town", Town.projects_through(Town.MAX_TIER), Crowning.CASTLE) if map_id == "town" else MapData.load_by_id(map_id)
				MapView.new(map, null).plan(map.spawn)
				# Its gates are asked for just above.
				for gate: Dictionary in Gates.on(map_id):
					for at: Vector2i in Gates.cells_of(gate):
						map.covered.erase(at)
				maps[map_id] = {"map": map, "walked": Gates.walk(map, map.spawn, {})}
			var walked: Dictionary = maps[map_id]["walked"]
			# A thing looked at is stood beside; a place reached is stood in.
			var by: Array = [cell] if beat["do"] != "look" else Gates.STEPS.map(func(step: Vector2i) -> Vector2i: return cell + step)
			assert_true(by.any(func(at: Vector2i) -> bool: return walked.has(at)), "%s: %s %s is walked to" % [where, map_id, cell])


## Makes `when` so for `hero`, the way the story does; a kind not here yet is a
## line to add.
static func _make_so(when: Dictionary, hero: GameStateScript) -> void:
	match String(when["kind"]):
		"seen":
			hero.progression.story_seen.append(when["sceneId"])
		"townTier":
			hero.settlement.projects.append_array(Town.projects_through(int(when["tier"])).filter(func(id: String) -> bool: return id not in hero.settlement.projects))
			hero.settlement.town_tier = maxi(hero.settlement.town_tier, int(when["tier"]))
		"project":
			hero.settlement.projects.append(when["projectId"])
		"delivered":
			hero.progression.quests[when["questId"]] = {"progress": 1, "done": true}
		"settler":
			hero.settlement.settlers.append(when["settlerId"])
		"questDone", "delivered", "questTaken":
			hero.progression.quests[when["questId"]] = {"progress": 0, "done": true}
		"chapterDone":
			for step: Dictionary in MainQuest.chapters()[int(when["chapter"]) - 1]["steps"]:
				_make_so(step["when"], hero)
		"choice":
			hero.progression.quests[when["questId"]] = {"progress": 0, "done": true, "choice": when["option"]}
		"relieved":
			hero.progression.hunted.append(Garrison.doc()["named"])
		"hunted":
			hero.progression.hunted.append(when["named"])
		"road":
			for need: Dictionary in Gates.by_id(when["gateId"])["opens"]:
				_make_so(need["when"] if need.has("when") else MainQuest.step(need["step"])["when"], hero)


# --- The rules --------------------------------------------------------------------

func _made_up() -> void:
	Tales._rows = MADE_UP.duplicate(true)
	Tales._with = {"villager_bram": true, "villager_ana": true, "elder": true}


func _marks() -> Array:
	return ["villager_bram", "villager_ana", "elder"].map(func(id: String) -> String: return Tales.mark_for(id, state))


func test_one_is_offered_a_morning_by_order_and_any_number_go_on() -> void:
	_made_up()
	state.settlement.town_tier = 0
	assert_eq(Tales.offered(state), "leaning_house", "the first waits for the Hamlet")
	state.settlement.town_tier = 1
	assert_eq(Tales.offered(state), "last_bucket")
	assert_eq(_marks(), ["offer", "", ""], "over one head alone")
	Tales.choose("last_bucket", "ask", "yes", state)
	assert_eq(Tales.offered(state), "", "nothing else today")
	_at(4, 7)
	assert_eq(Tales.offered(state), "leaning_house")
	Tales.go_on("leaning_house", state)
	assert_eq(Tales.leads(state).size(), 2, "both under way")
	state.progression.prologue = Prologue.GATE
	assert_eq(Tales.offered(state), "")


func test_one_begun_is_followed_unless_something_else_is() -> void:
	_made_up()
	state.progression.tracked = "slime_trouble"
	Tales.go_on("leaning_house", state)
	assert_eq(state.progression.tracked, "slime_trouble", "what they follow stays")
	state.progression.tracked = ""
	Tales.choose("last_bucket", "ask", "yes", state)
	assert_eq(state.progression.tracked, "tale:last_bucket", "they said yes: it leads them")


func test_not_now_keeps_nothing_and_is_asked_again_behind_the_others() -> void:
	_made_up()
	Tales.choose("last_bucket", "ask", "later", state)
	assert_false(Tales.begun("last_bucket", state))
	assert_eq(Tales.answer("last_bucket", "ask", state), "")
	assert_eq(Tales.offered(state), "", "nobody asks twice in a day")
	_at(4, 11)
	assert_eq(Tales.offered(state), "leaning_house", "those never heard first")
	Tales.go_on("leaning_house", state)
	_at(5, 11)
	assert_eq(Tales.offered(state), "last_bucket")


## Out at sea nobody waits for the village's tales to have had their turn.
func test_who_lives_at_sea_asks_whoever_has_sailed_there() -> void:
	_made_up()
	Tales._rows[1]["afar"] = true
	assert_eq(Tales.offered(state), "last_bucket", "the village's own, in turn")
	assert_eq(_marks(), ["offer", "", "offer"])
	Tales.go_on("last_bucket", state)
	assert_eq(Tales.offered(state), "", "no other today")
	assert_eq(Tales.word("elder", state).get("tale", ""), "leaning_house", "but hers")
	state.settlement.tales["leaning_house"] = {"asked": Tales._today(state)}
	assert_eq(Tales.word("elder", state).get("tale", ""), "", "put off, not twice in a day")


func test_a_beat_waits_for_its_morning_its_hours_and_its_condition() -> void:
	_made_up()
	Tales.choose("last_bucket", "ask", "yes", state)
	assert_eq(Tales.beat("last_bucket", state)["id"], "dusk")
	state.mark_seen("rain")
	_at(3, 19)
	assert_false(Tales.at("last_bucket", "dusk", state), "not the same day")
	assert_eq(Tales.mornings("last_bucket", state), 1)
	assert_eq(Tales.lead("last_bucket", state)["map_id"], "", "and nowhere to go yet")
	_at(4, 11)
	assert_false(Tales.at("last_bucket", "dusk", state), "not by day")
	assert_eq(Tales.lead("last_bucket", state)["map_id"], "town")
	_at(4, 19)
	assert_true(Tales.at("last_bucket", "dusk", state))
	state.progression.story_seen.erase("rain")
	assert_eq(Tales.due("last_bucket", state), {}, "not in the dry")


func test_an_answer_leads_where_it_says_and_a_beat_it_does_not_need_is_stepped_over() -> void:
	_made_up()
	Tales.choose("last_bucket", "ask", "yes", state)
	Tales.go_on("last_bucket", state)
	assert_eq(Tales.beat("last_bucket", state)["id"], "slow", "yes, and slowly")
	assert_true(state.has_seen("tale:last_bucket:begun") and state.has_seen("tale:last_bucket:yes"))
	state.settlement.tales = {}
	Tales.choose("last_bucket", "ask", "quick", state)
	assert_eq(Tales.beat("last_bucket", state)["id"], "bring")
	Tales.go_on("last_bucket", state, "dusk")
	Tales.go_on("last_bucket", state)
	assert_eq(Tales.beat("last_bucket", state)["id"], "bring", "no need to wait")


func test_said_yes_to_it_is_followed_but_for_a_quest_the_hero_follows() -> void:
	_made_up()
	Tales.choose("last_bucket", "ask", "yes", state)
	assert_eq(state.progression.tracked, "tale:last_bucket", "the Next line leads there")
	state.settlement.tales = {}
	state.progression.tracked = "cheese_run"
	Tales.choose("last_bucket", "ask", "yes", state)
	assert_eq(state.progression.tracked, "cheese_run", "theirs to let go of")


func test_what_is_given_leaves_the_pack_and_the_reward_is_paid_once() -> void:
	_made_up()
	watch_signals(state)
	Tales.choose("last_bucket", "ask", "quick", state)
	state.progression.tracked = "tale:last_bucket"
	assert_eq(Tales.word("villager_ana", state), {}, "nothing to give her yet")
	state.pack.items["herb"] = 3
	assert_eq(Tales.word("villager_ana", state)["kind"], "beat")
	assert_eq(_marks(), ["", "ready", ""])
	var gold := state.pack.gold
	Tales.go_on("last_bucket", state)
	Tales.go_on("last_bucket", state)
	assert_true(Tales.told("last_bucket", state) and state.has_seen("tale:last_bucket"))
	assert_eq(Catalog.held(state.pack.items, "herb"), 1)
	assert_eq(state.pack.gold, gold + 25)
	assert_eq(state.progression.tracked, "", "followed no more")
	assert_signal_emit_count(state, "message", 1)


func test_what_people_say_of_it_meanwhile_and_after() -> void:
	_made_up()
	Tales.choose("last_bucket", "ask", "yes", state)
	assert_eq(Tales.word("villager_ana", state)["lines"], ["He's nervous."])
	assert_eq(Tales.word("villager_bram", state), {})
	state.mark_seen("tale:last_bucket")
	state.settlement.tales["last_bucket"]["beat"] = ""
	var today: Array = Tales.word("villager_bram", state)["lines"]
	_at(4, 11)
	assert_eq(today + Tales.word("villager_bram", state)["lines"], ["Two.", "One."], "a line a day, in turn")


func test_a_look_is_at_its_cell_and_only_while_it_is_due() -> void:
	_made_up()
	assert_eq(Tales.looked_at("town", Vector2i(40, 30), state), "")
	Tales.go_on("leaning_house", state)
	assert_eq(Tales.looked_at("town", Vector2i(40, 30), state), "leaning_house")
	assert_eq(Tales.looked_at("town_inn", Vector2i(40, 30), state), "")
	assert_eq(Tales.looked_at("town", Vector2i(41, 30), state), "leaning_house", "as wide as it is drawn")
	assert_eq(Tales.looked_at("town", Vector2i(42, 30), state), "")
	Tales.go_on("leaning_house", state)
	assert_eq(Tales.looked_at("town", Vector2i(40, 30), state), "")


func test_it_comes_back_from_a_save_as_it_stood() -> void:
	_made_up()
	Tales.choose("last_bucket", "ask", "yes", state)
	Tales.keep("last_bucket", "knots", 3, state)
	Tales.go_on("leaning_house", state)
	Tales.go_on("leaning_house", state)
	var after: GameStateScript = autofree(GameStateScript.new())
	after.apply(SaveCodec.reread(state.to_dict()))
	assert_eq(Tales.beat("last_bucket", after)["id"], "dusk")
	assert_eq(Tales.answer("last_bucket", "ask", after), "yes")
	assert_eq(int(Tales.kept("last_bucket", "knots", after, 0)), 3)
	assert_eq(Tales.mornings("last_bucket", after), 1)
	assert_true(Tales.told("leaning_house", after))
	var old := state.to_dict()
	old.erase("tales")
	after.apply(SaveCodec.reread(old))
	assert_eq(after.settlement.tales, {}, "a save from before them")


func test_the_ledger_is_what_the_yards_and_the_crowd_wait_on() -> void:
	_made_up()
	Tales.go_on("leaning_house", state)
	Tales.go_on("leaning_house", state)
	state.mark_seen("rain")
	assert_eq(Tales.ledger(state.progression.story_seen), ["tale:leaning_house:begun", "tale:leaning_house"])
