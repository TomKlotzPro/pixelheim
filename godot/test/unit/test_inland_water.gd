extends GutTest
## Water inland held to the sea (PIX-306): the water mask tells the shaders
## how deep each cell of a river, a pond or a pool lies (blue: cells to its
## bank / 3), what water it is (alpha: its tone by map, whether a bridge
## stands in it, which way it runs) and, on the land by its bank, the tone
## and the land's ground, so region_tint.gdshader can bend the bank off the
## grid and draw the land back where it bends in. The sea keeps its own.


## A river `width` rows deep across a field `length` long, grass above and
## below, a bridge across it at column `bridge` (-1 for none).
func _river(length: int, width: int, bridge := -1) -> Dictionary:
	var grid := {}
	for y in width + 2:
		for x in length:
			var wet := y > 0 and y <= width
			grid[Vector2i(x, y)] = ("bridge" if x == bridge else "water") if wet else "grass"
	return grid


func _mask(grid: Dictionary, size: Vector2i, map_id := "") -> Image:
	return PunyTerrain.water_map(grid, size, map_id).get_image()


func _depth(mask: Image, cell: Vector2i) -> int:
	return roundi(mask.get_pixelv(cell).b * PunyTerrain.DEPTH_CELLS)


## The inland water's shader as written: where its bank lies
## (water_bank.gdshaderinc, the reflections' too) and how it is drawn.
func _shader() -> String:
	return (load("res://shaders/water_bank.gdshaderinc") as ShaderInclude).code + (load("res://shaders/inland_water.gdshaderinc") as ShaderInclude).code


## Every map on disk, and the village as each age leaves it: [its name, the
## map whose water it has, its cells].
func _maps() -> Array:
	var out := []
	for file: String in DirAccess.get_files_at("res://assets/maps"):
		if file.ends_with(".json") and file != "interactables.json":
			var data := MapData.load_from("res://assets/maps/%s" % file)
			out.append([file.get_basename(), data.id, data])
	for tier in range(Town.MAX_TIER + 1):
		out.append(["town@%d" % tier, "town", MapData.load_tiered("town", Town.projects_through(tier), 1)])
	return out


## A `const float` of a shader's, by name.
func _shader_number(code: String, constant: String) -> float:
	var found := RegEx.create_from_string("const float %s = (-?[0-9.]+);" % constant).search(code)
	assert_not_null(found, "the shader has no %s" % constant)
	return found.get_string(1).to_float() if found else NAN


func _code(mask: Image, cell: Vector2i) -> int:
	return roundi(mask.get_pixelv(cell).a * 255.0)


## inland_water.gdshaderinc's `water_in` at `at` (mask pixels), read as its
## sampler reads the mask: between four cells' middles, the edge's carried on.
func _water_in(mask: Image, at: Vector2) -> float:
	var spot := at / PunyTerrain.TILE - Vector2(0.5, 0.5)
	var low := spot.floor()
	var part := spot - low
	var red := 0.0
	var blue := 0.0
	for dy in 2:
		for dx in 2:
			var texel := mask.get_pixelv((Vector2i(low) + Vector2i(dx, dy)).clamp(Vector2i.ZERO, mask.get_size() - Vector2i.ONE))
			var weight := (part.x if dx == 1 else 1.0 - part.x) * (part.y if dy == 1 else 1.0 - part.y)
			red += texel.r * weight
			blue += texel.b * weight
	return maxf(red, blue * 3.0)


## The shader's `in_water` there, away from a bridge and a river's swing: how
## many pixels inside the drawn bank `at` lies (below 0: on the land's side)
## where the bank's wander bends it by `bend`; `lie` its `bank_lie`, `soft`
## the mire's softening (its `water_red`).
func _in_water(mask: Image, at: Vector2, bend: Vector2, lie: float, soft := 0.0) -> float:
	var here := 0.0
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		here += 0.25 * _water_in(mask, at + bend + corner * soft)
	return (here - 0.5) * PunyTerrain.TILE - lie


## Every way a bank's wander can bend it, at its most and not at all.
func _bends(wander: float) -> Array[Vector2]:
	var bends: Array[Vector2] = []
	for y: float in [-1.0, 0.0, 1.0]:
		for x: float in [-1.0, 0.0, 1.0]:
			bends.append(Vector2(x, y) * wander)
	return bends


func test_a_river_deepens_from_its_banks() -> void:
	var mask := _mask(_river(20, 7), Vector2i(20, 9))
	assert_eq(_depth(mask, Vector2i(10, 1)), 1, "by the bank")
	assert_eq(_depth(mask, Vector2i(10, 2)), 2)
	assert_eq(_depth(mask, Vector2i(10, 4)), 3, "deep down the middle")
	assert_eq(_depth(mask, Vector2i(10, 6)), 2)
	assert_eq(_depth(mask, Vector2i(10, 7)), 1, "by the other bank")
	assert_eq(_depth(mask, Vector2i(10, 0)), 0, "the bank itself is dry")
	assert_eq(mask.get_pixel(10, 4).r, 1.0, "and still water to the foam and the reflections")


func test_a_ponds_corner_is_shallow_along_its_diagonal() -> void:
	# A pond three wide: its middle is deep only if no bank lies nearer
	# along a diagonal either.
	var grid := {}
	for y in 7:
		for x in 7:
			grid[Vector2i(x, y)] = "water" if x >= 2 and y >= 2 else "grass"
	var mask := _mask(grid, Vector2i(7, 7))
	assert_eq(_depth(mask, Vector2i(2, 2)), 1, "the corner by the bank")
	assert_eq(_depth(mask, Vector2i(3, 3)), 2, "a bank one cell off along the diagonal")


func test_water_runs_on_past_the_maps_edge() -> void:
	# A river running out of the map's side carries on beyond it, deep as
	# ever, not shallowing to a bank at the edge.
	var mask := _mask(_river(6, 7), Vector2i(6, 9))
	assert_eq(_depth(mask, Vector2i(0, 4)), 3)
	assert_eq(_depth(mask, Vector2i(5, 4)), 3)


func test_each_regions_water_has_its_tone() -> void:
	var grid := _river(12, 3)
	var size := Vector2i(12, 5)
	assert_eq(_code(_mask(grid, size, "overworld"), Vector2i(6, 2)) / PunyTerrain.TONE_BIT, PunyTerrain.WATER_CLEAR, "clear in the Reach")
	assert_eq(_code(_mask(grid, size, "town"), Vector2i(6, 2)) / PunyTerrain.TONE_BIT, PunyTerrain.WATER_CLEAR, "and in the village")
	assert_eq(_code(_mask(grid, size, "mirefen"), Vector2i(6, 2)) / PunyTerrain.TONE_BIT, PunyTerrain.WATER_MIRE, "murk in the mire")
	assert_eq(_code(_mask(grid, size, "deepwood"), Vector2i(6, 2)) / PunyTerrain.TONE_BIT, PunyTerrain.WATER_DEEP, "dark in the wood")
	assert_eq(_code(_mask(grid, size, "frostgate"), Vector2i(6, 2)) / PunyTerrain.TONE_BIT, PunyTerrain.WATER_ICE, "cold in the pass")


func test_rivers_run_along_their_length_and_pools_lie_still() -> void:
	var across := _mask(_river(12, 3), Vector2i(12, 5), "overworld")
	assert_eq(PunyTerrain.FLOWS[_code(across, Vector2i(6, 2)) % PunyTerrain.SPAN_BIT], Vector2i.LEFT, "a river across the map runs west")
	var grid := {}
	for y in 12:
		for x in 5:
			grid[Vector2i(x, y)] = "water" if x >= 1 and x <= 3 else "grass"
	var down := _mask(grid, Vector2i(5, 12), "town")
	assert_eq(PunyTerrain.FLOWS[_code(down, Vector2i(2, 6)) % PunyTerrain.SPAN_BIT], Vector2i.DOWN, "one down it runs south")
	for map_id: String in ["mirefen", "deepwood", "frostgate"]:
		var still := _mask(_river(12, 3), Vector2i(12, 5), map_id)
		assert_eq(_code(still, Vector2i(6, 2)) % PunyTerrain.SPAN_BIT, 0, "%s's water lies still" % map_id)


func test_a_bridge_stands_in_the_water() -> void:
	var mask := _mask(_river(12, 3, 6), Vector2i(12, 5), "overworld")
	assert_ne(_code(mask, Vector2i(6, 2)) & PunyTerrain.SPAN_BIT, 0, "the bridge's cells")
	assert_eq(_code(mask, Vector2i(5, 2)) & PunyTerrain.SPAN_BIT, 0, "the open water beside it")
	assert_eq(_depth(mask, Vector2i(6, 2)), 2, "water runs on under it")


func test_the_land_by_a_bank_carries_the_tone_and_its_ground() -> void:
	var grid := _river(12, 3)
	for x in 12:
		grid[Vector2i(x, 0)] = "path" if x < 6 else "grass"
		grid[Vector2i(x, 4)] = "sand"
	grid[Vector2i(0, 4)] = "mountain"
	var mask := _mask(grid, Vector2i(12, 5), "mirefen")
	var tone := PunyTerrain.WATER_MIRE * PunyTerrain.TONE_BIT
	assert_eq(mask.get_pixel(3, 0).r, 0.0, "the bank stays land to the foam and the reflections")
	assert_eq(_code(mask, Vector2i(3, 0)), tone + PunyTerrain.BANK_GROUNDS["dirt"], "a road by the water: dirt")
	assert_eq(_code(mask, Vector2i(9, 0)), tone + PunyTerrain.BANK_GROUNDS["grass"], "grass")
	assert_eq(_code(mask, Vector2i(6, 4)), tone + PunyTerrain.BANK_GROUNDS["sand"], "a beach: sand")
	assert_eq(_code(mask, Vector2i(0, 4)), tone + PunyTerrain.BANK_GROUNDS["grass"], "the rock's foot: grass, as its top (PIX-431)")


func test_the_ash_and_the_grass_reach_the_river_each_on_its_own_ground() -> void:
	# PIX-437: the shader lays each pixel of the bank by the land cell its
	# tone is read from, so at the Ash's border the two cells must say which
	# is the toned dirt and which the grass.
	var data := MapData.load_by_id("overworld")
	var mask := _mask(data.grid, data.size, "overworld")
	var tint := PunyTerrain.tint_map(data.grid, data.size, data.regions).get_image()
	var tone := PunyTerrain.WATER_CLEAR * PunyTerrain.TONE_BIT
	assert_eq(_code(mask, Vector2i(87, 27)) - tone, PunyTerrain.BANK_GROUNDS["dirt"], "the Ash's last cell: dirt")
	assert_eq(PunyTerrain.tone_at(tint, Vector2i(87, 27)), "tone", "wholly toned")
	assert_eq(_code(mask, Vector2i(88, 27)) - tone, PunyTerrain.BANK_GROUNDS["grass"], "the first of the green: grass")
	assert_eq(PunyTerrain.tone_at(tint, Vector2i(88, 27)), "fringe", "its own dirt alone")
	var shader := _shader()
	assert_string_contains(shader, "tone_read(at)", "the bank's land reads where the tone does")


func test_land_away_from_the_water_and_the_sea_carry_nothing() -> void:
	var grid := _river(12, 3)
	grid[Vector2i(3, 5)] = "grass"
	var mask := _mask(grid, Vector2i(12, 6))
	assert_eq(_code(mask, Vector2i(3, 5)), 0, "two cells from the bank")
	var coast := {}
	for y in 6:
		for x in 6:
			coast[Vector2i(x, y)] = "sea" if y >= 3 else ("shore" if y == 2 else "sand")
	var sea := _mask(coast, Vector2i(6, 6), "saltmere")
	for cell: Vector2i in [Vector2i(3, 1), Vector2i(3, 2), Vector2i(3, 4)]:
		assert_eq(_code(sea, cell), 0, "the sea keeps Shade's depths, tone 0; a straight beach breaks nowhere: %s" % cell)
		assert_eq(sea.get_pixelv(cell).b, 0.0)


## The sea's surf (PIX-532, its blue): white where it breaks on what juts
## into it (a point, the rock's foot, a pier's posts), a lap in a cove.
func test_the_sea_breaks_on_what_juts_into_it() -> void:
	var saltmere := MapData.load_by_id("saltmere")
	var mask := _mask(saltmere.grid, saltmere.size, "saltmere")
	var surf := func(cell: Vector2i) -> float: return mask.get_pixelv(cell).b
	assert_gte(surf.call(Vector2i(5, 26)), PunyTerrain.ROCK_SURF - 0.01, "the west headland's foot")
	for cell: Vector2i in [Vector2i(30, 27), Vector2i(33, 28)]:
		assert_gte(surf.call(cell), PunyTerrain.POST_SURF - 0.01, "round the jetty's posts: %s" % cell)
	assert_gt(surf.call(Vector2i(37, 30)), 0.5, "the point's tip")
	assert_gt(surf.call(Vector2i(36, 30)), 0.3, "its flank")
	assert_lt(surf.call(Vector2i(17, 21)), 0.1, "a cove laps")
	assert_eq(surf.call(Vector2i(20, 31)), 0.0, "the open sea")
	for cell: Vector2i in [Vector2i(31, 27), Vector2i(32, 28)]:
		assert_eq(_code(mask, cell), PunyTerrain.SPAN_BIT, "the jetty spans the sea: its posts, at %s" % cell)
		assert_eq(surf.call(cell), 0.0)
	assert_eq(PunyTerrain.water_near(mask, Vector2i(33, 30), 8), "", "and the sea is still no inland water")
	# region_tint reads a sea over BEACH_SURF as a rock's steep foot, its
	# waterline at the cell's edge: never a beach's, however open.
	for y in saltmere.size.y:
		for x in saltmere.size.x:
			var breaks: float = surf.call(Vector2i(x, y))
			if breaks > PunyTerrain.BEACH_SURF + 0.01:
				assert_almost_eq(breaks, PunyTerrain.ROCK_SURF, 0.01, "steep only by a rock: %s" % Vector2i(x, y))
	# A straight beach with a point a cell out of it, and a rock by the sea.
	var grid := {}
	for y in 9:
		for x in 12:
			grid[Vector2i(x, y)] = "sand" if y < 3 else ("shore" if y == 3 else "sea")
	grid[Vector2i(5, 3)] = "sand"
	grid[Vector2i(11, 3)] = "mountain"
	var coast := _mask(grid, Vector2i(12, 9), "saltmere")
	assert_eq(coast.get_pixel(1, 3).b, 0.0, "a straight beach laps")
	assert_gt(coast.get_pixel(5, 4).b, 0.0, "off the point's tip it breaks")
	assert_gt(coast.get_pixel(4, 4).b, 0.0, "and off its flank")
	assert_almost_eq(coast.get_pixel(10, 3).b, PunyTerrain.ROCK_SURF, 0.01, "white by the rock")


## No inland water lies within two cells of the sea, on any map: the shaders
## read the sea's blue as how hard it breaks and inland water's as how far
## its bank lies, and the mask read smoothly between them would mix the two.
func test_no_inland_water_meets_the_sea() -> void:
	var coasts := 0
	for entry: Array in _maps():
		var data: MapData = entry[2]
		var seas: Array[Vector2i] = []
		var inland: Array[Vector2i] = []
		for cell: Vector2i in data.grid:
			var tile: String = data.grid[cell]
			var ground := PunyTerrain.ground_at(data.grid, cell)
			if tile in ["water", "bridge"] or (tile == "dock" and ground == "river"):
				inland.append(cell)
			elif tile in ["shore", "sea", "deep_sea", "dock"]:
				seas.append(cell)
		coasts += int(not seas.is_empty())
		var nearest := 1 << 20
		for cell: Vector2i in inland:
			for sea: Vector2i in seas:
				nearest = mini(nearest, maxi(absi(cell.x - sea.x), absi(cell.y - sea.y)))
		assert_gt(nearest, 2, "%s: inland water %d cells from the sea" % [entry[0], nearest])
	assert_gt(coasts, 0, "Saltmere's sea among the maps")


func test_a_mask_worked_out_a_row_at_a_time_is_the_whole() -> void:
	# KeptGround works the water out a row a slice beside the hero; the
	# banks it marks on the row below must survive that row's own turn.
	for map_id: String in ["overworld", "town", "mirefen", "deepwood", "saltmere"]:
		var data := MapData.load_by_id(map_id)
		var whole := _mask(data.grid, data.size, map_id)
		var sliced := Image.create(data.size.x, data.size.y, false, Image.FORMAT_RGBA8)
		var above := PackedInt32Array()
		above.resize(data.size.x)
		for y in data.size.y:
			PunyTerrain.water_rows(sliced, data.grid, y, y + 1, above, map_id)
		assert_eq(sliced.get_data(), whole.get_data(), "%s's water, sliced" % map_id)


func test_the_regions_waters_as_drawn() -> void:
	# The Reach's river runs west, the village's comes down from the north
	# and turns west along its south wall, the Deepwood's lake and the
	# Mirefen's pools lie still; every inland cell has its depth.
	var cases := {
		"overworld": [Vector2i(30, 29), "clear west"], "town": [Vector2i(68, 10), "clear south"],
		"deepwood": [Vector2i(10, 9), "deep still"], "mirefen": [Vector2i(20, 6), "mire still"],
	}
	for map_id: String in cases:
		var data := MapData.load_by_id(map_id)
		var mask := _mask(data.grid, data.size, map_id)
		assert_eq(PunyTerrain.water_near(mask, cases[map_id][0], 0), cases[map_id][1], map_id)
		for cell: Vector2i in data.grid:
			if data.grid[cell] in ["water", "bridge"]:
				assert_between(_depth(mask, cell), 1, PunyTerrain.DEPTH_CELLS, "%s %s has a depth" % [map_id, cell])
	var town := MapData.load_by_id("town")
	assert_eq(PunyTerrain.water_near(_mask(town.grid, town.size, "town"), Vector2i(30, 36), 0), "clear west", "the village's river along its south wall")
	var saltmere := MapData.load_by_id("saltmere")
	assert_eq(PunyTerrain.water_near(_mask(saltmere.grid, saltmere.size, "saltmere"), Vector2i(33, 30), 8), "", "Saltmere's sea is the sea")


func test_a_bank_can_be_drawn_inside_its_waters_cells() -> void:
	# The bank is drawn inside the water's cells, by its rim and its wander
	# (PIX-467: what stops the hero is those cells, and a bank drawn out
	# over the land put water under their feet). The shader reads how far in
	# a pixel lies from the mask's blue where its red is whole
	# (inland_water.gdshaderinc's water_in), so a cell deeper than its bank
	# touches no land, not even by a corner; and running or pooled water is
	# three cells thick at the least (the test below; the hole in the ice, a
	# cell thin, bends its own little).
	var shader := _shader()
	assert_string_contains(shader, "return BANK_IN + bank_wander(tone);")
	assert_string_contains(shader, "in_water = (here - 0.5) * CELL + mix(LANDING_IN, -bank_lie(tone), ease);", "the bank is drawn where it lies")
	assert_string_contains(shader, "if (mask_texel(cell).r < 0.5) {\n\t\tin_water = min(in_water,", "and never on a land cell")
	# The shader's sums, done here on its own numbers: a bank lies its lie
	# into its water's cells, give or take its wander.
	var rim := _shader_number(shader, "BANK_IN")
	assert_gte(rim, 1.0, "the bank's wet lip, a pixel, lies inside the water's cells")
	assert_lt(_shader_number(shader, "LANDING_IN"), 0.0, "and under a bridge's planks")
	assert_string_contains(shader, "bend = (smoothstep(0.0, 1.0, mix(slow, quick, BANK_RIPPLES)) - 0.5) * 2.0 * bank_wander(tone);", "a bank bends its wander at the most, so wandered all the way out it is still inside")
	# The river's swing brings a bank no further in than the bank's own
	# wander can, so the hero stops no shorter of the water for it.
	assert_eq(_shader_number(shader, "SWING_CAP"), rim + 2.0 * _shader_number(shader, "BANK_WANDER"))
	# The mirror stands where the sea's does, above the cells' edge, so no
	# water lies above it (reflections.gdshader).
	var mirror := (load("res://shaders/reflections.gdshader") as Shader).code
	assert_gt(_shader_number(mirror, "SPILL"), -rim)
	# And only what was drawn as water mirrors, by the bank's own sums: by
	# its cells and its colour the mire's marsh above the bank mirrored the
	# hero under their feet.
	assert_string_contains(mirror, "#include \"res://shaders/water_bank.gdshaderinc\"")
	assert_string_contains(mirror, "bank_in_water(px, px - mirror_origin * CELL, bank_code, bend, bank_ground) >= 0.0")
	assert_string_contains((load("res://shaders/region_tint.gdshader") as Shader).code, "#include \"res://shaders/water_bank.gdshaderinc\"")
	assert_string_contains(shader, "float in_water = bank_in_water(px, local_px, code, bend, bank_ground);", "as the ground draws it")
	var seen := 0
	for entry: Array in _maps():
		var map_id: String = entry[0]
		var data: MapData = entry[2]
		var mask := _mask(data.grid, data.size, entry[1])
		seen += 1
		for cell: Vector2i in data.grid:
			if data.grid[cell] != "water":
				continue
			var dry := func(step: Vector2i) -> bool: return data.grid.has(cell + step) and not PunyTerrain.is_wet(data.grid[cell + step])
			if _depth(mask, cell) > 1:
				for y in range(-1, 2):
					for x in range(-1, 2):
						assert_false(dry.call(Vector2i(x, y)), "%s %s is deep and touches land" % [map_id, cell])
			# Three cells thick at the least (test_water_is_drawn_between_its_banks),
			# but for the river's head by the Deepwood (PIX-571) and its west end
			# by the Mirefen (PIX-587): each narrows to a point between rock, two
			# cells thick, pale shallows where it gives out, and no one can stand
			# beside it.
			if map_id != "frostgate" and not (map_id == "overworld" and (RIVER_HEAD.has_point(cell) or RIVER_END.has_point(cell))):
				for way: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
					if dry.call(-way):
						assert_false(dry.call(way) or dry.call(way * 2), "%s %s is under three cells thick" % [map_id, cell])
	assert_gt(seen, 30, "every map on disk")


## The cells of the Reach's river head, and of its west end, that lie two
## thick (the test above).
const RIVER_HEAD := Rect2i(91, 29, 3, 2)
const RIVER_END := Rect2i(2, 29, 3, 2)


## The shader's own sums done here on a small mask (`_in_water`, its lines
## held below): where a bank is drawn, and that water is left between two.
## The mask's measure of how far in a pixel lies stops at half a cell unless
## a cell deeper than its bank is beside it, so water two cells thick read 8
## px in right across: clear water came out a pale shallow all foam, the
## mire's (softened, lying 8 in) all marsh that still stopped the hero
## (PIX-467's review: the Mirefen's 2x2 tips, the village stream's 1x2 nubs).
## Three cells thick it has a middle; the maps' rule is in the test above.
func test_water_is_drawn_between_its_banks() -> void:
	var shader := _shader()
	# The twin's lines, as the shader has them.
	assert_string_contains(shader, "return max(texel.r, texel.b * 3.0);")
	assert_string_contains(shader, "float here = water_red(local_px + bend, mire && !landing ? MIRE_SOFT : 0.0);")
	assert_string_contains(shader, "float in_water = (here - 0.5) * CELL + mix(LANDING_IN, -bank_lie(tone), ease);")
	assert_string_contains(shader, "return BANK_IN + bank_wander(tone);")
	assert_string_contains(shader, "if (abs(in_water - lap) < 0.5")
	var rim := _shader_number(shader, "BANK_IN")
	# Past the lip and as far as the foam laps: open water.
	var foam := _shader_number(shader, "LAP_OUT") + _shader_number(shader, "LAP_SWING") + 0.5
	var tile := float(PunyTerrain.TILE)
	var waters := {
		"town": [_shader_number(shader, "BANK_WANDER"), 0.0, 3],
		"mirefen": [_shader_number(shader, "MIRE_WANDER"), _shader_number(shader, "MIRE_SOFT"), 3],
		"frostgate": [_shader_number(shader, "ICE_WANDER"), 0.0, 1],
	}
	for map_id: String in waters:
		var wander: float = waters[map_id][0]
		var soft: float = waters[map_id][1]
		var thick: int = waters[map_id][2]
		var mask := _mask(_river(12, thick), Vector2i(12, thick + 2), map_id)
		var x := 6.5 * tile
		assert_gt(_in_water(mask, Vector2(x, (1.0 + thick * 0.5) * tile), Vector2.ZERO, rim + wander, soft), foam, "%s: open water down the middle, %d thick" % [map_id, thick])
		for bend in _bends(wander):
			var deepest := -INF
			var wide := 0
			for y in (thick + 2) * PunyTerrain.TILE:
				var inside := _in_water(mask, Vector2(x, y + 0.5), bend, rim + wander, soft)
				deepest = maxf(deepest, inside)
				wide += int(inside >= 0.0)
				if y < PunyTerrain.TILE or y >= (thick + 1) * PunyTerrain.TILE:
					assert_lt(inside, 0.0, "%s: no water over the land at %d, bent %s" % [map_id, y, bend])
			assert_gt(deepest, foam, "%s: open water wherever its banks wander (%s)" % [map_id, bend])
			assert_gte(wide, (thick * PunyTerrain.TILE) / 3, "%s: and a third of its cells at the least (%s)" % [map_id, bend])
	# Two cells thick, clear water never gets past its foam and the mire's
	# is no water at all: why the maps keep to three.
	var thin := _mask(_river(12, 2), Vector2i(12, 4), "town")
	assert_lt(_in_water(thin, Vector2(6.5 * tile, 2.0 * tile), Vector2.ZERO, rim + waters["town"][0]), foam)
	thin = _mask(_river(12, 2), Vector2i(12, 4), "mirefen")
	assert_lt(_in_water(thin, Vector2(6.5 * tile, 2.0 * tile), Vector2.ZERO, rim + waters["mirefen"][0], waters["mirefen"][1]), 0.0)
	# A nub a cell out of a stream's bank, three cells long (the village's):
	# its middle cell has open water on the stream's side.
	var grid := {}
	for y in 9:
		for x in 7:
			grid[Vector2i(x, y)] = "water" if x >= 2 and x <= 5 or (x == 1 and y >= 3 and y <= 5) else "grass"
	var nub := _mask(grid, Vector2i(7, 9), "town")
	assert_gt(_in_water(nub, Vector2(2.0 * tile - 1.0, 4.5 * tile), Vector2.ZERO, rim + waters["town"][0]), foam, "a nub's middle")


## A bank's reeds (Scatter's `bank`, PIX-390) stand in their water's first
## cell, which the bank is now drawn inside (PIX-467): off the land's side
## by as far as the bank can lie in from it, less its wet lip, so a reed's
## foot is in the water or on that lip and never on the grass.
func test_a_banks_reeds_stand_in_the_water() -> void:
	var shader := _shader()
	var clear := int(_shader_number(shader, "BANK_IN") + 2.0 * _shader_number(shader, "BANK_WANDER")) - 1
	var sheet := (GroundDetail.tileset().get_source(0) as TileSetAtlasSource).texture.get_image()
	var last := GroundDetail.TILE - 1
	var seen := {}
	for sides in range(1, 16):
		var west := sides & 1 > 0
		var east := sides & 2 > 0
		var north := sides & 4 > 0
		var south := sides & 8 > 0
		# Water is three cells thick (above), so no land lies at both sides.
		if (west and east) or (north and south):
			continue
		for pick in 4:
			var variant := GroundDetail.bank_variant(west, east, north, south, pick)
			assert_gte(variant, GroundDetail.VARIANTS.size(), "a bank's own spot")
			seen[variant] = true
			var tile := GroundDetail.coords("reeds", variant) * GroundDetail.TILE
			# The inked pixels' first and last, across and down.
			var low := Vector2i(GroundDetail.TILE, GroundDetail.TILE)
			var high := Vector2i(-1, -1)
			for y in GroundDetail.TILE:
				for x in GroundDetail.TILE:
					if sheet.get_pixel(tile.x + x, tile.y + y).a > 0.0:
						low = low.min(Vector2i(x, y))
						high = high.max(Vector2i(x, y))
			var where := "%s for land %s" % [GroundDetail.spot(variant), sides]
			assert_eq(high - low, Vector2i(5, 5), "the reeds are drawn whole at %s" % where)
			if west:
				assert_gte(low.x, clear, "off the west bank: %s" % where)
			if east:
				assert_gte(last - high.x, clear, "off the east bank: %s" % where)
			# A reed rises over the bank behind it: its foot stands clear.
			if north:
				assert_gte(high.y, clear, "its foot off the north bank: %s" % where)
			if south:
				assert_gte(last - high.y, clear, "its foot off the south bank: %s" % where)
	assert_gt(seen.size(), 8, "and not one spot for all")
	# Scatter asks for them by the land round the cell, the same every time.
	var grid := _river(40, 2)
	for x in 40:
		for y: int in [1, 2]:
			var variant := Scatter.detail_variant(grid, Vector2i(x, y))
			assert_eq(variant, Scatter.detail_variant(grid, Vector2i(x, y)))
			var spot := GroundDetail.spot(variant)
			assert_true(spot.y >= 6 if y == 1 else spot.y == 0, "by the land's side at %s: %s" % [Vector2i(x, y), spot])
	assert_lt(Scatter.detail_variant({Vector2i.ZERO: "grass"}, Vector2i.ZERO), GroundDetail.VARIANTS.size(), "open ground keeps its own spots")


func test_the_bridges_planks_and_the_ground_read_the_water() -> void:
	# The ground draws the water (water_life) and the planks show it between
	# them (planks); both read the same masks, so a map beside the hero's
	# hands them over too (MapView._toned).
	var shader := (load("res://shaders/region_tint.gdshader") as Shader).code
	assert_string_contains(shader, "inland_water.gdshaderinc")
	assert_string_contains(shader, "uniform bool planks")
	var root := Node2D.new()
	add_child_autofree(root)
	var actors := Node2D.new()
	root.add_child(actors)
	var view := MapView.new(MapData.load_by_id("mirefen"), actors)
	view.plan(view.data.spawn)
	view.build(root)
	assert_eq(view.ground_layer.material.get_shader_parameter("water_life"), true)
	var planks := view._objects_layer.material as ShaderMaterial
	assert_eq(planks.get_shader_parameter("planks"), true)
	assert_eq(planks.get_shader_parameter("strength"), 0.0, "the planks keep their own wood")
	assert_true(planks in view._toned)


## A pile's foam `seconds` into its beat: the shader's foam_up on the sine
## of a beat turning `rate` a second, quiet under `under`.
func _foam_up(seconds: float, rate: float, under: float, ease: float) -> float:
	return smoothstep(under - ease, under + ease, sin(seconds * rate))


## A river's foam eases in and out (PIX-544): a pile's quiet spell was a
## sine cut at a line, so a heap still full or a whole wake went in one
## frame. The shader's own sums done here on its own numbers: each ease
## takes half a second to a second, a 30th of a second never moves a heap's
## rim by half a pixel, and a wake's pixels go one at a time over half a
## second or more (timed from the first gone to the last: its ease alone
## said nothing of its two or three rows, which all went in a quarter of a
## second when its length was cut).
func test_a_piles_foam_eases_in_and_out() -> void:
	var shader := _shader()
	assert_string_contains(shader, "return smoothstep(quiet_under - ease, quiet_under + ease, beat_sine);")
	assert_string_contains(shader, "float up = foam_up(sin(world_time * 0.7 + pace * TAU + 1.3), -0.2, QUIET_EASE);", "a heap's quiet spell")
	assert_string_contains(shader, "float heap = up * (PILE_R * (0.6 + 0.6 * pace) * (0.2 + 0.8 * sin(world_time * (1.6 + 1.4 * pace) + beat * TAU)) + 0.25 * churn + 1.0) - 1.0;", "its rim (heap + 1) drawn in to the pile")
	assert_string_contains(shader, "float up = foam_up(sin(world_time * 0.8 + pace * TAU), 0.2, WAKE_EASE);", "a wake's")
	assert_string_contains(shader, "float reach = WAKE_LONG * (0.7 + 0.3 * pace);")
	assert_string_contains(shader, "float gone = (edge - 1.5 + (off < 0.0 ? 0.25 : 0.75)) / ceil(reach - 1.5);", "each of its pixels its own moment to go")
	assert_string_contains(shader, "if (arm < 0.5 && dash < 0.6 && edge < reach && up > gone) {")
	assert_false(shader.contains("TAU + 1.3) > -0.2") or shader.contains("TAU) > 0.2"), "and neither cut at a line any more")
	# The widest a heap's rim gets: the biggest pile at its swell's top, the
	# churn with it.
	var rim := _shader_number(shader, "PILE_R") * 1.2 + 0.5 + 1.0
	var long := _shader_number(shader, "WAKE_LONG")
	for foam: Array in [["heap", 0.7, -0.2, _shader_number(shader, "QUIET_EASE")], ["wake", 0.8, 0.2, _shader_number(shader, "WAKE_EASE")]]:
		var rate: float = foam[1]
		var under: float = foam[2]
		var ease: float = foam[3]
		assert_almost_eq(_foam_up(asin(under) / rate, rate, under, ease), 0.5, 0.001, "%s: half up where it was cut" % [foam[0]])
		assert_between((asin(under + ease) - asin(under - ease)) / rate, 0.5, 1.0, "%s: seconds to come, and to go" % [foam[0]])
		assert_eq(_foam_up((PI - asin(under - ease)) / rate + 0.01, rate, under, ease), 0.0, "%s: nothing left once it has fallen quiet" % [foam[0]])
		assert_eq(_foam_up((PI - asin(under + ease)) / rate - 0.01, rate, under, ease), 1.0, "%s: whole until it starts to" % [foam[0]])
		if foam[0] == "heap":
			var step := 0.0
			for tick in int(TAU / rate * 30.0):
				step = maxf(step, absf(_foam_up((tick + 1) / 30.0, rate, under, ease) - _foam_up(tick / 30.0, rate, under, ease)) * rim)
			assert_lt(step, 0.5, "pixels a heap's rim moves in a 30th of a second")
			continue
		# A wake's rows stand at 1.5, 2.5 and 3.5 from the face, two pixels
		# each (an arm either side): the shortest wake has two, the longest
		# three. When each goes, as the beat's sine falls from its top.
		for reach: float in [long * 0.7, long]:
			var rows := ceili(reach - 1.5)
			var went: Array[float] = []
			for row in range(rows - 1, -1, -1):
				for side: float in [0.75, 0.25]:
					var gone := (row + side) / rows
					assert_between(gone, 0.01, 0.99, "there when the wake is up, gone when it is quiet")
					var seconds := PI / 2.0 / rate
					while _foam_up(seconds, rate, under, ease) > gone:
						seconds += 1.0 / 600.0
					went.append(seconds)
			assert_between(went[-1] - went[0], 0.5, 1.0, "seconds from a wake's first pixel gone to its last, %d rows" % rows)
			for i in range(1, went.size()):
				assert_gt(went[i] - went[i - 1], 2.0 / 30.0, "and never two in the same 30th of a second, nor in two running")
	# The rest of the river's foam: its grain turns over a pixel at a time,
	# and a still post's ring frays out by a hash a pixel, not the Bayer step.
	assert_string_contains(shader, "float grain = hash(px + vec2(floor(world_time * 1.5 + hash(px + 3.1)) * 7.3, 0.4));")
	assert_string_contains(shader, "if (abs(ring - r) < 0.5 && hash(px + 5.7) > max(r / (RIPPLE + 1.0), 1.0 - (r - 1.0) * 2.0)) {", "and frays in: none at its start, all its share half a pixel out")
