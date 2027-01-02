class_name Depths
## areas: dungeon travel +seacave* +shafts* +cellars* +icecave* +vault*
## A region's dungeon in floors (PIX-255, after Tom: « Les donjons, ça serait
## bien sur plusieurs étages, c'est un peu simple »). Each region's dungeon
## is a list of floors (assets/data/depths.json), top to bottom, each a map
## of its own: handcrafted (the sea cave's smugglers' caves, its grotto) or
## laid out by DungeonFloor from a seed (its drowned galleries), the same
## every visit. Between each floor and the next a stair down and a stair up;
## each floor's foes stand a little higher than the floor above's; the
## bottom one keeps the dungeon's boss, and once it has fallen a shortcut
## opens straight out to the way in. Nothing of it is saved but where the
## hero stands: a floor reached is its fog of war (Discovery, by map id), a
## find its chest opened, the shortcut its boss among the named hunts, and
## a hero saved on a floor wakes at the top of that floor (PIX-302 step 4:
## its stair up, the dungeon's way in on the first). Pure: MapData lays and
## dresses the floors, the world draws and walks them.
##
## Under a dungeon with a `lower` (the Kings' Vault's, PIX-643), once its
## boss is down, a stair goes on down to its deep: a floor a day and depth,
## laid from that day's seed and worked out from its id alone
## (`<dungeon>_deep_<day>_<depth>`), so a day's floors are the same all that
## day and new the next; each `every` floors down (economy.json's
## deepTiers) its foes stand higher and its finds come forged a tier
## deeper. The save keeps only the deepest floor reached
## (WorldState.deepest), where the stair leads (`start`).

const NOWHERE := Vector2i(-1, -1)
## What a floor of a dungeon's deep has in its id between the dungeon's and
## the day's (PIX-643).
const DEEP := "_deep_"
## How far from its door a boss may fall and the door still be its way out,
## in cells (PIX-292: "a few steps", and on the screen); further off, a way
## out opens where it fell as well.
const WAY_OUT_NEAR := 4.0
## How far round where a boss fell its way out may open, in cells, when
## that cell itself won't take it.
const WAY_OUT_REACH := 3

## Map id -> its floor: the data's entry with its "dungeon" and its
## "number" (from 1, top down).
static var _floors := {}
## Map id -> a planned floor's layout (DungeonFloor.lay), worked out once
## and only read: generate() lays a fresh one to walk.
static var _plans := {}
## Map id -> a floor of a dungeon's deep, as its id deals it (PIX-643).
static var _deep := {}


static func _data() -> Dictionary:
	var doc := Text.doc("depths")
	if _floors.is_empty():
		for dungeon_id: String in doc["dungeons"]:
			var listed: Array = doc["dungeons"][dungeon_id]["floors"]
			for i in listed.size():
				var entry: Dictionary = listed[i].duplicate()
				entry["dungeon"] = dungeon_id
				entry["number"] = i + 1
				_floors[entry["mapId"]] = entry
	return doc


## Every region dungeon by id.
static func dungeons() -> Dictionary:
	return _data()["dungeons"]


static func dungeon(dungeon_id: String) -> Dictionary:
	return dungeons().get(dungeon_id, {})


## A dungeon's floors, top to bottom.
static func floors(dungeon_id: String) -> Array:
	return dungeon(dungeon_id).get("floors", [])


static func count(dungeon_id: String) -> int:
	return floors(dungeon_id).size()


## The floor `map_id` is ({mapId, dungeon, number, lift...}; a floor of a
## dungeon's deep adds its `depth` under the bottom floor and its `day`),
## {} for a map that is none.
static func floor_of(map_id: String) -> Dictionary:
	_data()
	if _floors.has(map_id) or not DEEP in map_id:
		return _floors.get(map_id, {})
	if not _deep.has(map_id):
		_deep[map_id] = _deep_floor(map_id)
	return _deep[map_id]


## The id of the floor `depth` under `dungeon_id`'s bottom floor as day
## `day` lays it (PIX-643): "vault_deep_40_3".
static func deep_id(dungeon_id: String, day: int, depth: int) -> String:
	return "%s%s%d_%d" % [dungeon_id, DEEP, day, depth]


## How many floors under its dungeon's bottom floor `map_id` lies (PIX-643),
## 0 for any other map.
static func below(map_id: String) -> int:
	return int(floor_of(map_id).get("depth", 0))


## How many tiers deeper than its dungeon's bottom floor the floor `depth`
## under it forges (PIX-643): one more every deepTiers `every` floors.
static func tiers_down(depth: int) -> int:
	return 1 + (maxi(depth, 1) - 1) / int(Economy.deep_tiers()["every"])


## The floor a dungeon's lower stair leads to for a hero whose deepest is
## `deepest` (PIX-643): the first of the deepest tier reached, so a day
## skipped costs nothing and no tier is walked twice to go on.
static func start(deepest: int) -> int:
	var every := int(Economy.deep_tiers()["every"])
	return 1 + (tiers_down(deepest) - 1) * every


## A floor of a dungeon's deep as its id deals it (PIX-643), {} for an id
## that names none: the day's dice give it one of the dungeon's floors to
## take after (its set piece, its stone and dark, its find), a pack a room
## of its region's kinds, and `tiers_down` lifts its foes and forges its
## finds.
static func _deep_floor(map_id: String) -> Dictionary:
	var parts := map_id.split(DEEP)
	var at := parts[-1].split("_")
	var lower: Dictionary = dungeon(parts[0]).get("lower", {})
	if parts.size() != 2 or lower.is_empty() or at.size() != 2 or not at[0].is_valid_int() or not at[1].is_valid_int() or int(at[1]) < 1:
		return {}
	var listed := floors(parts[0])
	var bottom: Dictionary = listed[-1]
	var day := int(at[0])
	var depth := int(at[1])
	var dice := RandomNumberGenerator.new()
	# Never a string's hash: the next day's would deal much the same.
	dice.seed = hash([parts[0], day, depth])
	var like: Dictionary = listed[dice.randi_range(0, listed.size() - 1)]
	var kinds: Array = Bestiary.region(String(dungeon(parts[0])["region"]))["monsters"]
	var packs: Array[Dictionary] = []
	for i in int(lower["packs"]):
		packs.append({"monsterId": kinds[dice.randi_range(0, kinds.size() - 1)]["monsterId"], "size": dice.randi_range(2, 3)})
	var down := tiers_down(depth)
	var entry := {
		"mapId": map_id, "dungeon": parts[0], "number": listed.size() + depth, "depth": depth, "day": day,
		"lift": int(bottom["lift"]) + int(lower["liftPerTier"]) * down,
		"forged": int(bottom.get("forged", 0)) + down, "find": like["find"],
		"plan": {"seed": dice.randi(), "packs": packs, "setPiece": like["plan"]["setPiece"]},
	}
	for told: String in ["light", "lamps", "reign"]:
		if like.has(told):
			entry[told] = like[told]
	return entry


## Which floor of its dungeon `map_id` is, from 1; 0 for any other map.
static func number(map_id: String) -> int:
	return int(floor_of(map_id).get("number", 0))


## The map a floor's tables go by - its music, how far into the Reach it
## lies: its dungeon's first floor (the sea cave for its galleries). Any
## other map goes by itself.
static func root(map_id: String) -> String:
	var entry := floor_of(map_id)
	return String(floors(entry["dungeon"])[0]["mapId"]) if not entry.is_empty() else map_id


## Whether `map_id` is a floor laid out from a seed rather than read.
static func is_planned(map_id: String) -> bool:
	return floor_of(map_id).has("plan")


## How many levels above their kind a floor's foes stand.
static func lift(map_id: String) -> int:
	return int(floor_of(map_id).get("lift", 0))


## How deep a floor forges the gear its kills and its guardian drop
## (InventoryState.deepen): the Kings' Vault's, a tier deeper every floor
## or two (PIX-257, the Deep Hunt's forging re-homed); 0 for any other map.
static func forged(map_id: String) -> int:
	return int(floor_of(map_id).get("forged", 0))


## What the lamps on a floor's walls burn: fire, or its own `lamps` (the
## drowned galleries' sea light), so no floor looks like the one above.
static func lamps(map_id: String) -> Color:
	var entry := floor_of(map_id)
	return _color(entry["lamps"]) if entry.has("lamps") else Lights.FIRE


## What `map_id`'s dungeon gives the player to play with (depths.json's
## `idea`: its `kind`, "ice", "tide", "carts" or "bells", and its numbers),
## {} where there is none. Where it lies is the map's own: its `glaze`,
## `ford`, `raft`, `track` and `bell` cells.
static func idea(map_id: String) -> Dictionary:
	return dungeon(String(floor_of(map_id).get("dungeon", ""))).get("idea", {})


## The wind a dungeon's floors breathe (the Kings' Vault's deeper wind,
## PIX-257): its `wind`, else the caves' own.
static func wind(map_id: String) -> String:
	var entry := floor_of(map_id)
	return String(dungeon(entry["dungeon"]).get("wind", "wind")) if not entry.is_empty() else "wind"


## A planned floor as DungeonFloor.lay takes it: its seed, a pack per room
## after the entrance, its region and lift, a stair down unless it's the
## bottom, its set piece; on a first floor (the Kings' Vault's, PIX-257),
## its stairs up lead out the dungeon's way in (`out`). `open`: its lower
## stair open (PIX-646), its landing kept clear too.
static func _spec(map_id: String, open := false) -> Dictionary:
	var entry := floor_of(map_id)
	var planned: Dictionary = entry["plan"]
	var spec := {
		"seed": int(planned["seed"]), "id": map_id, "lift": lift(map_id),
		"region": String(dungeon(entry["dungeon"])["region"]), "encounters": planned["packs"],
		"down": _goes_down(entry),
		# No pack at home within this many cells of where a hero comes in.
		"clear": int(Packs.rules()["safeTiles"]), "fords": entry.get("fords", []),
	}
	# A deep floor's packs are its depth's, whatever the day (PIX-643): the
	# slain ledger keeps a few, never one a day.
	if entry.has("depth"):
		spec["spawnsAs"] = "%s_below_%d" % [entry["dungeon"], entry["depth"]]
	# A hero coming up from the deep lands by the lower stair: no pack waits
	# there either (PIX-643 review: the hoard's guard stood two cells off),
	# once it is open (PIX-646: until then the King's guards stand at his feet).
	if open:
		spec["arrive"] = _cell(lower_of(map_id)["under"]["arrive"])
	if int(entry["number"]) == 1 and dungeon(entry["dungeon"]).has("out"):
		spec["out"] = dungeon(entry["dungeon"])["out"]
	if planned.has("setPiece"):
		spec["setPiece"] = _data()["setPieces"][planned["setPiece"]]
	return spec


## A planned floor's layout (DungeonFloor.lay plus {spawns, down, find,
## piece_cells}), for reading only; `open`, as its packs stand once its
## lower stair is open (spawns_by).
static func plan(map_id: String, open := false) -> Dictionary:
	var key := map_id + (" open" if open else "")
	if not _plans.has(key):
		_plans[key] = DungeonFloor.lay(_spec(map_id, open))
	return _plans[key]


## The packs at home on `map` as it stands (PIX-646): on the bottom floor
## with its lower stair open, laid clear of where a hero comes up from the
## deep as of every other way in; while the Hollow King keeps the hoard, his
## guards wait at his feet. Every other map's are the Bestiary's, those the
## crown has moved on where they went (Realm).
static func spawns_by(map: MapData) -> Array:
	var lower := lower_of(map.id)
	if lower.is_empty() or not map.portals.has(_cell(lower["under"])):
		return Bestiary.spawns_on(map.id).map(func(spawn: Dictionary) -> Dictionary: return Realm.housed(spawn, GameState.settlement))
	return plan(map.id, true)["spawns"]


## A planned floor's map, laid out afresh to be walked (and changed).
static func generate(map_id: String) -> MapData:
	return DungeonFloor.lay(_spec(map_id))["map"]


## The packs of every planned floor (Bestiary keeps them with the others).
static func planned_spawns() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	_data()
	for map_id: String in _floors:
		if is_planned(map_id):
			for spawn: Dictionary in plan(map_id)["spawns"]:
				out.append(spawn.duplicate())
	return out


## Where a planned floor's find stands (its set piece's chest), NOWHERE
## for any other map.
static func find_cell(map_id: String) -> Vector2i:
	return plan(map_id).get("find", NOWHERE) if is_planned(map_id) else NOWHERE


## A floor's stairs to the floors beside it: {"up": {cell, arrive},
## "down": {cell, arrive}}, each only where there's a floor that way - a
## planned floor's where its plan puts them, a handcrafted one's from the
## data. `arrive` is the cell a hero coming the other way lands on.
static func stairs(map_id: String) -> Dictionary:
	var entry := floor_of(map_id)
	var out := {}
	if entry.is_empty():
		return out
	var at := int(entry["number"])
	if entry.has("plan"):
		var laid := plan(map_id)
		var map: MapData = laid["map"]
		if at > 1:
			out["up"] = {"cell": laid["stairs"], "arrive": map.spawn}
		if _goes_down(entry):
			out["down"] = {"cell": laid["down"], "arrive": laid["landing"]}
		return out
	for way: String in ["up", "down"]:
		if entry.has(way):
			out[way] = {"cell": _cell(entry[way]), "arrive": _cell(entry[way]["arrive"])}
	return out


## The floor beside `map_id`, `step` floors down (-1: the one above), {}
## past either end. A floor of a dungeon's deep (PIX-643) has the same
## day's next under it, and over it the one before, or the bottom floor
## over a tier's first (where the lower stair leads).
static func beside(map_id: String, step: int) -> Dictionary:
	var entry := floor_of(map_id)
	if entry.is_empty():
		return {}
	var index := int(entry["number"]) - 1 + step
	var listed := floors(entry["dungeon"])
	if entry.has("depth"):
		var depth := int(entry["depth"])
		if step < 0 and start(depth) == depth:
			return floor_of(listed[-1]["mapId"])
		return floor_of(deep_id(entry["dungeon"], int(entry["day"]), depth + step))
	return floor_of(listed[index]["mapId"]) if index >= 0 and index < listed.size() else {}


## Whether a floor has one under it (a deep floor always, PIX-643).
static func _goes_down(entry: Dictionary) -> bool:
	return int(entry["number"]) < count(entry["dungeon"]) or entry.has("depth")


## A floor of a dungeon as it stands every visit (MapData.load_by_id): its
## own dark, its stair up landing beside the stair
## down of the floor above and its stair down beside the stair up of the
## one below, the shortcut's door shut (open_shortcut opens it), and its
## set piece's words. Any other map comes back as it was.
static func dress(map: MapData) -> MapData:
	var entry := floor_of(map.id)
	if entry.is_empty():
		return map
	if entry.has("light"):
		map.light = _color(entry["light"])
	# The channels cut across a planned floor (Tide), over what its seed laid.
	for cut: Dictionary in entry.get("fords", []):
		for y in range(int(cut["y"]), int(cut["y"]) + int(cut["h"])):
			for x in range(int(cut["x"]), int(cut["x"]) + int(cut["w"])):
				if map.grid.get(Vector2i(x, y), "") == "floor":
					map.grid[Vector2i(x, y)] = "ford"
	# The watch's bells hung on a planned floor (WatchBells).
	for bell: Dictionary in entry.get("bells", []):
		map.grid[_cell(bell)] = "bell"
	# What stands on a planned floor over what its seed laid (the sea cave's
	# roof, where it came down): `piece` on the look's sheet, "" where it is
	# another's to draw.
	for stood: Dictionary in entry.get("stands", []):
		map.grid[_cell(stood)] = "rock"
		map.pieces[_cell(stood)] = String(stood["piece"])
	# Lamps long out, bare wall now (the singing crystals' hall is theirs).
	for gone: Dictionary in entry.get("unlit", []):
		map.grid[_cell(gone)] = "wall"
	# Floor that nothing is to lie about on (the crypt's picture, WatchFloor).
	for swept: Dictionary in entry.get("swept", []):
		for y in range(int(swept["y"]), int(swept["y"]) + int(swept["h"])):
			for x in range(int(swept["x"]), int(swept["x"]) + int(swept["w"])):
				if map.grid.get(Vector2i(x, y), "") == "floor":
					map.pieces[Vector2i(x, y)] = ""
	# What is to be read or looked at there (the cellars' duty roster, the
	# galleries' shining pool).
	for pinned: Dictionary in entry.get("notes", []):
		map.notes[_cell(pinned)] = String(pinned["note"])
	var ways := stairs(map.id)
	for way: String in ways:
		var other := beside(map.id, -1 if way == "up" else 1)
		# Up from a tier's first deep floor (PIX-643): by the lower stair,
		# which is none of the bottom floor's stairs.
		var back := stairs(other["mapId"])
		var key := "down" if way == "up" else "up"
		var landing: Vector2i = back[key]["arrive"] if back.has(key) else _cell(lower_of(other["mapId"])["under"]["arrive"])
		var cell: Vector2i = ways[way]["cell"]
		map.grid[cell] = "cave" if way == "up" else "stairwell"
		map.regions.erase(cell)
		map.portals[cell] = {"kind": "map", "mapId": other["mapId"], "x": landing.x, "y": landing.y}
	var door := shortcut_on(map.id)
	if not door.is_empty():
		map.grid[door["cell"]] = "sealed"
		map.pieces[door["cell"]] = DungeonLook.DOORS[door["look"]][0]
	# A deep floor's set piece says nothing (PIX-643 review): its words are
	# about the floors Fafnyr slept on, and his own speak for the deep.
	if entry.has("plan") and entry["plan"].has("setPiece") and not entry.has("depth"):
		var note := String(_data()["setPieces"][entry["plan"]["setPiece"]].get("note", ""))
		for cell: Vector2i in plan(map.id)["piece_cells"]:
			map.notes[cell] = note
	return map


## The lower stair `map_id`'s dungeon has under its bottom floor (PIX-643:
## depths.json's `lower`), when `map_id` is that floor; {} otherwise.
static func lower_of(map_id: String) -> Dictionary:
	var entry := floor_of(map_id)
	if entry.is_empty() or entry.has("depth") or int(entry["number"]) != count(entry["dungeon"]):
		return {}
	return dungeon(entry["dungeon"]).get("lower", {})


## The lower stair under the bottom floor `map` once its boss is down in
## `hunted` (PIX-643: under the Hollow King's throne): a stair down to the
## first floor of the deepest tier reached (`start` of `deepest`) as day
## `day` lays it. Returns its cell, NOWHERE where none opens.
static func open_lower(map: MapData, hunted: Array, day: int, deepest: int) -> Vector2i:
	var lower := lower_of(map.id)
	if lower.is_empty() or boss(floor_of(map.id)["dungeon"]) not in hunted:
		return NOWHERE
	var cell := _cell(lower["under"])
	var to := deep_id(floor_of(map.id)["dungeon"], day, start(deepest))
	var at := top(to)
	map.grid[cell] = "stairwell"
	map.regions.erase(cell)
	map.pieces[cell] = "stair_down"
	map.portals[cell] = {"kind": "map", "mapId": to, "x": at.x, "y": at.y}
	return cell


## A deep floor's place name (Catalog.place_name, PIX-643: "The Kings'
## Deep"), "" for any other map.
static func deep_place(map_id: String) -> String:
	var entry := floor_of(map_id)
	return String(dungeon(entry["dungeon"])["lower"]["name"]) if entry.has("depth") else ""


## What a floor says as the hero comes to it, past its name (PIX-643): on a
## deep floor, Fafnyr's opinion of its set piece's corners; "" elsewhere.
static func deep_word(map_id: String) -> String:
	var entry := floor_of(map_id)
	if not entry.has("depth"):
		return ""
	return String(dungeon(entry["dungeon"])["lower"]["said"].get(entry["plan"]["setPiece"], ""))


## What's said as the lower stair under `map_id` opens (PIX-643), "" where
## there's none; `alone`, with no dragon to say it.
static func lower_line(map_id: String, alone := false) -> String:
	return String(lower_of(map_id).get("openedAlone" if alone else "opened", ""))


## Whether a save still keeps what it holds of `map_id` (its fog, its find
## opened) on day `day` (PIX-643): a deep floor's only on its own day and
## the next (the day may turn while the hero is down there), so a save
## holds a day's deep and no more; every other map's always.
static func kept(map_id: String, day: int) -> bool:
	var entry := floor_of(map_id)
	return not entry.has("depth") or int(entry["day"]) >= day - 1


## The dungeon's boss: the named monster on its bottom floor ("" if none).
static func boss(dungeon_id: String) -> String:
	var listed := floors(dungeon_id)
	return String(listed[-1].get("boss", "")) if not listed.is_empty() else ""


## The shortcut out of `map_id`'s dungeon when it's on that floor: {cell,
## to (the portal: the dungeon's way in), opened (what's said as it opens),
## boss, look (DungeonLook.DOORS: the sea cave's wooden gate, the shafts'
## ore cage, the cellars' north stair), fell (what's said as a way out opens
## where the boss fell, PIX-292), sign (where it leads, over a way out as
## the hero comes near)}; {} otherwise.
static func shortcut_on(map_id: String) -> Dictionary:
	var entry := floor_of(map_id)
	if entry.is_empty():
		return {}
	var cut: Dictionary = dungeon(entry["dungeon"]).get("shortcut", {})
	if String(cut.get("mapId", "")) != map_id:
		return {}
	return {
		"cell": _cell(cut), "to": cut["to"], "opened": String(cut.get("opened", "")), "boss": boss(entry["dungeon"]),
		"look": String(cut.get("look", "gate")), "fell": String(cut.get("fell", "")), "sign": String(cut.get("sign", "")),
	}


## Whether the shortcut on `map_id` stands open for a hero who has felled
## `hunted`: its dungeon's boss is down.
static func shortcut_open(map_id: String, hunted: Array) -> bool:
	var door := shortcut_on(map_id)
	return not door.is_empty() and door["boss"] in hunted


## The shortcut as it stands for a hero who has felled `hunted`: once the
## boss is down, a dark doorway (or a stair up) straight out to the way in
## (one way: there is no door on the far side). Returns whether it opened.
static func open_shortcut(map: MapData, hunted: Array) -> bool:
	if not shortcut_open(map.id, hunted):
		return false
	var door := shortcut_on(map.id)
	var cell: Vector2i = door["cell"]
	map.grid[cell] = "cave"
	map.pieces[cell] = DungeonLook.DOORS[door["look"]][1]
	map.portals[cell] = (door["to"] as Dictionary).duplicate()
	return true


## Where a way out opens beside a boss that fell at `fell` (PIX-292, Tom:
## « Porte de sortie direct après un boss »): NOWHERE when its floor has no
## shortcut or the door stands within WAY_OUT_NEAR of it, else the open
## floor nearest where it fell (that cell first, then out to WAY_OUT_REACH),
## never a portal, nor `avoid` (where the hero stands: a way out opens to
## be stepped onto); one with nothing standing beside or before it first, its
## stair two cells wide (a boulder below it hid its foot).
static func way_out_cell(map: MapData, fell: Vector2i, avoid := NOWHERE) -> Vector2i:
	var door := shortcut_on(map.id)
	# The Seam Warden didn't fall: it left, and the hole it left by is the way.
	if floor_of(map.id).has("walls"):
		return NOWHERE
	if door.is_empty() or fell == NOWHERE or Vector2(fell).distance_to(Vector2(door["cell"])) <= WAY_OUT_NEAR:
		return NOWHERE
	var best := NOWHERE
	var best_off := INF
	var bed: Dictionary = floor_of(map.id).get("bed", {})
	var slept_on := Rect2i() if bed.is_empty() else Rect2i(int(bed["x"]), int(bed["y"]), int(bed["w"]), int(bed["h"]))
	for dy in range(-WAY_OUT_REACH, WAY_OUT_REACH + 1):
		for dx in range(-WAY_OUT_REACH, WAY_OUT_REACH + 1):
			var cell := fell + Vector2i(dx, dy)
			if cell == avoid or slept_on.has_point(cell) or map.portals.has(cell) or not map.is_walkable(cell):
				continue
			if String(map.grid.get(cell, "")) not in ["floor", "ice", "stone"]:
				continue
			var off := Vector2(fell).distance_to(Vector2(cell))
			if not [Vector2i.LEFT, Vector2i.RIGHT, Vector2i(-1, 1), Vector2i.DOWN, Vector2i(1, 1)].all(func(by: Vector2i) -> bool: return map.is_walkable(cell + by)):
				off += 2.0 * WAY_OUT_REACH
			if off < best_off:
				best = cell
				best_off = off
	return best


## A way out opened at `cell` (way_out_cell): a stair up, straight out to
## the dungeon's way in as the shortcut is. Where the boss fell on the visit
## it falls, by its lair on every later one (World.load_map): it was gone for
## whoever went a floor up and came back.
static func open_way_out(map: MapData, cell: Vector2i) -> void:
	var door := shortcut_on(map.id)
	if door.is_empty() or cell == NOWHERE:
		return
	map.grid[cell] = "cave"
	map.pieces[cell] = "stair_out"
	map.portals[cell] = (door["to"] as Dictionary).duplicate()


## Whether `cell` is the way out risen where the boss of `map` fell
## (open_way_out), not its door in the rock.
static func risen_at(map: MapData, cell: Vector2i) -> bool:
	return exits(map).has(cell) and cell != shortcut_on(map.id)["cell"]


## The ways straight out of `map` to its dungeon's way in (PIX-292): the
## shortcut's door once open, and a way out opened where its boss fell, in
## the order they opened; [] for any other map.
static func exits(map: MapData) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var door := shortcut_on(map.id)
	if door.is_empty():
		return out
	var to: Dictionary = door["to"]
	for cell: Vector2i in map.portals:
		var target: Dictionary = map.portals[cell]
		if String(target.get("mapId", "")) == String(to["mapId"]) and int(target.get("x", -1)) == int(to["x"]) and int(target.get("y", -1)) == int(to["y"]):
			out.append(cell)
	return out


## The way out the arrow takes from `map` toward `to_map` for a hero at
## `from` (PIX-292): once its boss is down, the nearest of its exits, for
## anywhere but the floors above (their stairs lead there); NOWHERE
## otherwise (nowhere to go, or no way out open), and the arrow goes by the
## doors as before.
static func way_out_toward(map: MapData, to_map: String, from: Vector2i) -> Vector2i:
	var door := shortcut_on(map.id)
	if door.is_empty() or to_map == "" or to_map == map.id:
		return NOWHERE
	var upstairs := String(floor_of(to_map).get("dungeon", "")) == String(floor_of(map.id)["dungeon"])
	if upstairs and to_map != String(door["to"]["mapId"]):
		return NOWHERE
	var ways := exits(map)
	# Out on foot under the sky, where the boss itself went out (the Seam
	# Warden's wall), before the cage nobody saw come down.
	var open := map.portals.keys().filter(func(cell: Vector2i) -> bool:
		return not ways.has(cell) and map.portals[cell].get("mapId", "") == door["to"]["mapId"] and floor_of(door["to"]["mapId"]).is_empty())
	var best := NOWHERE
	for cell: Vector2i in (open if not open.is_empty() and not ways.is_empty() else ways):
		if best == NOWHERE or from.distance_squared_to(cell) < from.distance_squared_to(best):
			best = cell
	return best


## Where a hero saved at `cell` of `map_id` wakes: at the top of the floor
## the save stands on (PIX-302 step 4: `top`, its stair up, no longer the
## dungeon's way in from every floor); anywhere else, where it stood.
## {mapId, cell}.
static func waking(map_id: String, cell: Vector2i) -> Dictionary:
	if floor_of(map_id).is_empty():
		return {"mapId": map_id, "cell": cell}
	return {"mapId": map_id, "cell": top(map_id)}


## The top of a floor, where a hero coming down its stair from the floor
## above lands; on a dungeon's first floor, where its way in sets them
## down (the dungeon's `entrance`). NOWHERE for a map that is no floor.
static func top(map_id: String) -> Vector2i:
	var entry := floor_of(map_id)
	if entry.is_empty():
		return NOWHERE
	if int(entry["number"]) == 1:
		return _cell(dungeon(entry["dungeon"])["entrance"])
	return stairs(map_id)["up"]["arrive"]


## The battle log's word on arriving on a floor: "The Sea Cave, floor 2
## of 3"; "The Kings' Deep, floor 6: Eldritch II finds" (PIX-643).
static func floor_line(map_id: String) -> String:
	var entry := floor_of(map_id)
	if entry.is_empty():
		return ""
	# A deep floor (PIX-643): how deep, and how its finds come forged.
	if entry.has("depth"):
		return Text.t("{place}, floor {floor}: {tier} finds").format({
			"place": Catalog.place_name(map_id), "floor": entry["depth"], "tier": InventoryState.deep_name(int(entry["forged"]))})
	return Text.t("%s, floor %d of %d") % [dungeon(entry["dungeon"])["name"], int(entry["number"]), count(entry["dungeon"])]


## A map's name over its page on the map: a deep floor's with its depth,
## every floor of the Deep being one place by name (PIX-657: floor 1's page
## said only « The Old Kings' Hoard », its way up's).
static func page_title(map_id: String) -> String:
	var entry := floor_of(map_id)
	if entry.has("depth"):
		return Text.t("%s, floor %d") % [Catalog.place_name(map_id), int(entry["depth"])]
	return Catalog.place_name(map_id)


## How strong a floor's foes stand: the mean level of its packs' leaders,
## lifted with the floor (each floor's above the one over it).
static func foe_level(map_id: String) -> float:
	var spawns := Bestiary.spawns_on(map_id)
	if spawns.is_empty():
		return 0.0
	var total := 0.0
	for spawn: Dictionary in spawns:
		total += int(Bestiary.monster(String(spawn["species"]))["level"])
	return total / spawns.size() + lift(map_id)


static func _cell(at: Dictionary) -> Vector2i:
	return Vector2i(int(at["x"]), int(at["y"]))


static func _color(rgb: Array) -> Color:
	return Color(float(rgb[0]), float(rgb[1]), float(rgb[2]))
