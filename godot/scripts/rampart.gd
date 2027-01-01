class_name Rampart
## areas: town travel +town-age* +overworld* +greyhold*
## The walls people stand behind, and their gates: Pixelheim's rampart, its
## ring seen from the Reach (Skyline) and Greyhold's fort, in its darker
## stone. One wall, drawn once (PIX-248, Tom: "double rempart ça fait bizarre
## à l'intérieur du village et l'entrée est pas claire ni la sortie"): its
## walk on top, its battlements, its face to the south, each cell's picture
## chosen by which of its four neighbours are wall too; a tower at each
## corner and where two walls meet; and where a road runs through, one gatehouse as wide as the road
## and its two towers. The town and its ring draw the same gatehouse, so the
## two read as one place; while the Night of Ash's ruins still stand it is
## the one the fire left, and the Hamlet mends it. All of it stands among the
## actors on its own foot, whoever is behind it seen through it, as the
## houses do. Our own hand's (tools/hand/places.py, WorldArt's `places`).
## `plan` is pure; `raise` draws it.

const TILE := MapView.TILE
const FAMILY := "places"
## The stone each map's wall is built of: the first word of its pictures.
const STONE := {"town": "rampart", "overworld": "rampart", "greyhold": "fort", "demo": "rampart"}
const GATE := {"rampart": "gate_town_open", "fort": "fort_gate_open"}
## The town's gate while the Night of Ash's ruins still stand.
const BURNT := "gate_town_burnt"
## What lies under each gate's arch: its vault, its jambs, its floor.
const WAYS := {"gate_town_open": "gate_town_way", "gate_town_burnt": "gate_town_way", "fort_gate_open": "fort_gate_way"}
const TOWER := {"rampart": "tower", "fort": "fort_tower"}
## A run's plain faces, one cell after the other, never one twice.
const FACES := ["", "_b", "_c", "_b", "", "_c", "", "_b", "", "_c"]
## The faces with something to say, one to a TELLING cells of a run, each in
## its turn: the same one is never twice on the screen.
const TOLD := {"rampart": ["_slit", "_ivy", "_mended", "_slit", "_jackdaw", "_chalk"], "fort": ["_slit", "_crack", "_slit", "_arrows"]}
const TELLING := 8
## A run up the screen, its walk seen from above, its two sides leaning out
## past its cell: what its cells are in turn, more of them than a screen holds
## and never one beside itself, held up by a buttress every sixth or so; and
## the one against a tower's front, where no merlon stands.
const RUN_DOWN := ["_b", "_stay", "_c", "_d", "_broken", "_b", "", "_stay", "_d", "_ivy", "_c", "", "_b", "_stay", "_d", "_mended", "_c"]
const HEAD := "_head"
## The crown's cloth on a run's face, one every so many cells.
const BANNER := "_banner"
const BANNERS := 4
## One of them, its crown sewn on upside down.
const SEWN_WRONG := {"town": Vector2i(28, 2)}
## What is there once in the whole world, by map and cell: the storks' nest on
## one of the town's corners, the cat asleep on its old east wall, and the way
## onto its west one, where Upper Street ends: the steps by the cell their foot
## is on, the parapet open where they come up.
const ONCE := {"town": {Vector2i(82, 43): "tower_storks", Vector2i(82, 15): "rampart_5_cat", Vector2i(1, 10): "rampart_5_landing"}}
const CLIMBS := {"town": {Vector2i(2, 12): "wall_steps"}}
const STEPS := {1: Vector2i.UP, 2: Vector2i.RIGHT, 4: Vector2i.DOWN, 8: Vector2i.LEFT}
## A run across, a run down, and the corners, with where one wall meets another, by `mask`.
const ACROSS := 10
const DOWN := 5
const FAR_END := 4
const CORNERS := [3, 6, 9, 12, 7, 11, 13, 14]
## How many cells wide a layer of wall is: sorted among the actors, each row of
## a layer is one canvas item, and Godot lights one by a few lights only
## (MapView.LIGHT_BLOCK).
const SPAN := MapView.LIGHT_BLOCK
## How many rows a wall stands before. Nobody walks in those of the fort's yard
## its south wall hides, where the hero and the turncoats fought inside the
## masonry; and past a way through a run up the screen the wall is drawn from
## so many cells down, or it stood over the way whole (Greyhold's side gates).
const HIDES := 2

static var _tiles: TileSet
static var _sources := {}
static var _unrimmed: ShaderMaterial


static func _banner(map_id: String, cell: Vector2i, flag: String) -> String:
	var wrong: String = {"red_crown": "_sewn_wrong", "red_letter": "_sewn_wrong_letter"}.get(flag, "")
	return BANNER + (wrong if wrong != "" and SEWN_WRONG.get(map_id) == cell else "_" + flag)


## The wall on `grid` (its cells of PunyTerrain.RAMPART), as drawn: {"pieces":
## {cell: its picture}, "towers": {corner cell: its picture}, "gates": [`gates`'
## and the "piece" each is], "steps": {cell: the flight up to its walk},
## "covers": [cells past the wall a gatehouse or its steps stand on, and the
## fort's yard its wall hides]}. `ashen`: the town still lies in its ruins
## (Town.ruins); `flag`: the one that hangs all along it (Realm.on_walls), ""
## for none.
static func plan(grid: Dictionary, map_id: String, ashen := false, flag := "") -> Dictionary:
	var out := {"pieces": {}, "towers": {}, "gates": gates(grid), "steps": CLIMBS.get(map_id, {}), "covers": []}
	var stone: String = STONE[map_id]
	var once: Dictionary = ONCE.get(map_id, {})
	for cell: Vector2i in grid:
		if grid[cell] != "wall":
			continue
		var sides := mask(grid, cell)
		var behind := _from_far_end(grid, cell)
		if behind < HIDES:
			continue
		if behind == HIDES:
			sides = FAR_END
		var under_tower := sides == DOWN and mask(grid, cell + Vector2i.UP) in CORNERS
		out["pieces"][cell] = "%s_%d%s" % [stone, sides, HEAD if under_tower else _banner(map_id, cell, flag) if flag != "" and sides == ACROSS and posmod(cell.x, BANNERS) == 0 else _face(stone, cell, sides)]
		if sides in CORNERS:
			out["towers"][cell] = once.get(cell, TOWER[stone])
		elif once.has(cell):
			out["pieces"][cell] = once[cell]
		if stone == "fort" and sides == ACROSS:
			for up in range(1, HIDES + 1):
				if grid.get(cell + Vector2i.UP * up, "") == "stone":
					out["covers"].append(cell + Vector2i.UP * up)
	for cell: Vector2i in out["steps"]:
		out["covers"].append_array(HouseArt.cells_from(out["steps"][cell], cell))
	for gate: Dictionary in out["gates"]:
		gate["piece"] = BURNT if ashen else GATE[stone]
		out["covers"].append_array(gate["tops"])
	return out


## How many cells of wall lie between `cell` and its run's far end, where the
## wall begins again past a way; more than HIDES for any further, or for none.
static func _from_far_end(grid: Dictionary, cell: Vector2i) -> int:
	for up in HIDES + 1:
		if grid.get(cell + Vector2i.UP * up, "") != "wall":
			break
		if mask(grid, cell + Vector2i.UP * up) == FAR_END:
			return up
	return HIDES + 1


## The face of a run's `cell`, its neighbours `sides`: plain, or one with
## something to say; none for a corner or an end.
static func _face(stone: String, cell: Vector2i, sides: int) -> String:
	if sides == DOWN:
		return RUN_DOWN[posmod(cell.y + cell.x * 3, RUN_DOWN.size())]
	if sides != ACROSS:
		return ""
	var stretch := floori(cell.x / float(TELLING))
	# Clear of the stretch's ends, so no two of them stand side by side.
	if posmod(cell.x, TELLING) == 1 + absi(hash([stretch, cell.y])) % (TELLING - 2):
		var told: Array = TOLD[stone]
		return told[posmod(stretch + cell.y, told.size())]
	return FACES[posmod(cell.x + cell.y * 3, FACES.size())]


## Which of `cell`'s four neighbours are wall or gate too (STEPS' bits).
static func mask(grid: Dictionary, cell: Vector2i) -> int:
	var bits := 0
	for bit: int in STEPS:
		if String(grid.get(cell + STEPS[bit], "")) in PunyTerrain.RAMPART:
			bits |= bit
	return bits


## Every gate in a wall running across: a run of doors side by side with
## wall at both its ends, the road going on through it on one side at least.
## Its towers are the wall at its ends, their tops the cells above them.
static func gates(grid: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var cells: Array = grid.keys()
	cells.sort()
	for cell: Vector2i in cells:
		if not _door(grid, cell) or _door(grid, cell + Vector2i.LEFT):
			continue
		var run: Array[Vector2i] = [cell]
		while _door(grid, run[-1] + Vector2i.RIGHT):
			run.append(run[-1] + Vector2i.RIGHT)
		var west := cell + Vector2i.LEFT
		var east: Vector2i = run[-1] + Vector2i.RIGHT
		if grid.get(west, "") != "wall" or grid.get(east, "") != "wall":
			continue
		out.append({"cells": run, "towers": [west, east], "tops": [west + Vector2i.UP, east + Vector2i.UP]})
	return out


## Whether the door at `cell` is a gate in a wall, not a hut's: more than three
## cells of wall and gate in a row, across or down.
static func is_gate(grid: Dictionary, cell: Vector2i) -> bool:
	if not String(grid.get(cell, "")).begins_with("door"):
		return false
	return [[Vector2i.LEFT, Vector2i.RIGHT], [Vector2i.UP, Vector2i.DOWN]].any(func(ways: Array) -> bool:
		return PunyTerrain._run(grid, cell, ways[0], PunyTerrain.RAMPART) + PunyTerrain._run(grid, cell, ways[1], PunyTerrain.RAMPART) >= 3)


## Whether a road runs through `cell` (the ground the gate stands on):
## a door in a wall across, with a road before or behind it.
static func on_road(grid: Dictionary, cell: Vector2i) -> bool:
	if not _door(grid, cell):
		return false
	var walled := func(step: Vector2i) -> bool: return String(grid.get(cell + step, "")) in PunyTerrain.RAMPART
	if not (walled.call(Vector2i.LEFT) and walled.call(Vector2i.RIGHT)):
		return false
	return grid.get(cell + Vector2i.UP, "") == "path" or grid.get(cell + Vector2i.DOWN, "") == "path"


## Whether a hero whose feet are at `feet` (map pixels) on `cell` has gone
## into it far enough for its door to open (PIX-425): a gate in a wall
## across, from behind the wall (its back to the north) only once they stand
## in it, half under its arch; from the front, and on any other cell, at once.
static func entered(grid: Dictionary, cell: Vector2i, feet: Vector2) -> bool:
	return not on_road(grid, cell) or feet.y >= MapView.center(cell).y


## Whether the town's gate stands as the fire left it: while any of the
## Night of Ash's ruins is still unbuilt.
static func ashen(done: Array) -> bool:
	return not Town.ruins(done).is_empty()


## The map's wall standing on it (`view.rampart`): a layer for every SPAN cells, its
## slits lit at night, then the towers and the gates over it, each sorted on
## its own foot.
static func raise(view: MapView) -> void:
	var planned := view.rampart
	var layers := {}
	# A gate a cell wide stands over the wall at its ends, which would show under its arch.
	var under := []
	for gate: Dictionary in planned["gates"]:
		if gate["cells"].size() == 1:
			under.append_array(gate["towers"])
	for cell: Vector2i in planned["pieces"]:
		var span := floori(cell.x / float(SPAN))
		if not layers.has(span):
			layers[span] = _layer()
			view.actors.add_child(layers[span])
		var piece: String = planned["pieces"][cell]
		if cell not in under:
			(layers[span] as TileMapLayer).set_cell(cell, _sources[piece], Vector2i.ZERO)
		var drawn := Vector2(TILE, WorldArt.size(FAMILY, piece).y - 1)
		view.house_shadows[Rect2(HouseArt.foot_of(Rect2i(cell, Vector2i.ONE)) - Vector2(drawn.x / 2.0, drawn.y), drawn)] = []
	for layer: TileMapLayer in layers.values():
		layer.update_internals()
	for cell: Vector2i in planned["pieces"]:
		if String(planned["pieces"][cell]).ends_with("_slit"):
			var slit := Node2D.new()
			slit.position = HouseArt.foot_of(Rect2i(cell, Vector2i.ONE))
			slit.add_to_group("decor")
			view.actors.add_child(slit)
			HouseArt.glaze(view, slit, planned["pieces"][cell], [], false)
	for kind: String in ["towers", "steps"]:
		for cell: Vector2i in planned[kind]:
			HouseArt.stand_on_row(view, planned[kind][cell], cell, 1)
	for gate: Dictionary in planned["gates"]:
		HouseArt.stand_on_row(view, gate["piece"], gate["cells"][0], gate["cells"].size())
		var way := WorldArt.sprite(FAMILY, WAYS[gate["piece"]])
		# Sorted on its far end: whoever walks through stands before it.
		way.position = HouseArt.foot_of(Rect2i(gate["cells"][0], Vector2i(gate["cells"].size(), 1))) + Vector2.UP * TILE
		way.material = goes_on()
		way.add_to_group("decor")
		view.actors.add_child(way)


## `cell` of the wall standing in `view` drawn as `piece` from now on.
static func redraw(view: MapView, cell: Vector2i, piece: String) -> void:
	for layer in view.actors.get_children():
		if layer is TileMapLayer and (layer as TileMapLayer).tile_set == _tiles and (layer as TileMapLayer).get_cell_source_id(cell) >= 0:
			(layer as TileMapLayer).set_cell(cell, _sources[piece], Vector2i.ZERO)


## Seen through, with no edge of its own: neither rounded nor rimmed.
static func goes_on() -> ShaderMaterial:
	if _unrimmed == null:
		_unrimmed = MapLayer.see_through_material().duplicate() as ShaderMaterial
		_unrimmed.set_shader_parameter("goes_on", true)
	return _unrimmed


## A layer of wall, sorted among the actors row by row.
static func _layer() -> TileMapLayer:
	var layer := MapView.tile_layer_of(tileset())
	layer.y_sort_enabled = true
	layer.material = MapLayer.see_through_material()
	layer.add_to_group("decor")
	return layer


## The wall's pictures as tiles as tall as they are drawn and a cell wide (a run
## up the screen leans out past its cell on both sides alike), each on its
## cell's foot, without the empty line round it (a side open to nothing would
## take a lamp's rim at every cell).
static func tileset() -> TileSet:
	if _tiles == null:
		_tiles = TileSet.new()
		_tiles.tile_size = Vector2i(TILE, TILE)
		for piece: String in WorldArt.family(FAMILY):
			if not (piece.begins_with("rampart_") or piece.begins_with("fort_")) or WorldArt.about(FAMILY, piece)["cells"] != [1.0, 1.0]:
				continue
			var cut := WorldArt.texture(FAMILY, piece)
			var drawn := Vector2i(cut.region.size) - Vector2i(2, 1)
			var source := TileSetAtlasSource.new()
			source.texture = cut.atlas
			source.use_texture_padding = false
			source.margins = Vector2i(cut.region.position) + Vector2i.RIGHT
			source.texture_region_size = drawn
			source.create_tile(Vector2i.ZERO)
			var tile := source.get_tile_data(Vector2i.ZERO, 0)
			tile.texture_origin = Vector2i(0, (drawn.y - TILE) / 2)
			tile.y_sort_origin = TILE / 2
			if drawn.x > TILE:
				tile.material = goes_on()
			_sources[piece] = _tiles.add_source(source)
	return _tiles


static func _door(grid: Dictionary, cell: Vector2i) -> bool:
	return String(grid.get(cell, "")) == "door"
