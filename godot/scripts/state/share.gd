class_name Share
extends RefCounted
## areas: town story
## The hero's part of the village's purse (Standing's `share`), from the mayor's
## right hand on: the morning after a day somebody thanked them (Thanks.count went
## up), a purse waits on their own doormat, heavier with each name and each place
## that joined (town.json's `share`). Left there, it waits, up to three days' worth;
## a day slept through, or with nobody the better for it, adds nothing.
## The settlement's `share` keeps the day last looked at, what the count was that
## morning, and how many days' worth lie there.

const GameStateScript := preload("res://scripts/state/game_state.gd")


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
	var more: bool = not kept.is_empty() and thanked > int(kept["thanks"])
	state.settlement.share = {"day": today, "thanks": thanked, "waits": mini(int(kept.get("waits", 0)) + (1 if more else 0), int(_said()["most"]))}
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


## What is written on the label this time.
static func label(state: GameStateScript) -> String:
	var labels: Array = _said()["labels"]
	return labels[Gathering.day_of(state.world.steps) % labels.size()]
