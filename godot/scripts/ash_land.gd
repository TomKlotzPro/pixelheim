class_name AshLand
## areas: travel field +blackiron* +overworld* +mountain_road*
## The Ash and Blackiron as burnt land (PIX-308, the audit's "flat and
## empty": the whole north of the Reach, all of Blackiron and the mountain
## road's flats were Shade's dirt toned one grey-brown, their outcrops green
## grass mesas with green pines, and Blackiron a mining country with no
## mining in it). The ground's shader scorches the ash (patches of char and
## pale ash, cracks, cinders: shaders/open_ground.gdshaderinc); here, the
## rules for what stands on it:
## - the rock beside the ash is burnt (`burnt`): each rock cell takes the
##   burn of the open ground nearest it, through the rock, so an outcrop in
##   the ash and the ridge along it burn and a ridge by green land doesn't.
##   On the Reach's plane the burn is read ACROSS cells past the map's lines
##   too (PIX-602), so it crosses a line as it crosses the rock inside a map,
##   and kept there (`past`, PIX-659) for the pad's crowns and the lines.
##   Its line with the green rock bends and runs straight for STRAIGHT cells
##   at the most (`Burning.bend`, `fray`, PIX-636), round the ridge between
##   two maps too (PIX-661). Burnt rock is toned as burnt rock (PunyTerrain.TINTS), no pines crown
##   it (KeptGround) and dead trees stand on it in place of the pines the
##   field grew there (`snag`, AshArt's drawings);
## - Blackiron's outcrops are worked (`workings`): timber shoring at their
##   faces, an ore cart, a winch or a rock veined with ore beside it, spoil
##   heaped at their feet and rails laid between them over the ash.
## Nothing here changes what anyone walks on: rails and spoil lie flat on
## open ground, never on a road, a way on or a cell something stands on
## (MapView.bare); what stands up stands on rock, which already blocks.
## Pure: MapView draws the pieces (EntranceArt's: a cell, a sheet, a tile, a
## pixel offset, a tone, flat or standing on its cell's foot).

## Regions whose ground is burnt: the Reach's Ash and Blackiron's mines. The
## mountain road's whole region is toned already, pines and all
## (PunyTerrain.REGION_TINTS), and keeps its grey ridges.
const BURNT_REGIONS := ["ash", "mines"]
## Dead trees stand on this share (%) of burnt rock: about as many as the
## pines the field grew there, which drew no forest's crowns between them.
const SNAGS := 34
## The Puny World boulder among a ridge's pines: it stays, toned.
const BOULDER := 702
## How many of the queue's cells a slice of the burn's spread takes.
const SPREAD_A_SLICE := 400
## A rock cell is held back up to one less than this many turns as the burn
## spreads.
const HELD_BACK := 4
## How far past a map's lines on the Reach's plane its burn is worked out, in
## cells (PIX-602: the Reach's rock burnt grey to its west line and the
## Mirefen's stood green from the line on, ruler straight, each map's burn
## stopping at its own edge). The ground a few cells across a line cools or
## burns the rock on this side of it, as the ground inside the map does, so
## two maps tell nearly the same burn along the line they share. Each cell
## past the edge is looked up in the plane (5-6 us): at 6 cells a map's
## burn takes some 10 ms more, in its slices (the Reach's 16 ms for 5).
const ACROSS := 6
## How many cells the line between green and burnt rock runs straight at
## the most, as a meadow patch's side (OpenGround.STRAIGHT; PIX-636: the
## pines behind the mountain's gate stood on a block, its west side ruled
## down six rows against the ash; the hold-back wanders the line where two
## fronts meet, not round the gate's lone door, which cools the rock about
## it).
const STRAIGHT := 3
## Before that the line bends, as the snow's edge does (PunyTerrain.SNOW_BENDS,
## PIX-598): a slow noise over the plane, a bend every BEND_CELLS cells, lets
## the green go a cell where it rises past BAY (two past DEEP_BAY) and grows
## it a cell into the burnt where it falls under SPUR.
const BEND_CELLS := 3.0
const BAY := 0.58
const DEEP_BAY := 0.7
const SPUR := 0.4
## How far inside a map's edges the line bends (Burning._walled), in cells;
## and how far into each map's rim it bends round a ridge between two.
const EDGE := 2

## Each map's workings: the rock face (an outcrop's bottom row, open ground
## below it) and the rails laid from its foot, as the corners of a line;
## `side` a winch ("winch") or a rock of ore ("ore") beside its shoring.
const WORKINGS := {
	"blackiron": [
		{"face": Vector2i(12, 12), "rails": [Vector2i(12, 13), Vector2i(12, 17), Vector2i(15, 17)], "side": "winch"},
		{"face": Vector2i(40, 10), "rails": [Vector2i(40, 11), Vector2i(29, 11)], "side": "ore"},
		{"face": Vector2i(33, 15), "rails": [], "side": "winch"},
		{"face": Vector2i(10, 28), "rails": [Vector2i(10, 29), Vector2i(10, 30), Vector2i(44, 30), Vector2i(44, 29)], "side": "ore"},
		{"face": Vector2i(44, 28), "rails": [], "side": "winch"},
	],
}
## The Medieval Age's ore carts (full, empty) and rocks veined with ore
## (DungeonLook's).
const CARTS := [1079, 853]
const ORE := [1743, 1744, 1745]


## Whether open ground burns: in a burnt region, or the ash itself where
## the region doesn't tone all its ground.
static func scorched(tile: String, region: String) -> bool:
	if region in BURNT_REGIONS:
		return true
	return tile == "ash" and not PunyTerrain.REGION_TINTS.has(region)


## The rock cells of a map that burn: cell -> true. All at once (`burning`
## a slice at a time). `map_id`: the map `grid` draws, read past its lines
## where it lies on the plane (Burning); "" for a grid on its own.
static func burnt(grid: Dictionary, size: Vector2i, regions: Dictionary, map_id := "") -> Dictionary:
	var burning := Burning.new(grid, size, regions, map_id)
	burning.rows(-burning.across, size.y + burning.across)
	while not burning.spread(SPREAD_A_SLICE):
		pass
	burning.bend()
	burning.fray()
	return burning.out


## The burn worked out a few rows, then a few hundred cells, at a time
## (KeptGround slices it with the rest of a map's ground).
class Burning:
	extends RefCounted
	var out := {}
	## The rock past the map's lines that burns as this map reads it, in its
	## own cells (PIX-659): its pad's crowns and the lines' read it there,
	## where each map copied its nearest edge cell straight out.
	var past := {}
	var _grid: Dictionary
	var _size: Vector2i
	var _regions: Dictionary
	## Rock cells reached, in the order reached, each with its burn; and how
	## far along the queue the spread has come.
	var _queue: Array[Vector2i] = []
	var _burn := {}
	var _at := 0
	var _held := {}
	## The green rock with burnt rock beside it, as the spread meets it: the
	## line fray walks.
	var _edge := {}
	## How far past the map's edges the burn is worked out (ACROSS on the
	## plane, 0 off it), and where the map's cell (0, 0) lies in the plane.
	var across := 0
	var _origin := Vector2i.ZERO
	## The plane's cells the snow off the snowfields may lie on (_snowed).
	var _snow := Rect2i()
	## The cells past the edges looked up so far: cell -> [tile, region].
	var _across := {}
	## The rock round each ridge between this map and another (ReachPlane
	## .gaps), in its cells: the ridge and EDGE rows of each map's rim either
	## side, but EDGE cells at either end (PIX-661). Both maps read all of it,
	## so the line bends and frays there as inside a map and alike from either
	## side: between Blackiron and the Mirefen it ran ruled along the ridge,
	## no map's own and too near both maps' edges for either to bend it.
	var _bands: Array[Rect2i] = []

	## `map_id`: the map `grid` draws, read past its edges where it lies on
	## the Reach's plane; "" for a grid on its own.
	func _init(grid: Dictionary, size: Vector2i, regions: Dictionary, map_id := "") -> void:
		_grid = grid
		_size = size
		_regions = regions
		if ReachPlane.holds(map_id):
			across = AshLand.ACROSS
			_origin = ReachPlane.origin(map_id)
			_snow = PunyTerrain.snow_mask()["rect"]
			for gap: Dictionary in ReachPlane.gaps():
				if map_id in gap["maps"]:
					var rect: Rect2i = gap["rect"]
					var band := rect.grow_individual(-EDGE, EDGE, -EDGE, EDGE) if gap["along"] else rect.grow_individual(EDGE, -EDGE, EDGE, -EDGE)
					_bands.append(Rect2i(band.position - _origin, band.size))

	func _own(cell: Vector2i) -> bool:
		return cell.x >= 0 and cell.y >= 0 and cell.x < _size.x and cell.y < _size.y

	## Whether `cell` and the four beside it are the map's own.
	func _inside(cell: Vector2i) -> bool:
		return cell.x > 0 and cell.y > 0 and cell.x < _size.x - 1 and cell.y < _size.y - 1

	## The tile and region at `cell`: the map's own; within `across` of it
	## what lies there in the plane (the map beside it as its file has it,
	## the ridge's rock, no region), looked up once a cell; "" further out.
	func _tile(cell: Vector2i) -> String:
		if _own(cell):
			return _grid.get(cell, "")
		if cell.x < -across or cell.y < -across or cell.x >= _size.x + across or cell.y >= _size.y + across:
			return ""
		return _past(cell)[0]

	func _region(cell: Vector2i) -> String:
		return _regions.get(cell, "") if across == 0 or _own(cell) else _past(cell)[1]

	func _past(cell: Vector2i) -> Array:
		if not _across.has(cell):
			var there := ReachPlane.at(_origin + cell)
			if there.is_empty():
				# The ridge, or the sea running on; none of the ridge's rock under
				# the snow off a snowfield, where no fire went (PIX-664: the
				# Reach's burnt pad by the Frostgate, uncrowned, lay a bare square
				# under its snowy woods).
				var plane := _origin + cell
				_across[cell] = ["" if PunyTerrain.snows_at(plane) else ReachPlane.tile(plane), ""]
			else:
				_across[cell] = [MapData.tile_by_id(there["map"], there["cell"]), MapData.region_by_id(there["map"], there["cell"])]
		return _across[cell]

	## Whether the snow off a snowfield lies on `cell` (on the plane): no fire
	## went there, a map's rock as the ridge's (_past; PIX-691: the Reach's
	## rock under the Frostgate's snow burnt to its line, and the Frostgate's
	## snowy woods ended on it, ruled ten cells over plain snow west of
	## Greyhold).
	func _snowed(cell: Vector2i) -> bool:
		return across > 0 and _snow.has_point(_origin + cell) and PunyTerrain.snows_at(_origin + cell)

	## Rows [from, to) (the first -across, the last _size.y + across - 1):
	## each rock cell beside open ground takes its burn, burnt when at least
	## as many of the open cells beside it burn as don't.
	func rows(from: int, to: int) -> void:
		for y in range(maxi(from, -across), mini(to, _size.y + across)):
			for x in range(-across, _size.x + across):
				var cell := Vector2i(x, y)
				# Inside the map (it and the cells beside it the map's own)
				# read straight from the grid: most cells, and a call apiece
				# tripled what a map's burn took.
				var inside := _inside(cell)
				if (_grid.get(cell, "") if inside else _tile(cell)) != "mountain" or PunyTerrain.REGION_TINTS.has(_regions.get(cell, "") if inside else _region(cell)) or _snowed(cell):
					continue
				var hot := 0
				var cold := 0
				for side: Vector2i in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
					var next := cell + side
					var tile: String = _grid.get(next, "") if inside else _tile(next)
					# Water burns or not as the land across it does.
					if tile == "" or tile == "mountain" or tile in PunyTerrain.WATERS:
						continue
					if AshLand.scorched(tile, _regions.get(next, "") if inside else _region(next)):
						hot += 1
					else:
						cold += 1
				if hot + cold > 0:
					_burn[cell] = hot >= cold
					_queue.append(cell)

	## Spreads the burn on through the rock, `count` cells of the queue;
	## true once it has reached every rock cell it can.
	func spread(count: int) -> bool:
		var stop := _at + count
		while _at < stop and _at < _queue.size():
			var cell := _queue[_at]
			_at += 1
			# Held back a few turns on its own hash, so the line between burnt
			# and green rock wanders (PIX-431): spreading in step, it ran
			# ruler straight into the rock from where the ground beside it
			# changed. By its cell in the plane, so two maps hold the same
			# cell back alike.
			var plane := _origin + cell
			if _held.get(cell, 0) < absi(hash(Vector3i(plane.x, plane.y, 431))) % HELD_BACK:
				_held[cell] = _held.get(cell, 0) + 1
				_queue.append(cell)
				continue
			var hot: bool = _burn[cell]
			var inside := _inside(cell)
			if hot and (inside or _own(cell)):
				out[cell] = true
			elif hot:
				past[cell] = true
			for side: Vector2i in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
				var next := cell + side
				if _burn.has(next):
					if _burn[next] != hot:
						_edge[next if hot else cell] = true
					continue
				if (_grid.get(next, "") if inside else _tile(next)) != "mountain" or PunyTerrain.REGION_TINTS.has(_regions.get(next, "") if inside else _region(next)) or _snowed(next):
					continue
				_burn[next] = hot
				_queue.append(next)
		return _at >= _queue.size()

	## Once the spread is done, bends the line between green and burnt rock
	## (PIX-636): where the slow noise rises the green lets a cell or two of
	## it go, where it falls a cell of the burnt beside it grows green, never
	## one beside open ground (`_walled`: the rock beside the ash burns and a
	## ridge by green land doesn't). A cell grows green only where a pine may
	## stand (`_grows`). Decided on the line as the spread left it, so the
	## order cells are met in is no matter.
	func bend() -> void:
		var bays: Array[Vector2i] = []
		var spurs: Array[Vector2i] = []
		for cell: Vector2i in _edge:
			var slow := AshLand._slow(_origin + cell)
			for side: Vector2i in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
				if not _faces(cell, [side]):
					continue
				if slow > BAY and _walled(cell) and _holds(cell - side):
					bays.append(cell)
					if slow > DEEP_BAY and _burn.has(cell - side) and not _burn[cell - side] and _walled(cell - side) and _holds(cell - side * 2):
						bays.append(cell - side)
				elif slow < SPUR and _grows(cell + side):
					spurs.append(cell + side)
		for cell: Vector2i in bays:
			_mark(cell, true)
		for cell: Vector2i in spurs:
			_mark(cell, false)

	## Whether `cell` may be bent or frayed: rock on all four sides, burnt or
	## green (none beside open ground, where the spread's call stands), EDGE
	## cells or more inside the map's edges (the map beside works the line out
	## for itself, and a cell bent on one side alone stood ruled on it:
	## PIX-602), or round a ridge between two maps, which both bend (_bands).
	func _walled(cell: Vector2i) -> bool:
		var inside := cell.x >= EDGE and cell.y >= EDGE and cell.x < _size.x - EDGE and cell.y < _size.y - EDGE
		return (inside or _banded(cell)) and _rock_round(cell)

	## Whether `cell` lies round a ridge between two maps (_bands).
	func _banded(cell: Vector2i) -> bool:
		for band: Rect2i in _bands:
			if band.has_point(cell):
				return true
		return false

	## Whether the rock behind a cell a bay lets go round a ridge holds the
	## line on: burnt, or green with rock all round, not a rim's lip by open
	## ground, which no fray may take (PIX-661: the band is three walled rows
	## deep, and bays let go of the last before the Mirefen's lip, where the
	## burn then met it ruled for five cells). Inside a map, as before.
	func _holds(cell: Vector2i) -> bool:
		return not _banded(cell) or _burn.get(cell, false) or _rock_round(cell)

	## Whether rock the spread reached lies on all four sides of `cell`.
	func _rock_round(cell: Vector2i) -> bool:
		for side: Vector2i in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
			if not _burn.has(cell + side):
				return false
		return true

	## Whether burnt `cell` may grow green: walled, and a pine stands on it
	## once green (KeptGround's crown: rock walled in by rock, kept by
	## PunyTerrain.crown_kept). Green rock with no pine is a flat lime lawn:
	## the gatehouse's door left two by the mountain's path.
	func _grows(cell: Vector2i) -> bool:
		if not _walled(cell):
			return false
		var deep := true
		for side: Vector2i in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
			deep = deep and _rock_round(cell + side)
		return PunyTerrain.crown_kept(_origin + cell, deep)

	## Burns `cell` or keeps it green, keeping `out`, `past` and the line
	## with it.
	func _mark(cell: Vector2i, hot: bool) -> void:
		_burn[cell] = hot
		if not hot:
			_edge[cell] = true
			out.erase(cell)
			past.erase(cell)
			return
		_edge.erase(cell)
		if _own(cell):
			out[cell] = true
		else:
			past[cell] = true
		for side: Vector2i in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
			if not _burn.get(cell + side, true):
				_edge[cell + side] = true

	## Once the spread is done, burns the green rock that keeps its line with
	## the burnt straight past STRAIGHT cells (PIX-636), as OpenGround frays
	## a meadow patch: along each such run, two cells in every STRAIGHT + 2,
	## counted by their place in the plane from the line's own offset, so
	## the maps either side of a line let the same cells go; walled rock only
	## (`_walled`), as bend. A staircase of single steps is a straight line
	## too, down its diagonal. The rock behind a cell let go may line up anew,
	## so again until nothing goes. Only the line is walked (`_edge`, which
	## the rock behind joins).
	func fray() -> void:
		while true:
			var going: Array[Vector2i] = []
			for cell: Vector2i in _edge:
				# Walled once a cell, not once a line (PIX-661: round the
				# ridge more of the line is, and fray tripled).
				if not _walled(cell):
					continue
				for sides: Array in LINES:
					if _lets_go(cell, sides):
						going.append(cell)
						break
			if going.is_empty():
				return
			for cell: Vector2i in going:
				_mark(cell, true)

	## Whether green walled `cell` (_walled), burnt rock on its `sides`
	## (LINES), is let go: at its place along a run of more than STRAIGHT
	## such cells.
	func _lets_go(cell: Vector2i, sides: Array) -> bool:
		if not _faces(cell, sides):
			return false
		var along := AshLand.along(sides)
		var plane := _origin + cell
		var line := plane.x * along.y - plane.y * along.x
		var turn := Vector2i.ZERO
		for side: Vector2i in sides:
			turn += side
		var at := (plane.x if along.x != 0 else plane.y) + absi(hash(Vector4i(line, turn.x, turn.y, 636)))
		if posmod(at, STRAIGHT + 2) < STRAIGHT:
			return false
		var run := 1
		for way: int in [1, -1]:
			var next := cell + along * way
			while run <= STRAIGHT and _faces(next, sides):
				run += 1
				next += along * way
		return run > STRAIGHT

	## Whether `cell` is green rock with burnt rock on all its `sides`.
	func _faces(cell: Vector2i, sides: Array) -> bool:
		if not _burn.has(cell) or _burn[cell]:
			return false
		for side: Vector2i in sides:
			if not _burn.get(cell + side, false):
				return false
		return true


## The lines `Burning.fray` walks, by the sides the burnt lies on: one side
## (a straight run across it), or a corner's two (a staircase of single
## steps down a diagonal).
const LINES: Array[Array] = [
	[Vector2i(0, -1)], [Vector2i(1, 0)], [Vector2i(0, 1)], [Vector2i(-1, 0)],
	[Vector2i(1, 0), Vector2i(0, -1)], [Vector2i(1, 0), Vector2i(0, 1)],
	[Vector2i(-1, 0), Vector2i(0, -1)], [Vector2i(-1, 0), Vector2i(0, 1)],
]


## The way a line with the burnt on `sides` (LINES) runs: across its one
## side, or down its staircase's diagonal, rightward.
static func along(sides: Array) -> Vector2i:
	var first: Vector2i = sides[0]
	if sides.size() == 1:
		return Vector2i(absi(first.y), absi(first.x))
	var second: Vector2i = sides[1]
	var way := Vector2i(first.x, -second.y)
	return way if way.x > 0 else -way


## A slow noise over the plane, 0 to 1, a bend every BEND_CELLS cells (bend).
static func _slow(plane: Vector2i) -> float:
	var at := Vector2(plane) / BEND_CELLS
	var base := Vector2i(at.floor())
	var t := at - Vector2(base)
	t = t * t * (Vector2(3.0, 3.0) - 2.0 * t)
	var top := lerpf(_lattice(base), _lattice(base + Vector2i.RIGHT), t.x)
	var low := lerpf(_lattice(base + Vector2i.DOWN), _lattice(base + Vector2i.ONE), t.x)
	return lerpf(top, low, t.y)


static func _lattice(at: Vector2i) -> float:
	return float(absi(hash(Vector3i(at.x, at.y, 636))) % 1000) / 1000.0


## The dead tree a burnt rock cell grows (one of AshArt.SNAGS), or -1: on
## its own hash, never where the field grew a boulder.
static func snag(grid: Dictionary, cell: Vector2i) -> int:
	if Scatter.choice(grid, cell) == BOULDER:
		return -1
	var h := absi(hash(Vector3i(cell.x, cell.y, 308)))
	if h % 100 >= SNAGS:
		return -1
	return (h >> 8) % AshArt.SNAGS.size()


## The workings dressing `map`: {pieces: [piece], rails: n, spoil: n,
## standing: n}, every piece on a cell not in `bare`; flat ones on open
## ground off the roads, standing ones on the rock.
static func workings(map: MapData, bare: Dictionary) -> Dictionary:
	var pieces: Array[Dictionary] = []
	var out := {"pieces": pieces, "rails": 0, "spoil": 0, "standing": 0}
	var laid := {}
	for working: Dictionary in WORKINGS.get(map.id, []):
		var face: Vector2i = working["face"]
		if not _rock(map, bare, face):
			continue
		# Its shoring at the face, and beside it a cart on one side and a
		# winch or ore on the other, where the rock runs on.
		_stand(out, _piece(face, "ash", "shoring"))
		var west := face + Vector2i.LEFT
		var east := face + Vector2i.RIGHT
		if _rock(map, bare, west):
			var full := absi(hash(face)) % 3 != 0
			_stand(out, _piece(west, "props", CARTS[0] if full else CARTS[1], Vector2(1, 1)))
		if _rock(map, bare, east):
			if working["side"] == "winch":
				_stand(out, _piece(east, "dungeon", PunyDungeon.POST, Vector2(-2, 2)))
				_stand(out, _piece(east, "dungeon", PunyDungeon.POST, Vector2(10, 2)))
				_stand(out, _piece(east, "dungeon", PunyDungeon.WHEEL, Vector2(4, -3)))
			else:
				_stand(out, _piece(east, "props", ORE[absi(hash(east)) % ORE.size()], Vector2(-1, 1)))
		# The rails out from its foot.
		var line := rail_cells(working["rails"])
		for i in line.size():
			var cell := line[i]
			if not _open(map, bare, cell) or laid.has(cell):
				continue
			var ways := 0
			for j: int in [i - 1, i + 1]:
				if j < 0 or j >= line.size():
					continue
				var step := line[j] - cell
				ways |= {Vector2i.UP: DungeonArt.N, Vector2i.RIGHT: DungeonArt.E, Vector2i.DOWN: DungeonArt.S, Vector2i.LEFT: DungeonArt.W}[step]
			laid[cell] = true
			pieces.append(_piece(cell, "art", DungeonArt.rail(ways), Vector2.ZERO, true))
			out["rails"] += 1
		# Spoil heaped at its foot, either side of the rails.
		for side: Vector2i in [Vector2i(-1, 1), Vector2i(1, 1), Vector2i(-2, 2)]:
			var cell := face + side
			if _open(map, bare, cell) and not laid.has(cell):
				laid[cell] = true
				pieces.append(_piece(cell, "ash", "spoil_a" if (cell.x + cell.y) % 2 == 0 else "spoil_b", Vector2.ZERO, true))
				out["spoil"] += 1
	return out


## Every rail cell `map_id`'s workings lay, as a set: what the camps and the
## field's blocking scatter keep off (a camp broke the line, PIX-308; a
## boulder, PIX-689).
static func rails_on(map_id: String) -> Dictionary:
	var rails := {}
	for working: Dictionary in WORKINGS.get(map_id, []):
		for cell: Vector2i in rail_cells(working["rails"] as Array):
			rails[cell] = true
	return rails


## The cells of a rail line through `corners`, each step one cell, in order.
static func rail_cells(corners: Array) -> Array[Vector2i]:
	var line: Array[Vector2i] = []
	for i in corners.size():
		var to: Vector2i = corners[i]
		if line.is_empty():
			line.append(to)
			continue
		var at: Vector2i = line[-1]
		while at != to:
			at += Vector2i(signi(to.x - at.x), 0) if at.x != to.x else Vector2i(0, signi(to.y - at.y))
			line.append(at)
	return line


static func _piece(cell: Vector2i, sheet: String, tile: Variant, at := Vector2.ZERO, flat := false) -> Dictionary:
	return {"cell": cell, "sheet": sheet, "tile": tile, "sprite": "", "at": at, "tone": "", "flat": flat}


static func _stand(out: Dictionary, piece: Dictionary) -> void:
	out["pieces"].append(piece)
	out["standing"] += 1


## Rock a piece may stand against: a rock face with open ground below it,
## nothing standing there.
static func _rock(map: MapData, bare: Dictionary, cell: Vector2i) -> bool:
	return map.tile_at(cell) == "mountain" and not bare.has(cell) and WorldTiles.is_walkable(map.tile_at(cell + Vector2i.DOWN))


## Open ground a flat piece may lie on: walkable, off the roads and the ways
## on, nothing standing or lying there.
static func _open(map: MapData, bare: Dictionary, cell: Vector2i) -> bool:
	var tile := map.tile_at(cell)
	return tile in ["ash", "grass"] and map.is_walkable(cell) and not bare.has(cell) and not map.portals.has(cell)
