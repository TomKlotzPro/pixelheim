class_name Trades
extends Object
## areas: trade save
## The trades (Tom: "too simple beside the rest of the game"): somebody who teaches
## it, a gesture of one's own, people who use what was made. Whose each is:
## trades.json. One that is `open` has three steps, each given for one fine piece
## made for somebody (a tale's `trade`, Tales), and what it makes is as good as the
## hand was, never drawn by lot; the others still learn by XP (Economy).
## The hero's `jobs` keep it: `level`, which the recipes and the perks read and
## which a step raises, `best` how well each piece was ever made, `finds`.

const GameStateScript := preload("res://scripts/state/game_state.gd")
enum { UNTAUGHT, APPRENTICE, COMPANION, MASTER }
## The level each step stands for.
const LEVELS: Array[int] = [1, 3, 6, 10]
## The level from which a save of before, learnt by XP, stands at each.
const WAS: Array[int] = [1, 2, 4, 8]
## What a hand makes of a piece, by its grade (Afternoons.POOR, GOOD, SUPERB).
const RARITY: Array[String] = ["common", "fine", "epic"]

## The step just given, {} for none: {id, step}, until the notebook has shown its seal (TradesScreen).
static var fresh := {}


static func all() -> Array:
	return Text.doc("trades")["trades"]


static func by_id(id: String) -> Dictionary:
	return Catalog.one(all(), id)


## Whether trade `id` goes by the hand by now.
static func is_open(id: String) -> bool:
	return by_id(id).get("open", false)


static func step(id: String, hero: HeroState) -> int:
	var level := int(hero.jobs.get(id, {}).get("level", 1))
	for at: int in [MASTER, COMPANION, APPRENTICE]:
		if level >= WAS[at]:
			return at
	return UNTAUGHT


static func step_name(at: int) -> String:
	return Text.doc("trades")["steps"][at]


## The plate's words as a step is given (a tale's `trade`).
static func raised(given: Dictionary) -> String:
	return Text.t("%s: %s") % [by_id(given["id"])["name"], step_name(int(given["step"]))]


## Trade `id` raised to step `to`, never lowered.
static func lift(id: String, to: int, hero: HeroState) -> void:
	var job: Dictionary = hero.jobs.get_or_add(id, {"level": 1, "xp": 0})
	job["level"] = maxi(int(job["level"]), LEVELS[to])


## A save's trades as they go now: one opened since is known as well as what it came
## out of (`from`), and one learnt by XP stands at its step, every recipe it could
## make still its own, and what it ever made (`crafted`) was made well.
static func settle(hero: HeroState, crafted := {}) -> void:
	Brewing.settle(hero)
	var was := hero.jobs.duplicate(true)
	for trade: Dictionary in all().filter(func(one: Dictionary) -> bool: return one.get("open", false)):
		var id: String = trade["id"]
		if not hero.jobs.has(id):
			hero.jobs[id] = {"level": 1, "xp": 0}
			for other: String in trade.get("from", []):
				hero.jobs[id]["level"] = maxi(int(hero.jobs[id]["level"]), int(was.get(other, {}).get("level", 1)))
		lift(id, step(id, hero), hero)
		for entry: Dictionary in Economy.recipes():
			if entry["job"]["id"] == id and crafted.has(entry["itemId"]) and best(id, entry["id"], hero) == Afternoons.MISSED:
				keep(id, entry["id"], Afternoons.GOOD, hero)


## What the hand gives a piece of `recipe`, no lot in it (InventoryState.create_gear):
## the stat of the `grip` chosen, then those its stuff lends, and the `bath`'s quirk.
static func picks(recipe: Dictionary, grip := "", bath := "") -> Dictionary:
	var stats: Array = [grip] if grip != "" else []
	for need: String in recipe["needs"]:
		var lent: String = Text.doc("trades")["suits"].get(need, "")
		if lent != "" and lent not in stats:
			stats.append(lent)
	return {"stats": stats, "quirk": bath}


# --- What the hand has made ----------------------------------------------------

## How well `piece` of trade `id` was ever made, Afternoons.MISSED for never: what
## "as last time" makes again with no gesture.
static func best(id: String, piece: String, hero: HeroState) -> int:
	return int(hero.jobs.get(id, {}).get("best", {}).get(piece, Afternoons.MISSED))


static func keep(id: String, piece: String, grade: int, hero: HeroState) -> void:
	if grade <= best(id, piece, hero):
		return
	var job: Dictionary = hero.jobs.get_or_add(id, {"level": 1, "xp": 0})
	job.get_or_add("best", {})[piece] = grade


## What trade `id` came upon (a fern in the rock, a potion nobody asked for),
## written in the notebook; whether it is the first.
static func find(id: String, what: String, hero: HeroState) -> bool:
	var finds: Array = hero.jobs.get_or_add(id, {"level": 1, "xp": 0}).get_or_add("finds", [])
	if what in finds:
		return false
	finds.append(what)
	return true


static func finds(id: String, hero: HeroState) -> Array:
	return hero.jobs.get(id, {}).get("finds", [])


# --- What people know of it ------------------------------------------------------

## What the story ledger calls a thing somebody has told of.
const HEARD := "heard:"


## Whoever knows of something a trade may come upon says so, once, to somebody who is
## learning it (Talks): {line, heard}, {} for nothing.
static func word(npc_id: String, state: GameStateScript) -> Dictionary:
	for trade: Dictionary in all():
		for find_of: Dictionary in trade.get("finds", []):
			if find_of.get("who", "") == npc_id and step(trade["id"], state.hero) > UNTAUGHT and not has_heard(trade["id"], find_of["id"], state) and find_of["id"] not in finds(trade["id"], state.hero):
				return {"line": find_of["said"], "heard": state.mark_seen.bind(HEARD + trade["id"] + ":" + find_of["id"])}
	return {}


static func has_heard(id: String, what: String, state: GameStateScript) -> bool:
	return state.has_seen(HEARD + id + ":" + what)
