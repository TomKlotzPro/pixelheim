class_name Ruins
## areas: travel field
## The old stone ruins standing in the open (PIX-381): a map's walls round a
## stone floor under the sky, the Mirefen's shrine and the Deepwood's courtyard,
## and the crofts a tree has taken (Landmarks). Each is put together from our own
## broken walls, windows and pillars (WorldArt's `places`): every cell that
## blocks lies under one of them, so nothing stops the hero that he doesn't see;
## knee high between him and the floor, tall behind it and down its sides, and an
## arch over a way in of two cells, whose east leg has gone and all the wall on
## that side with it. The same map raises the same ruin every time,
## and no two are alike. Pure: RuinsLayer stands them.

const FAMILY := Rampart.FAMILY
## What stands tall, what lies low, and what only an old court had.
const TALL: Array[String] = ["ruin_wall_1", "ruin_wall_3", "ruin_wall_2"]
const LOW: Array[String] = ["ruin_wall_4", "ruin_wall_2", "ruin_wall_5"]
const PILLAR := "ruin_pillar_1"
const FALLEN := "ruin_pillar_2"
const ARCH := "ruin_arch"
## What lies in a gap one cell wide where a niche stands close by: a stone of
## the country's own (Woods).
const STONE := "rock_1"
## How near, in cells, the same piece never stands twice.
const APART := 5
## The way in an arch spans, in cells, and how far behind a wall its floor
## still lies under it.
const SPAN := 2
const BEHIND := 3
const STEPS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]


## The ruins on `grid` (an outdoor map's), every wall touching a floor and the
## walls joined to it: [{"piece", "cell" (the west one of its foot), "wide"}].
## Told by its floor, for a way in on two sides parts its wall in two.
static func plan(grid: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var seen := {}
	# A map's grid is read in rows (MapData.in_rows): the same order each time.
	for start: Vector2i in grid:
		if seen.has(start) or grid[start] != "floor":
			continue
		var floors := joined(grid, start, ["floor"])
		seen.merge(floors)
		var walls := {}
		for cell: Vector2i in floors:
			for step in STEPS:
				if grid.get(cell + step, "") == "wall" and not seen.has(cell + step):
					var run := joined(grid, cell + step, ["wall"])
					walls.merge(run)
					seen.merge(run)
		out.append_array(raised(walls, floors, true))
	return out


## Every cell of `tiles` joined to `start` side by side, as a set.
static func joined(grid: Dictionary, start: Vector2i, tiles: Array) -> Dictionary:
	var out := {start: true}
	var todo: Array[Vector2i] = [start]
	while not todo.is_empty():
		var cell: Vector2i = todo.pop_back()
		for step in STEPS:
			var next: Vector2i = cell + step
			if not out.has(next) and grid.get(next, "") in tiles:
				out[next] = true
				todo.append(next)
	return out


## What stands on `walls` round `floors`, from the south up, each piece hiding
## the rows of wall behind it. `court`: an old court, with pillars and an arch;
## else a croft's.
static func raised(walls: Dictionary, floors: Dictionary, court: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var hidden := {}
	var down := 1 << 30
	if court:
		var ways := walls.keys().filter(func(cell: Vector2i) -> bool: return _spans(walls, floors, cell))
		if not ways.is_empty():
			out.append({"piece": ARCH, "cell": ways[0], "wide": SPAN + 2})
			down = ways[0].x + SPAN + 1
			for up in rows_of(ARCH):
				hidden[ways[0] + Vector2i(0, -up)] = true
				hidden[ways[0] + Vector2i(SPAN + 1, -up)] = true
	var cells: Array = walls.keys()
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y > b.y or (a.y == b.y and a.x < b.x))
	for cell: Vector2i in cells:
		if hidden.has(cell):
			continue
		var room := 1
		while walls.has(cell + Vector2i(room, 0)) and not hidden.has(cell + Vector2i(room, 0)):
			room += 1
		var before := range(1, BEHIND).any(func(up: int) -> bool: return floors.has(cell + Vector2i(0, -up)))
		var low := room > 1 and (before or cell.x >= down)
		var some: Array[String] = LOW.duplicate() if low else TALL.duplicate()
		if court:
			some.append(FALLEN if low else PILLAR)
		some.assign(some.filter(func(piece: String) -> bool: return HouseArt.cells_wide(piece) <= room))
		# None beside its like, along the wall or up it; where every one that
		# fits stands near, the one farthest off, or a stone in a lone cell and
		# where a court's wall lies low.
		var off := some.map(func(piece: String) -> int: return _off(out, piece, cell))
		var far: Array[String] = []
		far.assign(some.filter(func(piece: String) -> bool: return off[some.find(piece)] >= APART))
		var piece := some[off.find(off.max())]
		if not far.is_empty():
			piece = far[absi(hash([cell.x, cell.y, "ruin"])) % far.size()]
		elif room == 1 or (court and low and _off(out, STONE, cell) >= BEHIND):
			piece = STONE
		var wide := 1 if piece == STONE else HouseArt.cells_wide(piece)
		out.append({"piece": piece, "cell": cell, "wide": wide})
		for up in 1 if piece == STONE else rows_of(piece):
			for x in wide:
				hidden[cell + Vector2i(x, -up)] = true
	return out


## How far from `cell`, in cells, the nearest `piece` of `stands` is.
static func _off(stands: Array[Dictionary], piece: String, cell: Vector2i) -> int:
	var near := 99
	for one: Dictionary in stands:
		if one["piece"] == piece:
			var way: Vector2i = (one["cell"] - cell).abs()
			near = mini(near, way.x + way.y)
	return near


## Whether an arch stands with its west leg on `cell`: a way in SPAN cells wide
## lies east of it, open before and behind, and walls end on both its sides.
static func _spans(walls: Dictionary, floors: Dictionary, cell: Vector2i) -> bool:
	var other := cell + Vector2i(SPAN + 1, 0)
	if not walls.has(other) or walls.has(cell + Vector2i.DOWN) or walls.has(other + Vector2i.DOWN):
		return false
	return range(1, SPAN + 1).all(func(x: int) -> bool: return floors.has(cell + Vector2i(x, 0)))


## How many rows of wall `piece` hides from its foot up.
static func rows_of(piece: String) -> int:
	return maxi(1, roundi(WorldArt.foot(FAMILY, piece).y / MapView.TILE - 0.3))
