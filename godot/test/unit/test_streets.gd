extends GutTest
## Pixelheim's streets show its age (PIX-307): trodden dirt in the Ashes and
## the Hamlet, gravel from the Village, Upper Street and the gate road
## cobbled in the Town, and in the City every street cobbled, the square and
## the avenue to the gate in sandstone. The square laid by a mason (PIX-522):
## mossy flags in a border course of setts from the Town, the City's inlay
## of basket weave round the fountain and in from its ways. Greyhold's
## courtyard is flagged and its paths cobbled; the Frostgate's road cobbled
## up to its observatory's flagged yard. Paving is only drawn: it covers
## open ground and never touches the grid.

const UPPER_STREET := Vector2i(40, 12)
const GATE_ROAD := Vector2i(40, 5)
const SQUARE := Vector2i(36, 22)
const BY_THE_FOUNTAIN := Vector2i(39, 24)
const OFF_THE_WAYS := Vector2i(36, 25)
const HEARTH_LANE := Vector2i(20, 26)
## The road outside the wall, and the farm track over the river: dirt at
## every age.
const OUTSIDE := Vector2i(40, 0)
const FARM_TRACK := Vector2i(76, 14)


func _town() -> Dictionary:
	return MapData.load_by_id("town").grid


func test_each_age_paves_its_own_streets() -> void:
	var grid := _town()
	var ages := []
	for tier in range(Town.MAX_TIER + 1):
		ages.append(Streets.plan("town", grid, tier))
	assert_true(ages[0].is_empty(), "the Ashes' streets are trodden dirt")
	assert_true(ages[1].is_empty(), "and the Hamlet's")
	assert_eq(ages[2].get(UPPER_STREET), "gravel", "the Village gravels its streets")
	assert_eq(ages[2].get(SQUARE), "gravel", "and its square")
	assert_eq(ages[3].get(UPPER_STREET), "cobbles", "the Town cobbles Upper Street")
	assert_eq(ages[3].get(GATE_ROAD), "cobbles", "and the gate road")
	assert_eq(ages[3].get(SQUARE), "mossy", "its square in mossy flags")
	assert_eq(ages[3].get(BY_THE_FOUNTAIN), "mossy", "up to the fountain")
	assert_eq(ages[4].get(HEARTH_LANE), "cobbles", "the City cobbles every street")
	assert_eq(ages[4].get(SQUARE), "sandstone", "its square in sandstone")
	assert_eq(ages[4].get(GATE_ROAD), "sandstone", "and its avenue to the gate")
	assert_eq(ages[4].get(BY_THE_FOUNTAIN), "basket", "basket weave round the fountain")
	for tier in range(2, Town.MAX_TIER + 1):
		assert_ne(Streets.tiles(ages[tier]), Streets.tiles(ages[tier - 1]), "age %d draws its own paving" % tier)
		for cell: Vector2i in [OUTSIDE, FARM_TRACK]:
			assert_false(ages[tier].has(cell), "%s stays a dirt road at age %d" % [cell, tier])


## The town's traffic wears its busiest paving more with each age (PIX-382
## step 4): Upper Street from the Village, the gate road and the ways down
## to the square from the Town, the square itself in the City, only where
## its folk walk and in scuffs (not ruts); only road that is paved, never a
## side lane, never past the wall.
func test_the_traffic_wears_the_busiest_streets_by_age() -> void:
	var grid := _town()
	var worn := []
	for tier in range(Town.MAX_TIER + 1):
		var paved := Streets.plan("town", grid, tier)
		var cells := Streets.worn("town", grid, paved, tier)
		for cell: Vector2i in cells:
			assert_true(paved.has(cell) and grid[cell] == "path", "age %d: %s is a paved road" % [tier, cell])
		worn.append(cells)
	assert_true(worn[0].is_empty() and worn[1].is_empty(), "dirt wears as a road does")
	assert_true(worn[2].has(UPPER_STREET), "the Village wears Upper Street's gravel")
	assert_false(worn[2].has(GATE_ROAD) or worn[2].has(SQUARE), "only that")
	assert_true(worn[3].has(GATE_ROAD) and worn[3].has(Vector2i(32, 16)) and worn[3].has(Vector2i(48, 16)), "the Town the gate road and the ways down to the square")
	assert_true(worn[4].has(SQUARE), "the City its square")
	assert_true(worn[4][SQUARE] and worn[4][BY_THE_FOUNTAIN], "a square scuffs, round its fountain too")
	assert_false(worn[4][UPPER_STREET] or worn[4][GATE_ROAD], "a street ruts")
	assert_false(worn[4].has(OFF_THE_WAYS), "the square's flags off the ways its folk walk lie as laid")
	var walked := Streets.trodden("town")
	assert_true(walked.has(BY_THE_FOUNTAIN) and walked.has(Vector2i(40, 21)), "the ways its folk walk, worn or not yet (PIX-522's moss keeps off them)")
	assert_false(walked.has(OFF_THE_WAYS))
	assert_false(worn[4].has(HEARTH_LANE), "a side lane keeps its stone")
	for tier in range(3, Town.MAX_TIER + 1):
		assert_gt(worn[tier].size(), worn[tier - 1].size(), "age %d wears more than the one before" % tier)
		for cell: Vector2i in worn[tier - 1]:
			assert_true(worn[tier].has(cell), "age %d keeps %s worn" % [tier, cell])
	# PIX-399: Greyhold's garrison wears its paths from the first, and only them.
	var fort := MapData.load_by_id("greyhold").grid
	for tier in [0, Town.MAX_TIER]:
		var fort_worn := Streets.worn("greyhold", fort, Streets.plan("greyhold", fort, tier), tier)
		assert_true(fort_worn.has(Vector2i(37, 20)) and fort_worn.has(Vector2i(30, 18)), "Greyhold's paths worn at age %d" % tier)
		assert_false(fort_worn.has(Vector2i(33, 20)), "its yard's flags off the paths lie as laid")
		# PIX-593: scuffed as a square's ways are, never rutted (a ruled cross).
		assert_true(fort_worn[Vector2i(37, 20)] and fort_worn[Vector2i(30, 18)], "and worn as a square's ways at age %d" % tier)


## The square laid by a mason (PIX-522): from the Town a border course of
## setts on its outer ring and nowhere else, the flags inside; in the City a
## rosette of basket weave round the fountain and a line of it one cell wide
## from the hall's door, through the border course from the door's step
## (Tom, 2026-12-14: a cell long between the border and the rosette, it was
## an arch in the sandstone; the review: the lines from the sides led
## nowhere, the east one at grass and stalls, the west one lopsided), the
## sandstone between. No brick mat: nothing on the square but its flags, its
## border and its inlay.
func test_the_square_has_a_border_and_an_inlay() -> void:
	var grid := _town()
	var square := Rect2i(32, 20, 17, 9)
	var ring := func(cell: Vector2i) -> bool: return not square.grow(-1).has_point(cell)
	var step := Vector2i(40, 20)
	for tier in range(Town.MAX_TIER + 1):
		var paved := Streets.plan("town", grid, tier)
		for y in range(square.position.y, square.end.y):
			for x in range(square.position.x, square.end.x):
				var cell := Vector2i(x, y)
				if not paved.has(cell) or tier < 3:
					continue
				var look: String = paved[cell]
				if ring.call(cell):
					assert_eq(look, "basket" if tier == 4 and cell == step else "setts", "age %d: the border course at %s" % [tier, cell])
				else:
					assert_has(["mossy", "sandstone", "basket"] if tier == 4 else ["mossy"], look, "age %d: inside the border at %s" % [tier, cell])
		assert_false(paved.values().has("basket") and tier < 4, "age %d lays no inlay before the City" % tier)
	var city := Streets.plan("town", grid, Town.MAX_TIER)
	for cell: Vector2i in [step, Vector2i(40, 21), Vector2i(38, 22), Vector2i(43, 27)]:
		assert_eq(city.get(cell), "basket", "the inlay at %s" % cell)
	for cell: Vector2i in [Vector2i(39, 21), Vector2i(33, 25), Vector2i(33, 27), Vector2i(37, 25)]:
		assert_eq(city.get(cell), "sandstone", "sandstone beside the inlay at %s" % cell)
	for cell: Vector2i in [Vector2i(44, 24), Vector2i(47, 24), Vector2i(33, 26), Vector2i(37, 26)]:
		assert_eq(city.get(cell), "sandstone", "no line east or west: one line, from the hall's door, at %s" % cell)
	# Soft edges: the setts join the cobbled streets and round off against
	# the square's flags; the flags run whole up to them.
	var mouth := Vector2i(32, 26)
	assert_eq(Streets.mask(city, mouth) & 64, 64, "the setts run on into the west street's cobbles")
	assert_eq(Streets.mask(city, mouth) & 4, 0, "and round off against the line in from it")
	assert_eq(Streets.mask(city, Vector2i(33, 22)), Streets.FULL, "the sandstone whole up to the border")
	assert_eq(Streets.mask(city, step), 16, "the line from the hall's door starts at its step, rounded off under the door and against the setts")
	assert_eq(Streets.mask(city, Vector2i(40, 21)), 1 | 16, "and runs on into the rosette below")
	# Laid over the setts (Tom, 2026-12-16): they run straight up to the
	# basket's own edge, so the line's outline is one from the door down.
	assert_eq(Streets.mask(city, step + Vector2i.LEFT) & 4, 4, "the setts run up to the line on its west")
	assert_eq(Streets.mask(city, step + Vector2i.RIGHT) & 64, 64, "and on its east")
	assert_eq(Streets.mask(city, Vector2i(40, 27)) & 16, 0, "the rosette rounds off on the border course at its foot")
	assert_eq(Streets.mask(city, Vector2i(40, 28)) & 1, 1, "which runs straight up to it")


## One edge between any two stones (Tom, 2026-12-16: « un peu moche la
## superposition de brique »): where two looks meet on a cell's side, at
## least one of them runs straight to it, so no two soft edges stack their
## rims and notched corners there (the City's line through the setts and
## its rosette's foot on them did). Every map with streets, at every age.
func test_one_edge_between_two_stones() -> void:
	var sides := {1: 16, 4: 64, 16: 1, 64: 4}
	for map_id: String in ["town", "greyhold", "frostgate"]:
		var grid := MapData.load_by_id(map_id).grid
		for tier in range(Town.MAX_TIER + 1):
			var paved := Streets.plan(map_id, grid, tier)
			for cell: Vector2i in paved:
				for side: int in sides:
					var next: Vector2i = cell + Streets.NEIGHBOURS[side]
					if paved.get(next, paved[cell]) == paved[cell]:
						continue
					var joined: bool = Streets.mask(paved, cell) & side or Streets.mask(paved, next) & sides[side]
					assert_true(joined, "%s age %d: %s's %s and %s's %s both round off on their side" % [map_id, tier, cell, paved[cell], next, paved[next]])


## The fountain stands on its paving, centred (PIX-364). The grid marks one
## cell "well" and the basin is 2x2 from it, so a Village paving round that
## one cell kerbed a one-cell square under the basin's top-left quarter.
## Whatever the square lays under and round it apart from its own paving (a
## hole, the City's rosette) is centred on the basin within an art pixel.
func test_the_fountain_sits_on_its_base() -> void:
	var grid := MapData.load_tiered("town", ["fountain"], 1).grid
	var fountain: Dictionary = PunyProps.plan(grid)["props"].filter(func(p: Dictionary) -> bool: return p["kind"] == "fountain")[0]
	var cell: Vector2i = fountain["cell"]
	var basin := Rect2(Vector2(cell * 16), Vector2.ZERO)
	for piece: Array in fountain["tiles"]:
		basin = basin.merge(Rect2(Vector2((cell + piece[0]) * 16), Vector2(16, 16)))
	var bases := 0
	for tier in range(Town.MAX_TIER + 1):
		var paved := Streets.plan("town", grid, tier)
		var square: String = paved.get(cell + Vector2i(-5, -2), "")
		var base := Rect2()
		for y in range(cell.y - 2, cell.y + 4):
			for x in range(cell.x - 2, cell.x + 4):
				if paved.get(Vector2i(x, y), "") != square:
					var at := Rect2(Vector2(x, y) * 16, Vector2(16, 16))
					base = at if not base.has_area() else base.merge(at)
		if base.has_area():
			bases += 1
			assert_lte(base.get_center().distance_to(basin.get_center()), 1.0, "age %d: the basin on its base (%s, %s)" % [tier, base, basin])
	assert_gt(bases, 0, "the City's rosette at least")


func test_paving_lies_on_open_ground_and_leaves_the_grid_alone() -> void:
	for map_id: String in ["town", "greyhold", "frostgate"]:
		var data := MapData.load_by_id(map_id)
		var before := data.grid.hash()
		for tier in range(Town.MAX_TIER + 1):
			for cell: Vector2i in Streets.plan(map_id, data.grid, tier):
				var tile: String = data.grid[cell]
				assert_true(WorldTiles.is_walkable(tile) or tile in ["well", "lamp", "counter", "crate", "barrel"],
					"%s paves %s at %s, open ground or a prop standing on it" % [map_id, tile, cell])
		assert_eq(data.grid.hash(), before, "%s's grid as it was" % map_id)


func test_greyhold_and_the_frostgate_are_paved_at_any_age() -> void:
	var fort := MapData.load_by_id("greyhold").grid
	var pass_ := MapData.load_by_id("frostgate").grid
	for tier in [0, Town.MAX_TIER]:
		var yard := Streets.plan("greyhold", fort, tier)
		# PIX-593: laid as the Town's square is, at any age.
		assert_eq(yard.get(Vector2i(33, 20)), "mossy", "the courtyard in mossy flags")
		assert_eq(yard.get(Vector2i(37, 20)), "flags", "its ways in the grey flags, worn where they're walked (PIX-399: no sand cross)")
		assert_eq(yard.get(Vector2i(25, 10)), "setts", "a border course inside its walls")
		assert_eq(yard.get(Vector2i(37, 25)), "flags", "the way from the gate runs through the border")
		assert_eq(yard.get(Vector2i(24, 15)), "flags", "its gates' sills flagged")
		assert_false(Streets.trodden("greyhold").has(Vector2i(33, 20)), "grass in the joints off its ways")
		assert_false(yard.has(Vector2i(12, 26)), "the road outside the walls stays dirt")
		var frost := Streets.plan("frostgate", pass_, tier)
		assert_eq(frost.get(Vector2i(27, 14)), "cobbles", "the road to the observatory cobbled")
		assert_eq(frost.get(Vector2i(25, 9)), "flags", "its yard flagged")
	assert_true(Streets.plan("saltmere", MapData.load_by_id("saltmere").grid, Town.MAX_TIER).is_empty(), "a map with no areas paves nothing")


## The pack's edge pieces by which neighbours are paved: alone, along a
## street, at its end, in a corner; a cell paved all round takes a fill.
func test_each_cell_takes_the_piece_for_its_neighbours() -> void:
	var look: Dictionary = Streets.LOOKS["cobbles"]
	var edges: Vector2i = look["edges"]
	var piece := func(at: Vector2i) -> int: return at.y * Streets.COLUMNS + at.x
	var alone := {Vector2i(5, 5): "cobbles"}
	assert_eq(Streets.tile(alone, Vector2i(5, 5)), piece.call(edges + Vector2i(0, 3)), "a cell alone")
	var block := {}
	for y in 3:
		for x in 3:
			block[Vector2i(x, y)] = "cobbles"
	assert_eq(Streets.mask(block, Vector2i(0, 1)), 1 | 2 | 4 | 8 | 16, "the left side's middle")
	assert_eq(Streets.tile(block, Vector2i(0, 1)), piece.call(edges + Vector2i(8, 1)))
	assert_eq(Streets.mask(block, Vector2i(1, 1)), Streets.FULL)
	var fills: Array = look["fill"].map(func(at: Array) -> int: return int(at[1]) * Streets.COLUMNS + int(at[0]))
	assert_has(fills, Streets.tile(block, Vector2i(1, 1)), "the middle paved all round takes a fill")
	# Two looks meet in a straight join: each sees the other as paving.
	block[Vector2i(1, 1)] = "sandstone"
	assert_eq(Streets.mask(block, Vector2i(0, 1)), 1 | 2 | 4 | 8 | 16)


## Every one of the 256 neighbourhoods reduces to a piece the block holds.
func test_every_neighbourhood_has_its_piece() -> void:
	var made := {}
	for tile: int in Streets.pieces():
		made[tile] = true
	for bits in 256:
		var paved := {Vector2i.ZERO: "gravel"}
		for bit: int in Streets.NEIGHBOURS:
			if bits & bit:
				paved[Streets.NEIGHBOURS[bit]] = "gravel"
		var tile := Streets.tile(paved, Vector2i.ZERO)
		assert_true(made.has(tile), "neighbours %d: tile %d is one of the pieces" % [bits, tile])


## Drawn on the town's tileset, so made with it up front (One Reach,
## PIX-269), and the data names only looks there are, on maps there are.
func test_the_pieces_are_made_ahead_and_the_data_is_whole() -> void:
	var town := {}
	for tile: int in PunyTown.pieces():
		town[tile] = true
	for tile: int in Streets.pieces():
		assert_true(town.has(tile), "paving tile %d made with the town's tileset" % tile)
		assert_lt(tile / Streets.COLUMNS, 132, "on the sheet")
	var doc := SaveCodec.parse_json(FileAccess.get_file_as_string(Streets.DATA)) as Dictionary
	for map_id: String in doc:
		var data := MapData.load_by_id(map_id)
		for area: Dictionary in doc[map_id]:
			assert_true(area.has("name") and area.has("ground") and area.has("from"), "%s: %s" % [map_id, area])
			var looks: Array = (area["from"] as Dictionary).values()
			for part: String in ["border", "inlay"]:
				if area.has(part):
					looks.append_array((area[part]["from"] as Dictionary).values())
			for look: String in looks:
				assert_true(Streets.LOOKS.has(look), "%s's %s is a look" % [map_id, look])
			for ground: String in area["ground"]:
				assert_true(WorldTiles.TILE_INFO.has(ground), "%s paves %s, a tile" % [map_id, ground])
			assert_true(area.has("rect") or not area.has("border"), "%s's %s: a border runs round a rect" % [map_id, area["name"]])
			if area.has("rect"):
				var r: Array = area["rect"]
				var rect := Rect2i(int(r[0]), int(r[1]), int(r[2]), int(r[3]))
				assert_true(Rect2i(Vector2i.ZERO, data.size).encloses(rect), "%s's %s inside the map" % [map_id, area["name"]])
				var inlay: Dictionary = area.get("inlay", {})
				for i: Array in inlay.get("rects", []):
					assert_true(rect.encloses(Rect2i(int(i[0]), int(i[1]), int(i[2]), int(i[3]))), "%s's %s: its inlay inside it" % [map_id, area["name"]])
	for look: String in Streets.KERBED:
		assert_true(Streets.LOOKS.has(look))


## No street runs into the water (PIX-390): Tom found the south street's
## kerb right on the river, the grass beside it too, from the Ashes to the
## City. A bank lies between them now, and every map with streets keeps
## one, at every age, the town's ruins standing or every project built.
func test_no_street_runs_into_the_water() -> void:
	var projects := []
	for age: Dictionary in Town.ages():
		for project: Dictionary in age["projects"]:
			projects.append(project["id"])
	for map_id: String in ["town", "greyhold", "frostgate"]:
		for done: Array in [[], projects]:
			var grid := MapData.load_tiered(map_id, done, 1).grid
			for tier in range(Town.MAX_TIER + 1):
				assert_eq(Streets.on_water(grid, Streets.plan(map_id, grid, tier)), [] as Array[Vector2i], "%s at age %d, %d built" % [map_id, tier, done.size()])
	var town := MapData.load_by_id("town")
	for x in range(2, 64):
		assert_eq(town.tile_at(Vector2i(x, 35)), "grass", "the bank below the south street at (%d, 35)" % x)
		assert_eq(town.tile_at(Vector2i(x, 36)), "water", "the river at its foot at (%d, 36)" % x)


## What counts as running into the water: a road or a paved cell with water
## at a side; not a corner, not a bridge's end, not grass.
func test_a_street_on_the_water_is_one_with_water_at_a_side() -> void:
	var grid := {
		Vector2i(0, 0): "path", Vector2i(1, 0): "water",
		Vector2i(0, 1): "well", Vector2i(1, 1): "sea",
		Vector2i(0, 2): "path", Vector2i(1, 2): "bridge",
		Vector2i(0, 3): "path", Vector2i(1, 4): "water",
		Vector2i(0, 5): "grass", Vector2i(1, 5): "water",
	}
	var paved := {Vector2i(0, 1): "sandstone"}
	var found := Streets.on_water(grid, paved)
	found.sort()
	assert_eq(found, [Vector2i(0, 0), Vector2i(0, 1)] as Array[Vector2i])
