class_name Needs
extends RefCounted
## areas: town quest
## Who needs the courier today, and for what: one list, whatever it is (Tom: "let
## the player do a bit what they want"). Each is {id, kind (Thanks'), who (the
## villager), says (one line, in the imperative: "Carry Hilda's anvil to Brin"),
## mapId and cell where it isn't at theirs, way (what gives its lead, where that isn't
## to `who`: a thing wanted is had elsewhere), pays (gold, 0 for none), worth (in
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
	return {} if need.is_empty() else (need["way"].call() if need.has("way") else _leads(need, state)).merged({"row": KEY + id})


static func _leads(need: Dictionary, state: GameStateScript) -> Dictionary:
	if need.has("cell"):
		var lead := Bearing.at_place(need["says"], need["says"], need["mapId"], need["cell"])
		return lead.merged({"over": need["over"]}) if need.has("over") else lead
	# What an errand or a tale is about is theirs to say, once one is there.
	var called := String(Npcs.by_id(need["who"], state.settlement.settlers).get("name", ""))
	var step: String = Text.t("Go and see %s") % Text.mid(called) if need["kind"] in ["errand", "tale"] and called != "" else need["says"]
	return Bearing.at_person(need["says"], step, need["who"], state.progression, state.settlement)


## The day's as the journal shows them, each with the map it is on (`at`) and how many
## doors away that is (`far`): what is under way first, then by turns the best of each
## kind from somebody not named yet, so a page has a bit of everything and everybody.
static func ranked(state: GameStateScript) -> Array[Dictionary]:
	var far := Bearing.doors_from(state.world.map_id)
	var all := today(state)
	for need in all:
		need["at"] = String(_leads(need, state)["map_id"])
		need["far"] = far.get(need["at"], far.size())
	all.sort_custom(func(one: Dictionary, other: Dictionary) -> bool:
		for key: String in ["worth", "pays"]:
			if one[key] != other[key]:
				return one[key] > other[key]
		return one["id"] < other["id"])
	var out := all.filter(func(need: Dictionary) -> bool: return need["taken"])
	var left := all.filter(func(need: Dictionary) -> bool: return not need["taken"])
	var kinds := {}
	for need in left:
		kinds[need["kind"]] = true
	var named := {}
	while not left.is_empty():
		var before := out.size()
		for kind: String in kinds:
			var at := left.find_custom(func(need: Dictionary) -> bool: return need["kind"] == kind and not named.has(need["who"]))
			if at >= 0:
				named[left[at]["who"]] = true
				out.append(left.pop_at(at))
		# Everybody is named: round again.
		if out.size() == before:
			named.clear()
	return out


## An errand still to be taken from somebody the hero can reach, and the one they
## would give: theirs come one at a time (Questing.resolve_quests).
static func _waits(quest: Dictionary, state: GameStateScript) -> bool:
	var giver := String(quest.get("giver", ""))
	return not state.progression.quests.has(quest["id"]) and not Journal.is_main_line(quest) and not quest.has("found") and state.questing.quest_open(quest) \
		and Post.reachable(giver, state.progression, state.settlement, state.world.discovered) \
		and Quests.for_giver(giver).filter(func(one: Dictionary) -> bool: return not state.progression.quests.get(one["id"], {}).get("done", false))[0] == quest
