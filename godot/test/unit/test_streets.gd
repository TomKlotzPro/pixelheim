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
		assert_ne(ages[tier], ages[tier - 1], "age %d draws its own paving" % tier)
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


## The ground's shader lays the paving (meadow.gdshaderinc) from a map of its
## looks and a sheet of our own stones (tools/hand/ground.py): every look has
## its square of the sheet, its stones no wider than the shader looks for
## them, and each cell says its look, its wear and what lies in its joints.
func test_the_stones_are_drawn_and_the_map_says_where_they_lie() -> void:
	var sheet := (load(Meadow.SHEETS["land_stones"]) as Texture2D).get_image()
	assert_eq(sheet.get_size(), Vector2i(4, 2) * 128)
	for look in Streets.LOOKS.size():
		var stones := 0
		for y in 128:
			for x in 128:
				var texel := sheet.get_pixel(look % 4 * 128 + x, look / 4 * 128 + y)
				assert(texel.r8 / 16 <= 7)
				if texel.r8 >= 16:
					stones += 1
					if maxi(absi(texel.g8 / 8 - 16), absi(texel.b8 / 8 - 16)) >= 16:
						fail_test("%s: a stone's middle out of reach at %d, %d" % [Streets.LOOKS[look], x, y])
		assert_gt(stones, 1000, "%s has stones" % Streets.LOOKS[look])
	var yard := {Vector2i(0, 0): "mossy", Vector2i(1, 0): "mossy", Vector2i(2, 0): "cobbles"}
	var walked := {Vector2i(1, 0): true}
	var map := Streets.laid(yard, Vector2i(4, 1), {Vector2i(2, 0): false}, walked, false).get_image()
	var look_of := func(look: String) -> int: return Streets.LOOKS.find(look) + 1
	assert_eq([map.get_pixel(0, 0).r8, map.get_pixel(0, 0).g8, map.get_pixel(0, 0).b8], [look_of.call("mossy"), 0, 1], "grass in the flags' joints")
	assert_eq(map.get_pixel(1, 0).b8, 0, "but where folk walk")
	assert_eq([map.get_pixel(2, 0).r8, map.get_pixel(2, 0).g8, map.get_pixel(2, 0).b8], [look_of.call("cobbles"), 1, 0], "the street worn")
	assert_eq(map.get_pixel(3, 0).r8, 0, "nothing laid past them")
	var snowed := Streets.laid(yard, Vector2i(4, 1), {}, walked, true).get_image()
	assert_eq([snowed.get_pixel(1, 0).b8, snowed.get_pixel(3, 0).b8], [2, 2], "snow in every joint under the snow, and past them")


## The data names only looks there are, on maps there are.
func test_the_data_is_whole() -> void:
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
