class_name Practice
extends RefCounted
## areas: town combat
## The ground one practises on without a foe (Tom: "I'd like to train the hero too without
## having to fight"): an exercise for each way of swinging a weapon, half a minute of it, a few
## a day and never owed. What it teaches is a share of the level one is at (practice.json);
## how each is played is features/practice. The village's ledger keeps the day's (`practice`).

const GameStateScript := preload("res://scripts/state/game_state.gd")


static func rules() -> Dictionary:
	return Text.doc("practice")


static func there(state: GameStateScript) -> bool:
	return state.settlement.town_tier >= int(rules()["age"]) and state.progression.prologue == Prologue.DONE and state.progression.bells == Bells.NONE


## The exercise for a weapon swung as `attack` (Player.art's).
static func kind(attack: String) -> String:
	return rules()["kinds"].get(attack, "straw")


## How many of today's are done.
static func done(state: GameStateScript) -> int:
	var kept := state.settlement.practice
	return int(kept.get("times", 0)) if int(kept.get("day", -1)) == Gathering.day_of(state.world.steps) else 0


static func enough(state: GameStateScript) -> bool:
	return done(state) >= int(rules()["aDay"])


## What one this good teaches at `level`.
static func xp(grade: int, level: int) -> int:
	return roundi(HeroState.xp_to_next_for(level) * float(rules()["pays"][grade]))


## One more done today, this well. What it taught.
static func finish(grade: int, state: GameStateScript) -> int:
	state.settlement.practice = {"day": Gathering.day_of(state.world.steps), "times": done(state) + 1}
	var taught := xp(grade, state.hero.level)
	var line := state.spoils.earn_xp(taught)
	if line != "":
		state.noted.emit([line])
	state.mark_dirty()
	return taught
