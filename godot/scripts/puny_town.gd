class_name PunyTown
## areas: town +town-age*
## The town's buildings from Shade's Puny World Medieval Age (PIX-133): every
## house the web map draws as a cluster of roof cells (door and signs on its
## bottom row) is rebuilt from the pack's pieces, the way Shade's sample
## villages compose them:
## - a 9-wide gabled house, centred on the door when the facade is wide
##   enough: gable top, roof body (as many rows as the cluster is tall), the
##   ridge's foot, the eave and a timber wall with windows and the door;
## - hip-roofed wings of any width for the rest: the columns beside the gable
##   (each column group with its own top and its own wall row), or the whole
##   house when it is too narrow for a gable;
## - the roof colour from the web's roof kind, as a fixed row shift into the
##   pack's colour blocks.
## The pack is paid and lives outside the public repository (assets/puny/
## medieval/, fetched from the private pixelheim-assets repo by
## scripts/fetch-private-art.sh); the game requires it (PaidArt).

const SHEET := "res://assets/puny/medieval/punyworld-atlas.png"
const COLUMNS := 220
const ROWS := 132

## Roof kind -> rows down the atlas to that colour's copy of the pieces;
## blue, crimson and teal are the Town's and the City's new houses' (PIX-525).
const ROOF_ROWS := {
	"roof": 0, "roof_awning": 0, "roof_thatch": 16, "roof_blue": 31, "roof_crimson": 46, "roof_teal": 61,
	"roof_moss": 76, "roof_slate": 91,
}
## The roof pieces (terracotta) sit in columns 76-119 of rows 0-15; the
## colour copies repeat that block lower down, 15 rows apart after the
## terracotta's 16. Walls, doors and windows are shared by every colour.
const ROOF_COLS := Vector2i(76, 119)
const ROOF_BLOCK_ROWS := 16

## Hip-roof wings (sample villages 1 and 2): [left end, middle, right end].
const WING_TOP := [79, 80, 81]
const WING_UPPER := [299, -1, 301]
const WING_RIDGE := [1399, 1400, 1401]
const WING_LOWER := [739, -1, 741]
const WING_EAVE := [959, 960, 961]
const UPPER_FILL := [297, 77, 297, 78, 296, 297, 517]
const LOWER_FILL := [1617, 1617, 1837, 1618, 1617, 1838]

const WALL_LEFT := 941
const WALL := 945
const WALL_RIGHT := 949
const WINDOW := 3659
const DOOR := 4095

static var _tileset: TileSet
static var _source: TileSetAtlasSource


## The cells that make houses: roofs, and the doors and signs set in them.
static func _is_house(tile: String) -> bool:
	return tile.begins_with("roof") or tile.begins_with("sign_") or tile == "door" or tile == "door_shut"


## Connected clusters of house cells that hold at least one roof.
static func _blobs(grid: Dictionary) -> Array:
	var seen := {}
	var blobs := []
	for start: Vector2i in grid:
		if seen.has(start) or not _is_house(grid[start]):
			continue
		var blob: Array[Vector2i] = []
		var stack: Array[Vector2i] = [start]
		var roofed := false
		while not stack.is_empty():
			var cell: Vector2i = stack.pop_back()
			if seen.has(cell) or not _is_house(grid.get(cell, "")):
				continue
			seen[cell] = true
			blob.append(cell)
			roofed = roofed or String(grid[cell]).begins_with("roof")
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				stack.append(cell + step)
		if roofed:
			blobs.append(blob)
	return blobs


## Every house on a map as the far-off view needs it (PIX-248, Skyline): its
## cells' bounding box, its roof kind, and its door (-1, -1 for none) - the
## same clusters the town builds its houses from.
static func houses(grid: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for blob: Array in _blobs(grid):
		var low: Vector2i = blob[0]
		var high: Vector2i = blob[0]
		for cell: Vector2i in blob:
			low = Vector2i(mini(low.x, cell.x), mini(low.y, cell.y))
			high = Vector2i(maxi(high.x, cell.x), maxi(high.y, cell.y))
		out.append({"rect": Rect2i(low, high - low + Vector2i.ONE), "kind": roof_kind(blob, grid), "door": _door(blob, grid)})
	return out


## The house whose door is `door`: its cells' bounding box, empty for none.
static func house_of(grid: Dictionary, door: Vector2i) -> Rect2i:
	for house: Dictionary in houses(grid):
		if house["door"] == door:
			return house["rect"]
	return Rect2i()


## A house's door: the last one on its bottom row ((-1, -1) for none).
static func _door(blob: Array, grid: Dictionary) -> Vector2i:
	var bottom: int = blob.map(func(cell: Vector2i) -> int: return cell.y).max()
	var door := Vector2i(-1, -1)
	for cell: Vector2i in blob:
		if cell.y == bottom and String(grid[cell]).begins_with("door"):
			door = cell
	return door


## The roof a house wears: the kind most of its roof cells are.
static func roof_kind(blob: Array, grid: Dictionary) -> String:
	var kinds := {}
	for cell: Vector2i in blob:
		var tile: String = grid[cell]
		if tile.begins_with("roof"):
			kinds[tile] = kinds.get(tile, 0) + 1
	return kinds.keys().reduce(func(a: String, b: String) -> String: return a if kinds[a] >= kinds[b] else b)


## One hip-roofed house filling `rect`, in roof `kind`'s colour, its door at
## column `door_x` (-1 for none): cell -> tile. The town's narrow houses are
## built so; far off, every house is (PIX-248).
static func wing_house(rect: Rect2i, door_x: int, kind: String) -> Dictionary:
	var pieces := {}
	_wing(rect.position.x, rect.end.x - 1, rect.position.y, rect.end.y - 1, door_x, "", ROOF_ROWS.get(kind, 0) * COLUMNS, pieces)
	return pieces


## A hip-roofed wing over columns a..b: its top edge, the upper slope, the
## ridge, the lower slope, the eave and a wall with windows (and the door).
## `attached` names the side it leans on ("left", "right"): that end runs on
## instead of closing.
static func _wing(a: int, b: int, top: int, bottom: int, door_x: int, attached: String, shift: int, pieces: Dictionary) -> void:
	var height := bottom - top + 1
	var slopes := maxi(0, height - 4)
	var upper := slopes / 2
	var lower := slopes - upper
	var plan: Array = []
	if height >= 4:
		plan.append(["top", WING_TOP])
	for i in upper:
		plan.append(["upper", WING_UPPER])
	if height >= 3:
		plan.append(["ridge", WING_RIDGE])
	for i in lower:
		plan.append(["lower", WING_LOWER])
	if height >= 2:
		plan.append(["eave", WING_EAVE])
	for r in plan.size():
		var part: Array = plan[r][1]
		for x in range(a, b + 1):
			var at_left := x == a and attached != "left"
			var at_right := x == b and attached != "right"
			var tile: int = part[0] if at_left else (part[2] if at_right else part[1])
			if tile < 0:
				var fill: Array = UPPER_FILL if plan[r][0] == "upper" else LOWER_FILL
				tile = fill[absi(x * 7 + r * 13) % fill.size()]
			pieces[Vector2i(x, top + r)] = _tint(tile, shift)
	for x in range(a, b + 1):
		var tile := WALL
		if x == a and attached != "left":
			tile = WALL_LEFT
		elif x == b and attached != "right":
			tile = WALL_RIGHT
		elif (x - a) % 3 == 1 and b - a >= 2:
			tile = WINDOW
		if x == door_x:
			tile = DOOR
		pieces[Vector2i(x, bottom)] = tile


## A roof piece in the building's colour; walls, doors and windows are shared.
static func _tint(tile: int, shift: int) -> int:
	var col := tile % COLUMNS
	var row := tile / COLUMNS
	if col >= ROOF_COLS.x and col <= ROOF_COLS.y and row < ROOF_BLOCK_ROWS:
		return tile + shift
	return tile


## One atlas source over the whole sheet; tiles are created as first used,
## but for every piece of a house (in each roof colour) and the flowers,
## made at once with it (One Reach, PIX-269): a tile made later redraws the
## source's padded copy of this whole sheet, some 20 ms, and a map drawn
## beside the hero's with flowers or houses the session hadn't drawn yet
## made the hero's frame that long.
static func tileset() -> TileSet:
	if _tileset == null:
		_tileset = TileSet.new()
		_tileset.tile_size = Vector2i(16, 16)
		_source = TileSetAtlasSource.new()
		_source.texture = load(SHEET)
		_source.texture_region_size = Vector2i(16, 16)
		_tileset.add_source(_source, 0)
		for tile: int in pieces():
			var coords := Vector2i(tile % COLUMNS, tile / COLUMNS)
			if not _source.has_tile(coords):
				_source.create_tile(coords)
	return _tileset


## Every tile a house may be built of, in each roof colour, the flowers
## (PunyProps.FLOWERS), Pixelheim's rampart and gatehouse (Rampart) and the
## streets' paving (Streets), the open ground's patches of green and snow
## (OpenGround, PIX-305).
static func pieces() -> Array[int]:
	var base: Array = WING_TOP + WING_UPPER + WING_RIDGE + WING_LOWER + WING_EAVE + UPPER_FILL + LOWER_FILL \
		+ [WALL_LEFT, WALL, WALL_RIGHT, WINDOW, DOOR, Skyline.CHIMNEY]
	var out: Array[int] = []
	for tile: int in base:
		if tile < 0:
			continue
		for rows: int in ROOF_ROWS.values():
			var tinted := _tint(tile, rows * COLUMNS)
			if tinted not in out:
				out.append(tinted)
	var more: Array = PunyProps.FLOWERS + Rampart.WALL.values() + [Rampart.GATE, Rampart.ROOF_BURNT] + Rampart.TOWER + Rampart.ROOF \
		+ Streets.pieces() + OpenGround.pieces()
	for tile: int in more:
		if tile not in out:
			out.append(tile)
	return out


static func place(layer: TileMapLayer, cell: Vector2i, tile: int) -> void:
	tileset()
	var coords := Vector2i(tile % COLUMNS, tile / COLUMNS)
	if not _source.has_tile(coords):
		_source.create_tile(coords)
	layer.set_cell(cell, 0, coords)
