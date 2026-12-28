extends GutTest
## The sea cave's tide (features/tide): its clock, what it shuts and opens,
## and the proof nobody is ever held by it: every state (a cell, and how the
## sea stands) a hero may be in leads to every way out of the floor.

const FLOORS := ["seacave", "seacave_galleries"]


func _numbers() -> Dictionary:
	return Depths.idea("seacave")


func _floor(map_id: String) -> MapData:
	var map := MapData.load_by_id(map_id)
	for chest: Dictionary in Interactables.chests_on(map_id):
		if chest["look"] == "chest":
			map.covered[Vector2i(int(chest["x"]), int(chest["y"]))] = true
	return map


func test_the_sea_rises_stands_falls_and_comes_round() -> void:
	var numbers := _numbers()
	assert_eq(Tide.at(numbers, 0.0)["phase"], "low")
	assert_eq(Tide.at(numbers, 7.0)["phase"], "rise")
	assert_between(float(Tide.at(numbers, 7.0)["level"]), 0.3, 0.5)
	assert_eq(Tide.at(numbers, 9.0), {"phase": "high", "level": 1.0, "of": 0.5 / 6.0})
	assert_eq(Tide.at(numbers, 15.0)["phase"], "fall")
	assert_eq(Tide.at(numbers, Tide.period(numbers) + 1.0)["phase"], "low")
	assert_eq(Tide.at(numbers, float(numbers["start"]))["phase"], "high", "a hero arrives to see it drain")


func test_the_boss_floor_and_other_dungeons_have_none() -> void:
	assert_eq(Tide.mask(MapData.load_by_id("seacave_grotto")), null)
	assert_eq(Depths.idea("vault"), {})
	assert_eq(Depths.idea("town"), {})


## Every state a hero may be in, walked: from a cell, a step to any open
## cell beside it, or the sea turning, and washing them ashore.
func test_every_state_leads_to_every_way_out() -> void:
	for map_id: String in FLOORS:
		var map := _floor(map_id)
		var states := {}
		var before := {}
		var add := func(from: Vector3i, to: Vector3i) -> void:
			before.get_or_add(to, []).append(from)
		for up: bool in [false, true]:
			map.shut = Tide.shut_at(map, up)
			var then := int(up)
			for cell: Vector2i in map.grid:
				if not map.is_walkable(cell):
					continue
				var state := Vector3i(cell.x, cell.y, then)
				states[state] = true
				for way in BlackIce.WAYS:
					if map.is_walkable(cell + way):
						add.call(state, Vector3i(cell.x + way.x, cell.y + way.y, then))
		for state: Vector3i in states:
			map.shut = Tide.shut_at(map, state.z == 0)
			var ashore := Tide.bank_of(map, Vector2i(state.x, state.y))
			assert_true(map.is_walkable(ashore), "%s: washed from %s onto open ground" % [map_id, state])
			add.call(state, Vector3i(ashore.x, ashore.y, 1 - state.z))
		for way: Vector2i in map.portals.keys() + [Depths.top(map_id)]:
			var good := {Vector3i(way.x, way.y, 0): true, Vector3i(way.x, way.y, 1): true}
			var look: Array = good.keys()
			while not look.is_empty():
				for state: Vector3i in before.get(look.pop_back(), []):
					if not good.has(state):
						good[state] = true
						look.append(state)
			for state: Vector3i in states:
				assert_true(good.has(state), "%s: held at %s, never to come to %s" % [map_id, state, way])


## Its water is drawn as what bars the way for as long as it bars it: through
## its fall too, never as it rises, when it is still waded.
func test_the_water_looks_shut_for_as_long_as_it_is() -> void:
	var view := MapView.new(_floor("seacave"), null)
	view.stone = ShaderMaterial.new()
	view.stone.shader = preload("res://shaders/dungeon.gdshader")
	var tide := Tide.new(view)
	for phase: String in ["low", "rise", "high", "fall"]:
		tide._turn(Tide.is_high(phase))
		assert_eq(view.stone.get_shader_parameter("barred"), not view.data.is_walkable(tide.fords[0]), phase)
	tide.free()


## Time enough, and to spare: the widest channel is crossed at an overloaded
## hero's walk in a third of what the sea leaves open.
func test_a_crossing_takes_a_third_of_the_tide_at_most() -> void:
	var slow: float = PlayerMoves.SPEED * 0.6
	for map_id: String in FLOORS:
		var map := _floor(map_id)
		for tile: String in [Tide.FORD, Tide.RAFT]:
			for cell in Tide.cells_of(map, tile):
				map.shut = Tide.shut_at(map, tile == Tide.FORD)
				var steps := (Tide.bank_of(map, cell) - cell).length()
				assert_lte(steps, 2.0, "%s: %s lies by its bank" % [map_id, cell])
				assert_lt((steps * 2.0 + 1.0) * MapView.TILE / slow, float(_numbers()["high" if tile == Tide.RAFT else "low"]) / 3.0)


func test_nobody_lives_or_arrives_in_a_channel() -> void:
	for map_id: String in FLOORS:
		var map := _floor(map_id)
		assert_gt(Tide.cells_of(map, Tide.FORD).size(), 15, map_id)
		var kept: Array[Vector2i] = [Depths.top(map_id)]
		for cell: Vector2i in map.portals:
			kept.append(cell)
		for spawn: Dictionary in Bestiary.spawns_on(map_id):
			kept.append(Vector2i(int(spawn["x"]), int(spawn["y"])))
		for cell in kept:
			for way: Vector2i in BlackIce.WAYS + ([Vector2i.ZERO] as Array[Vector2i]):
				assert_false(map.tile_at(cell + way) in [Tide.FORD, Tide.RAFT, Tide.DEEP], "%s: the sea at %s" % [map_id, cell])


func test_the_stair_is_reached_by_raft_at_high_tide_alone() -> void:
	var map := _floor("seacave")
	map.shut = Tide.shut_at(map, false)
	assert_false(_walks(map, Vector2i(30, 11), Vector2i(35, 4)), "no way to the stair at low tide")
	map.shut = Tide.shut_at(map, true)
	assert_true(_walks(map, Vector2i(30, 11), Vector2i(35, 4)), "by the raft at high tide")


## At low water a raft lay from bank to bank a little way up its channel, a
## bridge to look at and a wall to walk into. Away, it is out of reach: no
## ground anyone can stand on touches it, corners too.
func test_a_raft_away_is_out_of_reach_of_every_bank() -> void:
	var map := _floor("seacave")
	map.shut = Tide.shut_at(map, false)
	var rafts := Tide.rafts_of(map)
	assert_eq(rafts.size(), 2)
	for raft: Array[Vector2i] in rafts:
		var off := Tide.drift_of(map, raft)
		assert_ne(off, Vector2i.ZERO, "%s drifts off" % [raft])
		for cell in raft:
			for far in range(1, off.length() + 1):
				assert_has([Tide.DEEP, Tide.RAFT], map.tile_at(cell + off.sign() * far), "%s drifts over water alone" % cell)
			for y in range(-1, 2):
				for x in range(-1, 2):
					var by := cell + off + Vector2i(x, y)
					assert_false(map.is_walkable(by), "%s away at %s: %s is ground beside it" % [cell, cell + off, by])


## The raft looks like what it does, with Reduce motion on too: straight at
## its mooring only while it holds, seen to come loose there all through the
## fall (swinging, or held askew), and off and askew while it is shut.
func test_a_raft_is_seen_to_come_loose_before_it_goes() -> void:
	var numbers := _numbers()
	for still: bool in [false, true]:
		var askew: Array[float] = []
		for i in roundi(Tide.period(numbers) * 60.0):
			var now := Tide.at(numbers, i / 60.0)
			var lies := Tide.raft_at(numbers, now, still)
			match String(now["phase"]):
				"high":
					assert_eq(lies, Vector2.ZERO, "moored, still %s" % still)
				"fall":
					assert_eq(lies.x, 0.0, "crossed until it goes, still %s" % still)
					askew.append(lies.y)
				_ when still:
					assert_eq(lies, Vector2.ONE, "away, and at once")
		# Within a third of a second, and as it goes.
		assert_gt(askew.slice(0, 20).max(), 0.9, "still %s" % still)
		assert_gt(askew[-1], 0.9, "still %s" % still)
		if still:
			assert_eq(askew.min(), 1.0, "every picture of the fall says so")
		else:
			assert_lt(askew.slice(20, 60).min(), 0.1, "swings back, not held")


## The smugglers' hoard is walked to at neither tide alone: over the creek at
## low, then by the raft at high.
func test_the_hoard_needs_both_tides() -> void:
	var map := _floor("seacave")
	var bank := Vector2i(40, 23)
	var nook := Vector2i(40, 18)
	for up: bool in [false, true]:
		map.shut = Tide.shut_at(map, up)
		assert_false(_walks(map, Vector2i(30, 22), nook), "never at one tide")
		assert_eq(_walks(map, Vector2i(30, 22), bank), not up, "the creek at low tide")
		assert_eq(_walks(map, bank, nook), up, "the raft at high tide")


func _walks(map: MapData, from: Vector2i, to: Vector2i) -> bool:
	var seen := {from: true}
	var look: Array[Vector2i] = [from]
	while not look.is_empty():
		var cell: Vector2i = look.pop_back()
		for way in BlackIce.WAYS:
			if not seen.has(cell + way) and map.is_walkable(cell + way):
				seen[cell + way] = true
				look.append(cell + way)
	return seen.has(to)
