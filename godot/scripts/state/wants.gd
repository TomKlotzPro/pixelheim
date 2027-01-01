class_name Wants
extends RefCounted
## areas: trade town
## What each place lacks, and who has it (Tom: "I find it hard to make money other
## than by fighting"): goods bought where they are made and carried where they are
## missed, or found on the way, are paid far over their cost for the first few of the
## day at that place's counter. Which, where and who says so: wants.json. Nothing here
## is rolled: the season, and what the hero did, change what is missed. The village's
## ledger (`wants`) keeps what the hero heard of, how many each place had today, and
## the day it last said thank you.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## The ledger's keys, each followed by a place, and `HEARD` and `HAD` by a thing too.
const HEARD := "heard:"
const HAD := "had:"
const THANKED := "thanked:"
## The day the `HAD` counts are of.
const DAY := "day"


static func places() -> Array:
	return Text.doc("wants")["places"]


static func place(id: String) -> Dictionary:
	return Catalog.one(places(), id)


## The place whose counter `shop_id` is, {} for a shop that is none's.
static func of_shop(shop_id: String) -> Dictionary:
	return Catalog.one(places(), shop_id, "counter")


## What `place_id` lacks today, its two rows: what somebody else makes, what anybody
## can find.
static func lacks(place_id: String, state: GameStateScript) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for of: Array in place(place_id)["lacks"]:
		for row: Dictionary in of:
			if _holds(row["when"], state):
				out.append(row)
				break
	return out


## What the counter `shop_id` sells of its place's own making.
static func makes(shop_id: String, state: GameStateScript) -> Array[String]:
	var out: Array[String] = []
	for row: Dictionary in of_shop(shop_id).get("makes", []):
		if state.progression.prologue == Prologue.DONE and _holds(row["when"], state):
			out.append(row["itemId"])
	return out


static func _holds(all: Array, state: GameStateScript) -> bool:
	var day := Gathering.day_of(state.world.steps)
	return all.all(func(when: Dictionary) -> bool:
		match String(when["kind"]):
			"season":
				return Almanac.season(day) == when["season"]
			"feastNear":
				return Almanac.feast(state.progression, state.settlement, day) != "" or Almanac.feast(state.progression, state.settlement, day + 1) != ""
		return MainQuest.holds(when, state.progression, state.settlement))


# ---- the counter -----------------------------------------------------------------------

## The row that wants `item_id` at the counter `shop_id` today, {} for none: a pike is
## a fish to who is short of fish (the catalogue's `standsFor`).
static func wanted(shop_id: String, item_id: String, state: GameStateScript) -> Dictionary:
	var at := of_shop(shop_id)
	if at.is_empty() or state.progression.prologue != Prologue.DONE:
		return {}
	for row in lacks(at["id"], state):
		if row["itemId"] in [item_id, Catalog.item(item_id).get("standsFor", "")]:
			return row
	return {}


## What one is worth where it is missed.
static func pays(item_id: String) -> int:
	return roundi(int(Catalog.item(item_id)["value"]) * float(Text.doc("wants")["times"]))


## How many more of `item_id` that place takes at that price before the morning.
static func left(place_id: String, item_id: String, state: GameStateScript) -> int:
	return maxi(0, _by_age("few", state) - int(_today(state).get(HAD + place_id + ":" + item_id, 0)))


## So many more of it had there today (less, taken back): the first of the day is a
## thing found for somebody.
static func had(place_id: String, item_id: String, count: int, state: GameStateScript) -> void:
	var kept := state.settlement.wants
	var day := Gathering.day_of(state.world.steps)
	if int(kept.get(DAY, -1)) != day:
		for key: String in kept.keys():
			if key.begins_with(HAD):
				kept.erase(key)
		kept[DAY] = day
	var key := HAD + place_id + ":" + item_id
	kept[key] = maxi(0, int(kept.get(key, 0)) + count)
	if count > 0 and int(kept.get(THANKED + place_id, -1)) != day:
		kept[THANKED + place_id] = day
		Thanks.give("want", state)
	hear(place_id, item_id, state)


## Whether that place was ever brought what it lacked.
static func known_to(place_id: String, state: GameStateScript) -> bool:
	return state.settlement.wants.has(THANKED + place_id)


static func _today(state: GameStateScript) -> Dictionary:
	return state.settlement.wants if int(state.settlement.wants.get(DAY, -1)) == Gathering.day_of(state.world.steps) else {}


# ---- the road --------------------------------------------------------------------------

## How many more of `item_id` the hero can load: the trade's goods are bulky, a few of
## each and no more. Anything else goes by its weight alone.
static func room(item_id: String, state: GameStateScript) -> int:
	return maxi(0, fits(state) - int(state.pack.items.get(item_id, 0))) if is_bulky(item_id) else 99


static func fits(state: GameStateScript) -> int:
	var crate: Dictionary = Text.doc("wants")["crate"]
	return _by_age("fits", state) + (int(crate["fits"]) if _holds(crate["when"], state) else 0)


static func is_bulky(item_id: String) -> bool:
	return Catalog.item(item_id).get("trade", false)


static func _by_age(key: String, state: GameStateScript) -> int:
	return int(Text.doc("wants")[key][clampi(state.settlement.town_tier, 1, Town.MAX_TIER) - 1])


# ---- what the hero knows ---------------------------------------------------------------

## Heard from somebody, or read on the slate: known for good, so that whoever listened
## last winter knows what this one wants.
static func hear(place_id: String, item_id: String, state: GameStateScript) -> void:
	state.settlement.wants[HEARD + place_id + ":" + item_id] = Gathering.day_of(state.world.steps)
	state.mark_dirty()


static func is_heard(place_id: String, item_id: String, state: GameStateScript) -> bool:
	return state.settlement.wants.has(HEARD + place_id + ":" + item_id)


## Of what `place_id` lacks today, what the hero has heard of.
static func known(place_id: String, state: GameStateScript) -> Array[Dictionary]:
	return lacks(place_id, state).filter(func(row: Dictionary) -> bool: return is_heard(place_id, row["itemId"], state))


## The same for the place the map calls `map_id`, the things alone; [] for no place's.
static func on_map(map_id: String, state: GameStateScript) -> Array[String]:
	var out: Array[String] = []
	var at := Catalog.one(places(), map_id, "of")
	if not at.is_empty():
		out.assign(known(at["id"], state).map(func(row: Dictionary) -> String: return row["itemId"]))
	return out


## Whether somebody the hero heard of could use `item_id`: never junk, then.
static func asked_for(item_id: String, state: GameStateScript) -> bool:
	return is_bulky(item_id) or places().any(func(at: Dictionary) -> bool:
		return known(at["id"], state).any(func(row: Dictionary) -> bool: return row["itemId"] == item_id))


## What `npc_id` lets slip of what their place lacks: {place, itemId, line}, {} when
## they have nothing new to say. Each once.
static func word(npc_id: String, state: GameStateScript) -> Dictionary:
	for at: Dictionary in places():
		for row in lacks(at["id"], state):
			if row["who"] == npc_id and not is_heard(at["id"], row["itemId"], state):
				return {"place": at["id"], "itemId": row["itemId"], "line": row["says"]}
	return {}


## What the carters told Odo: a place the hero has heard of lacks something else now.
## The same form, {} for no news; what a season brings back is news again.
static func news(state: GameStateScript) -> Dictionary:
	for at: Dictionary in places():
		if not state.settlement.wants.keys().any(func(key: String) -> bool: return key.begins_with(HEARD + at["id"] + ":")):
			continue
		for row in lacks(at["id"], state):
			var seasonal: bool = row["when"].any(func(when: Dictionary) -> bool: return when["kind"] == "season")
			var heard := int(state.settlement.wants.get(HEARD + at["id"] + ":" + row["itemId"], -1))
			if row.has("news") and (heard < 0 or (seasonal and Gathering.day_of(state.world.steps) - heard > Seasons.DAYS)):
				return {"place": at["id"], "itemId": row["itemId"], "line": row["news"]}
	return {}
