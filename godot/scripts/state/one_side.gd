class_name OneSide
## areas: story town trade travel rooms night
## What one only has on one side of what people say of the hero (Pebbles.side), each once
## (one_side.json): whom they love is given the key of the village, and it opens a door
## nobody has ever seen open; whom they fear Rook shows his back room, where one evening
## a crate waits to be carried past a lantern; whom nobody can make out Nell follows
## about for a day, with a notebook. Pure.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## What the story's ledger keeps of each.
const KEY := "one_side:key"
const EGG := "one_side:egg"
const ROOK := "one_side:rook"
const CRATE := "one_side:crate"
const NELL := "one_side:nell"
const GOOSE := "town_goose"
const BACK := "home_back_room"
## So many pebbles of each colour, and as many either way, before nobody can make one out.
const MIXED := 3
## The lantern's light: how wide on the ground, and as near as he hears somebody by.
const POOL := 30.0
const HEARS := 15.0


static func data() -> Dictionary:
	return Text.doc("one_side")


static func key_due(state: GameStateScript) -> bool:
	return Pebbles.side(state) == 2 and not state.has_seen(KEY)


## Whether there is a back room today: it isn't there for anybody they don't fear.
static func back_room(state: GameStateScript) -> bool:
	return Pebbles.side(state) == -2


## Whether the crate is to go out now: once, after dark, on a back with nothing on it.
static func crate_goes(state: GameStateScript) -> bool:
	return crate_waits(state) and Crowd.about(data()["rook"]["crate"], DayNight.minute_of(state.world.steps)) and Loads.on_back(state.post) == ""


static func crate_waits(state: GameStateScript) -> bool:
	return not state.has_seen(CRATE)


## Whether the hero at `hero` is seen by who stands at `at`, their lantern's light on the
## ground round `pool`.
static func sees(at: Vector2, pool: Vector2, hero: Vector2) -> bool:
	return hero.distance_to(pool) < POOL or hero.distance_to(at) < HEARS


## How many pebbles are white, and how many still black.
static func tally(state: GameStateScript) -> Array[int]:
	var all := Pebbles.all(state)
	return [all.filter(func(one: Dictionary) -> bool: return one["colour"] == Pebbles.WHITE).size(), all.filter(func(one: Dictionary) -> bool: return one["colour"] == Pebbles.BLACK).size()]


static func nell_due(state: GameStateScript) -> bool:
	return Pebbles.side(state) == 0 and tally(state).min() >= MIXED and not state.has_seen(NELL)


## What of it stands in the village (Yards.RULINGS).
static func laid(state: GameStateScript) -> Array[String]:
	var out: Array[String] = []
	if state.has_seen(NELL):
		out.append(NELL)
	return out
