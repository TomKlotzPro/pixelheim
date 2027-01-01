class_name SniktDinner
extends RefCounted
## areas: town story rooms night
## Snikt comes to dinner (assets/data/tale_dinner.json): what he has been taught,
## when Sela's long table is laid for him - the evening he comes, then every
## seventh - and who sits at it. Saved in the tale's own facts: `taught` {lesson:
## way}, `next` the lesson asked since, `new` the one he hasn't done at table yet,
## `biscuit` the week whose biscuit was eaten.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const ID := "dinner"
const WHO := "mines_snikt"
const INN := "town_inn"
## What a guest's id begins with, their own behind it.
const GUEST := "dinner_"
## The evenings he comes: so many days apart, between these hours.
const EVERY := 7
const HOURS := [17, 23]
## Who sits behind the table, from its left, in the room's pixels; the hero on
## his left hand. Ana has the end.
const PLACES := {"smith": 201, "elder": 222, "mayor": 243, WHO: 264, "": 285, "kid_pip": 306, "villager_bram": 327}
const ROW := 106
const END := {"who": "villager_ana", "at": Vector2(358, 117), "face": "left"}
## What of the room the evening takes: whoever else is there goes elsewhere.
const TAKEN := Rect2i(9, 4, 13, 6)
const DOORSTEP := Vector2i(8, 9)
## Where he waits at dusk, and past the inn's door, so that the hero is before it.
const GATE := Vector2i(41, 4)
const STEP := Vector2i(51, 11)


static func words() -> Dictionary:
	return Tales.by_id(ID)


static func lessons() -> Array:
	return words()["lessons"]


static func taught(state: GameStateScript) -> Dictionary:
	return Tales.kept(ID, "taught", state, {})


## The way he was taught at `lesson`; the first of its ways for one he never was.
static func way(lesson: Dictionary, state: GameStateScript) -> Dictionary:
	var found := Catalog.one(lesson["ways"], taught(state).get(lesson["id"], ""))
	return found if not found.is_empty() else lesson["ways"][0]


## What he asks next, {} for nothing: the five in their order, then once the tale
## is told one at a time, round again, each after he has done the last at table.
static func asks(state: GameStateScript) -> Dictionary:
	if Tales.at(ID, "lessons", state):
		for lesson: Dictionary in lessons():
			if not taught(state).has(lesson["id"]):
				return lesson
		return {}
	if not Tales.told(ID, state) or Tales.kept(ID, "new", state, "") != "":
		return {}
	return lessons()[int(Tales.kept(ID, "next", state, 0)) % lessons().size()]


## `lesson` answered with its way `way_id`; the last of the five sends him off to
## wash, as far as anybody knows.
static func teach(lesson: Dictionary, way_id: String, state: GameStateScript) -> void:
	Tales.keep(ID, "taught", taught(state).merged({lesson["id"]: way_id}, true), state)
	if Tales.told(ID, state):
		Tales.keep(ID, "new", lesson["id"], state)
		Tales.keep(ID, "next", int(Tales.kept(ID, "next", state, 0)) + 1, state)
	elif asks(state).is_empty():
		Tales.go_on(ID, state)


# --- The evenings ------------------------------------------------------------------

## The days since he first came, -1 before.
static func since(state: GameStateScript) -> int:
	if not Tales.told(ID, state):
		return -1
	return Gathering.day_of(state.world.steps) - int(state.settlement.tales.get(ID, {}).get("day", 0))


## Whether tonight is one of his evenings at the inn, and has begun.
static func laid_now(state: GameStateScript) -> bool:
	if state.progression.bells != Bells.NONE:
		return false
	if Tales.at(ID, "dinner", state):
		return true
	return since(state) >= 0 and since(state) % EVERY == 0 and Crowd.about({"hours": HOURS}, DayNight.minute_of(state.world.steps))


## What the inn has for it, laid out as the house's improvements are (RoomArt.plan).
static func laid(map_id: String, state: GameStateScript) -> Dictionary:
	if map_id != INN:
		return {}
	var out := {}
	if laid_now(state):
		out["dinner"] = 1
	if Tales.told(ID, state):
		out["spoons"] = 1
		# His own behind the long table; no chair of his yet on the first evening.
		if not out.has("dinner") or since(state) > 0:
			out["snikt_chair"] = 2 if out.has("dinner") else 1
	return out


## Whether there is something to see as the hero comes in: the tale's own dinner,
## or what he learnt since.
static func plays(state: GameStateScript) -> bool:
	return laid_now(state) and (Tales.at(ID, "dinner", state) or Tales.kept(ID, "new", state, "") != "")


## `folk` of `map_id` today: at his evening those who dine are at the inn and
## nowhere else; at dusk he is at the gate, then on the inn's step, not at his rock.
static func placed(folk: Array, map_id: String, state: GameStateScript) -> Array:
	var where := waits(state)
	var out := folk
	if laid_now(state):
		var here := guests(state)
		var gone := here.map(func(who: Dictionary) -> String: return who["who"])
		if not map_id.begins_with("town_") or map_id == INN:
			out = out.filter(func(who: Dictionary) -> bool: return who["id"] not in gone)
		if map_id == INN:
			out = out.filter(func(who: Dictionary) -> bool: return who["id"] == "innkeeper" or not TAKEN.has_point(Vector2i(int(who["x"]), int(who["y"]))))
			out = out + here
	elif where == Npc.NOWHERE:
		return folk
	out = out.filter(func(who: Dictionary) -> bool: return who["id"] != WHO)
	if map_id == "town" and where != Npc.NOWHERE:
		out.append(_him().merged({"mapId": "town", "x": where.x, "y": where.y, "face": "down", "wander": false}, true))
	return out


## Where in the village he waits for the hero now, Npc.NOWHERE for not there.
static func waits(state: GameStateScript) -> Vector2i:
	if Tales.at(ID, "gate", state) or Tales.at(ID, "road", state):
		return GATE
	return STEP if Tales.at(ID, "dinner", state) else Npc.NOWHERE


static func _him() -> Dictionary:
	return Npcs.by_id(WHO, [])


## Everybody at the table, as Folk stands a villager.
static func guests(state: GameStateScript) -> Array:
	var out: Array = []
	for id: String in PLACES:
		if id != "":
			out.append(_one(id, state).merged(BanquetHall.at_place(place(id))))
	out.append(_one(END["who"], state).merged(BanquetHall.at_place({"at": END["at"], "face": END["face"], "cell": Packs.cell_of(END["at"]), "counter": []})))
	if plays(state):
		for one: Dictionary in out:
			if one["who"] == WHO:
				# Outside still: DinnerScene has him in.
				for key: String in ["seat", "rise", "pose", "counter"]:
					one.erase(key)
				one.merge({"x": DOORSTEP.x, "y": DOORSTEP.y, "face": "up", "outside": true}, true)
	return out


## The place of `id` behind the table, as BanquetHall.places has them.
static func place(id: String) -> Dictionary:
	var cell := Vector2i(int(PLACES[id]) / 16, 6)
	return {"at": Vector2(PLACES[id], ROW), "face": "down", "cell": cell, "counter": [[cell.x, cell.y + 1]]}


static func _one(id: String, state: GameStateScript) -> Dictionary:
	var known := Npcs.by_id(id, state.settlement.settlers, Town.done_projects(state.settlement))
	return {"id": GUEST + id, "who": id, "mapId": INN, "wander": false, "name": known["name"], "sprite": known["sprite"],
		"lines": [words()["says"]["snikt" if id == WHO else id]]}
