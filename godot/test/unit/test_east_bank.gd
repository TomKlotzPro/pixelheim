extends GutTest
## The village's east bank (P-PIX-23): the land past the old east wall, as its
## ages leave it. The cells here are a contract: the castle's front, the
## quarter's fronts, the esplanade's things and the way home are drawn and
## written against them.

const EAST_GATE := [Vector2i(82, 20), Vector2i(82, 21), Vector2i(82, 22)]
## Each house's door and the age whose end raises it.
const QUARTER := {
	Vector2i(89, 18): 3, Vector2i(103, 18): 3, Vector2i(88, 29): 3, Vector2i(102, 29): 3,
	Vector2i(89, 9): 4, Vector2i(103, 9): 4, Vector2i(88, 38): 4, Vector2i(102, 38): 4,
}
const CASTLE := Rect2i(113, 6, 37, 12)
const STEP := Vector2i(131, 18)


func _town(age: int) -> MapData:
	return MapData.load_tiered("town", Town.projects_through(age), 1)


func test_the_map_grew_east_and_nothing_moved() -> void:
	var map := MapData.load_by_id("town")
	assert_eq(map.size, Vector2i(156, 52), "72 columns more, and the far meadow's eight rows")
	assert_eq(map.spawn, Vector2i(40, 30), "the square where it was")
	assert_eq(map.tile_at(Yards.HOME), "door_shut", "home where it was")
	for y in range(19, 21):
		assert_eq(map.tile_at(Vector2i(68, y)), "bridge", "the bridge where it was")


## Boarded up until the Village is built, then open three cells wide, and one
## can walk from the square to the castle's step at every age from there on.
func test_the_east_gate_opens_with_the_village() -> void:
	for age in Town.MAX_TIER + 1:
		var map := _town(age)
		for cell: Vector2i in EAST_GATE:
			assert_eq(map.is_walkable(cell), age >= 2, "age %d: %s" % [age, cell])
		assert_eq(_reached(map, map.spawn).has(STEP), age >= 2, "age %d: up to the castle's step" % age)


func test_the_avenue_and_the_esplanade_are_open_ground() -> void:
	for age: int in [3, 4]:
		var map := _town(age)
		for x in range(82, 152):
			for y in range(20, 23):
				assert_eq(map.tile_at(Vector2i(x, y)), "path", "age %d: the avenue at %s" % [age, Vector2i(x, y)])
		for y in range(20, 31):
			for x in range(111, 152):
				assert_eq(map.tile_at(Vector2i(x, y)), "path", "age %d: the esplanade at %s" % [age, Vector2i(x, y)])


## Each house stands once its age is built, on the plot staked out all through
## that age, its door onto ground one walks to (what is behind it: test_homes).
func test_the_quarter_comes_with_its_ages() -> void:
	for age in Town.MAX_TIER + 1:
		var map := _town(age)
		var reached := _reached(map, map.spawn)
		var plots := Town.plots(Town.projects_through(age))
		for door: Vector2i in QUARTER:
			assert_eq(map.tile_at(door).begins_with("door"), age >= QUARTER[door], "age %d: the house at %s" % [age, door])
			assert_eq(plots.any(func(plot: Dictionary) -> bool: return plot["rect"].has_point(door)), age == QUARTER[door] - 1, "age %d: %s staked out" % [age, door])
			if age >= QUARTER[door]:
				assert_true(reached.has(door + Vector2i.DOWN), "age %d: up to the door at %s" % [age, door])


## The castle's footprint blocks from the first day: the ruin until the hero's
## house is one, the castle after.
func test_the_castle_stands_on_the_ruins_own_ground() -> void:
	assert_eq(Yards.CASTLE, Vector2i(131, 17), "its door on the axis")
	var was: Dictionary = GameState.settlement.house.duplicate(true)
	for size in range(1, 5):
		GameState.settlement.house.merge({"owned": true, "tier": size}, true)
		var castle: Dictionary = HouseArt.plan("town", _town(Town.MAX_TIER).grid).filter(func(house: Dictionary) -> bool: return house["door"] == Yards.CASTLE)[0]
		assert_eq(castle["rect"], CASTLE, "its footprint")
		assert_eq(castle["piece"], "castle_great" if size == 4 else "castle_ruin", "size %d" % size)
	# The village's letter on its cloths, the crown's once somebody wears it.
	GameState.progression.story_seen.append(Crowning.CROWNED)
	assert_eq(HouseArt.plan("town", _town(Town.MAX_TIER).grid).filter(func(house: Dictionary) -> bool: return house["door"] == Yards.CASTLE)[0]["piece"], "castle_crowned")
	GameState.progression.story_seen.erase(Crowning.CROWNED)
	GameState.settlement.house = was


## Whatever flag a country chooses, the castle has its cloths.
func test_the_castle_hangs_every_flag() -> void:
	var birth := Realm.birth()
	for hung: Array in HouseArt.about("castle_crowned")["hangs"]:
		for cloth: Dictionary in birth["cloths"]:
			for device: Dictionary in birth["devices"]:
				var flag := "%s_%s" % [cloth["id"], device["id"]]
				assert_true(WorldArt.has("castle_flags", flag), flag)
				assert_true(Rect2i(Vector2i.ZERO, WorldArt.size("castle_flags", flag)).encloses(Rect2i(int(hung[0]), int(hung[1]), int(hung[2]), int(hung[3]))), flag)


## Every cell one can walk to from `start`.
func _reached(map: MapData, start: Vector2i) -> Dictionary:
	var out := {start: true}
	var front: Array[Vector2i] = [start]
	while not front.is_empty():
		var cell: Vector2i = front.pop_back()
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if not out.has(cell + side) and map.is_walkable(cell + side):
				out[cell + side] = true
				front.append(cell + side)
	return out
