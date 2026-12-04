extends GutTest
## Furnished rooms (PIX-163): every room's layout fits whole (no vignette
## skipped), Shade's pieces are furniture and never his villagers, and the
## dressing leaves the way in, the spawn, every keeper and every fixture
## within reach.

const ROOMS := {
	"town_inn": ["town_inn", 1], "town_shop": ["town_shop", 1], "town_smith": ["town_smith", 1],
	"town_alchemist": ["town_alchemist", 1], "town_hall": ["town_hall", 1],
	"town_house": ["town_house", 1], "town_house@2": ["town_house", 2], "town_house@3": ["town_house", 3],
	"observatory": ["observatory", 1], "keep": ["keep", 1], "morvax_forge": ["morvax_forge", 1],
}
## What the hero uses by facing it.
const FIXTURES := ["bed", "hearth", "forge", "anvil", "cauldron", "shelf", "trophy_shelf", "counter", "garden", "crate", "barrel"]


## The room as it was (`dress` false) or dressed: the hero's house with
## every improvement its tier takes (PIX-628).
func _room(key: String, dress: bool) -> MapData:
	var room: Array = ROOMS[key]
	var map := MapData.load_tiered(room[0], [], int(room[1]))
	var steps := Town.improvements_for(int(room[1])) if dress and map.id == PunyInterior.HOME else {}
	if dress and map.id == PunyInterior.HOME:
		PunyInterior.unbuilt(map.grid, steps)
	var plan := PunyInterior.plan(map.id, map.grid, steps)
	var blocked: Array = plan["blocked"]
	if dress:
		var dressed := PunyInterior.furnish(map.id + map.variant, map.grid, PunyInterior.reserved(map), steps)
		assert_eq(dressed["skipped"], [], "%s: every piece fits" % key)
		assert_gt(dressed["objects"].size() + dressed["tops"].size(), 8, "%s is furnished" % key)
		blocked = blocked + dressed["blocked"]
	for cell: Vector2i in blocked:
		map.grid[cell] = "wall"
	return map


## The cells the hero can walk to from the door.
func _reach(map: MapData) -> Dictionary:
	var door: Vector2i = map.portals.keys()[0]
	var start := door + Vector2i.UP
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		for side in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next: Vector2i = at + side
			if not seen.has(next) and map.is_walkable(next):
				seen[next] = true
				queue.append(next)
	return seen


func _beside(reach: Dictionary, cell: Vector2i) -> bool:
	for side in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if reach.has(cell + side):
			return true
	return false


func test_every_room_is_dressed_and_still_walkable() -> void:
	for key: String in ROOMS:
		var before := _reach(_room(key, false))
		var map := _room(key, true)
		var reach := _reach(map)
		assert_true(reach.has(map.spawn), "%s: the spawn" % key)
		for npc: Dictionary in Npcs._data()["npcs"]:
			if npc.get("mapId", "") == map.id:
				assert_true(_beside(reach, Vector2i(int(npc["x"]), int(npc["y"]))), "%s: %s can be talked to" % [key, npc["id"]])
		# Whatever fixture the hero could reach before, they still can.
		for cell: Vector2i in map.grid:
			if map.grid[cell] in FIXTURES and (_beside(before, cell) or before.has(cell)):
				assert_true(_beside(reach, cell) or reach.has(cell), "%s: the %s at %s" % [key, map.grid[cell], cell])
		# Room to move: at least half the open floor stays open.
		var floor := map.grid.values().filter(func(tile: String) -> bool: return tile == "floor").size()
		assert_gt(reach.size(), floor / 2, "%s keeps its floor" % key)


func test_pieces_are_furniture_never_villagers() -> void:
	for name: String in PunyInterior.interiors()["vignettes"]:
		var piece: Dictionary = PunyInterior.interiors()["vignettes"][name]
		for kind: String in ["rug", "objects", "tops", "lifted"]:
			for part: Array in piece[kind]:
				assert_lt(int(part[2]), 27500, "%s: tile %d is no villager" % [name, int(part[2])])
				assert_lt(int(part[1]), int(piece["size"][1]), name)


## PIX-628: each step of each improvement a house takes dresses its corner
## there whole, laid by hand in interiors.json (the bed's look alone where
## the room lays nothing for it); the bare house lays none of them; the
## manor's cauldron comes with the herb rack's last step.
func test_every_improvement_dresses_its_corner_in_every_house_that_takes_it() -> void:
	for tier in [1, 2, 3]:
		var key := "town_house" if tier == 1 else "town_house@%d" % tier
		var bare := MapData.load_tiered("town_house", [], tier)
		PunyInterior.unbuilt(bare.grid, {})
		assert_true(PunyInterior.furnish(key, bare.grid, PunyInterior.reserved(bare))["corners"].is_empty(), "%s bare" % key)
		for entry: Dictionary in Town.improvements():
			var id: String = entry["id"]
			for step in range(1, entry["steps"].size() + 1):
				if int(Town.improvement_step(id, step)["tier"]) > tier:
					continue
				var map := MapData.load_tiered("town_house", [], tier)
				PunyInterior.unbuilt(map.grid, {id: step})
				var dressed := PunyInterior.furnish(key, map.grid, PunyInterior.reserved(map), {id: step})
				assert_eq(dressed["skipped"], [], "%s: %s step %d fits" % [key, id, step])
				var laid: Array = dressed["corners"].get(id, [])
				assert_true(not laid.is_empty() or PunyInterior.HOME_LOOKS.has(id), "%s: %s step %d shows" % [key, id, step])
	var manor := MapData.load_tiered("town_house", [], 3)
	PunyInterior.unbuilt(manor.grid, {"herbs": 2})
	assert_false(manor.grid.values().has("cauldron"), "no nook before its step")
	manor = MapData.load_tiered("town_house", [], 3)
	PunyInterior.unbuilt(manor.grid, {"herbs": 3})
	assert_true(manor.grid.values().has("cauldron"), "the alchemy nook's cauldron")


## No window behind what hangs on a wall (PIX-582): the keep's and the
## smithy's weapons hung across their glass, the sun in through the swords.
## Every room that has windows keeps some.
func test_nothing_hangs_over_a_window() -> void:
	var covered := 0
	for key: String in ROOMS:
		var room: Array = ROOMS[key]
		var map := MapData.load_tiered(room[0], [], int(room[1]))
		var walls: Dictionary = PunyInterior.plan(map.id, map.grid)["walls"]
		var dressed := PunyInterior.furnish(map.id + map.variant, map.grid, PunyInterior.reserved(map))
		for cell: Vector2i in dressed["objects"].merged(dressed["tops"]):
			covered += int(PunyInterior.is_window(int(walls.get(cell, -1))))
		PunyInterior.unglaze(map.id, walls, dressed)
		for kind: String in ["objects", "tops", "lifted"]:
			for cell: Vector2i in dressed[kind]:
				assert_false(PunyInterior.is_window(int(walls.get(cell, -1))), "%s: its %s at %s hangs over a window" % [key, kind, cell])
		if not map.id in PunyInterior.WINDOWLESS:
			assert_true(walls.values().any(func(tile: int) -> bool: return PunyInterior.is_window(tile)), "%s keeps its windows" % key)
	assert_gt(covered, 0, "the layouts hang something where a window would be: the test sees it")


## PIX-593: the inn's floor is furnished across. Its middle stood empty, the
## common room's three tables on their rug at one end: a second rug with a
## table and a pie table left of the door's way, and a hearth rug with two
## stools; the way from the door to the bar stays open.
func test_the_inns_middle_floor_is_furnished() -> void:
	var map := MapData.load_by_id("town_inn")
	var dressed := PunyInterior.furnish("town_inn", map.grid, PunyInterior.reserved(map))
	for cell: Vector2i in [Vector2i(6, 6), Vector2i(9, 7), Vector2i(18, 3), Vector2i(21, 3)]:
		assert_true(dressed["objects"].has(cell), "a table or a seat at %s" % cell)
	for cell: Vector2i in [Vector2i(5, 5), Vector2i(10, 8), Vector2i(18, 3), Vector2i(21, 4), Vector2i(12, 6)]:
		assert_true(dressed["rug"].has(cell), "a rug's corner at %s" % cell)
	for y in range(4, 10):
		assert_false(Vector2i(8, y) in dressed["blocked"], "the way from the door to the bar open at (8, %d)" % y)
	assert_false(Vector2i(20, 3) in dressed["blocked"], "the hearth's front open")
