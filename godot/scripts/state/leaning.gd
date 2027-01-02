class_name Leaning
extends RefCounted
## areas: trade town story
## Leaning on a counter, for who dares (leaning.json): its keeper's prices come down by a
## third that day, and it is a black pebble. The day after, the counter is shut and a
## note says why, or a cousin has come, twice as large, for as long as it isn't put
## right. Nobody is leaned on twice. All of it is read off the day the pebble was laid.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const COUSIN := "lean_cousin"
const COUSIN_LOOK := "pit_big"


static func data() -> Dictionary:
	return Text.doc("leaning")


static func of(shop_id: String) -> Dictionary:
	return Catalog.one(data()["counters"], shop_id, "shop")


## How it stands with the keeper of `shop_id`: "" never leaned on, "down" the day it was
## done, "shut" the day after where there's a note, "after" from then on, "right" once it
## has been put right.
static func stands(shop_id: String, state: GameStateScript) -> String:
	var row := of(shop_id)
	var laid: Dictionary = state.progression.pebbles.get(row.get("deed", ""), {})
	if laid.is_empty():
		return ""
	if laid.has("righted"):
		return "right"
	var days := Gathering.day_of(state.world.steps) - int(laid["day"])
	return "down" if days <= 0 else "shut" if days == 1 and row.has("note") else "after"


## `price` at the counter `shop_id` today.
static func price(shop_id: String, price_there: int, state: GameStateScript) -> int:
	return roundi(price_there * (1.0 - float(data()["off"]))) if stands(shop_id, state) == "down" else price_there


## Whoever keeps a counter that `stands` so on map `map_id`, by the cell they keep.
static func here(map_id: String, stands_so: String, state: GameStateScript) -> Dictionary[Vector2i, Dictionary]:
	var out: Dictionary[Vector2i, Dictionary] = {}
	for row: Dictionary in data()["counters"]:
		if stands(row["shop"], state) == stands_so:
			var keeper := Npcs.standing(Npcs.by_id(row["who"], []), Town.done_projects(state.settlement))
			if keeper["mapId"] == map_id:
				out[Vector2i(int(keeper["x"]), int(keeper["y"]))] = row
	return out


## The folk of a map as it has them: whoever's counter is shut has gone, and a cousin
## stands by who sent for one.
static func placed(folk: Array, map_id: String, state: GameStateScript) -> Array:
	var gone := here(map_id, "shut", state).values().map(func(row: Dictionary) -> String: return row["who"])
	var out := folk.filter(func(who: Dictionary) -> bool: return who["id"] not in gone)
	var by := here(map_id, "after", state)
	for cell in by:
		if by[cell].has("cousin"):
			var cousin: Dictionary = by[cell]["cousin"]
			out.append({"id": COUSIN, "name": cousin["name"], "line": cousin["line"], "sprite": COUSIN_LOOK, "mapId": map_id,
				"x": cell.x + int(cousin["side"][0]), "y": cell.y + int(cousin["side"][1]), "wander": false})
	return out
