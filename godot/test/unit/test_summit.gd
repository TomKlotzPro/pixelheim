extends GutTest
## The mountain's top (maps-src/summit.txt, SummitView): what stands on it is
## where its cells say, whoever climbs up can walk to all of it, and what ties
## Fafnyr there reaches him.

const T := MapView.TILE
var _map: MapData
var _reached := {}


func before_all() -> void:
	_map = MapData.load_by_id("summit")
	var todo: Array[Vector2i] = [_map.spawn]
	while not todo.is_empty():
		var at: Vector2i = todo.pop_back()
		if _reached.has(at) or not WorldTiles.is_walkable(_map.grid.get(at, "")):
			continue
		_reached[at] = true
		for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			todo.append(at + way)


func test_one_walks_all_over_it_and_back_down() -> void:
	assert_gt(_reached.size(), 300, "there is room for a company")
	for cell: Vector2i in _map.grid:
		if WorldTiles.is_walkable(_map.grid[cell]):
			assert_true(_reached.has(cell), "%s is cut off" % cell)
	for way_out: Vector2i in _map.portals:
		assert_true(_reached.has(way_out), "the steps down are walked onto")


func test_each_work_blocks_the_cells_it_stands_on() -> void:
	for id: String in SummitView.WORKS:
		var foot: Vector2 = SummitView.WORKS[id][1]
		assert_eq(_map.grid[Vector2i((foot - Vector2(0, 4)) / T)], "rock", id)


func test_the_hero_can_stand_by_each_thing_that_holds_him() -> void:
	for hold in SummitBeast.HOLDS:
		var foot: Vector2 = SummitView.WORKS[hold][1]
		var near := _reached.keys().filter(func(cell: Vector2i) -> bool: return (Vector2(cell * T) + Vector2(8, 8)).distance_to(foot) < 40.0)
		assert_gt(near.size(), 1, hold)
	assert_true(_reached.has(Vector2i(SummitBeast.AT) / T), "and where he stands is ground")


func test_every_place_of_the_reach_has_its_lights() -> void:
	var said: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SummitView.DIR + "summit.json"))
	var whose := {}
	for light: Array in said["lights"]:
		whose[light[2]] = true
	for place: String in SummitView.INKS:
		assert_true(whose.has(place), place)


func test_a_chain_is_whole_from_his_collar_to_its_ring() -> void:
	var beast := SummitBeast.new()
	add_child_autofree(beast)
	for hold in SummitBeast.HOLDS:
		var chain: SummitChain = beast.chains[hold]
		for pull: float in [0.0, 1.0]:
			beast.pull = pull
			var links := chain.links()
			assert_lt(links[0].distance_to(beast.position + beast.collar()), 1.0, "%s hangs from the collar" % hold)
			assert_lt(links[-1].distance_to(chain.ring), SummitChain.PITCH * 1.5, "%s ends in its ring" % hold)
			for i in range(1, links.size()):
				assert_lt(links[i].distance_to(links[i - 1]), SummitChain.PITCH * 1.6, "%s has no gap" % hold)
