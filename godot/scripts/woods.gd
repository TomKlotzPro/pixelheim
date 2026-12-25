class_name Woods
## areas: travel field
## The woods as they stand, in the trees our own hand drew (WorldArt's
## "nature"): composed, not multiplied. An oak is four cells tall and three
## wide, so a wood is a few trees, each one seen: great ones where it is deep
## and wide enough to hold a crown, set out like the tiles of a roof, their
## crowns overlapping (GREAT); small ones where it is thin; saplings and
## bushes along its far edge, so no crown hides the way behind it; ferns, a
## stump, a log along its near one, before the trunks. A slow noise thins it
## to glades (`thickness`) and gathers its kinds in groves. A ridge's rock
## under the forest is a wood too. A crown stands over nothing that has to
## stay in sight (a chest, a camp, a villager). Nothing here blocks: forests
## stay walk-through. In the Deepwood the sun comes down through the canopy's
## edge in shafts by day (`shafts`), and the ground under it lies darker
## (`shade_rows`). Pure: MapView draws what these pick.

const TILE := MapView.TILE
const FAMILY := "nature"
const FOREST := "forest"
## The looks of a wood: what stands great in it, what small, what grows low
## (along its far edge and in its glades), and what lies before its trunks.
## A piece named twice comes twice as often.
const LOOKS := {
	"green": {
		"great": ["oak_1", "oak_2", "oak_3", "oak_4"],
		"small": ["oak_small_1", "oak_small_2", "oak_small_3"],
		"low": ["bush_1", "bush_2", "bush_3", "bush_berry", "sapling_1", "sapling_2"],
		"front": ["fern_1", "fern_1", "fern_2", "bush_2", "bush_3", "stump_1", "log_2", "grass_tall_1", "grass_tall_2", "mushroom_1"],
	},
	"pines": {
		"great": ["pine_1", "pine_2", "pine_3", "pine_4"],
		"small": ["pine_small_1", "pine_small_2"],
		"low": ["bush_2", "fern_1", "fern_2", "pine_small_2", "sapling_2"],
		"front": ["fern_1", "fern_2", "fern_2", "bush_2", "stump_2", "log_1", "rock_2", "mushroom_2", "mushroom_3"],
	},
	"snowy": {
		"great": ["snow_1", "snow_2", "snow_3", "snow_4"],
		"small": ["snow_small_1", "snow_small_2"],
		"low": ["bush_snow", "snow_small_2"],
		"front": ["bush_snow", "bush_snow", "snow_small_2", "rock_snow_1", "rock_snow_2"],
	},
	"mire": {
		"great": ["mire_1", "mire_2"],
		"small": ["dead_small_1", "dead_small_2"],
		"low": ["grass_tall_1", "grass_tall_3"],
		"front": ["grass_tall_1", "grass_tall_2", "grass_tall_3", "log_1", "fern_2"],
	},
	"burnt": {
		"great": ["dead_1", "dead_2", "dead_3", "dead_4"],
		"small": ["dead_small_1", "dead_small_2"],
		"low": ["bush_burnt"],
		"front": ["bush_burnt", "rock_burnt_1", "rock_burnt_2"],
	},
}
## Each region's woods: the kinds its groves are of, by turns, and the share
## of them that turns autumn, a grove at a time. A region not here is green.
const REGIONS := {
	"deepwood": {"groves": ["green", "green", "pines"], "autumn": 0.16},
	"frost": {"groves": ["snowy"], "autumn": 0.0},
	"ash": {"groves": ["burnt"], "autumn": 0.0},
	"marsh": {"groves": ["mire"], "autumn": 0.0},
	"": {"groves": ["green"], "autumn": 0.12},
}
## A ridge's: pines with a grove of oaks here and there, snowy where the snow
## lies, burnt where the rock is.
const RIDGE := {"groves": ["pines", "pines", "pines", "green"], "autumn": 0.05}
const SNOWY := {"groves": ["snowy"], "autumn": 0.0}
const BURNT := {"groves": ["burnt"], "autumn": 0.0}
## What a grove of oaks turns to in autumn, and what stands in it by the water.
const AUTUMN := ["autumn_1", "autumn_2", "autumn_3", "autumn_4"]
const BIRCHES := ["birch_1", "birch_2"]
## The Deepwood's old giants, one in GIANTS of its great trees where the wood
## runs on far enough round it.
const GIANT := "oak_old"
const GIANTS := 9

## The dark between the trunks where the crowns close, over the ridges' rock
## and past the maps (Seam): [green, under the snow].
const DEPTHS := {false: Color("1f3a2c"), true: Color("4b6a86")}

## How the trees are set out: a great one every GREAT cells across and rows
## down, a small one every SMALL, each row half a step off the last.
const GREAT := Vector2i(3, 2)
const SMALL := Vector2i(2, 2)
## A great tree wants this many rows of the wood behind it and cells of it
## each side: its crown rises over them, never over the ground past them.
const BEHIND := 3
## What of a tree shuts out a lamp's light: its trunk, over its foot.
const TRUNK := Vector2(8, 4)
## How far a tree's foot strays from its cell's middle, in pixels, and where
## that is from the cell's top-left.
const STRAY := Vector2i(5, 3)
const FOOT := Vector2(8, 12)
## The share (%) of a wood's last cells before the open that grow something
## low, and of a glade's (where a tree would have stood).
const FRONT := 42
const GLADE_GROWS := 55

## How the forest thins: its noise's two scales (cells) and their weights;
## below GLADE it opens to a glade. A grove is about GROVE cells across.
const CLUMP_CELLS := Vector2(4.5, 1.8)
const CLUMP_WEIGHTS := Vector2(0.7, 0.3)
const GLADE := 0.34
const GROVE := 6.5

## Sun shafts (Lights.daylight, Lights.shaft) through the canopy's edge into
## the Deepwood's glades: at most this many, this far apart (cells), this
## strong and this long.
const SHAFT_REGION := "deepwood"
const SHAFTS := 8
const SHAFT_APART := 10
const SHAFT_ENERGY := 0.38
const SHAFT_REACH := 60.0

static var _material: ShaderMaterial
static var _strewn: ShaderMaterial


## What every piece of the family is drawn with: the wind, the hero seen
## through it, the night's rim (shaders/tree.gdshader).
static func material() -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = preload("res://shaders/tree.gdshader")
	return _material


## The same for many pieces drawn by one node (a tile layer, a bed of
## flowers), each still on its own beat.
static func strewn() -> ShaderMaterial:
	if _strewn == null:
		_strewn = material().duplicate()
		_strewn.set_shader_parameter("strewn", true)
	return _strewn


## The woods of `region`'s forests, and of a ridge's rock, `snowy` or not.
static func of_region(region: String) -> Dictionary:
	return REGIONS.get(region, REGIONS[""])


static func of_rock(snowy: bool) -> Dictionary:
	return SNOWY if snowy else RIDGE


## What stands under the snow where `piece` would.
static func under_snow(piece: String) -> String:
	if piece == "boulder" or piece.begins_with("rock"):
		return "rock_snow_1" if hash(piece) % 2 == 0 else "rock_snow_2"
	return "snow_small_2" if piece.begins_with("pine") else "bush_snow"


## `piece` standing with its foot at its origin, in the wind.
static func sprite(piece: String) -> Sprite2D:
	var out := WorldArt.sprite(FAMILY, piece)
	out.material = material()
	return out


static func size(piece: String) -> Vector2:
	var at: Array = WorldArt.about(FAMILY, piece)["at"]
	return Vector2(at[2], at[3])


## Whether `piece` is a tree: taller than who walks behind it.
static func is_tree(piece: String) -> bool:
	return size(piece).y >= 30.0


## How thick the wood stands at `cell`, 0..1: a slow noise over the cells.
static func thickness(cell: Vector2i) -> float:
	return CLUMP_WEIGHTS.x * _noise(Vector2(cell) / CLUMP_CELLS.x, 309) + CLUMP_WEIGHTS.y * _noise(Vector2(cell) / CLUMP_CELLS.y, 311)


## What grows on a cell of a wood, `at` its place in the plane (every pick is
## its hash's, so two maps drawn together stand the same trees): "" for
## nothing, or one of the family. `woods`: its region's (REGIONS, RIDGE).
## `runs_on(step)`: whether the wood goes on that many cells from here;
## `in_sight(step)`: whether something there may not be hidden; `wet`:
## whether water lies near.
static func grows(at: Vector2i, woods: Dictionary, runs_on: Callable, in_sight := Callable(), wet := Callable()) -> String:
	var great := _set_out(at, GREAT)
	var front: bool = not runs_on.call(Vector2i.DOWN)
	if not great and not front and not _set_out(at, SMALL) and runs_on.call(Vector2i(0, 3)):
		return ""
	var h := _hash(at, 2)
	var behind := _run(runs_on, Vector2i.UP, BEHIND)
	var sides := mini(_run(runs_on, Vector2i.LEFT, 2), _run(runs_on, Vector2i.RIGHT, 2))
	var before := _run(runs_on, Vector2i.DOWN, 4)
	var look := _look(at, woods)
	var pick := ""
	if behind >= BEHIND and sides >= 1 and before >= 1:
		if not great:
			return ""
		if thickness(at) < GLADE:
			return _of(look, "low" if h % 3 == 0 else "front", h >> 4) if h % 100 < GLADE_GROWS else ""
		pick = _great(at, h, look, woods, runs_on, wet)
		if in_sight.is_valid() and _hides(pick, in_sight):
			pick = _of(look, "small", h >> 6)
	else:
		# Where it is thin its rows are told from its near edge, so a strip two
		# rows deep has its trees on the nearer one.
		var row := before if before < 4 else posmod(at.y, SMALL.y)
		var alone: bool = behind == 0 and before == 0
		if posmod(row, SMALL.y) == 0 and (posmod(at.x + row / 2, SMALL.x) == 0 or (alone and sides == 0)):
			pick = _of(look, "small" if behind >= 1 or alone else "low", h >> 6)
		elif front and h % 100 < FRONT:
			pick = _of(look, "front", h >> 7)
	if pick != "" and in_sight.is_valid() and _hides(pick, in_sight):
		pick = _of(look, "front", h >> 7)
		if _hides(pick, in_sight):
			return ""
	return pick


## Where in its cell (from its top-left) what grows at `at` stands.
static func foot(at: Vector2i) -> Vector2:
	var h := _hash(at, 4)
	return FOOT + Vector2(h % (2 * STRAY.x + 1) - STRAY.x, (h >> 5) % (2 * STRAY.y + 1) - STRAY.y)


static func _great(at: Vector2i, h: int, look: String, woods: Dictionary, runs_on: Callable, wet: Callable) -> String:
	if look == "green":
		if woods == REGIONS["deepwood"] and h % GIANTS == 0 and _run(runs_on, Vector2i.UP, 6) >= 6 and _run(runs_on, Vector2i.LEFT, 3) >= 3 and _run(runs_on, Vector2i.RIGHT, 3) >= 3:
			return GIANT
		if _noise(Vector2(at) / GROVE, 318) < float(woods["autumn"]) * 1.6:
			return AUTUMN[(h >> 6) % AUTUMN.size()]
		if wet.is_valid() and wet.call():
			return BIRCHES[(h >> 6) % BIRCHES.size()]
	return _of(look, "great", h >> 6)


static func _look(at: Vector2i, woods: Dictionary) -> String:
	var groves: Array = woods["groves"]
	return groves[mini(int(clampf(_noise(Vector2(at) / GROVE, 317) * 1.6 - 0.3, 0.0, 0.999) * groves.size()), groves.size() - 1)]


static func _of(look: String, part: String, pick: int) -> String:
	var pieces: Array = LOOKS[look][part]
	return pieces[pick % pieces.size()]


## Whether `piece` standing on a cell would hide something `in_sight`: what
## lies in the rows its picture rises over, as wide as it is.
static func _hides(piece: String, in_sight: Callable) -> bool:
	var drawn := size(piece)
	var wide := ceili((drawn.x / 2.0 - TILE) / TILE + 0.25)
	for up in range(0, floori((drawn.y - FOOT.y - 4.0) / TILE) + 1):
		for x in range(-wide, wide + 1):
			if (x != 0 or up != 0) and in_sight.call(Vector2i(x, -up)):
				return true
	return false


## How far the wood runs on that way, as far as `most`.
static func _run(runs_on: Callable, way: Vector2i, most: int) -> int:
	for i in most:
		if not runs_on.call(way * (i + 1)):
			return i
	return most


## Whether a tree stands on `at` where they are set out every `apart`, each
## row half a step off the last.
static func _set_out(at: Vector2i, apart: Vector2i) -> bool:
	if posmod(at.y, apart.y) != 0:
		return false
	return posmod(at.x + posmod(floori(at.y / float(apart.y)), 2) * ((apart.x + 1) / 2), apart.x) == 0


## Rows [from, to) of the canopy's mask into `image` (a cell a texel): 1 in
## red under the forest, 0 elsewhere. Filtered between cells and bent by a
## noise in the shader, it darkens the ground under the trees with a ragged,
## dithered edge.
static func shade_rows(image: Image, grid: Dictionary, from: int, to: int) -> int:
	var count := 0
	for y in range(from, mini(to, image.get_height())):
		for x in image.get_width():
			if grid.get(Vector2i(x, y), "") == FOREST:
				image.set_pixel(x, y, Color(1, 1, 1, 1))
				count += 1
	return count


## Where the sun comes down through the canopy's edge into the Deepwood's
## glades by day: open ground with the forest standing to its north-west
## (the light comes from the top left), spaced SHAFT_APART cells, at most
## SHAFTS of them.
static func shafts(map: MapData) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in map.size.y:
		for x in map.size.x:
			var cell := Vector2i(x, y)
			if map.regions.get(cell, "") != SHAFT_REGION or not WorldTiles.is_walkable(map.grid.get(cell, "")) or map.grid[cell] == FOREST:
				continue
			if map.grid.get(cell + Vector2i(-1, -1), "") != FOREST or map.grid.get(cell + Vector2i.UP, "") != FOREST:
				continue
			if out.any(func(other: Vector2i) -> bool: return maxi(absi(other.x - x), absi(other.y - y)) < SHAFT_APART):
				continue
			out.append(cell)
			if out.size() >= SHAFTS:
				return out
	return out


## Smooth value noise over the cells, 0..1, its lattice hashed with `salt`.
static func _noise(p: Vector2, salt: int) -> float:
	var i := Vector2i(floori(p.x), floori(p.y))
	var f := p - Vector2(i)
	f = f * f * (Vector2(3, 3) - 2.0 * f)
	var a := _unit(i, salt)
	var b := _unit(i + Vector2i(1, 0), salt)
	var c := _unit(i + Vector2i(0, 1), salt)
	var d := _unit(i + Vector2i(1, 1), salt)
	return lerpf(lerpf(a, b, f.x), lerpf(c, d, f.x), f.y)


static func _unit(at: Vector2i, salt: int) -> float:
	return float(absi(hash(Vector3i(at.x, at.y, salt))) % 1000) / 1000.0


static func _hash(cell: Vector2i, salt: int) -> int:
	return absi(hash(Vector3i(cell.x, cell.y, 3090 + salt)))
