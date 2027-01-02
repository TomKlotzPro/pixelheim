class_name Scatter
## areas: travel field
## What grows and lies scattered on open ground (PIX-130), in our own hand's
## pictures (WorldArt's "nature"), and which of it stands in the way
## (PIX-137). The woods compose themselves (Woods). Pure: MapView draws what
## these pick.

## Picked by cell hash: tile id -> [density %, [the kinds, each the pictures
## it comes in]]. The ridges' rims carry boulders and a small pine (RIM),
## fields the odd stone or stump, and crops stand in rows of ripe wheat (a
## field of mixed ages is patchwork).
const SCATTER := {
	"mountain": [0, [["rock_1", "rock_2", "rock_3", "rock_4", "boulder"], ["bush_2"], ["fern_1", "fern_2"], ["pine_small_2"], ["bush_1", "bush_3"]]],
	"grass": [3, [["rock_1", "rock_2", "rock_3"], ["fern_1", "log_1", "fern_2", "bush_3"], ["bush_2", "bush_1"], ["bush_1", "stump_1", "bush_2", "stump_2"]]],
	"ash": [6, [["rock_burnt_1", "rock_burnt_2"], ["bush_burnt"], ["dead_small_1"], ["dead_small_2"], ["fireweed_1", "fireweed_2", "fireweed_3"]]],
	"marsh": [10, [["grass_tall_2", "log_1", "grass_tall_1"], ["mire_1", "mire_2"], ["grass_tall_1", "grass_tall_2", "grass_tall_3"]]],
	"crops": [100, [["wheat_gold_1", "wheat_gold_2", "wheat_gold_3", "wheat_gold_4", "wheat_gold_5"]]],
}
## Which of a tile's kinds stand in the way (a stone, a bush, stumps, dead
## trees, a marsh tree), by their place in its list. The others (a fern, a
## log) are stepped over; forests and crops stay walk-through, as the web's
## are.
const SOLID := {"grass": [0, 2, 3], "ash": [0, 2, 3], "marsh": [1]}
const FIELDS := ["grass", "ash", "marsh"]
## The rock and the boulders, which the burnt rock keeps (PIX-308).
const BOULDERS := ["rock_1", "rock_2", "rock_3", "rock_4", "boulder"]
## A solid one's foot, in pixels from its cell's top-left: it covers the
## middle-bottom of the cell, as MapProps' feet do.
const FOOT := Rect2(3, 6, 10, 10)
## The stumps are six pixels wide in the middle of their cell: what stops
## the hero is their base, no wider than they are drawn (PIX-571: FOOT's ten
## by ten stopped a hero whose feet passed clear above one, on open grass).
const STUMPS := ["bush_1", "bush_2", "stump_1", "stump_2", "dead_small_1", "dead_small_2"]
const STUMP_FOOT := Rect2(5, 11, 6, 3)
## The small things in open ground (PIX-305): clover and flowers in drifts
## (_drift) and the odd pebble in the grass, whose tufts are the meadow's own
## (Meadow), half-buried stones, twigs and last summer's straw in the snow, reeds and sedge
## in the mire over its moss, its roots, its puddles and what bubbles up. Tile -> [density %, [GroundDetail kinds]], picked by a hash
## of their own where no field decor grows (choice), so what stands where
## doesn't move; flat on the ground, never in the way. The fields grew the
## odd stone in 3% of their cells, and most of every outdoor screen was one
## grass tuft repeated.
const DETAIL := {
	"grass": [9, ["flowers_white", "flowers_yellow", "flowers_red", "flowers_blue", "clover", "pebbles"]],
	"snow": [6, ["snow_stone", "straw", "straw", "snow_twig"]],
	"marsh": [27, ["reeds", "reeds", "sedge", "sedge", "tuft_small", "moss", "moss", "roots", "puddle", "bubbles"]],
	# A marsh patch among the Reach's grass (PIX-571: `fen`, marsh in the
	# Reach's own marsh region): forty cells must read as marsh with no mire
	# round them, so reeds and sedge stand thick in it.
	"fen": [60, ["reeds", "sedge", "puddle", "reeds", "moss", "sedge", "roots"]],
	# Its last cells are drawn as grass (region_tint's mire_patches).
	"fen_rim": [34, ["sedge", "reeds", "sedge", "sedge"]],
	# An old court's floor under the sky (Ruins), the woods coming back up
	# between its stones.
	"court": [26, ["tuft_small", "rootlet", "clover", "moss", "tuft", "rootlet", "flowers_white"]],
	# The Ash (PIX-308): burnt tufts, charcoal, pale stones, and cinders that
	# glow (MapView lays them on a layer of their own). Few, as what lies there
	# in groups is the ground's own (tools/hand/ground.py).
	"ash": [6, ["burnt_tuft", "burnt_tuft", "charcoal", "ash_stones", "cinders"]],
	# The ash healed round a lamp (PIX-323, Lamps.LOOKS): the bare earth's
	# first shoots; then, denser than any field on purpose, a few cells of
	# meadow in flower and a grove of saplings by the lamp.
	"earth": [12, ["tuft_small", "tuft_small", "pebbles", "twig"]],
	"meadow": [40, ["flowers_white", "flowers_yellow", "flowers_red", "flowers_blue", "clover", "tuft"]],
	"grove": [70, ["sapling", "sapling", "sapling", "sapling", "flowers_yellow", "flowers_white", "tuft"]],
	# The river's shallows along a grassy bank (PIX-390: `bank`), reeds at
	# the bank's foot, so a straight shore reads as a riverside; the
	# Mirefen's pools along the mire's too (PIX-401). In stands (STAND).
	"bank": [45, ["reeds"]],
	# A beach's first cell by the grass, the woods or a road, and the grass's
	# last by the beach (PIX-543: `dune`): the sand's cells meet them on their
	# own straight lines, so marram grows along both sides of the
	# line, each tuft against it (detail_variant), the grass's own out over
	# the sand, and it reads as a dune's ragged foot.
	"dune": [75, ["tuft", "tuft", "tuft", "tuft_small", "tuft_small"]],
}


## The grass's flowers and clover grow in drifts of one kind: a square of
## DRIFT cells holds one DRIFTS times in a hundred, a ragged oval lying
## within it, thick at its heart and thin at its rim; outside them, a pebble
## or a lone flower in STRAYS per cent of the cells. Every tenth cell its own
## kind read as confetti from end to end of the Reach.
const DRIFT := Vector2i(8, 7)
## A bank's reeds stand thick (STAND_THICK more in a hundred) in half its
## squares of STAND cells and thin (as many less) in the others: one here and
## there all along it stood in a ruled row.
const STAND := 4
const STAND_THICK := 38
const DRIFTS := 46
const STRAYS := 2

## A field's stumps and boulders stand within this many cells of a wood or a
## ridge they came from; one alone in 3% of every meadow was no landmark and
## no thicket.
const BY_WOODS := 2


## The Reach's region whose marsh lies in patches (DETAIL's `fen`).
const FEN_REGION := "marsh"
## The regions whose floors lie open to the sky (Ruins).
const RUINED := ["deepwood", "mire"]
## The land a bank of reeds grows by: grass, and the mire (PIX-401).
const BANKS := ["grass", "marsh"]
## The ground marram creeps onto the sand from (`dune`), on any of the
## eight sides.
const DUNES := ["grass", "flowers", "forest", "path"]


## The ridges' decor stands on their rim (PIX-309): this share (%) of the
## rock's cells facing open ground, and of those a row behind them, grow a
## pine or a boulder stepping out of the forest's crown; deeper in, the crown
## covers the rock and nothing stands over it.
const RIM := 32
const BEHIND_RIM := 14
## The most rocks of a reef, in the five cells by five round each of them.
const REEF := 5


## The foot of the solid decor `piece`: a stump's own base, else FOOT.
static func foot(piece: String) -> Rect2:
	return STUMP_FOOT if piece in STUMPS else FOOT


## What a cell grows (one of the family's pictures), "" for nothing; a ridge
## on its rim. A forest's trees are the woods' (Woods.grows).
static func choice(grid: Dictionary, cell: Vector2i) -> String:
	var kind := _kind(grid, cell)
	if kind < 0:
		return ""
	var comes: Array = SCATTER[grid[cell]][1][kind]
	return comes[(absi(hash(cell)) >> 11) % comes.size()]


## Whether what a cell grows stands in the way.
static func blocks(grid: Dictionary, cell: Vector2i) -> bool:
	return _kind(grid, cell) in SOLID.get(grid.get(cell, ""), [])


## Which of its tile's kinds (SCATTER) a cell grows, -1 for none.
static func _kind(grid: Dictionary, cell: Vector2i) -> int:
	var tile: String = grid.get(cell, "")
	if not SCATTER.has(tile):
		return -1
	var h := absi(hash(cell))
	var share: int = _rim_share(grid, cell) if tile == "mountain" else SCATTER[tile][0]
	if h % 100 >= share or (tile == "grass" and not _by_woods(grid, cell)):
		return -1
	return (h >> 7) % (SCATTER[tile][1] as Array).size()


## The share (%) of a ridge's cell that grows a pine or a rock: RIM on its
## rim (a neighbour is open ground), BEHIND_RIM a row behind, none deeper.
## Past the map's edges the rock goes on.
static func _rim_share(grid: Dictionary, cell: Vector2i) -> int:
	var behind := false
	for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if grid.get(cell + step, "mountain") != "mountain":
			return 0 if _on_a_reef(grid, cell) else RIM
		for second: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if second != -step and grid.get(cell + step + second, "mountain") != "mountain":
				behind = true
	return BEHIND_RIM if behind else 0


## A few rocks in the sea are narrower than what would stand on them: a pine there, and
## bushes in flower, grew out of the waves.
static func _on_a_reef(grid: Dictionary, cell: Vector2i) -> bool:
	var dry := 0
	for i in 25:
		dry += int(not PunyTerrain.is_wet(grid.get(cell + Vector2i(i % 5 - 2, i / 5 - 2), "")))
	return dry <= REEF


## The small detail a cell grows ("" for none): one of DETAIL's kinds for
## its tile (the mire's grass is the mire's, PunyTerrain.REGION_GRASS; the
## river's water by grass is its bank's shallows, the sand by grass its
## dune), never where choice grows something.
static func detail(grid: Dictionary, cell: Vector2i, region := "") -> String:
	var tile: String = grid.get(cell, "")
	if tile == "water" and [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].any(func(step: Vector2i) -> bool: return grid.get(cell + step, "") in BANKS):
		tile = "bank"
	elif _dune(grid, cell):
		tile = "dune"
	elif tile == "floor" and region in RUINED:
		tile = "court"
	if not DETAIL.has(tile) or _kind(grid, cell) >= 0:
		return ""
	if tile == "marsh" and region == FEN_REGION:
		tile = "fen" if [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].all(func(step: Vector2i) -> bool: return grid.get(cell + step, "") == "marsh") else "fen_rim"
	if tile == "grass" and PunyTerrain.REGION_GRASS.has(region):
		tile = PunyTerrain.REGION_GRASS[region]
	var h := _detail_hash(cell)
	if tile == "grass":
		return _drift(cell, h)
	var share: int = DETAIL[tile][0]
	if tile == "bank":
		share += STAND_THICK if absi(hash(Vector3i(floori(cell.x / float(STAND)), floori(cell.y / float(STAND)), 390))) % 2 == 0 else -STAND_THICK
	if h % 100 >= share:
		return ""
	var kinds: Array = DETAIL[tile][1]
	return kinds[(h >> 7) % kinds.size()]


## What grows on a cell of open grass, `h` its hash: its square's drift, or
## a stray (DRIFT).
static func _drift(cell: Vector2i, h: int) -> String:
	var kinds: Array = DETAIL["grass"][1]
	var square := Vector2i(floori(cell.x / float(DRIFT.x)), floori(cell.y / float(DRIFT.y)))
	var of := absi(hash(Vector3i(square.x, square.y, 306)))
	if of % 100 < DRIFTS:
		var reach := Vector2(2 + (of >> 7) % 3, 2 + (of >> 9) % 2) + Vector2.ONE * 0.5
		var room := Vector2(DRIFT) - reach * 2.0 + Vector2.ONE
		var middle := reach + room * Vector2((of >> 11) % 8, (of >> 14) % 8) / 8.0 - Vector2.ONE * 0.5
		var off := ((Vector2(cell - square * DRIFT) - middle) / reach).length()
		if h % 100 < int(90.0 * (1.0 - off)):
			return kinds[(of >> 17) % (kinds.size() - 1)]
	return "" if (h >> 7) % 100 >= STRAYS else (kinds[-1] if h % 3 > 0 else kinds[(h >> 9) % 4])


## Whether a wood or a ridge stands within BY_WOODS cells of `cell`.
static func _by_woods(grid: Dictionary, cell: Vector2i) -> bool:
	for dy in range(-BY_WOODS, BY_WOODS + 1):
		for dx in range(-BY_WOODS, BY_WOODS + 1):
			if grid.get(cell + Vector2i(dx, dy), "") in ["forest", "mountain"]:
				return true
	return false


## Which of GroundDetail's spots in its cell a cell's detail stands on. A
## bank's reeds stand off the land beside their water's cell (PIX-467: the
## bank is drawn inside that cell now, and a reed at any spot stood on the
## grass above it).
static func detail_variant(grid: Dictionary, cell: Vector2i) -> int:
	var pick := _detail_hash(cell) >> 13
	if _dune(grid, cell):
		# A dune's marram stands against the line (PIX-543): the sand's by its
		# grass, the grass's by its sand.
		var across: Array = DUNES if grid[cell] == "sand" else ["sand"]
		var line := func(step: Vector2i) -> bool: return grid.get(cell + step, "") in across
		return GroundDetail.dune_variant(line.call(Vector2i.LEFT), line.call(Vector2i.RIGHT), line.call(Vector2i.UP), line.call(Vector2i.DOWN), pick)
	if grid.get(cell, "") != "water":
		return pick % GroundDetail.VARIANTS.size()
	# Any dry ground beside it is land the bank is drawn back from (a forest,
	# a road, a wall: BANKS only says whether reeds grow); past the map's
	# edge the water runs on.
	var land := func(step: Vector2i) -> bool: return grid.has(cell + step) and not PunyTerrain.is_wet(grid[cell + step])
	return GroundDetail.bank_variant(land.call(Vector2i.LEFT), land.call(Vector2i.RIGHT), land.call(Vector2i.UP), land.call(Vector2i.DOWN), pick)


## Whether `cell` lies along a dune's line (PIX-543): sand with DUNES'
## ground on any of its eight sides, or grass with sand straight beside it.
static func _dune(grid: Dictionary, cell: Vector2i) -> bool:
	var tile: String = grid.get(cell, "")
	if tile == "sand":
		return range(-1, 2).any(func(dy: int) -> bool: return range(-1, 2).any(func(dx: int) -> bool: return grid.get(cell + Vector2i(dx, dy), "") in DUNES))
	return tile == "grass" and [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].any(func(step: Vector2i) -> bool: return grid.get(cell + step, "") == "sand")


static func _detail_hash(cell: Vector2i) -> int:
	return absi(hash(Vector3i(cell.x, cell.y, 305)))


## The field decor that blocks on a map: cell -> what. Only a bush, stump or
## tree on open ground whose every neighbour, corners too, stays open, so one
## never closes a way; never on a `kept` cell (where the hero arrives, a
## villager's home, a chest) or where a prop stands (`drawn`).
static func solid(data: MapData, kept: Dictionary, drawn: Dictionary) -> Dictionary:
	var out := {}
	var cells: Array = data.grid.keys()
	cells.sort()
	for cell: Vector2i in cells:
		if data.grid[cell] not in FIELDS or kept.has(cell) or drawn.has(cell):
			continue
		if not blocks(data.grid, cell):
			continue
		var open := true
		for dy: int in [-1, 0, 1]:
			for dx: int in [-1, 0, 1]:
				var next: Vector2i = cell + Vector2i(dx, dy)
				if next != cell and (not data.is_walkable(next) or data.portals.has(next) or out.has(next)):
					open = false
		if open:
			out[cell] = choice(data.grid, cell)
	return out
