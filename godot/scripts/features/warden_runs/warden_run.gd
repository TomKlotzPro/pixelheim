class_name WardenRun
## areas: dungeon combat +shafts*
## The Seam Warden's charge, by the cells alone (WardenBrain runs it,
## WardenHall shows what it does to the hall). It can't turn and it can't stop:
## it goes straight on till rock stops it, over whatever lies loose. Three
## places in its hall are cracked (`walls` in depths.json): each a `plug` of
## rock with a `room` behind it, both rock on the map till the run that goes
## through it (`shut`), the last only `after` the other two. What has given way
## stays so: a name in the story's own ledger, or the Warden's among those
## hunted, which opens them all.

## How far one looks along the way at a time, how short of the rock its feet
## stop, and the longest run there is, in pixels.
const STEP := 4.0
const SHORT := 10.0
const MOST := 60.0 * MapView.TILE
## What lies on a hall's floor and doesn't stop it.
const LOOSE: Array[String] = ["rock", "barrel", "crate"]


static func walls(map_id: String) -> Array:
	return Depths.floor_of(map_id).get("walls", [])


## What the story keeps once `wall` has given way.
static func seen_id(wall: Dictionary) -> String:
	return "wall_" + String(wall["id"])


static func is_down(map_id: String, wall: Dictionary) -> bool:
	return String(Depths.floor_of(map_id)["boss"]) in GameState.progression.hunted or GameState.has_seen(seen_id(wall))


## The walls of `map_id` that still stand.
static func standing(map_id: String) -> Array:
	return walls(map_id).filter(func(wall: Dictionary) -> bool: return not is_down(map_id, wall))


## Whether a run goes through `wall` now: the way out holds till the rooms
## either side have taken the weight off it.
static func gives(map_id: String, wall: Dictionary) -> bool:
	var left := standing(map_id).map(func(one: Dictionary) -> String: return one["id"])
	return String(wall["id"]) in left and not wall.get("after", []).any(func(id: String) -> bool: return id in left)


static func cells_of(rects: Array) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for rect: Array in rects:
		for y in int(rect[3]):
			for x in int(rect[2]):
				out.append(Vector2i(int(rect[0]) + x, int(rect[1]) + y))
	return out


static func rect_of(rect: Array) -> Rect2i:
	return Rect2i(int(rect[0]), int(rect[1]), int(rect[2]), int(rect[3]))


static func cell_of(at: Dictionary) -> Vector2i:
	return Vector2i(int(at["x"]), int(at["y"]))


## `map` with rock over every wall that still stands and the place behind it.
static func shut(map: MapData) -> void:
	for wall: Dictionary in standing(map.id):
		for cell in cells_of(wall["plug"] + wall["room"]):
			map.grid[cell] = "wall"
			for told: Dictionary in [map.regions, map.portals, map.pieces, map.notes]:
				told.erase(cell)
	# One walks out onto the hill, down no stair.
	if not walls(map.id).is_empty():
		for cell: Vector2i in map.portals:
			if cell.x == map.size.x - 1:
				map.pieces[cell] = ""
	# Nor is there a hole on the hill before it has gone out by it.
	if map.id == WardenOutside.MAP and not WardenOutside.gone_up():
		map.portals.erase(WardenOutside.HOLE)


## The standing wall whose cracks take in `cell`, {} for whole rock.
static func cracked(map_id: String, cell: Vector2i) -> Dictionary:
	for wall: Dictionary in standing(map_id):
		if rect_of(wall["crack"]).has_point(cell):
			return wall
	return {}


## Whether rock (or a machine, or the heart of ore) stands on `cell`.
static func stops(map: MapData, cell: Vector2i) -> bool:
	var tile := map.tile_at(cell)
	return not WorldTiles.is_walkable(tile) and tile not in LOOSE


## A run from `at` along `way`, `wide` pixels across: {`far`, pixels to where
## its feet stop; `wall`, the cracked one it met, {} for whole rock}.
static func path(map: MapData, at: Vector2, way: Vector2, wide: float) -> Dictionary:
	var side := way.orthogonal() * (wide / 2.0)
	var far := 0.0
	while far < MOST:
		var next := at + way * (far + STEP)
		var met: Array[Vector2i] = []
		for off: Vector2 in [Vector2.ZERO, side, -side]:
			met.append(Packs.cell_of(next + off))
		if met.any(func(cell: Vector2i) -> bool: return stops(map, cell)):
			for cell in met:
				if not cracked(map.id, cell).is_empty():
					return {"far": far, "wall": cracked(map.id, cell)}
			return {"far": maxf(0.0, far - SHORT), "wall": {}}
		far += STEP
	return {"far": far, "wall": {}}


## The nearest cell to `from` with open ground two cells round it, for it to
## set off from: up against the rock it would be stopped by the rock beside it.
static func roomy(map: MapData, from: Vector2i) -> Vector2i:
	var best := from
	var nearest := INF
	for y in range(-6, 7):
		for x in range(-6, 7):
			var cell := from + Vector2i(x, y)
			var off := Vector2(x, y).length()
			if off < nearest and cells_of([[cell.x - 2, cell.y - 2, 5, 5]]).all(func(one: Vector2i) -> bool: return not stops(map, one)):
				best = cell
				nearest = off
	return best
