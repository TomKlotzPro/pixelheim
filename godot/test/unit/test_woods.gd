extends GutTest
## The woods and the ridges (PIX-309). Tom's audit: every ridge a straight
## planter of identical pines, the Deepwood an orchard of evenly spaced
## single trees, Saltmere's sea ending at the map's south edge in a pine
## hedge, and green pines against the Frostgate's snow at its pass. The
## Deepwood grows in clumps now, glades and thickets, trees of mixed sizes
## and kinds by region with undergrowth between them and the ground darker
## under them, the sun coming down into its glades; a ridge's pines and
## rocks stand out on its rim; the sea runs on past Saltmere's edges; the
## Reach's pines whiten toward the Frostgate. None of it blocks.


func before_all() -> void:
	KeptGround.forget()


func after_all() -> void:
	KeptGround.forget()


static func _forest(map: MapData) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for cell: Vector2i in map.grid:
		if map.grid[cell] == "forest":
			out.append(cell)
	return out


func test_the_deepwood_grows_in_clumps_glades_and_thickets() -> void:
	var map := MapData.load_by_id("deepwood")
	var forest := _forest(map)
	assert_gt(forest.size(), 1000, "the Deepwood is a forest")
	var counts := {}
	var looks := {}
	var sizes := {}
	for cell: Vector2i in forest:
		var pieces := Woods.pieces("forest", cell, Scatter.choice(map.grid, cell), Woods.look_at(map, cell))
		counts[pieces.size()] = int(counts.get(pieces.size(), 0)) + 1
		for piece: Dictionary in pieces:
			looks[piece["rect"]] = true
			sizes[(piece["rect"] as Rect2).size] = true
			assert_eq(piece["sheet"], Woods.SHEET, "the Medieval Age's")
	assert_gt(int(counts.get(0, 0)), forest.size() / 20, "glades: cells with nothing standing (%s)" % counts)
	assert_gt(int(counts.get(2, 0)) + int(counts.get(3, 0)), forest.size() / 5, "thickets: two trees to a cell (%s)" % counts)
	assert_gt(looks.size(), 12, "trees of many kinds")
	assert_true(sizes.has(Vector2(16, 32)) and sizes.has(Vector2(16, 16)) and sizes.has(Vector2(32, 32)), "tall, short and big ones (%s)" % str(sizes.keys()))


func test_each_region_grows_its_own_trees() -> void:
	var frost := MapData.load_by_id("frostgate")
	var snowy := 0
	for cell: Vector2i in _forest(frost):
		assert_eq(Woods.look_at(frost, cell), "snowy", "the Frostgate's woods under snow at %s" % cell)
		for piece: Dictionary in Woods.pieces("forest", cell, Scatter.choice(frost.grid, cell), "snowy"):
			if (piece["rect"] as Rect2).position.y >= 9 * 16 and (piece["rect"] as Rect2).position.y < 12 * 16:
				snowy += 1
	assert_gt(snowy, 30, "snowy trees in the Frostgate")
	# Nothing green stands bare in the snow (PIX-398): no big round tree, no
	# bush; snowy trees and their stumps (the atlas's rows 9 to 11), here and
	# on the Reach's pines toward the Frostgate.
	var reached := MapData.load_by_id("overworld")
	for map: MapData in [frost, reached]:
		for cell: Vector2i in _forest(map):
			if Woods.look_at(map, cell) != Woods.SNOWY:
				continue
			for piece: Dictionary in Woods.pieces("forest", cell, Scatter.choice(map.grid, cell), Woods.SNOWY):
				var top := (piece["rect"] as Rect2).position.y
				assert_true(top >= 9 * 16 and top < 12 * 16, "%s %s: under snow, not %s" % [map.id, cell, piece["rect"]])
	var deep := MapData.load_by_id("deepwood")
	assert_eq(Woods.look_at(deep, Vector2i(10, 3)), "deep")
	var reach := MapData.load_by_id("overworld")
	# The Ash's ridges keep Shade's free trees, as its own art has them.
	assert_eq(reach.grid[Vector2i(18, 18)], "mountain")
	assert_eq(Woods.look_at(reach, Vector2i(18, 18)), "", "an outcrop in the Ash")


func test_nothing_in_the_woods_blocks_and_the_ridge_grows_on_its_rim() -> void:
	var map := MapData.load_by_id("deepwood")
	for cell: Vector2i in _forest(map):
		assert_true(map.is_walkable(cell) or map.portals.has(cell) or map.covered.has(cell), "the forest walk-through at %s" % cell)
	var deep_rock := 0
	var rim := 0
	for ridged: MapData in [map, MapData.load_by_id("overworld")]:
		for cell: Vector2i in ridged.grid:
			if ridged.grid[cell] != "mountain":
				continue
			var open := false
			var near := false
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					var other: String = ridged.grid.get(cell + Vector2i(dx, dy), "mountain")
					if other != "mountain":
						near = true
						if absi(dx) + absi(dy) == 1:
							open = true
			var choice := Scatter.choice(ridged.grid, cell)
			if not near:
				assert_eq(choice, -1, "%s: nothing stands over the crown at %s" % [ridged.id, cell])
				deep_rock += 1
			elif open and choice >= 0:
				rim += 1
	assert_gt(deep_rock, 100, "deep in the Reach's rock, the crown alone")
	assert_gt(rim, 80, "pines and rocks step out on the rim (%d)" % rim)


func test_the_ground_lies_darker_under_the_canopy_and_the_sun_comes_into_the_glades() -> void:
	var map := MapData.load_by_id("deepwood")
	var kept := KeptGround.of(map, map.grid, MapView.EDGE_PAD)
	assert_not_null(kept.shade_map, "the Deepwood's canopy shades its ground")
	for cell: Vector2i in [Vector2i(10, 3), Vector2i(20, 3), Vector2i(4, 5)]:
		assert_eq(kept.shade_image.get_pixelv(cell).r > 0.5, map.grid[cell] == "forest", "shaded under the forest only, at %s" % cell)
	var town := MapData.load_by_id("seacave")
	assert_null(KeptGround.of(town, town.grid, MapView.EDGE_PAD).shade_map, "no canopy underground")
	var shafts := Woods.shafts(map)
	assert_between(shafts.size(), 3, Woods.SHAFTS, "the sun into a few glades")
	for i in shafts.size():
		var cell := shafts[i]
		assert_true(WorldTiles.is_walkable(map.grid[cell]) and map.grid[cell] != "forest", "a shaft on open ground at %s" % cell)
		for j in i:
			assert_gte(maxi(absi(shafts[j].x - cell.x), absi(shafts[j].y - cell.y)), Woods.SHAFT_APART, "spread out")
	assert_eq(Woods.shafts(MapData.load_by_id("overworld")).size(), 0, "the Deepwood's alone")
	# The shade multiplies the ground by its own shade alone (PIX-330): the
	# night's dark and the lights on it too darkened the ground twice at
	# night, and lit a strip along every line between two maps.
	var shade := FileAccess.get_file_as_string("res://shaders/canopy_shade.gdshader")
	assert_string_contains(shade, "render_mode blend_mul, unshaded;", "the shade takes no light of its own")


func test_saltmeres_sea_runs_on_past_its_edges() -> void:
	var origin := ReachPlane.origin("saltmere")
	var size := ReachPlane.size_of("saltmere")
	for x in range(20, 28):
		assert_eq(ReachPlane.tile(origin + Vector2i(x, size.y + 2)), "deep_sea", "south of Saltmere, the open sea at %d" % x)
	assert_eq(ReachPlane.tile(origin + Vector2i(size.x + 3, 10)), "deep_sea", "east of it too")
	assert_eq(ReachPlane.tile(origin + Vector2i(-2, 20)), ReachPlane.RIDGE, "beside its cliffs, the ridge's rock")
	assert_eq(ReachPlane.tile(Vector2i(130, 80)), ReachPlane.RIDGE, "south of the Deepwood, the ridge")
	assert_eq(ReachPlane.tile(Vector2i(-200, -200)), ReachPlane.RIDGE, "far off, the ridge")


## PIX-611: the Frostgate's snow stopped dead on its south line, ruled
## across the screen on the Reach's ash and a green verge, and its road
## turned to yellow dirt at once. The ground a few cells past the line lies
## under the snow as the pines there do, ending as raggedly, and the road
## under it is the pass's trodden grey before it is the Reach's dirt.
func test_the_frostgates_snow_lies_on_the_reachs_ground_past_its_line() -> void:
	var map := MapData.load_by_id("overworld")
	var image := Image.create(map.size.x, map.size.y, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	PunyTerrain.tint_rows(image, map.grid, map.regions, 0, 12, {}, map.id)
	# As the mask's eight bits hold them.
	image.set_pixel(0, 11, Color(PunyTerrain.TINTS["snow"], PunyTerrain.KIND_TONE))
	image.set_pixel(1, 11, Color(PunyTerrain.TINTS["stone"], PunyTerrain.KIND_TONE))
	var snow := image.get_pixel(0, 11).to_html()
	var trodden := image.get_pixel(1, 11).to_html()
	assert_eq(image.get_pixel(67, 0).to_html(), snow, "the verge at the pass under snow")
	assert_eq(image.get_pixel(68, 0).to_html(), trodden, "the road at the pass trodden grey")
	assert_eq(image.get_pixel(68, 9).a, 0.0, "the Reach's own dirt down the road")
	assert_ne(image.get_pixel(67, 9).to_html(), snow, "and its own verge")
	var ends := {}
	for x in range(40, 96):
		var last := -1
		for y in 12:
			var toned := image.get_pixel(x, y).to_html() in [snow, trodden]
			assert_eq(toned, PunyTerrain.snows_on(map.id, Vector2i(x, y)) and map.grid[Vector2i(x, y)] not in PunyTerrain.WATERS, "the ground at %d,%d as its pines" % [x, y])
			if toned:
				last = y
		ends[last] = true
	assert_gt(ends.size(), 2, "the snow ends on no one row")
	# Nothing of it on a map with no snowfield near, nor when no map is named.
	var plain := Image.create(map.size.x, map.size.y, false, Image.FORMAT_RGBA8)
	plain.fill(Color(0, 0, 0, 0))
	PunyTerrain.tint_rows(plain, map.grid, map.regions, 0, 1, {})
	assert_eq(plain.get_pixel(67, 0).a, 0.0, "a mask asked without its map keeps the ground's own tone")


func test_the_reachs_pines_whiten_toward_the_frostgate() -> void:
	assert_true(PunyTerrain.snows_on("overworld", Vector2i(68, 0)), "at the pass")
	assert_true(PunyTerrain.snows_on("overworld", Vector2i(80, 1)))
	assert_false(PunyTerrain.snows_on("overworld", Vector2i(68, 9)), "not down in the Reach")
	assert_false(PunyTerrain.snows_on("overworld", Vector2i(10, 0)), "not west of the Frostgate")
	assert_false(PunyTerrain.snows_on("frostgate", Vector2i(10, 10)), "a snowfield's own whiten with its region")
	var thinning := 0
	for x in range(40, 96):
		if PunyTerrain.snows_on("overworld", Vector2i(x, 3)):
			thinning += 1
	assert_between(thinning, 5, 50, "the snow thins out a few cells down (%d of 56)" % thinning)
	var reach := MapData.load_by_id("overworld")
	var kept := KeptGround.of(reach, reach.grid, MapView.EDGE_PAD)
	assert_false(kept.crowns_toned, "the Reach's own region keeps its green")
	assert_not_null(kept.crown_map, "but its pines by the Frostgate whiten")
	assert_eq(kept.crown_image.get_pixel(68, 0).a, PunyTerrain.KIND_TONE)
	assert_eq(kept.crown_image.get_pixel(68, 20).a, 0.0)
	assert_eq(Woods.look_at(reach, Vector2i(66, 0)), "snowy", "and the pines on its rim there are snowy")


## PIX-598: at the mountain road's gate the green pines met the snowy ones
## on a ruled line: where the snow's slow bend lay flat, it stopped on one
## row for seven columns. Along every edge it comes off a snowfield by, the
## white ends on one line for three cells at the most, as a ridge's face
## does (PIX-571).
func test_the_snow_ends_on_no_ruled_line() -> void:
	var field := ReachPlane.rect_of("frostgate")
	for id: String in ["overworld", "greyhold"]:
		var own := ReachPlane.rect_of(id)
		var near := field.grow(PunyTerrain.SNOW_REACH).intersection(own)
		assert_gt(near.get_area(), 0, "%s lies by the Frostgate" % id)
		# Down from its south edge, a column at a time; in from its east and
		# west, a row at a time.
		for across: bool in [true, false]:
			var runs := ""
			var last := -1
			var run := 0
			var longest := 0
			for along in range(near.position.x if across else near.position.y, near.end.x if across else near.end.y):
				var reach := 0
				for off in range(near.position.y if across else near.position.x, near.end.y if across else near.end.x):
					if PunyTerrain.snows_on(id, (Vector2i(along, off) if across else Vector2i(off, along)) - own.position):
						reach += 1
				run = run + 1 if reach == last else 1
				last = reach
				# Bare of snow is no edge.
				if reach > 0:
					longest = maxi(longest, run)
				runs += str(reach)
			assert_lte(longest, 3, "%s, %s: the white's edge runs straight %d cells (%s)" % [id, "by column" if across else "by row", longest, runs])


## PIX-664: the Frostgate's snow met the Reach's ash and grass in
## straight-sided squares. Down from its south edge a column came two or
## three cells further than the next, whole columns of white standing in the
## ash and its burnt rock between them dark squares, and round the corner the
## snow lay square. Round a snowfield (the field and the snow off it,
## PunyTerrain.snows_at, over the maps and the ridge alike) snow and bare ground
## meet on no straight run of more than three cells, along a row, down a
## column or down a staircase's diagonal (AshLand.LINES, as burnt and green
## rock); and along a side over a map's ground the snow comes a cell further
## or less than beside it at the most, so it stands no finger of white.
## PIX-681: that read only the south side's own columns, and the corners,
## where two walks lay the snow, stood a finger at the south-west (plane x 39
## four cells down, two either side) and jumped four to two at the
## south-east, down and across: so off every side, a line at a time along it
## and past its ends.
func test_snow_meets_the_ground_on_no_straight_line() -> void:
	var field := ReachPlane.rect_of("frostgate")
	var snowy := func(cell: Vector2i) -> bool: return field.has_point(cell) or PunyTerrain.snows_at(cell)
	# Past all the snow comes.
	var inner := field.grow(24)
	var runs: Array[String] = []
	for y in range(inner.position.y, inner.end.y):
		for x in range(inner.position.x, inner.end.x):
			var cell := Vector2i(x, y)
			var white: bool = snowy.call(cell)
			for sides: Array in AshLand.LINES:
				var faces := func(at: Vector2i) -> bool:
					return inner.has_point(at) and snowy.call(at) == white and sides.all(func(side: Vector2i) -> bool: return snowy.call(at + side) != white)
				var along := AshLand.along(sides)
				# Each run once, from its first cell.
				if not faces.call(cell) or faces.call(cell - along):
					continue
				var run := 1
				while faces.call(cell + along * run):
					run += 1
				if run > AshLand.STRAIGHT:
					runs.append("%s %s %s %d" % [cell, "snow" if white else "bare", sides, run])
	assert_eq(runs, [] as Array[String], "snow meets the ground on no run straight past %d cells" % AshLand.STRAIGHT)
	# How far the snow comes off each side over a map's ground, a line at a
	# time; over the ridge it rises off a map's ground by design.
	var reaches: Array[int] = []
	var steps: Array[String] = []
	var lines := 0
	for side: Vector2i in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
		var down := side.x != 0
		var last := -1
		for t in range((field.position.y if down else field.position.x) - PunyTerrain.SNOW_MARGIN, (field.end.y if down else field.end.x) + PunyTerrain.SNOW_MARGIN):
			var edge := Vector2i(field.position.x if side.x < 0 else field.end.x - 1, t) if down else Vector2i(t, field.position.y if side.y < 0 else field.end.y - 1)
			var reach := -1
			if not ReachPlane.at(edge + side).is_empty():
				reach = 0
				while snowy.call(edge + side * (reach + 1)):
					reach += 1
				lines += 1
			if reach >= 0 and last >= 0 and absi(reach - last) > 1:
				steps.append("%s %d: %d -> %d" % [side, t, last, reach])
			last = reach
			if side == Vector2i.DOWN and t >= field.position.x and t < field.end.x:
				reaches.append(reach)
	assert_gt(lines, 150, "the south row whole, and the east and west sides by rows over Greyhold and the Reach")
	assert_eq(steps, [] as Array[String], "no line of snow two cells past the next, corners included")
	assert_between(reaches.min(), 1, 2, "the snow lies a cell at least past the Frostgate")
	assert_between(reaches.max(), PunyTerrain.SNOW_REACH - 1, PunyTerrain.SNOW_REACH + 1, "and some cells into the Reach")


## PIX-681: below the avalanche the verge between the pass road and the rock
## east of it lay white five cells down off the Frostgate, a bar ruled by the
## road and the rock, the verge west of it two. A road's two grass verges off
## a snowfield lie alike under its snow: SNOW_VERGE cells at the most, within
## a cell of each other.
func test_a_roads_verges_lie_alike_under_the_snow() -> void:
	var field := ReachPlane.rect_of("frostgate")
	var reach := func(x: int) -> int:
		var r := 0
		while PunyTerrain.snows_at(Vector2i(x, field.end.y + r)):
			r += 1
		return r
	var roads: Array[String] = []
	for x in range(field.position.x, field.end.x):
		var at := Vector2i(x, field.end.y)
		if ReachPlane.tile(at) != "path" or ReachPlane.tile(at + Vector2i.LEFT) == "path":
			continue
		var east := x
		while ReachPlane.tile(Vector2i(east + 1, field.end.y)) == "path":
			east += 1
		var west_verge: int = reach.call(x - 1)
		var east_verge: int = reach.call(east + 1)
		roads.append("%d..%d" % [x, east])
		assert_eq(ReachPlane.tile(at + Vector2i.LEFT), "grass", "the road at %d has a grass verge west" % x)
		assert_eq(ReachPlane.tile(Vector2i(east + 1, field.end.y)), "grass", "and east")
		assert_lte(maxi(west_verge, east_verge), PunyTerrain.SNOW_VERGE, "the road at %d: its verges white %d and %d cells down" % [x, west_verge, east_verge])
		assert_lte(absi(west_verge - east_verge), 1, "the road at %d: its verges alike (%d, %d)" % [x, west_verge, east_verge])
	assert_eq(roads, ["68..68"], "the pass road comes down off the Frostgate's south side")


## PIX-681: region_tint frayed the snow's edge (snow_frayed) on every map,
## two tint reads and two noises a pixel in the town and the City too. A map
## frays it only where its tint mask holds snow (KeptGround.snowy, read off
## the mask itself here), its ground's materials told so (`snow_edge`).
func test_only_a_map_whose_masks_hold_snow_frays_its_edge() -> void:
	var shader := FileAccess.get_file_as_string("res://shaders/region_tint.gdshader")
	assert_string_contains(shader, "uniform bool snow_edge = false;")
	assert_string_contains(shader, "vec2 snow_frayed(vec2 read, vec2 at) {\n\tif (!snow_edge) {\n\t\treturn read;\n\t}")
	var snow: Color = PunyTerrain.TINTS["snow"]
	var snowy: Array[String] = []
	for id: String in ["frostgate", "overworld", "greyhold", "deepwood", "saltmere", "blackiron", "mirefen", "town", "town_inn", "icecave"]:
		var map := MapData.load_by_id(id)
		var kept := KeptGround.of(map, map.grid, MapView.EDGE_PAD)
		var image := kept.tint_map.get_image()
		var holds := false
		for y in image.get_height():
			for x in image.get_width():
				var texel := image.get_pixel(x, y)
				holds = holds or (texel.a > 0.9 and Vector3(texel.r, texel.g, texel.b).distance_to(Vector3(snow.r, snow.g, snow.b)) < 0.02)
		assert_eq(kept.snowy, holds, "%s: its mask %s snow" % [id, "holds" if holds else "holds no"])
		if kept.snowy:
			snowy.append(id)
	assert_eq(snowy, ["frostgate", "overworld", "greyhold"] as Array[String], "the Frostgate and the maps under its snow")
	for id: String in ["frostgate", "town"]:
		var root := Node2D.new()
		add_child_autofree(root)
		var standing := Node2D.new()
		root.add_child(standing)
		var view := MapView.new(MapData.load_by_id(id), standing)
		view.plan(view.data.spawn)
		view.build(root)
		assert_gt(view._toned.size(), 1, "%s tones its ground" % id)
		for material: ShaderMaterial in view._toned:
			assert_eq(material.get_shader_parameter("snow_edge"), id == "frostgate", "%s: its ground frays the snow's edge" % id)


## PIX-681: region_tint found snow by brightness (luma over 0.7), which held
## only while snow was the one bright tone. It is the snow's tone itself, as
## a road's is, and the grass under it too (ground_after).
func test_the_ground_finds_snow_by_its_own_tone() -> void:
	var shader := FileAccess.get_file_as_string("res://shaders/region_tint.gdshader")
	var snow: Color = PunyTerrain.TINTS["snow"]
	assert_string_contains(shader, "const vec3 SNOW_TINT = vec3(%.2f, %.2f, %.2f);" % [snow.r, snow.g, snow.b])
	assert_string_contains(shader, "return tone.a > 0.9 && tinted(tone.rgb, SNOW_TINT);")
	assert_string_contains(shader, "bool snow = toned && tinted(tint.rgb, SNOW_TINT);")
	assert_false(shader.contains("0.587, 0.114)) > 0.7"), "nothing is snow by its brightness")


## PIX-659: east of the Ash's rim the ridge between Greyhold and the
## Deepwood, two rows no map holds, with each map's rim beside it, was six
## rows of rock under the forest's one pine, a block of it repeated in a
## grid. The woods stand over it as a forest grows them: each cell of that
## ridge drawn by the one map it takes after, over most of it, on its own
## rock on the line too and its walled-in rock near it (the Reach's and the
## Deepwood's rims below the ridge were still a block of one pine: the
## review); none on rock that burns, by Blackiron, and none taller than its
## cell right under a dead tree of any map (the review found fifteen, a dead
## tree's foot hidden behind a round tree's crown).
## Each map alone (the second review: from inside Blackiron, the Mirefen not
## drawn, its pad's ridge and the Mirefen's rim were the pad's one pine in
## blocks) stands the woods over its pad's ridge and the rim of the map
## across it, wherever they don't burn as it reads them, as that map draws
## them, and hides them while that map is shown beside it.
## PIX-660: one tree a cell left the crowns' one pine under them showing
## between, in rows at the Reach's east rim and in a straight column six
## cells tall east of the Ash's rim, so each cell grows two, but right under
## a dead tree; and a stand-in where that map's field grows a pine or a rock
## of its own was a tree of the ridge's, which popped into it as that map
## was drawn: every one is the very piece that map draws there.
## PIX-661: short under burnt rock, the bent line through the ridge between
## Blackiron and the Mirefen stood most of its wood one tree a cell, the
## crowns' pines in columns between them: short only right under a dead
## tree; and the ridge's trees stand where its own rock doesn't burn. Its
## review: a tall crown two rows south of a dead tree still hid half its
## foot, so within two rows they're short (two of them but right under it),
## and no tall crown covers a pixel of any dead tree's foot.
func test_the_ridge_between_two_maps_grows_the_woods() -> void:
	var planted := {}
	var tallest := {}
	var snags := {}
	var views := {}
	for map_id: String in ["overworld", "greyhold", "deepwood", "blackiron", "mirefen"]:
		var root := Node2D.new()
		add_child_autofree(root)
		var standing := Node2D.new()
		root.add_child(standing)
		var map := MapData.load_by_id(map_id)
		var view := MapView.new(map, standing)
		view.plan(map.spawn)
		view.build(root)
		views[map_id] = view
		for cell: Vector2i in view.snags:
			snags[ReachPlane.to_plane(map_id, cell)] = map_id
	var short_ones := 0
	for map_id: String in views:
		var view: MapView = views[map_id]
		for cell: Vector2i in view.ridge_woods:
			var plane := ReachPlane.to_plane(map_id, cell)
			assert_false(planted.has(plane), "%s: one map draws the woods at %s" % [map_id, plane])
			planted[plane] = map_id
			var trees := 0
			for piece: Dictionary in view.ridge_woods[cell]:
				tallest[plane] = maxf(tallest.get(plane, 0.0), (piece["rect"] as Rect2).size.y)
				trees += int(piece.get("tall", false))
			if view._kept_clear(cell):
				assert_lte(tallest.get(plane, 0.0), float(MapView.TILE), "%s: kept clear at %s, low over its crowns" % [map_id, plane])
				continue
			var lone := MapView.NORTH.any(func(step: Vector2i) -> bool: return step.y == -1 and snags.has(plane + step))
			short_ones += int(lone)
			# And small ones in front where its wood ends (PIX-663): two on its
			# last row (by a dead tree one), one on its last column west or east
			# but toward a dead tree (and a bush by one, low: its review, the
			# crowns between).
			var short := MapView.NORTH.any(func(step: Vector2i) -> bool: return snags.has(plane + step))
			var edges := view._edges(cell)
			var south := int((edges & Woods.SOUTH) != 0)
			var front := (south if short else 2 * south) + int((edges & Woods.WEST) != 0) + int((edges & Woods.EAST) != 0)
			assert_eq(trees, (1 if lone else 2) + front, "%s: %s trees at %s" % [map_id, "one, short," if lone else "two", plane])
			assert_false(view.kept.burnt_read.has(cell), "%s: no tree on burnt rock at %s" % [map_id, plane])
			var after := ReachPlane.between(plane)
			if after.is_empty():
				assert_eq(view.data.grid.get(cell, ""), "mountain", "%s: its own rock on the line at %s" % [map_id, cell])
			else:
				assert_eq(after["map"], map_id, "%s: the map it takes after draws %s" % [map_id, plane])
	assert_gt(short_ones, 0, "short under the farmstead's dead trees")
	for gap: Dictionary in ReachPlane.gaps():
		var rect: Rect2i = gap["rect"]
		var grown := 0
		for y in range(rect.position.y, rect.end.y):
			for x in range(rect.position.x, rect.end.x):
				grown += int(planted.has(Vector2i(x, y)))
		if gap["maps"][0] == "greyhold":
			assert_gt(grown, rect.get_area() / 2, "most of the ridge between Greyhold and the Deepwood is wooded (%d of %d)" % [grown, rect.get_area()])
		else:
			assert_gt(grown, 0, "the green of the ridge by the Mirefen is wooded too")
	var under := 0
	for plane: Vector2i in planted:
		for step: Vector2i in MapView.NORTH:
			if snags.has(plane + step):
				under += 1
				assert_lte(tallest.get(plane, 0.0), float(MapView.TILE), "%s: the tree at %s hides the foot of %s's dead tree at %s" % [planted[plane], plane, snags[plane + step], plane + step])
	assert_gt(under, 0, "the woods by the burnt farmstead stand up to its dead trees, short")
	var block := Rect2i(94, 27, 4, 4)
	var wooded := 0
	for y in range(block.position.y, block.end.y):
		for x in range(block.position.x, block.end.x):
			wooded += int(planted.has(Vector2i(x, y)))
	assert_gt(wooded, block.get_area() / 2, "the rims' rock below the ridge east of the Ash's rim is wooded (%d of %d)" % [wooded, block.get_area()])
	var fields := 0
	for gap: Dictionary in ReachPlane.gaps():
		var rect: Rect2i = gap["rect"]
		# The ridge and each map's row on the line beside it.
		var line := rect.grow_individual(0, 1, 0, 1) if gap["along"] else rect.grow_individual(1, 0, 1, 0)
		for side in 2:
			var map_id: String = gap["maps"][side]
			var other: String = gap["maps"][1 - side]
			var view: MapView = views[map_id]
			var origin := ReachPlane.origin(map_id)
			var drawn := Rect2i(origin, view.data.size).grow(MapView.EDGE_PAD).intersection(line)
			var beside: Dictionary = view.woods_beside.get(other, {})
			var stood := 0
			for y in range(drawn.position.y, drawn.end.y):
				for x in range(drawn.position.x, drawn.end.x):
					var plane := Vector2i(x, y)
					var cell := plane - origin
					var there := ReachPlane.between(plane) if rect.has_point(plane) else ReachPlane.at(plane)
					if there["map"] == map_id or MapData.tile_by_id(other, there["cell"]) != "mountain" or view.kept.burnt_past.has(cell):
						continue
					stood += 1
					assert_true(beside.has(cell), "%s alone: the woods over %s's rock at %s" % [map_id, other, plane])
			var owner: MapView = views[other]
			for cell: Vector2i in beside:
				var there := ReachPlane.to_plane(map_id, cell) - ReachPlane.origin(other)
				var its := _drawn(owner, there)
				assert_eq(_stood_in_apart(view, owner, cell), "", "%s alone: at %s as %s draws it" % [map_id, there, other])
				fields += int(not owner.ridge_woods.has(there) and not owner.rim_woods.has(there) and not its.is_empty())
			# The Mirefen reads Blackiron's rim by the farmstead mostly burnt.
			assert_gt(stood, 0, "%s alone: its pad's woods by %s" % [map_id, other])
			var nodes: Array = view.beside_nodes.get(other, [])
			view.show_beside([map_id, other])
			assert_true(nodes.all(func(node: CanvasItem) -> bool: return not node.visible), "%s beside %s: its woods there hidden" % [map_id, other])
			view.show_beside([map_id])
			assert_true(nodes.all(func(node: CanvasItem) -> bool: return node.visible), "%s alone: shown" % map_id)
	assert_gt(fields, 0, "the field's own pines on a rim by the ridge, stood in for")
	var shadows: Array = (views["greyhold"] as MapView).beside_nodes.get("deepwood", [])
	assert_true(shadows.any(func(node: CanvasItem) -> bool: return node is MeshInstance2D), "Greyhold's woods over the Deepwood cast their own shadows, hidden with them")
	# PIX-661: round the ridge by the burnt farmstead, as either map draws it
	# alone, its green rock showed lime squares between the burn and its
	# pines, and one tree a cell the crowns' pines in columns: none stands
	# bare now, and most carry two trees.
	for map_id: String in ["blackiron", "mirefen"]:
		var trees := _band_trees(views[map_id])
		assert_eq(trees[0], 0, "%s: no green rock bare round the ridge by the farmstead (%s)" % [map_id, trees])
		assert_gt(trees[2], trees[1], "%s: two trees on most of it (%s)" % [map_id, trees])
	# PIX-661's review: short only one row under a dead tree, a tall crown
	# two rows south hid half its foot. Read in pixels, not by NORTH.
	assert_eq(_hidden_feet(views), [] as Array[String], "no tall crown in front of a dead tree's foot")


## PIX-663: away from the ridge between two maps every rim, and the ground a
## map draws past its edges, was the crowns' one pine in a ruled grid: the
## Deepwood's from Greyhold edge to edge, the Mirefen's west rim two columns
## the screen's height, the Frostgate's west edge a block of it. Each map
## drawn alone as the game draws it, every cell its crowns cover grows the
## woods' trees of many kinds: on the map itself its own drawing's, past its
## edges the map's nearest it, or the one map's standing in (as the owner
## draws them, but where the two read the burn apart); no cell of the crowns'
## pine is left bare in the plane.
func test_every_rim_grows_a_mixed_wood() -> void:
	var views := {}
	for map_id: String in ["overworld", "greyhold", "deepwood", "blackiron", "mirefen", "saltmere", "frostgate", "mountain_road", "town"]:
		var root := Node2D.new()
		add_child_autofree(root)
		var standing := Node2D.new()
		root.add_child(standing)
		var map := MapData.load_by_id(map_id)
		var view := MapView.new(map, standing)
		view.plan(map.spawn)
		view.build(root)
		views[map_id] = view
	var stood := 0
	var apart := 0
	var crowned := {}
	var wooded := {}
	var free := {}
	var unstood: Array[String] = []
	for map_id: String in views:
		var view: MapView = views[map_id]
		var own := view.rim_woods.merged(view.ridge_woods)
		for other: String in view.woods_beside:
			own.merge(view.woods_beside[other])
			for cell: Vector2i in view.woods_beside[other]:
				stood += 1
				apart += int(str(_drawn(views[other], ReachPlane.to_plane(map_id, cell) - ReachPlane.origin(other))) != str(view.woods_beside[other][cell]))
				assert_eq(_stood_in_apart(view, views[other], cell), "", "%s alone: %s stood in as it draws it" % [map_id, other])
		var looks := {}
		for cell: Vector2i in view.kept.crowned:
			var key: Variant = _key(map_id, cell)
			crowned[key] = true
			if own.has(cell):
				wooded[key] = true
				for piece: Dictionary in own[cell]:
					looks[piece["rect"]] = true
					if piece["sheet"] != Woods.SHEET and piece["rect"] != PunyTerrain.region(AshLand.BOULDER):
						free[map_id] = int(free.get(map_id, 0)) + 1
			else:
				assert_false(view.data.grid.has(cell), "%s: its own crowned rock at %s grows trees" % [map_id, cell])
				# PIX-691: by the ridge between two maps the far woods crowned the
				# other map's rock by open ground (KeptGround._wooded_past), which
				# the ridge's woods left (they stand on walled-in rock alone) and
				# the rims' left to them: crowned, and nothing stood there. Past
				# its edges every crowned cell this map stands for grows trees: the
				# ridge's (between two maps theirs alone), or another map's where it
				# is the map nearest after it.
				var plane := ReachPlane.to_plane(map_id, cell)
				var at := ReachPlane.at(plane) if ReachPlane.holds(map_id) else {}
				var gap := ReachPlane.gaps().filter(func(ridge: Dictionary) -> bool: return (ridge["rect"] as Rect2i).has_point(plane))
				if not ReachPlane.holds(map_id) or (at.is_empty() and (gap.is_empty() or map_id in gap[0]["maps"])) \
						or (not at.is_empty() and ReachPlane.nearest(plane, at["map"]) == map_id):
					unstood.append("%s %s" % [map_id, plane])
		if view.kept.crowned.size() > 20:
			assert_gte(looks.size(), 6, "%s: its rims' woods of many kinds (%d)" % [map_id, looks.size()])
	# PIX-686: two of Shade's free trees a cell, 8 of his 11 one small pine,
	# stood a block of it in rows on the Reach's green rock in the Ash (and
	# Greyhold's stand-in of it), and on every rim of the mountain road. Over
	# the crowns the woods are the Medieval Age's, his rock aside.
	assert_eq(free, {}, "no free tree of Shade's over the crowns, by map")
	assert_eq(unstood, [] as Array[String], "every crowned cell a map stands for past its edges grows trees")
	# Where a region tones its pines (the mountain road's ash) they take its
	# tone as his did, and elsewhere keep their own colours.
	var toned := func(view: MapView) -> Array: return view.rim_woods.values().map(func(pieces: Array) -> bool: return pieces.all(func(piece: Dictionary) -> bool: return piece.get("toned", false)))
	assert_false(toned.call(views["mountain_road"]).has(false), "the mountain road's woods toned as its ash")
	assert_false(toned.call(views["overworld"]).has(true), "the Reach's in their own colours")
	# PIX-691: there the green's round trees, toned ash, read as a beige mass
	# where Shade's pines had stood. The mountain road's rims are a pine wood:
	# his three pines, tall and small, a round tree in five, no big one.
	var pines := {}
	var trees := 0
	for pieces: Array in (views["mountain_road"] as MapView).rim_woods.values():
		for piece: Dictionary in pieces:
			var at := Vector2i((piece["rect"] as Rect2).position) / MapView.TILE
			if piece["sheet"] != Woods.SHEET or not piece.get("tall", false):
				continue
			trees += 1
			assert_ne((piece["rect"] as Rect2).size.x, 2.0 * MapView.TILE, "no big round tree on the mountain road's rims")
			if at in Woods.TALL["pine"] or at in Woods.SMALL["pine"]:
				pines[at] = int(pines.get(at, 0)) + 1
	var share: float = pines.values().reduce(func(sum: int, n: int) -> int: return sum + n, 0) / float(maxi(trees, 1))
	assert_between(share, 0.7, 0.9, "the mountain road's rims a pine wood (%d trees, %s)" % [trees, pines])
	assert_eq(pines.size(), Woods.TALL["pine"].size() + Woods.SMALL["pine"].size(), "every pine of Shade's, tall and small")
	gut.p("stand-ins %d, %d where the two maps read the burn apart" % [stood, apart])
	# Past a map's edge a cell left to the map it lies in, and the one map
	# nearest after that standing in: whichever of them draws it, trees stand
	# over its crowns (each drawing alone leaves a pad's corner of them to
	# another, never seen bare: the camera keeps inside the maps drawn), but
	# where the map it lies in reads it burnt, as its own drawing shows it.
	var bare := {}
	for key: Variant in crowned:
		if wooded.has(key) or key is String:
			continue
		var at := ReachPlane.at(key)
		var owner: MapView = views[at["map"] if not at.is_empty() else ReachPlane.nearest(key)]
		if owner.kept.crowned.has(key - ReachPlane.origin(owner.data.id)):
			bare[key] = true
	assert_eq(bare.keys(), [], "no crowns' pine bare in the plane")
	assert_eq(_bare_at_lines(views), [] as Array[String], "no last row of crowns bare over a map that crowns none below")
	# PIX-663's review: by the avalanche's dead trees, at the mountain's gate
	# and the Frostgate's south rim the crowns' pine still showed in rows,
	# columns and small blocks between short trees and round what stands
	# there. Each map drawn alone shows it on no straight run of more than
	# two cells.
	var runs: Array[String] = []
	for map_id: String in views:
		runs.append_array(_pine_runs(views[map_id]))
	assert_eq(runs, [] as Array[String], "no run of the crowns' one pine longer than two cells")


## PIX-685: past every pad, where no map is drawn, the ridge's tile stands
## woods on rock for whatever map lies there, so a pad over another map's
## open ground ended on a ruled line with the tile's trees cut along it: off
## Greyhold's west lawn a block of snowy pines in a rectangle over the
## Frostgate's snow, a bare strip between it and the rim. Every map's half
## cell past its pad over another map's open ground is crowned where it is
## the map nearest after that one (its rock as that map crowns it, PIX-691);
## from there the woods come in raggedly, along
## Greyhold's west pad and the Reach's north one never as far three cells on
## end, and Greyhold stands its woods there, small trees in front where they
## end.
func test_the_far_woods_come_in_over_a_pad_ragged() -> void:
	var bare: Array[String] = []
	for map_id: String in ReachPlane.maps():
		var map := MapData.load_by_id(map_id)
		var kept := KeptGround.of(map, map.grid, MapView.EDGE_PAD)
		var origin := ReachPlane.origin(map_id)
		var ring := Rect2i(Vector2i.ONE * -(MapView.EDGE_PAD + 1), map.size + Vector2i.ONE * 2 * (MapView.EDGE_PAD + 1))
		for y in range(ring.position.y, ring.end.y):
			for x in range(ring.position.x, ring.end.x):
				var cell := Vector2i(x, y)
				var at := ReachPlane.at(origin + cell)
				if x != ring.position.x and y != ring.position.y and x != ring.end.x - 1 and y != ring.end.y - 1 or at.is_empty() \
						or ReachPlane.nearest(origin + cell, at["map"]) != map_id or kept.burnt_read.has(cell) \
						or MapData.tile_by_id(at["map"], at["cell"]) in PunyTerrain.WATERS or MapData.tile_by_id(at["map"], at["cell"]) == "mountain":
					continue
				if not kept.crowned_at(cell):
					bare.append("%s %s" % [map_id, origin + cell])
	assert_eq(bare, [] as Array[String], "a pad's half cell over another map's open ground crowned")
	var greyhold := KeptGround.of(MapData.load_by_id("greyhold"), MapData.load_by_id("greyhold").grid, MapView.EDGE_PAD)
	var reach := KeptGround.of(MapData.load_by_id("overworld"), MapData.load_by_id("overworld").grid, MapView.EDGE_PAD)
	# How far in from its half cell each row (column) of the pad is crowned,
	# where the woods end within it.
	# (Over the Frostgate's rock its own crowns: PIX-691.)
	var rock := func(plane: Vector2i) -> bool: return MapData.tile_by_id("frostgate", plane - ReachPlane.origin("frostgate")) == "mountain"
	var west := []
	for y in range(-15, -5):
		var x := 91
		while x < 96 and greyhold.crowned_at(Vector2i(x, y) - ReachPlane.origin("greyhold")):
			x += 1
		if not rock.call(Vector2i(91, y)):
			west.append(x)
	var north := []
	for x in range(40, 92):
		var y := -5
		while y < 0 and reach.crowned_at(Vector2i(x, y)):
			y += 1
		if not rock.call(Vector2i(x, -5)):
			north.append(y)
	for side in 2:
		var reaches: Array = [west, north][side]
		var run := 0
		var longest := 0
		for i in reaches.size():
			# Woods on to the map's own rim end nowhere in the pad.
			run = run + 1 if i > 0 and reaches[i] == reaches[i - 1] and reaches[i] != [96, 0][side] else 1
			longest = maxi(longest, run)
		assert_lte(longest, AshLand.STRAIGHT, "the far woods end within the pad %d on end (%s)" % [longest, reaches])
		assert_gt(reaches.min(), [91, -5][side], "past the half cell (%s)" % [reaches])
	var view := _view("greyhold")
	var stood: Dictionary = view.woods_beside.get("frostgate", {})
	var fronts := 0
	for y in range(-15, -5):
		for x in range(91, 96):
			var cell := Vector2i(x, y) - ReachPlane.origin("greyhold")
			if MapData.tile_by_id("frostgate", Vector2i(x, y) - ReachPlane.origin("frostgate")) == "mountain" or not view.kept.crowned_at(cell):
				continue
			assert_true(stood.has(cell), "Greyhold stands the far woods at %s" % Vector2i(x, y))
			if not view.kept.crowned_at(cell + Vector2i.RIGHT):
				# Where they end, a small tree in front toward the lawn.
				fronts += 1
				assert_true((stood.get(cell, []) as Array).any(func(piece: Dictionary) -> bool: return (piece["foot"] as Vector2).y == MapView.TILE and (piece["foot"] as Vector2).x > Woods.FOOT.x), \
					"a small tree in front at %s" % Vector2i(x, y))
	assert_gt(fronts, 5, "the far woods end within Greyhold's pad")


## PIX-663's review: west of the Frostgate its pad's woods stood snowy to
## the pad's last cell, against the ridge's green tile past it, a ruled line
## eight rows tall. PIX-664: and with the snow ending within the pad, the
## tile past it was a green and autumn wood under the Frostgate's falling
## snow. The Frostgate drawn alone stands snowy trees on the ridge just where
## the snow lies (PunyTerrain.snows_at), as the ridge's tile turns snowy
## (test_seam), and past it only a tree whose foot strays onto it
## (Woods.whiten; PIX-680's review: whitened wherever a crown could reach
## the snow, half a cell either side, the pad's woods ended ruled again);
## from its west edge the snow comes past its pad onto the far ridge as far
## as the camera looks from inside it, but where the ridge comes down to the
## Reach, on no line straight more than three rows.
func test_the_ridge_is_snowy_as_far_as_the_snow_comes() -> void:
	const LOOKS := 14
	var view := _view("frostgate")
	var ridge := 0
	var white_ones := 0
	for cell: Vector2i in view.rim_woods:
		var plane := ReachPlane.to_plane("frostgate", cell)
		if not ReachPlane.at(plane).is_empty():
			continue
		ridge += 1
		var pieces: Array = view.rim_woods[cell]
		var white := _snowy(pieces)
		var strays := pieces.any(func(piece: Dictionary) -> bool: return _snow_under(plane, piece, false) != null)
		assert_eq(white, PunyTerrain.snows_at(plane) or strays, "snowy at %s as far as the snow lies on the ridge" % plane)
		white_ones += int(white)
	assert_gt(ridge, 100, "its pad stands woods on the ridge")
	assert_gt(white_ones, ridge * 9 / 10, "most of them snowy (%d of %d)" % [white_ones, ridge])
	var field := ReachPlane.rect_of("frostgate")
	var reaches: Array[int] = []
	var run := 0
	var longest := 0
	for y in range(field.position.y, field.end.y):
		var reach := 0
		while PunyTerrain.snows_at(Vector2i(field.position.x - reach - 1, y)):
			reach += 1
		assert_gte(reach, 1, "row %d: the snow comes off the Frostgate" % y)
		if y < field.end.y - 8:
			assert_gte(reach, LOOKS, "row %d: the snow comes past the pad as far as the camera looks" % y)
		run = run + 1 if not reaches.is_empty() and reaches[-1] == reach else 1
		longest = maxi(longest, run)
		reaches.append(reach)
	assert_lte(longest, 3, "west of the Frostgate the white's edge runs straight %d rows (%s)" % [longest, reaches])


## PIX-680's review: whitened wherever a crown could reach the snow, half a
## cell either side, the deepest of three, the Reach's snowy woods under the
## Frostgate ended on one row six columns on end. Drawn from the Reach, down
## each column under the Frostgate the woods are snowy (the look a tree
## takes there, or a snowy one's foot) as far as one row on one line three
## columns at the most. A wood's front trees stand Woods.EDGE_DROP into the
## row under its last and end it there, as a foot up in the row above ends
## it on that one (with v0.462's snow a snowy wood's foot fell a row past
## the white's edge, which keeps to three).
func test_the_reachs_snowy_woods_end_ragged() -> void:
	var view := _view("overworld")
	var field := ReachPlane.rect_of("frostgate")
	var origin := ReachPlane.origin("overworld")
	var near := Rect2i(field.position.x, field.end.y, field.size.x, PunyTerrain.SNOW_REACH + 3)
	var reach := {}
	for x in range(near.position.x, near.end.x):
		for y in range(near.position.y, near.end.y):
			if Woods.look_by_id("overworld", Vector2i(x, y) - origin) == Woods.SNOWY:
				reach[x] = maxi(reach.get(x, 0), y - near.position.y + 1)
	for woods: Dictionary in [view.woods, view.ridge_woods, view.rim_woods]:
		for cell: Vector2i in woods:
			for piece: Dictionary in woods[cell]:
				var foot := origin + cell + Vector2i((((piece["foot"] as Vector2) - Vector2(0.0, 1.0)) / MapView.TILE).floor())
				foot.y = mini(foot.y, origin.y + cell.y)
				# A stray, half in the next column, ends neither.
				if near.has_point(foot) and foot.x == origin.x + cell.x and _snowy([piece]):
					reach[foot.x] = maxi(reach.get(foot.x, 0), foot.y - near.position.y + 1)
	var reaches := ""
	var run := 0
	var longest := 0
	for x in range(near.position.x, near.end.x):
		run = run + 1 if reaches.ends_with(str(reach.get(x, 0))) else 1
		longest = maxi(longest, run)
		reaches += str(reach.get(x, 0))
	assert_lte(longest, 3, "under the Frostgate the snowy woods end on one row %d columns (%s)" % [longest, reaches])


## PIX-691: west of Greyhold (2,17) the Frostgate's snowy wood ended on one
## straight row over plain snow, plane 85-89: the Reach's rock under the
## snow there burnt up to the line, so its crowns stopped where the
## Frostgate's did, on the line, 5 to 10 columns on end in four places.
## Unburnt under the snow, the Reach's crowns come down off the line as far
## as the snow does: down each column of its rock under the Frostgate's
## line, no more than three columns on end stop at one row.
func test_the_frostgates_woods_come_on_down_the_reachs_rock() -> void:
	var map := MapData.load_by_id("overworld")
	var kept := KeptGround.of(map, map.grid, MapView.EDGE_PAD)
	var field := ReachPlane.rect_of("frostgate")
	var depths := []
	for x in range(field.position.x, field.end.x):
		if map.grid.get(Vector2i(x, 0), "") != "mountain":
			continue
		var y := 0
		while kept.crowned_at(Vector2i(x, y)):
			y += 1
		depths.append(y)
	var run := 0
	var longest := 0
	for i in depths.size():
		run = run + 1 if i > 0 and depths[i] == depths[i - 1] else 1
		longest = maxi(longest, run)
	assert_lte(longest, AshLand.STRAIGHT, "the woods end at one row %d columns on end (%s)" % [longest, depths])
	assert_gt(depths.filter(func(depth: int) -> bool: return depth > 0).size(), depths.size() * 3 / 4, "on most of it the woods come on over the line (%s)" % [depths])
	# Its snowy woods now end over burnt rock: the two in front of a wood's
	# last row, dropped into a dead tree's row, sorted with it or after it
	# (it was sorted 6 px over its foot) and hid its top. No tree of the woods
	# whose foot lies above a dead tree's, by more than the pixel it is sorted
	# over its picture's bottom, is sorted with it or after it where the two
	# pictures meet.
	var view := _view("overworld")
	var snags: Array[Sprite2D] = []
	var trees := {}
	var looks := {}
	for snag: int in view.snags.values():
		looks[AshArt.texture("snag_%d" % snag)] = true
	for node: Node in view.stood():
		var sprite := node as Sprite2D
		if sprite != null and sprite.texture != null:
			if looks.has(sprite.texture):
				snags.append(sprite)
			else:
				(trees.get_or_add(Vector2i((sprite.position / MapView.TILE).floor()), []) as Array).append(sprite)
	var before: Array[String] = []
	for snag: Sprite2D in snags:
		var drawn := Rect2(snag.position + snag.get_rect().position, snag.get_rect().size)
		var at := Vector2i((snag.position / MapView.TILE).floor())
		for y in range(-1, 3):
			for x in range(-2, 3):
				for tree: Sprite2D in trees.get(at + Vector2i(x, y), []):
					var picture := Rect2(tree.position + tree.get_rect().position, tree.get_rect().size)
					if picture.end.y < drawn.end.y - 1.0 and tree.position.y >= snag.position.y and picture.intersects(drawn):
						before.append("%s by %s" % [snag.position, tree.position])
	assert_gt(snags.size(), 100, "the Reach's dead trees")
	assert_eq(before, [] as Array[String], "no tree behind a dead tree sorted in front of it")


## PIX-680: the last row of a snowy wood stood two of Shade's small snowy
## pines a cell, all of a height, so the Frostgate's rims ended on a
## straight band of one tree. Along a snowy wood's foot one of the two is
## tall in two cells of three, never more than two cells on end without;
## the green looks keep their two small ones, which their kinds mix.
func test_a_snowy_woods_foot_is_no_band_of_one_tree() -> void:
	# PIX-691: nor a pine wood's (the mountain road's), his small pines alike.
	for look: String in [Woods.SNOWY, Woods.PINES]:
		for y: int in [-50, -1, 0, 47]:
			var run := 0
			var longest := 0
			var talls := 0
			for x in range(0, 120):
				var front := Woods.edge_trees(Vector2i(x, y), look, 0, Woods.SOUTH)
				assert_eq(front.size(), 2, "two in front")
				var tall := front.filter(func(piece: Dictionary) -> bool: return (piece["rect"] as Rect2).size.y > MapView.TILE).size()
				assert_lte(tall, 1, "%s: one tall at most, at %d,%d" % [look, x, y])
				talls += tall
				run = 0 if tall > 0 else run + 1
				longest = maxi(longest, run)
			assert_lte(longest, 2, "%s row %d: a run of small ones %d cells long" % [look, y, longest])
			assert_between(talls, 70, 90, "%s row %d: a tall one in two cells of three" % [look, y])
	for y: int in [-50, -1, 0, 47]:
		for x in range(0, 40):
			for piece: Dictionary in Woods.edge_trees(Vector2i(x, y), "green", 0, Woods.SOUTH):
				assert_eq((piece["rect"] as Rect2).size.y, float(MapView.TILE), "the green looks' small ones")


## PIX-680: under the snow's edge on the Reach a green tree's crown stood in
## the white (a big round tree by the pass, read as an olive bush on the
## snow; leafy bushes and an autumn tree at the Frostgate's foot). Drawn from
## the Reach and from the Frostgate, no green piece of the woods stands on
## ground under snow, a map's or the ridge's (v0.462 lays it there): a piece
## that would is Shade's snowy one of its height (Woods.whiten). Its review:
## still an autumn tree, round ones and a bush stood at the snowy woods'
## foot, on green ground; a cell off the white, or its picture's middle over
## it, the woods are pines, their stumps aside (the second review: whitened
## for its middle alone, an autumn tree on green lawn under the Frostgate's
## south-east stood a lone snowy pine).
func test_no_leafy_tree_stands_in_the_snow() -> void:
	var leafy: Array[String] = []
	var broadleaf: Array[String] = []
	var near := 0
	for map_id: String in ["overworld", "frostgate"]:
		var view := _view(map_id)
		var drawn: Array[Dictionary] = [view.woods, view.ridge_woods, view.rim_woods]
		drawn.append_array(view.woods_beside.values())
		for woods: Dictionary in drawn:
			for cell: Vector2i in woods:
				var plane := ReachPlane.to_plane(map_id, cell)
				for piece: Dictionary in woods[cell]:
					if piece["sheet"] != Woods.SHEET or _snowy([piece]):
						continue
					near += int(_snow_under(plane + Vector2i.UP * 2, piece) != null)
					var under: Variant = _snow_under(plane, piece, false)
					if under != null:
						leafy.append("%s %s %s on %s" % [map_id, cell, (piece["rect"] as Rect2).position / MapView.TILE, under])
					var kind := Vector2i((piece["rect"] as Rect2).position) / MapView.TILE
					var stands := plane + Vector2i((((piece["foot"] as Vector2) - Vector2(0.0, 1.0)) / MapView.TILE).floor())
					if kind not in Woods.TALL["pine"] and kind not in Woods.SMALL["pine"] and kind not in Woods.STUMPS \
							and (_snow_under(plane, piece) != null or Woods.BY_THE_SNOW.any(func(step: Vector2i) -> bool: return _white(stands + step))):
						broadleaf.append("%s %s %s" % [map_id, cell, kind])
	assert_gt(near, 20, "green woods a little off the snow")
	assert_eq(leafy, [] as Array[String], "no green piece in the snow")
	assert_eq(broadleaf, [] as Array[String], "no round or autumn tree nor a bush over it or a cell off it")


## `map_id` drawn alone, from its spawn.
func _view(map_id: String) -> MapView:
	var root := Node2D.new()
	add_child_autofree(root)
	var standing := Node2D.new()
	root.add_child(standing)
	var map := MapData.load_by_id(map_id)
	var view := MapView.new(map, standing)
	view.plan(map.spawn)
	view.build(root)
	return view


## Whether one of the woods' `pieces` is Shade's snowy tree or undergrowth.
static func _snowy(pieces: Array) -> bool:
	return pieces.any(func(piece: Dictionary) -> bool:
		var at := Vector2i((piece["rect"] as Rect2).position) / MapView.TILE
		return piece["sheet"] == Woods.SHEET and (at in Woods.TALL[Woods.SNOWY] or at in Woods.SNOWY_UNDERGROWTH))


## The cell of ground under snow (_white) that `piece` of the woods on
## plane cell `plane` stands on or (`middle`) holds its picture's middle
## over, or null.
static func _snow_under(plane: Vector2i, piece: Dictionary, middle := true) -> Variant:
	var rect: Rect2 = piece["rect"]
	var foot: Vector2 = piece["foot"]
	for at: Vector2 in [foot - Vector2(0.0, 1.0), foot - Vector2(0.0, rect.size.y / 2.0)].slice(0, 2 if middle else 1):
		var under := plane + Vector2i((at / MapView.TILE).floor())
		if _white(under):
			return under
	return null


## Whether plane cell `plane` is ground under snow: the Frostgate's, or as
## far as PunyTerrain.snows_at lays it off it, a map's or the ridge's
## (PIX-664: KeptGround.ridge_image tones the ridge's under it).
static func _white(plane: Vector2i) -> bool:
	return ReachPlane.rect_of("frostgate").has_point(plane) or PunyTerrain.snows_at(plane)


## A map's crowned cells over another map's cell that map, drawn beside it,
## draws uncrowned by its own read of the burn, each "<plane cell>" whose
## woods stand nothing low in front (MapView._edges: two small trees, or by
## a dead tree one, as low), but where it's kept clear of trees (a gate's
## flank, the field's rock: MapView._kept_clear). PIX-663's review: the Frostgate crowns the
## Reach's row 0 the Reach burns, and with the two drawn its row 47's last
## pines stood bare under its trunks.
static func _bare_at_lines(views: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for map_id: String in views:
		var view: MapView = views[map_id]
		if not ReachPlane.holds(map_id):
			continue
		var own := view.rim_woods.merged(view.ridge_woods)
		for cell: Vector2i in own:
			var plane := ReachPlane.to_plane(map_id, cell)
			var below := ReachPlane.at(plane + Vector2i.DOWN)
			if not view.kept.crowned_at(cell) or below.is_empty() or below["map"] == ReachPlane.at(plane).get("map", "") \
					or (views[below["map"]] as MapView).kept.crowned_at(below["cell"]) or view._kept_clear(cell):
				continue
			if not (own[cell] as Array).any(func(piece: Dictionary) -> bool: return (piece["foot"] as Vector2).y >= Woods.FOOT.y + Woods.EDGE_DROP - 1):
				out.append(str(plane))
	return out


## The straight runs, west to east or north to south, of more than two cells
## where `view`, drawn alone, shows the crowns' one pine: of its own crowned
## cells and those past its edges it stands woods on, each standing no tree
## taller than its cell, nothing low and wide in front (Woods.cover) and none
## of Shade's free trees or rocks (his crowns' own kind): "<map> <cell>
## <east|south> <cells>".
static func _pine_runs(view: MapView) -> Array[String]:
	var own := view.rim_woods.merged(view.ridge_woods)
	for other: String in view.woods_beside:
		own.merge(view.woods_beside[other])
	var showing := {}
	for cell: Vector2i in view.kept.crowned:
		if not (view.data.grid.has(cell) or own.has(cell)):
			continue
		var pieces: Array = own.get(cell, []) + (view.woods.get(cell, []) if view.field.has(cell) else [])
		if not pieces.any(func(piece: Dictionary) -> bool: return (piece["rect"] as Rect2).size.y > MapView.TILE or piece["sheet"] != Woods.SHEET or not piece.get("tall", false)):
			showing[cell] = true
	var out: Array[String] = []
	for cell: Vector2i in showing:
		for step: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
			var n := 0
			while showing.has(cell + step * n):
				n += 1
			if n > 2 and not showing.has(cell - step):
				out.append("%s %s %s %d" % [view.data.id, cell, "east" if step == Vector2i.RIGHT else "south", n])
	return out


## What `view` draws at its `cell` of the woods: the field's (a rock on the
## crowns, a pine off them), then the ridge's or the rims'.
static func _drawn(view: MapView, cell: Vector2i) -> Array:
	var field: Array = view.woods.get(cell, []) if view.field.has(cell) else []
	return field + view.ridge_woods.get(cell, view.rim_woods.get(cell, []))


## How `view`'s stand-in at `cell` for `owner` differs from what the owner
## draws there, "" when it doesn't, or only where the two read the burn
## apart (each reads it AshLand.ACROSS cells past its lines as it can see
## it, or its crowns as far as its kept ground reaches): the owner burns the
## cell, the wood ends at it on a side for one and not the other (MapView
## ._edges: the cell there crowned for one only), or a dead tree within a tall crown's reach
## of it stands for one and not the other (MapView._snag_at); or the owner
## keeps it bare (a gate's, a camp's: MapView.bare); or it is the owner's
## open ground under the far woods past a pad (KeptGround._wooded_past,
## PIX-685), which the owner drawn takes off (PIX-691: only open ground; any
## uncrowned cell of the owner's let a stand-in on its rock pass).
static func _stood_in_apart(view: MapView, owner: MapView, cell: Vector2i) -> String:
	var origin := ReachPlane.origin(view.data.id)
	var there := origin + cell - ReachPlane.origin(owner.data.id)
	var mine: Array = view.woods_beside[owner.data.id][cell]
	if str(mine) == str(_drawn(owner, there)):
		return ""
	var open: bool = owner.data.grid.get(there, "mountain") != "mountain" and not owner.kept.crowned_at(there)
	if owner.bare.has(there) or open or (owner.kept.burnt_read.has(there) and not view.kept.burnt_read.has(cell)):
		return ""
	if owner._edges(there) != view._edges(cell):
		return ""
	for step: Vector2i in MapView.NORTH:
		if owner.snags.has(there + step) != view._snag_at(cell + step, origin):
			return ""
	return "at %s: %s stands %s, %s draws %s" % [origin + cell, view.data.id, mine, owner.data.id, _drawn(owner, there)]


## A cell of `map_id`'s drawing where the woods stand: in the plane, or the
## map's own off it.
static func _key(map_id: String, cell: Vector2i) -> Variant:
	return ReachPlane.to_plane(map_id, cell) if ReachPlane.holds(map_id) else "%s %s" % [map_id, cell]


## How many green rock cells round the ridge between `view`'s map and the
## map across it (ReachPlane.gaps, AshLand.EDGE rows either side, but a
## rim's lip by open ground) carry no tree, one, or two, as it draws them
## alone: its own woods, its field's, its stand-ins.
func _band_trees(view: MapView) -> Array[int]:
	var counts: Array[int] = [0, 0, 0]
	var origin := ReachPlane.origin(view.data.id)
	var beside := {}
	for other: String in view.woods_beside:
		beside.merge(view.woods_beside[other])
	for gap: Dictionary in ReachPlane.gaps():
		if view.data.id not in gap["maps"]:
			continue
		var e := AshLand.EDGE
		var band: Rect2i = (gap["rect"] as Rect2i).grow_individual(-e, e, -e, e) if gap["along"] else (gap["rect"] as Rect2i).grow_individual(e, -e, e, -e)
		for y in range(band.position.y, band.end.y):
			for x in range(band.position.x, band.end.x):
				var cell := Vector2i(x, y) - origin
				var walled := [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].all(func(step: Vector2i) -> bool: return ReachPlane.tile(Vector2i(x, y) + step) == "mountain")
				if not walled or view.kept.burnt_read.has(cell):
					continue
				var pieces: Array = (view.woods.get(cell, []) if view.field.has(cell) else []) + view.ridge_woods.get(cell, beside.get(cell, []))
				counts[mini(pieces.filter(func(piece: Dictionary) -> bool: return piece.get("tall", false)).size(), 2)] += 1
	return counts


## The dead trees whose foot (their bottom six rows of opaque pixels) a woods
## piece taller than its cell, drawn in front of it, covers in part, as each
## of `views` draws them, in the plane: "<map> <cell> by <cell>". A map's
## stand-ins for the dead tree's own map are hidden whenever it is drawn.
static func _hidden_feet(views: Dictionary) -> Array[String]:
	var crowns := {}
	var snags: Array[Sprite2D] = []
	for map_id: String in views:
		var view: MapView = views[map_id]
		var stands_in := {}
		for id: String in view.beside_nodes:
			for node: Node in view.beside_nodes[id]:
				stands_in[node] = id
		var looks := {}
		for snag: int in view.snags.values():
			looks[AshArt.texture("snag_%d" % snag)] = true
		for node: Node in view.stood():
			var sprite := node as Sprite2D
			if sprite == null or sprite.texture == null:
				continue
			sprite.set_meta("map", map_id)
			sprite.set_meta("beside", stands_in.get(sprite, ""))
			if looks.has(sprite.texture):
				snags.append(sprite)
			elif sprite.has_meta("tall") and sprite.texture.get_height() > MapView.TILE:
				(crowns.get_or_add(_plane_cell(sprite), []) as Array).append(sprite)
	var out: Array[String] = []
	for snag: Sprite2D in snags:
		var at := _plane_cell(snag)
		var foot := _opaque(snag)
		var bottom: int = foot.reduce(func(low: int, px: Vector2i) -> int: return maxi(low, px.y), foot[0].y)
		foot = foot.filter(func(px: Vector2i) -> bool: return px.y > bottom - 6)
		# A crown 32 px high reaches two rows up, its foot strays a cell.
		for y in range(0, 4):
			for x in range(-2, 3):
				for crown: Sprite2D in crowns.get(at + Vector2i(x, y), []):
					if _plane_y(crown) <= _plane_y(snag) or crown.get_meta("beside") == snag.get_meta("map"):
						continue
					var leaves := {}
					for px: Vector2i in _opaque(crown):
						leaves[px] = true
					if foot.any(func(px: Vector2i) -> bool: return leaves.has(px)):
						out.append("%s %s by %s" % [snag.get_meta("map"), at, _plane_cell(crown)])
	return out


static func _plane_y(sprite: Sprite2D) -> float:
	return sprite.position.y + ReachPlane.origin(sprite.get_meta("map")).y * MapView.TILE


static func _plane_cell(sprite: Sprite2D) -> Vector2i:
	return Vector2i((sprite.position / MapView.TILE).floor()) + ReachPlane.origin(sprite.get_meta("map"))


## `sprite`'s opaque pixels, in the plane's pixels.
static func _opaque(sprite: Sprite2D) -> Array[Vector2i]:
	var image := sprite.texture.get_image()
	if image.is_compressed():
		image.decompress()
	var corner := Vector2i(sprite.position + sprite.offset - sprite.texture.get_size() / 2.0) + ReachPlane.origin(sprite.get_meta("map")) * MapView.TILE
	var out: Array[Vector2i] = []
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.5:
				out.append(corner + Vector2i(image.get_width() - 1 - x if sprite.flip_h else x, y))
	return out
