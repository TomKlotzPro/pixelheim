class_name BanquetHall
extends RefCounted
## areas: town rooms story +town_house*
## The castle's hall on the evening of a banquet: who sits where at its three
## tables, what the room has that evening that its own layout doesn't
## (interiors.json's `banquet`) and what is said there (banquet_evening.json).
## When it is held and what is eaten is Banquet's.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## What a guest's id begins with, their own behind it.
const GUEST := "feast_"
## The hero's chair behind the middle of the high table (in the hall's pixels,
## as a figure's node), its cell, the one before it on the steps where they
## stand up to, and the cell of the table before their plate.
const CHAIR := Vector2(312, 106)
const CHAIR_CELL := Vector2i(19, 6)
const BEHIND := Vector2i(19, 5)
const PLATE := Vector2i(19, 7)
## Where the hero comes into the scene, on the carpet inside the door.
const DOORSTEP := Vector2i(19, 18)
## The high table's other places, along it, and the long ones' down the hall:
## the left one's two sides (a, b), then the right one's (c, d).
const HIGH := [249, 270, 291, 333, 354, 375]
const ROWS := [157, 183, 209, 235, 261]
const SIDES := {"a": [243, "right", 14], "b": [288, "left", 17], "c": [336, "right", 21], "d": [381, "left", 24]}
## Whoever has a place of their own: those with something to say to each other
## sit across from each other.
const SITS := {
	"elder": "h2", "mayor": "h3", "innkeeper": "h4", "villager_bram": "h1", "auberon": "h5", "shrine_keeper": "h0",
	"settler_loras": "a0", "perrine": "b0", "kid_pip": "c0", "kid_nell": "d0",
	"villager_ana": "a1", "shopkeeper": "b1", "smith": "c1", "gudrun": "d1",
	"mines_pell": "b2", "greyhold_fenwick": "a2", "guard_odd": "c2", "guard_even": "d2",
	"settler_tomas": "a3", "saltmere_wenna": "b3", "guard_nan": "c3", "guard_john": "d3",
	"osmund": "a4", "prudence": "b4", "greyhold_teo": "c4", "settler_iva": "d4",
}
## Those who bring the dishes in, one each, waiting two by two at the kitchen's
## side as the doors open: the first of these who are there.
const BEARERS := ["innkeeper", "perrine", "guard_john", "villager_ana", "osmund", "gudrun", "settler_tomas", "settler_mira", "hortense", "settler_wren", "smith", "settler_iva"]
const QUEUE := Vector2i(10, 17)
## How many of the small scenes are played, and in how many lots they go round.
const SCENES := 3
const ROUND := 5
## Those who carry things in before the doors open, where each begins.
const HANDS := {"innkeeper": Vector2i(4, 17), "guard_john": Vector2i(9, 17), "perrine": Vector2i(18, 12), "villager_ana": Vector2i(20, 15)}
## Who plays, on the boards by the hearth: two of the town's own, and the bard
## when he isn't at table.
const PLAYERS := [["crowd_player", Vector2i(4, 8), Vector2(0, 2)], ["crowd_player", Vector2i(5, 8), Vector2(8, 5)]]


static func words() -> Dictionary:
	return Text.doc("banquet_evening")


## Whether the hall `map_id` is laid now, what the room lays out for it as the
## house's improvements have theirs (RoomArt.plan).
static func laid(map_id: String, state: GameStateScript) -> Dictionary:
	if not is_laid(map_id, state):
		return {}
	return {"banquet": 1, "banquet_table": 2 if state.has_seen(Crowning.CROWNED) else 1}


static func is_laid(map_id: String, state: GameStateScript) -> bool:
	return map_id == RoomArt.HOME and Crowning.lives_in_castle(state.settlement) and not Banquet.laid(state).is_empty()


## Its doors open, or everybody at table: its candles lit, its music on.
static func on_in(map_id: String, state: GameStateScript) -> bool:
	return is_laid(map_id, state) and (Banquet.due(state) or not Banquet.on(state).is_empty())


## Every place, name -> {at: the node of whoever sits there, face, cell: the one
## the hero talks to them on, counter: over the table}.
static func places() -> Dictionary:
	var out := {}
	for i in HIGH.size():
		var cell := Vector2i(HIGH[i] / 16, CHAIR_CELL.y)
		out["h%d" % i] = {"at": Vector2(HIGH[i], CHAIR.y), "face": "down", "cell": cell, "counter": [[cell.x, PLATE.y]]}
	for side: String in SIDES:
		for row in ROWS.size():
			out["%s%d" % [side, row]] = {"at": Vector2(SIDES[side][0], ROWS[row]), "face": SIDES[side][1], "cell": Vector2i(SIDES[side][2], ROWS[row] / 16), "counter": []}
	return out


## Where each of `ids` sits, id -> the name of their place: whoever has one of
## their own, then the rest, the nearest to the high table first.
static func seated(ids: Array) -> Dictionary:
	var out := {}
	for id: String in ids:
		if SITS.has(id):
			out[id] = SITS[id]
	var free := places().keys().filter(func(place: String) -> bool: return place not in out.values())
	free.sort_custom(func(a: String, b: String) -> bool: return [int(a.right(1)) if a[0] != "h" else -1, a] < [int(b.right(1)) if b[0] != "h" else -1, b])
	for id: String in ids:
		if not out.has(id) and not free.is_empty():
			out[id] = free.pop_front()
	return out


## Who brings the dishes in, of `ids`: the first is the first's.
static func bearers(ids: Array) -> Array:
	return BEARERS.filter(func(id: String) -> bool: return id in ids).slice(0, FeastTable.SLOTS.size())


## Where the one who brings the `turn`th dish stands with it till it is time.
static func waits(turn: int) -> Vector2i:
	return QUEUE - Vector2i(turn, turn % 2)


## What Folk is told of whoever sits at `place` (places).
static func at_place(place: Dictionary) -> Dictionary:
	return {"x": place["cell"].x, "y": place["cell"].y, "face": place["face"], "counter": place["counter"], "seat": [place["at"].x, place["at"].y - 1], "rise": -Npc.SEATED_RISE, "pose": "feast"}


## The free cell beside the place `name`: the aisle's, the carpet's, or the
## steps behind the high table.
static func beside(name: String) -> Vector2i:
	var cell: Vector2i = places()[name]["cell"]
	return {"h": Vector2i(cell.x, BEHIND.y), "a": Vector2i(13, cell.y), "b": Vector2i(18, cell.y), "c": Vector2i(20, cell.y), "d": Vector2i(25, cell.y)}[name[0]]


## Where one stands to put a dish on `slot` (FeastTable's).
static func serves_from(slot: String) -> Vector2i:
	var at := Packs.cell_of(FeastTable.spot(slot))
	return Vector2i(at.x, 8) if slot.begins_with("h") else Vector2i(18 if slot.begins_with("left") else 20, at.y)


## Everybody at the banquet as Folk stands a villager: `up` by their places as
## the doors open, those who bring the dishes in by the kitchen; then seated.
static func guests(state: GameStateScript) -> Array:
	var ids := Banquet.guests(state)
	var sit := seated(ids)
	var due := Banquet.due(state)
	var bring := bearers(ids) if due else []
	var out: Array = []
	for id: String in ids:
		if not sit.has(id):
			continue
		var one := _one(id, state).merged({"place": sit[id]})
		if id in bring:
			var turn := bring.find(id)
			out.append(one.merged({"x": waits(turn).x, "y": waits(turn).y, "face": "right", "bears": turn}))
		else:
			out.append(one.merged(at_place(places()[sit[id]])).merged({"up": due}))
	for i in PLAYERS.size():
		out.append({
			"id": "%splayer_%d" % [GUEST, i], "who": "", "mapId": RoomArt.HOME, "x": PLAYERS[i][1].x, "y": PLAYERS[i][1].y, "lean": [PLAYERS[i][2].x, PLAYERS[i][2].y],
			"face": "down", "wander": false, "name": words()["player"]["name"], "sprite": PLAYERS[i][0], "pose": "task", "lines": [words()["player"]["line"]],
		})
	return out


## Those who carry things in while the hall is being laid.
static func hands(state: GameStateScript) -> Array:
	var out: Array = []
	for id: String in Banquet.guests(state):
		if HANDS.has(id):
			out.append(_one(id, state).merged({"x": HANDS[id].x, "y": HANDS[id].y, "face": "right", "hand": true}, true))
	return out


static func _one(id: String, state: GameStateScript) -> Dictionary:
	var known := Npcs.by_id(id, state.settlement.settlers, Town.done_projects(state.settlement))
	return {"id": GUEST + id, "who": id, "mapId": RoomArt.HOME, "wander": false, "name": known["name"], "sprite": known["sprite"], "lines": [words()["guests"][id]]}


## `folk` of `map_id` on the evening: those at the banquet in the hall and
## nowhere else, but at a counter of the village's; nobody of the hall's own
## where a table stands.
static func placed(folk: Array, map_id: String, state: GameStateScript) -> Array:
	if not is_laid(RoomArt.HOME, state) or (map_id != RoomArt.HOME and map_id.begins_with("town_")):
		return folk
	var here := guests(state) if on_in(RoomArt.HOME, state) else hands(state)
	var gone := here.map(func(who: Dictionary) -> String: return who["who"])
	var out := folk.filter(func(who: Dictionary) -> bool: return who["id"] not in gone and not (map_id == RoomArt.HOME and TABLES.has_point(Vector2i(int(who["x"]), int(who["y"])))))
	return out + (here if map_id == RoomArt.HOME else [])


## The cells the tables take, and what lies between them.
const TABLES := Rect2i(14, 6, 11, 13)


## The hero on their chair, till they take a step (ThroneSeat): the walking one
## waits behind it, unseen.
static func sit(world: World) -> void:
	var seat := ThroneSeat.new()
	seat.hero = world.player
	seat.position = CHAIR + Vector2(0, 7)
	world.view.actors.add_child(seat)


static func is_guest(who: Dictionary) -> bool:
	return String(who["id"]).begins_with(GUEST)


## What is on the tables tonight: the menu's dishes, then what else its season's
## kitchen sends out.
static func dishes(menu: Dictionary, season: String) -> Array:
	var more: Dictionary = words()["extras"]
	return menu["dishes"] + (more.get("crown", []) if menu.has("crown") else more.get(season, []) if menu.has("season") else [])


## Which of the small scenes are played at the banquet that comes after `held`
## others, with `here` (the ids of who came) and the dishes on the tables. They go
## round in ROUND lots, a lot a banquet, and the next lot but one makes up for
## whoever isn't there: rather fewer than one of the last banquet's again.
static func chosen(here: Array, on_table: Array, held: int) -> Array:
	var all: Array = words()["scenes"]
	var out: Array = []
	for turn in 2:
		for i in all.size():
			if out.size() < SCENES and i % ROUND == (held + turn * 2) % ROUND and plays(all[i], here, on_table):
				out.append(all[i])
	return out


static func plays(scene: Dictionary, here: Array, on_table: Array) -> bool:
	return scene["who"].all(func(id: String) -> bool: return id in here) and (not scene.has("needs") or scene["needs"] in on_table)
