extends GutTest
## Pixelheim's streets show its age (PIX-307): trodden dirt in the Ashes and
## the Hamlet, gravel from the Village, Upper Street and the gate road
## cobbled in the Town, and in the City every street cobbled, the square and
## the avenue to the gate in sandstone. The square is one floor painted
## whole, its rings opening out from the fountain. Greyhold's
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
	assert_eq(ages[4].get(BY_THE_FOUNTAIN), "sandstone", "up to the fountain")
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


## The square is one floor painted whole (tools/hand/square.py): no frame, no
## mat, no line of another stone (Tom: "ugly", boxes in boxes). Its picture
## lies over all of the square and out into every way that comes to it, so
## no street stops on a ruled line, and the stones the shader lays leave its
## cells to it. Before the Village it is bare earth, with what the fire and
## the feet left on it, and no stone.
func test_the_square_is_one_painted_floor() -> void:
	var grid := _town()
	var square := Rect2i(31, 20, 19, 13)
	for tier in range(Town.MAX_TIER + 1):
		var floor_: Dictionary = Streets.floor_of("town", tier)
		assert_eq(floor_["rect"], square, "age %d: the square's cells are its own" % tier)
		var paved := Streets.plan("town", grid, tier)
		var looks := {}
		for cell: Vector2i in paved:
			if square.has_point(cell):
				looks[paved[cell]] = true
		assert_eq(looks.size(), 0 if tier < 2 else 1, "age %d: one paving, no border and no inlay" % tier)
		var picture := (load(floor_["art"]) as Texture2D).get_image()
		var over := Rect2i(floor_["at"], picture.get_size() / 16)
		assert_true(over.encloses(square.grow(1)), "age %d: it runs out past the square" % tier)
		# The avenue, the west lane and the two streets down to it: its flags
		# run into each from the Town (the Village only rings its well site).
		for mouth: Rect2i in [Rect2i(39, 32, 3, 1), Rect2i(31, 26, 1, 2), Rect2i(31, 19, 3, 1), Rect2i(47, 19, 3, 1)]:
			assert_eq(paved.has(mouth.get_center()), tier >= 2, "age %d: a way meets it at %s" % [tier, mouth])
			var stones := picture.get_region(Rect2i((mouth.position - over.position) * 16, mouth.size * 16))
			assert_true(tier < 3 or stones.get_used_rect().has_area(), "age %d: its flags run into the way at %s" % [tier, mouth])
		# Bare earth has no edge of its own: past the ways the turf is the ground's.
		for i in over.get_area() if tier < 2 else 0:
			var cell := over.position + Vector2i(i % over.size.x, i / over.size.x)
			var middle := picture.get_region(Rect2i((cell - over.position) * 16 + Vector2i(6, 6), Vector2i(4, 4)))
			assert_true(grid[cell] == "path" or not middle.get_used_rect().has_area(), "age %d: no earth nor rut lies on what grows at %s" % [tier, cell])


## The fountain stands at the heart of the rings (PIX-364: a kerb once lay
## under a quarter of its basin): the picture's middle is the steps'.
func test_the_fountain_sits_at_the_heart_of_the_rings() -> void:
	var grid := MapData.load_tiered("town", ["fountain"], 1).grid
	var fountain: Dictionary = MapProps.plan(grid)["props"].filter(func(p: Dictionary) -> bool: return p["kind"] == "fountain")[0]
	var steps := Rect2(Vector2(fountain["cell"] * 16), Vector2(16, 16))
	for covered: Vector2i in fountain["covers"]:
		steps = steps.merge(Rect2(Vector2(covered * 16), Vector2(16, 16)))
	for tier in range(2, Town.MAX_TIER + 1):
		var floor_: Dictionary = Streets.floor_of("town", tier)
		var rings := Rect2(Vector2(floor_["at"] * 16), (load(floor_["art"]) as Texture2D).get_size())
		assert_lte(rings.get_center().distance_to(steps.get_center()), 1.0, "age %d: the steps in the middle of the rings" % tier)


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
		for cell: Vector2i in [Vector2i(33, 20), Vector2i(25, 10), Vector2i(37, 20), Vector2i(37, 25)]:
			assert_eq(yard.get(cell), "setts", "the courtyard in one stone, its ways too (PIX-399, PIX-593: no cross ruled over it)")
		assert_eq(yard.get(Vector2i(24, 15)), "setts", "and so its ways out: a flag as large as the gateway lay in it as a bare board")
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
	var sheet := (load(Meadow.SHEETS["land_sheet"]) as Texture2D).get_image()
	assert_eq(sheet.get_size().x, 6 * 128)
	for look in Streets.LOOKS.size():
		var stones := 0
		for y in 128:
			for x in 128:
				var texel := sheet.get_pixel(look % 4 * 128 + x, Meadow.STONES_ROW + look / 4 * 128 + y)
				assert(texel.r8 / 16 <= 7)
				if texel.r8 >= 16:
					stones += 1
					if maxi(absi(texel.g8 / 8 - 16), absi(texel.b8 / 8 - 16)) >= 16:
						fail_test("%s: a stone's middle out of reach at %d, %d" % [Streets.LOOKS[look], x, y])
		assert_gt(stones, 1000, "%s has stones" % Streets.LOOKS[look])
	var yard := {Vector2i(0, 0): "mossy", Vector2i(1, 0): "mossy", Vector2i(2, 0): "cobbles"}
	var walked := {Vector2i(1, 0): true}
	var map := Streets.laid(yard, Vector2i(4, 1), {Vector2i(2, 0): false}, walked, false)
	var look_of := func(look: String) -> int: return Streets.LOOKS.find(look) + 1
	assert_eq([map.get_pixel(0, 0).r8, map.get_pixel(0, 0).g8, map.get_pixel(0, 0).b8], [look_of.call("mossy"), 0, 1], "grass in the flags' joints")
	assert_eq([map.get_pixel(1, 0).g8, map.get_pixel(1, 0).b8], [1, 0], "but where folk walk, which wears it")
	assert_eq(Streets.laid(yard, Vector2i(4, 1), {Vector2i(1, 0): true}, walked, false).get_pixel(1, 0).g8, 2, "the middle of their way most")
	assert_eq([map.get_pixel(2, 0).r8, map.get_pixel(2, 0).g8, map.get_pixel(2, 0).b8], [look_of.call("cobbles"), 1, 0], "the street worn")
	assert_eq(map.get_pixel(3, 0).r8, 0, "nothing laid past them")
	# A wall's end by a way through it stands on the paving; along its side the
	# paving breaks up, as by any open land.
	var fort := MapData.load_by_id("greyhold")
	var fort_map := Streets.laid(Streets.plan("greyhold", fort.grid, 0), fort.size, {}, {}, false, fort.grid)
	assert_eq([fort_map.get_pixel(24, 17).g8, fort_map.get_pixel(24, 18).g8], [0, 1], "no lawn at the foot of a gate's wall")
	var snowed := Streets.laid(yard, Vector2i(4, 1), {}, walked, true)
	assert_eq([snowed.get_pixel(1, 0).b8, snowed.get_pixel(3, 0).b8], [2, 2], "snow in every joint under the snow, and past them")


## The data names only looks there are, on maps there are.
func test_the_data_is_whole() -> void:
	var doc := SaveCodec.parse_json(FileAccess.get_file_as_string(Streets.DATA)) as Dictionary
	for map_id: String in doc:
		var data := MapData.load_by_id(map_id)
		for area: Dictionary in doc[map_id]:
			assert_true(area.has("name") and area.has("ground") and area.has("from"), "%s: %s" % [map_id, area])
			assert_true(not area.has("work") or not Royal.work(area["work"]).is_empty() or area["work"] == Town.BANK, "%s is a work of the crown's, or the bank" % area.get("work", ""))
			for look: String in (area["from"] as Dictionary).values():
				assert_true(Streets.LOOKS.has(look), "%s's %s is a look" % [map_id, look])
			for ground: String in area["ground"]:
				assert_true(WorldTiles.TILE_INFO.has(ground), "%s paves %s, a tile" % [map_id, ground])
			if area.has("rect"):
				var r: Array = area["rect"]
				var rect := Rect2i(int(r[0]), int(r[1]), int(r[2]), int(r[3]))
				assert_true(Rect2i(Vector2i.ZERO, data.size).encloses(rect), "%s's %s inside the map" % [map_id, area["name"]])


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
		var bridged := x in [53, 54]
		assert_eq(town.tile_at(Vector2i(x, 35)), "path" if bridged else "grass", "the bank below the south street at (%d, 35)" % x)
		assert_eq(town.tile_at(Vector2i(x, 36)), "bridge" if bridged else "water", "the river at its foot at (%d, 36), but for the far meadow's bridge" % x)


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
