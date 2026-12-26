class_name BlockersLayer
extends MapLayer
## areas: town rooms travel +town-age*
## What blocks a step: an invisible box on every cell of the map nobody walks
## on (`tile_layer`), and a cell opened while the hero looks on; MapView's
## `blockers_setup` and `blockers_rows` units. What stands on open ground
## brings its own body: a prop (PropsLayer), a bush (FieldLayer), a chest
## (ChestsLayer), a gate or a settlement's piece (MapLayer.block).

## The blockers' tileset, made once a session: an invisible tile with a box the
## size of its cell.
static var _blocker_set: TileSet


## The layer, then a band of rows a unit (a band of its physics quadrants).
func build(view: MapView, slices: Slicer) -> void:
	slices.add("blockers_setup", func() -> void: _setup(view))
	slices.add_each("blockers_rows", ceili(view.data.size.y / float(MapView.BLOCK)), func(i: int) -> void: _rows(view, i))


static func _setup(view: MapView) -> void:
	view.tile_layer = MapView.tile_layer_of(_blockers())
	view.under.add_child(view.tile_layer)


## A box on each unwalkable cell of the band; a prop's own body stands in for
## its cells.
static func _rows(view: MapView, i: int) -> void:
	# The gatehouse's towers block a cell above the wall too.
	var towers: Array = view.rampart.get("covers", [])
	for y in range(i * MapView.BLOCK, mini((i + 1) * MapView.BLOCK, view.data.size.y)):
		for x in view.data.size.x:
			var cell := Vector2i(x, y)
			if not view.data.grid.has(cell):
				continue
			var tile: String = view.data.grid[cell]
			var prop: bool = view.outdoor_props["drawn"].has(cell)
			if (not prop and not WorldTiles.is_walkable(tile)) or cell in towers:
				view.tile_layer.set_cell(cell, 0, Vector2i.ZERO)
	if view.sliced:
		view.tile_layer.update_internals()


static func _blockers() -> TileSet:
	if _blocker_set != null:
		return _blocker_set
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(TILE, TILE)
	tileset.add_physics_layer()
	var box := PackedVector2Array([
		Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8),
	])
	var blocker := TileSetAtlasSource.new()
	blocker.texture = ImageTexture.create_from_image(Image.create(TILE, TILE, false, Image.FORMAT_RGBA8))
	blocker.texture_region_size = Vector2i(TILE, TILE)
	blocker.create_tile(Vector2i.ZERO)
	tileset.add_source(blocker)
	var blocker_tile := blocker.get_tile_data(Vector2i.ZERO, 0)
	blocker_tile.add_collision_polygon(0)
	blocker_tile.set_collision_polygon_points(0, 0, box)
	_blocker_set = tileset
	return tileset


## A cell opened while the hero looks on (the shortcut's door once the
## dungeon's boss is down): drawn again as it stands now, and its invisible
## box gone once it's open ground.
static func reopen(view: MapView, cell: Vector2i) -> void:
	if view.dungeon_objects != null and view.data.pieces.has(cell):
		DungeonLayer.set_piece(view, cell)
	if view.data.is_walkable(cell):
		view.tile_layer.erase_cell(cell)
