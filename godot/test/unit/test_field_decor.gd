extends GutTest
## The field's decor (PIX-304): its trees, wheat, bushes, stumps and stones.
## From One Land (PIX-269, v0.219) MapView counted the units that draw them
## from a list its first unit filled, so it planned none: every map in the
## open air was a bare lawn, while the bushes that block still stopped the
## hero and the packs where nobody could see them. A map with field decor
## plans and builds it, drawn at once or a few units a frame beside the
## hero; it grows wherever Scatter picks but where something else stands or
## a way leads on; what blocks is drawn, and kept off the hero's arrival,
## the packs' homes and anything lying to pick up; rooms and dungeons grow
## none.

var _saved := {}


func before_all() -> void:
	KeptGround.forget()


func after_all() -> void:
	KeptGround.forget()


func before_each() -> void:
	_saved = {"tier": GameState.settlement.town_tier, "projects": GameState.settlement.projects.duplicate(), "settlers": GameState.settlement.settlers.duplicate()}


func after_each() -> void:
	GameState.settlement.town_tier = _saved["tier"]
	GameState.settlement.projects.assign(_saved["projects"])
	GameState.settlement.settlers.assign(_saved["settlers"])


## `data` drawn as a door draws it, or a unit at a time as Neighbours draws
## it beside the hero (its kept ground and its patches' decks worked out in
## slices too).
func _draw(data: MapData, sliced: bool) -> MapView:
	var root := Node2D.new()
	add_child_autofree(root)
	var standing := Node2D.new()
	root.add_child(standing)
	var view := MapView.new(data, standing)
	if sliced:
		view.sliced = true
		var slices := Slicer.new()
		KeptGround.decks_working(data, slices)
		view.planning(data.spawn, slices)
		slices.add("plan_kept", func() -> void:
			view.kept = KeptGround.working(data, view.look(), MapView.EDGE_PAD, slices)
			slices.add("plan_draw", func() -> void: view.building(root, slices)))
		slices.finish()
		assert_true(slices.totals.has("decor_field"), "%s: its field's decor drawn in units of their own" % data.id)
	else:
		view.plan(data.spawn)
		view.build(root)
	return view


## The maps on disk in the open air, or under a roof or the ground.
static func _maps(outdoor: bool) -> Array[MapData]:
	var out: Array[MapData] = []
	for file: String in DirAccess.get_files_at("res://assets/maps"):
		if not file.ends_with(".json") or file == "interactables.json":
			continue
		var map_id := file.get_basename()
		var map: MapData
		if "@" in map_id:
			map = MapData.load_tiered(map_id.get_slice("@", 0), [], int(map_id.get_slice("@", 1)))
		else:
			map = MapData.load_by_id(map_id)
		if PunyTerrain.is_outdoor(map.grid) == outdoor:
			out.append(map)
	return out


## The cells Scatter grows something on, of `view`'s map; on the rock that
## burns (PIX-308) its boulders alone, dead trees standing in place of the
## rest (MapView.snags); under a ridge's wood none, the wood composes itself
## (MapView.rim_woods).
static func _picked(view: MapView) -> Dictionary:
	var out := {}
	for cell: Vector2i in view.data.grid:
		var choice := Scatter.choice(view.data.grid, cell)
		var burns: bool = view.kept.burnt.has(cell)
		if choice == "" or (burns and choice not in Scatter.BOULDERS) or (not burns and view.data.grid[cell] == "mountain" and view.kept.crowned_at(cell)):
			continue
		out[cell] = choice
	return out


## Where something else stands on `view`'s map or a way leads on, as the
## world places it: cell -> what.
static func _taken(view: MapView) -> Dictionary:
	var data := view.data
	var out := {}
	for cell: Vector2i in data.portals:
		out[cell] = "a way on"
	for cell: Vector2i in view.outdoor_props["drawn"]:
		out[cell] = "a prop"
	for cell: Vector2i in view.camps:
		out[cell] = "a camp"
	# And the clearing round a camp (PIX-639: no crown over it).
	for cell: Vector2i in CampsLayer.clearing(view.camps):
		out[cell] = "a camp's clearing"
	for gate: Dictionary in view.gates:
		for cell: Vector2i in Gates.cells_of(gate):
			out[cell] = "a shut gate"
		for piece: Dictionary in GateArt.plan(gate)["pieces"]:
			out[piece["cell"]] = "a shut gate's piece"
	for entrance: Dictionary in view.entrances:
		for piece: Dictionary in entrance["pieces"]:
			out[piece["cell"]] = "an entrance's piece"
		for cell: Vector2i in entrance["blocks"]:
			out[cell] = "an entrance"
	for chest: Dictionary in Interactables.chests_on(data.id):
		var at := Vector2i(int(chest["x"]), int(chest["y"]))
		out[at] = "a chest" if chest["look"] == "chest" else "a pickup"
		for side: Vector2i in CampsLayer.CLEARING if chest.get("clearing", false) else []:
			out[at + side] = "a find's clearing"
	for npc: Dictionary in Npcs.on_map(data.id, GameState.settlement.town_tier, GameState.settlement.settlers, Town.done_projects(GameState.settlement), Relics.gate_open(GameState.progression), Letters.tin_waits(GameState.progression)):
		out[Vector2i(int(npc["x"]), int(npc["y"]))] = "a villager's home"
	for cell: Vector2i in view.worked:
		out[cell] = "a working (PIX-308)"
	# Ground kept clear under what a feature draws there: a ruin, a landmark.
	for cell: Vector2i in view.bare:
		out[cell] = "ground kept bare"
	return out


func test_a_map_in_the_open_air_grows_its_decor_at_once_or_in_slices() -> void:
	for map_id: String in ReachPlane.maps() + ["town"]:
		var whole := _draw(MapData.load_by_id(map_id), false)
		var picked := _picked(whole)
		# Off what stands there (a camp is five cells since PIX-554), and no
		# tree before whoever stands behind it.
		var taken := _taken(whole)
		var open := picked.keys().filter(func(cell: Vector2i) -> bool: return not taken.has(cell) and not (Woods.is_tree(picked[cell]) and Woods.hides(picked[cell], WoodsLayer.in_sight(whole, cell)))).size()
		assert_gt(float(whole.field.size()), open * 0.95, "%s grows its field's decor (%d of %d)" % [map_id, whole.field.size(), open])
		for cell: Vector2i in whole.field:
			assert_true(picked.has(cell), "%s: %s grows where Scatter picks" % [map_id, cell])
		var sliced := _draw(MapData.load_by_id(map_id), true)
		for grown: String in ["field", "woods", "rim_woods", "snags"]:
			assert_eq(sliced.get(grown), whole.get(grown), "%s drawn beside the hero grows the same %s" % [map_id, grown])
	assert_gt(_draw(MapData.load_by_id("deepwood"), false).woods.size(), 300, "the Deepwood is a forest")


func test_nothing_grows_where_something_stands_or_a_way_leads() -> void:
	var spared := 0
	for data: MapData in _maps(true):
		var view := _draw(data, false)
		if view.kept == null:
			assert_true(view.field.is_empty() and view.woods.is_empty(), "%s: a feature draws all its ground (SledgeSlope)" % data.id)
			continue
		var picked := _picked(view)
		var taken := _taken(view)
		for cell: Vector2i in taken:
			assert_false(view.field.has(cell) or view.woods.has(cell), "%s: nothing grows on %s at %s" % [data.id, taken[cell], cell])
			spared += int(picked.has(cell) or data.grid.get(cell, "") == Woods.FOREST)
		for cell: Vector2i in view.field:
			var tile: String = data.grid[cell]
			assert_false(tile.begins_with("door") or tile == "road", "%s: nothing grows on the %s at %s" % [data.id, tile, cell])
	assert_gt(spared, 5, "camps in the woods, a chest under the pines, the gate across the coast road: spared")


func test_what_blocks_is_drawn_and_kept_off_arrivals_homes_and_pickups() -> void:
	for data: MapData in _maps(true):
		var view := _draw(data, false)
		var clear := {view.arrival: "the hero's arrival"}
		for cell: Vector2i in view.patches:
			clear[cell] = "a patch"
		for spawn: Dictionary in Bestiary.spawns_on(data.id):
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					clear[Vector2i(spawn["x"] + dx, spawn["y"] + dy)] = "a pack's home"
		var taken := _taken(view)
		for cell: Vector2i in view.solid_scatter:
			assert_true(view.field.has(cell), "%s: the bush at %s is drawn" % [data.id, cell])
			assert_false(data.is_walkable(cell), "%s: the bush at %s blocks" % [data.id, cell])
			assert_false(clear.has(cell), "%s: no bush on %s at %s" % [data.id, clear.get(cell, ""), cell])
			assert_false(taken.has(cell), "%s: no bush on %s at %s" % [data.id, taken.get(cell, ""), cell])
		assert_true(data.is_walkable(view.arrival), "%s: the hero arrives on open ground" % data.id)


## PIX-652: a stump stood on Mirelle's corner by the gate, and a hero who
## stepped up past her stood wedged between her body and its foot, east and
## north shut. Nothing that blocks grows on or beside a cell a villager
## stands on (their home, and their pacing square), corners too, on any map
## in the open air at any age, the recruits where they wait and at home;
## nor beside wherever a wayside moment's someone or prop may stand, any
## day (a stump on Pip's corner at 32,34 wedged a hero the same way).
func test_nothing_that_blocks_grows_beside_a_villager_at_any_age() -> void:
	var everyone: Array = Npcs.recruits().map(func(recruit: Dictionary) -> String: return recruit["id"])
	var checked := 0
	for tier in Town.MAX_TIER + 1:
		var projects := Town.projects_through(tier)
		GameState.settlement.town_tier = tier
		GameState.settlement.projects.assign(projects)
		for settlers: Array in [[], everyone]:
			GameState.settlement.settlers.assign(settlers)
			for data: MapData in _maps(true):
				# Who stands where: cell -> who.
				var stands := {}
				for npc: Dictionary in Npcs.on_map(data.id, tier, settlers, projects, Relics.gate_open(GameState.progression), Letters.tin_waits(GameState.progression)):
					var paces: Array = Npcs.LOOP if npc.get("wander", false) else [Vector2i.ZERO]
					for at: Vector2i in paces:
						stands[Vector2i(int(npc["x"]), int(npc["y"])) + at] = npc["name"]
				for spot: Vector2i in WaysideMoments.spots_on(data.id):
					stands[spot] = "a wayside moment"
				if stands.is_empty():
					continue
				if data.id == "town":
					data = MapData.load_tiered("town", projects, 1)
				var view := MapView.new(data, autofree(Node2D.new()))
				view.plan(data.spawn)
				for at: Vector2i in stands:
					for dy in range(-1, 2):
						for dx in range(-1, 2):
							var cell := at + Vector2i(dx, dy)
							assert_false(view.solid_scatter.has(cell), "%s at age %d: a bush or stump at %s beside %s" % [data.id, tier, cell, stands[at]])
					checked += 1
	assert_gt(checked, 100, "every villager and wayside spot in the open air, at every age")


func test_the_town_grows_its_wheat_at_every_age() -> void:
	for tier in Town.MAX_TIER + 1:
		GameState.settlement.town_tier = tier
		var projects := Town.projects_through(tier)
		GameState.settlement.projects.assign(projects)
		var view := _draw(MapData.load_tiered("town", projects, 1), false)
		var taken := _taken(view)
		var crops := 0
		var wheat := 0
		for cell: Vector2i in view.data.grid:
			if view.data.grid[cell] == "crops" and not taken.has(cell):
				crops += 1
				wheat += int((view.field.get(cell, "") as String).begins_with("wheat"))
		assert_gt(crops, 100, "the town at age %d has its fields" % tier)
		assert_eq(wheat, crops, "the town at age %d grows wheat in every field" % tier)


func test_rooms_and_dungeons_grow_none() -> void:
	for data: MapData in _maps(false):
		assert_true(_draw(data, false).field.is_empty(), "%s grows no field decor" % data.id)
	for dungeon_id: String in Depths.dungeons():
		for entry: Dictionary in Depths.floors(dungeon_id):
			var data := MapData.load_by_id(entry["mapId"])
			assert_true(_draw(data, false).field.is_empty(), "%s grows no field decor" % data.id)
