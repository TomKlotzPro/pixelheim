class_name PunyTown
## areas: town +town-age*
## The houses of a map, read off its cells (`houses`: a cluster of roof, its
## doors and its signs on the bottom row; HouseArt stands a picture on each),
## and Shade's Puny World Medieval Age as a tile set (PIX-133), which the
## rampart, the streets' paving, the open ground and the flowers are cut from.
## The pack is paid and lives outside the public repository (assets/puny/
## medieval/, fetched from the private pixelheim-assets repo by
## scripts/fetch-private-art.sh); the game requires it (PaidArt).

const SHEET := "res://assets/puny/medieval/punyworld-atlas.png"
const COLUMNS := 220
const ROWS := 132

## A window in its wall, whose glass a room's windows take (LampArt).
const WINDOW := 3659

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


## Every house on a map: its cells' bounding box, its roof kind (what the map
## screen colours it by), and its door (-1, -1 for none).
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


## One atlas source over the whole sheet; tiles are created as first used,
## but for `pieces`, made at once with it (One Reach, PIX-269): a tile made
## later redraws the source's padded copy of this whole sheet, some 20 ms, and
## a map drawn beside the hero's with flowers the session hadn't drawn yet made
## the hero's frame that long.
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


## What the open air may be laid with of the sheet: the flowers
## (PunyProps.FLOWERS), Pixelheim's rampart and gatehouse (Rampart), the
## streets' paving (Streets), the open ground's patches of green and snow
## (OpenGround, PIX-305).
static func pieces() -> Array[int]:
	var out: Array[int] = []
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
