extends GutTest
## Pixelheim's yards and square by its age (PIX-382): every piece stands
## where it's placed at every age, clear of every villager, path, door and
## spot the story uses, never closing a way; each age is richer than the
## last and keeps what the one before had.

const Hamlets := preload("res://test/unit/test_hamlet.gd")


## The town at `age` as MapView plans it: its houses (their cells roof,
## what they leave open grass), its props' feet covered, and its yards
## laid with every townsfolk's wish of its ages standing (PIX-642): {map,
## kept, grown, built, planned}.
static func _town(age: int) -> Dictionary:
	var map := MapData.load_tiered("town", Town.projects_through(age), 1)
	var built := PunyTown.plan(map.grid, Hamlet.house_style("town"))
	for cell: Vector2i in built["pieces"]:
		if not String(map.grid[cell]).begins_with("door"):
			map.grid[cell] = "roof"
	for cell: Vector2i in built["freed"]:
		map.grid[cell] = "grass"
	for prop: Dictionary in PunyProps.plan(map.grid)["props"]:
		if (prop["foot"] as Rect2).has_area():
			for cell: Vector2i in prop["covers"]:
				map.covered[cell] = true
	var kept := Hamlet.kept_on(map)
	kept.merge(Yards.kept())
	var grown := Yards.plan(map, built["pieces"], age, false, wishes_through(age))
	return {"map": map, "kept": kept, "grown": grown, "built": built, "planned": Hamlet.plan(map, kept, grown)}


## Every townsfolk's wish of the ages up to `age` (PIX-642).
static func wishes_through(age: int) -> Array[String]:
	var out: Array[String] = []
	for entry: Dictionary in Town.works():
		if entry.has("wish") and int(entry["wish"]) <= age:
			out.append(entry["id"])
	return out


func test_every_piece_stands_where_it_is_placed_at_every_age() -> void:
	for age in Town.MAX_TIER + 1:
		var town := _town(age)
		assert_eq(town["planned"]["pieces"].size(), town["grown"].size(), "age %d: no piece left out" % age)


func test_each_age_is_richer_and_keeps_the_last() -> void:
	var before := {}
	var count := -1
	for age in Town.MAX_TIER + 1:
		var cells := {}
		for piece: Dictionary in _town(age)["planned"]["pieces"]:
			cells[piece["cell"]] = true
		assert_gt(cells.size(), count, "age %d is richer than the one before" % age)
		for cell: Vector2i in before:
			assert_true(cells.has(cell), "age %d keeps %s" % [age, cell])
		before = cells
		count = cells.size()
	assert_eq(_town(0)["planned"]["pieces"].size(), 0, "the Ashes are bare")


func test_nothing_stands_in_anyone_s_way() -> void:
	for age in Town.MAX_TIER + 1:
		var town := _town(age)
		var map: MapData = town["map"]
		for cell: Vector2i in town["planned"]["blocks"]:
			assert_false(town["kept"].has(cell), "age %d: %s keeps clear of villagers, boards and the post" % [age, cell])
			assert_does_not_have(Hamlet.WAYS, map.tile_at(cell), "age %d: %s off the paths and the square" % [age, cell])
			assert_false(map.tile_at(cell + Vector2i.UP).begins_with("door"), "age %d: %s is no door's step" % [age, cell])
		var reached := Hamlets._reach(map, map.spawn)
		for cell: Vector2i in town["planned"]["blocks"]:
			map.covered[cell] = true
		var after := Hamlets._reach(map, map.spawn)
		for cell: Vector2i in reached:
			if cell not in town["planned"]["blocks"]:
				assert_true(after.has(cell), "age %d: %s still reached from the spawn" % [age, cell])


func test_every_window_is_in_flower_in_the_city() -> void:
	var windows := {}
	var city := _town(Town.MAX_TIER)
	for cell: Vector2i in city["built"]["pieces"]:
		if city["built"]["pieces"][cell] == PunyTown.WINDOW:
			windows[cell] = true
	assert_gt(windows.size(), 10, "the town has windows")
	var boxed := Yards.window_boxes(city["built"]["pieces"], Town.MAX_TIER)
	assert_eq(boxed.size(), windows.size(), "every window in flower in the City")
	assert_lt(Yards.window_boxes(city["built"]["pieces"], 1).size(), windows.size() / 2, "a few in the Hamlet")


func test_a_piece_by_a_house_waits_for_the_house() -> void:
	# In the Ashes only the hall stands: nothing by the ruins.
	var ashes := MapData.load_tiered("town", [], 1)
	for entry: Dictionary in Yards.plan(ashes, {}, Town.MAX_TIER):
		assert_eq(entry.get("by", Yards.HALL), Yards.HALL, "%s waits for its house" % entry["cell"])


## The market by the age (PIX-382 step 4): one bare stall in the Hamlet,
## then the map's own two counters and ours beside them (PunyProps' stalls),
## fuller each age and no two selling alike, and by the City four stalls with
## a cart parked by them (the review found it south of the square, out of
## their sight).
func test_the_market_fills_with_each_age() -> void:
	var before := 0
	var stalls := []
	for age in range(1, Town.MAX_TIER + 1):
		var town := _town(age)
		var laid: Array = town["planned"]["pieces"].filter(func(piece: Dictionary) -> bool: return piece.get("set", "") == "market")
		var map := MapData.load_tiered("town", Town.projects_through(age), 1)
		var on_map: Array = PunyProps.plan(map.grid)["props"].filter(func(prop: Dictionary) -> bool: return prop["kind"] == "stall")
		stalls = (laid + on_map).map(func(piece: Dictionary) -> String: return piece["art"]).filter(func(art: String) -> bool: return art.begins_with("stall_"))
		var sold := {}
		for art: String in stalls:
			assert_false(sold.has(art), "age %d: %s on one stall alone" % [age, art])
			sold[art] = true
		assert_gt(laid.size() + on_map.size(), before, "age %d's market is fuller" % age)
		if age == 1:
			assert_eq(stalls, ["stall_empty"], "the Hamlet's one stall stands bare")
		before = laid.size() + on_map.size()
	stalls.sort()
	assert_eq(stalls, ["stall_bread", "stall_cloth", "stall_fish", "stall_greens"], "the City's four stalls")
	var cart: Vector2i = Yards.MARKET.filter(func(entry: Dictionary) -> bool: return entry.get("art", "") == "handcart")[0]["cell"]
	var standing := Yards.MARKET.filter(func(entry: Dictionary) -> bool: return String(entry.get("art", "")).begins_with("stall_"))
	assert_true(standing.any(func(entry: Dictionary) -> bool:
		var off: Vector2i = entry["cell"] + Vector2i.RIGHT - cart
		return maxi(absi(off.x), absi(off.y)) <= 1), "the cart stands by the stalls")
	# On cells of its own, never before a stall's counter (PIX-639: parked
	# under the red stall, it stood over its front).
	for entry: Dictionary in standing:
		for x in 2:
			for y in range(0, 2):
				assert_false(entry["cell"] + Vector2i(x, y) in [cart, cart + Vector2i.RIGHT], "the cart clear of the stall at %s" % entry["cell"])


## The market is never choked: on any day at any age, no stall's picture
## stands over another's counter (the visitors' stood a row before the
## town's own), nor over a keeper.
func test_no_stall_stands_over_another() -> void:
	for age in range(1, Town.MAX_TIER + 1):
		var map := MapData.load_tiered("town", Town.projects_through(age), 1)
		var stalls: Array = (PunyProps.plan(map.grid)["props"] + Yards.plan(map, {}, age, true)).filter(func(piece: Dictionary) -> bool: return String(piece.get("art", "")).begins_with("stall_"))
		for stall: Dictionary in stalls:
			# But for the tip of an awning.
			var drawn := Rect2(HamletArt.corner(stall["art"]) + Vector2(stall["cell"] * MapView.TILE), HamletArt.size(stall["art"])).grow(-4.0)
			for other: Dictionary in stalls:
				var counter := Rect2(other["cell"] * MapView.TILE, Vector2(2, 1) * MapView.TILE)
				assert_true(other == stall or not drawn.intersects(counter), "age %d: the stall at %s clear of the one at %s" % [age, stall["cell"], other["cell"]])
			for keeper: Dictionary in MarketDay.keepers(age):
				var body := Rect2(MapView.center(Vector2i(int(keeper["x"]), int(keeper["y"]))) - Vector2(5, 12), Vector2(10, 18))
				assert_false(drawn.intersects(body), "age %d: the stall at %s clear of %s" % [age, stall["cell"], keeper["id"]])


## PIX-639's review: nothing of the field grows beside or below the City's
## cart of fish (a pine's crown on 54,28 hid its east end), on the town as
## it's drawn.
func test_no_tree_grows_over_the_cart() -> void:
	var saved := [GameState.settlement.town_tier, GameState.settlement.projects.duplicate()]
	GameState.settlement.town_tier = Town.MAX_TIER
	GameState.settlement.projects.assign(Town.projects_through(Town.MAX_TIER))
	var root: Node2D = add_child_autofree(Node2D.new())
	var standing := Node2D.new()
	root.add_child(standing)
	var view := MapView.new(MapData.load_tiered("town", Town.projects_through(Town.MAX_TIER), 1), standing)
	view.plan(view.data.spawn)
	view.build(root)
	GameState.settlement.town_tier = saved[0]
	GameState.settlement.projects.assign(saved[1])
	var drawn: Array = view.hamlet["pieces"].filter(func(piece: Dictionary) -> bool: return piece.get("art", "") == "handcart" and piece.get("set", "") == "market")
	assert_eq(drawn.size(), 1, "the cart drawn in the City")
	for cell: Vector2i in drawn[0]["cells"] if drawn.size() == 1 else []:
		for side: Vector2i in CampsLayer.CLEARING:
			assert_false(view.field.has(cell + side), "no tree over the cart at %s" % (cell + side))


## The trades' signs stand by their doors and the planters along Upper
## Street and at the square, from the Town; the City has more of each.
func test_signs_and_planters_from_the_town() -> void:
	var counts := []
	for age in Town.MAX_TIER + 1:
		var sets := {"street": 0, "green": 0}
		for piece: Dictionary in _town(age)["planned"]["pieces"]:
			if sets.has(piece.get("set", "")):
				sets[piece["set"]] += 1
				assert_eq(piece["kind"], "stand", "%s stands and blocks" % piece["cell"])
		counts.append(sets)
	for age in 3:
		assert_eq(counts[age], {"street": 0, "green": 0}, "nothing before the Town at age %d" % age)
	assert_gt(counts[3]["green"], 0, "planters in the Town")
	assert_gt(counts[3]["street"], 0, "and the trades' signs")
	assert_gt(counts[4]["green"], counts[3]["green"], "more planters in the City")
	assert_gt(counts[4]["street"], counts[3]["street"], "and signs")
	for entry: Dictionary in Yards.GREEN:
		assert_eq(HamletArt.plain(entry["art"]), "planter", "%s: in a tub" % entry["cell"])


func test_every_piece_is_drawn() -> void:
	for piece: Dictionary in _town(Town.MAX_TIER)["planned"]["pieces"]:
		if piece.has("tile"):
			assert_between(int(piece["tile"]), 0, PunyTown.COLUMNS * PunyTown.ROWS - 1, "%s: a tile of the pack" % piece["cell"])
		elif piece.get("art", "") == "bunting":
			assert_eq(HamletArt.bunting(int(piece["line"])).get_width(), (int(piece["line"]) + 1) * MapView.TILE, "from lamp to lamp")
		elif piece.has("art"):
			assert_true(HamletArt.ours(piece["art"]) or not HamletArt.rows_of(piece["art"]).is_empty(), "%s is drawn" % piece["art"])


## PIX-524: no door keeps the same crate, the wood is split two ways, a
## lamp on a bracket hangs on bare wall at the end of a house's front (by
## its corner, never over a window or a door), and the square's corner
## lamps are lamps of the map that the City's bunting runs between.
func test_the_props_are_each_their_own() -> void:
	var town := _town(Town.MAX_TIER)
	var built: Dictionary = town["built"]["pieces"]
	var arts := {}
	var corners := 0
	for piece: Dictionary in town["planned"]["pieces"]:
		arts[piece.get("art", "")] = true
		if not piece.get("lamp", false):
			continue
		var cell: Vector2i = piece["cell"]
		corners += 1
		assert_eq(piece["kind"], "wall", "%s: hung on a wall" % cell)
		assert_does_not_have([PunyTown.WINDOW, PunyTown.DOOR], built.get(cell, -1), "%s: on bare wall" % cell)
		assert_ne(built.has(cell + Vector2i.LEFT), built.has(cell + Vector2i.RIGHT), "%s: at the end of its house's front" % cell)
		assert_false(built.has(cell + Vector2i.DOWN), "%s: on a front, the street before it" % cell)
	assert_eq(corners, 4, "four corners lit")
	for art: String in ["barrel_open", "barrel_apples", "sacks", "basket", "woodpile", "chopping_block"]:
		assert_true(arts.has(art), "%s laid" % art)
	var map := MapData.load_tiered("town", Town.projects_through(Town.MAX_TIER), Town.MAX_TIER)
	for cell: Vector2i in Yards.SQUARE_LAMPS:
		assert_eq(map.tile_at(cell), "lamp", "%s: a lamp of the map" % cell)
	var bunting: Dictionary = Yards.PIECES.filter(func(entry: Dictionary) -> bool: return entry.get("art", "") == "bunting")[0]
	assert_eq(bunting["cell"] + Vector2i.LEFT, Yards.SQUARE_LAMPS[0], "the bunting tied to the first")
	assert_eq(bunting["cell"] + Vector2i(int(bunting["line"]), 0), Yards.SQUARE_LAMPS[1], "and to the second")


## PIX-524's review: the square's lamp stands a cell taller than the post,
## a lantern either side, so nothing stands in the cells its picture reaches
## (the City's jug sat on the south-east one like a hat).
func test_nothing_stands_under_the_square_lamps() -> void:
	var size := WorldArt.size("things", "lamp_double")
	var up := ceili(float(size.y) / MapView.TILE) - 1
	var side := ceili((size.x - MapView.TILE) / 2.0 / MapView.TILE)
	for age in Town.MAX_TIER + 1:
		for piece: Dictionary in _town(age)["planned"]["pieces"]:
			if piece["kind"] != "stand":
				continue
			for cell: Vector2i in piece["cells"]:
				for lamp: Vector2i in Yards.SQUARE_LAMPS:
					var off := cell - lamp
					assert_false(absi(off.x) <= side and off.y >= -up and off.y <= 0, "age %d: %s stands in the lamp at %s" % [age, cell, lamp])


## PIX-525: ivy climbs the older houses' corners from the Village, more
## each age and keeping the last's: on a front's bare wall, never over a
## window, a door or what hangs there (a lantern, a lamp, a window box),
## only on a house that stood the age before, in tiles made up front.
func test_ivy_climbs_the_older_walls_more_each_age() -> void:
	var before := {}
	for age in Town.MAX_TIER + 1:
		var town := _town(age)
		var built: Dictionary = town["built"]["pieces"]
		var ivy := Yards.ivy(built, age)
		if age < 2:
			assert_eq(ivy.size(), 0, "age %d: no ivy yet" % age)
		else:
			assert_gt(ivy.size(), before.size(), "age %d: more ivy than the age before" % age)
		for cell: Vector2i in before:
			assert_true(ivy.has(cell), "age %d keeps the ivy at %s" % [age, cell])
		var hung := {}
		for piece: Dictionary in town["planned"]["pieces"]:
			if piece["kind"] == "wall":
				for cell: Vector2i in piece["cells"]:
					hung[cell] = true
		for cell: Vector2i in ivy:
			assert_true(built.has(cell) and not built.has(cell + Vector2i.DOWN), "age %d: the ivy at %s on a house's front" % [age, cell])
			assert_does_not_have([PunyTown.WINDOW, PunyTown.DOOR], built.get(cell, -1), "age %d: the ivy at %s on bare wall" % [age, cell])
			assert_false(hung.has(cell), "age %d: the ivy at %s clear of what hangs on the wall" % [age, cell])
			assert_has(PunyTown.pieces(), ivy[cell], "age %d: the ivy at %s made up front" % [age, cell])
		before = ivy
	for entry: Dictionary in Yards.IVY:
		var age := int(entry["age"])
		assert_gte(age, 2, "%s: from the Village" % entry["cell"])
		assert_true(_town(age - 1)["built"]["pieces"].has(entry["cell"]), "%s: on a house that stood the age before" % entry["cell"])
