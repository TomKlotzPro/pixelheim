extends GutTest
## PunyInterior furnishes the town's rooms in Shade's Medieval Age style
## (PIX-133). Pure tile ids: every room
## keeps its door, its walls drawn or dark, floor under everything, and
## furniture never shuts the way from the entrance to the door.

const ROOMS := [
	"town_inn", "town_shop", "town_smith", "town_alchemist", "town_hall",
	"town_house", "town_house@2", "town_house@3", "observatory", "keep", "morvax_forge",
]


func _room(name: String) -> MapData:
	var data := MapData.load_from("res://assets/maps/%s.json" % name)
	return data


## A room's own wall tiles (PIX-402: plaster, the keep's stone, Morvax's
## rock), without the window.
func _plain_walls(map_id: String) -> Array:
	return PunyInterior.WALLS.values().map(func(tile: int) -> int: return tile + int(PunyInterior.WALL_SETS.get(map_id, 0)))


## Shade's wall tiles and the room's window: what a wall cell may be drawn as.
func _wall_tiles(map_id: String) -> Array:
	return _plain_walls(map_id) + [PunyInterior.SET_WINDOWS.get(map_id, PunyInterior.WINDOW)]


func test_every_room_keeps_its_door_floor_and_walls() -> void:
	for name: String in ROOMS:
		var data := _room(name)
		var plan := PunyInterior.plan(data.id, data.grid)
		for cell: Vector2i in data.grid:
			var tile: String = data.grid[cell]
			if tile.begins_with("door"):
				assert_eq(plan["pieces"].get(cell), PunyInterior.DOOR, "%s door at %s" % [name, cell])
			elif tile == "wall":
				# A wall is drawn as a wall (whatever stands against it), or
				# dark beyond the room, or it is the ground furniture stands
				# on where it reaches into the wall line (PIX-237): never the
				# backdrop through a piece's open pixels.
				var drawn: bool = plan["walls"].get(cell, -1) in _wall_tiles(data.id)
				var under: bool = plan["floor"].has(cell) and plan["pieces"].has(cell)
				assert_true(drawn or under or plan["void"].has(cell), "%s wall at %s drawn or dark" % [name, cell])
			else:
				assert_true(plan["floor"].has(cell), "%s floor under %s" % [name, cell])


## The black squares around the smithy's forges (PIX-237): furniture
## reaching into the wall line stands on something. A part above its cell
## leans on a plain wall (a window would show through the forge's top), a
## part on the ground has floor under it, and no piece is drawn over
## another's (the Cottage's hearth hid its bed's foot).
func test_furniture_in_the_wall_line_stands_on_wall_or_floor() -> void:
	for name: String in ROOMS:
		var data := _room(name)
		var plan := PunyInterior.plan(data.id, data.grid)
		var walls: Dictionary = plan["walls"]
		var drawn := {}
		for cell: Vector2i in data.grid:
			var tile: String = data.grid[cell]
			if PunyInterior.RUNS.has(tile) or not PunyInterior.FURNITURE.has(tile):
				continue
			# The bare house's bed is its straw pallet (PIX-628).
			var bare: bool = data.id == PunyInterior.HOME and PunyInterior.HOME_LOOKS.has(tile)
			for part: Array in PunyInterior.HOME_LOOKS[tile][0] if bare else PunyInterior.FURNITURE[tile]:
				var at: Vector2i = cell + part[0]
				assert_false(drawn.has(at), "%s: the %s at %s is drawn over the %s" % [name, tile, cell, drawn.get(at, "")])
				drawn[at] = "%s at %s" % [tile, cell]
				assert_eq(plan["pieces"].get(at), part[1], "%s: the %s at %s drawn whole (%s)" % [name, tile, cell, at])
				if data.grid.get(at, "") != "wall":
					continue
				if part[0].y < 0:
					assert_true(walls.get(at, -1) in _plain_walls(data.id), "%s: a plain wall behind the %s's top at %s" % [name, tile, at])
				else:
					assert_true(plan["floor"].has(at) and not walls.has(at), "%s: floor under the %s at %s" % [name, tile, at])


## Every bed is a bed (PIX-237): its foot drawn, open, the bed's when E
## meets it (a rest; nothing placed there) and reachable from the door.
func test_every_bed_can_be_slept_in() -> void:
	for name: String in ROOMS:
		var data := _room(name)
		var plan := PunyInterior.plan(data.id, data.grid)
		var blocked := {}
		for cell: Vector2i in plan["blocked"]:
			blocked[cell] = true
		var seen := {data.spawn: true}
		var queue: Array[Vector2i] = [data.spawn]
		while not queue.is_empty():
			var cell: Vector2i = queue.pop_front()
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var next := cell + step
				if not seen.has(next) and not blocked.has(next) and data.grid.get(next, "wall") == "floor":
					seen[next] = true
					queue.append(next)
		for cell: Vector2i in data.grid:
			if data.grid[cell] != "bed":
				continue
			var foot := cell + Vector2i.DOWN
			# Shade's foot, or the bare house's straw pallet's (PIX-628).
			assert_true(plan["pieces"].get(foot) in [1482, 812], "%s: the bed at %s has its foot" % [name, cell])
			assert_eq(plan["over"].get(foot), "bed", "%s: E at the foot of %s rests" % [name, cell])
			assert_true(seen.has(foot), "%s: the bed at %s can be reached" % [name, cell])


func test_furniture_never_shuts_the_way_out() -> void:
	for name: String in ROOMS:
		var data := _room(name)
		var plan := PunyInterior.plan(data.id, data.grid)
		var blocked := {}
		for cell: Vector2i in plan["blocked"]:
			blocked[cell] = true
		assert_false(blocked.has(data.spawn), "%s entrance stays open" % name)
		# Walk from the entrance over open floor: the door must be reachable.
		var seen := {data.spawn: true}
		var queue: Array[Vector2i] = [data.spawn]
		var door_reached := false
		while not queue.is_empty():
			var cell: Vector2i = queue.pop_front()
			if String(data.grid.get(cell, "")).begins_with("door"):
				door_reached = true
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var next := cell + step
				var tile: String = data.grid.get(next, "wall")
				if seen.has(next) or blocked.has(next) or not (tile == "floor" or tile.begins_with("door")):
					continue
				seen[next] = true
				queue.append(next)
		assert_true(door_reached, "%s door reachable from the entrance" % name)


## Every room shaped by its keeper (PIX-402): straight walls, no stub or
## notch standing into the room (what's inside the walls fills the box round
## it), no counter or shelf standing alone, and each room's features.
func test_rooms_have_straight_walls_and_no_lone_counter() -> void:
	for name: String in ROOMS:
		var data := _room(name)
		var box := Rect2i()
		var inside: Array[Vector2i] = []
		for cell: Vector2i in data.grid:
			var tile: String = data.grid[cell]
			if tile == "wall" or tile.begins_with("door"):
				continue
			inside.append(cell)
			box = Rect2i(cell, Vector2i.ONE) if box.size == Vector2i.ZERO else box.expand(cell).expand(cell + Vector2i.ONE)
			if PunyInterior.RUNS.has(tile):
				var joined: bool = data.grid.get(cell + Vector2i.LEFT, "") == tile or data.grid.get(cell + Vector2i.RIGHT, "") == tile
				assert_true(joined, "%s: the %s at %s stands alone" % [name, tile, cell])
		assert_eq(inside.size(), box.get_area(), "%s: a wall stub or notch inside its walls" % name)
		# Taller and its bottom wall draws under the HUD's dock at play zoom,
		# its door with it (PIX-402 review: the hall at 28x14).
		assert_lte(data.size.y, 12, "%s: its door clear of the dock" % name)
	var inn := _room("town_inn")
	assert_true("hearth" in inn.grid.values(), "the inn's hearth")
	assert_gte(inn.grid.values().count("counter"), 6, "the inn's bar")
	# Sela keeps (8, 2): her bar either side of (8, 3), as Odo's counter is.
	assert_eq([inn.grid[Vector2i(7, 3)], inn.grid[Vector2i(9, 3)]], ["counter", "counter"], "the bar in front of Sela")
	assert_true("coals" in _room("town_smith").grid.values(), "the smithy's forge")
	assert_eq(Economy.station_job("town_smith", "coals"), "smithing", "E at the coal bed crafts, as at the forges")
	var area := func(name: String) -> int: return _room(name).size.x * _room(name).size.y
	assert_gt(area.call("town_hall"), area.call("town_inn"), "the hall is the grandest")
	assert_gt(area.call("town_inn"), area.call("town_shop"), "the inn wider than a shop")
	assert_lt(area.call("town_house"), area.call("town_shop"), "the house is small")
	var keep: Dictionary = PunyInterior.plan("keep", _room("keep").grid)["walls"]
	assert_eq(keep[Vector2i(1, 1)], PunyInterior.WALLS[6] + PunyInterior.WALL_SETS["keep"], "the keep is stone")
	assert_true(PunyInterior.SET_WINDOWS["keep"] in keep.values(), "the keep's windows sit in its stone")
	assert_false(PunyInterior.WINDOW in keep.values(), "no plaster window's wooden sill in the stone")
	assert_false(PunyInterior.WINDOW in PunyInterior.plan("morvax_forge", _room("morvax_forge").grid)["walls"].values(), "no window in the rock")


## Every fire in a built room burns (PIX-402): a FireArt flame for each
## FIRE_TILES piece (hearths, ovens, the coal bed's middle).
func test_a_built_room_has_a_flame_per_fire() -> void:
	for name: String in ["town_smith", "town_inn", "town_hall"]:
		var view := _view(name)
		var built: Dictionary = view.buildings["walls"].merged(view.buildings["pieces"], true)
		var fires: int = built.values().filter(func(tile: Variant) -> bool: return PunyInterior.FIRE_TILES.has(tile)).size()
		var flames := view.props.get_children().filter(func(node: Node) -> bool:
			return node is AnimatedSprite2D and node.sprite_frames == FireArt.frames("lick", 0))
		assert_gt(fires, 0, "%s has a fire" % name)
		assert_eq(flames.size(), fires, "%s: a flame per fire" % name)


## `map_id` drawn as a door draws it, in the tree.
func _view(map_id: String) -> MapView:
	var map := MapData.load_tiered(map_id, [], 1)
	var root := Node2D.new()
	add_child_autofree(root)
	var actors := Node2D.new()
	root.add_child(actors)
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	view.build(root)
	return view


func test_walls_follow_their_neighbours() -> void:
	# A bare 5x4 room: corners, straight runs, the door's wall ends.
	var rows := ["#####", "#___#", "#___#", "##D##"]
	var grid := {}
	for y in rows.size():
		for x in rows[y].length():
			grid[Vector2i(x, y)] = {"#": "wall", "_": "floor", "D": "door"}[rows[y][x]]
	var plan := PunyInterior.plan("town_shop", grid)
	var walls: Dictionary = plan["walls"]
	assert_eq(walls[Vector2i(0, 0)], PunyInterior.WALLS[6], "top-left corner")
	assert_eq(walls[Vector2i(4, 0)], PunyInterior.WALLS[12], "top-right corner")
	assert_eq(walls[Vector2i(0, 1)], PunyInterior.WALLS[5], "a side wall")
	assert_eq(walls[Vector2i(1, 3)], PunyInterior.WALLS[8], "the wall ends left of the door")
	assert_eq(walls[Vector2i(3, 3)], PunyInterior.WALLS[2], "and starts again right of it")
	assert_eq(plan["pieces"][Vector2i(2, 3)], PunyInterior.DOOR)


func test_the_inn_wakes_its_guests_in_an_open_bed() -> void:
	var data := _room("town_inn")
	var plan := PunyInterior.plan(data.id, data.grid)
	var rest: Dictionary = Catalog._data()["innRest"]
	var bed_foot := Vector2i(int(rest["x"]), int(rest["y"]))
	assert_false(plan["blocked"].has(bed_foot), "where defeat wakes the hero stays walkable")
	assert_eq(plan["pieces"].get(bed_foot), 1482, "and it is the bed's foot")


## PIX-628: the house's bed has a look for the bare house and each of its
## steps, the last under the canopy drawn in code; the inn's beds keep
## Shade's own, whatever the house has.
func test_the_house_bed_looks_as_good_as_its_step() -> void:
	var steps: Array = Town.improvements().filter(func(entry: Dictionary) -> bool: return entry["id"] == "bed")[0]["steps"]
	assert_eq(PunyInterior.HOME_LOOKS["bed"].size(), steps.size() + 1, "the straw, then each step")
	var house := MapData.load_tiered("town_house", [], 3)
	var bed: Vector2i = house.grid.keys().filter(func(cell: Vector2i) -> bool: return house.grid[cell] == "bed")[0]
	assert_eq(PunyInterior.plan(house.id, house.grid)["pieces"][bed], 592, "a straw pallet in the bare house")
	var best := PunyInterior.plan(house.id, house.grid, {"bed": steps.size()})
	assert_eq(best["pieces"][bed], 1257, "Shade's red bed")
	assert_eq(best["art"], {bed + Vector2i.UP: "canopy"}, "under its canopy")
	assert_true(RoomArt.has("canopy"))
	var inn := MapData.load_by_id("town_inn")
	var inn_plan := PunyInterior.plan(inn.id, inn.grid, {"bed": steps.size()})
	assert_true(inn_plan["art"].is_empty() and inn_plan["pieces"].values().has(1262), "the inn's beds are Shade's own")
