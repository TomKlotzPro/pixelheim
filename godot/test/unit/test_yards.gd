extends GutTest
## Pixelheim's yards and square by its age (PIX-382): every piece stands
## where it's placed at every age, clear of every villager, path, door and
## spot the story uses, never closing a way; each age is richer than the
## last and keeps what the one before had.

const Hamlets := preload("res://test/unit/test_hamlet.gd")


## The town at `age` as MapView plans it: its houses (their cells roof), its
## props' feet covered, and its yards laid with every townsfolk's wish of its
## ages standing (PIX-642) and the businesses `wings` grown: {map, kept, grown, planned}.
static func _town(age: int, rulings: Array[String] = [], wings := []) -> Dictionary:
	var map := MapData.load_tiered("town", Town.projects_through(age) + wings, 1)
	HouseArt.block(map.grid, MapHouses.houses(map.grid))
	for prop: Dictionary in MapProps.plan(map.grid)["props"]:
		if (prop["foot"] as Rect2).has_area():
			for cell: Vector2i in prop["covers"]:
				map.covered[cell] = true
	var kept := Hamlet.kept_on(map)
	kept.merge(Yards.kept())
	var grown := Yards.plan(map, age, false, wishes_through(age) + rulings)
	return {"map": map, "kept": kept, "grown": grown, "planned": Hamlet.plan(map, kept, grown)}


## The town at each age, then the City with the first answer to everything the
## crown is asked (Court), with the second and with the third, the Royal Gardens with each.
static func _towns() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for age in Town.MAX_TIER + 1:
		out.append(_town(age))
	out.append(_town(Town.MAX_TIER, Keepsakes.ALL))
	for nth in 3:
		var given: Array[String] = [Royal.GARDENS]
		for hearing: Dictionary in Town.court()["hearings"]:
			given.append(Court.key(hearing["id"], hearing["options"][mini(nth, hearing["options"].size() - 1)]["id"]))
		# The right hand's small quarrels, in the Village where they begin as in the City.
		var settled: Array[String] = []
		for case: Dictionary in Desk.data()["cases"]:
			settled.append(Desk.key(case["id"], case["options"][mini(nth, case["options"].size() - 1)]["id"]))
		out.append(_town(2, settled))
		# And the guardhouse, from the Town on.
		settled.append(Guard.HOUSE)
		out.append(_town(3, settled))
		given.append_array(settled + [Royal.YARD, "statue_of_the_five", "country", "school"])
		# What a week's share bought, and what Nell writes up.
		for ruling: Dictionary in Yards.RULINGS:
			if not (ruling["ruling"] as String).begins_with("court:") and not (ruling["ruling"] as String).begins_with("desk:"):
				given.append(ruling["ruling"])
		# And with every tale told, by its first answers, then by its last.
		for tale in Tales.all():
			given.append(Tales.KEY + tale["id"])
			for beat: Dictionary in tale["beats"]:
				if beat.has("choices"):
					given.append("%s%s:%s" % [Tales.KEY, tale["id"], beat["choices"][-nth]["id"]])
		out.append(_town(Town.MAX_TIER, given))
	return out


## Every townsfolk's wish of the ages up to `age` (PIX-642).
static func wishes_through(age: int) -> Array[String]:
	var out: Array[String] = []
	for entry: Dictionary in Town.works():
		if entry.has("wish") and int(entry["wish"]) <= age:
			out.append(entry["id"])
	return out


func test_every_piece_stands_where_it_is_placed_at_every_age() -> void:
	for town in _towns():
		var laid: Array = town["planned"]["pieces"].map(func(piece: Dictionary) -> Vector2i: return piece["cell"])
		var out: Array = town["grown"].filter(func(entry: Dictionary) -> bool: return entry["cell"] not in laid)
		assert_eq(out.map(func(entry: Dictionary) -> String: return "%s at %s" % [entry.get("art", entry.get("grows", "")), entry["cell"]]), [], "no piece left out")
		assert_eq(town["planned"]["pieces"].size(), town["grown"].size())


## Loras's verse was pinned up on the very cell of Tam's pot, a board in a fire (Tom,
## 2027-01-02): what an answer leaves in the town has its cell to itself, whatever
## else stands by then.
func test_what_an_answer_leaves_stands_on_nobodys_cell() -> void:
	var marks: Array[Dictionary] = []
	for quest: Dictionary in Quests.all():
		for option: Dictionary in quest.get("choice", {}).get("options", []):
			if option.get("mark", {}).get("mapId", "") == "town":
				marks.append(option["mark"])
	assert_gt(marks.size(), 1)
	for town in _towns():
		var taken := {Keepsakes.BY_RIVER: "Tam's pot", Keepsakes.BY_TENT: "Tam's pot"}
		for piece: Dictionary in town["planned"]["pieces"]:
			for cell: Vector2i in piece["cells"] if piece["kind"] not in ["flat", "hung"] else []:
				taken[cell] = piece.get("art", piece.get("grows", "a lamp"))
		for mark in marks:
			var at := Vector2i(int(mark["x"]), int(mark["y"]))
			assert_false(taken.has(at), "%s over %s" % [at, taken.get(at, "")])
			for cell: Vector2i in [at, at + Vector2i.DOWN]:
				assert_true(town["map"].is_walkable(cell), "%s: one can stand there and read it" % cell)


## Nothing of the yards is lost behind a roof (the washing hung behind the
## hero's own chimney, planters behind Vex's, the hay behind the steading): no
## house in front of a piece covers more than a corner of it, but for the shrub
## that stands behind Odo's on purpose.
func test_no_house_hides_what_stands_in_the_yards() -> void:
	for age in range(1, Town.MAX_TIER + 1):
		var houses := HouseArt.plan("town", MapData.load_tiered("town", Town.projects_through(age), 1).grid)
		for piece: Dictionary in _town(age)["planned"]["pieces"]:
			if piece["kind"] in ["flat", "hung"] or piece["kind"] == "wall" and piece.has("grows"):
				continue
			if not piece.has("art") and not piece.has("grows"):
				continue  # a street lamp, which is LampArt's
			var art: String = piece.get("art", piece.get("grows", ""))
			var family: String = Woods.FAMILY if piece.has("grows") else HamletArt.family(art)
			var foot := Vector2(piece["cell"] * MapView.TILE) + Vector2(piece["cells"].size() * MapView.TILE / 2.0, MapView.TILE) + Vector2(piece.get("shift", Vector2i.ZERO))
			for house: Dictionary in houses:
				var base := HouseArt.foot_of(house["rect"])
				if house["piece"] != "" and base.y > foot.y:
					assert_lt(_hidden(family, art, foot, HouseArt.family_of(house["piece"]), house["piece"], base), 0.15, "age %d: the %s at %s behind the %s" % [age, art, piece["cell"], house["piece"]])


## How much of the picture `art`, its foot at `foot`, the picture `over` of
## another, its foot at `base`, covers (0 to 1).
static func _hidden(family: String, art: String, foot: Vector2, of: String, over: String, base: Vector2) -> float:
	var behind := Rect2i(Vector2i((foot - WorldArt.foot(family, art)).round()), WorldArt.size(family, art))
	var front := Rect2i(Vector2i((base - WorldArt.foot(of, over)).round()), WorldArt.size(of, over))
	var shared := behind.intersection(front)
	if not shared.has_area():
		return 0.0
	var under := WorldArt.texture(family, art).get_image()
	var above := WorldArt.texture(of, over).get_image()
	var drawn := BitMap.new()
	drawn.create_from_image_alpha(under)
	var hidden := 0
	for y in range(shared.position.y, shared.end.y):
		for x in range(shared.position.x, shared.end.x):
			var at := Vector2i(x, y)
			hidden += int(drawn.get_bitv(at - behind.position) and above.get_pixelv(at - front.position).a > 0.1)
	return float(hidden) / drawn.get_true_bit_count()


func test_each_age_is_richer_and_keeps_the_last() -> void:
	var before := {}
	var count := -1
	for age in Town.MAX_TIER + 1:
		var cells := {}
		for piece: Dictionary in _town(age)["planned"]["pieces"]:
			# What the fire left, and what was saved from it, go with the Ashes.
			if not piece.has("art") or piece.get("until", -1) != 0:
				cells[piece["cell"]] = true
		assert_gt(cells.size(), count, "age %d is richer than the one before" % age)
		for cell: Vector2i in before:
			assert_true(cells.has(cell), "age %d keeps %s" % [age, cell])
		before = cells
		count = cells.size()
	assert_eq(_town(0)["planned"]["pieces"].map(func(piece: Dictionary) -> String: return piece.get("grows", piece.get("art", ""))), ["dead_3", "charred_heap", "saved", "apple_fruit", "apple"], "the Ashes have what the fire left, and the old oak bare")


func test_nothing_stands_in_anyone_s_way() -> void:
	var towns := _towns()
	for age in towns.size():
		var town := towns[age]
		var map: MapData = town["map"]
		var paved := {}
		for piece: Dictionary in town["planned"]["pieces"]:
			for cell: Vector2i in piece["cells"] if piece.get("paved", false) else []:
				paved[cell] = true
		for cell: Vector2i in town["planned"]["blocks"]:
			assert_false(town["kept"].has(cell), "age %d: %s keeps clear of villagers, boards and the post" % [age, cell])
			# The square is flags all over (`paved`): there, off where its folk walk.
			if paved.has(cell):
				assert_false(Streets.trodden("town").has(cell), "age %d: %s off the square's ways" % [age, cell])
			else:
				assert_does_not_have(Hamlet.WAYS, map.tile_at(cell), "age %d: %s off the paths and the square" % [age, cell])
			assert_false(map.tile_at(cell + Vector2i.UP).begins_with("door"), "age %d: %s is no door's step" % [age, cell])
		var reached := Hamlets._reach(map, map.spawn)
		for cell: Vector2i in town["planned"]["blocks"]:
			map.covered[cell] = true
		var after := Hamlets._reach(map, map.spawn)
		for cell: Vector2i in reached:
			if cell not in town["planned"]["blocks"]:
				assert_true(after.has(cell), "age %d: %s still reached from the spawn" % [age, cell])


## The crown's answer lays its piece in the place of what stood there: the
## smith has one anvil, on its mattress or off it.
func test_an_answer_takes_the_place_of_what_stood_there() -> void:
	for answer: Array in [[[], "anvil"], [["court:anvil:mattress"], "anvil_bed"]]:
		var given: Array[String] = []
		given.assign(answer[0])
		var there: Array = _town(Town.MAX_TIER, given)["planned"]["pieces"].filter(func(piece: Dictionary) -> bool: return piece["cell"] == Vector2i(64, 16))
		assert_eq(there.map(func(piece: Dictionary) -> String: return piece["art"]), [answer[1]])


## With the wings of the three businesses up (Town.wing), at every age: each is
## one house with its shop, under its own picture, on ground nobody has a place
## on; what the crown and the tales laid is still there to see, and no way is shut.
func test_a_wing_has_its_ground_to_itself() -> void:
	var wings := Town.deeds().keys()
	var asked: Array[String] = ["tale:last_bucket", "court:cushion:cat", "court:anvil:mattress", "court:anvil:strings"]
	var taken := Yards.kept().keys()
	for npc: Dictionary in Npcs.townsfolk():
		var evening: Dictionary = npc.get("evening", {})
		if evening.get("mapId", "") == "town":
			taken.append(Vector2i(int(evening["x"]), int(evening["y"])))
	for map_id: String in wings:
		var ground := Town.wing(map_id)
		assert_eq(taken.filter(ground.has_point), [], "nobody in %s's walls" % map_id)
	for age in range(1, Town.MAX_TIER + 1):
		var was := _town(age, asked)
		var town := _town(age, asked, wings)
		var homes := HouseArt.plan("town", MapData.load_tiered("town", Town.projects_through(age) + wings, 1).grid)
		for map_id: String in wings:
			var shop := Town.rect_of(Town.deeds()[map_id]["house"])
			assert_true(MapHouses.houses(MapData.load_tiered("town", Town.projects_through(age), 1).grid).any(func(home: Dictionary) -> bool: return home["rect"] == shop), "%s as it was" % map_id)
			var there := homes.filter(func(home: Dictionary) -> bool: return home["rect"] == Town.footprint(map_id)[0])
			assert_true(there.size() == 1 and String(there[0]["piece"]).ends_with(HouseArt.GROWN), "%s and its wing, one house" % map_id)
			assert_eq(Vector2(HouseArt.about(there[0]["piece"])["cells"][0], HouseArt.about(there[0]["piece"])["cells"][1]), Vector2(there[0]["rect"].size), "its picture as wide")
		for piece: Dictionary in town["grown"]:
			if piece.has("ruling") or piece.has("needs"):
				assert_has(town["planned"]["pieces"].map(func(laid: Dictionary) -> String: return laid.get("art", "")), piece["art"], "age %d: still to be seen" % age)
		var reached: Array[Dictionary] = []
		for each: Dictionary in [was, town]:
			for cell: Vector2i in each["planned"]["blocks"]:
				each["map"].covered[cell] = true
			reached.append(Hamlets._reach(each["map"], each["map"].spawn))
		for cell: Vector2i in reached[0]:
			if town["map"].is_walkable(cell) and not town["map"].covered.has(cell):
				assert_true(reached[1].has(cell), "age %d: %s still reached" % [age, cell])


func test_a_piece_by_a_house_waits_for_the_house() -> void:
	# In the Ashes only the hall stands: nothing by the ruins.
	var ashes := MapData.load_tiered("town", [], 1)
	for entry: Dictionary in Yards.plan(ashes, Town.MAX_TIER):
		assert_eq(entry.get("by", Yards.HALL), Yards.HALL, "%s waits for its house" % entry["cell"])


## The market by the age (PIX-382 step 4): one bare stall in the Hamlet,
## then the map's own two counters and ours beside them (MapProps' stalls),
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
		var on_map: Array = MapProps.plan(map.grid)["props"].filter(func(prop: Dictionary) -> bool: return prop["kind"] == "stall")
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
	# The greens' among them, a counter of the map's.
	var city := MapData.load_tiered("town", Town.projects_through(Town.MAX_TIER), 1)
	assert_true(standing.any(func(entry: Dictionary) -> bool:
		var off: Vector2i = entry["cell"] + Vector2i.RIGHT - cart
		return maxi(absi(off.x), absi(off.y)) <= 1) or city.tile_at(cart + Vector2i(-1, -1)) == "crate", "the cart stands by the stalls")
	# On cells of its own, never before a stall's counter (PIX-639: parked
	# under the red stall, it stood over its front).
	for entry: Dictionary in standing:
		for x in 2:
			for y in range(0, 2):
				assert_false(entry["cell"] + Vector2i(x, y) in [cart, cart + Vector2i.RIGHT], "the cart clear of the stall at %s" % entry["cell"])


## The market is never choked: on any day at any age, no stall's picture
## stands over another's counter (the visitors' stood a row before the
## town's own), nor over a keeper, but for their own (its cloth hangs over
## their head).
func test_no_stall_stands_over_another() -> void:
	for age in range(1, Town.MAX_TIER + 1):
		var map := MapData.load_tiered("town", Town.projects_through(age), 1)
		var stalls: Array = (MapProps.plan(map.grid)["props"] + Yards.plan(map, age, true)).filter(func(piece: Dictionary) -> bool: return String(piece.get("art", "")).begins_with("stall_"))
		for stall: Dictionary in stalls:
			# But for the tip of an awning.
			var drawn := Rect2(HamletArt.corner(stall["art"]) + Vector2(stall["cell"] * MapView.TILE), HamletArt.size(stall["art"])).grow(-4.0)
			for other: Dictionary in stalls:
				var counter := Rect2(other["cell"] * MapView.TILE, Vector2(2, 1) * MapView.TILE)
				assert_true(other == stall or not drawn.intersects(counter), "age %d: the stall at %s clear of the one at %s" % [age, stall["cell"], other["cell"]])
			for keeper: Dictionary in MarketDay.keepers(age):
				if Vector2i(int(keeper["x"]), int(keeper["y"]) + 1) - stall["cell"] in [Vector2i.ZERO, Vector2i.RIGHT]:
					continue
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
		assert_has(["planter", "tubs"], HamletArt.plain(entry["art"]), "%s: in a tub" % entry["cell"])


func test_every_piece_is_drawn() -> void:
	for piece: Dictionary in _town(Town.MAX_TIER)["planned"]["pieces"]:
		assert_false(piece.has("tile"), "%s: no tile of the pack" % piece["cell"])
		if piece.has("grows"):
			assert_true(WorldArt.has(Woods.FAMILY, piece["grows"]), "%s is drawn" % piece["grows"])
		elif piece.has("art"):
			assert_true(HamletArt.ours(piece["art"]), "%s is drawn" % piece["art"])


## PIX-524: no door keeps the same crate, the wood is split two ways, and the
## square's corner lamps are lamps of the map.
func test_the_props_are_each_their_own() -> void:
	var arts := {}
	for piece: Dictionary in _town(Town.MAX_TIER)["planned"]["pieces"]:
		arts[piece.get("art", "")] = true
	for art: String in ["barrel_open", "barrel_apples", "sacks", "basket", "woodpile", "chopping_block"]:
		assert_true(arts.has(art), "%s laid" % art)
	var map := MapData.load_tiered("town", Town.projects_through(Town.MAX_TIER), Town.MAX_TIER)
	for cell: Vector2i in Yards.SQUARE_LAMPS:
		assert_eq(map.tile_at(cell), "lamp", "%s: a lamp of the map" % cell)


## A garland is tied to something at both its ends: the hall's front, the
## oak's crown or a lamp's post, never to the air.
func test_every_garland_is_tied_at_both_ends() -> void:
	var map: MapData = _town(Town.MAX_TIER)["map"]
	var holds: Array[Rect2] = []
	var hall := Rect2i(Yards.HALL, Vector2i.ONE)
	while map.tile_at(hall.position + Vector2i.LEFT).begins_with("roof"):
		hall = hall.grow_side(SIDE_LEFT, 1)
	while map.tile_at(hall.end + Vector2i(0, -1)).begins_with("roof"):
		hall = hall.grow_side(SIDE_RIGHT, 1)
	while map.tile_at(hall.position + Vector2i.UP).begins_with("roof"):
		hall = hall.grow_side(SIDE_TOP, 1)
	holds.append(Rect2(hall.position * MapView.TILE, hall.size * MapView.TILE))
	for prop: Dictionary in MapProps.plan(map.grid)["props"]:
		if prop["kind"] == "lamp":
			var art := "lamp_double" if prop["cell"] in Yards.SQUARE_LAMPS else "lamp_post"
			holds.append(Rect2(Vector2(prop["cell"] * MapView.TILE) + Vector2(8, 16) - WorldArt.foot("things", art), WorldArt.size("things", art)))
	for prop: Dictionary in MapProps.plan(map.grid)["props"]:
		if prop["kind"] == "fountain":
			holds.append(Rect2(prop["covers"][0] * MapView.TILE - Vector2i(0, 4 * MapView.TILE), Vector2i(3, 7) * MapView.TILE).grow(6))
	var oak: Dictionary = Yards.PIECES.filter(func(entry: Dictionary) -> bool: return entry.get("grows", "") == "oak_old")[0]
	holds.append(Rect2(Vector2(oak["cell"] * MapView.TILE) + Vector2(int(oak["wide"]) * 8, 15) - WorldArt.foot(Woods.FAMILY, "oak_old"), WorldArt.size(Woods.FAMILY, "oak_old")))
	var strung := 0
	for entry: Dictionary in Yards.PIECES + Yards.FESTIVAL:
		if not entry.has("hung"):
			continue
		strung += 1
		var tied: Array = WorldArt.about("things", entry["art"])["tied"]
		for knot: Array in tied:
			var at: Vector2 = Vector2(entry["hung"]) + Vector2(knot[0], knot[1]) - Vector2(tied[0][0], tied[0][1])
			assert_true(holds.any(func(hold: Rect2) -> bool: return hold.has_point(at)), "%s tied to something at %s" % [entry["art"], at])
	assert_gt(strung, 2)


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
