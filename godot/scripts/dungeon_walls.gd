class_name DungeonWalls
## areas: dungeon +seacave* +shafts* +cellars* +icecave* +vault*
## The rock of a dungeon's floor laid along its line (DungeonShape) from its
## look's strips (tools/hand/dungeon_rock.py), each as long as a BAND and
## closed on itself: a wall's face a column of pixels at a time, so that every
## seam and course in it bends as the wall does; what hangs over its top and
## what has gathered at its foot; its shade on the floor. The rock's top has
## its edge: a crust stroked round it, dot by dot from the deepest step to the
## first, where nobody laid it, or a mason's coping, a row of it at a time from
## the deepest to the first, so that two of them meet at a mitre. Pure.

## How long a strip is, how high a wall's foot is drawn over the ground's
## first row, and how far a wall's shade lies on the floor: before it, and
## beside one that stands to the west.
const BAND := 128
const FOOT_UP := 8
const SHADE := Vector2i(3, 5)
## How deep a coping is drawn, a side of it after another (north, east, south,
## west: where the open ground lies).
const COPING := 12
enum { NORTH, EAST, SOUTH, WEST }
## A wall that falls away to the left by more than this over SLOPE pixels
## either way of a column is turned from the light.
const TURNED := 2
const SLOPE := 3
## The least of a wall's side that is one, in pixels: less is a step in it.
const UPRIGHT := 3
## How far from a built wall's end what lies at its foot starts to thin out.
const TAPER := 7

static var _dots := {}


## How many times `edge` is asked for: as often as a look's crust has steps.
const EDGES := 4


## The floor laid everywhere, and the edges of the rock worked out. `work` is
## DungeonArt's: its `shape`, `sheet` (DungeonArt._sheet), and its `ground` and
## `rock`, their first pixel that of the cell EDGE up and left of the map's.
static func begin(work: Dictionary) -> void:
	var ground: Image = work["ground"]
	for y in range(DungeonArt.EDGE * MapView.TILE - BAND, ground.get_height(), BAND):
		for x in range(DungeonArt.EDGE * MapView.TILE - BAND, ground.get_width(), BAND):
			ground.blit_rect(work["sheet"]["image"], work["sheet"]["floor"], Vector2i(x, y))
	work["sides"] = _sides(work["shape"])
	work["runs"] = _runs(work["shape"])
	if not work["shape"].built:
		work["spots"] = _spots(work["shape"], work["sides"])


## The rock's edge, the `i`-th time of EDGES: a step of its crust, the deepest
## first, or all of its coping at once.
static func edge(work: Dictionary, i: int) -> void:
	var cuts: Dictionary = work["sheet"]
	if not work["shape"].built:
		if i < cuts["steps"].size():
			_crust(work["spots"], cuts, cuts["steps"].size() - 1 - i, work["rock"])
	elif i == 0:
		_cope(work["sides"], work["runs"], cuts["image"], cuts["rim"], work["rock"])


## The walls stood up along their feet, and their shade on the floor.
static func stand(work: Dictionary) -> void:
	var shape: DungeonShape = work["shape"]
	var cuts: Dictionary = work["sheet"]
	var from: Image = cuts["image"]
	var ground: Image = work["ground"]
	var rock: Image = work["rock"]
	var sides: Array = work["sides"]
	var runs: Array = work["runs"]
	if not shape.built:
		for run: Array in runs:
			rock.fill_rect(Rect2i(run[0], run[2] - 1, run[1], 1), cuts["ink"])
			rock.fill_rect(Rect2i(run[0], run[4], run[1], 1), cuts["ink"])
		for side: Array in sides:
			rock.fill_rect(Rect2i(side[0] - int(side[3] == EAST), side[1], 1, side[2] - side[1]), cuts["ink"])
	for side: Array in sides:
		if side[3] == EAST and side[2] - side[1] >= UPRIGHT:
			_shade(from, cuts["floor_low"], ground, Rect2i(side[0], side[1], SHADE.x, side[2] - side[1]))
	for run: Array in runs:
		var wide: int = run[1]
		var high: int = run[3] - run[2]
		var at := Vector2i(run[0], run[2])
		var along := _along(at.x)
		var wall: Rect2i = cuts["wall_low" if run[5] else "wall"]
		rock.blit_rect(from, Rect2i(wall.position + Vector2i(along, wall.size.y - high), Vector2i(wide, high)), at)
		if cuts.has("lip"):
			rock.blend_rect(from, Rect2i(cuts["lip"].position + Vector2i(along, 0), Vector2i(wide, mini(cuts["lip"].size.y, high))), at)
		rock.fill_rect(Rect2i(at.x, run[3], wide, run[4] - run[3]), Color.TRANSPARENT)
		_shade(from, cuts["floor_low"], ground, Rect2i(at.x, run[3], wide, mini(SHADE.y, run[4] - run[3])))
	if shape.built:
		_ends(work)
	for run: Array in runs:
		_foot(from, cuts["foot"], rock, run, shape.built and _free(shape, run, false), shape.built and _free(shape, run, true))


## How far along its strip the column `x` of the picture lies: the map's own
## first is the strip's.
static func _along(x: int) -> int:
	return posmod(x - DungeonArt.EDGE * MapView.TILE, BAND)


## Every stretch of ground and its wall in runs of columns alike: [the first,
## how many, top, foot, end, whether its wall is turned from the light], none
## past the end of its strip.
static func _runs(shape: DungeonShape) -> Array:
	var out: Array = []
	var going := {}
	for x in shape.size.x:
		var column := shape.spans[x]
		var here := {}
		for i in range(0, column.size(), DungeonShape.PARTS):
			var foot := column[i + DungeonShape.FOOT]
			var falls := shape.near(x - SLOPE, foot, DungeonShape.FOOT) - shape.near(x + SLOPE, foot, DungeonShape.FOOT)
			var low := falls > TURNED or shape.built and shape.kind(Vector2i(x - SLOPE, foot - SLOPE)) == DungeonShape.ROCK
			var key := Vector4i(column[i], foot, column[i + DungeonShape.END], int(low))
			var run: Array = going.get(key, [])
			if run.is_empty() or _along(x) == 0:
				run = [x, 0, key.x, key.y, key.z, low]
				out.append(run)
			run[1] += 1
			here[key] = run
		going = here
	return out


## Every upright side of the rock: [the column east of it, from this row, to
## that one, EAST where the ground lies east of it or WEST].
static func _sides(shape: DungeonShape) -> Array:
	var out: Array = []
	for x in range(1, shape.size.x):
		var west := shape.spans[x - 1]
		var east := shape.spans[x]
		if west == east:
			continue
		var i := 0
		var k := 0
		var from := 0
		var in_west := false
		var in_east := false
		var ends := west.size() / DungeonShape.PARTS * 2
		var other_ends := east.size() / DungeonShape.PARTS * 2
		while i < ends or k < other_ends:
			var a := west[i / 2 * DungeonShape.PARTS + (i % 2) * DungeonShape.END] if i < ends else 1 << 20
			var b := east[k / 2 * DungeonShape.PARTS + (k % 2) * DungeonShape.END] if k < other_ends else 1 << 20
			var next := mini(a, b)
			if in_west != in_east and next > from:
				out.append([x, from, next, EAST if in_east else WEST])
			from = next
			if a == next:
				in_west = not in_west
				i += 1
			if b == next:
				in_east = not in_east
				k += 1
	return out


static func _shade(from: Image, low: Rect2i, ground: Image, on: Rect2i) -> void:
	while on.size.y > 0:
		var part := mini(on.size.y, BAND)
		ground.blit_rect(from, Rect2i(low.position + Vector2i(_along(on.position.x), _along(on.position.y)), Vector2i(on.size.x, mini(part, low.size.y - _along(on.position.y)))), on.position)
		part = mini(part, low.size.y - _along(on.position.y))
		on.position.y += part
		on.size.y -= part


## Every pixel of the rock's line that its crust is stroked from: [x, y, whether
## it is lit: where the ground lies north or west of it], along the line's flat
## parts, and up its sides.
static func _spots(shape: DungeonShape, sides: Array) -> Array[PackedInt32Array]:
	var out: Array[PackedInt32Array] = [PackedInt32Array(), PackedInt32Array()]
	for x in shape.size.x:
		var column := shape.spans[x]
		for i in range(0, column.size(), DungeonShape.PARTS):
			var top := column[i + DungeonShape.TOP]
			var end := column[i + DungeonShape.END] - 1
			out[0].append_array([x, top, int(shape.near(x + SLOPE, top, DungeonShape.TOP) - shape.near(x - SLOPE, top, DungeonShape.TOP) > SLOPE * 2)])
			out[0].append_array([x, end, int(shape.near(x + SLOPE, end + 1, DungeonShape.END) - shape.near(x - SLOPE, end + 1, DungeonShape.END) <= SLOPE * 2)])
	for side: Array in sides:
		if side[2] - side[1] >= UPRIGHT:
			for y in range(side[1], side[2]):
				out[1].append_array([side[0] - int(side[3] == WEST), y, int(side[3] == WEST)])
	return out


## The rock's edge where nobody laid it: the `k`-th of `cuts.steps`, a dot every
## few pixels of the line (`spots`), as wide as the step is deep there.
static func _crust(spots: Array[PackedInt32Array], cuts: Dictionary, k: int, rock: Image) -> void:
	var wander := FastNoiseLite.new()
	wander.noise_type = FastNoiseLite.TYPE_VALUE
	wander.frequency = 0.2
	var square: int = cuts["square"]
	var far := float(cuts["steps"][k][0]) + 1.0
	var more := float(cuts["steps"][k][1])
	var every := maxi(int(far * 0.5), 1)
	for upright in 2:
		var along := spots[upright]
		for i in range(0, along.size(), 3):
			if along[i + upright] % every != 0:
				continue
			var at := Vector2i(along[i], along[i + 1])
			var off := at / square * (5 if square > 1 else 1)
			var deep := far + more * clampf(0.5 + 0.7 * wander.get_noise_2d(off.x, off.y + k * 97), 0.0, 1.0)
			var dot := _dot(cuts["tones"][k][along[i + 2]], roundi(deep * 2.0))
			rock.blit_rect_mask(dot, dot, Rect2i(Vector2i.ZERO, dot.get_size()), at - dot.get_size() / 2)


## A dot of `ink`, `halves` half pixels from its middle to its edge.
static func _dot(ink: Color, halves: int) -> Image:
	var key := Vector2i(ink.to_rgba32(), halves)
	if not _dots.has(key):
		var reach := halves / 2
		var dot := Image.create(reach * 2 + 1, reach * 2 + 1, false, Image.FORMAT_RGBA8)
		for y in range(-reach, reach + 1):
			for x in range(-reach, reach + 1):
				if (x * x + y * y) * 4 <= halves * halves:
					dot.set_pixel(x + reach, y + reach, ink)
		_dots[key] = dot
	return _dots[key]


## The rock's edge where a mason laid it: `rim`'s stones along every side of
## it, their backs first. At a slant a row reaches half as far past its ends:
## its stones are as deep as the others across it.
static func _cope(sides: Array, runs: Array, from: Image, rim: Rect2i, rock: Image) -> void:
	# [from, how many, the row or the column its rows are laid from, side]
	var lines: Array = []
	var going := {}
	runs = runs.duplicate()
	runs.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for run: Array in runs:
		for key: Vector2i in [Vector2i(run[2] - 1, SOUTH), Vector2i(run[4], NORTH)]:
			var line: Array = going.get(key, [])
			if line.is_empty() or line[0] + line[1] != run[0]:
				line = [run[0], 0, key.x, key.y]
				lines.append(line)
				going[key] = line
			line[1] += run[1]
	for side: Array in sides:
		if side[2] - side[1] >= UPRIGHT:
			lines.append([side[1], side[2] - side[1], side[0] - int(side[3] == EAST), side[3]])
	var up := from.get_region(rim)
	up.rotate_90(CLOCKWISE)
	for deep in range(COPING - 1, -1, -1):
		for line: Array in lines:
			var side: int = line[3]
			var past := deep if line[1] > 2 else deep / 2
			var at: int = line[0] - past
			var end: int = line[0] + line[1] + past
			var row := side * COPING + deep
			while at < end:
				var part := mini(end - at, BAND - _along(at))
				match side:
					SOUTH:
						rock.blend_rect(from, Rect2i(rim.position + Vector2i(_along(at), row), Vector2i(part, 1)), Vector2i(at, line[2] - deep))
					NORTH:
						rock.blend_rect(from, Rect2i(rim.position + Vector2i(_along(at), row), Vector2i(part, 1)), Vector2i(at, line[2] + deep))
					EAST:
						rock.blend_rect(up, Rect2i(rim.size.y - 1 - row, _along(at), 1, part), Vector2i(line[2] - deep, at))
					WEST:
						rock.blend_rect(up, Rect2i(rim.size.y - 1 - row, _along(at), 1, part), Vector2i(line[2] + deep, at))
				at += part


## Whether a run of a wall's columns has open ground beside it, to its right or
## to its left.
static func _free(shape: DungeonShape, run: Array, right: bool) -> bool:
	return shape.kind(Vector2i(run[0] + run[1] if right else run[0] - 1, run[3] - SLOPE)) == DungeonShape.GROUND


## Where a built wall ends beside open ground: its last stones, long and short,
## the dark line down its corner, and its shade on the floor there. Without the
## two, stones as pale as the floor's own ended in a ruled cut.
static func _ends(work: Dictionary) -> void:
	var cuts: Dictionary = work["sheet"]
	var from: Image = cuts["image"]
	var rock: Image = work["rock"]
	for run: Array in work["runs"]:
		var high: int = run[3] - run[2]
		for right: bool in [false, true]:
			if not _free(work["shape"], run, right):
				continue
			var past: int = run[0] + run[1] if right else run[0]
			var cut: Rect2i = cuts["end_right" if right else "end_left"]
			rock.blend_rect(from, Rect2i(cut.position + Vector2i(0, cut.size.y - high), Vector2i(cut.size.x, high)), Vector2i(past - cut.size.x if right else past, run[2]))
			rock.fill_rect(Rect2i(past - int(right), run[2], 1, high), cuts["ink"])
			var shade := SHADE.x if right else SHADE.x - 1
			_shade(from, cuts["floor_low"], work["ground"], Rect2i(past if right else past - shade, run[2], shade, high))


## What has gathered at the foot of a wall's run, and less and less of it over
## the last TAPER columns to an end of the wall.
static func _foot(from: Image, foot: Rect2i, rock: Image, run: Array, left: bool, right: bool) -> void:
	var deep := mini(foot.size.y, FOOT_UP + run[4] - run[3])
	var wide: int = run[1]
	var from_x := mini(TAPER, wide) if left else 0
	var to_x := maxi(wide - TAPER, from_x) if right else wide
	var along := _along(run[0])
	rock.blend_rect(from, Rect2i(foot.position + Vector2i(along + from_x, 0), Vector2i(to_x - from_x, deep)), Vector2i(run[0] + from_x, run[3] - FOOT_UP))
	for x in range(0, from_x) + range(to_x, wide):
		var in_from_end := mini(x if left else TAPER, wide - 1 - x if right else TAPER)
		var top := FOOT_UP * (TAPER - in_from_end) / (TAPER + 1)
		var low := mini(FOOT_UP + in_from_end, deep)
		rock.blend_rect(from, Rect2i(foot.position + Vector2i(along + x, top), Vector2i(1, low - top)), Vector2i(run[0] + x, run[3] - FOOT_UP + top))
