extends GutTest
## The woods and the ridges (PIX-309), in the trees our own hand drew:
## composed, not multiplied. The Deepwood is a few hundred trees, great ones
## where it is deep, small ones where it is thin, glades between and
## something low before the trunks, by region; no crown hides what has to be
## seen; two maps stand the same trees along their line. The ground lies
## darker under them and the sun comes down into the glades; the sea runs on
## past Saltmere's edges; the Frostgate's snow comes off its line raggedly,
## and what grows in it is snowy. None of it blocks.

## A great tree is this tall (px); what is snowy in the family.
const GREAT := 56.0
const SNOWY := ["snow", "bush_snow", "rock_snow", "boulder_snow", "log_1_snow", "log_2_snow", "stump_1_snow", "stump_2_snow"]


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


## Each tree is seen: far fewer than the cells it covers, great ones only
## where the wood behind them has room for their crowns, small ones where it
## is thin, and ferns, bushes, a log before the trunks.
func test_a_wood_is_composed() -> void:
	var view := _view("deepwood")
	var forest := _forest(view.data)
	assert_gt(forest.size(), 1000, "the Deepwood is a forest")
	var looks := {}
	var trees := 0
	var great := 0
	for cell: Vector2i in view.woods:
		var piece: String = view.woods[cell]
		looks[piece] = true
		trees += int(Woods.is_tree(piece))
		if Woods.size(piece).y >= GREAT:
			great += 1
			for up in range(1, Woods.BEHIND):
				assert_true(WoodsLayer._wooded(view, cell + Vector2i.UP * up), "%s at %s: the wood goes on behind it" % [piece, cell])
	assert_between(trees, forest.size() / 6, forest.size() / 3, "few trees, and a wood still")
	assert_gt(great, trees / 4, "great ones where it is deep (%d of %d)" % [great, trees])
	assert_gt(view.woods.size() - trees, trees / 6, "something low before the trunks and in the glades")
	assert_gt(looks.size(), 20, "of many kinds (%s)" % [looks.keys()])
	assert_true(looks.has(Woods.GIANT), "its old giants")


func test_each_region_grows_its_own() -> void:
	var of := func(woods: Dictionary, names: Array) -> Array: return woods.values().filter(func(piece: String) -> bool: return not names.any(func(name: String) -> bool: return piece.begins_with(name)))
	assert_eq(of.call(_view("frostgate").woods, SNOWY), [], "the Frostgate's under snow")
	var burnt := _view("blackiron").snags
	assert_gt(burnt.size(), 10, "dead trees on the burnt rock")
	assert_eq(of.call(burnt, ["dead", "bush_burnt", "rock_burnt"]), [], "and nothing green")


## The fire climbed the mountain road in tongues: what grew where it went is
## burnt and stands on its char, the rest is green up to that line, and the
## gate stands well inside it.
func test_the_burnt_pass_stands_on_its_ash() -> void:
	var road := _view("mountain_road")
	var size := road.data.size
	var floor_image := road.kept.crown_image
	var burnt := 0
	for cell: Vector2i in road.rim_woods:
		var piece: String = road.rim_woods[cell]
		var charred := ["dead", "bush_burnt", "rock_burnt"].any(func(name: String) -> bool: return piece.begins_with(name))
		var under := floor_image.get_pixelv(cell.clamp(Vector2i.ZERO, size - Vector2i.ONE))
		assert_eq(charred, under.a > 0.0, "%s at %s on its own floor" % [piece, cell])
		burnt += int(charred)
	assert_between(burnt, road.rim_woods.size() / 10, road.rim_woods.size() * 2 / 3, "burnt below, pines above (%d of %d)" % [burnt, road.rim_woods.size()])
	var tops := {}
	for x in size.x:
		assert_true(Woods.burnt_over(Vector2i(x, size.y - 1), size), "the foot of the pass is burnt")
		assert_false(Woods.burnt_over(Vector2i(x, size.y - Woods.FIRE_ROWS.y), size), "and its heights are not")
		tops[range(size.y).filter(func(y: int) -> bool: return Woods.burnt_over(Vector2i(x, y), size)).size()] = true
	assert_gt(tops.size(), 4, "a ragged line")


## No leaf in the snow: whatever the woods stand on ground under it, a map's
## or as far as it comes off the Frostgate, is snowy.
func test_no_leafy_tree_stands_in_the_snow() -> void:
	for map_id: String in ["overworld", "frostgate"]:
		var view := _view(map_id)
		var leafy: Array[String] = []
		var white := 0
		for woods: Dictionary in [view.woods, view.rim_woods] + view.woods_beside.values():
			for cell: Vector2i in woods:
				if _white(ReachPlane.to_plane(map_id, cell)):
					white += 1
					if not SNOWY.any(func(name: String) -> bool: return (woods[cell] as String).begins_with(name)):
						leafy.append("%s %s" % [cell, woods[cell]])
		assert_gt(white, 20, "%s: woods in the snow" % map_id)
		assert_eq(leafy, [] as Array[String], "%s: none of them green" % map_id)


func test_nothing_in_the_woods_blocks_and_the_ridge_grows_on_its_rim() -> void:
	var map := MapData.load_by_id("deepwood")
	for cell: Vector2i in _forest(map):
		assert_true(map.is_walkable(cell) or map.portals.has(cell) or map.covered.has(cell), "the forest walk-through at %s" % cell)
	var reach := MapData.load_by_id("overworld")
	var rim := 0
	for cell: Vector2i in reach.grid:
		if reach.grid[cell] != "mountain" or Scatter.choice(reach.grid, cell) == "":
			continue
		rim += 1
		assert_true(range(-2, 3).any(func(dy: int) -> bool: return range(-2, 3).any(func(dx: int) -> bool: return reach.grid.get(cell + Vector2i(dx, dy), "mountain") != "mountain")), "on the rim, at %s" % cell)
	assert_gt(rim, 60, "pines and rocks step out on the rim (%d)" % rim)


## A chest, a gate, a villager, a camp, a patch to pick: no crown over it.
func test_no_crown_hides_what_has_to_be_seen() -> void:
	for map_id: String in ["deepwood", "overworld", "greyhold", "town"]:
		var view := _view(map_id)
		var hidden: Array[String] = []
		for woods: Dictionary in [view.woods, view.rim_woods]:
			for cell: Vector2i in woods:
				var size := Woods.size(woods[cell])
				var foot := Woods.FOOT + Vector2(cell * MapView.TILE)
				var crown := Rect2(foot - Vector2(size.x / 2.0, size.y), size).grow(-6.0)
				for y in range(floori(crown.position.y / MapView.TILE), cell.y):
					for x in range(floori(crown.position.x / MapView.TILE), ceili(crown.end.x / MapView.TILE)):
						var there := Vector2i(x, y)
						if (view.bare.has(there) or view.patches.has(there)) and crown.has_point(MapView.center(there)):
							hidden.append("%s %s under the %s at %s" % [map_id, there, woods[cell], cell])
		assert_eq(hidden, [] as Array[String], "%s: nothing hidden" % map_id)


## Drawn alone a map stands the woods past its edges for the maps they lie
## in, as those stand them, and hides them while they are drawn.
func test_two_maps_stand_the_same_woods_along_their_line() -> void:
	var views := {}
	for map_id: String in ReachPlane.maps():
		views[map_id] = _view(map_id)
	var same := 0
	var stood := 0
	for map_id: String in views:
		var view: MapView = views[map_id]
		for other: String in view.woods_beside:
			var owner: MapView = views[other]
			for cell: Vector2i in view.woods_beside[other]:
				var there := ReachPlane.to_plane(map_id, cell) - ReachPlane.origin(other)
				# (Over its open ground the far woods come in, which it takes off.)
				if owner.data.grid[there] not in ["mountain", Woods.FOREST]:
					continue
				stood += 1
				same += int(view.woods_beside[other][cell] == owner.rim_woods.get(there, owner.woods.get(there, "")))
			var nodes: Array = view.beside_nodes[other]
			WoodsLayer.show_beside(view, [map_id, other])
			assert_true(nodes.all(func(node: CanvasItem) -> bool: return not node.visible), "%s beside %s: its woods there hidden" % [map_id, other])
			WoodsLayer.show_beside(view, [map_id])
			assert_true(nodes.all(func(node: CanvasItem) -> bool: return node.visible), "%s alone: shown" % map_id)
	gut.p("stand-ins %d, %d the owner's own" % [stood, same])
	assert_gt(stood, 300, "woods past the maps' edges")
	assert_gt(same, stood * 3 / 4, "as their own maps stand them but where the two read the line apart, or a marked tree keeps its ground (%d of %d)" % [same, stood])


func test_the_ground_lies_darker_under_the_canopy_and_the_sun_comes_into_the_glades() -> void:
	var map := MapData.load_by_id("deepwood")
	var kept := KeptGround.of(map, map.grid, MapView.EDGE_PAD)
	assert_not_null(kept.shade_map, "the Deepwood's canopy shades its ground")
	for cell: Vector2i in [Vector2i(10, 3), Vector2i(20, 3), Vector2i(4, 5)]:
		assert_eq(kept.shade_image.get_pixelv(cell).r > 0.5, map.grid[cell] == "forest", "shaded under the forest only, at %s" % cell)
	var lone := Image.create(9, 5, false, Image.FORMAT_RGBA8)
	var trees := {Vector2i(1, 1): "forest", Vector2i(2, 1): "forest"}
	for off in 9:
		trees[Vector2i(5 + off % 3, 1 + off / 3)] = "forest"
	assert_eq(Woods.shade_rows(lone, trees, 0, 5), 9, "a wood of nine cells whole, two trees in the open not at all")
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
	# Each column runs on as its last cell is: one depth all along, or every
	# change of it is a line ruled south.
	for x in size.x:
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
	assert_true(WoodsLayer.snowy(_view("overworld"), Vector2i(66, 0)), "and the pines on its rim there are snowy")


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
	var shader := FileAccess.get_file_as_string("res://shaders/region_tint.gdshaderinc")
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
		# The mirror in its water takes the ground's masks and draws no snow.
		var grounds := view.toned.filter(func(material: ShaderMaterial) -> bool: return material.shader != preload("res://shaders/water_mirror.gdshader"))
		assert_gt(grounds.size(), 1, "%s tones its ground" % id)
		for material: ShaderMaterial in grounds:
			assert_eq(material.get_shader_parameter("snow_edge"), id == "frostgate", "%s: its ground frays the snow's edge" % id)


## PIX-681: region_tint found snow by brightness (luma over 0.7), which held
## only while snow was the one bright tone. It is the snow's tone itself, as
## a road's is, and the grass under it too (ground_after).
func test_the_ground_finds_snow_by_its_own_tone() -> void:
	var shader := FileAccess.get_file_as_string("res://shaders/region_tint.gdshaderinc")
	var snow: Color = PunyTerrain.TINTS["snow"]
	assert_string_contains(shader, "const vec3 SNOW_TINT = vec3(%.2f, %.2f, %.2f);" % [snow.r, snow.g, snow.b])
	assert_string_contains(shader, "return tone.a > 0.9 && tinted(tone.rgb, SNOW_TINT);")
	assert_string_contains(shader, "if (tinted(hue, SNOW_TINT)) {", "the snow's own ground")
	assert_string_contains(shader, "base.rgb = white ? CANOPY_SNOW : CANOPY_DARK;", "and what it lays on a canopy")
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
	var stood: Dictionary = _view("greyhold").woods_beside.get("frostgate", {})
	assert_gt(stood.size(), 5, "Greyhold stands the far woods over its pad")


## PIX-663's review: west of the Frostgate its pad's woods stood snowy to
## the pad's last cell, against the ridge's green tile past it, a ruled line
## eight rows tall. PIX-664: and with the snow ending within the pad, the
## tile past it was a green and autumn wood under the Frostgate's falling
## snow. The ridge's trees are snowy just where the snow lies
## (PunyTerrain.snows_at), as its tile is (test_seam);
## from its west edge the snow comes past its pad onto the far ridge as far
## as the camera looks from inside it, but where the ridge comes down to the
## Reach, on no line straight more than three rows.
func test_the_ridge_is_snowy_as_far_as_the_snow_comes() -> void:
	const LOOKS := 14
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


## Whether plane cell `plane` is ground under snow: the Frostgate's, or as
## far as PunyTerrain.snows_at lays it off it, a map's or the ridge's
## (PIX-664: KeptGround.ridge_image tones the ridge's under it).
static func _white(plane: Vector2i) -> bool:
	return ReachPlane.rect_of("frostgate").has_point(plane) or PunyTerrain.snows_at(plane)
