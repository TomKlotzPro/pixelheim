class_name DungeonFloor
## areas: dungeon +vault*
## A dungeon floor laid out from a seed (PIX-126, PIX-255): a winding chain
## of rooms and halls from the stairs back up, a pack waiting in each room
## after the entrance and the last pack in the last and largest, the same
## every visit. Floors are built from our own tile ids, so walking and
## collision work as on any map: floor, wall, barrel, crate (a pot), lamp
## (a torch block) and cave (the stairs up).
##
## A planned floor of a dungeon in depths.json (Depths: the sea cave's
## drowned galleries, the Kings' Vault) is a cave of its region (`region`):
## a pack where each foe stood, its ground the region's, a stair down in
## the last room and its set piece there. The old mountain's numbered
## floors, which these rooms were first laid for, left play with PIX-257.

const ENTRANCE := Vector2i(6, 5)
const ROOM_MIN := Vector2i(8, 6)
const ROOM_MAX := Vector2i(11, 8)
const GUARDIAN_ROOM := Vector2i(13, 9)
const HALL := 2
const HALL_MIN := 3
const HALL_MAX := 6
const MARGIN := 2
## How far a room may sit above or below its neighbour.
const STAGGER := 5
## The shapes an entrance room may take (PIX-310: every floor opened in the
## same 6x5 room), each [rows it grows north, rows south, the corners cut
## ("all", "north", "south" or none), the columns it grows over (from its
## west wall, to; null: all six), wall left standing in it (pillars, from
## its new top-left), and an alcove this wide in its north wall between its
## torches]: an octagon; a pillared hall; a room with an alcove; deep and
## tall ones, their far corners cut; an arm up its west or its east side;
## a room round a pillar. The salt of the dice that pick one by the floor's
## seed: no two planned floors open in the same room (test_dungeon_look).
const ENTRANCES := {
	"octagon": [1, 1, "all", null, [], 0],
	"hall": [2, 2, "", null, [Vector2i(1, 2), Vector2i(4, 2), Vector2i(1, 6), Vector2i(4, 6)], 0],
	"alcove": [1, 0, "", null, [], 2],
	"deep": [0, 2, "south", null, [], 0],
	"tall": [2, 0, "north", null, [], 0],
	"west_arm": [2, 0, "", Vector2i(0, 3), [], 0],
	"east_arm": [2, 0, "", Vector2i(3, 6), [], 0],
	"pillar": [1, 1, "all", null, [Vector2i(2, 2), Vector2i(3, 2)], 0],
}
## How many rows over its foot a pillar hides.
const PILLAR_HIDES := 3
## The most rows an entrance grows either way.
const ENTRANCE_GROWTH := 2
const ENTRANCE_SALT := 52
## The salt of the dice that shape the rooms beyond it (_shaped).
const SHAPE_SALT := 97


## A floor laid out from `spec`: rooms from its `seed`, one per encounter
## after the entrance ({monsterId, elite, size}), the last and largest for
## the last one; `id` the map's id, `lift` how far its foes stand above
## their kind, `out` the portal its stairs up take (on a first floor: the
## dungeon's way in; Depths.dress wires a lower floor's to the floor above).
## With a `region` it is that region's cave (_regional): its plan adds
## {spawns, down, find, piece_cells}. Returns {map, foes: [{id, elite,
## cell, lift}], rooms: [Rect2i], stairs: Vector2i}.
static func lay(spec: Dictionary) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(spec["seed"])
	var encounters: Array = spec["encounters"]
	var rooms: Array[Rect2i] = []
	var x := MARGIN
	var y := MARGIN + STAGGER
	for i in encounters.size() + 1:
		var size := ENTRANCE
		if i == encounters.size():
			size = GUARDIAN_ROOM
		elif i > 0:
			size = Vector2i(rng.randi_range(ROOM_MIN.x, ROOM_MAX.x), rng.randi_range(ROOM_MIN.y, ROOM_MAX.y))
		if i > 0:
			y = clampi(y + rng.randi_range(-STAGGER, STAGGER), MARGIN, MARGIN + 2 * STAGGER)
		rooms.append(Rect2i(Vector2i(x, y), size))
		x += size.x + rng.randi_range(HALL_MIN, HALL_MAX)
	var map := MapData.new()
	map.id = String(spec["id"])
	var far := Vector2i.ZERO
	for room in rooms:
		far = Vector2i(maxi(far.x, room.end.x), maxi(far.y, room.end.y))
	map.size = far + Vector2i(MARGIN, MARGIN)
	for cy in map.size.y:
		for cx in map.size.x:
			map.grid[Vector2i(cx, cy)] = "wall"
	for room in rooms:
		_carve(map, room)
	var openings: Array[Vector2i] = []
	for i in rooms.size() - 1:
		openings.append_array(_hall(map, rooms[i], rooms[i + 1], rng))
	# The stairs back up stand against the entrance room's west wall.
	var first := rooms[0]
	var stairs := Vector2i(first.position.x, first.position.y + first.size.y / 2)
	map.grid[stairs] = "cave"
	if spec.has("out"):
		map.portals[stairs] = (spec["out"] as Dictionary).duplicate()
	map.spawn = stairs + Vector2i.RIGHT
	for i in rooms.size():
		_furnish(map, rooms[i], openings + [stairs, map.spawn], rng)
	rooms[0] = _entrance(map, rooms[0], openings + [stairs, map.spawn], int(spec["seed"]))
	var foes: Array[Dictionary] = []
	for i in encounters.size():
		var room := rooms[i + 1]
		var encounter: Dictionary = encounters[i]
		foes.append({
			"id": encounter["monsterId"],
			"elite": encounter.get("elite", false),
			"cell": room.position + room.size / 2,
			"lift": int(spec.get("lift", 0)),
		})
	var laid := {"map": map, "foes": foes, "rooms": rooms, "stairs": stairs, "openings": openings}
	if spec.has("region"):
		_regional(laid, spec)
	return laid


const NOWHERE := Vector2i(-1, -1)


## A region's floor (PIX-255): a cave of the region (`region`, its ground
## for packs, patches and loot), each foe now a pack at home where it stood
## (`size` of them, spawns with ids of the map's or of `spawnsAs`, a deep
## floor's depth, PIX-643, none within `clear` cells
## of where a hero comes in, `arrive` too: the lower stair's), a stair down in the middle of the last room's
## east side when `down`, and the `setPiece` ({rows}: see depths.json) in
## the last room's lower half with a free ring round it, so it never closes
## a way. Adds {spawns, down, landing (the cell beside the stair down that a
## hero coming up lands on), find (the set piece's chest cell), piece_cells}.
static func _regional(laid: Dictionary, spec: Dictionary) -> void:
	var map: MapData = laid["map"]
	var rooms: Array[Rect2i] = laid["rooms"]
	map.style = "cave"
	var last := rooms[-1]
	_shaped(map, rooms, spec, laid["openings"], DungeonShape.BROKEN.has(DungeonLook.LOOKS.get(spec["region"], "")))
	var down := NOWHERE
	if spec.get("down", false):
		down = Vector2i(last.end.x - 1, last.position.y + last.size.y / 2)
		map.grid[down] = "stairwell"
	var placed := {"find": NOWHERE, "cells": [] as Array[Vector2i], "box": Rect2i(NOWHERE, Vector2i.ZERO)}
	if spec.has("setPiece"):
		placed = _set_piece(map, last, spec["setPiece"])
	for cell: Vector2i in map.grid:
		if map.grid[cell] == "floor" and cell != placed["find"]:
			map.regions[cell] = String(spec["region"])
	var encounters: Array = spec["encounters"]
	var spawns: Array[Dictionary] = []
	var keep_off: Rect2i = (placed["box"] as Rect2i).grow(1)
	# No pack waits where a hero comes in (Packs' safeTiles, `clear`): the
	# stairs both ways and the cells they land on.
	var arrivals: Array[Vector2i] = [laid["stairs"], map.spawn]
	if down != NOWHERE:
		arrivals.append_array([down, down + Vector2i.LEFT])
	if spec.has("arrive"):
		arrivals.append(spec["arrive"])
	for i: int in laid["foes"].size():
		var foe: Dictionary = laid["foes"][i]
		var home := _open_near(map, foe["cell"], rooms[i + 1], keep_off, arrivals, int(spec.get("clear", 0)))
		foe["cell"] = home
		# A room of no foe's, "size" 0 (the sea cave's garden).
		if int(encounters[i].get("size", 3)) > 0:
			spawns.append({
				"id": "%s_%d" % [spec.get("spawnsAs", map.id), i + 1], "mapId": map.id, "x": home.x, "y": home.y,
				"species": foe["id"], "size": int(encounters[i].get("size", 3)),
			})
	laid["spawns"] = spawns
	laid["down"] = down
	laid["landing"] = down + Vector2i.LEFT if down != NOWHERE else NOWHERE
	laid["find"] = placed["find"]
	laid["piece_cells"] = placed["cells"]


## A set piece's letters, but for those that are the map's own tiles
## (_set_piece): a wreck's hull (four cells wide), a rib of it and its anchor;
## a line's rails torn up (two cells), a fallen rock, a lever; a strongbox.
const PIECES := {"w": "wreck", "i": "rib", "a": "anchor", "=": "rail_bent", "r": "boulder", "l": "lever", "h": "strongbox", "+": ""}


## The set piece's rows laid in `room`'s lower half, centred, a row of
## floor all round it, clear of the room's torches and barrels (its top and
## bottom rows): by its letter a piece of the dungeon's own sheet (PIECES,
## DungeonArt) on a blocking "wreck" cell, `+` a cell that the piece beside or
## below it covers; `o` what a barrel is there and `p` what a pot is
## (DungeonLook.STANDS), `s` a statue and `#` a grille; `c` the floor's find, a
## chest's cell; `.` floor. {find, cells (what blocks: the set piece's words go
## with them), box}.
static func _set_piece(map: MapData, room: Rect2i, piece: Dictionary) -> Dictionary:
	var rows: Array = piece["rows"]
	var size := Vector2i(String(rows[0]).length(), rows.size())
	var at := Vector2i(room.position.x + (room.size.x - size.x) / 2, room.end.y - 2 - size.y)
	var cells: Array[Vector2i] = []
	var find := NOWHERE
	for y in size.y:
		var row := String(rows[y])
		for x in size.x:
			var cell := at + Vector2i(x, y)
			var tile := "wreck"
			match row[x]:
				var letter when PIECES.has(letter):
					map.pieces[cell] = DungeonArt.dealt(PIECES[letter], cell) if letter == "r" else PIECES[letter]
				"o":
					tile = "barrel"
				"p":
					tile = "crate"
				"s":
					tile = "statue"
				"#":
					tile = "grille"
				"c":
					tile = "floor"
					find = cell
				_:
					tile = "floor"
			map.grid[cell] = tile
			if tile != "floor":
				cells.append(cell)
	return {"find": find, "cells": cells, "box": Rect2i(at, size)}


## The open floor cell of `room` nearest `cell` (itself when open), outside
## `keep_off` and `apart` cells or more (across or down, whichever is more)
## from each of `arrivals`: where a pack makes its home.
static func _open_near(map: MapData, cell: Vector2i, room: Rect2i, keep_off: Rect2i, arrivals: Array[Vector2i], apart: int) -> Vector2i:
	var best := cell
	var nearest := INF
	for y in range(room.position.y, room.end.y):
		for x in range(room.position.x, room.end.x):
			var at := Vector2i(x, y)
			if map.grid.get(at, "") != "floor" or keep_off.has_point(at):
				continue
			if arrivals.any(func(arrival: Vector2i) -> bool: return maxi(absi(arrival.x - at.x), absi(arrival.y - at.y)) < apart):
				continue
			var distance := float((at - cell).length_squared())
			if distance < nearest:
				nearest = distance
				best = at
	return best


## The entrance room as its floor's seed shapes it (PIX-310: every floor
## opened in the same 6x5 room, two torches and the stair on the left): one
## of ENTRANCES, picked by dice of its own (entrance_of), so the floor
## beyond lays exactly as it did. It only ever takes rock no other room or
## hall touches; the stair, where a hero arrives and the hall's way out
## stay where they were. Lit and furnished afresh for its shape. Returns
## the room as it now stands (its bounds).
static func _entrance(map: MapData, room: Rect2i, keep_clear: Array, seed: int) -> Rect2i:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed * ENTRANCE_SALT + 1
	var shape: Array = ENTRANCES[entrance_of(seed)]
	var north: int = shape[0]
	var south: int = shape[1]
	var cut: String = shape[2]
	var span: Vector2i = shape[3] if shape[3] != null else Vector2i(0, room.size.x)
	# What the room stood with: its torches back into the wall, its barrels
	# and pot gone.
	for x in range(room.position.x - 1, room.end.x + 1):
		for y in range(room.position.y - 1, room.end.y + 1):
			var cell := Vector2i(x, y)
			match String(map.grid.get(cell, "")):
				"lamp":
					map.grid[cell] = "wall"
				"barrel", "crate":
					map.grid[cell] = "floor"
	var columns := Vector2i(room.position.x + span.x, span.y - span.x)
	while north > 0 and not _takes(map, room, Rect2i(columns.x, room.position.y - north, columns.y, north)):
		north -= 1
	while south > 0 and not _takes(map, room, Rect2i(columns.x, room.end.y, columns.y, south)):
		south -= 1
	var shaped := Rect2i(room.position.x, room.position.y - north, room.size.x, room.size.y + north + south)
	_carve(map, Rect2i(columns.x, shaped.position.y, columns.y, north))
	_carve(map, Rect2i(columns.x, room.end.y, columns.y, south))
	# Its corners cut, all four or a side's two.
	var corners: Array[Vector2i] = []
	if cut in ["all", "north"]:
		corners.append_array([shaped.position, Vector2i(shaped.end.x - 1, shaped.position.y)])
	if cut in ["all", "south"]:
		corners.append_array([Vector2i(shaped.position.x, shaped.end.y - 1), shaped.end - Vector2i.ONE])
	# No row of pillars just below where a hero arrives: they would come in
	# behind one, and it stands PILLAR_HIDES rows tall.
	for pillar: Vector2i in shape[4]:
		var row := shaped.position.y + pillar.y
		if not keep_clear.any(func(kept: Vector2i) -> bool: return row > kept.y and row <= kept.y + PILLAR_HIDES and shape[4].has(Vector2i(kept.x - shaped.position.x, pillar.y))):
			corners.append(shaped.position + pillar)
	for cell: Vector2i in corners:
		if cell not in keep_clear:
			map.grid[cell] = "wall"
	# An alcove in its north wall, between its torches.
	var top_row := range(columns.x, columns.x + columns.y) if north > 0 else range(room.position.x, room.end.x)
	var torches: Array[int] = []
	if shape[5] > 0 and _takes(map, shaped, Rect2i(shaped.position.x + 2, shaped.position.y - 1, shape[5], 1)):
		_carve(map, Rect2i(shaped.position.x + 2, shaped.position.y - 1, shape[5], 1))
		torches.assign([shaped.position.x + 1, shaped.position.x + 2 + shape[5]])
	else:
		# Two torches in its north wall, by its corners (a cell in where the
		# row is wide enough), over open floor.
		var open: Array[int] = []
		for x: int in top_row:
			if map.grid[Vector2i(x, shaped.position.y)] == "floor":
				open.append(x)
		var inset := 1 if open.size() >= 5 else 0
		torches.assign([open[inset], open[open.size() - 1 - inset]])
	for x: int in torches:
		map.grid[Vector2i(x, shaped.position.y - 1)] = "lamp"
	# A barrel or a pot or two in its south corners, clear of the ways.
	for x: int in [shaped.position.x, shaped.position.x + 1, shaped.end.x - 2, shaped.end.x - 1]:
		var cell := Vector2i(x, shaped.end.y - 1)
		if map.grid[cell] != "floor" or rng.randf() < 0.5:
			continue
		var crowded := false
		for other: Vector2i in keep_clear:
			crowded = crowded or (absi(other.x - cell.x) <= 1 and absi(other.y - cell.y) <= 1)
		if not crowded:
			map.grid[cell] = "crate" if rng.randf() < 0.3 else "barrel"
	return shaped


## The entrance a floor of seed `seed` opens in (ENTRANCES' name): its own
## dice's pick.
static func entrance_of(seed: int) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed * ENTRANCE_SALT
	var names := ENTRANCES.keys()
	return names[rng.randi_range(0, names.size() - 1)]


## Whether the entrance `room` may take `rows` (beside it, its own width):
## rock now, inside the map's edge, and no open ground round it but the
## room's own.
static func _takes(map: MapData, room: Rect2i, rows: Rect2i) -> bool:
	var grown := room.merge(rows)
	for y in range(rows.position.y, rows.end.y):
		for x in range(rows.position.x, rows.end.x):
			var cell := Vector2i(x, y)
			if x < 1 or y < 1 or x > map.size.x - 2 or y > map.size.y - 2 or map.grid.get(cell, "") != "wall":
				return false
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var next := cell + Vector2i(dx, dy)
					if not grown.has_point(next) and map.grid.get(next, "wall") not in ["wall", "lamp"]:
						return false
	return true


## The rooms past the entrance as this floor's seed shapes them, by dice of
## their own once everything else is laid, so that nothing else moves. In a
## `hollow` nobody built (DungeonShape) every corner is worn, a wall gives way
## to a bay and the ways between bend at a slant; a mason cut a room's corners,
## gave it an apse or stood pillars in it, or left it plain. Nothing closes a
## way in (`openings`) nor opens one round a ford (`spec`'s).
static func _shaped(map: MapData, rooms: Array[Rect2i], spec: Dictionary, openings: Array[Vector2i], hollow: bool) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = int(spec["seed"]) * SHAPE_SALT
	var fords: Array[Rect2i] = []
	for ford: Dictionary in spec.get("fords", []):
		fords.append(Rect2i(ford["x"], ford["y"], ford["w"], ford["h"]).grow(2))
	var keep := fords.duplicate()
	for cell in openings:
		keep.append(Rect2i(cell, Vector2i.ONE).grow(1))
	if hollow:
		_eased(map, rooms, fords)
	for i in range(1, rooms.size()):
		var room := rooms[i]
		var wide := room.size.x >= 10
		# The set piece stands in the last room's lower half.
		var south := 2 if i == rooms.size() - 1 else 3
		if hollow:
			var bay := dice.randf() < 0.5
			for side: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]:
				_cut(map, room, side, dice.randi_range(1, south) if side.y > 0 else 2 if wide and not bay else 1, keep)
			if bay:
				_bay(map, room, -1, dice.randi_range(2, 5), dice.randf(), keep)
			_bay(map, room, 1, dice.randi_range(2, 5), dice.randf(), keep)
			continue
		match dice.randi_range(0, 3):
			0:
				for side: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]:
					_cut(map, room, side, 2, keep)
			1:
				_bay(map, room, -1, 5, 0.5, keep)
			2:
				for x: int in [room.position.x + 2, room.end.x - 3]:
					for y: int in [room.position.y + 2, room.end.y - 3]:
						var ring := Rect2i(x - 1, y - 1, 3, 3)
						if room.size.x >= 9 and room.size.y >= 7 and not keep.any(func(kept: Rect2i) -> bool: return kept.has_point(Vector2i(x, y))) and _all(map, ring, ["floor"]):
							map.grid[Vector2i(x, y)] = "wall"


## Whether every cell of `rect` is one of `tiles`.
static func _all(map: MapData, rect: Rect2i, tiles: Array) -> bool:
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			if map.grid.get(Vector2i(x, y), "") not in tiles:
				return false
	return true


## `room`'s corner on the `side` it lies filled in, `n` cells of it along
## either wall, unless one is kept: the barrel that stood in it moves along,
## and so does the torch over it.
static func _cut(map: MapData, room: Rect2i, side: Vector2i, n: int, keep: Array[Rect2i]) -> void:
	var corner := Vector2i(room.position.x if side.x < 0 else room.end.x - 1, room.position.y if side.y < 0 else room.end.y - 1)
	var cells: Array[Vector2i] = []
	for i in n:
		for j in n - i:
			cells.append(corner - side * Vector2i(i, j))
	var beside := corner - Vector2i(side.x * n, 0)
	for cell in cells:
		if map.grid[cell] not in ["floor", "barrel", "crate"] or keep.any(func(kept: Rect2i) -> bool: return kept.has_point(cell)):
			return
	for cell in cells:
		if map.grid[cell] != "floor" and map.grid[beside] == "floor":
			map.grid[beside] = map.grid[cell]
		map.grid[cell] = "wall"
	for i in n + 1:
		var torch := Vector2i(corner.x - side.x * i, corner.y + side.y)
		if map.grid[torch] == "lamp":
			map.grid[torch] = "wall"
			map.grid[torch - Vector2i(side.x * (n + 1 - i), 0)] = "lamp"
			return


## A bay in `room`'s wall to the north (`way` -1) or the south, `long` cells
## of it if there are as many clear of its torches and corners, set `along`
## them (0 to 1); one of four or more goes a second row in, its corners cut.
static func _bay(map: MapData, room: Rect2i, way: int, long: int, along: float, keep: Array[Rect2i]) -> void:
	var row := room.position.y - 1 if way < 0 else room.end.y
	var from := room.position.x + 3
	var to := room.end.x - 3
	for x in range(room.position.x, room.end.x):
		if map.grid[Vector2i(x, row)] == "lamp":
			if x < room.get_center().x:
				from = maxi(from, x + 2)
			else:
				to = mini(to, x - 1)
	long = mini(long, to - from)
	if long < 2:
		return
	var x := from + roundi((to - from - long) * along)
	for deep: int in ([2, 1] if long >= 4 else [1]):
		var bay := Rect2i(x, row if way > 0 else row - deep + 1, long, deep)
		if bay.position.y < 3 or not _takes(map, room, bay) or keep.any(func(kept: Rect2i) -> bool: return kept.intersects(bay)):
			continue
		_carve(map, Rect2i(x, row, long, 1))
		if deep == 2:
			_carve(map, Rect2i(x + 1, row + way, long - 2, 1))
		return


## The ways between the rooms bent at a slant: where one turns, its outer
## corner filled in and its inner one taken off, none of it by a ford or a
## torch.
static func _eased(map: MapData, rooms: Array[Rect2i], fords: Array[Rect2i]) -> void:
	var was := map.grid.duplicate()
	for cell: Vector2i in was:
		if was[cell] not in ["floor", "wall"] or rooms.any(func(room: Rect2i) -> bool: return room.has_point(cell)) or fords.any(func(ford: Rect2i) -> bool: return ford.has_point(cell)):
			continue
		if was.get(cell + Vector2i.LEFT) == "lamp" or was.get(cell + Vector2i.RIGHT) == "lamp":
			continue
		for side: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]:
			var across := Vector2i(side.x, 0)
			var down := Vector2i(0, side.y)
			if [cell + across, cell + down, cell + side].all(func(open: Vector2i) -> bool: return was.get(open) == "floor") and [cell - across, cell - down].all(func(shut: Vector2i) -> bool: return was.get(shut) == "wall"):
				map.grid[cell] = "wall" if was[cell] == "floor" else "floor"


static func _carve(map: MapData, rect: Rect2i) -> void:
	for cy in range(rect.position.y, rect.end.y):
		for cx in range(rect.position.x, rect.end.x):
			map.grid[Vector2i(cx, cy)] = "floor"


## A hall two cells wide from one room's east wall to the next room's west
## wall, turning once in the gap when the rooms don't line up. Returns the
## room cells it opens onto (kept clear of furniture).
static func _hall(map: MapData, from: Rect2i, to: Rect2i, rng: RandomNumberGenerator) -> Array[Vector2i]:
	var leave := rng.randi_range(from.position.y + 1, from.end.y - HALL - 1)
	var arrive := rng.randi_range(to.position.y + 1, to.end.y - HALL - 1)
	var turn := (from.end.x + to.position.x) / 2
	_carve(map, Rect2i(from.end.x, leave, turn - from.end.x + HALL, HALL))
	_carve(map, Rect2i(turn, mini(leave, arrive), HALL, absi(arrive - leave) + HALL))
	_carve(map, Rect2i(turn, arrive, to.position.x - turn, HALL))
	var openings: Array[Vector2i] = []
	for i in HALL:
		openings.append(Vector2i(from.end.x - 1, leave + i))
		openings.append(Vector2i(to.position.x, arrive + i))
	return openings


## Torches on the north wall's face by the corners (in the wall, PIX-291:
## standing on the room's top row they read as a box set on the floor),
## barrels and a pot by the south wall, never in a doorway's way.
static func _furnish(map: MapData, room: Rect2i, keep_clear: Array, rng: RandomNumberGenerator) -> void:
	var spots := [
		[Vector2i(room.position.x + 1, room.position.y - 1), "lamp"],
		[Vector2i(room.end.x - 2, room.position.y - 1), "lamp"],
		[Vector2i(room.position.x, room.end.y - 1), "barrel"],
		[Vector2i(room.end.x - 1, room.end.y - 1), "crate" if rng.randf() < 0.5 else "barrel"],
		[Vector2i(room.position.x + 1, room.end.y - 1), "barrel"],
	]
	for spot: Array in spots:
		var cell: Vector2i = spot[0]
		var crowded := false
		for other: Vector2i in keep_clear:
			if absi(other.x - cell.x) <= 1 and absi(other.y - cell.y) <= 1:
				crowded = true
		# A torch only in the wall itself, over the room.
		if spot[1] == "lamp" and map.grid.get(cell, "") != "wall":
			crowded = true
		if not crowded and (spot[1] == "lamp" or rng.randf() < 0.6):
			map.grid[cell] = spot[1]
