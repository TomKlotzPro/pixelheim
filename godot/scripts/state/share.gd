class_name Share
extends RefCounted
## areas: town story
## The hero's part of the village's purse (Standing's `share`), from the mayor's
## right hand on: the morning after a day somebody thanked them (Thanks.count went
## up), a purse waits on their own doormat, heavier with each name and each place
## that joined (town.json's `share`). Left there, it waits, up to three days' worth;
## a day slept through, or with nobody the better for it, adds nothing.
## The settlement's `share` keeps the day last looked at, what the count was that
## morning, how many days' worth lie there, and the day one could last write back. Left
## to the village for a week, it is something seen there the next morning; asked for
## twice, nothing is built for a week. Both are deeds (Pebbles), and read off theirs.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const TWICE := "share:twice"


static func _said() -> Dictionary:
	return Town.share()


## What a day is worth by now.
static func pays(state: GameStateScript) -> int:
	return int(_said()["by_rank"][Standing.rank(state.progression, state.settlement)]) + Realm.joined(state.settlement).size() * int(_said()["place"])


## The morning come, if it has: yesterday's thanks are worth a day. True when the
## purse is that much heavier.
static func note(state: GameStateScript) -> bool:
	if not Standing.may("share", state.progression, state.settlement):
		return false
	var today := Gathering.day_of(state.world.steps)
	var kept: Dictionary = state.settlement.share
	if int(kept.get("day", -1)) == today:
		return false
	var thanked := Thanks.count(state.progression, state.settlement)
	var more: bool = not kept.is_empty() and thanked > int(kept["thanks"]) and not _said()["bought"].any(_lately.bind(state))
	kept.merge({"day": today, "thanks": thanked, "waits": mini(int(kept.get("waits", 0)) + (1 if more else 0), int(_said()["most"]))}, true)
	state.mark_dirty()
	return more


## What lies there now, 0 for nothing.
static func waits(state: GameStateScript) -> int:
	return int(state.settlement.share.get("waits", 0)) * pays(state)


## Taken: what was in it.
static func take(state: GameStateScript) -> int:
	var gold := waits(state)
	if gold > 0:
		state.settlement.share["waits"] = 0
		state.pack.gold += gold
		state.pack_changed()
	return gold


## Whether the deed `id` was done less than a week ago, and stands.
static func _lately(id: String, state: GameStateScript) -> bool:
	var laid: Dictionary = state.progression.pebbles.get(id, {})
	return not laid.is_empty() and not laid.has("righted") and Gathering.day_of(state.world.steps) - int(laid["day"]) < int(_said()["every"])


## What one may write back today, of "take", "leave" and "twice": once a week, and only
## while there's more to it than taking.
static func answers(state: GameStateScript) -> Array[String]:
	var out: Array[String] = ["take"]
	if Gathering.day_of(state.world.steps) - int(state.settlement.share.get("asked", -99)) < int(_said()["every"]):
		return out
	if _next(state) != "":
		out.append("leave")
	if not state.progression.pebbles.has(TWICE):
		out.append("twice")
	return out


## What the village would buy next with a week's, "" once it has it all.
static func _next(state: GameStateScript) -> String:
	for id: String in _said()["bought"]:
		if not state.progression.pebbles.has(id):
			return id
	return ""


## `answer` written on the label: what the hero has of it.
static func write(answer: String, state: GameStateScript) -> int:
	state.settlement.share["asked"] = Gathering.day_of(state.world.steps)
	if answer == "leave":
		_done(_next(state), state)
		state.settlement.share["waits"] = 0
		return 0
	if answer == "twice":
		_done(TWICE, state)
		state.pack.gold += waits(state)
		return take(state) * 2
	return take(state)


static func _done(id: String, state: GameStateScript) -> void:
	Pebbles.did(id, state)
	state.last_deed = {"kind": "share", "of": id.get_slice(":", 1)}


## What the village has bought with it, seen from the next morning.
static func laid(state: GameStateScript) -> Array[String]:
	var out: Array[String] = []
	out.assign(_said()["bought"].filter(func(id: String) -> bool: return state.progression.pebbles.has(id) and int(state.progression.pebbles[id]["day"]) < Gathering.day_of(state.world.steps)))
	return out


## Why nothing can be built this week, "" when it can.
static func late(state: GameStateScript) -> String:
	return _said()["late"] if _lately(TWICE, state) else ""


static func words() -> Dictionary:
	return _said()


## What is written on the label this time.
static func label(state: GameStateScript) -> String:
	var labels: Array = _said()["labels"]
	return labels[Gathering.day_of(state.world.steps) % labels.size()]
