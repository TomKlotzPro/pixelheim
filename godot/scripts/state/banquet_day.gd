class_name BanquetDay
extends RefCounted
## areas: town story rooms +castle_kitchen* +town_house*
## The day round a banquet (Banquet): the castle's kitchen, busy from the morning
## until the hall's doors open and at the washing-up until ten the next day; the
## word a few of the village have about it, once it is signed for and the day
## after; and the plate kept on the kitchen's table for whoever never came. Who
## is there and what they say is banquet.json's.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const KITCHEN := "castle_kitchen"
const COOKING := "cooking"
const WASHING := "washing"
## The minutes of the day the first dish is ready by, the last one, and the last
## plate is dry.
const FIRST := 10 * 60
const READY := 17 * 60
const DRY := 10 * 60


## What the kitchen is at now: COOKING, WASHING, or "" for its everyday self.
static func work(state: GameStateScript) -> String:
	var minute := DayNight.minute_of(state.world.steps)
	var next := Banquet.coming(state)
	if not next.is_empty():
		return COOKING if next["day"] == Banquet.today(state) and minute >= DayNight.MORNING_MINUTE and minute < Banquet.FROM else ""
	var last := Banquet.last(state)
	if last.is_empty() or not Banquet.over(last["day"], state):
		return ""
	return WASHING if state.world.steps < (int(last["day"]) + 1) * DayNight.DAY_CYCLE_STEPS + DRY - DayNight.MORNING_MINUTE else ""


## The dishes ready on its table by now, by name.
static func dishes(state: GameStateScript) -> Array:
	if work(state) != COOKING:
		return []
	var all: Array = Banquet.coming(state)["menu"]["dishes"]
	return all.slice(0, clampi(ceili(all.size() * float(DayNight.minute_of(state.world.steps) - FIRST) / (READY - FIRST)), 0, all.size()))


## Who has a hand in it now, as Folk stands a villager: those who live in the
## village by now, whom no lead of the hero's waits on, and who aren't before the
## throne (Court) nor laying the hall (`laying`, BanquetHall.HANDS).
static func hands(state: GameStateScript) -> Array:
	var now := work(state)
	if now == "":
		return []
	var asked: Array = Banquet.data()["washing"] if now == WASHING else Banquet.coming(state)["menu"]["hands"] + [Banquet.data()["taster"]]
	var away := Evenings.waited_on(state.progression, state.settlement, state.pack.items, state.world.discovered, state.post)
	away.append_array(Court.about(state).map(func(one: Dictionary) -> String: return one["who"]))
	if not Banquet.laid(state).is_empty():
		away.append_array(Banquet.data()["laying"])
	return asked.filter(func(hand: Dictionary) -> bool: return Banquet.lives_here(hand["who"], state) and hand["who"] not in away).map(func(hand: Dictionary) -> Dictionary:
		var known := Npcs.by_id(hand["who"], state.settlement.settlers)
		return {
			"id": "kitchen_" + String(hand["who"]), "who": hand["who"], "mapId": KITCHEN, "x": int(hand["x"]), "y": int(hand["y"]), "face": hand["face"], "counter": hand.get("counter", []),
			"wander": false, "name": known["name"], "sprite": known["sprite"], "lines": [hand["says"]],
		})


## `folk` of `map_id` with those: in the kitchen and nowhere else but at a
## counter in one of the village's rooms (Court.placed).
static func placed(folk: Array, map_id: String, state: GameStateScript) -> Array:
	var here := hands(state)
	if here.is_empty() or map_id.begins_with("town_"):
		return folk
	# By name too, as WaysideMoments.placed: a healed lamp's visitor has another id.
	var gone := here.map(func(who: Dictionary) -> String: return who["who"]) + here.map(func(who: Dictionary) -> String: return who["name"])
	return folk.filter(func(who: Dictionary) -> bool: return who["id"] not in gone and who.get("name", "") not in gone) + (here if map_id == KITCHEN else [])


## What the villager `id` has to say of the one signed for, or of last night's:
## {"line", "key"}, {} for nothing.
static func word(id: String, state: GameStateScript) -> Dictionary:
	var about := Banquet.coming(state)
	var of := "before"
	if about.is_empty():
		about = Banquet.last(state)
		of = "missed" if about.has("plate") else "after"
		if about.is_empty() or int(about["day"]) + 1 != Banquet.today(state):
			return {}
	var line: String = Banquet.data()["talk"][of].get(id, "")
	return {} if line == "" else {"line": line, "key": "banquet_%s_%s_%d" % [of, id, about["day"]]}
