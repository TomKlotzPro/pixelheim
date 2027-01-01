class_name BackPay
extends RefCounted
## areas: town story rooms
## Fenwick's tale of the seven envelopes (Tales, assets/data/tale_back_pay.json), its
## rules: which are still in the bag, whose thing hangs in which house, what an
## envelope held out there comes to, and the evening the roll is called again. What is
## seen of it is features/tale_back_pay/. Kept with the tale: `done` (the ids of those
## handed over, in their order), `called` (the day of the last roll call).

const GameStateScript := preload("res://scripts/state/game_state.gd")
const ID := "back_pay"
## The four coppers Dunn owed, kept by the hero (Pebbles).
const COPPERS := "back_pay:coppers"
## The houses are up, and somebody comes to the door, between these hours.
const UP := [6, 22]
## The stone in Greyhold's yard: the cells it covers.
const FORT := "greyhold"
const STONE: Array[Vector2i] = [Vector2i(30, 14), Vector2i(31, 14), Vector2i(32, 14), Vector2i(33, 14)]
## Between its walls.
const YARD := Rect2i(24, 4, 27, 23)
## Each winter, the evening after the feast, and its hours.
const ROLL_DAY := Almanac.FEAST_DAY + 1
const DUSK := [18, 24]


static func data() -> Dictionary:
	return Tales.by_id(ID)


static func letters() -> Array:
	return data()["letters"]


static func letter(id: String) -> Dictionary:
	return Catalog.one(letters(), id)


## Whose thing is in the house `map_id`, {} for nobody's.
static func at_home(map_id: String) -> Dictionary:
	return Catalog.one(letters(), map_id, "home")


static func delivered(id: String, state: GameStateScript) -> bool:
	return Tales.told(ID, state) or id in Tales.kept(ID, "done", state, [])


## Those still in the bag, in the order they lay in the chest; none before Fenwick
## has handed them over.
static func bag(state: GameStateScript) -> Array:
	if Tales.beat(ID, state).get("id", "") != "letters":
		return []
	return letters().filter(func(one: Dictionary) -> bool: return not delivered(one["id"], state))


## Envelope `id` is theirs: handed over once. True when it was the last.
static func deliver(id: String, state: GameStateScript) -> bool:
	if not bag(state).any(func(one: Dictionary) -> bool: return one["id"] == id):
		return false
	Tales.keep(ID, "done", Tales.kept(ID, "done", state, []) + [id], state)
	state.mark_seen("%s%s:%s" % [Tales.KEY, ID, id])
	if not bag(state).is_empty():
		return false
	Tales.go_on(ID, state)
	return true


## Whether the stone stands in the yard, and how many lamps are on its step.
static func stands(state: GameStateScript) -> bool:
	return Tales.told(ID, state) or Tales.beat(ID, state).get("id", "") == "wall"


static func lamps(state: GameStateScript) -> int:
	return letters().size() if Tales.told(ID, state) else 0


## Whether tonight is the winter's roll call, not called yet.
static func again(state: GameStateScript) -> bool:
	var day := Gathering.day_of(state.world.steps)
	return Tales.told(ID, state) and Almanac.season(day) == "winter" and Almanac.day_in(day) == ROLL_DAY \
			and Crowd.about({"hours": DUSK}, DayNight.minute_of(state.world.steps)) and int(Tales.kept(ID, "called", state, -1)) != day


## Whether the pack of `spawn` leaves the yard to the living: from the last letter till
## the roll is called, and the evening it is each winter.
static func keeps_off(spawn: Dictionary, state: GameStateScript) -> bool:
	return spawn.get("mapId", "") == FORT and YARD.has_point(Vector2i(int(spawn["x"]), int(spawn["y"]))) and (Tales.beat(ID, state).get("id", "") == "wall" or again(state))
