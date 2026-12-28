class_name DungeonShape
## areas: dungeon +seacave* +shafts* +cellars* +icecave* +vault*
## The line a dungeon's rock keeps round its rooms, from the cells they were
## cut in: a hollow the sea, the ice or a pick has made has no right angle, so
## there the cells' outline is worn round and then broken as rock breaks; what
## a mason built keeps its corners, and a stair of single cells is one straight
## wall at a slant. Walked and fought over by the cell as ever: the line strays
## a few pixels from them and no more (test_dungeon_shape). Nothing strays by a
## lamp, a door or a stair, which hang on their cells.
## What it comes to is told a column of pixels at a time (`spans`): how far up
## a wall's face goes, where the ground before it begins and where it ends.
## DungeonArt paints from that, and nothing else knows of it. Pure.

const TILE := MapView.TILE
## Which looks are hollows, and how strongly their line wanders and breaks; no
## farther than STRAYS from its cells', into the ground and into the rock: a
## room is a little wider than one walks it, never narrower.
const BROKEN := {"ice": 1.0, "sea": 1.0, "mine": 0.6}
const STRAYS := Vector2(2.0, 8.0)
## The outline is followed a point every so many pixels, each worn to the mean
## of those `WORN` px round it (a bell's width) within REACH points; less round
## a rock that stands alone, SMALL points of line or less.
const STEP := 4
const WORN := 12.0
const REACH := 7
const SMALL := 64
## How near a lamp, a door or a stair the line is the cells' own, and from how
## far it is itself again.
const HELD := 18.0
const FREE := 34.0
## How high a wall stands, in pixels: a mason builds one storey or two; rock
## stands anywhere between, and a lamp hangs under no less than UNDER_ROOF.
const STOREY := 32
const HIGH := 56
const UNDER_ROOF := 40
## The rock left standing over a wall before the ground beyond it, and the
## least of it that is a wall at all: less is a fold in a steep one.
const COPING := 9
const FOLD := 12
## How much of a wall is its end, where a way beside it may waver behind it;
## how far its foot goes up or down from a column to the next before one sees
## it edge on, and the least of it that has a face.
const END_OF := 12
const EDGE_ON := 4
const LEAST := 6
## What one span is made of, in `spans`.
enum { TOP, FOOT, END, PARTS }
## What one sees at a pixel (`kind`): the rock's top, a wall's face, ground.
enum { ROCK, FACE, GROUND }

## The columns of the picture, west to east: [TOP, FOOT, END] of every stretch
## of ground down each, all in the picture's pixels: rock down to TOP, a wall's
## face down to FOOT, ground down to END.
var spans: Array[PackedInt32Array] = []
var size: Vector2i
## Whether it was built: its corners are corners, its walls whole storeys.
var built: bool


## `open`: a byte a cell, 1 where there is ground, `wide` to a row, rock all
## round. `held`: the middles of the feet of what hangs on its cell, in pixels.
func _init(open: PackedByteArray, wide: int, look: String, held: PackedVector2Array, seed_: int) -> void:
	size = Vector2i(wide, open.size() / wide) * TILE
	built = not BROKEN.has(look)
	var crossed: Array[PackedFloat32Array] = []
	for x in size.x:
		crossed.append(PackedFloat32Array())
	var bends := FastNoiseLite.new()
	bends.noise_type = FastNoiseLite.TYPE_VALUE_CUBIC
	bends.seed = seed_
	for ring in _rings(open, wide):
		_cross(_squared(ring) if built else _worn(ring, held, float(BROKEN[look]), bends), crossed)
	_span(crossed)
	if built:
		_storeys()
	else:
		_heights(held, bends)


## `part` (TOP, FOOT, END) of the stretch of ground in column `x` whose own is
## nearest `y`, or `y` where none is as near as a FOLD.
func near(x: int, y: int, part: int) -> int:
	var out := y
	if x >= 0 and x < size.x:
		var least := FOLD
		var column := spans[x]
		for i in range(part, column.size(), PARTS):
			if absi(column[i] - y) < least:
				least = absi(column[i] - y)
				out = column[i]
	return out


## What one sees at `at`, a pixel of the picture.
func kind(at: Vector2i) -> int:
	if at.x >= 0 and at.x < size.x:
		var column := spans[at.x]
		for i in range(0, column.size(), PARTS):
			if at.y >= column[i + TOP] and at.y < column[i + END]:
				return FACE if at.y < column[i + FOOT] else GROUND
	return ROCK


## The outlines of the open ground, each corner of a cell it passes, ground on
## the right of the way it runs (y down). Where two rooms touch at a corner it
## stays round the one it is in.
static func _rings(open: PackedByteArray, wide: int) -> Array[PackedVector2Array]:
	var ways := {}
	for i in open.size():
		if open[i] == 0:
			continue
		var at := Vector2i(i % wide, i / wide)
		for side: Array in [[-wide, Vector2i.ZERO, 0], [1, Vector2i.RIGHT, 1], [wide, Vector2i.ONE, 2], [-1, Vector2i.DOWN, 3]]:
			if open[i + side[0]] == 0:
				var from: Vector2i = at + side[1]
				ways[from] = ways.get(from, 0) | 1 << int(side[2])
	var out: Array[PackedVector2Array] = []
	const STEPS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
	for start: Vector2i in ways:
		while ways[start] != 0:
			var ring := PackedVector2Array()
			var at := start
			var way := 0
			while ways[start] & 1 << way == 0:
				way += 1
			var first := way
			while true:
				ring.append(at)
				ways[at] &= ~(1 << way)
				at += STEPS[way]
				var next := -1
				for turn: int in [1, 0, 3]:
					if ways[at] & 1 << (way + turn) % 4 != 0:
						next = (way + turn) % 4
						break
				if next < 0 or at == start and next == first:
					break
				way = next
			out.append(ring)
	return out


## A built wall's line round `ring`, in pixels: its corners as they are, but a
## stair of single cells, three corners of it or more, one wall at a slant.
static func _squared(ring: PackedVector2Array) -> PackedVector2Array:
	var n := ring.size()
	var corners := PackedVector2Array()
	var turns := PackedFloat32Array()
	for i in n:
		var before := ring[i] - ring[i - 1]
		var after := ring[(i + 1) % n] - ring[i]
		if before != after:
			corners.append(ring[i])
			turns.append(before.cross(after))
	var out := PackedVector2Array()
	n = corners.size()
	# Whether each corner and the one after it are one step of a stair.
	var steps: Array[bool] = []
	for i in n:
		steps.append(corners[i].distance_squared_to(corners[(i + 1) % n]) == 1.0 and turns[i] != turns[(i + 1) % n])
	for i in n:
		var from_step := steps[i - 1]
		var to_step := steps[i]
		var in_stair := from_step and to_step or from_step and steps[i - 2] or to_step and steps[(i + 1) % n]
		if not in_stair:
			out.append(corners[i] * TILE)
		elif not from_step:
			out.append((corners[i] - (corners[i] - corners[i - 1]).normalized() * 0.5) * TILE)
		elif not to_step:
			out.append((corners[i] + (corners[(i + 1) % n] - corners[i]).normalized() * 0.5) * TILE)
	return out


## The line round `ring` where nobody built it, in pixels: worn round, then
## broken by `by` px at the most, and by what is `held` the cells' own.
static func _worn(ring: PackedVector2Array, held: PackedVector2Array, by: float, bends: FastNoiseLite) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in ring.size():
		var from := ring[i] * TILE
		var step := (ring[(i + 1) % ring.size()] - ring[i]) * STEP
		for k in TILE / STEP:
			points.append(from + step * k)
	var n := points.size()
	var bell := PackedFloat32Array()
	var whole := 0.0
	for k in REACH + 1:
		bell.append(exp(-0.5 * pow(k * STEP / (WORN * minf(1.0, n / float(SMALL))), 2.0)))
		whole += bell[k] * (1.0 if k == 0 else 2.0)
	var out := PackedVector2Array()
	out.resize(n)
	for i in n:
		var free := 1.0
		for each in held:
			free = minf(free, smoothstep(HELD, FREE, points[i].distance_to(each)))
		if free == 0.0:
			out[i] = points[i]
			continue
		var mean := points[i] * bell[0]
		for k in range(1, REACH + 1):
			mean += (points[i - k] + points[(i + k) % n]) * bell[k]
		mean /= whole
		var along := (points[(i + 2) % n] - points[i - 2]).normalized()
		var off := 2.5 + by * (bends.get_noise_2dv(mean * 1.7) * 7.0 + bends.get_noise_2dv(mean * 4.5 + Vector2(500, 0)) * 4.0 + bends.get_noise_2dv(mean * 13.0) * 2.0)
		out[i] = points[i].lerp(mean + along.orthogonal() * clampf(off, -STRAYS.x, STRAYS.y), free)
	return out


## Where `line` crosses the middle of each column, and which way: down into
## ground as it stands, out of it with a minus.
static func _cross(line: PackedVector2Array, crossed: Array[PackedFloat32Array]) -> void:
	for i in line.size():
		var from := line[i - 1]
		var to := line[i]
		if from.x == to.x:
			continue
		var into := 1.0 if to.x > from.x else -1.0
		var slope := (to.y - from.y) / (to.x - from.x)
		for x in range(maxi(ceili(minf(from.x, to.x) - 0.5), 0), mini(ceili(maxf(from.x, to.x) - 0.5), crossed.size())):
			crossed[x].append((from.y + (x + 0.5 - from.x) * slope) * into)


## `spans` from the crossings, every wall as high as there is rock for: its
## heights are yet to be told.
func _span(crossed: Array[PackedFloat32Array]) -> void:
	for x in crossed.size():
		var row := Array(crossed[x])
		row.sort_custom(func(a: float, b: float) -> bool: return absf(a) < absf(b))
		var column := PackedInt32Array()
		var deep := 0
		var from := 0.0
		for at: float in row:
			if at > 0.0:
				if deep == 0:
					from = at
				deep += 1
				continue
			deep -= 1
			if deep != 0:
				continue
			var foot := roundi(from)
			var last := column.size() - PARTS
			if last >= 0 and foot - column[last + END] < FOLD:
				column[last + END] = roundi(-at)
				continue
			var over := maxi(foot - (column[last + END] + COPING if last >= 0 else 1), 0)
			column.append_array([foot - mini(over, HIGH), foot, roundi(-at)])
		spans.append(column)


## Every wall from its west end to its east one: [[column, where its stretch of
## ground stands there]], as far as its foot goes on from a column to the next.
func _walls() -> Array[Array]:
	var out: Array[Array] = []
	var going: Array[Array] = []
	for x in size.x:
		var here: Array[Array] = []
		for i in range(0, spans[x].size(), PARTS):
			var foot := spans[x][i + FOOT]
			var wall: Array = []
			for other in going:
				if absi(spans[x - 1][other[-1].y + FOOT] - foot) < (2 if built else EDGE_ON):
					wall = other
					break
			if wall.is_empty():
				out.append(wall)
			else:
				going.erase(wall)
			wall.append(Vector2i(x, i))
			here.append(wall)
		going = here
	return out


## A wall's top at `at` is `top`: what ground there is behind it ends before
## it, and `far` more where the rock slopes up from the wall's own end.
func _raise(at: Vector2i, top: int, far := 0) -> void:
	var column := spans[at.x]
	column[at.y + TOP] = top
	if at.y > 0:
		var before := at.y - PARTS
		column[before + END] = mini(column[before + END], top - COPING - far)
		column[before + FOOT] = mini(column[before + FOOT], column[before + END])
		column[before + TOP] = mini(column[before + TOP], column[before + END])


## A built wall stands one storey or two along the whole of it, or goes as high
## as it can where it can't.
func _storeys() -> void:
	for wall in _walls():
		var room := HIGH
		for at: Vector2i in wall:
			room = mini(room, spans[at.x][at.y + FOOT] - spans[at.x][at.y + TOP])
		for at: Vector2i in wall:
			spans[at.x][at.y + TOP] = spans[at.x][at.y + FOOT] - (HIGH if room >= HIGH else mini(room, STOREY))


## Rock stands as high as it happens to, its top no steeper than one could
## climb, and over what is `held` high enough to hold it. At a wall's ends,
## where a way goes in beside it, it stands before that way's edge.
func _heights(held: PackedVector2Array, bends: FastNoiseLite) -> void:
	for wall in _walls():
		var highs := PackedInt32Array()
		for at: Vector2i in wall:
			highs.append(spans[at.x][at.y + FOOT] - spans[at.x][at.y + TOP])
		var n := wall.size()
		if n < LEAST:
			for at: Vector2i in wall:
				_raise(at, spans[at.x][at.y + FOOT])
			continue
		var most: int = Array(highs).max()
		for k in mini(END_OF, n):
			highs[k] = maxi(highs[k], highs[END_OF] if n > END_OF * 2 else most)
			highs[n - 1 - k] = maxi(highs[n - 1 - k], highs[n - 1 - END_OF] if n > END_OF * 2 else most)
		for k in n:
			var at: Vector2i = wall[k]
			var stands := lerpf(STOREY - 2.0, HIGH + 6.0, clampf(0.5 + bends.get_noise_2d(at.x * 2.2, 90.0) * 0.9, 0.0, 1.0))
			for each in held:
				if absf(each.x - at.x) < TILE and absf(each.y - spans[at.x][at.y + FOOT]) < TILE:
					stands = maxf(stands, UNDER_ROOF)
			highs[k] = mini(highs[k], roundi(stands))
		for k in range(1, n):
			highs[k] = mini(highs[k], highs[k - 1] + 1 + k % 2)
		for k in range(n - 2, -1, -1):
			highs[k] = mini(highs[k], highs[k + 1] + 1 + k % 2)
		# Round a corner its foot climbs out of sight: its top runs on level.
		for inner: int in [mini(END_OF, n / 2), n - 1 - mini(END_OF, n / 2)]:
			var level := spans[wall[inner].x][wall[inner].y + FOOT] - highs[inner]
			for k in (range(inner) if inner <= n / 2 else range(inner + 1, n)):
				highs[k] = clampi(spans[wall[k].x][wall[k].y + FOOT] - level, 0, highs[k])
		for k in n:
			_raise(wall[k], spans[wall[k].x][wall[k].y + FOOT] - highs[k], mini(mini(k, n - 1 - k) * 3 / 2 - COPING, END_OF))
