class_name Renown
extends RefCounted
## areas: combat field story
## What the hero's name does out on the roads, once people love or fear them (Pebbles.side):
## a foe that can talk, well under somebody feared, runs at the sight of them, one in two,
## and its purse with it (EnemyFlight.cowed); and now and then somebody a loved hero once
## freed or carried for throws a stone at their foe (features/renown). Words and numbers:
## renown.json.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## Mixed into the day's roll for the stone.
const SEED := 728
## What it takes to frighten each foe, for the harness (--nerve); under 0, each has its own.
static var asked_nerve := -1.0


static func data() -> Dictionary:
	return Text.doc("renown")


## Whether the hero's name alone puts `fighter` to flight, `nerve` its own, 0 to 1.
static func cows(fighter: Dictionary, nerve: float, state: GameStateScript) -> bool:
	var fear: Dictionary = data()["fear"]
	var counts := Bestiary.level_of(fighter) + (int(Packs.rules()["fleeEliteLevels"]) if fighter["elite"] else 0)
	return Mercy.talks(fighter["id"]) and state.hero.level - counts >= int(fear["levels"]) \
			and (nerve if asked_nerve < 0.0 else asked_nerve) < float(fear["odds"]) and Pebbles.side(state) == -2


## Whether somebody comes by with a stone on day `day`.
static func stone_day(day: int) -> bool:
	return posmod(hash([SEED, day]), int(data()["stone"]["days"])) == 0


## Who would throw one on `map_id` for this hero: nobody where they live, whom one sees there.
static func friends(map_id: String, state: GameStateScript) -> Array:
	if Pebbles.side(state) < 2:
		return []
	return data()["stone"]["throws"].filter(func(row: Dictionary) -> bool: return owes(row, state) and Npcs.by_id(row["who"], []).get("mapId", "") != map_id)


## Brought home, let go, or carried for.
static func owes(row: Dictionary, state: GameStateScript) -> bool:
	if row.has("load"):
		return state.post.loads.get("stands", {}).has(row["load"])
	return row["who"] in state.settlement.settlers or Mercy.done(String(row["who"]).trim_prefix("mercy_"), state) == Mercy.GO
