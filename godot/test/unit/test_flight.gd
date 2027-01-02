extends GutTest
## A flight on the hero's own dragon (Flight): it comes down on free ground a
## walk reaches, three cells by three, the nearest there is; a gate the story
## holds shut is never flown past, to land behind it or to go on over the map
## it guards; and one goes on over the neighbour that lies past the edge.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## What each shut gate keeps, and a cell of the Reach behind it (the cliff's and
## the barricade's keep a road out alone).
const REGIONS := {"cliff": "saltmere", "bridge": "blackiron", "barricade": "greyhold", "avalanche": "frostgate"}

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")


## A field of `size` grass, `rows` drawn over it: "~" water, "#" a roof, "o" a
## way out.
func _field(rows: PackedStringArray) -> MapData:
	var map := MapData.new()
	map.id = "field"
	map.size = Vector2i(rows[0].length(), rows.size())
	for y in rows.size():
		for x in rows[y].length():
			map.grid[Vector2i(x, y)] = {"~": "water", "#": "roof"}.get(rows[y][x], "grass")
			if rows[y][x] == "o":
				map.portals[Vector2i(x, y)] = {"kind": "map"}
	return map


func test_it_comes_down_on_the_nearest_free_ground() -> void:
	var map := _field(["..........", "..##......", "..##......", "..........", "~~~~~~~~~~", "..........", "..........", ".........."])
	var ground := Flight.ground(map, Vector2i(0, 0), [])
	assert_true(Flight.lands(map, ground, Vector2i(6, 2)), "three by three of grass")
	assert_eq(Flight.nearest(map, ground, Vector2i(6, 2)), Vector2i(6, 2), "where it is, if there is room")
	assert_false(Flight.lands(map, ground, Vector2i(4, 2)), "never against a roof")
	assert_eq(Flight.nearest(map, ground, Vector2i(3, 2)), Vector2i(5, 2), "off a roof, beside the house")
	assert_eq(Flight.nearest(map, ground, Vector2i(6, 4)), Vector2i(6, 2), "off the water, on the bank")
	assert_eq(Flight.nearest(map, ground, Vector2i(6, 6)), Vector2i(6, 2), "never over there, where no walk goes")
	assert_eq(Flight.nearest(map, {}, Vector2i(6, 6)), Flight.NOWHERE, "nowhere is said")
	map.grid[Vector2i(7, 2)] = "forest"
	assert_false(Flight.lands(map, ground, Vector2i(6, 2)), "nor in the trees")


func test_never_on_a_way_out_nor_in_the_shallows() -> void:
	var map := _field([".....", ".....", "..o..", ".....", "....."])
	var ground := Flight.ground(map, Vector2i(0, 0), [])
	assert_false(Flight.lands(map, ground, Vector2i(2, 1)))
	map = _field([".....", ".....", ".....", ".....", "....."])
	map.shallows[Vector2i(2, 2)] = true
	assert_false(Flight.lands(map, Flight.ground(map, Vector2i(0, 0), []), Vector2i(1, 1)))


func test_no_gate_is_flown_past() -> void:
	var reach := MapData.load_by_id("overworld")
	var shut := Gates.closed_on("overworld", state.progression, state.settlement, state.world.discovered)
	assert_eq(shut.size(), 4, "a new hero finds them all shut")
	var ground := Flight.ground(reach, reach.spawn, shut)
	for gate: Dictionary in shut:
		var region: String = REGIONS[gate["id"]]
		assert_false(Flight.open(region, state.progression, state.settlement, state.world.discovered), "%s is not flown over" % region)
		for cell: Vector2i in Gates.beyond(gate)["cells"]:
			if ground.has(cell):
				fail_test("%s: %s behind it is landed on" % [gate["id"], cell])
				break
		for cell in Gates.cells_of(gate):
			assert_false(ground.has(cell), "nor on the %s itself" % gate["id"])
	assert_false(Flight.lands(reach, ground, Vector2i(60, 20)), "not in the Ash Fields, the bridge down")


func test_only_where_the_hero_has_been() -> void:
	assert_false(Flight.open("deepwood", state.progression, state.settlement, {}), "never walked")
	assert_true(Flight.open("deepwood", state.progression, state.settlement, {"deepwood": {"3,3": true}}), "walked, and no gate before it")
	for under: String in ["mountain_road", "castle_garden", "town_house", "saltmere_cave"]:
		assert_false(Flight.open(under, state.progression, state.settlement, {under: {"3,3": true}}), "%s has no sky to fly in" % under)


func test_what_lies_past_each_edge() -> void:
	for row: Array in [
		["overworld", Vector2i(2, 10), Vector2i.LEFT, "blackiron"], ["overworld", Vector2i(2, 45), Vector2i.LEFT, "mirefen"],
		["overworld", Vector2i(60, 2), Vector2i.UP, "frostgate"], ["overworld", Vector2i(94, 8), Vector2i.RIGHT, "greyhold"],
		["overworld", Vector2i(94, 45), Vector2i.RIGHT, "deepwood"], ["overworld", Vector2i(12, 62), Vector2i.DOWN, "saltmere"],
		["overworld", Vector2i(12, 2), Vector2i.UP, ""], ["overworld", Vector2i(80, 62), Vector2i.DOWN, ""],
		["saltmere", Vector2i(12, 32), Vector2i.DOWN, ""], ["town", Vector2i(40, 42), Vector2i.DOWN, ""],
	]:
		assert_eq(String(Flight.past(row[0], _edge(row[0], row[1], row[2]), row[2]).get("map", "")), row[3], "%s %s" % [row[0], row[2]])


## `cell` moved out to the last one on its map, the way `way` goes.
func _edge(map_id: String, cell: Vector2i, way: Vector2i) -> Vector2i:
	var size := MapData.size_by_id(map_id)
	while Rect2i(Vector2i.ZERO, size).has_point(cell + way):
		cell += way
	return cell


func test_out_of_the_village_one_is_before_its_walls() -> void:
	var walls := Flight.village()
	for way: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]:
		var out := Flight.past("town", Vector2i(70, 12), way)
		assert_eq(out["map"], "overworld")
		assert_false(walls.has_point(out["cell"]), "outside the walls %s" % way)
		assert_true(Rect2i(Vector2i.ZERO, MapData.size_by_id("overworld")).has_point(out["cell"]))


## Over every line between two maps, all along it and both ways: out of the
## clouds and straight on, no line is ever met twice (north of the village it
## flipped for ever), and every one is there from the other side too.
func test_no_line_is_crossed_twice_flying_straight_on() -> void:
	var maps := {}
	for map_id: String in ReachPlane.maps() + (["town"] as Array[String]):
		if Flight.under_the_sky(map_id):
			maps[map_id] = MapData.load_by_id(map_id)
	var pairs := {}
	for map_id: String in maps:
		var size: Vector2i = maps[map_id].size
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			for along in (size.x if side.x == 0 else size.y):
				var from := map_id
				var next := _flown(maps, from, Packs.middle(Vector2i(along, along).clamp(Vector2i.ZERO, size - Vector2i.ONE)), side)
				var crossed := {}
				while not next.is_empty():
					var line := "%s %s" % [from, next["map"]]
					pairs[line] = true
					if crossed.has(line):
						fail_test("%s, %s from %d: over it again by itself" % [line, side, along])
						return
					crossed[line] = true
					from = next["map"]
					next = _flown(maps, from, next["at"], side)
	for pair: String in pairs:
		var ends := pair.split(" ")
		assert_true(pairs.has("%s %s" % [ends[1], ends[0]]), "%s, and back again" % pair)
	assert_eq(pairs.size(), 22, "eleven lines between the seven maps and the village, both ways: %s" % [pairs.keys()])


## Flown straight on from `at` by Ride's own rule: the next map and where they
## come out over it, or {} where they are turned back.
func _flown(maps: Dictionary, map_id: String, at: Vector2, side: Vector2i) -> Dictionary:
	var map: MapData = maps[map_id]
	var size := Vector2(map.size * MapView.TILE)
	for _step in 400:
		var cell := Packs.cell_of(at)
		var there := {}
		if Flight.over_village(map_id, cell):
			there = {"map": "town", "cell": cell - Skyline.TOWN_AT}
		elif _past_edge(at, size, side):
			there = Flight.past(map_id, cell if map_id == "town" else _edge(map_id, cell, side), side)
			if there.is_empty():
				return {}
		if not there.is_empty():
			return {"map": there["map"], "at": Ride.come_in(map_id, maps[there["map"]], there["cell"], side)}
		at += Vector2(side) * MapView.TILE / 2.0
	return {}


func _past_edge(at: Vector2, size: Vector2, side: Vector2i) -> bool:
	var off: float = {Vector2i.LEFT: at.x, Vector2i.RIGHT: size.x - at.x, Vector2i.UP: at.y, Vector2i.DOWN: size.y - at.y}[side]
	return off < Ride.EDGE[side]
