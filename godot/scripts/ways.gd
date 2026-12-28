class_name Ways
## areas: travel
## The ways between maps (PIX-269: "it isn't clear where to walk to go on").
## Every portal that takes the hero to another map or a dungeon, read as one
## way on: an opening at the map's edge (its portal cells side by side), a
## cave mouth, a gate set in the rock or a rampart, a door, the stairs up out
## of a cave. Each knows the step that takes the hero through it and the
## cell they come at it from.
## A way on is the land itself (Tom, 2026-10-10: "I still don't like the
## door between maps"): the cliffs part and the road runs out through them,
## a cave is a dark mouth in the rock. No signpost names it and no frame or
## torch marks it; the place's name shows once the hero is there
## (PlaceTitle). What is built on a way is the Ashen Mountain's gate, its
## portcullis down while the story bars it, and Pixelheim's own gate in its
## rampart (PIX-248, Rampart), three wide between its towers, the road
## running on through it and its torches the village's lamps.
## A house in the Reach opens onto a room, and the dungeon is down in its
## cellar (PIX-256: "strange to walk into a house and find a dungeon"): a
## stairwell in the room's floor is a way "down", which asks before it takes
## the hero (going_down), its question naming where it goes.
## Pure: MapView draws the gate in the rock; the world turns the hero on
## arrival to face into the new map (arrival_facing).

const NOWHERE := Vector2i(-1, -1)
const STEPS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
## How far round what is to be covered kept_open looks for a way round it.
const KEPT_BOX := 3


## The door a hero at `at`, walking a straight `way` into the wall, has a
## shoulder over (PIX-434: a door is a cell wide and the hero's body nearly
## so; a few pixels to the side the wall caught them, the nameplate up and
## nothing happening), or NOWHERE: a way on, the house's shut door, or a gate
## a cell wide under an arch drawn nearly two (Greyhold's).
static func door_by_shoulder(map: MapData, at: Vector2, way: Vector2i, half_body: float) -> Vector2i:
	var across := Vector2i(absi(way.y), absi(way.x))
	var ahead := Vector2i((at / MapView.TILE).floor()) + way
	for side: int in [0, -1, 1]:
		var door := ahead + across * side
		var is_door := map.portals.has(door) or (map.id == "town" and door == Town.house_door()) or Rampart.on_road(map.grid, door)
		if is_door and absf((at - MapView.center(door)).dot(Vector2(across))) < MapView.TILE / 2.0 + half_body:
			return door
	return NOWHERE


## The step across that takes a hero at `at`, walking a straight `way`, past
## the wall's corner that caught their feet (`feet`, from `at`), or ZERO
## (PIX-568: the cell ahead was open floor and the hero stopped dead before
## it, a blow having left them two pixels low, their feet's edge on the
## corner of the wall beside the way). The feet are narrower than a cell, so
## they straddle two lanes at most: when the way ahead is open in one and
## wall in the other, and no more than half the feet are over the wall's,
## they step across into the open one. The feet decide, not the hero's own
## cell: they hang seven pixels under the position and one above it, and a
## corner catches from above as it does from below.
static func past_corner(map: MapData, at: Vector2, way: Vector2i, feet: Rect2) -> Vector2:
	var across := Vector2(absi(way.y), absi(way.x))
	var from := (at + feet.position).dot(across)
	var to := (at + feet.end).dot(across)
	var edge := floorf(to / MapView.TILE) * MapView.TILE
	if edge <= from or edge == to:
		return Vector2.ZERO
	var ahead := Vector2i((at / MapView.TILE).floor()) + way
	var low := ahead * Vector2i(absi(way.x), absi(way.y)) + Vector2i(across) * (int(edge / MapView.TILE) - 1)
	var open_low := map.is_walkable(low)
	if open_low == map.is_walkable(low + Vector2i(across)):
		return Vector2.ZERO
	var over := edge - to if open_low else edge - from
	return across * over if absf(over) <= (to - from) / 2.0 else Vector2.ZERO


## Every way on from `map`, in the map's own order (its portals list a way's
## road cell first): [{"cells": [Vector2i], "at": Vector2i, "kind": "edge" |
## "cave" | "gate" | "door" | "stairs" | "down" (a room's stair), "rock":
## bool (a gate in the rock), "out": Vector2i (the step through), "from":
## Vector2i (the cell the hero comes at it from), "to": the portal's
## target}].
static func on(map: MapData) -> Array[Dictionary]:
	var ways: Array[Dictionary] = []
	var seen := {}
	for cell: Vector2i in map.portals:
		if seen.has(cell):
			continue
		var cells := _opening(map, cell)
		for part: Vector2i in cells:
			seen[part] = true
		var kind := kind_of(map, cell)
		var way := {"cells": cells, "at": _middle(map, cells), "kind": kind, "to": map.portals[cell]}
		way["rock"] = kind == "gate" and _in_rock(map, way["at"])
		way["out"] = _out(map, way)
		way["from"] = (way["at"] as Vector2i) - (way["out"] as Vector2i)
		ways.append(way)
	return ways


## A room or a hut: four walls round a floor, its door the one way out.
static func indoors(map: MapData) -> bool:
	return RoomArt.is_room(map.id) or (map.style != "cave" and not PunyTerrain.is_outdoor(map.grid))


## What a portal cell is, as a way: a cave mouth (the stairs up, in a cave),
## the stairs down from a room, a gate (in a rampart or in the rock), a
## door, or an opening at the edge.
static func kind_of(map: MapData, cell: Vector2i) -> String:
	var tile := map.tile_at(cell)
	if tile == "stairwell":
		return "down"
	if tile == "cave":
		return "stairs" if map.style == "cave" else "cave"
	if tile.begins_with("door"):
		if indoors(map):
			return "door"
		return "gate" if Rampart.is_gate(map.grid, cell) or _in_rock(map, cell) else "door"
	if cell.x == 0 or cell.y == 0 or cell.x == map.size.x - 1 or cell.y == map.size.y - 1:
		return "edge"
	return "door"


## Whether the story keeps a way shut for this hero (`barred` on its
## portal): the Ashen Mountain's gate (true) until Maren's promise, the
## Kings' Vault's door ("vault", PIX-257) until the dragon is freed.
static func barred(target: Dictionary, progression: ProgressionState, settlement: SettlementState) -> bool:
	var why: Variant = target.get("barred", false)
	if why is bool:
		return why and not Relics.gate_open(progression)
	if str(why) == Vault.DUNGEON:
		return not Vault.door_open(progression, settlement)
	return false


## What a barred way says to a hero who tries it.
static func barred_line(target: Dictionary) -> String:
	return Vault.barred_line() if str(target.get("barred", "")) == Vault.DUNGEON else Relics.barred_line()


## The place a way leads to, in the player's language: a map's place name
## (the waypoints' list names places the same way) - what a stair's
## question asks about.
static func place_of(target: Dictionary) -> String:
	if String(target.get("kind", "")) == "map":
		return Catalog.place_name(String(target["mapId"]))
	return ""


## Which way the hero faces arriving on `arrival` from `from_map`: away
## from the way back (the nearest portal there that leads to `from_map`),
## along the longer of the two ways first, onto open ground; else the way
## they walked in (`facing`), else any way that's open.
static func arrival_facing(map: MapData, arrival: Vector2i, from_map: String, facing: Vector2) -> Vector2:
	var back := NOWHERE
	var best := INF
	for cell: Vector2i in map.portals:
		if String(map.portals[cell].get("mapId", "")) != from_map:
			continue
		var distance := Vector2(cell - arrival).length()
		if distance < best:
			best = distance
			back = cell
	var order: Array[Vector2i] = []
	if back != NOWHERE:
		var away := arrival - back
		var across := Vector2i(signi(away.x), 0)
		var down := Vector2i(0, signi(away.y))
		order.append_array([across, down] if absi(away.x) > absi(away.y) else [down, across])
	order.append(Vector2i(facing))
	order.append_array(STEPS)
	for step: Vector2i in order:
		if step != Vector2i.ZERO and open_ground(map, arrival + step):
			return Vector2(step)
	return facing


## How far under the ground a map lies: 0 under the sky or in a room, 1 in
## a cave or a cellar, deeper on a dungeon's floors, one step a floor
## (PIX-255: the sea cave's grotto lies 3 down).
static func depth(map: MapData) -> int:
	if Depths.number(map.id) > 0:
		return Depths.number(map.id)
	return 1 if map.style == "cave" else 0


## Whether the way from `from` to `to` goes down under the ground (into a
## cave, a cellar, a dungeon's floor or the next one down): the change of
## scene keeps a brief dark there, the mood of going under (One Reach,
## PIX-269). Every other way, and every way back up, dissolves.
static func goes_under(from: MapData, to: MapData) -> bool:
	return depth(to) > depth(from)


## Whether `cell` is a way down from a room (a stairwell that leads
## somewhere): walking onto it, or E facing it, asks first.
static func goes_down(map: MapData, cell: Vector2i) -> bool:
	return map.portals.has(cell) and kind_of(map, cell) == "down"


## Half the width of a stairwell as it is drawn, to its rim: more than its
## cell's.
const STEPS_WIDE := 14.0


## The cell a hero at `at` stands on: a stairwell's from anywhere on its steps
## (on their right end nothing happened).
static func underfoot(map: MapData, at: Vector2) -> Vector2i:
	var cell := Vector2i((at / MapView.TILE).floor())
	for beside: Vector2i in [cell + Vector2i.LEFT, cell + Vector2i.RIGHT]:
		if goes_down(map, beside) and absf(at.x - MapView.center(beside).x) < STEPS_WIDE:
			return beside
	return cell


## Whether the way at `cell` asks before it takes the hero (going_down): a way
## down, or the way out risen where a boss fell - right beside the hero, it
## took them out of the dungeon at a touch, past the chest they had yet to open.
static func asks(map: MapData, cell: Vector2i) -> bool:
	return goes_down(map, cell) or Depths.risen_at(map, cell)


static var _below := {}


## Where the stairs in a room go down to (PIX-256): the map under `map_id`,
## or "" for a room with none and any other map. Learned once per map.
static func below(map_id: String) -> String:
	if not _below.has(map_id):
		var under := ""
		if RoomArt.is_room(map_id):
			var room := MapData.load_by_id(map_id)
			for cell: Vector2i in room.portals:
				if goes_down(room, cell):
					under = String(room.portals[cell].get("mapId", ""))
		_below[map_id] = under
	return _below[map_id]


## The question a way down asks (PIX-256), as a conversation with no face:
## {id, name, lines, choices}; the first answer goes down. One page, the
## question on it with its answers: the stairs under a place the story knows
## say what's below before they ask.
static func going_down(map: MapData, cell: Vector2i) -> Dictionary:
	if Depths.risen_at(map, cell):
		return {
			"id": "way_out",
			"name": Text.t("Way out"),
			"lines": [Text.t("%s. Nothing left behind?") % Depths.shortcut_on(map.id)["sign"]],
			"choices": [Text.t("Leave"), Text.t("Stay")],
		}
	var target: Dictionary = map.portals.get(cell, {})
	var to := String(target.get("mapId", ""))
	# A deep floor (PIX-643) says which, and what it forges: the lower stair
	# leads to the deepest tier reached.
	var line := Depths.way_down(to) if Depths.below(to) > 0 else Text.t("Go down into %s?") % Text.mid(place_of(target))
	match map.id:
		"observatory":
			line = Text.t("Liane's stair goes down through the floor, and the cold comes up it like a draught.") + " " + line
		"keep":
			line = Text.t("The keep's stair goes down to the cellars, where something still stands the old watch.") + " " + line
	return {
		"id": "way_down",
		"name": Text.t("The stairs"),
		"lines": [line],
		"choices": [Text.t("Go down"), Text.t("Stay")],
	}


## How far from where a save stood the hero may wake when that ground is
## gone.
const NEARBY := 6


## Where a hero saved at `cell` stands when the save loads (PIX-256): there,
## on open ground the map's way in reaches; off a doorway onto the open
## ground beside it (below first, the way out of a door), so a save made in
## the frame of a door that now leads somewhere else wakes outside it; on
## the nearest open ground within NEARBY that the map's way in reaches,
## where the ground is rock or wood now (One Reach, PIX-269: the roads out
## of four regions moved along their edges, and the cliff closed over the
## old ones) or wall, or lies outside it (PIX-248: Pixelheim's rampart is
## one wall a row further in, its fields beyond it, and a save in the old
## slot through the double wall stands among them); else the map's spawn.
## The save's format is the same (web v4): only where it wakes moves.
static func standing(map: MapData, cell: Vector2i) -> Vector2i:
	var reached := _walked_from(map, map.spawn)
	if open_ground(map, cell) and reached.has(cell):
		return cell
	if map.portals.has(cell):
		for step: Vector2i in [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]:
			if open_ground(map, cell + step) and reached.has(cell + step):
				return cell + step
	for radius in range(1, NEARBY + 1):
		var best := NOWHERE
		for y in range(-radius, radius + 1):
			for x in range(-radius, radius + 1):
				var near := cell + Vector2i(x, y)
				if maxi(absi(x), absi(y)) != radius or not open_ground(map, near) or not reached.has(near):
					continue
				if best == NOWHERE or Vector2(near - cell).length() < Vector2(best - cell).length():
					best = near
		if best != NOWHERE:
			return best
	return map.spawn


## Every cell a walk from `from` reaches without being taken anywhere: in
## `within` when it is given, `shut` standing in the way too.
static func _walked_from(map: MapData, from: Vector2i, within := Rect2i(), shut := {}) -> Dictionary:
	var seen := {from: true}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty():
		var here: Vector2i = queue.pop_back()
		for step: Vector2i in STEPS:
			var next := here + step
			if not seen.has(next) and open_ground(map, next) and not shut.has(next) and (not within.has_area() or within.has_point(next)):
				seen[next] = true
				queue.append(next)
	return seen


## Whether `cells` can be covered, `shut` covered too, and every way on be
## walked to as before (PIX-554: a camp and its stash filled the mountain
## road's one passage, and the forge and the Vault were cut off for good).
## A walk through them comes in and goes out at the open cells beside them,
## so they may be covered while those still join without them, near by
## (in the box KEPT_BOX cells round them): a way round further off isn't
## seen, so it errs on the side of shut. Nor right beside a way on. Most are
## settled by the cells right round them alone (_goes_round). `cells`: one,
## or a row of them side by side (a tent).
static func kept_open(map: MapData, cells: Array[Vector2i], shut := {}) -> bool:
	if map.spawn in cells:
		return false
	var box := Rect2i(cells[0], Vector2i.ONE)
	for cell: Vector2i in cells:
		box = box.merge(Rect2i(cell, Vector2i.ONE))
	var round := _round(box)
	var open: Array[bool] = []
	var beside: Array[Vector2i] = []
	for cell: Vector2i in round:
		open.append(open_ground(map, cell) and not shut.has(cell))
		if _by(box, cell):
			if map.portals.has(cell):
				return false
			if open[-1]:
				beside.append(cell)
	if beside.is_empty() or _goes_round(box, round, open):
		return true
	var covered := shut.duplicate()
	for cell: Vector2i in cells:
		covered[cell] = true
	var walk := _walked_from(map, beside[0], box.grow(KEPT_BOX), covered)
	return beside.all(func(cell: Vector2i) -> bool: return walk.has(cell))


## The cells round `box`, one after the other all the way round.
static func _round(box: Rect2i) -> Array[Vector2i]:
	var a := box.position - Vector2i.ONE
	var b := box.end
	var out: Array[Vector2i] = []
	for x in range(a.x, b.x):
		out.append(Vector2i(x, a.y))
	for y in range(a.y, b.y):
		out.append(Vector2i(b.x, y))
	for x in range(b.x, a.x, -1):
		out.append(Vector2i(x, b.y))
	for y in range(b.y, a.y, -1):
		out.append(Vector2i(a.x, y))
	return out


## Whether a cell round `box` is a step off it (not at a corner).
static func _by(box: Rect2i, cell: Vector2i) -> bool:
	return box.has_point(Vector2i(cell.x, box.position.y)) or box.has_point(Vector2i(box.position.x, cell.y))


## Whether the open cells beside `box` all join by the open cells right
## round it (`round`, which are `open`; one run of them holds every one):
## then a walk goes round, and nothing further need be looked at.
static func _goes_round(box: Rect2i, round: Array[Vector2i], open: Array[bool]) -> bool:
	var start := open.rfind(false)
	var runs := 0
	var counted := false
	for i in range(start + 1, start + 1 + round.size()):
		var cell := round[i % round.size()]
		if not open[i % round.size()]:
			counted = false
		elif not counted and _by(box, cell):
			counted = true
			runs += 1
	return runs <= 1


## Ground the hero can stand on that doesn't take them anywhere.
static func open_ground(map: MapData, cell: Vector2i) -> bool:
	return map.is_walkable(cell) and not map.portals.has(cell)


## The portal cells of one way: `cell` and the portals beside it, side by
## side, that lead to the same place.
static func _opening(map: MapData, cell: Vector2i) -> Array[Vector2i]:
	var target: Dictionary = map.portals[cell]
	var cells: Array[Vector2i] = [cell]
	var queue: Array[Vector2i] = [cell]
	while not queue.is_empty():
		var here: Vector2i = queue.pop_front()
		for step: Vector2i in STEPS:
			var next := here + step
			if next in cells or not map.portals.has(next) or map.portals[next] != target:
				continue
			cells.append(next)
			queue.append(next)
	return cells


## A way's middle: its road cell (the first the map lists), else the middle
## of its cells.
static func _middle(map: MapData, cells: Array[Vector2i]) -> Vector2i:
	for cell: Vector2i in cells:
		if map.tile_at(cell) == "path":
			return cell
	var sorted := cells.duplicate()
	sorted.sort()
	return sorted[sorted.size() >> 1]


## The step that takes the hero through a way: off the map at its edge,
## else from the open ground before it into it (the road's side first, then
## the side facing the middle of the map).
static func _out(map: MapData, way: Dictionary) -> Vector2i:
	var at: Vector2i = way["at"]
	if way["kind"] == "edge":
		if at.x == 0:
			return Vector2i.LEFT
		if at.x == map.size.x - 1:
			return Vector2i.RIGHT
		return Vector2i.UP if at.y == 0 else Vector2i.DOWN
	var middle := Vector2(map.size) / 2.0
	var best := Vector2i.ZERO
	var score := -INF
	for step: Vector2i in STEPS:
		var before := at - step
		if not open_ground(map, before):
			continue
		var value := (10.0 if map.tile_at(before) == "path" else 0.0) + Vector2(-step).dot((middle - Vector2(at)).normalized())
		if value > score:
			score = value
			best = step
	return best if best != Vector2i.ZERO else Vector2i.UP


## A gate with rock on both its sides (the mountain's), not in a rampart.
static func _in_rock(map: MapData, cell: Vector2i) -> bool:
	var rock := func(step: Vector2i) -> bool: return map.tile_at(cell + step) == "mountain"
	return (rock.call(Vector2i.LEFT) and rock.call(Vector2i.RIGHT)) or (rock.call(Vector2i.UP) and rock.call(Vector2i.DOWN))
