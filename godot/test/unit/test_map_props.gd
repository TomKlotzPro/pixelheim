extends GutTest
## MapProps stands our own things (WorldArt's `things`) where the web's props were (PIX-137).
## The plan is pure names and feet: which thing each web tile becomes, how big ones claim their cells,
## fences joined to their neighbours, and that every foot keeps the hero's
## position out of the cells it blocks, on every town tier.

const TIERS := ["town", "town@2", "town@3", "town@4"]
## The part of each blocked cell a foot must cover (see MapProps).
const CORE := Rect2(4, 7, 8, 8)


## A grid from rows of letters.
func _grid(rows: Array) -> Dictionary:
	var names := {
		".": "grass", "=": "path", "W": "well", "L": "lamp", "S": "shrine", "b": "barrel",
		"c": "crate", "C": "counter", "#": "fence", "*": "flowers", "R": "roof",
	}
	var grid := {}
	for y in rows.size():
		for x in String(rows[y]).length():
			grid[Vector2i(x, y)] = names[rows[y][x]]
	return grid


func _only(plan: Dictionary) -> Dictionary:
	assert_eq(plan["props"].size(), 1)
	return plan["props"][0]


func test_a_well_in_the_paving_is_the_fountain() -> void:
	var fountain := _only(MapProps.plan(_grid([
		"=====",
		"==W==",
		"=====",
		"=====",
	])))
	assert_eq(fountain["kind"], "fountain")
	assert_eq(fountain["cell"], Vector2i(2, 1))
	assert_eq(fountain["covers"].size(), 9, "the basin and its steps")
	for y in 3:
		for x in 3:
			assert_has(fountain["covers"], Vector2i(1 + x, y), "three by three, the well's cell in the middle")


func test_a_well_on_the_grass_is_the_roofed_well() -> void:
	var well := _only(MapProps.plan(_grid([
		"....",
		"....",
		".W..",
	])))
	assert_eq(well["kind"], "well")
	assert_eq(well["art"], "well")
	# PIX-505: only the base blocked, and the hero stood on the roof.
	assert_eq(well["covers"], [Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, 1), Vector2i(2, 1), Vector2i(1, 2), Vector2i(2, 2)], "all it is drawn over blocks, roof and rim")
	assert_gt(WorldArt.size("things", "well").y, 2 * 16, "its roof reaches the third cell up")
	# Its body is the rim and the roof over it; only the rim is its foot,
	# which the night's shadows are cast from.
	assert_eq((well["foot"] as Rect2).size.y, 16.0, "the foot is the rim, a cell tall")
	assert_eq((well["foot"] as Rect2).merge(well["roof"]), Rect2(2, -32, 28, 48), "rim and roof: all it is drawn over")


func test_a_cramped_well_stays_one_cell() -> void:
	var well := _only(MapProps.plan(_grid(["=W="])))
	assert_eq(well["art"], "well_small")
	assert_eq(well["covers"], [Vector2i(1, 0)])


func test_a_counter_and_its_crate_are_one_stall() -> void:
	var plan := MapProps.plan(_grid(["Cc.Cb.C"]))
	var stalls: Array = plan["props"]
	assert_eq(stalls.size(), 3, "the crate and barrel joined their counters")
	assert_eq([stalls[0]["art"], stalls[0]["covers"]], [MapProps.STALLS[0], [Vector2i(0, 0), Vector2i(1, 0)]])
	assert_eq(stalls[1]["art"], MapProps.STALLS[1], "the next stall sells something else")
	assert_eq(stalls[2]["art"], "crate_open", "a lone counter")


func test_fences_join_their_neighbours() -> void:
	var arts := {}
	for prop: Dictionary in MapProps.plan(_grid([
		"###.",
		"#...",
		"#...",
		"###.",
	]))["props"]:
		arts[prop["cell"]] = prop["art"]
	assert_eq(arts[Vector2i(0, 0)], "fence_6", "corner: east and south")
	assert_eq(arts[Vector2i(1, 0)], "fence_10", "a run")
	assert_eq(arts[Vector2i(2, 0)], "fence_8", "the run's end")
	assert_true(arts[Vector2i(0, 1)] in ["fence_5_rail", "fence_5_down"], "up the screen, a rail")
	assert_true(arts[Vector2i(0, 2)] in ["fence_5", "fence_5_given"], "from one post to the next")
	assert_eq(arts[Vector2i(0, 3)], "fence_3", "corner: north and east")
	for cell: Vector2i in arts:
		assert_eq(MapProps.fence(arts.keys(), cell), arts[cell], "%s: joined the same by hand" % cell)


func test_flowers_lie_flat_and_never_block() -> void:
	var plan := MapProps.plan(_grid(["*.*"]))
	assert_eq(plan["props"], [])
	assert_true(plan["flat"][Vector2i(0, 0)] in MapProps.FLOWERS)
	assert_true(plan["drawn"].has(Vector2i(2, 0)), "the web's flowers are replaced")


func test_the_shrine_stands_and_blocks() -> void:
	var shrine := _only(MapProps.plan(_grid([".S."])))
	assert_eq(shrine["art"], "shrine")
	assert_true((shrine["foot"] as Rect2).has_area())


## Every prop the plan may stand has its picture in `things`, whole and with
## its foot on it.
func test_every_prop_has_its_picture() -> void:
	var arts := MapProps.STALLS + ["lamp_post", "shrine", "barrel", "crate", "crate_open", "fountain", "well", "well_small", "chest", "chest_open", "pouch"]
	for joins in 16:
		arts.append("fence_%d" % joins)
	for kind: String in ["rail", "given", "down"]:
		arts.append("fence_5_%s" % kind)
	for art: String in arts:
		assert_true(WorldArt.has("things", art), art)
		var foot := WorldArt.foot("things", art)
		assert_true(Rect2(Vector2.ZERO, WorldArt.size("things", art)).has_point(foot), "%s: its foot on its picture" % art)


## The rule every foot keeps: each cell it blocks has its middle-bottom inside
## the foot, so the hero's position never ends up inside a blocked cell.
func test_every_foot_covers_the_core_of_each_cell_it_blocks_on_every_tier() -> void:
	for id: String in TIERS:
		var data := _load(id)
		var plan := MapProps.plan(data.grid)
		assert_gt(plan["props"].size(), 10, id)
		for prop: Dictionary in plan["props"]:
			# What its body blocks: the foot, and the well's roof over it.
			var foot: Rect2 = (prop["foot"] as Rect2).merge(prop.get("roof", prop["foot"]))
			var origin := Vector2(prop["cell"] * 16)
			for cell: Vector2i in prop["covers"]:
				var core := Rect2(Vector2(cell * 16) + CORE.position, CORE.size)
				assert_true(Rect2(origin + foot.position, foot.size).encloses(core), "%s %s at %s" % [id, prop["kind"], cell])


func test_the_grown_town_has_its_fountain_and_both_stalls() -> void:
	var kinds := {}
	for prop: Dictionary in MapProps.plan(_load("town@4").grid)["props"]:
		kinds[prop["kind"]] = kinds.get(prop["kind"], 0) + 1
	assert_eq(kinds.get("fountain", 0), 1)
	assert_eq(kinds.get("well", 0), 1, "the old well by the square, roofed")
	assert_eq(kinds.get("stall", 0), 2)
	assert_eq(kinds.get("lamp", 0), 16, "the web's twelve and the grand avenue's four")


func test_covered_cells_stop_walkers() -> void:
	var data := _load("town@4")
	var fountain := Vector2i(31, 18)
	assert_true(data.is_walkable(fountain), "the web paves it")
	data.covered[fountain] = true
	assert_false(data.is_walkable(fountain), "the basin stands on it")


## A town as grown through an age ("town@3"), or any other map by id.
func _load(id: String) -> MapData:
	if id.begins_with("town@"):
		return MapData.load_tiered("town", Town.projects_through(int(id.get_slice("@", 1))), 1)
	return MapData.load_by_id(id)
