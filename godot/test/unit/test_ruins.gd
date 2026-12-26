extends GutTest
## The old stone ruins in the open (Ruins, PIX-381): which walls are a ruin's,
## that every cell of them lies under a piece and still blocks, that what stands
## between the hero and the floor is low, that no piece stands beside its like,
## and that the same map raises the same ruin every time.

## The maps the Reach's ruins stand on.
const RUINS := ["mirefen", "deepwood"]


## A grid from rows of letters.
func _grid(rows: Array) -> Dictionary:
	var names := {".": "grass", "#": "wall", "_": "floor"}
	var grid := {}
	for y in rows.size():
		for x in String(rows[y]).length():
			grid[Vector2i(x, y)] = names[rows[y][x]]
	return grid


func test_the_reach_s_ruins_and_no_other_walls() -> void:
	for map_id: String in RUINS + ["greyhold", "town", "overworld", "frostgate", "saltmere"]:
		assert_eq(Ruins.plan(MapData.load_by_id(map_id).grid).is_empty(), map_id not in RUINS, "%s's ruins" % map_id)


func test_every_wall_of_a_ruin_lies_under_a_piece_and_still_blocks() -> void:
	for map_id: String in RUINS:
		var data := MapData.load_by_id(map_id)
		var under := {}
		for piece: Dictionary in Ruins.plan(data.grid):
			for x in int(piece["wide"]):
				for up in 1 if piece["piece"] == Ruins.STONE else Ruins.rows_of(piece["piece"]):
					under[piece["cell"] + Vector2i(x, -up)] = true
				if piece["piece"] != Ruins.ARCH:
					assert_eq(data.grid[piece["cell"] + Vector2i(x, 0)], "wall", "%s: %s at %s stands on what blocks" % [map_id, piece["piece"], piece["cell"]])
		for cell: Vector2i in data.grid:
			if data.grid[cell] == "wall":
				assert_true(under.has(cell), "%s's wall %s is seen" % [map_id, cell])
				assert_false(data.is_walkable(cell), "and blocks")


func test_what_stands_before_the_floor_is_low() -> void:
	var before := Ruins.plan(_grid(["........", ".######.", ".#____#.", ".#____#.", ".######.", "........"])).filter(func(piece: Dictionary) -> bool: return piece["cell"].y == 4 and piece["wide"] > 1)
	assert_false(before.is_empty())
	for piece: Dictionary in before:
		assert_has(Ruins.LOW + [Ruins.FALLEN], piece["piece"], "the hero is seen over it")


func test_no_piece_stands_beside_its_like() -> void:
	for map_id: String in RUINS:
		var stands := Ruins.plan(MapData.load_by_id(map_id).grid).filter(func(piece: Dictionary) -> bool: return piece["piece"] != Ruins.STONE)
		for i in stands.size():
			for j in i:
				if stands[i]["piece"] == stands[j]["piece"]:
					var way: Vector2i = (stands[i]["cell"] - stands[j]["cell"]).abs()
					assert_gt(way.x + way.y, 2, "%s: %s at %s and %s" % [map_id, stands[i]["piece"], stands[i]["cell"], stands[j]["cell"]])


func test_an_arch_stands_over_a_way_in_of_two() -> void:
	assert_true(Ruins.plan(MapData.load_by_id("deepwood").grid).any(func(piece: Dictionary) -> bool: return piece["piece"] == Ruins.ARCH), "the courtyard's")


func test_a_wall_without_a_floor_is_no_ruin() -> void:
	assert_true(Ruins.plan(_grid(["....", ".##.", ".##.", "...."])).is_empty())


func test_the_same_map_raises_the_same_ruin() -> void:
	var grid := MapData.load_by_id("deepwood").grid
	assert_eq(Ruins.plan(grid), Ruins.plan(grid))
