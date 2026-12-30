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
## A cell of wood is under a canopy with this many more of the eight round it.
const WOOD := 3
const ROUND: Array[Vector2i] = [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]
## The looks of a wood: what stands great in it, what small, what grows low
## along its far edge and in its glades, and the families before its trunks
## (a stretch of the edge is one of them: ferns here, bushes there), with
## once in a while something `fallen`. A `slim` one's trees are narrower, set
## out closer.
const LOOKS := {
	"green": {
		"great": ["oak_1", "oak_2", "oak_3", "oak_4"],
		"small": ["oak_small_1", "oak_small_2", "oak_small_3"],
		"low": ["bush_1", "bush_2", "bush_3", "sapling_1"],
		"front": [["fern_1", "fern_2"], ["bush_1", "bush_2"], ["fern_1", "fern_2", "mushroom_1", "fern_2"], ["grass_tall_1", "grass_tall_2", "grass_tall_3"], ["bush_berry", "bush_2"]],
		"fallen": ["stump_1", "log_2"],
	},
	"pines": {
		"slim": true,
		"great": ["pine_1", "pine_2", "pine_3", "pine_4"],
		"small": ["pine_small_1", "pine_small_2"],
		"low": ["bush_2", "pine_small_2", "fern_1"],
		"front": [["fern_1", "fern_2"], ["bush_2"], ["fern_2", "mushroom_2", "fern_1", "mushroom_3"], ["pine_small_2", "fern_1"]],
		"fallen": ["stump_2", "log_1", "rock_2"],
	},
	"snowy": {
		"slim": true,
		"great": ["snow_1", "snow_2", "snow_3", "snow_4"],
		"small": ["snow_small_1", "snow_small_2"],
		"low": ["bush_snow", "snow_small_2", "bush_snow_2"],
		"front": [["bush_snow_2", "bush_snow"], ["snow_small_2", "bush_snow_2"], ["bush_snow_2"]],
		"fallen": ["stump_1_snow", "rock_snow_1", "log_2_snow", "stump_2_snow", "rock_snow_2"],
	},
	"mire": {
		"great": ["mire_1", "mire_2"],
		"small": ["dead_small_1", "dead_small_2"],
		"low": ["grass_tall_1", "grass_tall_3"],
		"front": [["grass_tall_1", "grass_tall_2", "grass_tall_3"]],
		"fallen": ["log_1"],
	},
	"burnt": {
		"slim": true,
		"great": ["dead_1", "dead_2", "dead_3", "dead_1", "dead_2", "dead_3", "dead_4"],
		"small": ["dead_small_1", "dead_small_2"],
		"low": ["bush_burnt", "dead_small_2"],
		"front": [["bush_burnt"]],
		"fallen": ["rock_burnt_1", "rock_burnt_2"],
	},
}
## Each region's woods: the kinds its groves are of, by turns, and the share
## of its oaks that turned, a grove at a time. A region not here is green.
const REGIONS := {
	"deepwood": {"groves": ["green", "green", "pines"], "autumn": 0.3},
	"frost": {"groves": ["snowy"], "autumn": 0.0},
	"ash": {"groves": ["burnt"], "autumn": 0.0},
	"marsh": {"groves": ["mire"], "autumn": 0.0},
	"": {"groves": ["green"], "autumn": 0.26},
}
## A ridge's: pines, an oak wood here and there but not up the mountain;
## snowy where the snow lies, burnt where the rock is.
const RIDGE := {"groves": ["pines", "pines", "pines", "green"], "autumn": 0.2}
const HIGH := {"groves": ["pines"], "autumn": 0.0}
const HIGH_REGION := "road"
## No oak stands on a ridge with the snow this near: its pines go up to it.
const BELOW_SNOW := [Vector2i(0, -8), Vector2i(8, 0), Vector2i(-8, 0)]
const SNOWY := {"groves": ["snowy"], "autumn": 0.0}
const BURNT := {"groves": ["burnt"], "autumn": 0.0}
## The mountain road's first rows above the Ashenreach: the fire climbed it
## in tongues, FIRE_ROWS at the least and the most, each some FIRE_WIDE cells
## across (`burnt_over`), and left the rest its pines. The trees there are
## burnt (WoodsLayer.kinds_at) and the floor they stand on is char and ash
## (`fire_image`, region_tint.gdshaderinc's canopy).
const SINGED := {"groves": ["burnt"], "autumn": 0.0, "singed": true}
const SINGED_MAP := "mountain_road"
const FIRE_ROWS := Vector2i(4, 14)
const FIRE_WIDE := 3.2
## What a grove of oaks turns to in autumn (the half-bare one seldom), and
## what stands in it by the water.
const AUTUMN := ["autumn_1", "autumn_2", "autumn_3", "autumn_1", "autumn_2", "autumn_3", "autumn_4"]
const BIRCHES := ["birch_1", "birch_2"]
## The country's old giants, the Deepwood's set out this far apart where the
## wood runs on round them; the inn's own, its swing and who lives in it, is the
## village's alone (Yards, "oak_old").
const GIANT := "oak_great"
const GIANTS := Vector2i(12, 8)

## The dark between the trunks where the crowns close, over the ridges' rock
## and past the maps (Seam): [green, under the snow].
const DEPTHS := {false: Color("1f3a2c"), true: Color("5f6ea3")}

## How the trees are set out: a great one every GREAT cells across and rows
## down (SLIM the narrow ones), a small one every SMALL, each row half a step
## off the last.
const GREAT := Vector2i(3, 2)
const SLIM := Vector2i(2, 2)
const SMALL := Vector2i(2, 2)
## A great tree wants this many rows behind it its crown may rise over: the
## wood's, and past them one of water or rock, where nobody walks.
const BEHIND := 3
## How many rows from its near edge a wood's rows are told.
const NEAR := 4
## What of a tree shuts out a lamp's light: its trunk, over its foot.
const TRUNK := Vector2(8, 4)
## How far a tree's foot strays from its cell's middle, in pixels, and where
## that is from the cell's top-left.
const STRAY := Vector2i(5, 3)
const FOOT := Vector2(8, 12)
## The share (%) of its small trees that stand, something low in the others'
## place; of a wood's last cells before the open that grow something low
## between them, of its first ones behind them, and of a glade's (where a
## tree would have stood); of what grows before it, one in FALLEN is a log or
## a stump. A family runs on for about FAMILIES cells.
const SMALL_ONES := 84
const FRONT := 45
const BACK := 70
const GLADE_GROWS := 50
const FALLEN := 9
const FAMILIES := Vector2i(5, 3)

## How the forest thins: its noise's two scales (cells) and their weights;
## below GLADE it opens to a glade. A grove is about GROVE cells across.
const CLUMP_CELLS := Vector2(4.5, 1.8)
const CLUMP_WEIGHTS := Vector2(0.7, 0.3)
const GLADE := 0.27
const GROVE := 6.5

## Sun shafts (Lights.daylight, Lights.shaft) through the canopy's edge into
## the Deepwood's glades: at most this many, this far apart (cells), this
## strong and this long.
const SHAFT_REGION := "deepwood"
const SHAFTS := 8
const SHAFT_APART := 10
const SHAFT_ENERGY := 0.38
const SHAFT_REACH := 60.0

static var _materials := {}


## What every piece of the family is drawn with: the wind, the hero seen
## through it, the night's rim (shaders/tree.gdshader). `kind`: "still" for
## what the wind leaves alone, "strewn" for many pieces drawn by one node (a
## tile layer, a bed of flowers), each on its own beat, "wade" for what is
## sown, which hides whoever stands in it to the waist.
static func material(kind := "") -> ShaderMaterial:
	if not _materials.has(kind):
		var out := ShaderMaterial.new()
		out.shader = preload("res://shaders/tree.gdshader")
		if kind != "":
			out.set_shader_parameter(kind, true)
		_materials[kind] = out
	return _materials[kind]


## The woods of `region`'s forests.
static func of_region(region: String) -> Dictionary:
	return REGIONS.get(region, REGIONS[""])


## What stands where `piece` would, under the snow, or burnt (its rocks
## alone stand on burnt rock).
static func under_snow(piece: String) -> String:
	if not WorldArt.about(FAMILY, piece + "_snow").is_empty():
		return piece + "_snow"
	if piece in Scatter.BOULDERS:
		return "rock_snow_1" if piece in ["rock_1", "rock_3"] else "rock_snow_2"
	return "snow_small_2" if piece.begins_with("pine") else "bush_snow_2"


static func burnt(piece: String) -> String:
	return "rock_burnt_1" if piece in ["rock_1", "rock_3"] else "rock_burnt_2"


## `piece` standing with its foot at its origin, in the wind if it bends.
static func sprite(piece: String) -> Sprite2D:
	var out := WorldArt.sprite(FAMILY, piece)
	var about := WorldArt.about(FAMILY, piece)
	out.material = material("wade" if about.has("wade") else ("" if about.has("sway") else "still"))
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
## `over(step)`: whether a crown may rise over that cell past it (water, rock);
## `in_sight(step)`: whether something there may not be hidden; `wet`:
## whether water lies near.
static func grows(at: Vector2i, woods: Dictionary, runs_on: Callable, over: Callable, in_sight := Callable(), wet := Callable()) -> String:
	var before := _run(runs_on, Vector2i.DOWN, NEAR)
	var behind := _run(runs_on, Vector2i.UP, BEHIND)
	var left: bool = runs_on.call(Vector2i.LEFT)
	var right: bool = runs_on.call(Vector2i.RIGHT)
	# Its rows are told from the near edge, deeper in from the plane: a wood
	# four rows deep has its great trees a row behind its small ones.
	var row := before + 1 if before < NEAR else at.y
	var h := _hash(at, 2)
	var pick := ""
	if before >= 1 and (behind >= BEHIND or (behind == BEHIND - 1 and over.call(Vector2i.UP * BEHIND))) \
			and (left or over.call(Vector2i.LEFT)) and (right or over.call(Vector2i.RIGHT)):
		var look := _look(at, woods)
		if not _set_out(Vector2i(at.x, row), SLIM if LOOKS[look].has("slim") else GREAT):
			return ""
		if thickness(at) < GLADE:
			return "" if h % 100 >= GLADE_GROWS else (_of(LOOKS[look]["low"], h >> 7) if h % 3 == 0 else _front(at, look, h))
		pick = _great(at, h, look, woods, runs_on, wet)
		if in_sight.is_valid() and hides(pick, in_sight):
			pick = _of(LOOKS[look]["small"], h >> 6)
	elif before >= BEHIND:
		# Its far edge and its sides: bushes, then small trees before the great
		# ones' crowns.
		if behind == 0:
			if posmod(at.x, 2) == 1 and h % 100 < BACK:
				pick = _of(LOOKS[_look(at, woods)]["low"], h >> 7)
		elif (behind == 2 and left and right and posmod(at.x, SMALL.x) == 0) or ((not left or not right) and posmod(row + at.x, SMALL.y) == 0):
			pick = _of(LOOKS[_look(at, woods)]["small"], h >> 6)
	elif before % SMALL.y == 0:
		var alone: bool = behind == 0 and before == 0
		var stands: bool = posmod(at.x + before / SMALL.y, SMALL.x) == 0
		if (stands and h % 100 < SMALL_ONES) or (alone and not left and not right):
			pick = _of(LOOKS[_look(at, woods)]["small" if behind >= 1 or alone else "low"], h >> 6)
		elif before == 0 and (stands or h % 100 < FRONT):
			pick = _front(at, _look(at, woods), h)
	elif behind == 0 and posmod(at.x + before / SMALL.y, SMALL.x) == 1 and h % 100 < BACK:
		pick = _of(LOOKS[_look(at, woods)]["low"], h >> 7)
	if pick != "" and in_sight.is_valid() and hides(pick, in_sight):
		pick = _front(at, _look(at, woods), h)
		if hides(pick, in_sight):
			return ""
	return pick


## Whether the fire climbed as far as `cell` of the mountain road, `size` cells.
static func burnt_over(cell: Vector2i, size: Vector2i) -> bool:
	var x := clampi(cell.x, 0, size.x - 1)
	return size.y - cell.y < lerpf(FIRE_ROWS.x, FIRE_ROWS.y, _noise(Vector2(x / FIRE_WIDE, 0.5), 319))


## The wood's floor on the mountain road, `size` cells, a cell a texel: the
## ash's tone where the fire went, nothing where it stayed green.
static func fire_image(size: Vector2i) -> Image:
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in size.y:
		for x in size.x:
			if burnt_over(Vector2i(x, y), size):
				image.set_pixel(x, y, Color(PunyTerrain.TINTS["ash"], PunyTerrain.KIND_TONE))
	return image


## Where in its cell (from its top-left) what grows at `at` stands.
static func foot(at: Vector2i) -> Vector2:
	var h := _hash(at, 4)
	return FOOT + Vector2(h % (2 * STRAY.x + 1) - STRAY.x, (h >> 5) % (2 * STRAY.y + 1) - STRAY.y)


static func _great(at: Vector2i, h: int, look: String, woods: Dictionary, runs_on: Callable, wet: Callable) -> String:
	if look == "green":
		if woods == REGIONS["deepwood"] and _set_out(at, GIANTS) and _run(runs_on, Vector2i.UP, 5) == 5 and _run(runs_on, Vector2i.LEFT, 2) == 2 and _run(runs_on, Vector2i.RIGHT, 2) == 2:
			return GIANT
		if _noise(Vector2(at) / GROVE, 318) < float(woods["autumn"]):
			return _of(AUTUMN, h >> 6)
		if wet.is_valid() and wet.call():
			return _of(BIRCHES, h >> 6)
	return _of(LOOKS[look]["great"], h >> 6)


## What grows low before a wood's trunks at `at`: its stretch's family, or
## something fallen.
static func _front(at: Vector2i, look: String, h: int) -> String:
	if (h >> 9) % FALLEN == 0:
		return _of(LOOKS[look]["fallen"], h >> 13)
	var stretch := Vector2i(floori(at.x / float(FAMILIES.x)), floori(at.y / float(FAMILIES.y)))
	return _of(_of(LOOKS[look]["front"], _hash(stretch, 5)), h >> 7)


static func _look(at: Vector2i, woods: Dictionary) -> String:
	var groves: Array = woods["groves"]
	if groves.size() == 1:
		return groves[0]
	return groves[mini(int(clampf(_noise(Vector2(at) / GROVE, 317) * 1.6 - 0.3, 0.0, 0.999) * groves.size()), groves.size() - 1)]


static func _of(pieces: Array, pick: int) -> Variant:
	return pieces[pick % pieces.size()]


## Whether `piece` standing on a cell would hide something `in_sight`: what
## lies in the rows its picture rises over, as wide as it is.
static func hides(piece: String, in_sight: Callable) -> bool:
	var drawn := size(piece)
	var wide := ceili((drawn.x / 2.0 - TILE) / TILE + 0.25)
	for up in range(0, floori((drawn.y - FOOT.y + 2.0) / TILE) + 1):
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
## red under the forest, 0 elsewhere, and under a tree or two in the open,
## which only cast their own shadow (their shade lay on a lawn whose tree the
## village had felled). Filtered between cells and bent by a noise in the
## shader, it darkens the ground under the trees with a ragged edge.
static func shade_rows(image: Image, grid: Dictionary, from: int, to: int) -> int:
	var count := 0
	for y in range(from, mini(to, image.get_height())):
		for x in image.get_width():
			var cell := Vector2i(x, y)
			if grid.get(cell, "") == FOREST and ROUND.filter(func(off: Vector2i) -> bool: return grid.get(cell + off, "") == FOREST).size() >= WOOD:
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
