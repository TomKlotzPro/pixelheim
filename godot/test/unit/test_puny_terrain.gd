extends GutTest
## PunyTerrain: the plan the ground is laid by and its table, the dual grid
## laid over our cells, and the pieces that stand on them (bridges, ramparts).
## The town seen from afar is test_skyline's.


func _grid(rows: Array) -> Dictionary:
	var legend := {
		".": "grass", "~": "water", "^": "mountain", "=": "path", "B": "bridge",
		"#": "wall", "D": "door", "R": "roof", "_": "floor", "K": "dock", "s": "sand", "S": "sea",
	}
	var grid := {}
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			grid[Vector2i(x, y)] = legend[row[x]]
	return grid


## Each tile of the plan tells its four cells' grounds apart where they lie, in
## the codes the shaders know them by (tools/hand/ground.py's PLAN).
func test_the_plan_tells_each_ground_where_it_lies() -> void:
	var plan := PunyTerrain.PLAN.get_image()
	var shader := (load("res://shaders/paintbox.gdshaderinc") as ShaderInclude).code
	var told := func(grounds: Array, at: Vector2i) -> String:
		var tile := PunyTerrain.corner_tile(grounds, 0)
		var ink := plan.get_pixelv(Vector2i(tile % PunySheet.OWN_COLUMNS, tile / PunySheet.OWN_COLUMNS) * PunySheet.TILE + at)
		return ink.to_html() if ink.a > 0.0 else "clear"
	for ground: String in ["grass", "dirt", "sand"]:
		var code := RegEx.create_from_string("PLAN_%s = vec3\\(([\\d.]+), ([\\d.]+), ([\\d.]+)\\)" % ground.to_upper()).search(shader)
		var known := Color(float(code.get_string(1)), float(code.get_string(2)), float(code.get_string(3))).to_html()
		assert_eq(told.call([ground, ground, ground, ground], Vector2i(8, 8)), known, "%s as the shaders know it" % ground)
	assert_gt(PunyTerrain._combos().size(), 100, "the table was read")
	var wrong := []
	for key: String in PunyTerrain._combos():
		var grounds := Array(key.split(","))
		for i in 4:
			var ground: String = grounds[i]
			if told.call(grounds, [Vector2i(0, 0), Vector2i(15, 0), Vector2i(15, 15), Vector2i(0, 15)][i]) != told.call([ground, ground, ground, ground], Vector2i(8, 8)):
				wrong.append("%s, corner %d" % [key, i])
	assert_eq(wrong, [])


func test_terrains_never_paired_settle_onto_grass() -> void:
	assert_eq(PunyTerrain.settle(["cliff", "river", "grass", "dirt"]), ["cliff", "grass", "grass", "grass"])
	assert_eq(PunyTerrain.settle(["dirt", "sand", "sand", "dirt"]), ["dirt", "grass", "grass", "dirt"])
	assert_eq(
		PunyTerrain.settle(["grass", "river", "grass", "river"]), ["river", "river", "river", "river"],
		"water touching only diagonally floods, so blocked water never looks walkable"
	)


## The sea is laid over it: flooded, each bend of a green shore kept a square of sand.
func test_a_green_shore_runs_on_under_the_sea() -> void:
	assert_eq(PunyTerrain.settle(["seawater-light", "grass", "grass", "grass"]), ["grass", "grass", "grass", "grass"])
	assert_eq(PunyTerrain.settle(["seawater-light", "sand", "grass", "sand"]), ["sand", "sand", "grass", "sand"])


func test_the_dual_grid_puts_each_cell_in_four_corner_tiles() -> void:
	var grid := _grid(["...", ".~.", "..."])
	var tiles := PunyTerrain.ground_tiles(grid, Vector2i(3, 3))
	assert_eq(tiles.size(), 16, "one tile per cell corner: (3+1) x (3+1)")
	assert_eq(tiles[Vector2i(1, 1)], PunyTerrain.corner_tile(["grass", "grass", "river", "grass"], 0))
	assert_eq(tiles[Vector2i(2, 2)], PunyTerrain.corner_tile(["river", "grass", "grass", "grass"], 0))
	assert_eq(tiles[Vector2i(0, 0)], PunyTerrain.corner_tile(["grass", "grass", "grass", "grass"], 0), "off-map corners repeat the edge")


func test_pines_crown_only_mountains_walled_in_on_all_sides() -> void:
	var grid := _grid(["^^^^^", "^^^^^", "^^^^^", ".....", "....."])
	var crowns := PunyTerrain.forest_tiles(grid, Vector2i(5, 5))
	assert_true(crowns.size() > 0, "the range is crowned")
	assert_false(crowns.has(Vector2i(2, 4)), "no trees down on the grass")
	assert_false(crowns.has(Vector2i(2, 3)), "nor on the rim")


## The forest crowning a ridge keeps a ragged edge (PIX-309: every border was
## a straight planter, its rim lined with rows of pines): the rim stays bare,
## a share of the row behind it is left bare too, at random but the same
## every time, and deep in the rock the pines stand but for a rare glade.
func test_a_ridges_crown_has_a_ragged_edge() -> void:
	var rows: Array = []
	for y in 8:
		rows.append("^".repeat(60))
	rows.append(".".repeat(60))
	rows.append(".".repeat(60))
	var grid := _grid(rows)
	var crowns := PunyTerrain.forest_tiles(grid, Vector2i(60, 10))
	var behind := 0
	var deep := 0
	for x in 60:
		if not PunyTerrain.crown_kept(Vector2i(x, 6), false):
			behind += 1
		for y in 6:
			if not PunyTerrain.crown_kept(Vector2i(x, y), true):
				deep += 1
		assert_false(crowns.has(Vector2i(x, 8)), "the rim's own corners bare at %d" % x)
	assert_between(behind, 12, 30, "a share of the row behind the rim bare, %d of 60" % behind)
	assert_lt(deep, 20, "deep in the rock a rare glade, %d of 360" % deep)
	var line := 0
	for x in range(1, 60):
		if crowns.has(Vector2i(x, 7)):
			line += 1
	assert_between(line, 20, 55, "the crown's edge comes and goes along the rim (%d of 59)" % line)
	assert_eq(PunyTerrain.crown_kept(Vector2i(7, 6), false), PunyTerrain.crown_kept(Vector2i(7, 6), false), "the same every time")


## The planks at `cell`: whether they run across, which of their long sides are
## open (0 both, 1 north or west, 2 none, 3 south or east), and which ends.
static func _deck(grid: Dictionary, cell: Vector2i) -> Array:
	var id := PunyTerrain.object_at(grid, cell) - PunySheet.OWN
	var column := id % PunySheet.OWN_COLUMNS
	return [id / PunySheet.OWN_COLUMNS >= PunyTerrain.DECK_ROWS / 2, column / 4, column % 4]


func test_bridges_follow_their_span() -> void:
	var across := _grid(["~~~~", ".BB.", "~~~~"])
	assert_eq(_deck(across, Vector2i(1, 1)), [true, 0, 1], "west end")
	assert_eq(_deck(across, Vector2i(2, 1)), [true, 0, 3], "east end")
	var down := _grid(["~=~", "~B~", "~B~", "~B~", "~=~"])
	assert_eq(_deck(down, Vector2i(1, 1)), [false, 0, 1], "north end")
	assert_eq(_deck(down, Vector2i(1, 2)), [false, 0, 2])
	assert_eq(_deck(down, Vector2i(1, 3)), [false, 0, 3], "south end")
	assert_eq(_deck(_grid(["~~", ".B", "~~"]), Vector2i(1, 1)), [true, 0, 0], "one plank over a stream")
	assert_eq(PunyTerrain.object_at(down, Vector2i(0, 0)), -1)


## The planks are our own hand's: a picture for every cell of a deck, boards
## that run on over the cells abreast, and never the same laid twice in a row.
func test_every_deck_is_drawn() -> void:
	var sheet := PunyTerrain.DECKS.get_image()
	assert_eq(sheet.get_size(), Vector2i(PunySheet.OWN_COLUMNS, PunyTerrain.DECK_ROWS) * PunySheet.TILE)
	for row in PunyTerrain.DECK_ROWS:
		for column in PunySheet.OWN_COLUMNS:
			assert_false(sheet.get_region(Rect2i(Vector2i(column, row) * PunySheet.TILE, Vector2i.ONE * PunySheet.TILE)).is_invisible(), "row %d, column %d" % [row, column])
	var wide := {}
	for y in 24:
		for x in 2:
			wide[Vector2i(x, y)] = "dock"
	for y in 23:
		var boards := PunyTerrain.deck(wide, Vector2i(0, y)) / PunySheet.OWN_COLUMNS
		assert_eq(PunyTerrain.deck(wide, Vector2i(1, y)) / PunySheet.OWN_COLUMNS, boards, "row %d: the same boards across" % y)
		assert_ne(PunyTerrain.deck(wide, Vector2i(0, y + 1)) / PunySheet.OWN_COLUMNS, boards, "row %d: others under them" % y)


## PIX-235: the web's shapes laid planks along a river; they run from land
## to land, whatever the span's shape.
func test_planks_run_between_the_banks() -> void:
	var tall := _grid(["~~~~", ".BB.", ".BB.", ".BB.", "~~~~"])
	assert_eq(PunyTerrain.span_axis(tall, Vector2i(1, 2)), Vector2i.RIGHT, "taller than wide, still across")
	assert_eq(_deck(tall, Vector2i(1, 2)), [true, 2, 1], "west end, planks either side")
	assert_eq(_deck(tall, Vector2i(2, 2)), [true, 2, 3], "east end")
	var pier := _grid(["=====", "~KKK~", "~KKK~", "~~~~~"])
	assert_eq(PunyTerrain.span_axis(pier, Vector2i(2, 1)), Vector2i.DOWN, "a pier runs out from its bank")
	assert_eq(_deck(pier, Vector2i(2, 1)), [false, 2, 1], "its landing")
	assert_eq(_deck(pier, Vector2i(2, 2)), [false, 2, 3], "its end, out over the water")
	assert_eq(_deck(pier, Vector2i(1, 2)), [false, 1, 3], "its west side open")
	assert_eq(_deck(pier, Vector2i(3, 2)), [false, 3, 3], "and its east")
	var long := _grid(["~~~~~~~~~~~~", "=BBBBBBBBBB=", "~~~~~~~~~~~~"])
	assert_eq(PunyTerrain.span_axis(long, Vector2i(1, 1)), Vector2i.RIGHT, "a span longer than a run's reach")
	assert_eq(PunyTerrain.span_end(long, Vector2i(1, 1), Vector2i.RIGHT), Vector2i(11, 1))


## PIX-236: a dock built out into a river stands in the river, not in a pale
## square of the coast's shallows.
func test_a_dock_stands_in_the_water_around_it() -> void:
	var river := _grid(["=====", "~KKK~", "~KKK~", "~~~~~"])
	assert_eq(PunyTerrain.ground_at(river, Vector2i(2, 1)), "river", "the middle of the village's pier too")
	var coast := _grid(["sss", "SKS", "SKS", "SSS"])
	assert_eq(PunyTerrain.ground_at(coast, Vector2i(1, 2)), "seawater-light", "the coast's over its shallows")
	assert_eq(PunyTerrain.ground_at(coast, Vector2i(1, 0)), "sand")


func test_interiors_are_not_outdoors() -> void:
	assert_false(PunyTerrain.is_outdoor(_grid(["###", "#_#", "#D#"])))
	assert_true(PunyTerrain.is_outdoor(_grid(["#.#"])))


func test_the_tint_mask_marks_ash_and_mire() -> void:
	var grid := {Vector2i(0, 0): "ash", Vector2i(1, 0): "marsh", Vector2i(2, 0): "grass"}
	var mask := PunyTerrain.tint_map(grid, Vector2i(3, 1)).get_image()
	assert_almost_eq(mask.get_pixel(0, 0).r, PunyTerrain.TINTS["ash"].r, 0.01)
	assert_almost_eq(mask.get_pixel(1, 0).g, PunyTerrain.TINTS["marsh"].g, 0.01)
	assert_eq(mask.get_pixel(2, 0).a, 0.0)
	# Under a bridge as under water, or the end of a boardwalk stood on a lawn.
	var walk := PunyTerrain.tint_map({Vector2i(0, 0): "marsh", Vector2i(1, 0): "bridge", Vector2i(2, 0): "water", Vector2i(3, 0): "grass"}, Vector2i(4, 1)).get_image()
	assert_eq(range(4).map(func(x: int) -> String: return PunyTerrain.tone_at(walk, Vector2i(x, 0))), ["mire", "mire", "mire", "none"])
