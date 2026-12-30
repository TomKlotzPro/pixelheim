extends GutTest
## A map's ground worked out once a session (One Reach, PIX-269, step 4):
## kept as its first visit worked it out, the same tile for tile, taken
## from there on coming back, and worked out again only when the map is
## drawn differently (a village that has grown).


func before_each() -> void:
	KeptGround.forget()


func after_all() -> void:
	KeptGround.forget()


## The village, off the Reach's plane, carries its own edges on past them;
## where its cliffs meet its roads they stand on the road (PunyTerrain
## .rimmed), and elsewhere its ground is the ground, tile for tile.
func test_the_kept_ground_is_the_ground_tile_for_tile() -> void:
	var map := MapData.load_by_id("town")
	var kept := KeptGround.of(map, map.grid, MapView.EDGE_PAD)
	var tiles := PunyTerrain.ground_tiles(map.grid, map.size, MapView.EDGE_PAD)
	assert_eq(kept.ground.size(), tiles.size(), "every corner, the edges' padding too")
	var rimmed := 0
	for cell: Vector2i in tiles:
		if kept.rim_at(cell) >= 0:
			rimmed += 1
			assert_ne(kept.ground_at(cell), tiles[cell], "a cliff stands on the road at %s, no grass at its foot" % cell)
		elif kept.ground_at(cell) != tiles[cell]:
			assert_eq(kept.ground_at(cell), tiles[cell], "the corner at %s" % cell)
			return
	assert_gt(rimmed, 0, "the village's cliffs by its roads")
	var crowns := PunyTerrain.forest_tiles(map.grid, map.size, MapView.EDGE_PAD)
	var crowned := 0
	for i in kept.crowns.size():
		if kept.crowns[i] >= 0:
			crowned += 1
			var cell := kept.corner + Vector2i(i % kept.width, i / kept.width)
			assert_eq(kept.crowns[i], crowns.get(cell, -1), "the crown at %s" % cell)
	assert_eq(crowned, crowns.size(), "the crowns, and bare rock where none")
	assert_eq(kept.ground_at(Vector2i(-100, -100)), -1, "nothing kept off the grid")


## A map under the Reach's sky draws past its edges what lies there in the
## plane (One Reach, PIX-269): past Saltmere's north edge the Reach's
## fields over its cliffs, past its east and south edges its open sea, past
## its west cliffs the ridge's rock. Inside, its ground is its own, tile for
## tile.
func test_past_a_reach_maps_edges_lies_what_lies_there() -> void:
	var map := MapData.load_by_id("saltmere")
	var kept := KeptGround.of(map, map.grid, MapView.EDGE_PAD)
	var tiles := PunyTerrain.ground_tiles(map.grid, map.size, MapView.EDGE_PAD)
	for y in range(1, map.size.y):
		for x in range(1, map.size.x):
			var cell := Vector2i(x, y)
			if kept.rim_at(cell) < 0 and kept.ground_at(cell) != tiles[cell]:
				assert_eq(kept.ground_at(cell), tiles[cell], "the corner at %s" % cell)
				return
	assert_eq(map.tile_at(Vector2i(13, 0)), "mountain")
	assert_eq(kept.ground_at(Vector2i(13, -2)), PunyTerrain.corner_tile(["grass", "grass", "cliff", "cliff"], hash(Vector2i(13, -2))),
		"past its north edge the Reach's grass, over the Reach's cliffs, not its own rock carried on")
	# Past its east and south edges the sea runs on (PIX-309: it ended there
	# in a hedge of the ridge's pines): no cliff, no rock.
	var deep: Array = PunyTerrain._combos()["seawater-deep,seawater-deep,seawater-deep,seawater-deep"]
	for y in range(5, 30):
		assert_eq(map.tile_at(Vector2i(59, y)), "deep_sea")
		assert_true(kept.ground_at(Vector2i(62, y)) in deep, "past the east edge, the open sea (row %d)" % y)
		assert_eq(kept.rim_at(Vector2i(60, y)), -1, "no cliff standing in it (row %d)" % y)
	for x in range(20, 28):
		assert_eq(map.tile_at(Vector2i(x, 33)), "deep_sea")
		for y in range(35, 34 + MapView.EDGE_PAD):
			assert_true(kept.ground_at(Vector2i(x, y)) in deep, "past the south edge, the open sea at %s" % Vector2i(x, y))
			assert_eq(kept.crown_at(Vector2i(x, y)), -1, "no pines on it at %s" % Vector2i(x, y))
	# Its west cliffs still meet the ridge's rock past the edge.
	var cliff: Array = PunyTerrain._combos()["cliff,cliff,cliff,cliff"]
	assert_eq(map.tile_at(Vector2i(0, 20)), "mountain")
	assert_true(kept.ground_at(Vector2i(-2, 20)) in cliff, "past its rock, the ridge's rock")


## PIX-680 (PIX-434): Shade's thin back rim of the rock (109), straight
## along the Deepwood's south edge under the woods, read as a stray line
## across its floor; the Frostgate's south edge had the same in white. A
## straight run of it with the forest crowning the rock behind lies as the
## floor's ground; a ragged rim round a ridge's bays (the Reach's,
## Greyhold's) still outlines the rock, and so does a rim over another
## ground (the Mirefen's murk).
func test_a_ruled_rim_under_the_woods_is_not_drawn() -> void:
	var rim := PunyTerrain.corner_tile(["grass", "grass", "cliff", "cliff"], 0)
	for case: Array in [["deepwood", 46, 0], ["frostgate", 46, 0], ["overworld", 62, 20], ["greyhold", 38, 10], ["mirefen", 46, 40]]:
		var map := MapData.load_by_id(case[0])
		var kept := KeptGround.of(map, map.grid, MapView.EDGE_PAD)
		var drawn := 0
		for x in range(1, map.size.x):
			drawn += int(kept.ground_at(Vector2i(x, case[1])) == rim)
		if case[2] == 0:
			assert_eq(drawn, 0, "%s: no rim along its south edge" % case[0])
		else:
			assert_gte(drawn, case[2], "%s: its rim round the rock still drawn (%d)" % [case[0], drawn])
	# The floor's ground in its place, as the cells before it.
	var deepwood := KeptGround.of(MapData.load_by_id("deepwood"), MapData.load_by_id("deepwood").grid, MapView.EDGE_PAD)
	assert_eq(deepwood.ground_at(Vector2i(30, 46)), PunyTerrain.corner_tile(["grass", "grass", "grass", "grass"], hash(Vector2i(30, 46))))


## PIX-685: read with its own regions, the Reach's pad toned the
## Frostgate's rock unlike its snow, so the ruled back rim the Frostgate
## doesn't draw (above) ran straight across the snow off Greyhold's west
## lawn, 23 corners on end. Every map's pad draws the rim over another map's
## cells as that map does, but where the two read the burn apart, never more
## than three corners on end.
func test_a_pad_draws_the_back_rim_as_the_map_under_it() -> void:
	var rim := PunyTerrain.corner_tile(["grass", "grass", "cliff", "cliff"], 0)
	var kept := {}
	for map_id: String in ReachPlane.maps():
		var map := MapData.load_by_id(map_id)
		kept[map_id] = KeptGround.of(map, map.grid, MapView.EDGE_PAD)
	var runs: Array[String] = []
	var compared := 0
	for map_id: String in kept:
		var mine: KeptGround = kept[map_id]
		var origin := ReachPlane.origin(map_id)
		var corners := mine.corners()
		for y in range(corners.position.y, corners.end.y):
			var run := 0
			for x in range(corners.position.x, corners.end.x + 1):
				var apart := false
				var plane := origin + Vector2i(x, y)
				var under: String = ReachPlane.at(plane).get("map", "")
				if x < corners.end.x and under != "" and under != map_id \
						and [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(-1, 0)].all(func(step: Vector2i) -> bool: return ReachPlane.at(plane + step).get("map", "") == under):
					compared += 1
					var theirs: KeptGround = kept[under]
					apart = mine.ground_at(Vector2i(x, y)) == rim and theirs.ground_at(plane - ReachPlane.origin(under)) != rim
				if apart:
					run += 1
					continue
				if run > AshLand.STRAIGHT:
					runs.append("%s's pad over %s: %d corners to %s" % [map_id, ReachPlane.at(plane + Vector2i.LEFT).get("map", ""), run, plane])
				run = 0
	assert_gt(compared, 1000, "pads over other maps' cells")
	assert_eq(runs, [] as Array[String], "no ruled rim a pad draws and the map under it doesn't")


## PIX-685 (pinned by PIX-691): a pad's crowns over a map beside take that
## map's tone (_beside_row into ridge_snow_image): drawn beside the Reach,
## the far woods' crown tops over the Frostgate's snow stood green. The
## Reach's crowns over the Frostgate are its snow (the pass road's stone);
## over Greyhold's green, which tones none, nothing.
func test_a_pads_crowns_over_a_map_beside_take_its_tone() -> void:
	var map := MapData.load_by_id("overworld")
	var kept := KeptGround.of(map, map.grid, MapView.EDGE_PAD)
	var m := Seam.MASK_MARGIN
	var snowy := 0
	for x in range(40, map.size.x):
		for y in range(-m, 0):
			var road := MapData.tile_by_id("frostgate", Vector2i(x, y) - ReachPlane.origin("frostgate")) == "path"
			var want := Color(PunyTerrain.TINTS["stone" if road else "snow"], PunyTerrain.KIND_TONE)
			# Kept in eight bits a channel.
			var tone := kept.ridge_snow_image.get_pixel(x + m, y + m)
			assert_almost_eq(Vector4(tone.r, tone.g, tone.b, tone.a), Vector4(want.r, want.g, want.b, want.a), Vector4.ONE / 255.0, "over the Frostgate's %s its snow" % Vector2i(x, y))
			snowy += int(not road)
	assert_gt(snowy, 300, "the Reach's pad over the Frostgate's snow")
	var greyhold := ReachPlane.origin("greyhold") - ReachPlane.origin("overworld")
	var plain := 0
	for y in range(greyhold.y + 20, greyhold.y + 30):
		for x in range(map.size.x, map.size.x + m):
			if ReachPlane.at(Vector2i(x, y)).get("map", "") == "greyhold" and not PunyTerrain.snows_on("greyhold", Vector2i(x, y) - greyhold):
				assert_eq(kept.ridge_snow_image.get_pixel(x + m, y + m).a, 0.0, "over Greyhold's %s no tone" % Vector2i(x, y))
				plain += 1
	assert_gt(plain, 30, "the Reach's pad over Greyhold's green")


func test_coming_back_takes_it_from_what_was_kept() -> void:
	var first := MapData.load_by_id("deepwood")
	var kept := KeptGround.of(first, first.grid, MapView.EDGE_PAD)
	var again := MapData.load_by_id("deepwood")
	assert_same(KeptGround.of(again, again.grid, MapView.EDGE_PAD), kept, "the same map, the same ground: not worked out again")
	assert_same(KeptGround.decks(again), KeptGround.decks(first), "nor where its patches grow")
	assert_eq(KeptGround.decks(again), Gathering.decks(MapData.load_by_id("deepwood")), "the decks as dealt")


## `map_id` planned as Neighbours plans it, unit by unit: its view.
func _planned(map_id: String) -> MapView:
	var view := MapView.new(MapData.load_by_id(map_id), null)
	var slices := Slicer.new()
	view.planning(view.data.spawn, slices)
	slices.finish()
	return view


## PIX-603: the camps round a map's packs are planned a pack a unit, the
## same camps as planned at once, and once a session (each drawing of
## Saltmere beside the hero planned them anew, 12 ms of one frame).
func test_the_camps_are_planned_a_pack_at_a_time_and_once() -> void:
	KeptGround.forget()
	var bare := MapView.new(MapData.load_by_id("saltmere"), null)
	# What the plan has done to the map by the time it comes to the camps.
	SettlementsLayer.plan_houses(bare)
	PropsLayer._plan_props(bare)
	assert_true(KeptGround.camps_kept(bare.data).is_empty(), "none kept yet")
	var whole := CampsLayer.plan_camps(bare.data)
	assert_gt(whole.size(), 10)
	var first := _planned("saltmere")
	assert_eq(first.camps, whole, "a pack a unit, the camps as planned at once")
	var kept: Dictionary = KeptGround.camps_kept(bare.data)["kept"]
	assert_eq(kept, whole, "kept as the map had them")
	assert_eq(_planned("saltmere").camps, whole, "and taken from there")
	assert_same(KeptGround.camps_kept(bare.data)["kept"], kept, "not planned again")
	bare.data.covered[bare.data.spawn + Vector2i.RIGHT] = true
	assert_true(KeptGround.camps_kept(bare.data).is_empty(), "a cell covered since: planned again")
	var room := MapData.load_by_id("town_inn")
	KeptGround.keep_camps(room, {})
	assert_true(KeptGround.camps_kept(room).is_empty(), "off the Reach's plane nothing is kept")


func test_a_map_drawn_differently_is_worked_out_again() -> void:
	var hamlet := MapData.load_tiered("town", Town.projects_through(1), 1)
	var kept := KeptGround.of(hamlet, hamlet.grid, MapView.EDGE_PAD)
	var grown := MapData.load_tiered("town", Town.projects_through(3), 1)
	var anew := KeptGround.of(grown, grown.grid, MapView.EDGE_PAD)
	assert_false(is_same(anew, kept), "the village grown: its own ground")
	assert_same(KeptGround.of(grown, grown.grid, MapView.EDGE_PAD), anew, "and that kept in its place")


## The rock and the sea, a texel a cell of the ring round the map, that the
## ground's shader draws its cliffs and its shore by; and the sea's bed, on the
## same cells, that falls away in one slope, not in the three steps of its tiles.
func test_the_rock_and_the_sea_have_their_map() -> void:
	var map := MapData.load_by_id("saltmere")
	var kept := KeptGround.of(map, map.grid, MapView.EDGE_PAD)
	var image := kept.rock_image
	var ring := Vector2i.ONE * ((image.get_width() - map.size.x) / 2)
	var wrong: Array[Vector2i] = []
	for cell: Vector2i in map.grid:
		var texel := image.get_pixelv(cell + ring)
		var terrain := PunyTerrain.ground_at(map.grid, cell)
		if (texel.r > 0.5) != (terrain == "cliff") or (texel.g > 0.5) != (terrain in PunyTerrain.SEAS):
			wrong.append(cell)
	assert_eq(wrong, [] as Array[Vector2i], "red on the rock alone, green on the sea alone")
	var bed := kept.bed_image
	assert_eq(bed.get_size(), image.get_size() * KeptGround.BED_FINE, "its bed on the same cells")
	var depth := func(cell: Vector2i) -> float: return bed.get_pixelv((cell + ring) * KeptGround.BED_FINE).r
	assert_almost_eq(depth.call(Vector2i(28, 14)), 0.0, 0.01, "none on the land")
	assert_almost_eq(depth.call(Vector2i(58, 20)), 1.0, 0.01, "whole in the open sea")
	var steepest := 0.0
	for y in bed.get_height():
		for x in range(1, bed.get_width()):
			steepest = maxf(steepest, absf(bed.get_pixel(x, y).r - bed.get_pixel(x - 1, y).r))
	assert_between(steepest, 0.1, 0.4, "and it falls away: no step from one tile's depth to the next's (0.5)")
	assert_null(KeptGround.of(MapData.load_by_id("mirefen"), MapData.load_by_id("mirefen").grid, MapView.EDGE_PAD).bed_image, "no sea, no bed")


func test_what_is_kept_stays_small() -> void:
	for map_id: String in ["overworld", "town", "saltmere", "blackiron", "mirefen", "greyhold", "deepwood", "frostgate"]:
		var map := MapData.load_by_id(map_id)
		KeptGround.of(map, map.grid, MapView.EDGE_PAD)
		KeptGround.decks(map)
	assert_lt(KeptGround.bytes(), 3.0 * 1024 * 1024, "the whole Reach kept in under 3 MB, the meadow's push and the village's two banks half a megabyte each")


## The woods are picked by their cells' places: every drawing of a map
## stands every tree where the last one did (PIX-360).
func test_a_map_drawn_again_stands_the_same_woods() -> void:
	var trees: Array = []
	for visit in 2:
		var root := Node2D.new()
		add_child_autofree(root)
		var standing := Node2D.new()
		root.add_child(standing)
		var view := MapView.new(MapData.load_by_id("deepwood"), standing)
		view.plan(view.data.spawn)
		view.build(root)
		trees.append(WoodsLayer.stood(view).filter(func(node: Node) -> bool: return node is Sprite2D).map(func(sprite: Sprite2D) -> Array: return [sprite.texture, sprite.position]))
	assert_gt((trees[0] as Array).size(), 400, "its trees drawn")
	assert_eq(trees[1], trees[0], "the same trees, where they stood")
