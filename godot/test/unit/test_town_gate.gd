extends GutTest
## Pixelheim's rampart and its gate (PIX-248, Tom: "double rempart ça fait
## bizarre à l'intérieur du village et l'entrée est pas claire ni la
## sortie"): one wall round the village, not two; its gate three wide like
## the Reach's passes, between two towers, torches either side, the road
## running on through it, scorched while the ruins stand; the ways through it
## land on the open road facing away from it; and a save from before wakes
## inside the walls. The same gatehouse from the Reach: test_skyline. Pure:
## none of it needs the paid art.

const GATE := [Vector2i(39, 2), Vector2i(40, 2), Vector2i(41, 2)]
const REACH_GATE := [Vector2i(47, 42), Vector2i(48, 42), Vector2i(49, 42)]
const INSIDE := Vector2i(40, 3)
const OUTSIDE := Vector2i(48, 41)
const AGES := [0, 1, 2, 3, 4]


func _town(age := 1) -> MapData:
	return MapData.load_tiered("town", Town.projects_through(age), 1)


func _planned(map: MapData) -> MapData:
	MapView.new(map, null).plan(map.spawn)
	return map


func _wall(map: MapData, cell: Vector2i) -> bool:
	return map.tile_at(cell) in PunyTerrain.RAMPART


func test_one_wall_round_the_town_not_two() -> void:
	var map := MapData.load_by_id("town")
	# A wall two deep is four cells of it in a square somewhere; one wall,
	# even round its corners, never is.
	for cell: Vector2i in map.grid:
		var square := [cell, cell + Vector2i.RIGHT, cell + Vector2i.DOWN, cell + Vector2i.ONE]
		assert_false(square.all(func(c: Vector2i) -> bool: return _wall(map, c)), "one wall at %s, not a band" % cell)
	for x in map.size.x:
		for y in [0, 1]:
			assert_false(_wall(map, Vector2i(x, y)), "the fields outside at (%d, %d)" % [x, y])
		var top := Vector2i(x, 2)
		if x == 0 or x == map.size.x - 1:
			assert_false(_wall(map, top), "a field past the corner at %s" % top)
		elif top in GATE:
			assert_eq(map.tile_at(top), "door", "the gate at %s" % top)
		elif map.tile_at(top) != "water":
			assert_eq(map.tile_at(top), "wall", "the north wall at %s" % top)
	for y in range(3, map.size.y):
		assert_false(_wall(map, Vector2i(0, y)), "a field west of the wall")
		assert_false(_wall(map, Vector2i(map.size.x - 1, y)), "and east of it")
		assert_eq(map.tile_at(Vector2i(1, y)), "wall", "the west wall")
		assert_eq(map.tile_at(Vector2i(map.size.x - 2, y)), "wall", "the east wall")
	for x in range(1, map.size.x - 1):
		assert_eq(map.tile_at(Vector2i(x, map.size.y - 1)), "wall", "the south wall")
	assert_eq(map.tile_at(Vector2i(67, 2)), "water", "the river runs in under the north wall")


func test_the_gate_is_three_wide_on_both_sides() -> void:
	var town := MapData.load_by_id("town")
	var overworld := MapData.load_by_id("overworld")
	for cell: Vector2i in GATE:
		assert_eq(town.tile_at(cell), "door")
		assert_eq(_lands(town.portals[cell]), ["overworld", OUTSIDE], "%s leads out" % cell)
	for cell: Vector2i in REACH_GATE:
		assert_eq(overworld.tile_at(cell), "door")
		assert_eq(_lands(overworld.portals[cell]), ["town", INSIDE], "%s leads in" % cell)
	var gates := Rampart.gates(town.grid)
	assert_eq(gates.size(), 1, "one gate in the town's wall")
	assert_eq(str(gates[0]["cells"]), str(GATE))
	assert_eq(gates[0]["towers"], [Vector2i(38, 2), Vector2i(42, 2)], "between two towers")
	for map: MapData in [town, overworld]:
		var through: Array = Ways.on(map).filter(func(way: Dictionary) -> bool: return way["to"].get("mapId", "") in ["town", "overworld"])
		assert_eq(through.size(), 1, "%s: one way through the gate" % map.id)
		assert_eq(through[0]["kind"], "gate", "%s: a gate in the rampart" % map.id)
		assert_eq(through[0]["cells"].size(), 3, "%s: three wide" % map.id)
	assert_eq(Ways.on(town).filter(func(way: Dictionary) -> bool: return way["kind"] == "gate")[0]["out"], Vector2i.UP, "out of town up the road")


## Where a portal sets the hero down: [map, cell].
func _lands(target: Dictionary) -> Array:
	return [String(target.get("mapId", "")), Vector2i(int(target["x"]), int(target["y"]))]


func test_the_ways_through_land_on_the_open_road_facing_away() -> void:
	for age: int in AGES:
		var town := _planned(_town(age))
		assert_eq(town.tile_at(INSIDE), "path", "age %d: on the gate road" % age)
		assert_true(Ways.open_ground(town, INSIDE), "age %d: open ground just inside the gate" % age)
		assert_eq(Ways.arrival_facing(town, INSIDE, "overworld", Vector2.UP), Vector2.DOWN, "age %d: facing into town, away from the gate" % age)
	var overworld := _planned(MapData.load_by_id("overworld"))
	assert_eq(overworld.tile_at(OUTSIDE), "path", "on the Reach's road")
	assert_true(Ways.open_ground(overworld, OUTSIDE), "open ground just outside the gate")
	assert_eq(Ways.arrival_facing(overworld, OUTSIDE, "town", Vector2.DOWN), Vector2.UP, "facing up the road, away from the gate")


func test_the_road_runs_on_through_the_gate() -> void:
	var town := MapData.load_by_id("town")
	for x in range(39, 42):
		for y in [0, 1, 3, 4]:
			assert_eq(town.tile_at(Vector2i(x, y)), "path", "the road at (%d, %d)" % [x, y])
		assert_eq(PunyTerrain.ground_at(town.grid, Vector2i(x, 2)), "dirt", "the gate stands on the road")
	var overworld := MapData.load_by_id("overworld")
	for x in range(47, 50):
		for y in range(34, 42):
			assert_eq(overworld.tile_at(Vector2i(x, y)), "path", "the Reach's road straight to the gate at (%d, %d)" % [x, y])
		assert_eq(PunyTerrain.ground_at(overworld.grid, Vector2i(x, 42)), "dirt")
	assert_eq(PunyTerrain.ground_at(town.grid, Vector2i(30, 10)), "grass", "a house's door is no gate")


func test_a_torch_either_side_lit_at_night() -> void:
	for spot: Array in [["town", [Vector2i(38, 4), Vector2i(42, 4)]], ["overworld", [Vector2i(45, 39), Vector2i(51, 39)]]]:
		var map := MapData.load_by_id(spot[0])
		var lamps: Array = MapProps.plan(map.grid)["props"].filter(func(prop: Dictionary) -> bool: return prop["kind"] == "lamp").map(func(prop: Dictionary) -> Vector2i: return prop["cell"])
		for cell: Vector2i in spot[1]:
			assert_eq(map.tile_at(cell), "lamp", "%s: a torch at %s" % spot)
			assert_has(lamps, cell, "%s: one of the lamps that light at night" % spot[0])


func test_no_lamp_stands_behind_the_gatehouse() -> void:
	# The avenue's first pair stood where the gatehouse's towers now are.
	for age: int in AGES:
		var town := _town(age)
		for cell: Vector2i in town.grid:
			if town.grid[cell] == "lamp":
				assert_false(Rect2i(37, 0, 7, 4).has_point(cell), "age %d: the lamp at %s is seen" % [age, cell])


func test_ulla_keeps_the_gate_beside_it_not_in_it() -> void:
	# Once she's come home (PIX-255), at every age: on open ground just
	# inside the gate, off its towers, its torches and the road through it.
	var home: Dictionary = Npcs.by_id("greyhold_ulla", ["greyhold_ulla"])
	var cell := Vector2i(int(home["x"]), int(home["y"]))
	assert_eq(home["mapId"], "town")
	for age: int in AGES:
		var town := _planned(_town(age))
		var plan := Rampart.plan(town.grid, "town")
		assert_true(town.is_walkable(cell), "age %d: Ulla at %s on open ground" % [age, cell])
		assert_false(town.portals.has(cell), "age %d: not in the gate" % age)
		assert_false(plan["pieces"].has(cell), "age %d: not in the wall or a tower" % age)
		assert_ne(town.tile_at(cell), "path", "age %d: off the road through it" % age)
		assert_lte(Vector2(cell).distance_to(Vector2(GATE[1])), 3.5, "age %d: beside the gate" % age)
		assert_true(Ways._walked_from(town, town.spawn).has(cell), "age %d: a walk reaches her" % age)


func test_through_the_gate_never_over_the_wall() -> void:
	# PIX-425 (Tom: « on a l'impression de marcher sur le mur du rempart »):
	# from the Reach the door opens once the hero stands in the gate, not
	# with their feet on the wall's back between the towers' tops; from the
	# village at once, their feet at the arch's foot.
	var overworld := MapData.load_by_id("overworld")
	var town := MapData.load_by_id("town")
	for cell: Vector2i in REACH_GATE:
		var top := Vector2(cell * 16)
		assert_false(Rampart.entered(overworld.grid, cell, top + Vector2(8, 1)), "from the Reach, not on the wall at %s" % cell)
		assert_false(Rampart.entered(overworld.grid, cell, top + Vector2(8, 7.9)), "nor half in at %s" % cell)
		assert_true(Rampart.entered(overworld.grid, cell, MapView.center(cell)), "but standing in it at %s" % cell)
	for cell: Vector2i in GATE:
		assert_true(Rampart.entered(town.grid, cell, Vector2(cell * 16) + Vector2(8, 15.9)), "from the village at once at %s" % cell)
	assert_true(Rampart.entered(town.grid, Vector2i(30, 10), Vector2(30 * 16 + 8, 160.5)), "a house's door at once")
	# The gatehouse stands among the actors on its cells' foot, so a hero
	# whose feet are in the gate is drawn under its arch.
	var root := Node2D.new()
	add_child_autofree(root)
	var actors := Node2D.new()
	root.add_child(actors)
	var map := _town()
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	view.build(root)
	var foot := HouseArt.foot_of(Rect2i(GATE[0], Vector2i(3, 1)))
	var stands: Array = view.actors.get_children().filter(func(node: Node) -> bool: return node is Node2D and node.get_child_count() > 0 and (node as Node2D).position == foot)
	assert_eq(stands.size(), 1, "the gatehouse, sorted on its foot")
	assert_eq((stands[0].get_child(0) as Sprite2D).material, MapLayer.see_through_material(), "whoever is behind it keeps their line of light, as behind a house")


func test_the_towers_tops_block_where_they_stand() -> void:
	var town := _planned(_town())
	for cell: Vector2i in [Vector2i(38, 1), Vector2i(42, 1)]:
		assert_true(town.covered.has(cell), "the town's towers above the wall at %s" % cell)
	var overworld := _planned(MapData.load_by_id("overworld"))
	for cell: Vector2i in [Vector2i(46, 41), Vector2i(50, 41)]:
		assert_true(overworld.covered.has(cell), "the Reach's towers above the wall at %s" % cell)
	for x in range(47, 50):
		assert_true(overworld.is_walkable(Vector2i(x, 41)), "the road to the gate stays open")


func test_the_gate_after_the_fire_and_mended() -> void:
	for age: int in AGES:
		var map := _town(age)
		var ashen := Rampart.ashen(Town.projects_through(age))
		assert_eq(ashen, age == 0, "age %d" % age)
		var piece: String = Rampart.plan(map.grid, "town", ashen)["gates"][0]["piece"]
		assert_eq(piece, Rampart.BURNT if age == 0 else Rampart.GATE["rampart"], "age %d: as the fire left it, or mended" % age)
		assert_true(WorldArt.has(Rampart.FAMILY, piece), "age %d: drawn" % age)
		for cell: Vector2i in GATE:
			assert_true(map.portals.has(cell), "age %d: the gate opens" % age)


func test_the_wall_is_one_piece_a_cell() -> void:
	var plan := Rampart.plan(MapData.load_by_id("town").grid, "town")
	var pieces: Dictionary = plan["pieces"]
	for corner: Array in [[Vector2i(1, 2), "rampart_6"], [Vector2i(82, 2), "rampart_14"], [Vector2i(154, 2), "rampart_12"], [Vector2i(1, 51), "rampart_3"], [Vector2i(82, 51), "rampart_11"], [Vector2i(154, 51), "rampart_9"]]:
		assert_eq(pieces[corner[0]], corner[1], "the stone turns the corner at %s" % corner[0])
		assert_true(plan["towers"].has(corner[0]), "a tower on it")
	assert_eq(plan["towers"].size(), 6, "and nowhere else")
	assert_string_starts_with(pieces[Vector2i(20, 2)], "rampart_10", "a run across, its face to the south")
	assert_string_starts_with(pieces[Vector2i(1, 20)], "rampart_5", "a run down")
	assert_eq(pieces[Vector2i(66, 2)], "rampart_8", "ending at the river")
	assert_eq(pieces[Vector2i(71, 2)], "rampart_2", "and on past it")


## The painted faces don't repeat: no plain one beside its like, one with
## something to say in eight at most, and what is there once is there once.
func test_no_two_stretches_of_wall_are_alike() -> void:
	var cats := 0
	for map_id: String in ["town", "greyhold"]:
		var plan := Rampart.plan(MapData.load_by_id(map_id).grid, map_id)
		var pieces: Dictionary = plan["pieces"]
		var across := 0
		var telling := 0
		for cell: Vector2i in pieces:
			var piece: String = pieces[cell]
			assert_true(WorldArt.has(Rampart.FAMILY, piece), "%s is drawn" % piece)
			cats += int(piece.ends_with("_cat"))
			if piece.contains("_5"):
				assert_ne(piece, pieces.get(cell + Vector2i.DOWN, ""), "%s: %s twice one behind the other at %s" % [map_id, piece, cell])
			if not piece.contains("_10"):
				continue
			across += 1
			telling += int(piece.trim_prefix(Rampart.STONE[map_id] + "_10") in Rampart.TOLD[Rampart.STONE[map_id]])
			assert_ne(piece, pieces.get(cell + Vector2i.RIGHT, ""), "%s: %s twice side by side at %s" % [map_id, piece, cell])
		assert_between(telling * Rampart.TELLING, 1, across + Rampart.TELLING * 4, "%s: a telling face in eight" % map_id)
	assert_eq(cats, 1, "one cat, on the town's old east wall")


## The one flight up to the walk stands where nobody walked before, and comes
## up where the parapet is open.
func test_the_steps_up_to_the_wall_take_no_ground() -> void:
	var town := _town()
	var plan := Rampart.plan(town.grid, "town")
	assert_eq(plan["steps"].size(), 1, "one way up")
	for foot: Vector2i in plan["steps"]:
		var cells := HouseArt.cells_from(plan["steps"][foot], foot)
		for cell: Vector2i in cells:
			assert_false(WorldTiles.is_walkable(town.grid[cell]), "%s was shut before" % cell)
			assert_has(plan["covers"], cell, "and stays shut")
		assert_eq(plan["pieces"][cells[-1] + Vector2i.LEFT], "rampart_5_landing", "the walk is open beside its top step")


func test_a_save_from_before_wakes_inside_the_walls() -> void:
	var town := _town()
	assert_eq(Ways.standing(town, Vector2i(40, 1)), INSIDE, "in the old slot through the double wall: on the gate road")
	assert_eq(Ways.standing(town, Vector2i(40, 0)), INSIDE, "in the old gate")
	assert_eq(Ways.standing(town, Vector2i(40, 2)), INSIDE, "in the gate: just inside it")
	assert_eq(Ways.standing(town, Vector2i(20, 2)), Vector2i(20, 3), "where the wall stands now: beside it")
	assert_eq(Ways.standing(town, Vector2i(40, 30)), Vector2i(40, 30), "on the square, where it stood")
	for outside: Vector2i in [Vector2i(25, 0), Vector2i(0, 20), Vector2i(155, 20)]:
		var woke := Ways.standing(town, outside)
		assert_true(Rect2i(2, 3, 152, 40).has_point(woke), "out in the fields at %s: inside the walls (%s)" % [outside, woke])
		assert_true(Ways.open_ground(town, woke), "on open ground (%s)" % woke)
	var overworld := MapData.load_by_id("overworld")
	assert_eq(Ways.standing(overworld, Vector2i(47, 42)), Vector2i(47, 41), "in the Reach's gate: on the road before it")
	assert_eq(Ways.standing(overworld, OUTSIDE), OUTSIDE, "on the road, where it stood")


## Under each gate's arch lies its passage, drawn to its last pixel: the bare
## road, or a raw cell of the ground, stood in it like a board.
func test_no_ground_shows_through_an_arch() -> void:
	var sheet := (load(WorldArt.SHEET % Rampart.FAMILY) as Texture2D).get_image()
	for gate: String in Rampart.GATE.values() + [Rampart.BURNT]:
		var way: String = Rampart.WAYS[gate]
		var front := Rect2i(WorldArt.texture(Rampart.FAMILY, gate).region)
		var behind := Rect2i(WorldArt.texture(Rampart.FAMILY, way).region)
		# A cell further off than the gate, for whoever walks through to stand before it.
		var off := Vector2i(WorldArt.foot(Rampart.FAMILY, way) - WorldArt.foot(Rampart.FAMILY, gate)) + Vector2i.DOWN * MapView.TILE
		var opening: Array = WorldArt.about(Rampart.FAMILY, gate)["opening"]
		var bare := 0
		for y in range(int(opening[1]), int(opening[3])):
			for x in range(int(opening[0]), int(opening[2]) + 1):
				var under := behind.position + Vector2i(x, y) + off
				if sheet.get_pixelv(front.position + Vector2i(x, y)).a8 == 0 and not (behind.has_point(under) and sheet.get_pixelv(under).a8 == 255):
					bare += 1
		assert_eq(bare, 0, "%s: its passage fills its arch" % gate)


## A wall up the screen read as a ladder, one picture of it laid over and over;
## and its merlons climbed the front of the tower it comes from.
func test_a_run_up_the_screen_is_never_one_picture_twice() -> void:
	for id: String in ["town", "greyhold"]:
		var grid := MapData.load_by_id(id).grid
		var plan := Rampart.plan(grid, id)
		var pieces: Dictionary = plan["pieces"]
		var runs := pieces.keys().filter(func(cell: Vector2i) -> bool: return Rampart.mask(grid, cell) == Rampart.DOWN)
		assert_gt(runs.size(), 20, "%s: it has such runs" % id)
		for cell: Vector2i in runs:
			assert_true(WorldArt.has(Rampart.FAMILY, pieces[cell]), "%s is drawn" % pieces[cell])
			assert_ne(pieces[cell], pieces.get(cell + Vector2i.DOWN, ""), "%s: %s and the next are two pictures" % [id, cell])
			if plan["towers"].has(cell + Vector2i.UP):
				assert_string_ends_with(pieces[cell], Rampart.HEAD, "%s: at %s, against its tower" % [id, cell])


## The fort's ways out to its sides, two cells through a wall that runs up the
## screen, lay whole behind the wall that begins again past them.
func test_a_way_through_a_run_up_the_screen_is_seen() -> void:
	var grid := MapData.load_by_id("greyhold").grid
	var pieces: Dictionary = Rampart.plan(grid, "greyhold")["pieces"]
	for way: Vector2i in [Vector2i(24, 15), Vector2i(50, 20)]:
		var open := (way.y + 2) * MapView.TILE
		for down in range(2, 6):
			var cell := way + Vector2i.DOWN * down
			assert_eq(grid[cell], "wall", "%s: the wall goes on" % cell)
			if pieces.has(cell):
				open = mini(open, (cell.y + 1) * MapView.TILE - WorldArt.size(Rampart.FAMILY, pieces[cell]).y)
		assert_gt(open - way.y * MapView.TILE, MapView.TILE, "%s: more than a cell of it in sight" % way)
