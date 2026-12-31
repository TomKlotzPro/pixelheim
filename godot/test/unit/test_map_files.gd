extends GutTest
## The maps are edited by hand (their sketches in maps-src, or the JSON:
## tools/mapgen.py writes either from the other), so this is what keeps them
## whole (PIX-301: the checks the web edition's exporter ran as it wrote
## them): every file is a rectangle of known tiles with its spawn on
## open ground and its regions known; every way between maps leads to a map
## that exists and lands on open ground; every pack stands on open ground in
## an encounter region; the Reach's marsh patches have no ruler-straight edge.
## Every map file is checked, not a list: a new map is
## covered the day it is added. The village through its ages, and the ways
## and roads round them, are test_ways'; chests are test_interactables'.

const MAPS_DIR := "res://assets/maps"
## The file in the maps' folder that isn't a map.
const NOT_MAPS := ["interactables.json"]
## How many cells at most a marsh patch's edge on the Reach runs straight.
const MARSH_EDGE := 3


## Every map file's name less ".json": "overworld", "town_house@2".
func _files() -> Array[String]:
	var out: Array[String] = []
	for file: String in DirAccess.get_files_at(MAPS_DIR):
		if file.ends_with(".json") and not file in NOT_MAPS:
			out.append(file.trim_suffix(".json"))
	return out


## A map file as the game loads it: a bigger house's drawing by its file, any
## other through load_by_id (a dungeon floor dressed with its stairs).
func _load(file_id: String) -> MapData:
	if "@" in file_id:
		return MapData.load_from("%s/%s.json" % [MAPS_DIR, file_id])
	return MapData.load_by_id(file_id)


## Every map a hero can stand on: each file, each dungeon floor the depths
## plan rather than draw, and each home made from its row.
func _every_map() -> Array[String]:
	var out := _files()
	for dungeon_id: String in Depths.dungeons():
		for floor_def: Dictionary in Depths.floors(dungeon_id):
			if Depths.is_planned(String(floor_def["mapId"])):
				out.append(String(floor_def["mapId"]))
	out.append_array(Homes.all().keys())
	return out


func _exists(map_id: String) -> bool:
	return FileAccess.file_exists("%s/%s.json" % [MAPS_DIR, map_id]) or Depths.is_planned(map_id) or Homes.has(map_id)


func test_the_maps_folder_holds_every_map() -> void:
	var files := _files()
	assert_gt(files.size(), 30, "the maps were found")
	for map_id: String in ["overworld", "town", "town_house@3", "saltmere", "seacave", "keep"]:
		assert_has(files, map_id)


func test_every_map_file_is_a_whole_rectangle_of_known_tiles() -> void:
	for file_id: String in _files():
		var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("%s/%s.json" % [MAPS_DIR, file_id]))
		assert_eq(String(doc["id"]), file_id.get_slice("@", 0), "%s: its id is its file's name" % file_id)
		var width := int(doc["width"])
		var rows: Array = doc["tiles"]
		assert_eq(rows.size(), int(doc["height"]), "%s: as many rows as it is high" % file_id)
		var ragged := rows.filter(func(row: Array) -> bool: return row.size() != width)
		assert_eq(ragged.size(), 0, "%s: every row as wide as the map" % file_id)
		var unknown := {}
		for row: Array in rows:
			for tile: Variant in row:
				if not WorldTiles.TILE_INFO.has(tile):
					unknown[tile] = true
		assert_eq(unknown.keys(), [], "%s: only known tiles (WorldTiles.TILE_INFO)" % file_id)
		var map := _load(file_id)
		assert_true(map.is_walkable(map.spawn), "%s: its spawn %s is open ground" % [file_id, map.spawn])


func test_every_map_files_regions_are_its_size_and_known() -> void:
	for file_id: String in _files():
		var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("%s/%s.json" % [MAPS_DIR, file_id]))
		if not doc.has("regions"):
			continue
		var rows: Array = doc["regions"]
		assert_eq(rows.size(), int(doc["height"]), "%s: a region row for every row" % file_id)
		var unknown := {}
		for row: Array in rows:
			assert_eq(row.size(), int(doc["width"]), "%s: every region row as wide as the map" % file_id)
			for region: Variant in row:
				if region != null and Bestiary.region(String(region)).is_empty():
					unknown[region] = true
		assert_eq(unknown.keys(), [], "%s: only regions combat.json knows" % file_id)


func test_every_way_between_maps_lands_on_open_ground_of_a_map_that_exists() -> void:
	var ways := 0
	for file_id: String in _every_map():
		var map := _load(file_id)
		for cell: Vector2i in map.portals:
			ways += 1
			var target: Dictionary = map.portals[cell]
			assert_eq(String(target["kind"]), "map", "%s %s: a way leads to a map" % [file_id, cell])
			assert_true(Rect2i(Vector2i.ZERO, map.size).has_point(cell), "%s: the way at %s is on the map" % [file_id, cell])
			assert_true(WorldTiles.is_walkable(map.tile_at(cell)), "%s: the way at %s can be stepped on" % [file_id, cell])
			var to_id := String(target["mapId"])
			if not _exists(to_id):
				fail_test("%s %s leads to %s, which is no map" % [file_id, cell, to_id])
				continue
			var landing := Vector2i(int(target["x"]), int(target["y"]))
			# The house has rooms off it at its largest only.
			var there := Bearing.CASTLE if to_id == RoomArt.HOME and RoomArt.is_room(map.id) else to_id
			assert_true(
				_load(there).is_walkable(landing),
				"%s %s strands the hero at %s in %s" % [file_id, cell, landing, to_id]
			)
	assert_gt(ways, 80, "every map's ways were walked through")


func test_every_pack_stands_on_open_ground_in_an_encounter_region() -> void:
	var seen := {}
	var maps := {}
	for spawn: Dictionary in Bestiary._data()["spawns"]:
		var spawn_id := String(spawn["id"])
		assert_false(seen.has(spawn_id), "%s: a pack's id is its own" % spawn_id)
		seen[spawn_id] = true
		var map_id := String(spawn["mapId"])
		if not _exists(map_id):
			fail_test("%s stands on %s, which is no map" % [spawn_id, map_id])
			continue
		if not maps.has(map_id):
			maps[map_id] = MapData.load_by_id(map_id)
		var map: MapData = maps[map_id]
		var cell := Vector2i(int(spawn["x"]), int(spawn["y"]))
		assert_true(map.is_walkable(cell), "%s: open ground at %s %s" % [spawn_id, map_id, cell])
		assert_ne(map.region_at(cell), "", "%s: in an encounter region at %s %s" % [spawn_id, map_id, cell])
		assert_false(map.portals.has(cell), "%s: not on a way out at %s %s" % [spawn_id, map_id, cell])
		if spawn.has("species"):
			assert_false(Bestiary.monster(String(spawn["species"])).is_empty(), "%s: a known species" % spawn_id)
	assert_gt(seen.size(), 80, "every pack was looked at")


## How far east of `from` the run of `tile` in row `y` of `map` ends (west
## with `step` -1).
static func _run_ends(map: MapData, from: int, y: int, tile: String, step := 1) -> int:
	var x := from
	while map.tile_at(Vector2i(x, y)) == tile:
		x += step
	return x


## The longest run of rows in [top, bottom) whose `tile` ends on one column
## (rows where it doesn't begin at `from` break a run: a road through).
static func _longest_face(map: MapData, from: int, top: int, bottom: int, tile: String, step := 1) -> int:
	var longest := 0
	var run := 0
	var last := -1
	for y in range(top, bottom):
		var face := _run_ends(map, from, y, tile, step)
		run = run + 1 if face == last and face != from else int(face != from)
		last = face
		longest = maxi(longest, run)
	return longest


## The most columns side by side in `xs` whose rock, counted from row `from`
## a row at a time by `step`, runs as deep: a cliff's edge ruled along one
## row. A column with no rock there (a road's gap) breaks the run.
static func _longest_lip(map: MapData, xs: Array, from: int, step: int) -> int:
	var longest := 0
	var run := 0
	var last := -1
	for x: int in xs:
		var deep := 0
		while map.tile_at(Vector2i(x, from + deep * step)) == "mountain":
			deep += 1
		run = run + 1 if deep == last and deep > 0 else int(deep > 0)
		last = deep
		longest = maxi(longest, run)
	return longest


## PIX-571: the Reach's ridge by Blackiron's road stood on one ruled face,
## fourteen rows of it either side of the road, and its river ended on a bank
## four cells straight against the Deepwood's ridge. The ridge runs straight
## for no more than a marsh's edge may, and the river's head narrows on rock
## row by row, no two rows ending on one column. It still ends on rock on its
## whole width: round a head of grass the burnt bridge could be walked past
## (test_gates holds that too).
func test_the_ridge_by_blackiron_and_the_rivers_head_run_no_ruled_line() -> void:
	var reach := MapData.load_by_id("overworld")
	assert_between(_longest_face(reach, 0, 12, 28, "mountain"), 1, MARSH_EDGE, "the ridge's face by Blackiron's road")
	assert_eq(_longest_face(reach, 80, 28, 32, "water"), 1, "the river's head")
	for y in range(28, 32):
		var head := _run_ends(reach, 80, y, "water")
		assert_eq(reach.tile_at(Vector2i(head, y)), "mountain", "the river ends on rock in row %d" % y)


## PIX-637: the Reach's south rim began on one row from side to side, and
## seen from the north a cliff shows only its lip: a pale line ruled the
## screen's whole width over the wood by the Saltmere road. Its top steps
## down a row and back, as the ridge's face by Blackiron's road wanders, on
## one row for a marsh's edge at the most (the road's gap breaks it).
## PIX-640: its west and east rims, two cells of rock down the map under the
## north's mountains, were as ruled seen from inside; their edge steps in a
## cell and back the same way (the roads' gaps break it).
## PIX-645: and so do the rims across their lines, seen past them from
## inside the Reach: the Mirefen's east rim, the Deepwood's west rim and
## Greyhold's west rim below its road, beside the Ash.
## PIX-654: and the south face of that band, Saltmere's own top rows seen
## from inside Saltmere, steps up a row and back as its top does. PIX-659:
## and the faces of the band between Greyhold and the Deepwood.
func test_the_reachs_rims_run_no_ruled_line() -> void:
	var reach := MapData.load_by_id("overworld")
	assert_between(_longest_lip(reach, range(2, reach.size.x - 2), reach.size.y - 1, -1), 1, MARSH_EDGE, "the south rim's top")
	var saltmere := MapData.load_by_id("saltmere")
	assert_between(_longest_lip(saltmere, range(2, saltmere.size.x), 0, 1), 1, MARSH_EDGE, "the band's face over Saltmere")
	assert_between(_longest_face(reach, 0, 12, reach.size.y - 2, "mountain"), 1, MARSH_EDGE, "the west rim's edge")
	assert_between(_longest_face(reach, reach.size.x - 1, 12, reach.size.y - 2, "mountain", -1), 1, MARSH_EDGE, "the east rim's edge")
	var mirefen := MapData.load_by_id("mirefen")
	assert_between(_longest_face(mirefen, mirefen.size.x - 1, 2, mirefen.size.y - 2, "mountain", -1), 1, MARSH_EDGE, "the Mirefen's east rim's edge")
	var deepwood := MapData.load_by_id("deepwood")
	assert_between(_longest_face(deepwood, 0, 2, deepwood.size.y - 2, "mountain"), 1, MARSH_EDGE, "the Deepwood's west rim's edge")
	var greyhold := MapData.load_by_id("greyhold")
	assert_between(_longest_face(greyhold, 0, 30, greyhold.size.y - 2, "mountain"), 1, MARSH_EDGE, "Greyhold's west rim's edge below its road")
	# PIX-659: the band of rock between Greyhold and the Deepwood, each map's
	# rim and the ridge between them, east of the Ash's rim: its faces.
	assert_between(_longest_lip(greyhold, range(2, greyhold.size.x - 2), greyhold.size.y - 1, -1), 1, MARSH_EDGE, "Greyhold's south face over the Deepwood")
	assert_between(_longest_lip(deepwood, range(2, deepwood.size.x - 2), 0, 1), 1, MARSH_EDGE, "the Deepwood's north face under Greyhold")


## PIX-587: the river's west end, by the Mirefen, stopped on one straight
## bank four rows tall, a cut-off rectangle of water. It narrows on rock row
## by row as its head does, no two rows starting on one column.
func test_the_rivers_west_end_narrows_on_rock() -> void:
	var reach := MapData.load_by_id("overworld")
	var last := -1
	for y in range(28, 32):
		var x := 0
		while reach.tile_at(Vector2i(x, y)) != "water":
			x += 1
		assert_eq(reach.tile_at(Vector2i(x - 1, y)), "mountain", "the river starts on rock in row %d" % y)
		assert_ne(x, last, "rows %d and %d start on one column" % [y - 1, y])
		last = x


## PIX-601: where the west end's channel, two cells thick, meets the river,
## a white line ran straight down both its rows: rows 28 and 31 began on one
## column, so the deep water (no dry ground round it, where the pale
## shallows' foam stops) began on one column in both. It steps instead.
func test_the_rivers_west_end_deepens_on_no_one_column() -> void:
	var reach := MapData.load_by_id("overworld")
	var deep := func(cell: Vector2i) -> bool:
		for y in range(-1, 2):
			for x in range(-1, 2):
				if not PunyTerrain.is_wet(reach.tile_at(cell + Vector2i(x, y))):
					return false
		return true
	var starts: Array[int] = []
	for y: int in [29, 30]:
		var x := 0
		while not deep.call(Vector2i(x, y)):
			x += 1
		starts.append(x)
	assert_ne(starts[0], starts[1], "the deep water begins on one column in rows 29 and 30")


## Whether the line between `cell` and the cell a `step` past it is a marsh's
## edge: marsh on exactly one side.
static func _marsh_edge(map: MapData, cell: Vector2i, step: Vector2i) -> bool:
	return (map.tile_at(cell) == "marsh") != (map.tile_at(cell + step) == "marsh")


## The marsh is toned cell by cell, so a patch drawn as a rectangle showed as
## one, dark with a dithered rim, among wandering roads and banks (PIX-555: 10
## by 4 cells by the Mirefen's road, 6 by 2 by Saltmere's), as test_ash_land's
## LONGEST_EDGE keeps the Ash's edge from running straight.
func test_no_marsh_patch_on_the_reach_has_an_edge_ruled_straight() -> void:
	var reach := MapData.load_by_id("overworld")
	var longest := 0
	var at := Vector2i.ZERO
	for step: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
		var along := Vector2i(step.y, step.x)
		for cell: Vector2i in reach.grid:
			if not _marsh_edge(reach, cell, step) or _marsh_edge(reach, cell - along, step):
				continue
			var run := 1
			while _marsh_edge(reach, cell + along * run, step):
				run += 1
			if run > longest:
				longest = run
				at = cell
	assert_gt(longest, 0, "the Reach has marsh")
	assert_lte(longest, MARSH_EDGE, "a marsh's edge runs straight from %s" % at)
