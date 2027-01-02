class_name KeepIt
extends RefCounted
## areas: town story quest
## « Keep your money »: whoever pays the hero for a load, an errand or a hand lent, and
## has less than they do, may be told to keep it: once each, one a day at the most, a
## white pebble (pebbles.json's `keep:` rows: `purse`, what they have; `no`, how they say
## no before they say yes). Nobody rich has a row: from them it would be a discount.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const KEY := "keep:"
## On a talk whose pay was left where it was.
const KEPT := &"kept"


## The deed of leaving `who` the `gold` they pay, "" when it isn't to be said.
static func offered(who: String, gold: int, state: GameStateScript) -> String:
	var id := KEY + who
	var today := Gathering.day_of(state.world.steps)
	var done := state.progression.pebbles
	if gold <= 0 or done.has(id) or state.pack.gold <= int(Pebbles.deed(id).get("purse", state.pack.gold)) + gold:
		return ""
	return "" if done.keys().any(func(other: String) -> bool: return other.begins_with(KEY) and int(done[other]["day"]) == today) else id
