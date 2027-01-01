class_name Hessa
## areas: town story quest rooms combat
## Old Hessa's tale (assets/data/tale_hessa.json), the rules of what got out of its
## jar: who is cross in the beat now (`cross`), which of them it sits on, whom the
## arrow seeks; and, once the tale is told, the hero's own jar: what felled them
## last, put down for a day, and its kind is hit a little harder. Pure, over the
## tale's own small facts (Tales.keep): `calm`, `asked` and `seek` of the beat now,
## `felled`, and `jar` {kind, day}.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const ID := "hessa"
const CELLAR := "town_cellar"
## What a grudge put down is worth against its kind, until the morning.
const LIGHTER := 0.1

## From when to when he calls, in minutes.
const CALLS := [8 * 60, 11 * 60]
## And where he sits with her.
const BESIDE := Vector2i(9, 6)


static func cross(state: GameStateScript) -> Array:
	return Tales.beat(ID, state).get("cross", [])


## Who of them still has the grey on them: {} for somebody who isn't cross.
static func sulks(npc_id: String, state: GameStateScript) -> Dictionary:
	return {} if npc_id in Tales.kept(ID, "calm", state, []) else Catalog.one(cross(state), npc_id)


## `npc_id` heard, and told it isn't theirs (`told`) or nodded at. True when it was
## the grudge's own carrier who was told: it has let go of them, and is off to the
## next beat's.
static func answer(npc_id: String, told: bool, state: GameStateScript) -> bool:
	var who := sulks(npc_id, state)
	if who.is_empty():
		return false
	if told and who.has("carries"):
		Tales.go_on(ID, state)
		_begin(state)
		return true
	# A nod is all that anybody with a grudge of their own wants.
	if not told and not who.has("carries"):
		Tales.keep(ID, "calm", Tales.kept(ID, "calm", state, []) + [npc_id], state)
	Tales.keep(ID, "asked", Tales.kept(ID, "asked", state, []) + [npc_id], state)
	seek(state)
	return false


static func _begin(state: GameStateScript) -> void:
	for fact: String in ["calm", "asked"]:
		Tales.keep(ID, fact, [], state)
	seek(state)


## Whom the arrow leads to (Tales.lead): the next of them not heard, then the next
## still cross; nobody in the other beats.
static func seek(state: GameStateScript) -> void:
	var left := cross(state).map(func(who: Dictionary) -> String: return who["id"]).filter(func(id: String) -> bool: return not sulks(id, state).is_empty())
	var unheard := left.filter(func(id: String) -> bool: return id not in Tales.kept(ID, "asked", state, []))
	Tales.keep(ID, "seek", "" if left.is_empty() else (left if unheard.is_empty() else unheard)[0], state)


## Whether it has settled on the hero: from the last it was told off to its going.
static func on_hero(state: GameStateScript) -> bool:
	return Tales.beat(ID, state).get("id", "") in ["name", "cloth", "back", "steps"]


## Whether the rug by the shrine is rolled back.
static func open(state: GameStateScript) -> bool:
	return Tales.offered(state) == ID or Tales.begun(ID, state)


## Whether the red bucket is still under its cloth.
static func covered(state: GameStateScript) -> bool:
	return not Tales.told(ID, state) and Tales.beat(ID, state).get("id", "") not in ["back", "steps"]


## Old Tomas up at her shrine, the whole of the day he has his bucket back, then every
## other morning: {cell, face} as School.lesson's, {} for anybody else or any other hour.
static func visit(npc_id: String, state: GameStateScript) -> Dictionary:
	if npc_id != "settler_tomas" or not Tales.told(ID, state):
		return {}
	var minute := DayNight.minute_of(state.world.steps)
	var calls := Gathering.day_of(state.world.steps) % 2 == 1 and minute >= CALLS[0] and minute < CALLS[1]
	return {"cell": BESIDE, "face": "left"} if calls or Tales.told_today(ID, state) else {}


# --- The hero's own jar -----------------------------------------------------------

## The hero fell to one of `kind`.
static func felled(kind: String, state: GameStateScript) -> void:
	if not Bestiary.monster(kind).is_empty():
		Tales.keep(ID, "felled", kind, state)


## What felled the hero last, "" for nothing: before the tale kept count, whoever
## still holds their gold.
static func last_fall(state: GameStateScript) -> String:
	return Tales.kept(ID, "felled", state, state.spoils.grudge().get("kind", ""))


## The kind put down today, "" for none.
static func put_down(state: GameStateScript) -> String:
	var jar: Dictionary = Tales.kept(ID, "jar", state, {})
	return jar.get("kind", "") if int(jar.get("day", -1)) == Gathering.day_of(state.world.steps) else ""


static func put(state: GameStateScript) -> void:
	Tales.keep(ID, "jar", {"kind": last_fall(state), "day": Gathering.day_of(state.world.steps)}, state)


## What a blow on one of `kind` is multiplied by.
static func against(kind: String, state: GameStateScript) -> float:
	return 1.0 + LIGHTER if kind != "" and kind == put_down(state) else 1.0
