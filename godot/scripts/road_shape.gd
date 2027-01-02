class_name RoadShape
extends RefCounted
## areas: travel field +deepwood* +blackiron* +mirefen* +saltmere* +frostgate* +overworld* +mountain_road*
## The shape of a country road's ends and turns (PIX-404), as a mask the
## ground's shader reads (shaders/road_shape.gdshaderinc). The dual grid
## lays a road as its cells' block, its dirt a few pixels past their edges
## and its corners barely rounded, so the Deepwood glade's stubs ended in
## square blocks of dirt; and where a road and its ground are both dirt
## (Blackiron's ash), the edge was the region tint's cell boundary, and the
## roads stepped in sharp rectangles. Now the shader smooths the road's
## cells, each by its weight, into one field: a turn rounds out on its outside
## and fills in on its inside, and a lane's last cells weigh less, so a road
## narrows to a worn tip where it ends in the open. Where the road meets open
## country ground (OPEN) the land is drawn to that field, and its ruts run
## along it (road_shape.gdshaderinc's road_at). Never
## where it meets stone, a wall or water: Greyhold's courtyard
## (PIX-399) and a bank keep their own. Only the drawing
## changes: the grid, and so where the hero walks, doesn't. Worked out a few
## rows a slice (KeptGround), or at once (`image`); pure.

## What a road is on a map.
const ROAD := "path"
## A road up to this many cells across, between ground that isn't road, is a
## lane, carts' ruts down its middle; anything wider (a square, a crossing)
## is worn but not rutted.
const MAX_WIDTH := 3
## Which way a lane runs.
const ACROSS := 0
const DOWN := 1
## How many cells past the map's edges the mask reaches: the ground drawn
## past them (MapView.EDGE_PAD), and the two more its field reads.
const RING := 6
## The ground a country road meets in the open, its shape drawn there.
const OPEN := ["grass", "forest", "flowers", "crops", "ash", "marsh", "snow", "sand", "earth"]
## Rock: its foot stands back in its cells here and there (cliffs.gdshaderinc),
## and the road runs on up to it. (No road is lost against it, as in the open.)
const ROCK := ["mountain", "cave"]
## Water beside a road, and the boards over it: where a bank draws back from
## its cell, or a board stops short of it, the road lies on over the land
## there. (The road's own cells keep their edge on them.) The mask's green
## says WET there: that land has the tone of the open ground beside it.
const WATERS := ["water", "bridge"]
const WET := 0.75
## A lane's cells by how far they lie from its end in the open (0: the
## last), by the road's width: a track narrows over them to a worn tip (and
## the grass comes back over it: road_shape.gdshaderinc's ROAD_LOST).
const TAPER := {1: [0.5, 0.75], 2: [0.3, 0.5, 0.8], 3: [0.1, 0.3, 0.55, 0.8]}
## The mask's channels: red the cell's weight in the road (0 off it), green
## whether it's OPEN ground (1, or WET), or a road's cell where a lane runs
## DOWN the screen (RUNS_DOWN: its wear is drawn out along it), blue's top bit
## where carts run and leave their ruts (a lane's cells and those beside them:
## round its bends, a little way into a square, but not by its end, where the
## field closes in rings), its next the lane's own cells and its low six how
## trodden the cell is (_tread), alpha where the road meets open ground within
## a cell (the ground is drawn to the field there).

const RUNS_DOWN := 0.4
## The maps whose long straight roads wander (PIX-397, the Reach's: seen
## whole a ruler-drawn grid), as the shader reads the field (road_worn):
## each edge bends out off its cells by up to this many pixels and a little
## in, never so far its ruts meet it; straight by the map's edges and round each `still`
## cell, where the road meets what's drawn straight (the bridge's middle,
## the town's gate). Round every turn, junction and end the road keeps
## PIX-404's shape (`_alpha`).
const WANDERS := {"overworld": {"wander": 8.0, "still": [Vector2i(48, 29), Vector2i(48, 42)]}}
## Where roads wander, none of it within CALM_NEAR cells of a turn, a
## junction or an end (a vertex where the road's outline corners), all of
## it past CALM_FAR: PIX-404 rounded those, and an edge pushed out there
## squared them again.
const CALM_NEAR := 2.0
const CALM_FAR := 3.5
## How trodden a lane's cells are, by its width and the cell's place in it
## (feet keep to the middle), and what lies off every way across a square.
const TREAD := {1: [1.0], 2: [0.8, 0.8], 3: [0.45, 1.0, 0.45]}
const LOOSE := 0.2
## What people cross a square to: the ways out of it, and what of these
## opens on it or stands in it.
const DRAWS := ["door", "well", "shrine", "bridge"]
## How far out of the village's gate everybody still passes, in cells: no grass
## takes between the wheels there (it lay in the road like a spearhead).
const PASSED := 8
## How wide the way they wear is, in cells: all of it this near its line,
## none of it past that.
const WAY_NEAR := 0.3
const WAY_FAR := 1.25

## The mask, a cell a texel: texel (0, 0) is cell (-RING, -RING).
var image: Image
var _look: Dictionary
var _beyond: Callable
var _size: Vector2i
## Whether the map's roads wander (WANDERS), and the cells where none does
## and no grass takes between the wheels: the village's, whose streets are
## the town's own.
var _wanders: bool
var _streets: Rect2i
var _passed: Rect2i
## What the first pass read: open ground, water, the road's cells and their weights,
## the cells beside it, those by a lane, its own where it runs DOWN, and those
## by its end.
var _open := {}
var _water := {}
var _weights := {}
var _near := {}
var _rutted := {}
var _down := {}
var _ended := {}
## The second pass's: the vertex rows looked at.
var _vertex_rows := {}
## Where roads wander, each cell's distance in cells to the nearest vertex
## where the road's outline corners (within CALM_FAR).
var _cornered := {}
## Road cell -> how trodden it is, 0..1 (_tread), and the cells of no lane:
## the squares, crossings and bends.
var _trodden := {}
var _wide := {}
var _drawn_to := {}


## The mask of `look`'s roads (a map's ground as drawn, `size` cells), where
## `beyond(cell)` says what lies past its edges, at once; `wanders` if its
## roads wander (WANDERS), but for its `streets`.
static func image_of(look: Dictionary, beyond: Callable, size: Vector2i, wanders := false, streets := Rect2i()) -> Image:
	var shaping := RoadShape.new(look, beyond, size, wanders, streets)
	shaping.read_rows(0, shaping.read_count())
	shaping.draw_rows(0, shaping.draw_count())
	return shaping.image


func _init(look: Dictionary, beyond: Callable, size: Vector2i, wanders := false, streets := Rect2i()) -> void:
	_look = look
	_beyond = beyond
	_size = size
	_wanders = wanders
	_streets = streets
	_passed = streets.grow(PASSED) if streets.has_area() else streets
	image = Image.create(size.x + 2 * RING, size.y + 2 * RING, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))


## How many rows the first pass reads: the mask's, and one more all round
## (its edge's neighbours).
func read_count() -> int:
	return _size.y + 2 * RING + 2


func draw_count() -> int:
	return _size.y + 2 * RING


## The first pass, its rows [from, to) (from 0, the row a cell above the
## mask's first): the ground, and each road cell's weight.
func read_rows(from: int, to: int) -> void:
	for row in range(from, mini(to, read_count())):
		var y := row - RING - 1
		for x in range(-RING - 1, _size.x + RING + 1):
			var cell := Vector2i(x, y)
			var tile := ground_at(_look, _beyond, cell)
			if tile == ROAD:
				var lane := lane_of(_look, _beyond, cell)
				_weights[cell] = weight(_look, _beyond, cell, lane)
				if lane.is_empty():
					_wide[cell] = true
				else:
					_trodden[cell] = TREAD[lane[1]][lane[2]]
					if lane[0] == DOWN:
						_down[cell] = true
				# Its end in the open, or against a gate, a door or a bridge.
				var stops: bool = _weights[cell] < 1.0
				if not lane.is_empty() and not stops:
					var along := Vector2i.RIGHT if lane[0] == ACROSS else Vector2i.DOWN
					stops = ground_at(_look, _beyond, cell + along) != ROAD or ground_at(_look, _beyond, cell - along) != ROAD
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						_near[cell + Vector2i(dx, dy)] = true
						if not lane.is_empty():
							_rutted[cell + Vector2i(dx, dy)] = true
							if stops:
								_ended[cell + Vector2i(dx, dy)] = true
			elif tile in OPEN or tile in ROCK:
				_open[cell] = true
			elif tile in WATERS:
				_water[cell] = true
			if tile in DRAWS:
				_drawn_to[cell] = true


## The second pass, once the first is done, its rows [from, to) (from 0,
## the mask's first): each cell's texel.
func draw_rows(from: int, to: int) -> void:
	if from == 0:
		_tread()
	for row in range(from, mini(to, draw_count())):
		var y := row - RING
		# Calm within CALM_FAR of a corner, so four rows either way.
		if _wanders:
			for vy in range(y - 4, y + 5):
				_turns(vy)
		for x in range(-RING, _size.x + RING):
			var cell := Vector2i(x, y)
			var road := _weights.has(cell)
			var open := _open.has(cell) or (_water.has(cell) and _near.has(cell))
			if not open and not road:
				continue
			# All across a lane narrowing to its end: the middle of a wide one,
			# no open ground beside it, was cut off along its last cell's side.
			var edge: bool = _weights[cell] < 1.0 if road else _near.has(cell)
			if road:
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						edge = edge or _open.has(cell + Vector2i(dx, dy))
			var green := 1.0 if _open.has(cell) else (WET if open else (RUNS_DOWN if _down.has(cell) else 0.0))
			var carts := (128 if _rutted.has(cell) and not _ended.has(cell) else 0) + (64 if road and not _wide.has(cell) and not _passed.has_point(cell) else 0)
			image.set_pixel(x + RING, y + RING, Color(_weights.get(cell, 0.0), green, (carts + roundi(_trodden.get(cell, 0.0) * 63.0)) / 255.0, _alpha(cell, edge)))


## Where feet have worn each square (its cells of no lane that touch): along
## the straight ways between what draws them over it (the lanes that leave
## it, its doors, its well), the busiest where those cross; loose earth
## elsewhere.
func _tread() -> void:
	var left := _wide.duplicate()
	while not left.is_empty():
		var square := {}
		var open: Array = [left.keys()[0]]
		var ends := {}  # the way out -> the cells it leaves by
		while not open.is_empty():
			var cell: Vector2i = open.pop_back()
			if square.has(cell):
				continue
			square[cell] = true
			left.erase(cell)
			for step: Vector2i in Rampart.STEPS.values():
				var next := cell + step
				if _wide.has(next):
					open.append(next)
				elif _trodden.has(next) or _drawn_to.has(next):
					ends.get_or_add(step, {})[cell] = true
		var met: Array[Vector2] = []
		for step: Vector2i in ends:
			met.append_array(_met(ends[step], step))
		_wear(square, met)
	for cell: Vector2i in _wide:
		_trodden[cell] = maxf(_trodden.get(cell, 0.0), LOOSE)


## The middles of the runs of touching cells `ends`, by the side `step` they
## leave the square on: a way out three cells wide is one end.
static func _met(ends: Dictionary, step: Vector2i) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var left := ends.duplicate()
	while not left.is_empty():
		var open: Array = [left.keys()[0]]
		var sum := Vector2.ZERO
		var count := 0
		while not open.is_empty():
			var cell: Vector2i = open.pop_back()
			if not left.erase(cell):
				continue
			sum += Vector2(cell)
			count += 1
			open.append(cell + Vector2i(step.y, step.x))
			open.append(cell - Vector2i(step.y, step.x))
		out.append(sum / count + Vector2(step) * 0.5)
	return out


## Wears `square`'s cells along the way between each two of `ends`, the more
## of them pass the more.
func _wear(square: Dictionary, ends: Array[Vector2]) -> void:
	for i in ends.size():
		for j in range(i + 1, ends.size()):
			for cell: Vector2i in square:
				var off := Vector2(cell).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(cell), ends[i], ends[j]))
				if off < WAY_FAR:
					var here := 0.75 * (1.0 - smoothstep(WAY_NEAR, WAY_FAR, off))
					_trodden[cell] = 1.0 - (1.0 - _trodden.get(cell, 0.0)) * (1.0 - here)


## The vertices of row `vy` where the road's outline corners: each cell's
## distance to the nearest.
func _turns(vy: int) -> void:
	if _vertex_rows.has(vy):
		return
	_vertex_rows[vy] = true
	for vx in range(-RING, _size.x + RING + 1):
		var vertex := Vector2i(vx, vy)
		if _corners(vertex):
			for dy in range(-4, 4):
				for dx in range(-4, 4):
					var cell := vertex + Vector2i(dx, dy)
					var away := Vector2(dx + 0.5, dy + 0.5).length()
					if away < _cornered.get(cell, CALM_FAR):
						_cornered[cell] = away


## Road cell `cell`'s weight: 1, or less over its lane's last cells before
## an end in the open (TAPER). A crossing, a bend or a square weighs whole.
static func weight(look: Dictionary, beyond: Callable, cell: Vector2i, lane := lane_of(look, beyond, cell)) -> float:
	if lane.is_empty():
		return 1.0
	var from_end := ends_in(look, beyond, cell, lane[0], TAPER[lane[1]].size())
	return TAPER[lane[1]][from_end] if from_end >= 0 else 1.0


## How many cells road cell `cell` lies from its lane's end in OPEN ground,
## either way along `axis` (ACROSS or DOWN): 0 the last, 1 the one
## before; -1 `reach` cells off or further, or where the lane runs on into
## anything else (a door, a bridge, stone, the map beside) or has come to one
## of DRAWS at its side: it leads there. A lane that ends beside another
## running on narrows the road into it; the other runs on whole.
static func ends_in(look: Dictionary, beyond: Callable, cell: Vector2i, axis: int, reach: int) -> int:
	var along := Vector2i.RIGHT if axis == ACROSS else Vector2i.DOWN
	var nearest := -1
	for way: int in [1, -1]:
		for from_end in reach:
			var at: Vector2i = cell + along * way * from_end
			if ground_at(look, beyond, at) != ROAD or _leads_off(look, beyond, at, Vector2i(along.y, along.x)):
				break
			if ground_at(look, beyond, at + along * way) in OPEN:
				if nearest < 0 or from_end < nearest:
					nearest = from_end
				break
	return nearest


## Whether one of DRAWS stands at either side of the lane at `cell`, `across`
## it.
static func _leads_off(look: Dictionary, beyond: Callable, cell: Vector2i, across: Vector2i) -> bool:
	for side: Vector2i in [across, -across]:
		if ground_at(look, beyond, cell + side * (_run(look, beyond, cell, side) + 1)) in DRAWS:
			return true
	return false


## Whether the road's outline corners at `vertex` on any ground: a turn, a
## junction or an end (one or three of the cells round it road, or two
## across a diagonal), or a lane narrowing to its end.
func _corners(vertex: Vector2i) -> bool:
	var cells := [vertex + Vector2i(-1, -1), vertex + Vector2i(0, -1), vertex, vertex + Vector2i(-1, 0)]
	var roads := 0
	for cell: Vector2i in cells:
		if _weights.has(cell):
			roads += 1
			if _weights[cell] < 1.0:
				return true
	return roads == 1 or roads == 3 or (roads == 2 and _weights.has(cells[0]) == _weights.has(cells[2]))


## The mask's alpha for `cell`: whether the road meets open ground there
## (`edge`, its top bit), and where roads wander how far they may (its low
## seven bits, road_shape.gdshaderinc's road_calm): not at all near a corner
## or in the village's streets, easing in past it.
func _alpha(cell: Vector2i, edge: bool) -> float:
	if not _wanders:
		return 1.0 if edge else 0.0
	var calm := 0.0 if _streets.has_point(cell) else clampf((_cornered.get(cell, CALM_FAR) - CALM_NEAR) / (CALM_FAR - CALM_NEAR), 0.0, 1.0)
	return ((128 if edge else 0) + roundi(calm * 127.0)) / 255.0


## Where in a road `cell` lies: [which way it runs, its width in cells, the
## cell's place counted from the left or top], or [] for a crossing, a bend
## or a square (wider than MAX_WIDTH both ways).
static func lane_of(grid: Dictionary, beyond: Callable, cell: Vector2i) -> Array:
	var left := _run(grid, beyond, cell, Vector2i.LEFT)
	var up := _run(grid, beyond, cell, Vector2i.UP)
	var along_x := left + _run(grid, beyond, cell, Vector2i.RIGHT) + 1
	var along_y := up + _run(grid, beyond, cell, Vector2i.DOWN) + 1
	if along_y <= MAX_WIDTH and along_x > along_y:
		return [ACROSS, along_y, up]
	if along_x <= MAX_WIDTH and along_y > along_x:
		return [DOWN, along_x, left]
	return []


## Road cells from `cell` toward `step`, up to MAX_WIDTH + 1.
static func _run(grid: Dictionary, beyond: Callable, cell: Vector2i, step: Vector2i) -> int:
	var count := 0
	while count <= MAX_WIDTH and ground_at(grid, beyond, cell + step * (count + 1)) == ROAD:
		count += 1
	return count


## The ground at `cell`: the map's, or past its edges what lies there.
static func ground_at(grid: Dictionary, beyond: Callable, cell: Vector2i) -> String:
	return grid[cell] if grid.has(cell) else beyond.call(cell)
