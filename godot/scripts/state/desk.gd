class_name Desk
extends RefCounted
## areas: town story rooms +town_hall
## The desk beside the mayor's, the right hand's own (Standing's `quarrels`):
## desk.json. Some mornings two people wait at it with a quarrel too small for a
## mayor, who is always very busy just then; either answer leaves something one sees
## in the village (Yards.RULINGS). The morning nobody comes to hear them they go
## home, and are back another time: none is lost. The story ledger keeps each answer
## ("desk:bucket:own"), the house's record the day of the last.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const HEARD := "desk"
const PIECE := "desk_small"
## What those who wait go by in the hall.
const PREFIX := "desk_"


static func data() -> Dictionary:
	return Text.doc("desk")


static func key(case_id: String, option: String) -> String:
	return "desk:%s:%s" % [case_id, option]


## Every answer there is, by its key.
static func answers() -> Array[String]:
	var out: Array[String] = []
	for case: Dictionary in data()["cases"]:
		for option: Dictionary in case["options"]:
			out.append(key(case["id"], option["id"]))
	return out


## Those given.
static func rulings(seen: Array[String]) -> Array[String]:
	return answers().filter(func(ruling: String) -> bool: return ruling in seen)


## What they have laid out in the village now: one put right since is taken in again.
static func laid(state: GameStateScript) -> Array[String]:
	return Pebbles.still(rulings(state.progression.story_seen), state)


## Who waits at it now, their whole case; {} for nobody. The first is there the
## day the desk is, then every other morning.
static func waiting(state: GameStateScript) -> Dictionary:
	if not Standing.may("quarrels", state.progression, state.settlement) or state.progression.prologue != Prologue.DONE or state.progression.bells != Bells.NONE:
		return {}
	var given := rulings(state.progression.story_seen)
	var today := Gathering.day_of(state.world.steps)
	var hour := DayNight.minute_of(state.world.steps) / 60.0
	# One thing at a time: a morning at court is the crown's alone.
	if not Court.waiting(state).is_empty() or int(state.settlement.house.get(Court.HEARD, -1)) == today:
		return {}
	if hour < float(data()["from"]) or hour >= float(data()["first" if given.is_empty() else "to"]) or (not given.is_empty() and (today % 2 == 1 or today - int(state.settlement.house.get(HEARD, -2)) < 2)):
		return {}
	for case: Dictionary in data()["cases"]:
		if not given.any(func(ruling: String) -> bool: return ruling.get_slice(":", 1) == case["id"]):
			return case
	return {}


## Heard, and answered: kept, and the village's latest news.
static func rule(state: GameStateScript, case_id: String, option: String) -> void:
	state.mark_seen(key(case_id, option))
	Thanks.teach("quarrel", state)
	state.settlement.house[HEARD] = Gathering.day_of(state.world.steps)
	state.last_deed = {"kind": "desk", "of": "%s:%s" % [case_id, option]}
	Pebbles.did(key(case_id, option), state)
	state.pack.earn(int(Catalog.one(Catalog.one(data()["cases"], case_id)["options"], option).get("gold", 0)))
	state.pack_changed()
	state.mark_dirty()


## Its two, before the desk and turned on each other, as Folk stands a villager.
static func about(state: GameStateScript) -> Array:
	var case := waiting(state)
	if case.is_empty():
		return []
	return range(2).map(func(which: int) -> Dictionary:
		var who := Npcs.by_id(case["who"][which], [])
		return (data()["mine" if which == 0 else "yours"] as Dictionary).merged({
			"id": PREFIX + String(who["id"]), "who": who["id"], "mapId": RoomArt.TOWN_HALL, "wander": false, "waits": true,
			"name": who["name"], "sprite": who["sprite"], "lines": [data()["aside"][which]],
		}))


## `folk` of `map_id` while they wait: in the hall the two of them, and the mayor
## behind his ledger; not about the village meanwhile, but for a counter in the open.
static func placed(folk: Array, map_id: String, state: GameStateScript) -> Array:
	if map_id not in ["town", RoomArt.TOWN_HALL]:
		return folk
	var here := about(state)
	if here.is_empty():
		return folk
	if map_id == "town":
		var gone := here.map(func(who: Dictionary) -> String: return who["who"])
		return folk.filter(func(who: Dictionary) -> bool: return who["id"] not in gone or who["id"] in Court.KEPT)
	return folk.map(func(who: Dictionary) -> Dictionary: return who.merged({"lines": data()["busy"]}, true) if who["id"] == "mayor" else who) + here
