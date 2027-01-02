class_name FarBox
## areas: travel
## The box on the Far Isle, which a courier from the other side of the haze empties every
## day too: a letter a day, each answered with one of three lines, the next beginning with
## what was answered; once they have all been, a line a day. Kept as a tale keeps its small
## facts (Tales.keep), for it is no tale: nobody offers it and no journal follows it.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const ID := "isle_far"


static func doc() -> Dictionary:
	return Text.doc(ID)


## How many of their letters have been answered.
static func answered(state: GameStateScript) -> int:
	return int(Tales.kept(ID, "answered", state, 0))


## Whether all of them have been.
static func friends(state: GameStateScript) -> bool:
	return answered(state) >= (doc()["letters"] as Array).size()


## Whether something lies in it: not on the day it was emptied.
static func full(state: GameStateScript) -> bool:
	return int(Tales.kept(ID, "day", state, -1)) != Gathering.day_of(state.world.steps)


## What lies in it: {lines}, and what may be written back with it, `writes`.
static func letter(state: GameStateScript) -> Dictionary:
	if friends(state):
		var after: Array = doc()["after"]
		return {"lines": [after[int(Tales.kept(ID, "read", state, 0)) % after.size()]]}
	var now: Dictionary = doc()["letters"][answered(state)]
	if not now.has("answers"):
		return now
	return now.merged({"lines": [now["answers"][int(Tales.kept(ID, "wrote", state, 0))]] + now["lines"]}, true)


## Answered with line `wrote` of its three; a line of the days after only read.
static func take(wrote: int, state: GameStateScript) -> void:
	var past := friends(state)
	Tales.keep(ID, "day", Gathering.day_of(state.world.steps), state)
	if past:
		Tales.keep(ID, "read", int(Tales.kept(ID, "read", state, 0)) + 1, state)
		return
	Tales.keep(ID, "wrote", wrote, state)
	Tales.keep(ID, "answered", answered(state) + 1, state)
