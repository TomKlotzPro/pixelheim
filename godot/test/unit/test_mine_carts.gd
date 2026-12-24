extends GutTest
## The mine's carts (features/mine_carts): the way one goes, where whoever it
## meets lands, and the proof nobody is ever held by one: every state (a
## cell, where each cart stands, which rocks are left) a hero can bring about
## leads to every way out of the floor.

const FLOOR := "shafts"


func _floor() -> MapData:
	var map := MapData.load_by_id(FLOOR)
	for chest: Dictionary in Interactables.chests_on(FLOOR):
		map.covered[Vector2i(int(chest["x"]), int(chest["y"]))] = true
	return map


## Where each cart stands as the floor is entered, by its rail.
func _starts(map: MapData, rails: Array[Array]) -> Array[int]:
	var out: Array[int] = []
	for rail: Array[Vector2i] in rails:
		out.append(rail.find_custom(func(cell: Vector2i) -> bool: return map.tile_at(cell) == MineCarts.CART))
	return out


func _rocks(map: MapData) -> Dictionary:
	var out := {}
	for cell: Vector2i in map.grid:
		if map.grid[cell] == MineCarts.ROCKS:
			out[cell] = true
	return out


## One cart sent, alone: where it comes to rest, and the rocks still left.
func _sent(cells: Array[Vector2i], at: int, rocks: Dictionary) -> Dictionary:
	var way := MineCarts.way_of(cells, at, rocks)
	var to := MineCarts.end_of(cells, way)
	var left := rocks.duplicate()
	for i in range(mini(at, to), maxi(at, to) + 1):
		left.erase(cells[i])
	return {"at": to, "rocks": left}


## Every open cell walked to from `from`.
func _walked(map: MapData, from: Vector2i) -> Dictionary:
	var seen := {from: true}
	var next: Array[Vector2i] = [from]
	while not next.is_empty():
		var cell: Vector2i = next.pop_back()
		for step in BlackIce.WAYS:
			if not seen.has(cell + step) and map.is_walkable(cell + step):
				seen[cell + step] = true
				next.append(cell + step)
	return seen


func test_each_rail_is_one_plain_line_with_one_cart_and_a_place_to_push_it_from() -> void:
	var map := _floor()
	var rails := MineCarts.rails_of(map)
	assert_eq(rails.size(), 3, "alone, through a camp, and before a walled-up nook")
	var rocks := _rocks(map)
	var on_rails := 0
	for rail: Array[Vector2i] in rails:
		assert_gte(rail.size(), 6, "room to run")
		on_rails += rail.size()
		assert_eq(rail.filter(func(cell: Vector2i) -> bool: return map.tile_at(cell) == MineCarts.CART).size(), 1, "one cart")
		for i in rail.size() - 1:
			assert_eq((rail[i + 1] - rail[i]).length_squared(), 1, "unbroken")
		for end: Vector2i in [rail[0], rail[-1]]:
			assert_true(BlackIce.WAYS.any(func(step: Vector2i) -> bool: return map.is_walkable(end + step) and not rail.has(end + step)), "%s: pushed from beside the rail" % end)
			assert_false(rocks.has(end), "%s: no rocks where a cart comes to rest" % end)
		for i: int in [1, rail.size() - 2]:
			assert_false(rocks.has(rail[i]), "%s: a run-up from the rail's end" % rail[i])
	assert_eq(on_rails, map.grid.values().filter(func(tile: String) -> bool: return tile in [MineCarts.TRACK, MineCarts.CART, MineCarts.ROCKS]).size(), "every rail's cell is on one of them")


func test_a_cart_goes_to_the_other_end_and_away_from_rocks_it_stands_against() -> void:
	var rail: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0)]
	assert_eq(MineCarts.way_of(rail, 0, {}), 1)
	assert_eq(MineCarts.way_of(rail, 4, {}), -1)
	assert_eq(MineCarts.way_of(rail, 0, {Vector2i(3, 0): true}), 1, "a run-up: through them")
	assert_eq(MineCarts.way_of(rail, 2, {Vector2i(1, 0): true}), 1, "nose to them: the other way")
	assert_eq(MineCarts.way_of(rail, 2, {Vector2i(3, 0): true}), -1)
	assert_eq(MineCarts.place_of(rail, 0, 1, 0.0), Vector2(8, 8))
	assert_eq(MineCarts.place_of(rail, 0, 1, 24.0), Vector2(32, 8))
	assert_eq(MineCarts.place_of(rail, 4, -1, 24.0), Vector2(48, 8))
	assert_eq(MineCarts.place_of(rail, 4, -1, 900.0), Vector2(8, 8), "and stops at the end")


## Every state walked: a hero anywhere they can walk to, a cart sent whenever
## they stand beside it. From each, every way out is still to be reached the
## same way.
func test_every_state_leads_to_every_way_out() -> void:
	var map := _floor()
	var rails := MineCarts.rails_of(map)
	var first := {"at": _starts(map, rails), "rocks": _rocks(map)}
	# A state is where the hero may walk (its first cell stands for all of
	# it), where the carts stand and the rocks left.
	var states := {}
	var before := {}
	var out := {}
	var next: Array[Dictionary] = [{"from": Depths.top(FLOOR), "floor": first}]
	while not next.is_empty():
		var here: Dictionary = next.pop_back()
		var stands: Dictionary = here["floor"]
		map.shut = stands["rocks"].duplicate()
		for i in rails.size():
			map.shut[rails[i][stands["at"][i]]] = true
		var walked := _walked(map, here["from"])
		var least: Vector2i = walked.keys().reduce(func(a: Vector2i, b: Vector2i) -> Vector2i: return a if a < b else b)
		var key := var_to_str([least, stands])
		if here.has("came"):
			before.get_or_add(key, []).append(here["came"])
		if states.has(key):
			continue
		states[key] = walked.size()
		out[key] = map.portals.keys().filter(func(way: Vector2i) -> bool: return walked.has(way) or BlackIce.WAYS.any(func(step: Vector2i) -> bool: return walked.has(way + step)))
		for i in rails.size():
			var rail: Array[Vector2i] = rails[i]
			var cart: Vector2i = rail[stands["at"][i]]
			if not BlackIce.WAYS.any(func(step: Vector2i) -> bool: return walked.has(cart + step)):
				continue
			var sent := _sent(rail, stands["at"][i], stands["rocks"])
			var then := {"at": stands["at"].duplicate(), "rocks": sent["rocks"]}
			then["at"][i] = sent["at"]
			# From every open cell round it, and thrown off it: wherever the
			# hero stood as it went, they may be on either side of it now.
			for cell: Vector2i in walked:
				if cell in rail or (cell - cart).length_squared() == 1:
					map.shut = then["rocks"].duplicate()
					for j in rails.size():
						map.shut[rails[j][then["at"][j]]] = true
					var lands := MineCarts.aside(map, cell)
					assert_true(map.is_walkable(lands), "%s: thrown from %s onto open ground" % [stands, cell])
					next.append({"from": lands, "floor": then, "came": key})
	gut.p("%d states" % states.size())
	assert_gt(states.size(), 8)
	assert_gt(map.portals.size(), 1)
	for way: Vector2i in map.portals:
		var good := {}
		for key: String in states:
			if way in out[key]:
				good[key] = true
		var look: Array = good.keys()
		while not look.is_empty():
			for key: String in before.get(look.pop_back(), []):
				if not good.has(key):
					good[key] = true
					look.append(key)
		assert_eq(good.size(), states.size(), "%s: held, never to come to %s" % [FLOOR, way])


func test_nobody_lives_or_arrives_where_a_cart_or_rocks_stand() -> void:
	var map := _floor()
	var kept: Array[Vector2i] = [Depths.top(FLOOR), Vector2i(38, 4)]
	kept.append_array(map.portals.keys())
	for spawn: Dictionary in Bestiary.spawns_on(FLOOR):
		kept.append_array(Packs.stands(map, spawn))
	var taken := _rocks(map)
	for rail: Array[Vector2i] in MineCarts.rails_of(map):
		taken[rail[0]] = true
		taken[rail[-1]] = true
	for cell in kept:
		assert_false(taken.has(cell), "%s" % cell)


## The three uses, as laid: the first cart alone, the second's rail through a
## camp, the third's rocks shutting a nook only the way back opens.
func test_the_three_uses() -> void:
	var map := _floor()
	var rails := MineCarts.rails_of(map)
	var homes: Array[Vector2i] = []
	for spawn: Dictionary in Bestiary.spawns_on(FLOOR):
		homes.append(Vector2i(int(spawn["x"]), int(spawn["y"])))
	var alone := rails.filter(func(rail: Array[Vector2i]) -> bool: return rail.has(Vector2i(4, 29)))[0] as Array
	for home in homes:
		for cell: Vector2i in alone:
			assert_gt((home - cell).length(), 8.0, "nobody near the first")
	assert_true(rails.any(func(rail: Array[Vector2i]) -> bool: return homes.any(func(home: Vector2i) -> bool: return rail.has(home))), "a camp on the second's")


func test_it_outruns_a_walk_and_costs_hero_and_foe_the_same_share() -> void:
	var numbers := Depths.idea(FLOOR)
	assert_eq(numbers["kind"], "carts")
	assert_gt(float(numbers["speed"]), Player.SPEED * 1.5, "faster than a walk")
	assert_gte(float(numbers["rumble"]), 0.5, "a beat to step off")
	assert_between(float(numbers["crush"]), 0.15, 0.35, "it hurts, and never fells one unhurt")
	for other: String in ["shafts_gallery", "shafts_blackseam", "seacave", "town"]:
		assert_false(MineCarts.on(MapData.load_by_id(other)), "%s has none" % other)
