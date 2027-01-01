class_name Needs
extends RefCounted
## areas: town quest
## Who needs the courier today, and for what: one list, whatever it is (Tom: "let
## the player do a bit what they want"). Each is {id, kind (Thanks'), who (the
## villager), says (one line, in the imperative: "Carry Hilda's anvil to Brin"),
## mapId and cell where it isn't at theirs, pays (gold, 0 for none), worth (in
## thanks), taken (already under way)}. The core's are the errands nobody has taken
## yet and the day's tale; a feature says its own (Feature.needs: loads, things
## wanted, hands to lend, quarrels). None expires: one left today is there
## tomorrow, or another like it. One can be followed, as a quest is (`KEY` + id in
## ProgressionState.tracked).

const GameStateScript := preload("res://scripts/state/game_state.gd")
const KEY := "need:"


## `only`: of the errands that one alone, whose givers take ten milliseconds to look up
## (the Next line asks after the one followed twice a second).
static func today(state: GameStateScript, only := "") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if state.progression.prologue != Prologue.DONE or state.progression.bells != Bells.NONE:
		return out
	for feature in Features.all():
		out.append_array(feature.needs(state))
	for quest: Dictionary in Quests.all():
		if only in ["", quest["id"]] and _waits(quest, state):
			out.append({"id": quest["id"], "kind": "errand", "who": quest["giver"], "says": quest["brief"], "pays": int(quest["reward"].get("gold", 0)), "worth": worth("errand"), "taken": false})
	var tale := Tales.by_id(Tales.offered(state))
	if not tale.is_empty():
		out.append({"id": Tales.KEY + tale["id"], "kind": "tale", "who": tale["who"], "says": tale["title"], "pays": 0, "worth": worth("tale"), "taken": false})
	return out


static func by_id(id: String, state: GameStateScript) -> Dictionary:
	return Catalog.one(today(state, id), id)


static func worth(kind: String) -> int:
	return int(Catalog.one(Thanks.kinds(), kind).get("worth", 0))


## Where need `id` leads (Bearing's form); {} once nobody has it any more.
static func lead(id: String, state: GameStateScript) -> Dictionary:
	var need := by_id(id, state)
	return {} if need.is_empty() else _leads(need, state).merged({"row": KEY + id})


static func _leads(need: Dictionary, state: GameStateScript) -> Dictionary:
	if need.has("cell"):
		return Bearing.at_place(need["says"], need["says"], need["mapId"], need["cell"])
	# What an errand or a tale is about is theirs to say, once one is there.
	var called := String(Npcs.by_id(need["who"], state.settlement.settlers).get("name", ""))
	var step: String = Text.t("Go and see %s") % Text.mid(called) if need["kind"] in ["errand", "tale"] and called != "" else need["says"]
	return Bearing.at_person(need["says"], step, need["who"], state.progression, state.settlement)


## The day's as the journal shows them, each with the map it is on (`at`) and how many
## doors away that is (`far`): what is under way first, then what each person wants
## most and the best of each kind, so a page has a bit of everything and everybody.
static func ranked(state: GameStateScript) -> Array[Dictionary]:
	var far := Bearing.doors_from(state.world.map_id)
	var out := today(state)
	for need in out:
		need["at"] = String(_leads(need, state)["map_id"])
		need["far"] = far.get(need["at"], far.size())
	out.sort_custom(func(one: Dictionary, other: Dictionary) -> bool: return _before(one, other, ["worth", "pays"], 1))
	var times := {}
	for need in out:
		for key: String in ["who", "kind"]:
			times[need[key]] = times.get(need[key], 0) + 1
		need["turn"] = -1 if need["taken"] else maxi(times[need["who"]], times[need["kind"]])
	out.sort_custom(func(one: Dictionary, other: Dictionary) -> bool: return _before(one, other, ["turn"], -1))
	return out


## Whether `one` comes before `other` by these, the greatest first (`most` 1) or the
## least, and by its id where they are the same.
static func _before(one: Dictionary, other: Dictionary, by: Array[String], most: int) -> bool:
	for key in by:
		if one[key] != other[key]:
			return (one[key] > other[key]) == (most > 0)
	return one["id"] < other["id"]


## An errand still to be taken from somebody the hero can reach, and the one they
## would give: theirs come one at a time (Questing.resolve_quests).
static func _waits(quest: Dictionary, state: GameStateScript) -> bool:
	var giver := String(quest.get("giver", ""))
	return not state.progression.quests.has(quest["id"]) and not Journal.is_main_line(quest) and not quest.has("found") and state.questing.quest_open(quest) \
		and Post.reachable(giver, state.progression, state.settlement, state.world.discovered) \
		and Quests.for_giver(giver).filter(func(one: Dictionary) -> bool: return not state.progression.quests.get(one["id"], {}).get("done", false))[0] == quest
