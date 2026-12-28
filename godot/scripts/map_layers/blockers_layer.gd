class_name BlockersLayer
extends MapLayer
## areas: town rooms travel +town-age*
## What blocks a step: an invisible box on every cell of the map nobody walks
## on (`tile_layer`), and a cell opened while the hero looks on; MapView's
## `blockers_setup` and `blockers_rows` units. What stands on open ground
## brings its own body: a prop (PropsLayer), a bush (FieldLayer), a chest
## (ChestsLayer), a gate or a settlement's piece (MapLayer.block).

## In a dungeon, where the rock goes a cell in or out it is drawn worn round or
## at a slant (DungeonShape), so one slides along it instead of stopping at
## each cell's corner: the corner that sticks out is cut, the one that goes in
## filled, both on one straight line. How much of a cell the cut and the fill
## take, together a whole one: on a cell's upper corners, and on its lower
## ones, as the hero's feet hang under their middle (Player.BODY_AT) - so that
## the middle of every open cell is still a place to stand, and the hero still
## in an open cell whatever they push against (test_slants).
const CUTS := {"upper": 12, "lower": 6}
const FILLS := {"upper": 10, "lower": 4}
## Ground that stays under one's feet as it is, whatever the hour or the step.
const FIRM: Array[String] = ["floor", "track", "ice"]
## A cell's corners, a bit each: upper left, upper right, lower left, lower
## right.
const CORNERS: Array[Vector2i] = [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]

## The blockers' tileset, made once a session, of invisible tiles: in its first
## row a box the size of its cell, by which of its corners are cut; in its
## second an open cell's filled ones.
static var _blocker_set: TileSet


## The layer, then a band of rows a unit (a band of its physics quadrants).
func build(view: MapView, slices: Slicer) -> void:
	slices.add("blockers_setup", func() -> void: _setup(view))
	slices.add_each("blockers_rows", ceili(view.data.size.y / float(MapView.BLOCK)), func(i: int) -> void: _rows(view, i))


static func _setup(view: MapView) -> void:
	view.tile_layer = MapView.tile_layer_of(blockers())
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
			lay(view.tile_layer, view.data, cell, (not prop and not WorldTiles.is_walkable(tile)) or cell in towers)
	if view.sliced:
		view.tile_layer.update_internals()


## What of `cell` blocks on `layer`: all of it if it is `shut`, but for the
## corners a dungeon's rock slants across; else those it fills.
static func lay(layer: TileMapLayer, map: MapData, cell: Vector2i, shut: bool) -> void:
	var slanted := slants(map, cell) if map.style == "cave" else 0
	if shut or slanted > 0:
		layer.set_cell(cell, 0, Vector2i(slanted, 0 if shut else 1))


## Which corners of `cell` the rock of a dungeon's `map` slants across, a bit
## each (CORNERS): cut if it is rock, filled if it is ground. In a hollow, any
## step of a single cell; in a mason's wall, a stair of them. Never by water,
## black ice or a door, which go by the cell.
static func slants(map: MapData, cell: Vector2i) -> int:
	var mine := _made_of(map, cell)
	if mine < 0:
		return 0
	var out := 0
	for i in CORNERS.size():
		var side := Vector2i(CORNERS[i].x, 0)
		var over := Vector2i(0, CORNERS[i].y)
		if _made_of(map, cell + side) != 1 - mine or _made_of(map, cell + over) != 1 - mine or _made_of(map, cell + side + over) != 1 - mine:
			continue
		var up := _steps(map, cell, side, over)
		var along := _steps(map, cell, over, side)
		if up and along or (up or along) and DungeonShape.BROKEN.has(DungeonLook.of(map.id)) \
				or up and _steps(map, cell + side, -over, -side) or along and _steps(map, cell + over, -side, -over):
			out |= 1 << i
	return out


## Whether the rock's line on `side` of `cell`, from its corner at `end`, is
## one cell long and turns the other way there.
static func _steps(map: MapData, cell: Vector2i, side: Vector2i, end: Vector2i) -> bool:
	var mine := _made_of(map, cell)
	return _made_of(map, cell - end) == mine and _made_of(map, cell - end + side) == mine


## 1 for rock, 0 for firm ground, -1 for what is neither.
static func _made_of(map: MapData, cell: Vector2i) -> int:
	if DungeonLook.solid(map.grid, cell):
		return 1
	return 0 if map.grid[cell] in FIRM else -1


static func blockers() -> TileSet:
	if _blocker_set != null:
		return _blocker_set
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(TILE, TILE)
	tileset.add_physics_layer()
	var blocker := TileSetAtlasSource.new()
	blocker.texture = ImageTexture.create_from_image(Image.create(TILE << CORNERS.size(), TILE * 2, false, Image.FORMAT_RGBA8))
	blocker.texture_region_size = Vector2i(TILE, TILE)
	tileset.add_source(blocker)
	for slanted in 1 << CORNERS.size():
		var box: Array[PackedVector2Array] = [PackedVector2Array([Vector2(-8, -8), Vector2(8, -8), Vector2(8, 8), Vector2(-8, 8)])]
		var filled: Array[PackedVector2Array] = []
		for i in CORNERS.size():
			if slanted & 1 << i:
				var half := "upper" if CORNERS[i].y < 0 else "lower"
				box = Geometry2D.clip_polygons(box[0], _corner(CORNERS[i], CUTS[half]))
				filled.append(_corner(CORNERS[i], FILLS[half]))
		_tile(blocker, Vector2i(slanted, 0), box)
		if slanted > 0:
			_tile(blocker, Vector2i(slanted, 1), filled)
	_blocker_set = tileset
	return tileset


static func _tile(blocker: TileSetAtlasSource, at: Vector2i, shapes: Array[PackedVector2Array]) -> void:
	blocker.create_tile(at)
	var tile := blocker.get_tile_data(at, 0)
	for i in shapes.size():
		tile.add_collision_polygon(0)
		tile.set_collision_polygon_points(0, i, shapes[i])


## The `corner` of a cell as far as `deep` pixels along both its sides.
static func _corner(corner: Vector2i, deep: int) -> PackedVector2Array:
	var at := Vector2(corner) * TILE / 2.0
	return PackedVector2Array([at, at - Vector2(corner.x * deep, 0), at - Vector2(0, corner.y * deep)])


## A cell opened while the hero looks on (the shortcut's door once the
## dungeon's boss is down): drawn again as it stands now, and its invisible
## box gone once it's open ground.
static func reopen(view: MapView, cell: Vector2i) -> void:
	if view.dungeon_objects != null and view.data.pieces.has(cell):
		DungeonLayer.set_piece(view, cell)
	if view.data.is_walkable(cell):
		view.tile_layer.erase_cell(cell)
