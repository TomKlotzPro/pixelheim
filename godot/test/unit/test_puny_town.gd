extends GutTest
## PunyTown reads a map's houses off its cells, and lends Shade's Medieval Age
## sheet as a tile set.


## A grid from rows of letters: R roof, S slate, D door, . grass.
func _grid(rows: Array) -> Dictionary:
	var names := {"R": "roof", "S": "roof_slate", "D": "door", ".": "grass", "=": "path"}
	var grid := {}
	for y in rows.size():
		for x in String(rows[y]).length():
			grid[Vector2i(x, y)] = names[rows[y][x]]
	return grid


func test_a_house_is_its_cluster_of_roof_with_its_door() -> void:
	var houses := PunyTown.houses(_grid([
		"RRRR.SSS",
		"RRRR.SSS",
		"RDRR.SSS",
		"====....",
	]))
	assert_eq(houses.size(), 2)
	assert_eq(houses[0], {"rect": Rect2i(0, 0, 4, 3), "kind": "roof", "door": Vector2i(1, 2)})
	assert_eq(houses[1], {"rect": Rect2i(5, 0, 3, 3), "kind": "roof_slate", "door": Vector2i(-1, -1)}, "no way in")


## PIX-525: a roof colour is a map tile too: the hero can't walk on it and
## the map paints it in its colour.
func test_every_roof_colour_is_a_tile_with_its_map_colour() -> void:
	for kind: String in WorldTiles.TILE_INFO:
		if kind.begins_with("roof"):
			assert_false(WorldTiles.is_walkable(kind), "%s blocks" % kind)
			assert_true(Atlas.ROOFS.has(kind), "%s has its colour on the map" % kind)


func test_the_pack_draws_when_installed() -> void:
	var sheet: Texture2D = load(PunyTown.SHEET)
	assert_eq(sheet.get_size(), Vector2(PunyTown.COLUMNS * 16, PunyTown.ROWS * 16), "the whole atlas")
	var layer := TileMapLayer.new()
	layer.tile_set = PunyTown.tileset()
	PunyTown.place(layer, Vector2i(3, 4), PunyTown.WINDOW)
	assert_eq(layer.get_cell_atlas_coords(Vector2i(3, 4)), Vector2i(PunyTown.WINDOW % PunyTown.COLUMNS, PunyTown.WINDOW / PunyTown.COLUMNS))
	layer.free()
