class_name Woods
## areas: travel field
## The woods as they stand (PIX-309). Tom's audit found the Deepwood an
## orchard - a single tree in each forest cell, evenly spaced, all of a size
## - and every ridge a straight planter, its rim lined with identical pines.
## A forest grows in clumps now: a slow noise over its cells (`thickness`)
## thins it to glades and thickens it to thickets, where two trees share a
## cell, their crowns overlapping those around them; trees are of mixed
## sizes and kinds by region (the Medieval Age's round, pine, autumn and
## snowy trees; with Shade's free pack alone his pines and round trees);
## undergrowth (bushes, saplings, stumps) grows between them; and the
## ground under the canopy lies darker (`shade_rows`, drawn by
## shaders/canopy_shade.gdshader). On the ridges a pine or a rock steps out
## onto the cliff's rim. In the Deepwood the sun comes down through the
## canopy's edge in shafts by day (`shafts`). Nothing here blocks: forests
## stay walk-through, and a ridge's rock blocked already. Pure: MapView
## draws what these pick.

## Shade's Medieval Age (paid): where its foliage lies, a cell of the atlas
## each (column, row), and each tree's size in cells.
const SHEET := PunyTown.SHEET
const PUNY := PunyTerrain.SHEET
## Trees by look, two cells tall (their foot on the lower one), one cell, or
## two cells square.
const TALL := {
	"round": [Vector2i(16, 1), Vector2i(18, 7), Vector2i(20, 7), Vector2i(23, 7)],
	"pine": [Vector2i(20, 1), Vector2i(22, 1), Vector2i(20, 4)],
	"autumn": [Vector2i(18, 1), Vector2i(16, 7), Vector2i(22, 4), Vector2i(22, 7)],
	"snowy": [Vector2i(16, 10), Vector2i(18, 10), Vector2i(20, 10)],
}
const SMALL := {
	"round": [Vector2i(16, 0), Vector2i(18, 6), Vector2i(20, 6), Vector2i(23, 6)],
	"pine": [Vector2i(20, 0), Vector2i(22, 0), Vector2i(20, 3)],
	"autumn": [Vector2i(18, 0), Vector2i(16, 6), Vector2i(22, 3), Vector2i(22, 6)],
	"snowy": [Vector2i(16, 9), Vector2i(18, 9), Vector2i(20, 9)],
}
const BIG := [Vector2i(16, 13), Vector2i(18, 13)]
## What grows under them: bushes, saplings and tall grass, stumps.
const UNDERGROWTH := [
	Vector2i(20, 12), Vector2i(21, 12), Vector2i(23, 12), Vector2i(22, 12),
	Vector2i(19, 3), Vector2i(19, 5), Vector2i(17, 2), Vector2i(21, 2), Vector2i(17, 0),
]
## Shade drew no big tree under snow and no bush in it (PIX-398: green
## bushes and big round trees stood bare among the Frostgate's snowy
## pines): the snowy woods grow a snowy tree for a big one, and small snowy
## pines and stumps for undergrowth.
const SNOWY := "snowy"
const SNOWY_UNDERGROWTH := [Vector2i(16, 9), Vector2i(18, 9), Vector2i(20, 9), Vector2i(17, 9), Vector2i(19, 9)]
## And with the free pack alone, Shade's Puny World: a log, a twig, a stump.
const UNDERGROWTH_FREE := [703, 838, 730]
## Each region's woods: its trees' looks, weighted by repeats, and the share
## (%) that turn autumn. A region not here (the Ash, the mines, the mire, the
## mountain road) keeps Shade's free trees as Scatter picks them on its
## rims' lips; over its crowns the woods are the green (over_crowns).
const LOOKS := {
	"deep": [["pine", "pine", "round", "round", "round"], 8],
	"green": [["round", "round", "pine"], 6],
	"snowy": [["snowy"], 0],
	"pines": [["pine", "pine", "pine", "pine", "round"], 0],
}
## The woods over the crowns where a region tones its pines (over_crowns:
## the mountain road's ash): a pine wood, his three pines tall and small
## with a round tree in five, no big round one, and its foot broken by a
## tall one as the snowy woods' is (PIX-691: the green's round trees toned
## ash read as a beige mass where his pines had stood).
const PINES := "pines"
const REGION_LOOKS := {"deepwood": "deep", "forest": "green", "castle": "green", "coast": "green", "frost": "snowy", "": "green"}
## The open ground a ridge's rim faces that keeps Shade's free trees on it:
## the Ash's and the mire's (theirs are their own looks).
const BARE_FACING := ["ash", "marsh", "stone"]

## How the forest clumps: its noise's two scales (cells) and their weights;
## below GLADE the wood thins to a glade, above THICKET two trees share a
## cell and one in BIG_ONES of those is a big one.
const CLUMP_CELLS := Vector2(4.5, 1.8)
const CLUMP_WEIGHTS := Vector2(0.7, 0.3)
const GLADE := 0.36
const THICKET := 0.6
const BIG_ONES := 6
## In a glade, the share (%) of cells that keep a small tree, and that grow
## undergrowth; under the trees, the share that grow undergrowth too.
const GLADE_TREES := 30
const GLADE_UNDERGROWTH := 40
const UNDER_TREES := 28
## How far a tree's foot strays from its cell's middle, in pixels, and where
## the second tree of a thicket stands from the first.
const STRAY := Vector2i(5, 3)
const PARTNER := Vector2i(7, -5)
## The foot of a tree in its cell, from the cell's top-left, before it strays.
const FOOT := Vector2(8, 13)

## The ground under the canopy (shaders/canopy_shade.gdshader): how much of
## the forest each cell holds, a cell a texel, as the forest's tiles say.
const FOREST := "forest"
## What `pieces` takes for the woods over the ridge between two maps
## (MapView._decor_ridge): a thicket on every cell, two trees sharing it. One
## tree a cell left the crowns' one pine under them showing between, in rows
## at the Reach's east rim and in a straight column where a column's trees
## all strayed west and the next one's east (PIX-660).
const RIDGE := "ridge"

## Where a wood the crowns cover ends at a cell (`pieces`' `edges`): its last
## row, its last column west, its last column east.
const SOUTH := 1
const WEST := 2
const EAST := 4
## How far below its trees two small ones stand on the last row of a wood
## the crowns cover, over the crowns' last pines (Shade's edge tile holds
## two a cell, to 5 px into the row below): their row showed ruled under the
## trunks at every rim's foot (PIX-663; one small tree a cell left every
## other pine showing).
const EDGE_DROP := 9
## How far toward its side a small tree stands on a wood's last column west
## or east, over the crowns' half cell of pines there (PIX-663's review: a
## column of them the wood's height at the Frostgate's south rim and the
## Reach's avalanche).
const SIDE_PUSH := 5
## What stands low and wide over the crowns where no tree taller than its
## cell may (by a dead tree: `pieces`' `short`) or none stands (a gate's
## flanks: `cover`): the Medieval Age's plain round bushes (his berried
## ones speckled a gate's flanks); in the snow, where Shade drew no bush
## (PIX-398), his small snowy pines.
const COVER := [Vector2i(21, 12), Vector2i(23, 12)]
## Where a piece of the woods whose foot stands a cell off the white is a
## green pine (whiten): beside it, and up to its crown's top.
const BY_THE_SNOW: Array[Vector2i] = [Vector2i(-1, -2), Vector2i(0, -2), Vector2i(1, -2), Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i.LEFT, Vector2i.RIGHT]
## The undergrowth's stumps, which stand by the white as they are (whiten).
const STUMPS := [Vector2i(17, 0), Vector2i(17, 2), Vector2i(21, 2)]

## Sun shafts (Lights.daylight, Lights.shaft) through the canopy's edge into
## the Deepwood's glades: at most this many, this far apart (cells), this
## strong and this long.
const SHAFT_REGION := "deepwood"
const SHAFTS := 8
const SHAFT_APART := 10
const SHAFT_ENERGY := 0.38
const SHAFT_REACH := 60.0


## How thick the wood stands at `cell`, 0..1: a slow noise over the cells.
static func thickness(cell: Vector2i) -> float:
	return CLUMP_WEIGHTS.x * _noise(Vector2(cell) / CLUMP_CELLS.x, 309) + CLUMP_WEIGHTS.y * _noise(Vector2(cell) / CLUMP_CELLS.y, 311)


## The Puny World tree (or, in a glade, the undergrowth) a forest cell grows,
## -1 for none: Scatter.choice's pick for a forest.
static func forest_choice(cell: Vector2i, trees: Array) -> int:
	var h := _hash(cell, 1)
	if thickness(cell) < GLADE:
		if h % 100 < GLADE_TREES:
			return trees[(h >> 7) % trees.size()]
		if (h >> 3) % 100 < GLADE_UNDERGROWTH:
			return UNDERGROWTH_FREE[(h >> 9) % UNDERGROWTH_FREE.size()]
		return -1
	return trees[(h >> 7) % trees.size()]


## The tree a cell of the woods over the ridge between two maps grows
## (MapView._decor_ridge): the forest's pick, never a glade's none or its
## undergrowth, which left the crowns' one pine bare under it in rows
## (PIX-659's review: a ruled column of it six cells tall east of the Ash).
static func ridge_choice(cell: Vector2i) -> int:
	var trees: Array = Scatter.SCATTER[FOREST][1]
	return trees[(_hash(cell, 1) >> 7) % trees.size()]


## The look of the woods at `cell` of `map` ("deep", "green", "snowy"), or ""
## where Shade's free trees stand as Scatter picks them: by the cell's region,
## the pines a few cells off a snowfield snowy (PunyTerrain.snows_on), and on
## a ridge by the open ground its rim faces (the Ash's and the mire's keep
## their own).
static func look_at(map: MapData, cell: Vector2i) -> String:
	return _look(map.id, cell, map.regions.get(cell, ""), map.grid)


## The same at `cell` of map `map_id` as its file has it (MapData
## .tile_by_id): a map's pad standing the woods over the map beside it
## (MapView._decor_ridge, PIX-659's review).
static func look_by_id(map_id: String, cell: Vector2i) -> String:
	var grid := {}
	for step: Vector2i in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var tile := MapData.tile_by_id(map_id, cell + step)
		if tile != "":
			grid[cell + step] = tile
	return _look(map_id, cell, MapData.region_by_id(map_id, cell), grid)


## The look of the woods two a cell over the crowns (RIDGE: a rim's, the
## ridge's, their cover and front trees) where the woods' look is `look`:
## where that is Shade's free trees (""), the ridge's own green, or where a
## region tones them (`toned`: the mountain road's ash) a pine wood (PINES).
## Two of his a cell (8 of his 11 one small pine) stood a block of one pine
## in rows on the Reach's green rock in the Ash and on every rim of the
## mountain road (PIX-686); his free trees still step out singly onto a
## rim's lip.
static func over_crowns(look: String, toned := false) -> String:
	return look if look != "" else (PINES if toned else REGION_LOOKS[""])


static func _look(map_id: String, cell: Vector2i, region: String, grid: Dictionary) -> String:
	if PunyTerrain.snows_on(map_id, cell):
		return "snowy"
	if not REGION_LOOKS.has(region):
		return ""
	if grid.get(cell, "") == "mountain":
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if grid.get(cell + step, "mountain") in BARE_FACING:
				return ""
	return REGION_LOOKS[region]


## Each of the woods' `pieces` (on plane cell `plane`) whose foot lies on
## ground under a snowfield's snow (_under_snow, a map's or the ridge's) as
## Shade's snowy tree of its height, or his snowy undergrowth, whatever its
## cell's look; its picture's middle over the white or a cell off it, a round
## or autumn tree, a bush or a sapling as a green pine of its height
## (PIX-680: under the snow's edge a big round tree by the pass, leafy bushes
## and an autumn tree at the Frostgate's foot; its second review: whitened
## for its middle alone, an autumn tree on green lawn under the Frostgate's
## south-east stood a lone snowy pine). Piece by piece, as each foot strays:
## its review found that whitening a whole cell wherever its trees could
## reach the snow, half a cell either side, took the deepest of three and
## ruled the ragged edge PIX-598 and PIX-663 tuned, and that whitening a
## leafy one between two snowy ones flattened it too. The pines leave the
## edge where it is.
static func whiten(pieces: Array[Dictionary], plane: Vector2i) -> void:
	if not PunyTerrain.SNOWFIELDS.any(func(field: String) -> bool: return ReachPlane.rect_of(field).grow(PunyTerrain.SNOW_MARGIN + 2).has_point(plane)):
		return
	for i in pieces.size():
		var piece := pieces[i]
		var rect: Rect2 = piece["rect"]
		var was := Vector2i(rect.position / 16)
		if piece["sheet"] != SHEET or was in TALL[SNOWY] or was in SNOWY_UNDERGROWTH:
			continue
		var foot: Vector2 = piece["foot"]
		var stands := plane + Vector2i(((foot - Vector2(0, 1)) / 16).floor())
		var h := _hash(plane, 30 + i)
		if _under_snow(stands):
			_turn(piece, SNOWY, h)
		elif was not in TALL["pine"] and was not in SMALL["pine"] and was not in STUMPS \
				and (_under_snow(plane + Vector2i(((foot - Vector2(0, rect.size.y / 2.0)) / 16).floor()))
					or BY_THE_SNOW.any(func(step: Vector2i) -> bool: return _under_snow(stands + step))):
			_turn(piece, "pine", h)


## `piece` (whiten) as Shade's tree of its height in `kind`; undergrowth
## under snow his snowy undergrowth.
static func _turn(piece: Dictionary, kind: String, h: int) -> void:
	if (piece["rect"] as Rect2).size.y > 16:
		piece["rect"] = Rect2(TALL[kind][h % TALL[kind].size()] * 16, Vector2(16, 32))
		return
	var growth: Array = SNOWY_UNDERGROWTH if kind == SNOWY and not piece.get("tall", false) else SMALL[kind]
	piece["rect"] = Rect2(growth[h % growth.size()] * 16, Vector2(16, 16))


## Whether the ground on plane cell `plane` lies white: a snowfield's own, or
## a map's or the ridge's off one (PunyTerrain.snows_at, as tone and
## KeptGround.ridge_image lay it, PIX-664).
static func _under_snow(plane: Vector2i) -> bool:
	var at := ReachPlane.at(plane)
	return (not at.is_empty() and at["map"] in PunyTerrain.SNOWFIELDS) or PunyTerrain.snows_at(plane)


## What stands on a forest or ridge cell `cell` (`tile`, or RIDGE) that grows
## `choice` (Scatter.choice), in the woods' `look` (look_at; "" for Shade's
## free tree as picked): [{"sheet", "rect" (on the sheet), "foot"
## (from the cell's top-left, in pixels), "own" (drawn in its own colours, not
## the region's tone), "tall" (a tree or a rock, not undergrowth)}], back to
## front. `short`: no tree taller than its cell, whose crown would hide the
## foot of a dead tree standing north of it (PIX-659's review); `lone`: one
## tree, not two (a thicket's second stands 5 px north, a short one's crown
## in the row above; PIX-661's review: a dead tree two rows north leaves a
## thicket of two short ones); on RIDGE, where no tree is taller than its
## cell, a bush in front (`cover`); `edges`: where the wood the crowns cover
## ends (SOUTH, WEST, EAST), small trees in front (`edge_trees`; where it's
## short one on its last row, square in the cell).
static func pieces(tile: String, cell: Vector2i, choice: int, look: String, short := false, lone := short, edges := 0) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if choice < 0:
		return out
	var h := _hash(cell, 2)
	var foot := FOOT + Vector2((h % (2 * STRAY.x + 1)) - STRAY.x, ((h >> 5) % (2 * STRAY.y + 1)) - STRAY.y)
	var medieval := look != ""
	if choice in UNDERGROWTH_FREE:
		out.append(_undergrowth(cell, foot, medieval, look))
		return out
	if choice == 702:
		# A rock stays a rock.
		out.append(_tall(_free(choice, foot)))
		return out
	var stand := thickness(cell) if tile == FOREST else (THICKET if tile == RIDGE else 0.5)
	var thick := stand >= THICKET and not lone
	if thick:
		# Two trees share the cell, the second behind the first.
		var partner := foot + Vector2(PARTNER.x if (h >> 9) % 2 == 0 else -PARTNER.x, PARTNER.y)
		out.append(_tree(cell, 3, partner, look, medieval, choice, false, short))
	var glade := stand < GLADE
	out.append(_tree(cell, 4, foot, look, medieval, choice, thick and not short and (h >> 11) % BIG_ONES == 0, glade or short))
	if tile == FOREST and not glade and (h >> 13) % 100 < UNDER_TREES:
		var front := foot + Vector2(-4 if (h >> 9) % 2 == 0 else 4, 3)
		out.append(_undergrowth(cell, front, medieval, look))
	if tile == RIDGE and out.all(func(piece: Dictionary) -> bool: return (piece["rect"] as Rect2).size.y <= 16):
		# By a dead tree, or where both came out small, a bush over the crowns
		# they leave (PIX-663's review: a small tree more left them in rows).
		out.append_array(cover(cell, look))
	if short and edges & SOUTH:
		# On a last row one small one as low as the edge's, square in the
		# cell: a cell wide it reaches no dead tree's foot beside, nor below,
		# its own a trunk.
		out.append(_tree(cell, 8, FOOT + Vector2(0, _drop(h)), look, medieval, choice, false, true))
		edges &= ~SOUTH
	out.append_array(edge_trees(cell, look, choice, edges))
	return out


## The small trees in front where a wood the crowns cover ends at `cell`
## (`pieces`' `edges`), one of whose trees is `choice` in `look`: two on its
## last row, EDGE_DROP lower, each a pixel or two astray; one on its last
## column west or east, toward its side, its foot on the cell's foot so it
## reaches no dead tree's foot in the row above (MapView._edges keeps it off
## a side one stands on).
static func edge_trees(cell: Vector2i, look: String, choice: int, edges: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var h := _hash(cell, 2)
	if edges & SOUTH:
		# Under snow Shade drew his small pines alike, all of a height: one
		# of the two grows tall, west or east, in two cells of three, never
		# more than two cells on end without (PIX-680: the Frostgate's rims
		# ended on a straight band of one tree). So in a pine wood (PINES).
		var tall: int = [-1, 1, 0][posmod(cell.x + (h >> 24) % 2, 3)] if look in [SNOWY, PINES] else 0
		for side: int in [-1, 1]:
			out.append(_tree(cell, 8 + side, FOOT + Vector2(side * 4 + (h >> (16 + side)) % 5 - 2, _drop(h)), look, look != "", choice, false, side != tall, side == tall))
	for side: int in [WEST, EAST]:
		if edges & side:
			out.append(_tree(cell, 10 + side, Vector2(FOOT.x + (SIDE_PUSH if side == EAST else -SIDE_PUSH) + (h >> (22 + side)) % 3 - 1, 16), look, look != "", choice, false, true))
	return out


static func _drop(h: int) -> int:
	return EDGE_DROP + (h >> 20) % 3 - 1


## What stands low and wide over the crowns at `cell` in `look` (COVER), [] in
## Shade's free look (his crowns' own pines): square in the cell, its foot on
## the cell's foot, so it reaches no dead tree's foot beside, above or below
## (`lift` pixels higher, to stand behind what stands on the cell, it reaches
## as far into the row above); never tall, so it casts nothing at night.
static func cover(cell: Vector2i, look: String, lift := 0) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if look == "":
		return out
	var growth: Array = SMALL[SNOWY] if look == SNOWY else COVER
	var at: Vector2i = growth[_hash(cell, 7) % growth.size()]
	out.append({"sheet": SHEET, "rect": Rect2(at * 16, Vector2(16, 16)), "foot": Vector2(8, 16 - lift), "own": true})
	return out


## A tree at `foot`: the Medieval Age's in `look` (a big one when `big`, a
## small one in a glade, a tall one when `tall`), or Shade's free one
## picked.
static func _tree(cell: Vector2i, salt: int, foot: Vector2, look: String, medieval: bool, choice: int, big: bool, small := false, tall := false) -> Dictionary:
	if not medieval:
		return _tall(_free(choice, foot) if salt == 4 else _free(_free_partner(cell, choice), foot))
	var h := _hash(cell, salt)
	var kinds: Array = LOOKS[look][0]
	var kind: String = kinds[h % kinds.size()]
	if (h >> 4) % 100 < int(LOOKS[look][1]):
		kind = "autumn"
	if big and look not in [SNOWY, PINES]:
		var at: Vector2i = BIG[(h >> 8) % BIG.size()]
		return {"sheet": SHEET, "rect": Rect2(at * 16, Vector2(32, 32)), "foot": foot, "own": true, "tall": true}
	var short := small or (not tall and (h >> 12) % 100 < 22)
	var from: Dictionary = SMALL if short else TALL
	var trees: Array = from[kind]
	var at: Vector2i = trees[(h >> 8) % trees.size()]
	return {"sheet": SHEET, "rect": Rect2(at * 16, Vector2(16, 16 if short else 32)), "foot": foot, "own": true, "tall": true}


## `piece` as a tree or a rock: tall enough to block a lantern's light
## (PIX-490, NightShadows), as the undergrowth isn't.
static func _tall(piece: Dictionary) -> Dictionary:
	piece["tall"] = true
	return piece


## A second free tree for a thicket: another of Scatter's forest picks.
static func _free_partner(cell: Vector2i, choice: int) -> int:
	var trees: Array = Scatter.SCATTER["forest"][1]
	var other: int = trees[_hash(cell, 5) % trees.size()]
	return other if other != choice else trees[(trees.find(choice) + 1) % trees.size()]


static func _free(tile_id: int, foot: Vector2) -> Dictionary:
	return {"sheet": PUNY, "rect": PunyTerrain.region(tile_id), "foot": foot + Vector2(0, 2), "own": false}


static func _undergrowth(cell: Vector2i, foot: Vector2, medieval: bool, look: String) -> Dictionary:
	var h := _hash(cell, 6)
	if not medieval:
		return _free(UNDERGROWTH_FREE[h % UNDERGROWTH_FREE.size()], foot)
	var growth: Array = SNOWY_UNDERGROWTH if look == SNOWY else UNDERGROWTH
	var at: Vector2i = growth[h % growth.size()]
	return {"sheet": SHEET, "rect": Rect2(at * 16, Vector2(16, 16)), "foot": foot + Vector2(0, 2), "own": true}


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
