extends GutTest
## In a dungeon the rock's line is drawn worn round or at a slant where it goes
## a cell in or out (DungeonShape), and one slides along it (BlockersLayer.
## slants): the hero, one key held, stopped dead at each hidden corner of a
## wall they saw run straight.

const PACE := 95.0

## A stair of single cells and, past it, one step alone (W = wall, . = floor).
const STAIR := [
	"WWWWWWWWWWWWWW",
	"W....WWWWWWWWW",
	"W.....WWWWWWWW",
	"W......WWWWWWW",
	"W.......WWWWWW",
	"W............W",
	"W............W",
	"WWWWWWWWWWWWWW",
]
const STEP := [
	"WWWWWWWWWWWWWW",
	"W.....WWWWWWWW",
	"W............W",
	"W............W",
	"WWWWWWWWWWWWWW",
]


func _map(rows: Array, id: String) -> MapData:
	var map := MapData.new()
	map.id = id
	map.style = "cave"
	map.size = Vector2i(String(rows[0]).length(), rows.size())
	for y in rows.size():
		for x in String(rows[y]).length():
			map.grid[Vector2i(x, y)] = "wall" if rows[y][x] == "W" else "floor"
	return map


## A hero's body walked from `cell` with `way` held for `ticks`, among what
## `map`'s cells block; the cell it is in then.
func _walked(map: MapData, cell: Vector2i, way: Vector2, ticks := 200) -> Vector2i:
	var layer := MapView.tile_layer_of(BlockersLayer.blockers())
	add_child(layer)
	for each: Vector2i in map.grid:
		BlockersLayer.lay(layer, map, each, not map.is_walkable(each))
	var hero := CharacterBody2D.new()
	hero.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Player.BODY
	shape.position = Player.BODY_AT
	hero.add_child(shape)
	add_child(hero)
	hero.position = MapView.center(cell)
	await wait_physics_frames(2)
	for i in ticks:
		hero.velocity = way * PACE
		hero.move_and_slide()
		assert_true(map.is_walkable(Packs.cell_of(hero.position)), "never in the rock: %s" % hero.position)
	var at := Packs.cell_of(hero.position)
	hero.free()
	layer.free()
	await wait_physics_frames(1)
	return at


func test_one_key_carries_the_hero_along_a_slant() -> void:
	for id: String in ["seacave", "cellars"]:
		assert_eq(await _walked(_map(STAIR, id), Vector2i(1, 1), Vector2.RIGHT), Vector2i(12, 5), "%s: down the slant and on to the far wall" % id)
		assert_eq(await _walked(_map(STAIR, id), Vector2i(7, 6), Vector2.UP), Vector2i(4, 1), "%s: up it" % id)


func test_a_step_alone_is_worn_in_a_hollow_and_a_corner_in_a_masons_wall() -> void:
	assert_eq(await _walked(_map(STEP, "seacave"), Vector2i(1, 1), Vector2.RIGHT), Vector2i(12, 2))
	assert_eq(await _walked(_map(STEP, "cellars"), Vector2i(1, 1), Vector2.RIGHT), Vector2i(5, 1))


func test_the_middle_of_every_cell_is_still_a_place_to_stand() -> void:
	var feet := Rect2(Player.BODY_AT - Player.BODY / 2.0, Player.BODY)
	var half := MapView.TILE / 2.0
	for upper: bool in [true, false]:
		var beside := half + feet.position.x
		var over := half + feet.position.y if upper else half - feet.end.y
		var filled: int = BlockersLayer.FILLS["upper" if upper else "lower"]
		assert_true(filled <= beside + over, "the hero fits at the middle of a filled cell")
		assert_eq(filled + int(BlockersLayer.CUTS["lower" if upper else "upper"]), MapView.TILE, "the filled and the cut are one straight line")


## Slides and tides go by the cell (test_black_ice, features/tide).
func test_nothing_slants_by_black_ice_or_water() -> void:
	for id: String in ["glaze", "ford", "sea", "raft"]:
		var map := _map(STAIR, "icecave")
		for cell: Vector2i in map.grid:
			if map.grid[cell] == "floor":
				map.grid[cell] = id
		for cell: Vector2i in map.grid:
			assert_eq(BlockersLayer.slants(map, cell), 0, "%s at %s" % [id, cell])
