extends GutTest
## The map screen's pages (PIX-266): every map found is a page, in the
## world's order; each is drawn whole at a size to read; the waypoints are
## listed by the place they stand in; a page names its regions over what's
## been seen of them and its ways to other places once their doors are seen;
## the village is drawn in its walls on the Ashenreach. The Reach and
## its six regions are one page (PIX-269 step 7), each map at its place in
## the plane, none over another.


func _seen_all(map: MapData) -> Dictionary:
	var seen := {}
	for cell: Vector2i in map.grid:
		seen[cell] = true
	return seen


func _texts(labels: Array[Dictionary], way: bool) -> Array:
	return labels.filter(func(label: Dictionary) -> bool: return label["way"] == way).map(func(label: Dictionary) -> String: return label["text"])


func test_the_pages_are_the_maps_found_in_the_worlds_order() -> void:
	var discovered := {}
	Discovery.discover_around(discovered, MapData.load_by_id("greyhold"), Vector2i(2, 30))
	Discovery.discover_around(discovered, MapData.load_by_id("cellars"), Vector2i(2, 2))
	Discovery.discover_around(discovered, MapData.load_by_id("overworld"), Vector2i(48, 40))
	assert_eq(Atlas.pages(discovered, "town"), ["overworld", "town", "cellars"] as Array[String], "the hero's map is a page, found or not; Greyhold is on the Reach's")
	assert_eq(Atlas.pages(discovered, "town_inn"), ["town_inn", "overworld", "cellars"] as Array[String], "a room comes first")
	assert_eq(Atlas.pages(discovered, "greyhold"), ["overworld", "cellars"] as Array[String], "standing in a region, the Reach's page is theirs")
	assert_true(Atlas.found(discovered, "greyhold"))
	assert_false(Atlas.found(discovered, "frostgate"))
	for map_id: String in Atlas.ORDER:
		# A region dungeon's planned floor is laid out, not read (PIX-255).
		assert_true(FileAccess.file_exists("res://assets/maps/%s.json" % map_id) or Depths.is_planned(map_id), "%s is a map" % map_id)


func test_only_a_room_opens_on_the_place_outside() -> void:
	assert_eq(Atlas.outside(MapData.load_by_id("town_inn")).get("mapId"), "town")
	assert_eq(Atlas.outside(MapData.load_by_id("keep")).get("mapId"), "greyhold", "its door, not the stairs to the cellars")
	for map_id: String in Atlas.ORDER:
		if not Depths.is_planned(map_id):
			assert_eq(Atlas.outside(MapData.load_by_id(map_id)), {}, "%s has a page" % map_id)


func test_the_reach_and_its_regions_are_one_page() -> void:
	assert_eq(ReachPlane.maps()[0], Atlas.REACH, "the page goes by the plane's middle")
	for map_id: String in ReachPlane.maps():
		if map_id != Offing.MAP:
			assert_eq(Atlas.page_of(map_id), Atlas.REACH, "%s is on the Reach's page" % map_id)
	for map_id: String in [Offing.MAP, "town", "seacave", "shafts", "cellars", "icecave", "town_inn", "keep"]:
		assert_eq(Atlas.page_of(map_id), map_id, "%s keeps a page of its own" % map_id)
	assert_eq(Atlas.sheets("town", {}, "town"), [{"id": "town", "at": Vector2i.ZERO}] as Array[Dictionary], "a page of one map")


func test_every_map_of_the_plane_lies_at_its_offset_and_none_overlap() -> void:
	var everywhere := {}
	Atlas.walk_all(everywhere)
	var sheets := Atlas.sheets(Atlas.REACH, everywhere, "town")
	var ids: Array = sheets.map(func(sheet: Dictionary) -> String: return sheet["id"])
	assert_eq(ids, ReachPlane.maps().filter(func(id: String) -> bool: return id != Offing.MAP), "every map of the plane but the sea's, the Ashenreach first")
	var sizes := {}
	for sheet: Dictionary in sheets:
		sizes[sheet["id"]] = ReachPlane.size_of(sheet["id"])
		assert_eq(sheet["at"] - sheets[0]["at"], ReachPlane.origin(sheet["id"]), "%s where the plane puts it" % sheet["id"])
		assert_true(sheet["at"].x >= 0 and sheet["at"].y >= 0, "%s on the page" % sheet["id"])
	var page := Atlas.page_size(sheets, sizes)
	var low := Vector2i(1 << 20, 1 << 20)
	for sheet: Dictionary in sheets:
		low = low.min(sheet["at"])
		assert_true(Rect2i(Vector2i.ZERO, page).encloses(Rect2i(sheet["at"], sizes[sheet["id"]])), "%s whole on the page" % sheet["id"])
	assert_eq(low, Vector2i.ZERO, "the page framed to its maps")
	for i in sheets.size():
		for j in range(i + 1, sheets.size()):
			var a := Rect2i(sheets[i]["at"], sizes[sheets[i]["id"]])
			var b := Rect2i(sheets[j]["at"], sizes[sheets[j]["id"]])
			assert_false(a.intersects(b), "%s and %s drawn apart" % [sheets[i]["id"], sheets[j]["id"]])
	var px := Atlas.tile_px(page, MapScreen.MAP_BOX)
	assert_gte(px, 3.0, "the whole Reach at %.2f px a cell" % px)
	assert_lte(MapGround.page_px(page, px).x, int(MapScreen.MAP_BOX.x), "fits the window across")
	assert_lte(MapGround.page_px(page, px).y, int(MapScreen.MAP_BOX.y), "and down")


func test_the_page_frames_the_regions_found() -> void:
	var discovered := {}
	Discovery.discover_around(discovered, MapData.load_by_id("overworld"), Vector2i(16, 60))
	var alone := Atlas.sheets(Atlas.REACH, discovered, "overworld")
	assert_eq(alone, [{"id": "overworld", "at": Vector2i.ZERO}] as Array[Dictionary], "the Ashenreach alone, as its page always was")
	Discovery.discover_around(discovered, MapData.load_by_id("saltmere"), Vector2i(16, 2))
	var south := Atlas.sheets(Atlas.REACH, discovered, "overworld")
	assert_eq(south.size(), 2)
	assert_eq(south[1], {"id": "saltmere", "at": ReachPlane.origin("saltmere")}, "Saltmere under its road")
	var sizes := {"overworld": Vector2i(96, 64), "saltmere": ReachPlane.size_of("saltmere")}
	assert_eq(Atlas.page_size(south, sizes), Vector2i(96, 64 + sizes["saltmere"].y), "no room kept for a region not found")
	assert_eq(Atlas.sheets(Atlas.REACH, {}, "deepwood").size(), 2, "the region the hero stands in, found or not")


func test_the_reachs_page_names_its_regions_not_its_roads() -> void:
	var everywhere := {}
	Atlas.walk_all(everywhere)
	var sheets := Atlas.sheets(Atlas.REACH, everywhere, "overworld")
	var sizes := {}
	for sheet: Dictionary in sheets:
		sheet["map"] = MapData.load_by_id(sheet["id"])
		sizes[sheet["id"]] = sheet["map"].size
	var labels := Atlas.page_labels(sheets, everywhere)
	var places := _texts(labels, false)
	for region: String in ["saltmere", "mirefen", "blackiron", "frostgate", "greyhold", "deepwood"]:
		assert_true(Catalog.place_name(region) in places, "%s named on its ground" % region)
	assert_false(Catalog.place_name("overworld") in places, "the title names the Ashenreach")
	assert_true(Atlas.region_title("ash") in places, "and its own regions as before")
	var ways := _texts(labels, true)
	assert_true(Catalog.place_name("town") in ways, "the village's gate")
	for cave: String in ["seacave", "shafts", "cellars", "icecave"]:
		assert_true(Catalog.place_name(cave) in ways, "the way down to %s" % cave)
	# And the mountain's gate, onto its road (PIX-253 step 8).
	assert_true(Catalog.place_name("mountain_road") in ways, "the way up the mountain")
	assert_eq(ways.size(), 6, "no road between two maps on the page named")
	var page := Rect2(Vector2.ZERO, Vector2(Atlas.page_size(sheets, sizes)))
	for label: Dictionary in labels:
		assert_true(page.has_point(label["at"]), "%s on the page" % label["text"])


func test_a_way_off_the_page_leaves_from_its_last_map() -> void:
	var reach: Array = ReachPlane.maps()
	var gate := Bearing.way_out("overworld", "town")
	assert_eq(Atlas.way_off(reach, "greyhold", "town"), {"map": "overworld", "cell": gate}, "from Greyhold, the village's gate on the Ashenreach")
	assert_eq(Atlas.way_off(reach, "overworld", "cellars"), {"map": "greyhold", "cell": Bearing.way_out("greyhold", "cellars")}, "the cellars' door in Greyhold")
	assert_eq(Atlas.way_off(["town"], "town", "greyhold"), {"map": "town", "cell": Bearing.way_out("town", "greyhold")}, "a page of one map: its door that starts the way")
	assert_eq(Atlas.way_off(reach, "overworld", "nowhere"), {}, "no way there")


## PIX-614: the hero in Saltmere, headed for the village, the Captain's
## Hall's page showed a Goal on the crypt's door, its way up.
func test_another_page_shows_the_way_only_where_the_heros_way_crosses_it() -> void:
	var reach: Array = ReachPlane.maps()
	assert_eq(Atlas.way_in(["cellars_hall"], "saltmere", "town"), "", "the cellars are off the hero's way")
	assert_eq(Atlas.way_in(["cellars_crypt"], "cellars_hall", "town"), "cellars_crypt", "up from the hall, the crypt is on it")
	assert_eq(Atlas.way_in(reach, "cellars_hall", "town"), "greyhold", "and the Ashenreach's page from Greyhold")
	assert_eq(Atlas.way_in(["town"], "town", "saltmere"), "town", "the hero's own page")
	assert_eq(Atlas.way_in(["cellars_hall"], "saltmere", "nowhere"), "", "no way there")


func test_the_pages_turn_round() -> void:
	var pages: Array[String] = ["overworld", "town", "greyhold"]
	assert_eq(Atlas.turn(pages, "town", 1), "greyhold")
	assert_eq(Atlas.turn(pages, "greyhold", 1), "overworld", "round from the last to the first")
	assert_eq(Atlas.turn(pages, "overworld", -1), "greyhold", "and back")
	assert_eq(Atlas.turn(pages, "frostgate", 1), "overworld", "from nowhere, the first")


## Every page fills the same frame: its maps in the middle, each where it
## was beside the others.
func test_a_page_stands_in_the_middle_of_its_frame() -> void:
	var on_page: Array[Dictionary] = [{"id": "overworld", "at": Vector2i.ZERO}, {"id": "saltmere", "at": Vector2i(20, 64)}]
	Atlas.centre(on_page, Vector2i(96, 100), Vector2(120.5, 101.0))
	assert_eq(on_page[0]["at"], Vector2i(12, 0))
	assert_eq(on_page[1]["at"], Vector2i(32, 64))
	Atlas.centre(on_page, Vector2i(96, 100), Vector2(90, 90))
	assert_eq(on_page[0]["at"], Vector2i(12, 0), "never off it")


func test_every_page_is_drawn_at_a_size_to_read() -> void:
	for map_id: String in Atlas.ORDER:
		if ReachPlane.holds(map_id) and map_id != Atlas.REACH:
			continue
		var map := MapData.load_by_id(map_id)
		var px := Atlas.tile_px(map.size, MapScreen.MAP_BOX)
		# (The village is the widest of them, from its square to the castle's hill.)
		assert_between(px, MapGround.CLOSE if map_id == "town" else 7.0, float(Atlas.MAX_TILE), "%s at %.2f px a cell" % [map_id, px])
		assert_lte(MapGround.page_px(map.size, px).x, int(MapScreen.MAP_BOX.x), "%s fits the window across" % map_id)
		assert_lte(MapGround.page_px(map.size, px).y, int(MapScreen.MAP_BOX.y), "%s fits it down" % map_id)
	assert_eq(Atlas.tile_px(Vector2i(96, 64), MapScreen.MAP_BOX), 8.0, "the Ashenreach")


func test_the_waypoints_are_listed_by_their_place() -> void:
	var listed := Atlas.listed(Interactables.waypoints())
	assert_eq(listed.size(), Interactables.waypoints().size(), "every one")
	var places: Array[String] = []
	for waypoint: Dictionary in listed:
		if places.is_empty() or places[-1] != waypoint["mapId"]:
			assert_false(waypoint["mapId"] in places, "%s's waypoints together" % waypoint["mapId"])
			places.append(waypoint["mapId"])
	assert_eq(places, ["overworld", "town", "saltmere", "blackiron", "frostgate", "greyhold"] as Array[String], "in the world's order")
	assert_eq(listed[0]["id"], "town_gate", "the gate home first, as before")


func test_regions_are_named_only_where_a_map_has_several() -> void:
	assert_true(Atlas.names_regions(MapData.load_by_id("overworld")), "the ash, the woods and the marsh")
	for map_id: String in ["town", "greyhold", "frostgate", "saltmere", "blackiron", "cellars"]:
		assert_false(Atlas.names_regions(MapData.load_by_id(map_id)), "%s is its region" % map_id)
	assert_eq(Atlas.region_title("ash"), "The Ash Fields", "a name on a line of its own")


func test_a_page_names_its_regions_and_ways_out_once_seen() -> void:
	var overworld := MapData.load_by_id("overworld")
	# Where something is gathered is named before it is seen (PIX-560: a
	# card says the reed grows in the Sunken Marsh), each on its own ground.
	var unseen := Atlas.labels(overworld, {})
	assert_eq(_texts(unseen, true), [], "nothing seen, no way named")
	assert_eq(_texts(unseen, false), ["The Ash Fields", "The Whispering Forest", "The Sunken Marsh"], "its three regions grow something")
	assert_eq(unseen.map(func(label: Dictionary) -> String: return overworld.region_at(Vector2i(label["at"].floor()))), ["ash", "forest", "marsh"])
	var everything := Atlas.labels(overworld, _seen_all(overworld))
	var ways := _texts(everything, true)
	for map_id: String in ["town", "mirefen", "deepwood", "saltmere", "blackiron", "greyhold", "frostgate", "mountain_road"]:
		assert_true(Catalog.place_name(map_id) in ways, "the way to %s" % map_id)
	assert_eq(ways.size(), 8, "each once")
	assert_eq(_texts(everything, false), ["The Ash Fields", "The Whispering Forest", "The Sunken Marsh"], "its three regions")
	# Seen from the Mirefen Pass: its road, and only a corner of the marsh.
	var by_the_pass := {}
	Discovery.discover_around(by_the_pass, overworld, Vector2i(2, 32))
	var glimpsed := Atlas.labels(overworld, by_the_pass["overworld"])
	assert_eq(_texts(glimpsed, true), [Catalog.place_name("mirefen")])
	var marsh: Dictionary = glimpsed.filter(func(label: Dictionary) -> bool: return label["text"] == "The Sunken Marsh")[0]
	assert_eq(marsh["at"], unseen[2]["at"], "a corner of the marsh isn't the marsh: named over its middle still")
	# A region is named over what's been seen of it.
	var road := {}
	for x in range(30, 60):
		for y in range(8, 14):
			road[Vector2i(x, y)] = true
	var ash: Dictionary = Atlas.labels(overworld, road).filter(func(label: Dictionary) -> bool: return label["text"] == "The Ash Fields")[0]
	assert_true(Rect2(30, 8, 30, 6).has_point(ash["at"]), "the Ash Fields named where they were walked")


func test_a_region_names_its_way_home_and_its_cave() -> void:
	var greyhold := MapData.load_by_id("greyhold")
	var labels := Atlas.labels(greyhold, _seen_all(greyhold))
	assert_eq(_texts(labels, true), [Catalog.place_name("overworld"), Catalog.place_name("cellars")])
	assert_eq(_texts(labels, false), [], "Greyhold is the title's")
	var inn := Atlas.labels(MapData.load_by_id("town"), _seen_all(MapData.load_by_id("town")))
	assert_eq(_texts(inn, true), [Catalog.place_name("overworld")], "the town's doors into its rooms aren't ways out")


func test_labels_stay_on_the_page_and_clear_of_the_marks() -> void:
	var bounds := Vector2(672, 448)
	var size := Vector2(180, 18)
	for spot: Vector2 in [Vector2(3.5, 227), Vector2(661, 227), Vector2(339, 3), Vector2(115, 444), Vector2(339, 297), Vector2(10, 10)]:
		for way: bool in [true, false]:
			var at := Atlas.label_at(spot, size, bounds, way, 11.2)
			assert_true(Rect2(Vector2.ZERO, bounds).encloses(Rect2(at, size)), "%s on the page" % spot)
	var left := Atlas.label_at(Vector2(3.5, 227), size, bounds, true, 11.2)
	assert_gt(left.x, 3.5 + 11.2 / 2.0, "a way off the left edge named beside its door")
	var mark := Rect2(Vector2(339, 297), Vector2.ZERO).grow(8)
	var region := Atlas.label_at(Vector2(339, 297), size, bounds, false, 11.2, [mark])
	assert_false(Rect2(region, size).intersects(mark), "a region's name moves off a mark")
	var crowded: Array[Rect2] = [Rect2(Vector2.ZERO, bounds)]
	assert_eq(Atlas.label_at(Vector2(339, 297), size, bounds, false, 11.2, crowded), Atlas.NOWHERE, "or goes unsaid")


## PIX-403: the solver tries round the spot, ring on ring, so names crowded
## on one spot each find a place clear of the others by GAP; and a name
## stays inside the map it names while it fits there.
func test_crowded_names_each_find_a_clear_place() -> void:
	var bounds := Vector2(672, 448)
	var size := Vector2(120, 18)
	var taken: Array[Rect2] = [Rect2(Vector2(336, 224), Vector2.ZERO).grow(8)]
	for i in 8:
		var at := Atlas.label_at(Vector2(336, 224), size, bounds, i % 2 == 0, 11.2, taken)
		assert_ne(at, Atlas.NOWHERE, "name %d placed" % i)
		var rect := Rect2(at, size)
		assert_false(taken.any(func(other: Rect2) -> bool: return other.grow(Atlas.GAP).intersects(rect)), "name %d clear" % i)
		taken.append(rect)
	var region := Rect2(Vector2(300, 0), Vector2(372, 448))
	var edge := Atlas.label_at(Vector2(310, 100), size, bounds, false, 11.2, [], region)
	assert_true(region.encloses(Rect2(edge, size)), "kept inside its map, not over the next one's edge")
	var full: Array[Rect2] = [region]
	assert_eq(Atlas.label_at(Vector2(310, 100), size, bounds, false, 11.2, full, region), Atlas.NOWHERE, "never off it alone")
	# Rings full round the spot: the rest of its map, before it goes unsaid.
	var ringed: Array[Rect2] = [Rect2(Vector2(300, 0), Vector2(372, 300))]
	var far := Atlas.label_at(Vector2(310, 100), size, bounds, false, 11.2, ringed, region)
	assert_true(region.encloses(Rect2(far, size)) and far.y >= 300, "further down its own map")
	# A name wider than its strip: only mostly over it, never mostly over the next.
	var strip := Rect2(Vector2(300, 0), Vector2(100, 448))
	assert_eq(Atlas.label_at(Vector2(350, 100), size, bounds, false, 11.2, [], strip), Atlas.NOWHERE, "not wholly inside")
	var hung := Rect2(Atlas.label_at(Vector2(350, 100), size, bounds, false, 11.2, [], strip, true), size)
	assert_true(strip.has_point(hung.get_center()), "mostly over its strip")
	var left: Array[Rect2] = [Rect2(Vector2(0, 0), Vector2(340, 448))]
	assert_eq(Atlas.label_at(Vector2(350, 100), size, bounds, false, 11.2, left, strip, true), Atlas.NOWHERE, "or off, not on the next map")


func test_the_village_is_drawn_in_its_walls() -> void:
	var overworld := MapData.load_by_id("overworld")
	var village := Atlas.village(overworld, KeptGround.skyline(overworld))
	var block := Skyline.block(overworld.grid)
	assert_eq(village.size(), block.get_area(), "every cell of its block")
	assert_eq(village[Vector2i(48, 42)], "door", "its gate")
	for x in range(block.position.x, block.end.x):
		assert_true(village[Vector2i(x, block.end.y - 1)] in ["wall", "door"], "its rampart along the bottom")
	var roofs := village.values().filter(func(tile: String) -> bool: return tile.begins_with("roof"))
	assert_gt(roofs.size(), 20, "its houses")
	assert_gt(village.values().filter(func(tile: String) -> bool: return tile == "roof_slate").size(), 0, "each of its own roof")
	assert_eq(Atlas.village(MapData.load_by_id("greyhold"), {}), {}, "only where the village stands as a block")
