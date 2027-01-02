class_name Skyline
## areas: travel field
## The village seen from its road. The overworld holds Pixelheim as one block
## of roof inside a rampart, and it was drawn there as a scale model (PIX-248):
## all of the town shrunk into it, the hero as tall as its houses, the trees
## and the post hut beside it whole. Now the ring is a window on the town
## itself, at its own size: the part of it past its north gate, each cell of
## the town TOWN_AT further on, so the gate is the same place from both sides.
## Odo's shop stands left of the avenue and the inn right of it, Upper Street
## runs across behind them, and of the hall only what rises over the ring's
## south wall is seen.
##
## Nothing is drawn twice: what stands in the window is what the town's own map
## plans at that hour of its story (KeptGround.skyline) - its ground and paving,
## its lamps, flower beds and yards, its houses, its ruins - moved, and the
## same layers draw it. A house the ring's side walls would cut is left out,
## and something GROWS in its place. The townsfolk in it are Folk's to stand there
## (Folk.PAST), where it `shows` them.
##
## Pure: MapView draws what this plans; the block's cells stay what they were,
## so nothing is walked on and its doors are no doors.

## The town's cells on the overworld: its gate stands on the ring's.
const TOWN_AT := Vector2i(8, 40)
## What the town is seen from.
const ROAD := "overworld"
## How much nearer the top of the south wall the hall comes than it stands in
## town, in pixels: its slates show over it, not the ridge alone, which read
## as a second wall.
const RISES := 11
## What grows where the walls would cut a house (the alchemist's, the smithy):
## town cell -> which of Woods' family. Low by the streets, taller against the
## south wall; no crown reaches the gate or the avenue.
const GROWS := {
	Vector2i(26, 16): "oak_small_1", Vector2i(28, 16): "bush_1", Vector2i(27, 14): "sapling_1", Vector2i(29, 14): "flower_lilac_1",
	Vector2i(56, 16): "birch_1", Vector2i(54, 16): "oak_4", Vector2i(51, 16): "bush_berry", Vector2i(56, 14): "bush_2",
	Vector2i(53, 13): "flower_red_1", Vector2i(52, 14): "sapling_2",
}
## The grand avenue's third pair of lamps: too far in for anyone outside the
## walls to see, and two lights more than a block of the ground takes beside
## the Reach's own (test_night_light).
const UNSEEN := [Vector2i(38, 10), Vector2i(42, 10)]


## How far everything moves, in pixels, as the hero walks through the gate from
## map `from` to map `to`, for what both draw to stay where it stood; ZERO
## between any two others.
static func moved(from: String, to: String) -> Vector2:
	if from == ROAD and to == "town":
		return Vector2(-TOWN_AT * MapView.TILE)
	if from == "town" and to == ROAD:
		return Vector2(TOWN_AT * MapView.TILE)
	return Vector2.ZERO


## The way through the gate on `map`: {"at", its middle cell, "to", where its
## portal leads}; {} on any other map.
static func gate(map: MapData) -> Dictionary:
	var cells: Array[Vector2i] = []
	for cell: Vector2i in map.portals:
		if moved(map.id, String(map.portals[cell].get("mapId", ""))) != Vector2.ZERO:
			cells.append(cell)
	if cells.is_empty():
		return {}
	cells.sort()
	var middle := cells[cells.size() / 2]
	return {"at": middle, "to": map.portals[middle]}


## The village in the overworld's block, in the overworld's cells (empty
## without one), from the `town` planned as its own map is, at its `age`:
## - block: the block, rampart included;
## - ground: cell -> the tile its ground is drawn as;
## - look: the same in the town's cells and a little past them, which the
##   lawn's tufts are dealt from (KeptGround._detail_rows), so they are its own;
## - rampart: the ring round it and its gatehouse (Rampart.plan, in the town's
##   cells, so its faces are the town's);
## - houses, frames: MapView's homes and frames. A house keeps its "board",
##   and says how much of its foot the south wall hides ("sunk", pixels);
## - roofs: cell -> the roof kind of the house on it (the book's page);
## - props, flat, drawn: MapProps.plan's, each prop with the town's "look";
## - pieces: the yards' (Hamlet.plan's pieces);
## - streets, worn, trodden: the paving (Streets);
## - growth: cell -> what GROWS there.
static func plan(grid: Dictionary, town: MapView, age: int) -> Dictionary:
	var out := {
		"block": block(grid), "ground": {}, "look": {}, "rampart": {}, "houses": [] as Array[Dictionary], "frames": [] as Array[Dictionary],
		"roofs": {}, "props": [], "flat": {}, "drawn": {}, "pieces": [], "streets": {}, "worn": {}, "trodden": {}, "growth": {},
	}
	var outer: Rect2i = out["block"]
	if not outer.has_area():
		return out
	var ring := Rect2i(outer.position - TOWN_AT, outer.size)
	var window := ring.grow(-1)
	out["rampart"] = _rampart(grid, ring, town.rampart.get("gates", []).any(func(gate: Dictionary) -> bool: return gate["piece"] == Rampart.BURNT))
	var cut: Array[Rect2i] = []
	for kind: String in ["houses", "frames"]:
		for house: Dictionary in town.homes if kind == "houses" else town.frames:
			var rect: Rect2i = house["rect"]
			if not rect.intersects(window):
				continue
			var sunk := rect.end.y - window.end.y
			if rect.position.x < window.position.x or rect.end.x > window.end.x or (sunk > 0 and kind == "frames"):
				cut.append(rect)
				continue
			var seen := house.duplicate()
			seen["rect"] = Rect2i(rect.position + TOWN_AT, rect.size)
			# No door marks a frame going up, and none is seen behind the wall.
			seen["door"] = house["door"] + TOWN_AT if house["door"].x >= 0 and sunk <= 0 else Vector2i(-1, -1)
			if sunk > 0:
				seen["sunk"] = sunk * MapView.TILE - RISES
			for board: Dictionary in town.door_signs:
				if board["door"] == house["door"]:
					seen["board"] = board["label"]
			out[kind].append(seen)
			if kind == "houses":
				for cell in _cells(rect.intersection(window)):
					out["roofs"][cell + TOWN_AT] = house["kind"]
	var look := town.look()
	for cell in _cells(window.grow(Scatter.BY_WOODS)):
		out["look"][cell] = "grass" if _within(cut, cell) else String(look.get(cell, "grass"))
		if window.has_point(cell):
			out["ground"][cell + TOWN_AT] = out["look"][cell]
	for cell: Vector2i in GROWS:
		if window.has_point(cell):
			out["growth"][cell + TOWN_AT] = GROWS[cell]
	var shown := func(cell: Vector2i) -> bool: return window.has_point(cell) and not _within(cut, cell)
	for prop: Dictionary in town.outdoor_props["props"].filter(func(prop: Dictionary) -> bool: return shown.call(prop["cell"]) and prop["cell"] not in UNSEEN):
		out["props"].append(prop.merged({"cell": prop["cell"] + TOWN_AT, "covers": _moved_all(prop["covers"]), "look": PropsLayer.look_of(town, prop)}, true))
	for piece: Dictionary in town.hamlet["pieces"]:
		if not piece.has("hung") and (piece["cells"] as Array).all(shown):
			var there := piece.merged({"cell": piece["cell"] + TOWN_AT, "cells": _moved_all(piece["cells"])}, true)
			# The report counts the Reach's own farmland by its sets.
			there.erase("set")
			out["pieces"].append(there)
	var streets := Streets.plan("town", town.data.grid, age)
	var laid := {
		"flat": town.outdoor_props["flat"], "drawn": town.outdoor_props["drawn"],
		"streets": streets, "worn": Streets.worn("town", town.data.grid, streets, age), "trodden": Streets.trodden("town"),
	}
	for what: String in laid:
		for cell: Vector2i in laid[what]:
			if shown.call(cell):
				out[what][cell + TOWN_AT] = laid[what][cell]
	return out


## Whether somebody on `cell` of the overworld would be seen past the gate of a `village`
## (plan): on its ground, by no house of it and under nothing that GROWS there.
static func shows(village: Dictionary, cell: Vector2i) -> bool:
	return village["ground"].has(cell) and not village["growth"].has(cell) \
		and not (village["houses"] + village["frames"]).any(func(house: Dictionary) -> bool: return (house["rect"] as Rect2i).has_point(cell))


## The block the town stands in on `grid`: its roofs and the rampart round
## them (Rect2i() when there are none).
static func block(grid: Dictionary) -> Rect2i:
	var low := Vector2i(1 << 20, 1 << 20)
	var high := Vector2i(-1, -1)
	for cell: Vector2i in grid:
		if String(grid[cell]).begins_with("roof"):
			low = Vector2i(mini(low.x, cell.x), mini(low.y, cell.y))
			high = Vector2i(maxi(high.x, cell.x), maxi(high.y, cell.y))
	if high.x < 0:
		return Rect2i()
	var rect := Rect2i(low, high - low + Vector2i.ONE)
	for side: int in [SIDE_TOP, SIDE_BOTTOM, SIDE_LEFT, SIDE_RIGHT]:
		while _edge(rect.grow_side(side, 1), side).all(func(cell: Vector2i) -> bool: return grid.get(cell, "") in PunyTerrain.RAMPART):
			rect = rect.grow_side(side, 1)
	return rect


## The cells along one side of `rect`, inside it.
static func _edge(rect: Rect2i, side: int) -> Array[Vector2i]:
	match side:
		SIDE_TOP: return _cells(Rect2i(rect.position, Vector2i(rect.size.x, 1)))
		SIDE_BOTTOM: return _cells(Rect2i(rect.position.x, rect.end.y - 1, rect.size.x, 1))
		SIDE_LEFT: return _cells(Rect2i(rect.position, Vector2i(1, rect.size.y)))
	return _cells(Rect2i(rect.end.x - 1, rect.position.y, 1, rect.size.y))


static func _cells(rect: Rect2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			out.append(Vector2i(x, y))
	return out


static func _within(rects: Array[Rect2i], cell: Vector2i) -> bool:
	return rects.any(func(rect: Rect2i) -> bool: return rect.has_point(cell))


static func _moved_all(cells: Array) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for cell: Vector2i in cells:
		out.append(cell + TOWN_AT)
	return out


## One ring of the town's rampart round the block, where the overworld's band
## is two thick, planned on the town's cells as `ring` (Rampart.plan): the same
## stones over the gate's either side, and the gatehouse where the doors are;
## `ashen` while the ruins stand.
static func _rampart(grid: Dictionary, ring: Rect2i, ashen: bool) -> Dictionary:
	var wall := {}
	for side: int in [SIDE_TOP, SIDE_BOTTOM, SIDE_LEFT, SIDE_RIGHT]:
		for cell in _edge(ring, side):
			wall[cell] = grid[cell + TOWN_AT]
	var planned := Rampart.plan(wall, "town", ashen, Realm.on_walls(GameState.settlement))
	# What stands on this ring alone: the steps up the town's wall are elsewhere.
	var covers: Array = planned["covers"].filter(func(cell: Vector2i) -> bool: return ring.grow(1).has_point(cell))
	var out := {"pieces": {}, "towers": {}, "gates": [], "steps": {}, "covers": _moved_all(covers)}
	for what: String in ["pieces", "towers"]:
		for cell: Vector2i in planned[what]:
			out[what][cell + TOWN_AT] = planned[what][cell]
	for gate: Dictionary in planned["gates"]:
		out["gates"].append({"piece": gate["piece"], "cells": _moved_all(gate["cells"]), "towers": _moved_all(gate["towers"]), "tops": _moved_all(gate["tops"])})
	return out
