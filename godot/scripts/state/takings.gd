class_name Takings
extends RefCounted
## areas: town story
## Prudence's round, once the hero has paid for her satchel (town.json's `takings` and
## its work `clerk_round`): every morning what waits in the tills of their businesses,
## and the caravan's gold once it is back, go into her bag and then to them, from hand
## to hand, or onto their own doormat. To the coin: she adds nothing and takes nothing.
## The settlement's `takings` keeps the `day` she last went round, what is in her `bag`
## and on the `mat`, and how many times she has `brought` them any.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const WORK := "clerk_round"
const WHO := "prudence"
## Mirelle's table, among the doors she goes to.
const BANK := "bank"
## So many mornings in, she says little but the number.
const WEEK := 7


static func _said() -> Dictionary:
	return Town.takings()


## Whether somebody goes round for them.
static func on(state: GameStateScript) -> bool:
	return WORK in Town.done_projects(state.settlement)


## Whether her first round is still to come: she makes that one whatever there is, for
## whoever has just paid for it looks out for her.
static func first(state: GameStateScript) -> bool:
	return not state.settlement.takings.has("brought")


## Where something waits for her, in no order: nowhere once today's round is made.
static func stops(state: GameStateScript) -> Array[String]:
	var out: Array[String] = []
	if not on(state) or int(state.settlement.takings.get("day", -1)) == Gathering.day_of(state.world.steps):
		return out
	for stop: String in _said()["from"]:
		var venture: Dictionary = state.holdings.investments().get("venture", {})
		if not venture.is_empty() and Town.venture_ready(venture["at"], state.holdings.steps_now()) if stop == BANK \
				else stop in state.settlement.properties and (first(state) or int(state.holdings.till(stop)["gold"]) > 0):
			out.append(stop)
	return out


## Whether there is any of it to go round for, or to bring them still.
static func due(state: GameStateScript) -> bool:
	return bag(state) > 0 or not stops(state).is_empty()


## Whether it is an hour she goes round at: from six, when the day begins, to noon.
static func morning(state: GameStateScript) -> bool:
	var minute := DayNight.minute_of(state.world.steps)
	return minute >= DayNight.MORNING_MINUTE and minute < int(_said()["hour"]) * 60


## What waited at `stop` into her bag: how much.
static func collect(stop: String, state: GameStateScript) -> int:
	var gold: int = int(state.holdings.settle_venture().get("payout", 0)) if stop == BANK else state.holdings.empty_till(stop)
	_put("bag", bag(state) + gold, state)
	return gold


## Today's round is made: not another before tomorrow.
static func made(state: GameStateScript) -> void:
	_put("day", Gathering.day_of(state.world.steps), state)


static func bag(state: GameStateScript) -> int:
	return int(state.settlement.takings.get("bag", 0))


static func mat(state: GameStateScript) -> int:
	return int(state.settlement.takings.get("mat", 0))


## Nobody there to hand it to: the round finished, and all of it on the hero's mat, on
## top of what lies there.
static func leave(state: GameStateScript) -> void:
	for stop in stops(state):
		collect(stop, state)
	made(state)
	_put("mat", mat(state) + bag(state), state)
	_put("bag", 0, state)


## From her hand to theirs: how much.
static func hand_over(state: GameStateScript) -> int:
	var gold := _pay("bag", state)
	_put("brought", int(state.settlement.takings.get("brought", 0)) + signi(gold), state)
	return gold


## Taken off the mat: how much.
static func take(state: GameStateScript) -> int:
	return _pay("mat", state)


static func _pay(from: String, state: GameStateScript) -> int:
	var gold := int(state.settlement.takings.get(from, 0))
	if gold > 0:
		_put(from, 0, state)
		state.pack.gold += gold
		state.pack_changed()
	return gold


static func _put(what: String, much: int, state: GameStateScript) -> void:
	state.settlement.takings[what] = much
	state.mark_dirty()


## What she says as she holds out `gold`: never the same two mornings running, after a
## week mostly the number, and something else of her own once THE coin is found. A sum
## one short of a round one is more than she can let pass.
static func line(gold: int, state: GameStateScript) -> String:
	var said := _said()
	if gold == 0:
		return said["nothing"]
	var turn := int(state.settlement.takings.get("brought", 0))
	var found := state.has_seen(Npcs.said_id("coin_found"))
	if gold % 10 == 9 and turn % 2 == 1:
		return Text.sum(said["found_short" if found else "short"], gold)
	var mostly := turn >= WEEK and turn % 4 != 0
	var lines: Array = said["later" if mostly else "found" if found else "lines"]
	@warning_ignore("integer_division")
	return Text.sum(lines[(turn if mostly or turn < WEEK else turn / 4) % lines.size()], gold)


## What is written on the purse that lies there: hers, or the village's `share` with it.
static func label(share: int, state: GameStateScript) -> String:
	if mat(state) == 0:
		return Share.label(state)
	var labels: Array = _said()["labels"]
	return Text.sum(labels[Gathering.day_of(state.world.steps) % labels.size()] if share == 0 else _said()["both"], mat(state) + share)
