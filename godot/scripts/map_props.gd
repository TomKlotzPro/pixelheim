class_name MapProps
## areas: town +town-age*
## What stands on the outdoor ground where a map says so (PIX-137): the
## roofed well, the square's fountain, the lamps, the shrines, barrels,
## crates, the stalls and the fences joined to their neighbours, each one of
## our own things (WorldArt's `things`, by name). Pure: each prop is its
## picture's name and the box its foot takes, so PropsLayer can y-sort it
## among the actors and stop the hero where the art stands.
##
## A foot always covers the middle of the bottom of each cell it blocks
## (x 4..12, y 7..15 of the cell): the hero's feet are a 10x8 box 3 px below
## their position, so that position, and the cell the world reads from it,
## can never be inside a blocked cell.

## The roofed well: two cells wide, blocked as high as its roof hides them.
const WELL_CELLS: Array[Vector2i] = [Vector2i(0, -2), Vector2i(1, -2), Vector2i(0, -1), Vector2i(1, -1), Vector2i(0, 0), Vector2i(1, 0)]
## What the stalls of a map's counters sell, in turn.
const STALLS := ["stall_fish", "stall_greens", "stall_bread", "stall_cloth"]
## A bed's flowers, a kind a cell (GroundDetail.GROWS).
const FLOWERS := ["flowers_red", "flowers_lilac", "flowers_yellow", "flowers_white"]
## The toss of where a fence is worn (`_joined`): one that leaves no pen open on
## both its sides.
const WEAR := 44

## Feet, in pixels from the cell's top-left.
const LAMP_FOOT := Rect2(4, 7, 8, 9)
const STATUE_FOOT := Rect2(3, 6, 10, 10)
const BARREL_FOOT := Rect2(2, 5, 12, 11)
const CRATE_FOOT := Rect2(1, 4, 14, 12)
## How far up its cell a barrel's or a crate's picture stands (PIX-515). The
## hero is in a cell by their feet and drawn up from them, so one stopped
## beside a low store drawn on the cell's bottom edge stood clear above it,
## open ground drawn where the cell blocked: a playtest's hero could not
## walk "between" Odo's and Vex's crates from the cells they stand on. This
## far up, its base is level with the feet of whoever stands in the middle
## of the next cell (its keeper) and its lid with a hero's at the cell's top.
const STORE_RISE := 4
const SMALL_WELL_FOOT := Rect2(1, 3, 14, 13)
## The roofed well blocks all it is drawn over (PIX-505: only its rim did,
## and the hero stood on its roof, seen through it): its rim is its foot,
## what it sorts on and casts from at night, and its roof a second box over
## it ("roof"), which blocks too and casts nothing (a foot as tall as the
## picture threw the whole well's block of shadow over the green).
const WELL_FOOT := Rect2(2, 0, 28, 16)
const WELL_ROOF := Rect2(2, -32, 28, 32)
const BASIN_FOOT := Rect2(-15, -9, 46, 41)
const STALL_FOOT := Rect2(0, 2, 32, 14)


## Every prop on an outdoor map, with what it covers:
## {"props": [{"kind", "cell", "art" (its picture in `things`), "foot": Rect2
##   (no size: walk through), "covers": [cells]}],
##  "flat": {cell: kind} (FLOWERS, drawn on the ground under everyone),
##  "drawn": {cell: true} (web prop cells these replace)}.
static func plan(grid: Dictionary) -> Dictionary:
	var props: Array = []
	var flat := {}
	var drawn := {}
	var taken := {}  # cells a bigger prop already stands on
	var cells: Array = grid.keys()
	# Row by row, west to east: the order a map's grid is read in already
	# (MapData.in_rows).
	if not MapData.in_rows(cells):
		cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	for cell: Vector2i in cells:
		if taken.has(cell):
			continue
		var tile: String = grid[cell]
		var prop := {}
		match tile:
			"lamp":
				prop = _prop("lamp", cell, "lamp_post", LAMP_FOOT)
			"shrine":
				prop = _prop("shrine", cell, "shrine", STATUE_FOOT)
			"barrel":
				prop = _prop("barrel", cell, "barrel", BARREL_FOOT)
			"crate":
				prop = _prop("crate", cell, "crate", CRATE_FOOT)
			"well":
				prop = _well(grid, cell)
			"counter":
				prop = _stall(grid, cell, props.filter(func(p: Dictionary) -> bool: return p["kind"] == "stall").size())
			"fence":
				prop = _prop("fence", cell, _joined(_mask(grid, cell, "fence"), cell), _fence_foot(grid, cell))
			"flowers":
				flat[cell] = FLOWERS[absi(cell.x * 7 + cell.y * 13) % FLOWERS.size()]
				drawn[cell] = true
		if prop.is_empty():
			continue
		props.append(prop)
		for covered: Vector2i in prop["covers"]:
			taken[covered] = true
			drawn[covered] = true
	return {"props": props, "flat": flat, "drawn": drawn}


static func _prop(kind: String, cell: Vector2i, art: String, foot: Rect2) -> Dictionary:
	return {"kind": kind, "cell": cell, "art": art, "foot": foot, "covers": [cell]}


## A well standing in paving all round is the square's fountain (tier 3's
## centrepiece): its steps lie three cells by three round it, the paving
## reaching all about. Elsewhere the
## roofed well, two cells wide when the cell to its right is free ground;
## else the small stone well.
static func _well(grid: Dictionary, cell: Vector2i) -> Dictionary:
	var paved := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT].all(
		func(step: Vector2i) -> bool: return grid.get(cell + step, "") == "path"
	)
	var room := func(cells: Array, ground: Array) -> bool:
		return cells.all(func(c: Vector2i) -> bool: return grid.get(c, "") in ground)
	var steps := []
	for y in range(-1, 2):
		for x in range(-1, 2):
			steps.append(cell + Vector2i(x, y))
	if paved and room.call(steps.filter(func(c: Vector2i) -> bool: return c != cell), ["path"]):
		var fountain := _prop("fountain", cell, "fountain", BASIN_FOOT)
		fountain["covers"] = steps
		return fountain
	if not paved and room.call([cell + Vector2i(1, 0)], ["grass"]):
		var well := _prop("well", cell, "well", WELL_FOOT)
		well["roof"] = WELL_ROOF
		well["covers"] = WELL_CELLS.map(func(at: Vector2i) -> Vector2i: return cell + at)
		return well
	return _prop("well", cell, "well_small", SMALL_WELL_FOOT)


## A stall: the counter and the crate or barrel beside it become one, two
## cells wide; a lone counter, an open crate. `index` turns what it sells.
static func _stall(grid: Dictionary, cell: Vector2i, index: int) -> Dictionary:
	var beside: String = grid.get(cell + Vector2i.RIGHT, "")
	if beside == "crate" or beside == "barrel":
		var stall := _prop("stall", cell, STALLS[index % STALLS.size()], STALL_FOOT)
		stall["covers"] = [cell, cell + Vector2i.RIGHT]
		return stall
	return _prop("stall", cell, "crate_open", CRATE_FOOT)


static func _mask(grid: Dictionary, cell: Vector2i, tile: String) -> int:
	var mask := 0
	for bit: Array in [[Vector2i.UP, 1], [Vector2i.RIGHT, 2], [Vector2i.DOWN, 4], [Vector2i.LEFT, 8]]:
		if grid.get(cell + bit[0], "") == tile:
			mask |= bit[1]
	return mask


## A fence's foot: the post in the middle, reaching each side it joins.
static func _fence_foot(grid: Dictionary, cell: Vector2i) -> Rect2:
	var mask := _mask(grid, cell, "fence")
	var left := 0.0 if mask & 8 else 4.0
	var right := 16.0 if mask & 2 else 12.0
	var top := 0.0 if mask & 1 else 6.0
	return Rect2(left, top, right - left, 16.0 - top)


## The fence on `cell` joined to its neighbours among `cells`: its picture.
static func fence(cells: Array, cell: Vector2i) -> String:
	var mask := 0
	for bit: Array in [[Vector2i.UP, 1], [Vector2i.RIGHT, 2], [Vector2i.DOWN, 4], [Vector2i.LEFT, 8]]:
		if (cell + bit[0]) in cells:
			mask |= bit[1]
	return _joined(mask, cell)


## The picture of the fence on `cell`, its neighbours `mask`. A run up the
## screen has a post every other cell and the rail between them; one post in
## five has given way, and one rail in five is down.
static func _joined(mask: int, cell: Vector2i) -> String:
	if mask != 5:
		return "fence_%d" % mask
	var worn := absi(hash([cell.x, cell.y, WEAR])) % 5 == 0
	if posmod(cell.y, 2) == 0:
		return "fence_5_given" if worn else "fence_5"
	return "fence_5_down" if worn else "fence_5_rail"
