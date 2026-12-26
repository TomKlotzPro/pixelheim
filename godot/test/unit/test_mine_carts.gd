extends GutTest
## The mine's carts (features/mine_carts): the way one goes, where whoever it
## meets lands, and the proof nobody is ever held by one: every state (a
## cell, where each cart stands, which rocks are left) a hero can bring about
## leads to every way out of the floor.

const FLOOR := "shafts"


func _floor(id := FLOOR) -> MapData:
	var map := MapData.load_by_id(id)
	for chest: Dictionary in Interactables.chests_on(id):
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


## The floor with its carts and rocks as `stands` has them.
func _stand(map: MapData, rails: Array[Array], stands: Dictionary) -> void:
	map.shut = stands["rocks"].duplicate()
	for i in rails.size():
		map.shut[rails[i][stands["at"][i]]] = true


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


## Every state a hero can find themselves in: a cart sent whenever, from
## however far (a shot), the hero anywhere they can walk to, thrown off the
## rail or not. From each, every way out is still to be come to by walking
## and by pushing a cart from beside its rail alone.
func test_every_state_leads_to_every_way_out() -> void:
	var map := _floor()
	var rails := MineCarts.rails_of(map)
	var out := {}
	var before := {}
	var next: Array[Dictionary] = [{"from": Depths.top(FLOOR), "floor": {"at": _starts(map, rails), "rocks": _rocks(map)}}]
	while not next.is_empty():
		var here: Dictionary = next.pop_back()
		var stands: Dictionary = here["floor"]
		_stand(map, rails, stands)
		var walked := _walked(map, here["from"])
		# One stretch of floor is one state: any cell of it is come to from
		# any other.
		var first: Vector2i = walked.keys().min()
		var key := var_to_str([first, stands])
		if here.has("came"):
			before.get_or_add(key, []).append(here["came"])
		if out.has(key):
			continue
		out[key] = map.portals.keys().filter(func(way: Vector2i) -> bool: return walked.has(way))
		for i in rails.size():
			var rail: Array[Vector2i] = rails[i]
			var sent := _sent(rail, stands["at"][i], stands["rocks"])
			var then := {"at": stands["at"].duplicate(), "rocks": sent["rocks"]}
			then["at"][i] = sent["at"]
			_stand(map, rails, then)
			var known := {}
			for cell: Vector2i in walked:
				var aside := MineCarts.aside(map, cell)
				assert_true(map.is_walkable(aside) and not rail.has(aside), "%s: thrown from %s onto open ground" % [stands, cell])
				for lands: Vector2i in [cell, aside]:
					if map.is_walkable(lands) and not known.has(lands):
						known.merge(_walked(map, lands))
						next.append({"from": lands, "floor": then})
			for step in BlackIce.WAYS:
				var by := rail[stands["at"][i]] + step
				if walked.has(by) and not rail.has(by):
					next.append({"from": by, "floor": then, "came": key})
	assert_gt(out.size(), 8, "carts sent and rocks broken")
	assert_eq(map.portals.size(), 2, "the way up and the way down")
	for way: Vector2i in map.portals:
		var good := {}
		for key: String in out:
			if way in out[key]:
				good[key] = true
		var look: Array = good.keys()
		while not look.is_empty():
			for key: String in before.get(look.pop_back(), []):
				if not good.has(key):
					good[key] = true
					look.append(key)
		for key: String in out:
			assert_true(good.has(key), "held, never to come to %s: %s" % [way, key])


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
	var nook := rails.filter(func(rail: Array[Vector2i]) -> bool: return rail.has(Vector2i(3, 13)))[0] as Array[Vector2i]
	var chest: Dictionary = Interactables.chests_on(FLOOR).filter(func(one: Dictionary) -> bool: return one["id"] == "shafts_brakeman")[0]
	var stands := {"at": nook.find(Vector2i(3, 13)), "rocks": _rocks(map)}
	for reached: bool in [false, false, true]:
		map.shut = stands["rocks"].duplicate()
		map.shut[nook[stands["at"]]] = true
		var walked := _walked(map, Depths.top(FLOOR))
		assert_eq(BlackIce.WAYS.any(func(step: Vector2i) -> bool: return walked.has(Vector2i(int(chest["x"]), int(chest["y"])) + step)), reached, "the chest, %s" % stands)
		stands = _sent(nook, stands["at"], stands["rocks"])


func test_it_outruns_a_walk_and_costs_hero_and_foe_the_same_share() -> void:
	var numbers := Depths.idea(FLOOR)
	assert_eq(numbers["kind"], "carts")
	assert_gt(float(numbers["speed"]), PlayerMoves.SPEED * 1.5, "faster than a walk")
	assert_gte(float(numbers["rumble"]), 0.5, "a beat to step off")
	assert_between(float(numbers["crush"]), 0.15, 0.35, "it hurts, and never fells one unhurt")
	for other: String in ["shafts_gallery", "seacave", "town"]:
		assert_false(MineCarts.on(MapData.load_by_id(other)), "%s has none" % other)


## The Seam Warden's hall: one rail, its cart under the rocks while he lives
## and never again once he is no more. Wherever it stands, all of the hall and
## its ways out are walked to, and none of them, nor his lair, lies on it.
func test_the_wardens_hall_is_open_wherever_its_cart_stands() -> void:
	const HALL := "shafts_blackseam"
	var map := _floor(HALL)
	var rails := MineCarts.rails_of(map)
	assert_eq(rails.size(), 1, "one rail")
	var rail: Array[Vector2i] = rails[0]
	assert_eq(_starts(map, rails), [0] as Array[int], "its cart at an end")
	var kept: Array[Vector2i] = [Depths.top(HALL), Hunts.lair(Hunts.named("seam_warden")), Vector2i(Depths.shortcut_on(HALL)["cell"]) + Vector2i.DOWN]
	kept.append_array(map.portals.keys())
	var whole := _walked(map, Depths.top(HALL))
	for cell in kept:
		assert_false(rail.has(cell), "%s is off the rail" % cell)
	for at: int in [0, rail.size() - 1]:
		map.shut = {rail[at]: true}
		var left := _walked(map, Depths.top(HALL))
		assert_eq(whole.keys().filter(func(cell: Vector2i) -> bool: return not left.has(cell)), [rail[at]], "the cart at %s shuts its own cell alone" % rail[at])
		assert_true(BlackIce.WAYS.any(func(step: Vector2i) -> bool: return left.has(rail[at] + step) and not rail.has(rail[at] + step)), "pushed from beside the rail")
	var hunted := GameState.progression.hunted.duplicate()
	GameState.progression.hunted.erase("seam_warden")
	assert_true(MineCarts.under_rocks(HALL), "under the rocks while he lives")
	assert_false(MineCarts.under_rocks(FLOOR), "the floors above have theirs free")
	GameState.progression.hunted.append("seam_warden")
	assert_false(MineCarts.under_rocks(HALL), "and free once he is no more")
	GameState.progression.hunted.assign(hunted)


## The roof is told as long as any change of the ground is, and a cart costs
## the Warden a breath, not the fight.
func test_what_the_wardens_cart_costs_him() -> void:
	var costs: Dictionary = Hunts.named("seam_warden")["act"]["cart"]
	assert_between(float(costs["crush"]), 0.05, 0.12, "three or four in a fight, not one")
	assert_gte(float(costs["open"]), 2.0, "time to come over and strike")
	assert_gte(MineCarts.TOLD_S, 1.2, "the roof, and the cart rolling back, told on the ground first")
