extends GutTest
## The line a dungeon's rock keeps round its rooms (DungeonShape): a mason's
## corners stay corners and a stair of cells is one slanted wall; a cave's are
## worn round, a few pixels from the cells one walks on and no more.

const TILE := DungeonShape.TILE


## A sketch's open cells (".") as a shape, nothing held.
func _shape(rows: Array[String], look: String) -> DungeonShape:
	var open := PackedByteArray()
	for row in rows:
		for letter in row:
			open.append(1 if letter == "." else 0)
	return DungeonShape.new(open, rows[0].length(), look, PackedVector2Array(), 7)


const ROOM: Array[String] = [
	"XXXXXXXXXXXX",
	"XXXXXXXXXXXX",
	"XXXXXXXXXXXX",
	"XXXXXXXXXXXX",
	"XXXXXXXXXXXX",
	"XX........XX",
	"XX........XX",
	"XX........XX",
	"XX........XX",
	"XXXXXXXXXXXX",
]


func test_a_built_room_keeps_its_corners() -> void:
	var shape := _shape(ROOM, "vault")
	for x in shape.size.x:
		var inside := x >= 2 * TILE and x < 10 * TILE
		assert_eq(shape.spans[x].size(), DungeonShape.PARTS if inside else 0, "column %d" % x)
		if inside:
			assert_eq(Array(shape.spans[x]), [5 * TILE - DungeonShape.HIGH, 5 * TILE, 9 * TILE], "two storeys of wall over the room, column %d" % x)


func test_a_stair_of_cells_is_one_wall_at_a_slant() -> void:
	var shape := _shape([
		"XXXXXXXXXXXX",
		"XXXXXXXXXXXX",
		"XXXXXXXXXXXX",
		"XXXXXXXXXXXX",
		"XXXXXXX...XX",
		"XXXXXX....XX",
		"XXXXX.....XX",
		"XXXX......XX",
		"XX........XX",
		"XXXXXXXXXXXX",
	], "vault")
	for x in range(4 * TILE + TILE / 2, 7 * TILE):
		assert_between(shape.spans[x - 1][DungeonShape.FOOT] - shape.spans[x][DungeonShape.FOOT], 0, 2, "climbing evenly at %d" % x)


func test_a_cave_s_corners_are_worn_and_its_line_strays_a_few_pixels() -> void:
	for look: String in DungeonShape.BROKEN:
		var shape := _shape(ROOM, look)
		var corner := Vector2i(2 * TILE, 9 * TILE - 1)
		assert_ne(shape.kind(corner), DungeonShape.GROUND, "%s: a corner worn round" % look)
		assert_eq(shape.kind(corner + Vector2i(TILE, -TILE)), DungeonShape.GROUND, "%s: and no farther than that" % look)
		for x in range(4 * TILE, 8 * TILE):
			var foot := shape.near(x, 5 * TILE, DungeonShape.FOOT) - 5 * TILE
			assert_between(foot, -int(DungeonShape.STRAYS.y) - 1, int(DungeonShape.STRAYS.x) + 1, "%s: the wall's foot at %d" % [look, x])


## What one sees is what one walks on, on every floor there is.
func test_every_cell_is_seen_as_what_it_is() -> void:
	for dungeon_id: String in Depths.dungeons():
		for entry: Dictionary in Depths.floors(dungeon_id):
			var map := MapData.load_by_id(entry["mapId"])
			var shape := DungeonArt.shape_of(map, DungeonLook.of(map.id))
			var door: Vector2i = Depths.shortcut_on(map.id).get("cell", DungeonLook.NOWHERE)
			for cell: Vector2i in map.grid:
				var open := cell != door and (not DungeonLook.solid(map.grid, cell) or DungeonLook.is_pillar(map.grid, cell))
				var seen := shape.kind((cell + Vector2i.ONE * DungeonArt.EDGE) * TILE + Vector2i.ONE * TILE / 2)
				assert_eq(seen == DungeonShape.GROUND, open, "%s: %s" % [map.id, cell])


func test_a_floor_has_the_same_line_every_visit() -> void:
	assert_eq(_shape(ROOM, "ice").spans, _shape(ROOM, "ice").spans)
