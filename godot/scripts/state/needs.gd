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


static func today(state: GameStateScript) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if state.progression.prologue != Prologue.DONE or state.progression.bells != Bells.NONE:
		return out
	for feature in Features.all():
		out.append_array(feature.needs(state))
	for quest: Dictionary in Quests.all():
		if _waits(quest, state):
			out.append({"id": quest["id"], "kind": "errand", "who": quest["giver"], "says": quest["brief"], "pays": int(quest["reward"].get("gold", 0)), "worth": worth("errand"), "taken": false})
	var tale := Tales.by_id(Tales.offered(state))
	if not tale.is_empty():
		out.append({"id": Tales.KEY + tale["id"], "kind": "tale", "who": tale["who"], "says": tale["title"], "pays": 0, "worth": worth("tale"), "taken": false})
	return out


static func by_id(id: String, state: GameStateScript) -> Dictionary:
	return Catalog.one(today(state), id)


static func worth(kind: String) -> int:
	return int(Catalog.one(Thanks.kinds(), kind).get("worth", 0))


## Where need `id` leads (Bearing's form); {} once nobody has it any more.
static func lead(id: String, state: GameStateScript) -> Dictionary:
	var need := by_id(id, state)
	if need.is_empty():
		return {}
	var out := Bearing.at_place(need["says"], need["says"], need["mapId"], need["cell"]) if need.has("cell") \
		else Bearing.at_person(need["says"], need["says"], need["who"], state.progression, state.settlement)
	return out.merged({"row": KEY + id})


## An errand still to be taken from somebody the hero can reach.
static func _waits(quest: Dictionary, state: GameStateScript) -> bool:
	var giver := String(quest.get("giver", ""))
	return not state.progression.quests.has(quest["id"]) and not Journal.is_main_line(quest) and not quest.has("found") and state.questing.quest_open(quest) \
		and Post.reachable(giver, state.progression, state.settlement, state.world.discovered)
