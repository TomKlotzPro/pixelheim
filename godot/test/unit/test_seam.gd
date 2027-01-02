extends GutTest
## The lines between the Reach's maps (One Reach, PIX-269, steps 5 and 6):
## which map is drawn beside which, where the hero lands walking over a
## line, how often crossing saves, and the ground both maps draw along it.

var _maps := {}


func _map(map_id: String) -> MapData:
	if not _maps.has(map_id):
		_maps[map_id] = MapData.load_by_id(map_id)
	return _maps[map_id]


func test_every_road_out_leads_to_the_map_beside_it_in_the_plane() -> void:
	var roads := 0
	for map_id: String in ReachPlane.maps():
		for road: Dictionary in Seam.roads_out(_map(map_id)):
			roads += 1
			assert_eq(road["offset"], ReachPlane.origin(road["to"]) - ReachPlane.origin(map_id), "%s to %s" % [map_id, road["to"]])
			assert_eq(road["way"]["kind"], "edge")
	assert_eq(roads, 12, "the six roads out of the Ashenreach and the six back")
	for elsewhere: String in ["town", "seacave", "keep"]:
		assert_eq(Seam.roads_out(MapData.load_by_id(elsewhere)).size(), 0, "%s is behind a door" % elsewhere)


## The hand-over: one step on past a road's last cell, the hero stands on
## the map beside it, on the cell the plane puts there - the road's own -
## and the world's origin moves by exactly where that map lies.
func test_walking_over_every_road_lands_on_the_matching_cell() -> void:
	var crossed := 0
	for map_id: String in ReachPlane.maps():
		var map := _map(map_id)
		for road: Dictionary in Seam.roads_out(map):
			var way: Dictionary = road["way"]
			for cell: Vector2i in way["cells"]:
				var past: Vector2i = cell + (way["out"] as Vector2i)
				var there := Seam.across(map_id, past)
				var said := "%s %s over into %s" % [map_id, cell, road["to"]]
				assert_eq(String(there.get("map", "")), road["to"], said)
				if there.is_empty():
					continue
				crossed += 1
				var landed: Vector2i = there["cell"]
				assert_eq(landed, past - road["offset"], "%s: the world moves back by where the map lies" % said)
				assert_true(_map(road["to"]).is_walkable(landed), "%s: onto open ground (%s)" % [said, landed])
				assert_eq(String(_map(road["to"]).portals.get(landed, {}).get("mapId", "")), map_id, "%s: the road's own last cell there, leading back" % said)
				# And straight back over: where the hero stood.
				var back := Seam.across(road["to"], landed - (way["out"] as Vector2i))
				assert_eq(back, {"map": map_id, "cell": cell}, "%s: and back" % said)
	assert_eq(crossed, 36, "three cells wide, twelve roads")


func test_inside_a_map_or_off_into_the_ridge_is_no_line() -> void:
	assert_eq(Seam.across("overworld", Vector2i(48, 40)), {}, "the hero's own map")
	assert_eq(Seam.across("overworld", Vector2i(97, 26)), {}, "between Greyhold and the Deepwood is ridge")
	assert_eq(Seam.across("town", Vector2i(-1, 5)), {}, "the village isn't on the plane")


func test_near_a_road_its_map_is_drawn_and_kept_further_out() -> void:
	var road: Dictionary = Seam.roads_out(_map("overworld")).filter(func(out: Dictionary) -> bool: return out["to"] == "deepwood")[0]
	assert_true(Seam.near(Vector2i(80, 33), road["way"], Seam.NEAR), "half a screen and more from the road")
	assert_false(Seam.near(Vector2i(70, 33), road["way"], Seam.NEAR), "but not from across the Reach")
	assert_true(Seam.near(Vector2i(70, 33), road["way"], Seam.FAR), "kept while the hero is still near")
	assert_false(Seam.near(Vector2i(60, 33), road["way"], Seam.FAR))
	assert_true(Seam.FAR.x > Seam.NEAR.x and Seam.FAR.y > Seam.NEAR.y, "walking along the line doesn't draw and drop it")


func test_crossing_back_and_forth_saves_once() -> void:
	var last := -100000
	var saved := 0
	for at: int in [0, 900, 2100, 3300, 4600]:
		if Seam.saves(at, last):
			saved += 1
			last = at
	assert_eq(saved, 1, "five crossings in under five seconds, one save")
	assert_true(Seam.saves(last + Seam.SAVE_AGAIN_MS, last), "and the next crossing after that saves again")


## Along the line from the Ashenreach to Saltmere both maps draw the same
## corners, worked out from the cells on both sides; each map's ground
## carried on past its edge goes where the other lies; and where the Reach's
## ridge meets Saltmere's sea (cols 50 to 59) its cliff stands in the water,
## no strip of grass at its foot, its forest's crown stopping at the rim,
## not running into the sea.
func test_a_line_is_drawn_the_same_from_both_sides() -> void:
	var reach := _map("overworld")
	var salt := _map("saltmere")
	var grids := {"overworld": reach.grid, "saltmere": salt.grid}
	var reach_kept := KeptGround.of(reach, reach.grid, MapView.EDGE_PAD)
	var salt_kept := KeptGround.of(salt, salt.grid, MapView.EDGE_PAD)
	var from_reach := Seam.stitch("overworld", "saltmere", grids, reach_kept, MapView.EDGE_PAD)
	var from_salt := Seam.stitch("saltmere", "overworld", grids, salt_kept, MapView.EDGE_PAD)
	# [ground, crown, rim] as drawn beside the other map.
	var drawn := func(changes: Dictionary, kept: KeptGround, cell: Vector2i) -> Array:
		return changes[cell] if changes.has(cell) else [kept.ground_at(cell), kept.crown_at(cell), kept.rim_at(cell)]
	for x in range(0, 61):
		var reach_corner := Vector2i(x, 64)
		var salt_corner := Vector2i(x, 0)
		assert_eq(drawn.call(from_reach, reach_kept, reach_corner), drawn.call(from_salt, salt_kept, salt_corner), "the corner at plane (%d, 64)" % x)
	for pad in range(1, MapView.EDGE_PAD + 1):
		assert_eq(from_reach.get(Vector2i(30, 64 + pad), []), [-1, -1, -1], "the Reach's ground carried on past its edge goes where Saltmere lies")
		assert_eq(from_salt.get(Vector2i(30, -pad), []), [-1, -1, -1], "and Saltmere's where the Reach lies")
	assert_false(from_reach.has(Vector2i(80, 66)), "past the Reach's edge where no map lies, its own ground stays")
	var sea := PunyTerrain.corner_tile(["seawater-medium", "seawater-medium", "seawater-medium", "seawater-medium"], 0)
	for x in range(51, 60):
		assert_eq(reach.tile_at(Vector2i(x, 63)), "mountain")
		assert_eq(salt.tile_at(Vector2i(x, 0)) in ["shore", "sea", "deep_sea"], true, "Saltmere's sea at %d" % x)
		var line: Array = drawn.call(from_reach, reach_kept, Vector2i(x, 64))
		assert_eq(line[1], -1, "beside the sea, the cliff's rim stands bare at %d" % x)
		assert_eq(drawn.call(from_reach, reach_kept, Vector2i(x, 63))[1], -1, "and its edge row isn't crowned either")
		assert_gte(line[2], 0, "the cliff stands in the sea at %d" % x)
		assert_false(line[0] in PunyTerrain._combos()["cliff,cliff,grass,grass"], "no strip of grass at its foot at %d" % x)
	assert_ne(PunyTerrain.rimmed(["cliff", "cliff", "seawater-medium", "seawater-medium"], 0)[0], PunyTerrain.corner_tile(["cliff", "cliff", "grass", "grass"], 0))
	assert_eq(PunyTerrain.rimmed(["cliff", "cliff", "seawater-medium", "seawater-medium"], 0)[0], sea, "the sea runs on under the cliff")


## Past every edge of the Reach's maps where no map lies stands the ridge's
## rock: the ground each map draws on past its edges is what lies there (the
## map beside it, or the ridge), never its own edge carried on into the
## ridge, and it ends the way the world does inside a map, at the cliff's
## rim - where the sea or a beach meets the rock the cliff stands in it, no
## straight-edged block of water or grass at its foot; but off a map's sea
## the sea runs on (PIX-309), open water, no cliff and no pines.
func test_the_ground_past_every_edge_meets_the_ridge_at_its_rim() -> void:
	var terrains_of := {}
	for key: String in PunyTerrain._combos():
		for tile: int in PunyTerrain._combos()[key]:
			terrains_of[tile] = key.split(",")
	var rimmed := 0
	var open := 0
	for map_id: String in ReachPlane.maps():
		var map := _map(map_id)
		var kept := KeptGround.of(map, map.grid, MapView.EDGE_PAD)
		var origin := ReachPlane.origin(map_id)
		var corners := kept.corners()
		for y in range(corners.position.y, corners.end.y):
			for x in range(corners.position.x, corners.end.x):
				var corner := Vector2i(x, y)
				var four: Array[Vector2i] = [corner + Vector2i(-1, -1), corner + Vector2i(0, -1), corner, corner + Vector2i(-1, 0)]
				if not four.any(func(cell: Vector2i) -> bool: return ReachPlane.at(origin + cell).is_empty()):
					continue
				var lie: Array = four.map(func(cell: Vector2i) -> String: return PunyTerrain.ground_of(ReachPlane.tile(origin + cell)))
				var drawn: Array = terrains_of[kept.ground_at(corner)]
				var said := "%s's corner %s by the ridge, %s" % [map_id, corner, lie]
				if "cliff" not in lie:
					# Off a map's sea, the sea runs on (PIX-309).
					open += 1
					assert_eq(kept.rim_at(corner), -1, said + ": the open sea, no cliff")
					assert_false("cliff" in drawn or "grass" in drawn, said + ": the sea as it lies")
				elif lie.any(func(terrain: String) -> bool: return terrain in PunyTerrain.RIM_GROUNDS):
					rimmed += 1
					assert_gte(kept.rim_at(corner), 0, said + ": the cliff stands in it")
					assert_false("grass" in drawn and "grass" not in lie, said + ": no grass at its foot")
					assert_false("cliff" in drawn, said + ": the water runs on under it")
				else:
					assert_true("cliff" in drawn, said + ": the cliff's own rim")
					assert_eq(kept.rim_at(corner), -1, said)
	assert_gt(rimmed, 20, "Saltmere's sea and beach meet the ridge's rock at its corners (%d)" % rimmed)
	assert_gt(open, 100, "and past its edges its sea runs on (%d)" % open)


func test_a_maps_masks_are_laid_out_with_its_neighbours() -> void:
	var reach := _map("overworld")
	var salt := _map("saltmere")
	var reach_kept := KeptGround.of(reach, reach.grid, MapView.EDGE_PAD)
	var salt_kept := KeptGround.of(salt, salt.grid, MapView.EDGE_PAD)
	var laid := Seam.masks_beside("saltmere", salt_kept.water_image, {"overworld": reach_kept.water_image})
	var m := Seam.MASK_MARGIN
	assert_eq(laid.get_size(), salt.size + Vector2i.ONE * 2 * m)
	assert_eq(laid.get_pixel(m + 55, m), salt_kept.water_image.get_pixel(55, 0), "its own")
	assert_eq(laid.get_pixel(m + 55, m - 1).r, 0.0, "the Reach's rock over its sea, not the sea carried on")
	assert_eq(laid.get_pixel(m - 1, m + 30).r, 0.0, "the ridge: dry, so the sea foams at its cliffs")
	assert_eq(salt_kept.water_image.get_pixel(0, 30).r, 1.0, "where Saltmere's sea meets it")
	var mirror := Seam.water_beside({"overworld": reach_kept.water_image, "saltmere": salt_kept.water_image})
	assert_eq(mirror["origin"], Vector2i.ZERO)
	assert_eq((mirror["image"] as Image).get_size(), Vector2i(96, 98), "the reflections read both, laid out in the plane")


## A region's tone reads the same on both sides of a line: Frostgate's snow
## laid out beside the Reach's ground and the Reach's beside Frostgate's
## agree cell for cell, and the Reach's pines along the line whiten as
## Frostgate's do (only there: its own keep their green).
func test_a_regions_tone_reads_the_same_across_a_line() -> void:
	var reach := _map("overworld")
	var frost := _map("frostgate")
	var reach_kept := KeptGround.of(reach, reach.grid, MapView.EDGE_PAD)
	var frost_kept := KeptGround.of(frost, frost.grid, MapView.EDGE_PAD)
	assert_true(frost_kept.crowns_toned, "under snow the pines whiten")
	assert_false(reach_kept.crowns_toned)
	var m := Seam.MASK_MARGIN
	var from_reach := Seam.masks_beside("overworld", reach_kept.tint_image, {"frostgate": frost_kept.tint_image})
	var from_frost := Seam.masks_beside("frostgate", frost_kept.tint_image, {"overworld": reach_kept.tint_image})
	var crowns_reach := Seam.masks_beside("overworld", null, {"frostgate": frost_kept.tint_image}, reach.size)
	var crowns_frost := Seam.masks_beside("frostgate", frost_kept.tint_image, {}, frost.size)
	var toned := 0
	for y in range(-m, m):
		for x in range(40 - m, 96 + m):
			var plane := Vector2i(x, y)
			var at_reach := plane - ReachPlane.origin("overworld") + Vector2i(m, m)
			var at_frost := plane - ReachPlane.origin("frostgate") + Vector2i(m, m)
			assert_eq(from_reach.get_pixelv(at_reach), from_frost.get_pixelv(at_frost), "the tone at plane %s" % plane)
			assert_eq(crowns_reach.get_pixelv(at_reach), crowns_frost.get_pixelv(at_frost), "the pines' tone at plane %s" % plane)
			if y < 0 and x >= 40 and x < 96 and crowns_reach.get_pixelv(at_reach).a > 0.0:
				toned += 1
	assert_gt(toned, 100, "Frostgate's snow, read beside the Reach")
	assert_eq(from_reach.get_pixel(m + 30, m - 1).a, 0.0, "west of Frostgate the ridge, untoned")


## Along every line (PIX-330) each map's masks laid out with its
## neighbours' hold every map's own mask where that map lies, cell for cell,
## and the ridge's nothing: no row or column of a region's tone dropped,
## shifted or left out at any line.
func test_every_maps_masks_are_laid_whole_along_its_lines() -> void:
	var kept := {}
	for map_id: String in ReachPlane.maps():
		kept[map_id] = KeptGround.of(_map(map_id), _map(map_id).grid, MapView.EDGE_PAD)
	var m := Seam.MASK_MARGIN
	var lines := 0
	for map_id: String in ReachPlane.maps():
		var beside := {}
		for other: String in ReachPlane.maps():
			if other != map_id and ReachPlane.rect_of(map_id).grow(m).intersects(ReachPlane.rect_of(other)):
				beside[other] = (kept[other] as KeptGround).tint_image
		lines += beside.size()
		var laid := Seam.masks_beside(map_id, (kept[map_id] as KeptGround).tint_image, beside)
		var first := ReachPlane.origin(map_id) - Vector2i(m, m)
		var wrong: Array[Vector2i] = []
		for y in laid.get_height():
			for x in laid.get_width():
				var there := ReachPlane.at(first + Vector2i(x, y))
				var want := Color(0, 0, 0, 0) if there.is_empty() else (kept[there["map"]] as KeptGround).tint_image.get_pixelv(there["cell"])
				if laid.get_pixel(x, y) != want:
					wrong.append(first + Vector2i(x, y))
		assert_eq(wrong.slice(0, 5), [], "%s: its masks laid as each map has them (%d plane cells off)" % [map_id, wrong.size()])
	assert_eq(lines, 22, "the Reach beside its six regions both ways, the regions that lie near one another, and the bay beside the Offing")


## The pines run on over every line (PIX-587): the crowns lean in the wind
## and the ground under them stands, so the map drawn over the other ended
## its pines a fraction of a pixel inside its ground's edge, and a thin line
## of its bare grass ran down the pines where the Reach meets the Mirefen
## (overworld col 0, rows 27 to 29: `--map overworld --at 8,33`). Each map's
## pad keeps, on its first corners past the line, the very crowns the other
## draws there, its ground and cliffs gone; further in, nothing.
func test_the_pines_run_on_over_every_line() -> void:
	var grids := {}
	var kept := {}
	var burnt := {}
	for map_id: String in ReachPlane.maps():
		grids[map_id] = _map(map_id).grid
		kept[map_id] = KeptGround.of(_map(map_id), _map(map_id).grid, MapView.EDGE_PAD)
		burnt[map_id] = (kept[map_id] as KeptGround).burnt_read
	var lines := {}
	for map_id: String in ReachPlane.maps():
		for other: String in ReachPlane.maps():
			if other != map_id and ReachPlane.rect_of(map_id).grow(MapView.EDGE_PAD + 2).intersects(ReachPlane.rect_of(other)):
				lines[[map_id, other]] = Seam.stitch(map_id, other, grids, kept[map_id], MapView.EDGE_PAD, burnt)
	var carried := 0
	var overs := {}
	for line: Array in lines:
		var map_id: String = line[0]
		var other: String = line[1]
		var theirs: Dictionary = lines[[other, map_id]]
		var over := Seam.crowns_over(map_id, other, lines[line], theirs, kept[other])
		overs[line] = over
		var first := Rect2i(-Vector2i.ONE, ReachPlane.size_of(map_id) + Vector2i.ONE * 3)
		var shift := ReachPlane.origin(map_id) - ReachPlane.origin(other)
		for cell: Vector2i in lines[line]:
			if lines[line][cell] != [-1, -1, -1]:
				assert_eq(over[cell], lines[line][cell], "%s past %s at %s: the line's own" % [map_id, other, cell])
			elif not first.has_point(cell):
				assert_eq(over[cell], [-1, -1, -1], "%s past %s at %s: its pad goes" % [map_id, other, cell])
			else:
				var at := cell + shift
				var drawn: int = theirs[at][1] if theirs.has(at) else (kept[other] as KeptGround).crown_at(at)
				assert_eq(over[cell], [-1, drawn, -1], "%s past %s at %s: %s's crown, no ground" % [map_id, other, cell, other])
				carried += int(drawn >= 0)
	assert_gt(carried, 0, "pines carried over the lines")
	for y in range(27, 30):
		assert_eq(lines[["overworld", "mirefen"]][Vector2i(-1, y)], [-1, -1, -1], "the Reach's own pad goes at row %d" % y)
		assert_gte(overs[["overworld", "mirefen"]][Vector2i(-1, y)][1], 0, "the Reach's pines run on into the Mirefen's at row %d" % y)


## Burnt rock grows no pines (PIX-308), along a line too (PIX-332: where
## Blackiron's road meets the Ash Fields', the line's corners were crowned
## with green pines over the burnt rock either side).
func test_burnt_rock_grows_no_pines_along_a_line() -> void:
	var grids := {"overworld": _map("overworld").grid, "blackiron": _map("blackiron").grid}
	var burnt := {}
	var kept := {}
	for map_id: String in grids:
		kept[map_id] = KeptGround.of(_map(map_id), _map(map_id).grid, MapView.EDGE_PAD)
		burnt[map_id] = (kept[map_id] as KeptGround).burnt_read
	for line: Array in [["overworld", "blackiron"], ["blackiron", "overworld"]]:
		var map_id: String = line[0]
		var origin := ReachPlane.origin(map_id)
		var in_burnt := func(changes: Dictionary) -> int:
			var count := 0
			for corner: Vector2i in changes:
				if changes[corner][1] < 0:
					continue
				var four: Array[Vector2i] = [corner + Vector2i(-1, -1), corner + Vector2i(0, -1), corner, corner + Vector2i(-1, 0)]
				if four.all(func(cell: Vector2i) -> bool: return Seam._burns(origin + cell, map_id, burnt)):
					count += 1
			return count
		var unburnt := Seam.stitch(map_id, line[1], grids, kept[map_id], MapView.EDGE_PAD)
		assert_gt(in_burnt.call(unburnt), 0, "%s: the rock burns along the line, walled in" % map_id)
		assert_eq(in_burnt.call(Seam.stitch(map_id, line[1], grids, kept[map_id], MapView.EDGE_PAD, burnt)), 0, "%s: and grows no pines there" % map_id)


## Every map's kept ground and its burn as it reads it (KeptGround.burnt_read).
func _kept_and_read() -> Array[Dictionary]:
	var kept := {}
	var reads := {}
	for map_id: String in ReachPlane.maps():
		kept[map_id] = KeptGround.of(_map(map_id), _map(map_id).grid, MapView.EDGE_PAD)
		reads[map_id] = (kept[map_id] as KeptGround).burnt_read
	return [kept, reads]


## The corners of plane rect `rect`, from a map's `origin`.
func _corners_of(rect: Rect2i, origin: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(rect.position.y, rect.end.y + 1):
		for x in range(rect.position.x, rect.end.x + 1):
			out.append(Vector2i(x, y) - origin)
	return out


## PIX-659: where the Reach meets Blackiron and the Mirefen, a line of two of
## them read the third's burnt rock as green and crowned it, a strip of pines
## one wide with the Reach's dead trees drawn across it (overworld 0,26). Each
## line stitched as Neighbours stitches it, with its two maps' burn, crowns
## no corner whose four cells all burn as the map holding each has them (the
## ridge between two maps as the map it takes after reads it), anywhere on the plane.
func test_no_line_crowns_rock_that_burns_where_three_maps_meet() -> void:
	var both := _kept_and_read()
	var kept: Dictionary = both[0]
	var reads: Dictionary = both[1]
	var crowned := 0
	for map_id: String in ReachPlane.maps():
		for other: String in ReachPlane.maps():
			if other == map_id or not ReachPlane.rect_of(map_id).grow(MapView.EDGE_PAD + 2).intersects(ReachPlane.rect_of(other)):
				continue
			var grids := {map_id: _map(map_id).grid, other: _map(other).grid}
			var changes := Seam.stitch(map_id, other, grids, kept[map_id], MapView.EDGE_PAD, {map_id: reads[map_id], other: reads[other]})
			var origin := ReachPlane.origin(map_id)
			for corner: Vector2i in _corners_of((ReachPlane.rect_of(other).grow(1)).intersection(ReachPlane.rect_of(map_id).grow(MapView.EDGE_PAD)), origin):
				if (changes[corner][1] if changes.has(corner) else (kept[map_id] as KeptGround).crown_at(corner)) < 0:
					continue
				crowned += 1
				var four: Array[Vector2i] = [corner + Vector2i(-1, -1), corner + Vector2i(0, -1), corner, corner + Vector2i(-1, 0)]
				assert_false(four.all(func(cell: Vector2i) -> bool: return Seam._burns(origin + cell, map_id, reads)), "%s beside %s crowns burnt rock at %s" % [map_id, other, origin + corner])
	assert_gt(crowned, 10, "the lines crown their pines")


## PIX-659: the ridge between two maps lay untoned, a bright green, under the
## burn between Blackiron and the Mirefen, a lawn ruled along its row beside
## the burnt farmstead. Laid with the maps' burn, its rock that burns is
## toned burnt rock, as the map it takes after reads it (PIX-661: its own
## rock, not that map's edge); the rest stays untoned.
func test_the_ridge_between_two_maps_is_toned_as_it_burns() -> void:
	var both := _kept_and_read()
	var kept: Dictionary = both[0]
	var reads: Dictionary = both[1]
	var beside := {}
	for map_id: String in ["blackiron", "mirefen"]:
		beside[map_id] = (kept[map_id] as KeptGround).tint_image
	var reach: KeptGround = kept["overworld"]
	var plain := Seam.masks_beside("overworld", reach.tint_image, beside)
	var laid := Seam.masks_beside("overworld", reach.tint_image, beside, Vector2i.ZERO, {"overworld": reads["overworld"], "blackiron": reads["blackiron"], "mirefen": reads["mirefen"]})
	var first := ReachPlane.origin("overworld") - Vector2i.ONE * Seam.MASK_MARGIN
	# The tone as a mask's pixel holds it.
	var pixel := Image.create(1, 1, false, laid.get_format())
	pixel.set_pixel(0, 0, Color(PunyTerrain.TINTS["burnt_rock"], PunyTerrain.KIND_TONE))
	var tone := pixel.get_pixel(0, 0).to_rgba32()
	var toned := 0
	var left := 0
	for x in range(-Seam.MASK_MARGIN, 0):
		var cell := Vector2i(x, 26)
		var after := ReachPlane.between(cell)
		var burns := (reads[after["map"]] as Dictionary).has(cell - ReachPlane.origin(after["map"]))
		assert_eq(plain.get_pixelv(cell - first), Color(0, 0, 0, 0), "%s untoned laid with no burn" % cell)
		assert_eq(laid.get_pixelv(cell - first).to_rgba32(), tone if burns else 0, "%s toned as %s reads it" % [cell, after["map"]])
		toned += int(burns)
		left += int(not burns)
	assert_gt(toned, 0, "burnt ridge by the farmstead")
	assert_gt(left, 0, "and green")


## PIX-659's review: with no map beside it, Blackiron read its own masks,
## its edge's tone carried on past it, so the ridge's burnt cells by the
## Mirefen, uncrowned, lay as a lawn. A map of the plane alone reads them
## laid out past its edges as beside a map (Seam.masks_alone): its edge
## carried on as before, and the rock there that burns as its crowns read it
## toned burnt rock.
func test_a_map_alone_tones_the_rock_that_burns_past_its_edges() -> void:
	var m := Seam.MASK_MARGIN
	var image := Image.create(3, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	image.set_pixel(0, 0, Color(1, 0, 0, 1))
	image.set_pixel(2, 1, Color(0, 0, 1, 1))
	var laid := Seam.masks_alone(image, {Vector2i(1, -2): true, Vector2i(-m - 1, 0): true})
	var pixel := Image.create(1, 1, false, laid.get_format())
	pixel.set_pixel(0, 0, Color(PunyTerrain.TINTS["burnt_rock"], PunyTerrain.KIND_TONE))
	var tone := pixel.get_pixel(0, 0)
	assert_eq(laid.get_size(), Vector2i(3 + 2 * m, 2 + 2 * m), "laid a margin round it")
	assert_eq(laid.get_pixel(0, 0), Color(1, 0, 0, 1), "its corner carried on")
	assert_eq(laid.get_pixel(laid.get_width() - 1, laid.get_height() - 1), Color(0, 0, 1, 1), "and the far one")
	assert_eq(laid.get_pixel(m + 1, 0), Color(0, 0, 0, 0), "its edge carried on")
	assert_eq(laid.get_pixelv(Vector2i(1, -2) + Vector2i(m, m)), tone, "the burnt rock past it toned")
	var blackiron := _map("blackiron")
	var kept := KeptGround.of(blackiron, blackiron.grid, MapView.EDGE_PAD)
	assert_eq(kept.mask_margin, m, "on the plane its own masks are laid out")
	assert_eq(kept.tint_map.get_size(), Vector2(blackiron.size + Vector2i.ONE * 2 * m), "the tone's too")
	var burnt := 0
	for x in blackiron.size.x:
		var cell := Vector2i(x, blackiron.size.y)
		var burns := Seam._burns(ReachPlane.to_plane("blackiron", cell), "blackiron", {"blackiron": kept.burnt_read})
		assert_eq(kept.burnt_past.has(cell), burns, "the ridge's rock at %s toned as it burns" % cell)
		burnt += int(burns)
	assert_gt(burnt, 0, "the ridge burns by the farmstead")


## PIX-660: from inside the Mirefen, Blackiron's open ash past its north
## edge lay a lime lawn above a straight grey band of burnt rock: alone its
## masks carried the Mirefen's edge on there, and beside the Reach they held
## nothing where Blackiron wasn't drawn. Both lay the maps beside it as
## their files tone them (KeptGround.beside_image), as Blackiron's own mask
## does but for its fringe, and its rock burnt as the Mirefen reads it.
func test_a_map_reads_the_maps_beside_it_toned_where_they_are_not_drawn() -> void:
	var m := Seam.MASK_MARGIN
	var mirefen := _map("mirefen")
	var blackiron := _map("blackiron")
	var reach := _map("overworld")
	var mire := KeptGround.of(mirefen, mirefen.grid, MapView.EDGE_PAD)
	var black := KeptGround.of(blackiron, blackiron.grid, MapView.EDGE_PAD)
	var over := KeptGround.of(reach, reach.grid, MapView.EDGE_PAD)
	var alone := mire.tint_map.get_image()
	var beside := Seam.masks_beside("mirefen", mire.tint_image, {"overworld": over.tint_image}, Vector2i.ZERO, {}, mire.beside_image)
	var first := ReachPlane.origin("mirefen") - Vector2i(m, m)
	var toned := 0
	for y in range(first.y, first.y + m):
		for x in range(first.x, first.x + alone.get_width()):
			var at := ReachPlane.at(Vector2i(x, y))
			if at.is_empty() or at["map"] != "blackiron":
				continue
			var cell: Vector2i = at["cell"]
			var own := Vector2i(x, y) - ReachPlane.origin("mirefen")
			if PunyTerrain.tone_at(black.tint_image, cell) == "fringe" or blackiron.grid[cell] == "mountain" and mire.burnt_read.has(own) != black.burnt.has(cell):
				continue
			var theirs := black.tint_image.get_pixelv(cell)
			for laid: Image in [alone, beside]:
				assert_eq(laid.get_pixel(x - first.x, y - first.y), theirs, "Blackiron's %s under the Mirefen's mask %s" % [cell, "alone" if laid == alone else "beside the Reach"])
			toned += int(theirs.a > 0.0 and blackiron.grid[cell] != "mountain")
	assert_gt(toned, 0, "Blackiron's open ash toned")


## Every road out of a map is a way through (PIX-332, Tom: "difficile de
## passer ici"): from the line OPENING cells in, at least two lanes side by
## side are open ground, nothing standing in them (decor, a camp, a rock),
## the map planned as the world enters it and the story's gates open.
func test_every_road_out_is_a_way_two_cells_wide() -> void:
	const OPENING := 6
	var roads := 0
	for map_id: String in ReachPlane.maps():
		var data := MapData.load_by_id(map_id)
		MapView.new(data, null).plan(data.spawn)
		var gated := {}
		for gate: Dictionary in Gates.on(map_id):
			for cell: Vector2i in Gates.cells_of(gate):
				gated[cell] = true
		var open := func(cell: Vector2i) -> bool:
			return WorldTiles.is_walkable(data.tile_at(cell)) and (not data.covered.has(cell) or gated.has(cell))
		for road: Dictionary in Seam.roads_out(data):
			roads += 1
			var way: Dictionary = road["way"]
			var out: Vector2i = way["out"]
			var lanes: Array = (way["cells"] as Array).filter(func(at: Vector2i) -> bool:
				return range(OPENING).all(func(k: int) -> bool: return open.call(at - out * k)))
			var side_by_side := lanes.any(func(at: Vector2i) -> bool: return lanes.has(at + Vector2i(absi(out.y), absi(out.x))))
			assert_true(side_by_side, "%s's road to %s: two lanes open %d cells in (%s)" % [map_id, road["to"], OPENING, lanes])
	assert_eq(roads, 12)


## PIX-663: four cells of the crowns tiled were one pine in a ruled
## grid past every map's edge, a block of it the screen's height west of the
## Frostgate. The ridge is rock under a mixed wood now, a tile wider than
## most of the screen (a tree comes again once at most), no two cells alike.
func test_the_ridge_is_rock_under_a_mixed_wood() -> void:
	var ridge := Seam.ridge_texture().get_image()
	var cells := ridge.get_width() / MapView.TILE
	assert_eq(ridge.get_height(), ridge.get_width(), "square, tiled")
	assert_gte(cells, 24, "a tile wider than most of the screen")
	var seen := {}
	for y in cells:
		for x in cells:
			seen[hash(ridge.get_region(Rect2i(x * MapView.TILE, y * MapView.TILE, MapView.TILE, MapView.TILE)).get_data())] = true
	assert_eq(seen.size(), cells * cells, "no two cells of the ridge alike")
	assert_eq(Seam.bounds_of(["overworld", "saltmere"]), Rect2i(0, 0, 96, 98))


## PIX-664: drawn together, the Frostgate's masks left the ridge past its
## west line untoned, so its snow stopped dead on the line, ruled down the
## screen; and the Reach's left its burnt pad there, which its crowns read
## burnt and leave bare, a flat lime lawn under the pines (only the ridge
## between two maps was toned). Each map's masks, beside the other and alone,
## lay the ridge as it lies (KeptGround.ridge_image): under the snow where it
## comes (PunyTerrain.snows_at), else the rock its crowns read burnt toned
## burnt rock; and the crowns' masks whiten there too. The rock under the
## snow never burns (AshLand.Burning: no fire went there), so its woods stand.
func test_the_ridge_lies_under_its_snow_and_its_burn() -> void:
	var m := Seam.MASK_MARGIN
	var reach := _map("overworld")
	var frost := _map("frostgate")
	var kept := {
		"overworld": KeptGround.of(reach, reach.grid, MapView.EDGE_PAD),
		"frostgate": KeptGround.of(frost, frost.grid, MapView.EDGE_PAD),
	}
	var burnt := {}
	for map_id: String in kept:
		burnt[map_id] = (kept[map_id] as KeptGround).burnt_read
	var pixel := Image.create(2, 1, false, Image.FORMAT_RGBA8)
	pixel.set_pixel(0, 0, Color(PunyTerrain.TINTS["snow"], PunyTerrain.KIND_TONE))
	pixel.set_pixel(1, 0, Color(PunyTerrain.TINTS["burnt_rock"], PunyTerrain.KIND_TONE))
	var snow := pixel.get_pixel(0, 0)
	var burn := pixel.get_pixel(1, 0)
	var counts := {}
	for map_id: String in kept:
		var own: KeptGround = kept[map_id]
		var other: String = "frostgate" if map_id == "overworld" else "overworld"
		var theirs: KeptGround = kept[other]
		var beside := Seam.masks_beside(map_id, own.tint_image, {other: theirs.tint_image}, Vector2i.ZERO, burnt, own.beside_image, own.ridge_image)
		var crowns := Seam.masks_beside(map_id, own.crown_image, {other: theirs.crown_image}, (_map(map_id)).size, {}, null, own.ridge_snow_image)
		var laid := {"beside": beside, "alone": own.tint_map.get_image()}
		var first := ReachPlane.origin(map_id) - Vector2i(m, m)
		for y in beside.get_height():
			for x in beside.get_width():
				var plane := first + Vector2i(x, y)
				if not ReachPlane.at(plane).is_empty() or not ReachPlane.between(plane).is_empty():
					continue
				var cell := plane - ReachPlane.origin(map_id)
				var white := PunyTerrain.snows_at(plane)
				assert_false(white and own.burnt_read.has(cell), "%s reads no burn under the snow at %s" % [map_id, plane])
				for how: String in laid:
					var tone: Color = (laid[how] as Image).get_pixel(x, y)
					if white:
						assert_eq(tone, snow, "%s's mask %s whitens the ridge at %s" % [map_id, how, plane])
					elif own.burnt_past.has(cell):
						assert_eq(tone, burn, "%s's mask %s burns the ridge at %s" % [map_id, how, plane])
				if white:
					assert_eq(crowns.get_pixel(x, y), snow, "%s's crowns whiten at %s" % [map_id, plane])
				var kind := "snow" if white else ("burn" if own.burnt_past.has(cell) else "")
				counts[map_id + " " + kind] = int(counts.get(map_id + " " + kind, 0)) + 1
	assert_gt(int(counts.get("frostgate snow", 0)), 400, "the Frostgate's ridge under its snow (%s)" % counts)
	assert_gt(int(counts.get("overworld snow", 0)), 20, "and the Reach's beside it")
	assert_gt(int(counts.get("overworld burn", 0)), 20, "the Reach's burnt pad toned")


## PIX-664: past the Frostgate's pad the ridge's tile was a green and autumn
## wood under its falling snow. Where the snow lies (PunyTerrain.snow_mask:
## off a snowfield, its own cells too, for a map not drawn) the ridge is drawn
## in its snowy tile over the green (Neighbours, shaders/ridge_snow): the
## Frostgate's own woods, its snowy trees, on rock and crowns toned as
## the snow tones them; as square as the green, no two cells alike.
func test_the_ridge_is_snowy_where_the_snow_lies() -> void:
	var green := Seam.ridge_texture().get_image()
	var white := Seam.ridge_texture(Seam.RIDGE_SNOWY).get_image()
	assert_eq(white.get_size(), green.get_size(), "laid as the green")
	var cells := white.get_width() / MapView.TILE
	var seen := {}
	for y in cells:
		for x in cells:
			seen[hash(white.get_region(Rect2i(x * MapView.TILE, y * MapView.TILE, MapView.TILE, MapView.TILE)).get_data())] = true
	assert_eq(seen.size(), cells * cells, "no two cells of the snowy ridge alike")
	var leafy := func(image: Image) -> int:
		var count := 0
		for y in image.get_height():
			for x in image.get_width():
				var c := image.get_pixel(x, y)
				# A leaf's yellow green or an autumn orange, no snowy pine's.
				if c.a > 0.5 and (c.g > c.b + 0.2 and c.g > c.r or c.r > c.b + 0.2 and c.r > c.g):
					count += 1
		return count
	var light := func(image: Image) -> float:
		var sum := 0.0
		for y in image.get_height():
			for x in image.get_width():
				sum += image.get_pixel(x, y).get_luminance()
		return sum / (image.get_width() * image.get_height())
	assert_lt(leafy.call(white), leafy.call(green) / 3, "its green and autumn leaves gone (%d of %d)" % [leafy.call(white), leafy.call(green)])
	assert_gt(light.call(white), light.call(green) + 0.15, "under the snow")
	var laid := PunyTerrain.snow_mask()
	var rect: Rect2i = laid["rect"]
	var field := ReachPlane.rect_of("frostgate")
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var cell := Vector2i(x, y)
			if field.has_point(cell):
				assert_gt((laid["image"] as Image).get_pixelv(cell - rect.position).a, 0.5, "the Frostgate's own cells snowy, drawn or not")
	assert_true(rect.encloses(field.grow(PunyTerrain.SNOW_RIDGE_REACH)), "the mask holds all the snow comes")
