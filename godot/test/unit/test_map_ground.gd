extends GutTest
## The map screen's drawn chart (MapGround): its stamps are where the sheet
## holds them, and what's drawn is what the maps hold, where they hold it.

const ROCK := ["giant", "mount", "peak", "crag"]


## The Reach's page, every map on it, `known` as far as `discovered` says.
func _reach() -> Array[Dictionary]:
	var everywhere := {}
	Atlas.walk_all(everywhere)
	return _on(Atlas.sheets(Atlas.REACH, everywhere, "overworld"))


func _on(sheets: Array[Dictionary]) -> Array[Dictionary]:
	for sheet: Dictionary in sheets:
		sheet["map"] = MapData.load_by_id(sheet["id"])
	return sheets


func _chart(sheets: Array[Dictionary]) -> MapGround.Chart:
	var cells := Vector2i.ZERO
	for sheet: Dictionary in sheets:
		cells = cells.max(sheet["at"] + sheet["map"].size)
	return MapGround.chart(sheets, cells, Atlas.tile_px(cells, MapScreen.MAP_BOX), {})


## The tile at page px `at`, "" off the maps.
func _tile(sheets: Array[Dictionary], at: Vector2, px: float) -> String:
	var cell := Vector2i((at / px).floor())
	for sheet: Dictionary in sheets:
		if (sheet["map"] as MapData).grid.has(cell - sheet["at"]):
			return sheet["map"].grid[cell - sheet["at"]]
	return ""


func test_the_stamps_are_where_the_sheet_holds_them() -> void:
	var art := MapGround.SHEET.get_image()
	var y := 0
	for kind: String in MapGround.STAMPS:
		var shape: Array = MapGround.STAMPS[kind]
		assert_eq(shape[0], y, "%s's row under the one before" % kind)
		for variant in int(shape[3]):
			var box := Rect2i(variant * (shape[1] + 1), shape[0], shape[1], shape[2])
			assert_true(Rect2i(Vector2i.ZERO, art.get_size()).encloses(box), "%s %d on the sheet" % [kind, variant])
			assert_false(art.get_region(box).is_invisible(), "%s %d drawn" % [kind, variant])
			assert_true(art.get_region(Rect2i(box.end.x, y, 1, shape[2])).is_invisible(), "%s %d clear of the next" % [kind, variant])
		y += int(shape[2]) + 1
	assert_eq(y, art.get_height(), "and no row the game doesn't know")
	assert_eq(int(MapGround.STAMPS["mark"][3]), MapPainting.MARKS.size(), "a stamp for every mark")
	assert_eq(int(MapGround.STAMPS["sign"][3]), MapGround.SIGNS.size(), "and for every shop")


func test_what_is_drawn_stands_on_its_own_ground() -> void:
	var sheets := _reach()
	var page := _chart(sheets)
	var wrong := []
	var kinds := {}
	for thing: Array in page.things:
		var kind: String = thing[0]
		var box: Rect2i = thing[2]
		var foot := Vector2(box.position.x + box.size.x / 2.0, box.end.y - 1)
		kinds[kind] = kinds.get(kind, 0) + 1
		var under := _tile(sheets, foot, page.px)
		var fits := true
		if kind in ROCK:
			# Its foot's middle, or the pixel beside it: it stands on whole ones.
			fits = [-1, 0, 1].any(func(aside: int) -> bool: return _tile(sheets, foot + Vector2(aside, 0), page.px) in ["mountain", ""])
		elif kind in ["ship", "serpent"]:
			fits = under in PunyTerrain.WATERS
		elif kind == "house":
			fits = _tile(sheets, Vector2(box.get_center()), page.px).begins_with("roof")
		elif kind == "wall":
			fits = _tile(sheets, Vector2(box.get_center()), page.px) == "wall"
		if not fits:
			wrong.append([kind, under, foot])
	assert_eq(wrong, [], "each on its own ground")
	for kind: String in ROCK + ["tree", "pine", "reed", "house", "wall", "span", "ship", "serpent"]:
		assert_gt(kinds.get(kind, 0), 0, "%s on the Reach's page" % kind)


func test_each_landmark_stands_at_its_door() -> void:
	var sheets := _reach()
	var page := _chart(sheets)
	var stand := {}
	for thing: Array in page.things:
		if thing[0] in MapGround.LANDMARKS.values():
			assert_false(stand.has(thing[0]), "one %s" % thing[0])
			stand[thing[0]] = thing
	assert_eq(stand.size(), MapGround.LANDMARKS.size(), "every landmark on the Reach's page")
	for sheet: Dictionary in sheets:
		var map: MapData = sheet["map"]
		for door: Vector2i in map.portals:
			var kind: String = MapGround.LANDMARKS.get(map.portals[door]["mapId"], "")
			if kind != "":
				var at: Vector2 = (Vector2(door + sheet["at"]) + Vector2.ONE / 2.0) * page.px
				assert_true(Rect2(stand[kind][2]).grow(1.0).has_point(at), "%s at its door" % kind)
				assert_eq(stand[kind][4] == -1, kind == MapGround.FAMED, "%s: %s" % [kind, "known to all" if kind == MapGround.FAMED else "once it's seen"])


func test_the_village_hangs_out_its_shops_boards() -> void:
	var sheets: Array[Dictionary] = [{"id": "town", "at": Vector2i.ZERO}]
	var page := _chart(_on(sheets))
	var boards := page.things.filter(func(thing: Array) -> bool: return thing[0] == "sign")
	var shops: Array = (sheets[0]["map"] as MapData).portals.values().map(func(to: Dictionary) -> String: return to.get("mapId", "")).filter(func(id: String) -> bool: return MapGround.SIGNS.has(id))
	assert_gt(shops.size(), 3)
	assert_eq(boards.size(), shops.size(), "a board a shop")
	assert_eq(boards.map(func(thing: Array) -> int: return thing[1]).filter(func(which: int) -> bool: return which in shops.map(func(id: String) -> int: return MapGround.SIGNS[id])).size(), shops.size(), "each its own")
	assert_false(page.plan, "the village no cave")
	var cave: Array[Dictionary] = [{"id": "icecave_lake", "at": Vector2i.ZERO}]
	var plan := _chart(_on(cave))
	assert_true(plan.plan, "and a cave drawn as a plan")
	var ice: Vector2i = (cave[0]["map"] as MapData).grid.find_key("ice")
	assert_eq(plan.washes.get_pixelv(ice).to_rgba32(), MapGround.WASHES["ice"].to_rgba32(), "its frozen lake on it")
	assert_eq(plan.washes.get_pixelv((cave[0]["map"] as MapData).spawn).to_rgba32(), MapGround.FLOORS["icecave"].to_rgba32(), "on its own floor")


## A hero sees two cells round them: from a shop's doorstep, a strip of its
## roof. The shop is on the map from then on, whole, and its board with it.
func test_a_house_seen_from_its_doorstep_is_drawn_whole() -> void:
	var sheets := _on([{"id": "town", "at": Vector2i.ZERO}] as Array[Dictionary])
	var map: MapData = sheets[0]["map"]
	var page := _chart(sheets)
	var shops := 0
	for door: Vector2i in map.portals:
		if not MapGround.SIGNS.has(map.portals[door].get("mapId", "")):
			continue
		shops += 1
		var found := {}
		Discovery.discover_around(found, map, door + Vector2i.DOWN)
		var seen := MapGround.known(page, sheets, found, {})
		var step := (Vector2(door) + Vector2.ONE / 2.0) * page.px
		for kind: String in ["house", "sign"]:
			var there := page.things.filter(func(thing: Array) -> bool: return thing[0] == kind and Rect2(thing[2]).grow_side(SIDE_BOTTOM, page.px * 4).grow(page.px).has_point(step))
			assert_gt(there.filter(func(thing: Array) -> bool: return seen[thing[4]] == 255).size(), 0, "%s: its %s" % [map.portals[door]["mapId"], kind])
	assert_gt(shops, 3)


## The ranges and the sea run on past the maps, fading, where the ground
## beside them has been seen; nothing unseen shows, and never on a map.
func test_the_ranges_run_on_past_the_maps() -> void:
	var sheets := _reach()
	var page := _chart(sheets)
	assert_gt(page.beyond.size() / 3, 500, "ranges round the maps")
	var taken := 0
	for i in range(0, page.beyond.size(), 3):
		var cell := Vector2(page.beyond[i] % page.cells.x, page.beyond[i] / page.cells.x)
		if _tile(sheets, (cell + Vector2.ONE / 2.0) * page.px, page.px) != "":
			taken += 1
	assert_eq(taken, 0, "none over a map's own ground")
	assert_eq(MapGround.known(page, sheets, {}, {}).count(0), page.cells.x * page.cells.y, "nothing seen, nothing shown")
	# From the middle of the Ashenreach no edge is in sight.
	var middle := {}
	Discovery.discover_around(middle, sheets[0]["map"], Vector2i(48, 30))
	var seen := MapGround.known(page, sheets, middle, {})
	assert_eq(seen.size() - seen.count(0), middle["overworld"].size(), "the ground seen and no more")
	var everywhere := {}
	Atlas.walk_all(everywhere)
	seen = MapGround.known(page, sheets, everywhere, {})
	for i in range(0, page.beyond.size(), 3):
		assert_between(int(seen[page.beyond[i]]), 1, 254, "fading, cell %d" % page.beyond[i])


## A page of its own runs on into the parchment round it as what stands at
## its edge does: the village's fields and woods past its wall, never the
## wall; the Mountain Road's range on both sides.
func test_a_map_alone_runs_on_past_its_edge() -> void:
	for map_id: String in ["town", "mountain_road"]:
		var sheets := _on([{"id": map_id, "at": Vector2i.ZERO}] as Array[Dictionary])
		var map: MapData = sheets[0]["map"]
		var px := Atlas.tile_px(map.size, MapScreen.MAP_BOX)
		Atlas.centre(sheets, map.size, MapScreen.MAP_BOX / px)
		var page := MapGround.chart(sheets, Vector2i((MapScreen.MAP_BOX / px).ceil()), px, {})
		assert_gt(page.beyond.size(), 0, map_id)
		var on := {}
		for i in range(0, page.beyond.size(), 3):
			on[page.washes.get_pixel(page.beyond[i] % page.cells.x, page.beyond[i] / page.cells.x).to_rgba32()] = true
		assert_false(on.has(MapGround.WASHES["wall"].to_rgba32()), "%s: no wall past the wall" % map_id)
		var past := page.things.filter(func(thing: Array) -> bool: return thing[5] is int and thing[5] > 0).map(func(thing: Array) -> String: return thing[0])
		assert_true(("tree" if map_id == "town" else "peak") in past, "%s: it runs on" % map_id)


## What a dungeon plays with is no plain floor on its plan: black ice is
## ice, a tide's channel is water, and a raft lies across it as a jetty does.
func test_what_a_dungeon_plays_with_is_drawn_as_it_is() -> void:
	for place: Array in [["icecave", "glaze", "ice"], ["seacave", "ford", "shore"], ["seacave", "raft", "span"]]:
		var sheets := _on([{"id": place[0], "at": Vector2i.ZERO}] as Array[Dictionary])
		var page := _chart(sheets)
		var spans := page.things.filter(func(thing: Array) -> bool: return thing[0] == "span").map(func(thing: Array) -> int: return thing[4])
		var grid: Dictionary = (sheets[0]["map"] as MapData).grid
		var cells := grid.keys().filter(func(cell: Vector2i) -> bool: return grid[cell] == place[1])
		assert_gt(cells.size(), 0, "%s has its %s" % [place[0], place[1]])
		for cell: Vector2i in cells:
			if place[2] == "span":
				assert_true(cell.y * page.cells.x + cell.x in spans, "%s at %s" % [place[1], cell])
			else:
				assert_eq(page.washes.get_pixelv(cell).to_rgba32(), MapGround.WASHES[place[2]].to_rgba32(), "%s at %s" % [place[1], cell])


## Worked out once: the same page again is the same chart, and a village
## grown is another.
## A set piece (a boss's table, BossRooms) blocks many cells and is one thing.
func test_a_set_piece_is_inked_once_and_whole() -> void:
	for map_id: String in ["seacave_grotto", "shafts_blackseam", "cellars_hall"]:
		var sheets := _on([{"id": map_id, "at": Vector2i.ZERO}])
		var map := sheets[0]["map"] as MapData
		var blocked := map.grid.keys().filter(func(cell: Vector2i) -> bool: return map.grid[cell] == "wreck")
		var page := _chart(sheets)
		var pieces := page.things.filter(func(thing: Array) -> bool: return thing[0] == MapGround.SET_PIECES[map_id][0])
		assert_eq(pieces.size(), 1, map_id)
		for cell: Vector2i in blocked:
			assert_true(Rect2(pieces[0][2]).has_point((Vector2(cell) + Vector2.ONE / 2.0) * page.px), "%s: %s under it" % [map_id, cell])


func test_a_page_is_worked_out_once() -> void:
	var sheets := _reach()
	assert_true(is_same(_chart(sheets), _chart(_reach())), "kept")
	var before := _chart(sheets)
	(sheets[0]["map"] as MapData).grid[Vector2i(50, 60)] = "water"
	assert_false(is_same(_chart(sheets), before), "a map changed is another chart")
