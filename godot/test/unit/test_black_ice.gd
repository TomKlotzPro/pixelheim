extends GutTest
## Black ice (features/black_ice): one rule for whoever steps on it, and the
## proof nobody is ever held on it: from every cell of the ice cave a hero
## may come to a stand on, sliding or thrown or rolled there, slides alone
## lead to every way out of the floor.

const DELTA := 1.0 / 60.0
## The ice cave's floors with black ice on them.
const FLOORS := ["icecave", "icecave_lake"]


## A floor as it is walked: its chests stand in the way, opened or not.
func _floor(map_id: String) -> MapData:
	var map := MapData.load_by_id(map_id)
	for chest: Dictionary in Interactables.chests_on(map_id):
		if chest["look"] == "chest":
			map.covered[Vector2i(int(chest["x"]), int(chest["y"]))] = true
	return map


func _glazed(map: MapData) -> Array[Vector2i]:
	return Tide.cells_of(map, BlackIce.TILE_ID)


## Every cell a hero at rest on `cell` may come to rest on next.
func _next(map: MapData, cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for way in BlackIce.WAYS:
		if map.is_walkable(cell + way):
			out.append(BlackIce.rest_of(map, cell, way) if map.tile_at(cell + way) == BlackIce.TILE_ID or map.tile_at(cell) == BlackIce.TILE_ID else cell + way)
	return out


## Every open cell a hero may stand on from which `goal` is come to.
func _lead_to(map: MapData, goal: Vector2i) -> Dictionary:
	var before := {}
	for cell: Vector2i in map.grid:
		if map.is_walkable(cell):
			for to in _next(map, cell):
				before.get_or_add(to, []).append(cell)
	var good := {goal: true}
	var look: Array[Vector2i] = [goal]
	while not look.is_empty():
		for cell: Vector2i in before.get(look.pop_back(), []):
			if not good.has(cell):
				good[cell] = true
				look.append(cell)
	return good


func test_every_state_of_every_floor_leads_to_every_way_out() -> void:
	for map_id: String in FLOORS:
		var map := _floor(map_id)
		var ways: Array = map.portals.keys() + [Depths.top(map_id)]
		assert_gte(ways.size(), 3, map_id)
		for way: Vector2i in ways:
			var good := _lead_to(map, way)
			for cell: Vector2i in map.grid:
				if map.is_walkable(cell):
					assert_true(good.has(cell), "%s: held at %s, never to come to %s" % [map_id, cell, way])


func test_nothing_waits_or_arrives_on_it_and_no_slide_runs_down_a_stair() -> void:
	for map_id: String in FLOORS:
		var map := _floor(map_id)
		assert_gt(_glazed(map).size(), 40, map_id)
		assert_ne(map.tile_at(Depths.top(map_id)), BlackIce.TILE_ID)
		for spawn: Dictionary in Bestiary.spawns_on(map_id):
			assert_ne(map.tile_at(Vector2i(int(spawn["x"]), int(spawn["y"]))), BlackIce.TILE_ID, "%s is at home on firm ground" % spawn["id"])
		for cell: Vector2i in map.portals:
			for way in BlackIce.WAYS:
				assert_ne(map.tile_at(cell + way), BlackIce.TILE_ID, "%s: ice at the door %s" % [map_id, cell])


## How few slides from `from` come to rest on a cell that `is_there`.
func _slides(map: MapData, from: Vector2i, is_there: Callable) -> int:
	var far := {from: 0}
	var look: Array[Vector2i] = [from]
	while not look.is_empty():
		var cell: Vector2i = look.pop_front()
		if is_there.call(cell):
			return far[cell]
		for to in _next(map, cell):
			var slid := map.tile_at(to) == BlackIce.TILE_ID or map.tile_at(cell) == BlackIce.TILE_ID or cell.distance_squared_to(to) > 1
			var cost: int = far[cell] + int(slid)
			if cost < int(far.get(to, 1 << 20)):
				far[to] = cost
				if slid:
					look.append(to)
				else:
					look.push_front(to)
	return 1 << 20


func test_the_frosted_hall_is_a_puzzle_and_the_frozen_chest_a_harder_one() -> void:
	var hall := _floor("icecave")
	var by_stair := func(cell: Vector2i) -> bool: return cell == Vector2i(38, 3)
	assert_eq(_slides(hall, Vector2i(33, 6), by_stair), 3, "from the long gallery")
	assert_eq(_slides(hall, Vector2i(38, 13), by_stair), 3, "from the passage below")
	assert_lte(_slides(hall, Vector2i(38, 3), func(cell: Vector2i) -> bool: return cell == Vector2i(33, 6)), 3, "and back")
	var lake := _floor("icecave_lake")
	var chest := Vector2i(30, 17)
	assert_gte(_slides(lake, Depths.top("icecave_lake"), func(cell: Vector2i) -> bool: return cell.distance_squared_to(chest) == 1), 3, "no straight slide comes to the chest")


## The body moved as `carries` says comes to rest where `rest_of` says, from
## every cell and every way, however far off the middle it set off.
func test_a_slide_ends_where_the_map_says() -> void:
	var map := _floor("icecave")
	for cell in _glazed(map):
		for way in BlackIce.WAYS:
			var ice := BlackIce.new()
			var at := Packs.middle(cell) + Vector2(way.y, way.x) * 5.0
			var going := ice.carries(map, at, Vector2(way), DELTA)
			var ticks := 0
			while going and ticks < 600:
				at += ice.velocity * DELTA
				ticks += 1
				going = ice.carries(map, at, Vector2.ZERO, DELTA)
			assert_lt(ticks, 600)
			assert_eq(Packs.cell_of(at), BlackIce.rest_of(map, cell, way), "%s going %s" % [cell, way])


## A strip of black ice eight cells long and two wide between firm ends.
func _strip() -> MapData:
	var map := MapData.new()
	map.id = "icecave"
	map.size = Vector2i(12, 4)
	for y in 4:
		for x in 12:
			map.grid[Vector2i(x, y)] = "wall" if y in [0, 3] or x in [0, 11] else ("glaze" if x in range(2, 10) else "floor")
	return map


func test_only_a_roll_turns_a_slide() -> void:
	var map := _strip()
	var ice := BlackIce.new()
	var at := Packs.middle(Vector2i(4, 1))
	assert_true(ice.carries(map, at, Vector2.RIGHT, DELTA))
	assert_true(ice.carries(map, at + Vector2(3, 0), Vector2.DOWN, DELTA), "the keys")
	assert_eq(ice.way, Vector2i.RIGHT)
	assert_true(ice.carries(map, at + Vector2(6, 0), Vector2.LEFT, DELTA, false, true, 250.0), "a roll")
	assert_eq(ice.way, Vector2i.LEFT)
	assert_almost_eq(ice.velocity.x, -250.0, 0.1, "as fast as a roll goes")


func test_off_the_ice_and_against_a_wall_nothing_carries() -> void:
	var map := _strip()
	var ice := BlackIce.new()
	assert_false(ice.carries(map, Packs.middle(Vector2i(1, 1)), Vector2.RIGHT, DELTA), "firm ground")
	assert_false(ice.carries(map, Packs.middle(Vector2i(4, 1)), Vector2.UP, DELTA), "a wall that way")
	assert_false(ice.carries(map, Packs.middle(Vector2i(4, 1)), Vector2.ZERO, DELTA), "standing")


func test_one_thrown_into_a_wall_pays_and_one_who_slid_there_does_not() -> void:
	var map := _strip()
	map.grid[Vector2i(9, 1)] = "rock"
	for thrown: bool in [true, false]:
		var ice := BlackIce.new()
		var at := Packs.middle(Vector2i(3, 1))
		var going := ice.carries(map, at, Vector2.RIGHT, DELTA, thrown)
		while going:
			at += ice.velocity * DELTA
			going = ice.carries(map, at, Vector2.ZERO, DELTA)
		assert_eq(ice.hits(), thrown)
		assert_false(ice.hits(), "once")
	assert_eq(BlackIce.slam(map, 200), 20)
	assert_eq(BlackIce.slam(map, 3), 1)


func test_a_roll_another_way_takes_the_slide_back_from_the_blow() -> void:
	var map := _strip()
	for way: Vector2 in [Vector2.LEFT, Vector2.RIGHT]:
		map.grid[Vector2i(1, 1)] = "rock"
		map.grid[Vector2i(10, 1)] = "rock"
		var ice := BlackIce.new()
		var at := Packs.middle(Vector2i(5, 1))
		var going := ice.carries(map, at, Vector2.RIGHT, DELTA, true)
		while going:
			at += ice.velocity * DELTA
			going = ice.carries(map, at, way, DELTA, false, true, 250.0)
		assert_eq(ice.hits(), way == Vector2.RIGHT, "rolled %s" % way)


## Held up by a body, not a wall: the slide is over, and costs nothing.
func test_a_body_in_the_way_ends_a_slide() -> void:
	var map := _strip()
	var ice := BlackIce.new()
	var at := Packs.middle(Vector2i(4, 1))
	ice.carries(map, at, Vector2.RIGHT, DELTA, true)
	for i in 10:
		ice.carries(map, at, Vector2.ZERO, DELTA)
	assert_eq(ice.way, Vector2i.ZERO)
	assert_false(ice.hits())


## A foe wanting a little north and much west, just come from the west,
## goes north rather than back and forth for good.
func test_a_foe_does_not_slide_back_and_forth() -> void:
	var map := _strip()
	assert_eq(BlackIce.way_of(map, Vector2i(9, 2), Vector2(-5, -2), Vector2i.RIGHT), Vector2i.UP)
	assert_eq(BlackIce.way_of(map, Vector2i(9, 2), Vector2(-5, -2)), Vector2i.LEFT)
	assert_eq(BlackIce.way_of(map, Vector2i(9, 2), Vector2(-5, 0), Vector2i.RIGHT), Vector2i.LEFT, "with nowhere else to lean")


## Rimefang's hall in the second half of its fight (GlassHall): its bands
## hold nobody away from a way out, and most of the ice between them is firm.
func test_the_glass_hall_frosted_over_holds_nobody() -> void:
	var map := _floor("icecave_glass")
	var bands := GlassHall.bands_of(map)
	assert_gt(bands.size(), 40)
	assert_lt(bands.size() * 3, Tide.cells_of(map, "ice").size(), "plain floor to stand on")
	GlassHall.turn(map, bands, true)
	assert_eq(_glazed(map).size(), bands.size())
	for way: Vector2i in map.portals.keys() + [Depths.top("icecave_glass"), Vector2i(Depths.shortcut_on("icecave_glass")["cell"]) + Vector2i.DOWN]:
		var good := _lead_to(map, way)
		for cell: Vector2i in map.grid:
			if map.is_walkable(cell):
				assert_true(good.has(cell), "held at %s, never to come to %s" % [cell, way])
	GlassHall.turn(map, bands, false)
	assert_eq(_glazed(map).size(), 0, "and as it was after")


## What stands on it is seen in it (IceMirror), and what stands a step before
## its edge; not what is away from it.
func test_what_stands_on_it_is_seen_in_it() -> void:
	var view := MapView.new(MapData.load_by_id("icecave_lake"), null)
	view.frozen = ShaderMaterial.new()
	view.actors = add_child_autofree(Node2D.new())
	var on := _glazed(view.data)[0]
	var firm := Vector2i(-1, -1)
	for cell: Vector2i in view.data.grid:
		if view.data.tile_at(cell) == "floor" and view.data.tile_at(cell + Vector2i.DOWN) == "floor":
			firm = cell
	var mirror := IceMirror.new(view)
	for cell: Vector2i in [on, on + Vector2i.UP, firm]:
		var stone := WorldArt.sprite("dungeon_ice", "boulder")
		stone.position = DungeonLayer.foot_of(cell)
		view.actors.add_child(stone)
	add_child_autofree(mirror)
	await get_tree().process_frame
	assert_eq(mirror.shown.keys(), view.actors.get_children().slice(0, 2), "the one on it and the one before it")
