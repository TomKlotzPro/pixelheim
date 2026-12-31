extends GutTest
## Open ground (PIX-305): most of every outdoor screen was one grass tuft
## repeated, snow that tuft whitened, the Mirefen's tone 2px Bayer blobs that
## read as camouflage, and where a region's tone thinned along a road it left
## wandering bands of dither across the ash. Now each cell of the tint mask
## asks for a whole tone, the mire's (its murk and puddles), or the ash's
## over a neighbour's dirt alone; the shader (meadow.gdshaderinc) lays our own
## drifts and tufts and the mire's puddles; Scatter picks small things for
## the grass, the snow and the mire, which GroundDetail draws.


func before_all() -> void:
	KeptGround.forget()


func after_all() -> void:
	KeptGround.forget()


## A grid from rows of letters: a ash, m marsh, . grass, = path, M mountain,
## s snow, ~ water.
static func _grid(rows: Array) -> Dictionary:
	var tiles := {"a": "ash", "m": "marsh", ".": "grass", "=": "path", "M": "mountain", "s": "snow", "~": "water", "f": "forest"}
	var grid := {}
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			grid[Vector2i(x, y)] = tiles[row[x]]
	return grid


static func _mask(grid: Dictionary, size: Vector2i, regions := {}) -> Image:
	return PunyTerrain.tint_map(grid, size, regions).get_image()


func test_each_cell_asks_for_a_whole_tone_and_says_which() -> void:
	var grid := _grid(["am..", "....", "....", "s.=."])
	var regions := {Vector2i(0, 3): "frost", Vector2i(2, 3): "frost", Vector2i(1, 3): "mire"}
	var mask := _mask(grid, Vector2i(4, 4), regions)
	assert_eq(PunyTerrain.tone_at(mask, Vector2i(0, 0)), "tone", "the ash, whole")
	assert_eq(PunyTerrain.tone_at(mask, Vector2i(1, 0)), "mire", "the marsh is the mire's, with its murk and puddles")
	assert_eq(PunyTerrain.tone_at(mask, Vector2i(0, 3)), "tone", "the snow, whole")
	assert_eq(PunyTerrain.tone_at(mask, Vector2i(1, 3)), "mire", "the Mirefen's grass is the mire's own ground")
	assert_almost_eq(mask.get_pixelv(Vector2i(1, 3)).g, PunyTerrain.TINTS["marsh"].g, 0.01)
	assert_almost_eq(mask.get_pixelv(Vector2i(2, 3)).r, PunyTerrain.TINTS["stone"].r, 0.01, "the pass's road is trodden stone")
	assert_eq(PunyTerrain.tone_at(mask, Vector2i(3, 1)), "none", "a meadow is Shade's own green")
	assert_eq(PunyTerrain.tone_at(mask, Vector2i(9, 9)), "none", "off the map")


func test_the_ash_reaches_into_its_neighbours_dirt_alone() -> void:
	# Shade's dirt runs a few pixels past an ash cell in tufts, into the grass
	# and under a cliff's foot: those cells take the ash's tone over their
	# dirt only. A road beside the ash keeps its own colour; a region toned
	# from Shade's grass (snow, the mire) reaches into nothing.
	var grid := _grid(["....=a", ".aa.=a", ".aaM..", "......", "m.....", "s....."])
	var mask := _mask(grid, Vector2i(6, 6), {Vector2i(0, 5): "frost"})
	for cell: Vector2i in [Vector2i(0, 0), Vector2i(3, 1), Vector2i(0, 3), Vector2i(3, 3)]:
		assert_eq(PunyTerrain.tone_at(mask, cell), "fringe", "grass beside the ash at %s" % cell)
		assert_almost_eq(mask.get_pixelv(cell).r, PunyTerrain.TINTS["ash"].r, 0.01, "in the ash's own hue")
	assert_eq(PunyTerrain.tone_at(mask, Vector2i(3, 2)), "fringe", "the cliff standing in the ash")
	assert_eq(PunyTerrain.tone_at(mask, Vector2i(4, 0)), "none", "a road beside the ash stays a road")
	assert_eq(PunyTerrain.tone_at(mask, Vector2i(5, 3)), "none", "two cells out, nothing")
	assert_eq(PunyTerrain.tone_at(mask, Vector2i(1, 4)), "none", "the mire reaches into nothing")
	assert_eq(PunyTerrain.tone_at(mask, Vector2i(1, 5)), "none", "nor does the snow")


func test_the_reach_tones_its_ash_whole_and_leaves_its_roads_their_own() -> void:
	var data := MapData.load_by_id("overworld")
	var mask := _mask(data.grid, data.size, data.regions)
	for cell: Vector2i in data.grid:
		match data.grid[cell]:
			"ash":
				assert_eq(PunyTerrain.tone_at(mask, cell), "tone", "ash at %s" % cell)
			"path":
				assert_eq(PunyTerrain.tone_at(mask, cell), "none", "the road at %s, no band of the ash's tone along it" % cell)
	var mire := MapData.load_by_id("mirefen")
	var bog := _mask(mire.grid, mire.size, mire.regions)
	for cell: Vector2i in mire.grid:
		if mire.grid[cell] in ["grass", "marsh"] and mire.regions.get(cell, "") == "mire":
			assert_eq(PunyTerrain.tone_at(bog, cell), "mire", "the Mirefen's ground at %s is all the mire's" % cell)


func test_small_things_grow_by_region_where_no_decor_does() -> void:
	var fields := {}
	for y in 120:
		for x in 120:
			fields[Vector2i(x, y)] = "grass"
	for tile: String in Scatter.DETAIL:
		var grid := {}
		for cell: Vector2i in fields:
			grid[cell] = tile
		var grown := 0
		var lying := 0
		var open := 0
		for cell: Vector2i in grid:
			var kind := Scatter.detail(grid, cell)
			if Scatter.choice(grid, cell) != "":
				assert_eq(kind, "", "nothing small under %s's decor at %s" % [tile, cell])
				continue
			open += 1
			if kind != "":
				grown += 1
				lying += int(GroundDetail.LIES.has(kind))
				assert_has(Scatter.DETAIL[tile][1], kind)
				assert_eq(Scatter.detail(grid, cell), kind, "the same every time")
		var share := grown * 100.0 / open
		assert_almost_eq(share, float(Scatter.DETAIL[tile][0]), 1.5, "%s grows small things in about %d%% of its open cells" % [tile, Scatter.DETAIL[tile][0]])
		# The meadow and the grove round a lamp (PIX-323) are a few cells
		# each, in flower on purpose; the reeds a line along a bank (PIX-390),
		# the marram a line along a beach's edge (PIX-543), the fen's reeds
		# a marsh patch's forty cells (PIX-571), its rim the drier ones of them,
		# and a ruin's floor the woods are taking back.
		if tile not in ["meadow", "grove", "bank", "dune", "fen", "fen_rim", "court"]:
			# The mire's moss and puddles lie in its ground, as many again.
			var stands := (grown - lying) * 100.0 / open
			assert_between(stands, 6.0, 14.0, "%s: denser than the field's old 3%%, never a carpet" % tile)
			assert_lt(share - stands, 16.0, "%s: ground still, between its puddles" % tile)
	assert_eq(Scatter.detail({Vector2i.ZERO: "path"}, Vector2i.ZERO), "", "nothing on a road")
	assert_eq(Scatter.detail({Vector2i.ZERO: "forest"}, Vector2i.ZERO), "", "nor under the trees")


## PIX-543: Saltmere's sand met its grass and its road on the cells' own
## straight lines. Marram grows on the sand's first cell by them, on any of
## its eight sides, and on the grass's last by the sand, each tuft against
## the line; nowhere out on the open beach.
func test_marram_grows_where_the_sand_meets_the_grass() -> void:
	var grid := {}
	for y in 40:
		for x in 40:
			grid[Vector2i(x, y)] = "grass" if x < 20 else "sand"
	var edge := 0
	for y in 40:
		edge += int(Scatter.detail(grid, Vector2i(20, y)) != "")
		assert_eq(GroundDetail.spot(Scatter.detail_variant(grid, Vector2i(20, y))).x, 0, "against the grass west of it, over the line")
		for x in range(21, 40):
			assert_eq(Scatter.detail(grid, Vector2i(x, y)), "", "none out on the open beach")
	assert_between(edge, 22, 38, "most of the edge's cells, not every one")
	var grassy := 0
	for y in 40:
		if Scatter.choice(grid, Vector2i(19, y)) == "" and Scatter.detail(grid, Vector2i(19, y)) != "":
			grassy += 1
			assert_gte(GroundDetail.spot(Scatter.detail_variant(grid, Vector2i(19, y))).x, 8, "the grass's own out over the sand east of it")
	assert_gt(grassy, 20, "and on the grass's side of the line")
	var under := {Vector2i(3, 3): "sand", Vector2i(3, 2): "path", Vector2i(4, 3): "sand"}
	assert_eq(GroundDetail.spot(Scatter.detail_variant(under, Vector2i(3, 3))).y, 0, "and against a road north of it")
	for beside: String in Scatter.DUNES:
		var grown := 0
		for n in 50:
			var cell := Vector2i(n * 3, 7)
			grown += int(Scatter.detail({cell: "sand", cell + Vector2i(-1, 1): beside}, cell) != "")
		assert_gt(grown, 15, "by %s too, across a corner" % beside)
	assert_eq(Scatter.detail({Vector2i.ZERO: "sand", Vector2i.RIGHT: "shore"}, Vector2i.ZERO), "", "none by the water alone")


func test_the_mires_grass_grows_the_mires_small_things() -> void:
	var kinds := {}
	for y in 60:
		for x in 60:
			var grid := {Vector2i(x, y): "grass"}
			var kind := Scatter.detail(grid, Vector2i(x, y), "mire")
			if kind != "":
				kinds[kind] = true
	for kind: String in kinds:
		assert_has(Scatter.DETAIL["marsh"][1], kind, "reeds and sedge in the mire, no meadow flowers")


func test_every_small_thing_is_drawn_whole_in_its_cell() -> void:
	for tile: String in Scatter.DETAIL:
		for kind: String in Scatter.DETAIL[tile][1]:
			assert_has(GroundDetail.kinds(), kind, "%s's %s is drawn" % [tile, kind])
	var seen := {}
	for kind: String in GroundDetail.DRAWINGS:
		for drawing: Array in GroundDetail.DRAWINGS[kind]:
			for line: String in drawing:
				for ink in line:
					assert_true(ink == "." or GroundDetail.INKS.has(ink), "%s's %s is one of the paintbox's" % [kind, ink])
			for spot: Vector2i in GroundDetail.VARIANTS:
				assert_lte(spot.y + drawing.size(), GroundDetail.TILE, "%s fits its cell at %s" % [kind, spot])
				for line: String in drawing:
					assert_lte(spot.x + line.length(), GroundDetail.TILE, "%s fits its cell at %s" % [kind, spot])
		for variant in GroundDetail.VARIANTS.size():
			var at := GroundDetail.coords(kind, variant)
			assert_false(seen.has(at), "a tile of its own")
			seen[at] = true
	for kind: String in GroundDetail.LIES:
		for piece: String in GroundDetail.LIES[kind]:
			var drawn := WorldArt.size("nature", piece) - Vector2i.ONE * GroundDetail.CLEAR * 2
			assert_true(drawn.x <= GroundDetail.TILE and drawn.y <= GroundDetail.TILE, "%s fits its cell (%s)" % [piece, drawn])
	var source := GroundDetail.tileset().get_source(0) as TileSetAtlasSource
	for at: Vector2i in seen:
		assert_true(source.has_tile(at), "made with the tileset, never later (One Reach)")


func test_a_drawn_map_lays_its_small_things_where_nothing_stands() -> void:
	for map_id: String in ["overworld", "mirefen", "frostgate", "town"]:
		var root := Node2D.new()
		add_child_autofree(root)
		var standing := Node2D.new()
		root.add_child(standing)
		var data := MapData.load_tiered(map_id, [], 0) if map_id == "town" else MapData.load_by_id(map_id)
		var view := MapView.new(data, standing)
		view.plan(data.spawn)
		view.build(root)
		var grown := 0
		for layer: TileMapLayer in [view.detail_layer, view.growing_layer]:
			for cell: Vector2i in layer.get_used_cells():
				if view.outdoor_props["flat"].has(cell):
					continue
				grown += 1
				assert_false(view.bare.has(cell), "%s: nothing small where something stands at %s" % [map_id, cell])
				assert_eq(layer.get_cell_atlas_coords(cell), view.kept.details[cell], "%s: as Scatter picked" % map_id)
		assert_gt(grown, 40, "%s grows small things" % map_id)


func test_rooms_and_dungeons_grow_no_small_things() -> void:
	for map_id: String in ["town_inn", "seacave", "shafts"]:
		var root := Node2D.new()
		add_child_autofree(root)
		var standing := Node2D.new()
		root.add_child(standing)
		var data := MapData.load_by_id(map_id)
		var view := MapView.new(data, standing)
		view.plan(data.spawn)
		view.build(root)
		assert_true(view.detail_layer == null or view.detail_layer.get_used_cells().is_empty(), "%s grows none" % map_id)


## Reeds at the foot of a grassy bank (PIX-390): the river's shallows by
## grass grow them in about Scatter's share, the same every time; water
## with no grass at a side, none (by a road, in the sea).
func test_the_river_grows_reeds_at_the_foot_of_its_banks() -> void:
	var grid := {}
	for x in 400:
		grid[Vector2i(x, 0)] = "grass"
		grid[Vector2i(x, 1)] = "water"
		grid[Vector2i(x, 2)] = "water"
		grid[Vector2i(x, 3)] = "path"
		grid[Vector2i(x, 4)] = "sea"
		grid[Vector2i(x, 5)] = "grass"
	var reeds := 0
	var stands := {}  # how many a stand's cells hold -> how many hold that many
	for x in 400:
		var kind := Scatter.detail(grid, Vector2i(x, 1))
		assert_true(kind in ["", "reeds"], "reeds or nothing in the shallows")
		assert_eq(Scatter.detail(grid, Vector2i(x, 1)), kind, "the same every time")
		reeds += 1 if kind == "reeds" else 0
		if x % Scatter.STAND == 0:
			var held := range(x, x + Scatter.STAND).filter(func(at: int) -> bool: return Scatter.detail(grid, Vector2i(at, 1)) == "reeds").size()
			stands[held] = stands.get(held, 0) + 1
		for y: int in [2, 4]:
			assert_eq(Scatter.detail(grid, Vector2i(x, y)), "", "none by a road, nor in the sea")
	assert_almost_eq(reeds / 4.0, float(Scatter.DETAIL["bank"][0]), 6.0, "about %d%% of the bank's shallows" % Scatter.DETAIL["bank"][0])
	assert_gt(stands.get(0, 0) + stands.get(Scatter.STAND, 0), 40, "in stands, with open water between: %s" % stands)
	var town := MapData.load_by_id("town")
	var along := 0
	for x in range(2, 64):
		along += 1 if Scatter.detail(town.grid, Vector2i(x, 36)) == "reeds" else 0
	assert_between(along, 15, 45, "reeds along the town's bank below the south street")


## PIX-571: the Reach's two marsh patches, toned cell by cell, were flat dark
## stains with a stair for an outline. On a map whose marsh lies in patches
## the shader reads the mask's mire as one smooth field and ends it on a
## shore of its own, by the mask's own hue and alpha; and reeds stand thick
## in a patch, as they do nowhere in the Mirefen.
func test_a_marsh_patch_on_the_reach_has_a_shore_and_reeds_of_its_own() -> void:
	var shader := FileAccess.get_file_as_string("res://shaders/region_tint.gdshaderinc")
	var tint: Color = PunyTerrain.TINTS["marsh"]
	assert_string_contains(shader, "const vec3 MIRE_TINT = vec3(%.2f, %.2f, %.2f);" % [tint.r, tint.g, tint.b])
	assert_string_contains(shader, "const float MIRE_ALPHA = %.2f;" % PunyTerrain.KIND_MIRE)
	assert_string_contains(shader, "float fen = mire_patches && !white ? fen_depth(world_pos) : -1.0;")
	assert_has(PunyTerrain.MIRE_PATCHES, "overworld")
	assert_does_not_have(PunyTerrain.MIRE_PATCHES, "mirefen", "the Mirefen is mire from end to end")
	var reach := MapData.load_by_id("overworld")
	var marsh := 0
	var reeds := 0
	for cell: Vector2i in reach.grid:
		if reach.grid[cell] != "marsh":
			continue
		assert_eq(reach.region_at(cell), Scatter.FEN_REGION, "a patch lies in the Reach's marsh region at %s" % cell)
		marsh += 1
		reeds += int(Scatter.detail(reach.grid, cell, reach.region_at(cell)) in ["reeds", "sedge"])
	assert_gt(reeds * 100 / marsh, 25, "reeds and sedge in a patch's cells")
	var mire := MapData.load_by_id("mirefen")
	for cell: Vector2i in mire.grid:
		assert_ne(mire.region_at(cell), Scatter.FEN_REGION, "no fen in the Mirefen")
