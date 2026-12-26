extends GutTest
## The Ash Fields' burnt farmsteads (PIX-397, step 2): every piece of every
## stead is laid where it's placed; all of them in the Ash, off its roads,
## portals, packs, chests and patches, the story's spots and every cell a
## waystation or a signpost stands on (built or not), and no way closed;
## on ground healed round a lamp they mend, nowhere else; nothing off the
## Reach.

const Hamlets := preload("res://test/unit/test_hamlet.gd")
const Farmlands := preload("res://test/unit/test_farmland.gd")


static func _laid(healed := {}) -> Dictionary:
	var map := MapData.load_by_id(AshRuins.MAP)
	return {"map": map, "kept": Hamlet.kept_on(map, {}), "laid": AshRuins.lay(map, Hamlet.kept_on(map, {}), healed)}


## The ground healed round every lamp on the Reach, each ring whole and
## Aske keeping them a third wider: as far as healing ever reaches.
static func _healed_whole(map: MapData) -> Dictionary:
	var rings: Array[Dictionary] = []
	for place: String in Routes.places():
		var lamp := Routes.lamp_of(place)
		if lamp.is_empty():
			continue
		var reach := Lamps.REACH + int(Lamps.KINDS.get(lamp["kind"], {}).get("reach", 0))
		rings.append({"place": place, "cell": lamp["cell"], "kind": lamp["kind"], "reach": roundi(reach * (1.0 + 1.0 / 3.0)), "mornings": 30})
	return Lamps.healed(map.grid, rings)


## How many pieces a stead lays: its orchard's trees, its frame's walls
## standing and fallen (its chimney one of them), its doorframe and its
## beam, its cart, its rubble, its paddock's posts and gaps.
static func _expected(stead: Dictionary) -> int:
	var orchard: Rect2i = stead["orchard"]
	var trees := ceili(orchard.size.x / 2.0) * ceili(orchard.size.y / 2.0)
	var frame: Rect2i = stead["frame"]
	var walls := 2 * (frame.size.x + frame.size.y) - 4 - 1
	return 1 + trees + walls + 2 + 1 + stead["rubble"].size() + (stead["paddock"] as Rect2i).size.x


func test_every_piece_of_every_stead_is_laid() -> void:
	var laid: Dictionary = _laid()["laid"]
	var cells := {}
	var floors := 0
	for piece: Dictionary in laid["pieces"]:
		if piece["kind"] == "floor":
			floors += 1
			continue
		# A doorframe stands over its door and blocks nothing.
		if piece["kind"] == "doorframe":
			continue
		cells[piece["cell"]] = piece["kind"]
	assert_eq(floors, AshRuins.STEADS.size(), "a floor under every frame")
	var expected := 0
	for stead: Dictionary in AshRuins.STEADS:
		expected += _expected(stead)
		var orchard: Rect2i = stead["orchard"]
		for y in range(orchard.position.y, orchard.end.y, 2):
			for x in range(orchard.position.x, orchard.end.x, 2):
				assert_eq(cells.get(Vector2i(x, y), ""), "tree", "a tree at %s" % Vector2i(x, y))
		for cell: Vector2i in AshRuins.ring(stead["frame"], stead["door"]):
			assert_eq(cells.get(cell, ""), "log" if cell in stead["fallen"] else ("chimney" if cell == stead["chimney"] else "post"), "the frame's wall at %s" % cell)
		assert_eq(cells.get(stead["cart"], ""), "cart", "the cart at %s" % stead["cart"])
		for cell: Vector2i in stead["rubble"]:
			assert_eq(cells.get(cell, ""), "rubble", "rubble at %s" % cell)
		var paddock: Rect2i = stead["paddock"]
		for x in range(paddock.position.x, paddock.end.x):
			var cell := Vector2i(x, paddock.position.y)
			assert_eq(cells.get(cell, ""), "log" if cell in stead["gaps"] else "post", "the paddock's fence at %s" % cell)
		assert_false(cells.has(stead["door"]), "the door at %s open" % stead["door"])
	assert_eq(laid["pieces"].size(), expected, "every piece laid")


## A stead reads as a house that stood (PIX-521: it read as a log pen): a
## chimney in its back wall, two corner posts standing tall, a doorframe
## at its door that blocks nothing, a beam across its floor.
func test_each_stead_keeps_what_says_a_house_stood() -> void:
	var laid: Dictionary = _laid()["laid"]
	for stead: Dictionary in AshRuins.STEADS:
		var frame: Rect2i = stead["frame"]
		var mine: Array = laid["pieces"].filter(func(piece: Dictionary) -> bool: return frame.has_point(piece["cell"]) and piece["kind"] != "floor")
		var of := func(kind: String) -> Array: return mine.filter(func(piece: Dictionary) -> bool: return piece["kind"] == kind)
		var chimneys: Array = of.call("chimney")
		assert_eq(chimneys.size(), 1, "one chimney in the stead at %s" % frame.position)
		assert_eq((chimneys[0]["cell"] as Vector2i).y, frame.position.y, "in its back wall")
		var tall: Array = of.call("post").filter(func(piece: Dictionary) -> bool: return piece["tall"])
		assert_eq(tall.size(), 2, "two corner posts standing tall")
		for piece: Dictionary in tall:
			var cell: Vector2i = piece["cell"]
			assert_true(cell.x in [frame.position.x, frame.end.x - 1] and cell.y in [frame.position.y, frame.end.y - 1], "%s is a corner" % cell)
		var doors: Array = of.call("doorframe")
		assert_eq(doors.size(), 1, "one doorframe")
		assert_eq(doors[0]["cell"], stead["door"], "over its door")
		assert_true(doors[0]["cells"].is_empty(), "and the door stays open")
		assert_does_not_have(laid["blocks"], stead["door"], "the door's cell unblocked")
		var beams: Array = of.call("beam")
		assert_eq(beams.size(), 1, "one fallen beam")
		assert_true(frame.grow(-1).has_point(beams[0]["cell"]), "on its floor")
		assert_true(beams[0]["cells"].is_empty(), "walked over")
		assert_does_not_have(stead["rubble"], beams[0]["cell"], "not under its rubble's own cell")


## One ember still alive under each fallen beam, on the Ash's own ember
## layer (lit by nothing but itself at night), over the floor's soot.
func test_an_ember_glows_under_each_beam() -> void:
	var root := Node2D.new()
	add_child_autofree(root)
	var actors := Node2D.new()
	root.add_child(actors)
	var map := MapData.load_by_id(AshRuins.MAP)
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	view.build(root)
	for stead: Dictionary in AshRuins.STEADS:
		var beam: Vector2i = stead["beam"]
		var tile := view.ember_layer.get_cell_atlas_coords(beam)
		assert_true(GroundDetail.glows(tile), "a cinder under the beam at %s" % beam)
		assert_not_null(view.ember_layer.get_cell_tile_data(beam), "and its tile is in the sheet")
	for stead: Dictionary in AshRuins.STEADS:
		var floors := _drawn(view.ground, stead["farm"] + "_floor")
		assert_eq(floors.size(), 1, "%s's floor" % stead["farm"])
		assert_lt(floors[0].get_index(), view.ember_layer.get_index(), "the floor lies under the ember layer")


## The sprites under `node` that show `art` of the farms' sheet.
static func _drawn(node: Node, art: String) -> Array[Node]:
	return node.find_children("*", "Sprite2D", true, false).filter(func(sprite: Sprite2D) -> bool: return sprite.texture == WorldArt.texture(AshRuins.FAMILY, art))


func test_all_in_the_ash_off_every_road_spot_and_station() -> void:
	var at := _laid()
	var map: MapData = at["map"]
	var spots := Farmlands._spots(map)
	# Every cell a waystation, a lamp of its own or a signpost stands on,
	# built or not, and the ring round each; and under each signpost.
	var stations := {}
	for place: String in Routes.places():
		var station := Routes.station(place)
		for part: String in ["hut", "lamp", "box", "bench", "arrival", "find", "visit"]:
			if station.has(part):
				var cell := Routes.cell_of(station[part])
				# A hut blocks the two rows its roof stands over too (PIX-557);
				# what stands behind them stands behind it.
				for dy in range(1 - Routes.HUT.y if part == "hut" else -1, 2):
					for dx in range(-1, 4 if part == "hut" else 2):
						stations[cell + Vector2i(dx, dy)] = true
	for fork: Dictionary in Routes.forks():
		var cell := Routes.cell_of(fork["at"])
		for dy in range(-1, 3):
			for dx in range(-1, 2):
				stations[cell + Vector2i(dx, dy)] = true
	for piece: Dictionary in at["laid"]["pieces"]:
		var cell: Vector2i = piece["cell"]
		var where := "%s at %s" % [piece["kind"], cell]
		assert_eq(map.region_at(cell), "ash", where + " in the Ash")
		assert_does_not_have(Hamlet.WAYS, map.tile_at(cell), where + " off the roads")
		assert_false(map.portals.has(cell), where + " off the portals")
		assert_false(spots.has(cell), where + " off the story's spots")
		assert_false(at["kept"].has(cell), where + " off the packs, chests and patches")
		assert_false(stations.has(cell), where + " clear of the waystations and signposts")


func test_no_way_is_closed() -> void:
	var at := _laid()
	var map: MapData = at["map"]
	var before := Hamlets._reach(map, map.spawn)
	var blocks: Array = at["laid"]["blocks"]
	for cell: Vector2i in blocks:
		map.covered[cell] = true
	var after := Hamlets._reach(map, map.spawn)
	for cell: Vector2i in before:
		if cell not in blocks:
			assert_true(after.has(cell), "%s still reached from the spawn" % cell)
	for portal: Vector2i in map.portals:
		assert_true(after.has(portal) or not before.has(portal), "the way out at %s" % portal)


func test_they_mend_on_healed_ground_and_nowhere_else() -> void:
	assert_false(_laid()["laid"]["pieces"].any(func(piece: Dictionary) -> bool: return piece["mended"]), "nothing mends in the ash")
	var map := MapData.load_by_id(AshRuins.MAP)
	var healed := _healed_whole(map)
	var laid: Dictionary = _laid(healed)["laid"]
	var mended: Array = laid["pieces"].filter(func(piece: Dictionary) -> bool: return piece["mended"])
	for piece: Dictionary in laid["pieces"]:
		# A floor by its middle: it lies under the whole frame.
		var under: Vector2i = Rect2i(piece["cell"], piece["size"]).get_center() if piece["kind"] == "floor" else piece["cell"]
		assert_eq(piece["mended"], healed.has(under), "%s at %s mends with its ground" % [piece["kind"], piece["cell"]])
	# The orchards by Blackiron's and Greyhold's waystations mend; the
	# steads west and east, beyond every ring's widest reach, stay burnt
	# whatever the lamps do.
	assert_gt(mended.filter(func(piece: Dictionary) -> bool: return piece["kind"] == "tree").size(), 5, "an orchard mends")
	for i: int in [0, 4]:
		for cell: Vector2i in AshRuins.cells_of(AshRuins.STEADS[i]):
			assert_false(healed.has(cell), "the stead at %s beyond every ring" % AshRuins.STEADS[i]["frame"].position)
	# What mends is what was laid: the ruins are the same, healed or not.
	assert_eq(laid["pieces"].size(), _laid()["laid"]["pieces"].size(), "the same pieces")


## A farm lies past its lamp's ring, so it comes back the day that lamp's
## ground is whole, not a morning sooner; what its line speaks of is there
## once its keepsake is home as well. Its orchard follows its own ground.
func test_a_farm_comes_back_with_its_lamp() -> void:
	var laid: Dictionary = _laid()["laid"]
	var ring := {"place": "greyhold", "cell": Vector2i(64, 14), "kind": "ember", "reach": Lamps.REACH, "mornings": Lamps.REACH - 1}
	var home := {"keepsake_vex": {"progress": 1, "done": true}, "keepsake_hilda": {"progress": 1, "done": true}}
	var back := func() -> Array: return laid["pieces"].filter(func(piece: Dictionary) -> bool: return piece["mended"]).map(func(piece: Dictionary) -> int: return piece["stead"])
	AshRuins.come_back(laid, [ring] as Array[Dictionary], home)
	assert_eq(back.call(), [], "a morning short, all burnt")
	assert_eq(laid["home"], [] as Array[int])
	ring["mornings"] = Lamps.REACH
	AshRuins.come_back(laid, [ring] as Array[Dictionary], home)
	var vex := 3
	var ana := 4
	assert_eq(AshRuins.STEADS[vex]["farm"] + AshRuins.STEADS[ana]["farm"], "vexana")
	for i in AshRuins.STEADS.size():
		assert_eq(i in back.call(), i in [vex, ana], "%s's, by Greyhold's lamp or not" % AshRuins.STEADS[i]["farm"])
	for piece: Dictionary in laid["pieces"]:
		if piece["kind"] == "tree":
			assert_false(piece["mended"], "no young tree where the ground is still ash")
			assert_eq(piece.get("in_leaf", false), piece["stead"] in [vex, ana], "the dead one in leaf with its farm")
			assert_true(WorldArt.has(AshRuins.FAMILY, AshRuins.DEAD % piece["look"] + AshRuins.GREEN), "%s in leaf is drawn" % piece["look"])
	assert_eq(laid["home"], [vex] as Array[int], "the one whose keepsake is home")
	for stead: Dictionary in AshRuins.STEADS:
		for part: String in AshRuins.ROWS + ["floor"]:
			assert_true(WorldArt.has(AshRuins.FAMILY, "%s_%s%s" % [stead["farm"], part, AshRuins.GREEN]), "%s's %s, green" % [stead["farm"], part])
		assert_true(WorldArt.about(AshRuins.FAMILY, stead["farm"] + "_home").has("row"), "what stands there after")


func test_nothing_off_the_reach() -> void:
	assert_eq(AshRuins.lay(MapData.load_by_id("blackiron"), {}, {})["pieces"].size(), 0, "nothing off the Reach")


## Drawn as MapView draws the Reach: every farm whole, burnt, each standing
## piece blocking its cells.
func test_drawn_on_the_reach() -> void:
	var map := MapData.load_by_id(AshRuins.MAP)
	var root := Node2D.new()
	add_child_autofree(root)
	var actors := Node2D.new()
	root.add_child(actors)
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	view.build(root)
	assert_true(view.has_meta("ash_ruins"), "the Ash's ruins planned")
	var laid: Dictionary = view.get_meta("ash_ruins")
	assert_eq(laid["pieces"].size(), _laid()["laid"]["pieces"].size(), "five steads, every piece")
	for cell: Vector2i in laid["blocks"]:
		assert_false(map.is_walkable(cell), "%s blocked" % cell)
	assert_eq(AshRuins.describe(view), "floors 5 posts %d chimneys 5 doorframes 5 beams 5 trees 40 carts 5 rubble 5 logs 14 mended 0" % _posts())
	for stead: Dictionary in AshRuins.STEADS:
		var frame: Rect2i = stead["frame"]
		for row in AshRuins.ROWS.size():
			var part := _drawn(actors, "%s_%s" % [stead["farm"], AshRuins.ROWS[row]])
			assert_eq(part.size(), 1, "%s's %s, burnt" % [stead["farm"], AshRuins.ROWS[row]])
			# Sorted on its own row, so a hero stands before it or behind it.
			assert_eq((part[0] as Sprite2D).position.y, float((frame.position.y + row + 1) * MapView.TILE), "on its row's foot")
			# PIX-614: a hero in a doorway stood under its posts and lintel.
			assert_eq((part[0].material as ShaderMaterial).shader, preload("res://shaders/see_through.gdshader"), "see-through round the hero")
		assert_eq(_drawn(actors, "cart_" + stead["farm"]).size(), 1, "its own cart")
		for look: String in stead["trees"]:
			assert_true(WorldArt.has(AshRuins.FAMILY, AshRuins.DEAD % look), "%s is drawn" % look)


## How many log walls a stead's frames and paddocks stand: every wall but
## the door, the fallen and the chimney's cell, every fence cell but the gaps.
static func _posts() -> int:
	var posts := 0
	for stead: Dictionary in AshRuins.STEADS:
		var frame: Rect2i = stead["frame"]
		posts += 2 * (frame.size.x + frame.size.y) - 4 - 1 - stead["fallen"].size() - 1
		posts += (stead["paddock"] as Rect2i).size.x - stead["gaps"].size()
	return posts


## A day's patch dealt on a stead's cell gives way to it, as under a
## lantern (PIX-397's review: a wall went missing on the days one was dealt
## there): on the first day one is dealt there, every piece is laid and no
## patch lies under one.
func test_a_stead_stands_whole_whatever_the_day() -> void:
	var map := MapData.load_by_id(AshRuins.MAP)
	var under := {}
	for stead: Dictionary in AshRuins.STEADS:
		for cell: Vector2i in AshRuins.cells_of(stead):
			under[cell] = true
	var decks := KeptGround.decks(map)
	var day := -1
	for each in 400:
		if Gathering.patches_on(decks, each, map.id).keys().any(func(cell: Vector2i) -> bool: return under.has(cell)):
			day = each
			break
	assert_gt(day, -1, "a day deals a patch on a stead")
	var steps := GameState.world.steps
	GameState.world.steps = day * DayNight.DAY_CYCLE_STEPS
	var view := MapView.new(map, null)
	view.plan(map.spawn)
	GameState.world.steps = steps
	assert_eq(view.get_meta("ash_ruins")["pieces"].size(), _laid()["laid"]["pieces"].size(), "every piece laid on day %d" % day)
	for cell: Vector2i in view.patches:
		assert_false(under.has(cell), "no patch under a stead at %s on day %d" % [cell, day])


## A farm that has come back stands in green, not in the ash: only ash turns,
## by its walls first, and its line is no ruler's.
func test_the_land_round_a_farm_comes_back_with_it() -> void:
	var grid := MapData.load_by_id(AshRuins.MAP).grid
	for stead: Dictionary in AshRuins.STEADS:
		var green := AshRuins.greened(grid, stead)
		assert_gt(green.size(), 40, "%s's land" % stead["farm"])
		for cell: Vector2i in green:
			assert_eq(grid[cell], "ash", "only ash heals (%s)" % cell)
		for look: String in ["earth", "grass", "meadow"]:
			assert_has(green.values(), look)
		var straight := 0
		var most := 0
		for x: int in green.keys().map(func(cell: Vector2i) -> int: return cell.x):
			for y in range(0, 40):
				var edge: bool = green.has(Vector2i(x, y)) and not green.has(Vector2i(x - 1, y)) and grid.get(Vector2i(x - 1, y), "") == "ash"
				straight = straight + 1 if edge else 0
				most = maxi(most, straight)
		assert_lte(most, 4, "%s's west side bends" % stead["farm"])
