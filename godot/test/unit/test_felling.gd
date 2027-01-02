extends GutTest
## Woodcutting's rules (Felling): the table of the marked trees held against the maps
## they stand on, who a tree may never fall on, what it may never shut, and what is left.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const WET := ["water", "bridge"]
const WAYSIDE := ["path", "shrine"]


func _reached(map: MapData, from: Vector2i) -> Dictionary:
	var seen := {from: true}
	var edge: Array[Vector2i] = [from]
	while not edge.is_empty():
		var at: Vector2i = edge.pop_back()
		for step: Vector2i in Felling.WAYS.values():
			if not seen.has(at + step) and map.is_walkable(at + step):
				seen[at + step] = true
				edge.append(at + step)
	return seen


func test_every_marked_tree_stands_in_the_open_and_falls_where_the_table_says() -> void:
	var ids := {}
	for row: Dictionary in Felling.all():
		assert_false(ids.has(row["id"]), "%s twice" % row["id"])
		ids[row["id"]] = true
		var map := MapData.load_by_id(row["mapId"])
		var cell := Felling.cell_of(row)
		assert_true(map.is_walkable(cell) and map.tile_at(cell) not in WAYSIDE, "%s stands on open ground" % row["id"])
		assert_gt((row["lies"] as Dictionary).size(), 1, "%s: a side to choose" % row["id"])
		assert_true(row["lies"].has(row["leans"]), "%s leans where it may go" % row["id"])
		for way: String in row["lies"]:
			var tiles: Array = Felling.cells(row, way).map(func(at: Vector2i) -> String: return map.tile_at(at))
			var what := "%s %s: %s over %s" % [row["id"], way, row["lies"][way], tiles]
			assert_true(map.is_walkable(Felling.cells(row, way)[0]), "%s %s: one stands there to notch it" % [row["id"], way])
			assert_true(map.is_walkable(cell + Felling.WAYS[Felling.stood(row, way)]), "%s %s: and there to cut it" % [row["id"], way])
			for tile: String in tiles:
				assert_false(tile in ["mountain", "wall", "forest", "", "sea"], what)
			var wet := tiles.filter(func(tile: String) -> bool: return tile in WET).size()
			match row["lies"][way]:
				"clear": assert_true(wet == 0 and not tiles.any(func(tile: String) -> bool: return tile in WAYSIDE), what)
				"path": assert_true(wet == 0 and "path" in tiles, what)
				"stream": assert_true(wet > 0 and tiles[-1] not in WET, what)
				"water": assert_true(wet >= 3 and tiles[-1] in WET, what)


## Odile stood behind the oak by the gate: a "!" on a tree, and a tree that spoke.
func test_nobody_stands_lost_behind_one() -> void:
	var everyone: Array = Npcs.townsfolk().duplicate()
	for recruit: Dictionary in Npcs.recruits():
		everyone.append_array([Npcs.as_npc(recruit, false), Npcs.as_npc(recruit, true)])
	for row: Dictionary in Felling.all():
		var art := WorldArt.sprite(FelledLayer.ART, row["kind"]) as Sprite2D
		var drawn := Rect2(FelledLayer.foot(row) + art.offset, art.texture.get_size())
		art.free()
		for npc: Dictionary in everyone:
			var stood := Rect2(Vector2(int(npc["x"]), int(npc["y"])) * MapView.TILE, Vector2.ONE * MapView.TILE)
			if npc["mapId"] == row["mapId"] and stood.position.y < Felling.cell_of(row).y * MapView.TILE:
				assert_lt(drawn.intersection(stood).size.x, MapView.TILE / 2.0, "%s behind %s" % [npc["id"], row["id"]])


func test_nobody_is_ever_under_it() -> void:
	for row: Dictionary in Felling.all():
		for notch: String in row["lies"]:
			var goes := Felling.astray(row, notch)
			assert_does_not_have([Felling.back(notch), Felling.stood(row, notch)], goes, "%s notched %s" % [row["id"], notch])
			assert_ne(Felling.lies(row, goes), "", "%s goes where it can" % row["id"])


func test_the_first_two_go_on_a_fence_when_nobody_cries() -> void:
	for id: String in ["tomas_ash", "deep_mast"]:
		var row := Felling.by_id(id)
		assert_eq(Felling.lies(row, Felling.astray(row, "s")), "fence", id)


func test_the_side_one_stands_on_is_the_way_it_goes() -> void:
	assert_eq(Felling.side(Vector2(9, 3)), "e")
	assert_eq(Felling.side(Vector2(-9, 3)), "w")
	assert_eq(Felling.side(Vector2(2, -6)), "n")
	assert_eq(Felling.side(Vector2(2, 6)), "s")


func test_what_lies_shuts_no_way_and_a_bridge_opens_one() -> void:
	for map_id: String in Seasons.LANDS:
		var bridges := Felling.on_map(map_id).filter(func(row: Dictionary) -> bool: return (row["lies"] as Dictionary).values().has(Felling.BRIDGE))
		for row: Dictionary in bridges:
			var map := MapData.load_by_id(map_id)
			var before := _reached(map, Felling.cell_of(row))
			var way: String = (row["lies"] as Dictionary).find_key(Felling.BRIDGE)
			var timber := {}
			Felling.fell(row, way, Afternoons.GOOD, timber, 0.0)
			Felling.lay(map, timber)
			var after := _reached(map, Felling.cell_of(row))
			for cell: Vector2i in before:
				if not after.has(cell):
					fail_test("%s shuts %s" % [row["id"], cell])
			assert_true(after.has(Felling.cells(row, way)[-1]), "%s is walked to its end" % row["id"])


func test_a_bridge_lies_for_good_and_any_other_till_the_cart_has_been() -> void:
	var timber := {}
	var islet := Felling.by_id("deep_islet")
	Felling.fell(islet, "e", Afternoons.SUPERB, timber, 100.0)
	assert_eq(Felling.lying(islet, timber, 100.0), "e")
	assert_true(Felling.fresh(islet, timber, 100.0))
	assert_eq(Felling.lying(islet, timber, 100000.0), "e", "the bridge stays")
	assert_false(Felling.fresh(islet, timber, 100000.0), "its crown doesn't")
	var oak := Felling.by_id("deep_west_oak")
	Felling.fell(oak, "e", Afternoons.GOOD, timber, 100.0)
	assert_eq(Felling.lying(oak, timber, 200.0), "e")
	assert_eq(Felling.stacked(timber, 200.0), [] as Array[String])
	assert_eq(Felling.lying(oak, timber, 100.0 + Felling.CARTED), "")
	assert_eq(Felling.stacked(timber, 100.0 + Felling.CARTED), ["fir", "oak"] as Array[String], "it is in Gudrun's yard")


func test_a_young_tree_grows_and_is_marked_again_and_its_bridge_stays() -> void:
	var timber := {}
	var islet := Felling.by_id("deep_islet")
	assert_true(Felling.stands("deep_islet", timber, 3))
	Felling.fell(islet, "e", Afternoons.GOOD, timber, 0.0)
	assert_false(Felling.stands("deep_islet", timber, 300), "nobody planted it")
	assert_eq(Felling.age("deep_islet", timber, 300), 0)
	Felling.plant("deep_islet", timber, 3)
	assert_eq(Felling.age("deep_islet", timber, 3), 1)
	assert_eq(Felling.age("deep_islet", timber, 3 + Felling.AGES[3]), 4)
	assert_true(Felling.stands("deep_islet", timber, 3 + Felling.AGES[-1]))
	assert_lt(Felling.AGES[-1], Seasons.DAYS * 4, "tall before the year is out")
	Felling.fell(islet, "s", Afternoons.GOOD, timber, 99999.0)
	assert_eq(Felling.lying(islet, timber, 999999.0), "e")


func test_a_bridge_saved_is_walked_over_when_loaded() -> void:
	var was: Node = autofree(GameStateScript.new())
	was.apply(SaveCodec.parse_any(FileAccess.get_file_as_string("res://test/fixtures/alpha/sea.save")))
	var islet := Felling.by_id("deep_islet")
	Felling.fell(islet, "e", Afternoons.SUPERB, was.world.timber, 100.0)
	var again: Node = autofree(GameStateScript.new())
	again.apply(SaveCodec.parse_any(SaveCodec.serialize(SaveCodec.to_file(was.to_dict(), 1))))
	var map := MapData.load_by_id("deepwood")
	Felling.lay(map, again.world.timber)
	for cell in Felling.cells(islet, "e"):
		assert_true(map.is_walkable(cell), "%s is walked over" % cell)


func test_the_burnt_ground_mends_under_the_young_wood() -> void:
	var grid := MapData.load_by_id("overworld").grid
	var timber := {}
	for row: Dictionary in Felling.grove():
		assert_eq(grid[Felling.cell_of(row)], "ash", row["id"])
		Felling.plant(row["id"], timber, 3)
	var young := Lamps.healed(grid, Felling.rings(timber, 3)).size()
	var tall := Lamps.healed(grid, Felling.rings(timber, 3 + Felling.AGES[-1])).size()
	assert_eq(Lamps.healed(grid, Felling.rings({}, 3)), {})
	assert_gt(young, 0)
	assert_gt(tall, young * 3)


func test_bertil_counts_what_fell_on_his_fence() -> void:
	var timber := {}
	var mast := Felling.by_id("deep_mast")
	Felling.fell(mast, "w", Afternoons.POOR, timber, 0.0)
	assert_eq(Felling.tally(timber), 1)
	Felling.fell(mast, "s", Afternoons.SUPERB, timber, 9.0)
	assert_eq(Felling.tally(timber), 1, "it is not rubbed out")


func test_a_trunk_in_the_way_is_sawn_up_but_never_a_bridge() -> void:
	var timber := {}
	var oak := Felling.by_id("deep_road_oak")
	Felling.fell(oak, "s", Afternoons.GOOD, timber, 1000.0)
	var on := Felling.cells(oak, "s")[2]
	assert_eq(Felling.trunk_on("deepwood", on, timber, 1000.0)["id"], "deep_road_oak")
	Felling.saw("deep_road_oak", timber, 1000.0)
	assert_eq(Felling.trunk_on("deepwood", on, timber, 1000.0), {})
	var islet := Felling.by_id("deep_islet")
	Felling.fell(islet, "e", Afternoons.GOOD, timber, 1000.0)
	assert_eq(Felling.trunk_on("deepwood", Felling.cells(islet, "e")[2], timber, 1000.0), {})


func test_how_well_it_was_done() -> void:
	assert_eq(Felling.grade("clear", 0, 0, true), Afternoons.SUPERB)
	assert_eq(Felling.grade("stream", 1, 0, true), Afternoons.SUPERB)
	assert_eq(Felling.grade("clear", 2, 1, true), Afternoons.GOOD)
	assert_eq(Felling.grade("clear", 0, 0, false), Afternoons.GOOD, "nobody cried")
	assert_eq(Felling.grade("path", 0, 0, true), Afternoons.SUPERB)
	assert_eq(Felling.grade("path", 1, 0, true), Afternoons.GOOD)
	assert_eq(Felling.grade("fence", 0, 0, true), Afternoons.POOR, "however clean the cut")
	assert_eq(Felling.grade("clear", 4, 0, false), Afternoons.POOR)


func test_every_kind_is_drawn_every_way() -> void:
	for kind: String in Text.doc("felling")["kinds"]:
		assert_true(WorldArt.has(FelledLayer.ART, kind) and WorldArt.has(FelledLayer.ART, kind + "_stump"), kind)
		for way: String in Felling.WAYS:
			assert_true(WorldArt.has(FelledLayer.ART, "%s_stem_%s" % [kind, way]) and WorldArt.has(FelledLayer.ART, "%s_crown_%s" % [kind, way]), kind + way)
			for frame in FellingPlay.FALL_S.size():
				assert_true(WorldArt.has("fall_%s_summer" % kind, "%s_%d" % [way, frame]), "%s %s %d" % [kind, way, frame])


## The prompt asks at every frame: what it is told beforehand leaves no cell out.
func test_every_cell_one_may_press_e_on_is_known_beforehand() -> void:
	for row: Dictionary in Felling.all():
		var about := Felling.about(row["mapId"])
		assert_true(about.has(Felling.cell_of(row)), row["id"])
		for way: String in row["lies"]:
			assert_true(Felling.cells(row, way).all(func(cell: Vector2i) -> bool: return about.has(cell)), "%s %s" % [row["id"], way])
	assert_true(Felling.about("overworld").has(Felling.cell_of(Felling.grove()[0])), "the pegs of the young wood")
	assert_true(Felling.about("town_house").is_empty())
