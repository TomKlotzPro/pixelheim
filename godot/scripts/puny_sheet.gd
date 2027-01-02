class_name PunySheet
extends RefCounted
## areas: town rooms travel +town-age*
## The plan the ground is laid by (assets/world/ground.png, drawn by
## tools/hand/ground.py): a 16px tile for each way the grounds of four cells
## meet at their corner, and in ground.json which tile that is; and our decks
## beside it, on one TileSet whose tiles are created on first use. PunyTerrain
## holds it.
## shortcut: this and PunyTerrain keep the name of the tiles the ground was
## once laid in, rename them once the trades' and the sea's branches are in.

const TILE := 16
## How many tiles a row of either picture holds.
const OWN_COLUMNS := 16
## A tile's id from here on is a cell of the decks' picture, read from its top
## left; under it, one of the plan's.
const OWN := 100000

## "tl,tr,br,bl" terrain names -> [tile ids].
var corners := {}
var tileset := TileSet.new()
## tile id -> [atlas source id, atlas coords] in tileset.
var _slots := {}


func _init(plan: Texture2D, table_path: String, decks: Texture2D) -> void:
	tileset.tile_size = Vector2i(TILE, TILE)
	for picture: Texture2D in [plan, decks]:
		var source := TileSetAtlasSource.new()
		source.texture = picture
		source.texture_region_size = Vector2i(TILE, TILE)
		tileset.add_source(source)
	var table: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(table_path))
	for key: String in table:
		corners[key] = (table[key] as Array).map(func(id: float) -> int: return int(id))


## Sets `cell` of `layer` (built on this sheet's tileset) to `tile_id`.
func place(layer: TileMapLayer, cell: Vector2i, tile_id: int) -> void:
	var at := slot(tile_id)
	layer.set_cell(cell, at[0], at[1])


## Where a tile lives in the tileset.
func slot(tile_id: int) -> Array:
	if not _slots.has(tile_id):
		var source := tileset.get_source_id(1 if tile_id >= OWN else 0)
		var coords := Vector2i(tile_id % OWN % OWN_COLUMNS, tile_id % OWN / OWN_COLUMNS)
		(tileset.get_source(source) as TileSetAtlasSource).create_tile(coords)
		_slots[tile_id] = [source, coords]
	return _slots[tile_id]
