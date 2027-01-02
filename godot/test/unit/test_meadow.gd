extends GutTest
## The open country's grass (Meadow): the land pushes it tall by the trees
## and the water, short on a road, and feet tread it bare at a pack's home
## and along a trail; and the shader reads its sheets as they are drawn.


## What a map's land does at the middle of each of `cells`: [how much
## taller, how thick].
static func _pushes(map_id: String, cells: Array) -> Array:
	var map := MapData.load_by_id(map_id)
	var kept := KeptGround.of(map, map.grid, MapView.EDGE_PAD)
	var image := kept.meadow_image
	assert(image.get_size() == (map.size + Vector2i.ONE * 2 * kept._ring) * Meadow.FINE)
	return cells.map(func(cell: Vector2i) -> Array:
		var at := image.get_pixelv(Vector2i((Vector2(cell) + Vector2.ONE * (kept._ring + 0.5)) * Meadow.FINE))
		return [at.r * 2.0 - 1.0, at.g * 2.0])


func test_the_land_pushes_the_grass() -> void:
	var camps: Array = Bestiary.spawns_on("overworld").filter(func(spawn: Dictionary) -> bool: return int(spawn["y"]) > 33 and not Packs.of_the_night(spawn))
	var homes: Array = camps.map(func(spawn: Dictionary) -> Vector2i: return Vector2i(int(spawn["x"]), int(spawn["y"])))
	assert_gt(homes.size(), 4)
	var pushes := _pushes("overworld", [Vector2i(75, 36), Vector2i(48, 38)] + homes)
	assert_gt(pushes[0][0], 0.2, "tall in the wood")
	assert_gt(pushes[0][1], 1.3, "and thick")
	assert_lt(pushes[1][0], -0.1, "short on the road")
	assert_lt(pushes[1][1], 0.6, "and thin")
	for i in homes.size():
		assert_lt(pushes[i + 2][0], -0.3, "trodden at %s" % homes[i])
		assert_lt(pushes[i + 2][1], 0.3, "with no tuft standing")


func test_the_trails_are_worn_from_end_to_end() -> void:
	for map_id: String in Meadow.TRAILS:
		for trail: Array in Meadow.TRAILS[map_id]:
			var bends := trail.slice(1, -1)
			var pushes := _pushes(map_id, bends)
			for i in bends.size():
				assert_lt(pushes[i][0], -0.2, "%s: worn at %s" % [map_id, bends[i]])


## The land's sheets (tools/hand/ground.py) hold what the shader counts on: a
## row of inks a country, then the marks', the stones', each paving's, the
## moss's, what burnt, and the year's grass and leaves.
func test_the_shader_reads_the_sheets_as_they_are_drawn() -> void:
	var shader := FileAccess.get_file_as_string("res://shaders/meadow.gdshaderinc")
	for sheet: String in Meadow.SHEETS:
		assert_string_contains(shader, "uniform sampler2D %s" % sheet)
	var rows := (load(Meadow.SHEETS["land_sheet"]) as Texture2D).get_height() - Meadow.INKS_ROW
	assert_string_contains(shader, "const int STONES_ROW = %d;" % Meadow.STONES_ROW)
	assert_string_contains(shader, "const int INKS_ROW = %d;" % Meadow.INKS_ROW)
	assert_string_contains(shader, "const int LAND_PAVED = %d;" % (rows - 8 - Streets.LOOKS.size()))
	for i in 8:
		assert_string_contains(shader, "const int LAND_%s = %d;" % [["MOSS", "STUBBLE", "CHAR", "SPRING", "AUTUMN", "WINTERED", "LEAVES", "CRAG"][i], rows - 8 + i])
	assert_string_contains(shader, "const int SOIL_LOOK = %d;" % (Streets.LOOKS.find("soil") + 1))


## The rock that walls the maps and the rivers' banks (tools/hand/crags.py) lie
## in the sheet's corner, where their shaders read them: no gap along them.
func test_the_rock_and_the_banks_lie_where_their_shaders_look() -> void:
	var rock := FileAccess.get_file_as_string("res://shaders/cliffs.gdshaderinc")
	assert_string_contains(rock, "const ivec2 CRAGS = ivec2(512, 256);")
	assert_string_contains(rock, "const int CRAG_FOOT = 18;")
	var water := FileAccess.get_file_as_string("res://shaders/inland_water.gdshaderinc")
	assert_string_contains(water, "const int BANK_ROW = 52;")
	assert_string_contains(water, "const int VERGE_ROW = 24;")
	var sheet := (load(Meadow.SHEETS["land_sheet"]) as Texture2D).get_image()
	if sheet.is_compressed():
		sheet.decompress()
	var code := func(x: int, row: int, channel: int) -> int: return roundi(sheet.get_pixel(512 + x, 256 + row)[channel] * 255.0) / 16
	var bare := [0, 0, 0]
	for x in 768:
		bare[0] += int(code.call(x % 256, 17, x / 256) not in range(1, 8))
		bare[1] += int(code.call(x % 256, 52, x / 256) not in range(1, 14))
	for x in 512:
		bare[2] += int(code.call(x % 256, 24, 1 + x / 256) == 0)
	assert_eq(bare, [0, 0, 0], "stone a pixel over the rock's foot, turf or earth under the far bank's edge, grass or its dark along the near one")


## The snow's crests lie in the shapes' alpha: never so low that Godot's
## import bleeds the colours under them (its alpha border, below 20 of 255),
## and with a lit side and a shaded one.
func test_the_snow_lies_in_drifts() -> void:
	var sheet := (load(Meadow.SHEETS["land_shapes"]) as Texture2D).get_image()
	if sheet.is_compressed():
		sheet.decompress()
	var low := 1.0
	var high := 0.0
	for y in sheet.get_height():
		for x in sheet.get_width():
			var crest := sheet.get_pixel(x, y).a
			low = minf(low, crest)
			high = maxf(high, crest)
	assert_gt(low, 20.0 / 255.0)
	assert_gt(high - low, 0.7, "crests and hollows")
