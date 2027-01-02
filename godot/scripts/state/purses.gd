class_name Purses
extends RefCounted
## areas: travel story
## Now and then a purse lies by a road with a name on it (purses.json), one in each region
## till it is found. The hero leaves it there, keeps what is in it, or puts it by for whoever
## lost it and hands it back, and they say how they'd lost it. The ledger has one put by
## (`purse:<id>:carried`), the pebble what came of it; features/purses plays it.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## What becomes of one.
const CARRIED := "carried"
const KEPT := "kept"
const BACK := "back"
const SEED := 1027


static func data() -> Dictionary:
	return Text.doc("purses")


static func one(id: String) -> Dictionary:
	return Catalog.one(data()["purses"], id)


static func key(id: String, way: String) -> String:
	return "purse:%s:%s" % [id, way]


## KEPT, BACK, CARRIED, or "" for one nobody has picked up.
static func done(id: String, state: GameStateScript) -> String:
	for way: String in [KEPT, BACK]:
		if state.progression.pebbles.has(key(id, way)):
			return way
	return CARRIED if state.has_seen(key(id, CARRIED)) else ""


## The purse that lies on `map_id` today, {} for none; `asked`, whatever the day.
static func lies(map_id: String, state: GameStateScript, asked := "") -> Dictionary:
	for purse: Dictionary in data()["purses"]:
		if purse["mapId"] == map_id and done(purse["id"], state) == "":
			var today := Gathering.day_of(state.world.steps)
			if purse["id"] == asked or posmod(hash([SEED, today, map_id]), int(data()["oneIn"])) == 0:
				return purse
	return {}


static func keep(id: String, state: GameStateScript) -> void:
	state.pack.gold += int(one(id)["gold"])
	state.pack_changed()
	Pebbles.did(key(id, KEPT), state)


static func give_back(id: String, state: GameStateScript) -> void:
	Pebbles.did(key(id, BACK), state)
	Thanks.give("purse", state, 1, id)


## Those put by, as the journal says it (Needs).
static func needs(state: GameStateScript) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for purse: Dictionary in data()["purses"]:
		if done(purse["id"], state) == CARRIED:
			var who := String(Npcs.by_id(purse["of"], [])["name"])
			out.append({"id": "purse:" + String(purse["id"]), "kind": "purse", "who": purse["of"], "says": data()["says"] % who, "pays": 0, "worth": Needs.worth("purse"), "taken": true})
	return out
