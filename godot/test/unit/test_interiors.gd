extends GutTest
## The rooms one can enter (PIX-133, PIX-163), drawn by our own hand
## (RoomArt): each a shell as large as its map and the pieces of its layout
## (interiors.json) on it. Every fixture the hero uses is drawn as what it is,
## nothing stands on another thing, and the way in, the keepers, whoever comes
## in of an evening and every fixture stay within reach.

const OURS := {
	"town_inn": ["town_inn", 1], "town_shop": ["town_shop", 1], "town_smith": ["town_smith", 1],
	"town_alchemist": ["town_alchemist", 1], "town_hall": ["town_hall", 1],
	"town_shop@2": ["town_shop", 1], "town_smith@2": ["town_smith", 1], "town_alchemist@2": ["town_alchemist", 1],
	"town_house": ["town_house", 1], "town_house@2": ["town_house", 2], "town_house@3": ["town_house", 3],
	"town_house@4": ["town_house", 4],
	"observatory": ["observatory", 1], "keep": ["keep", 1], "morvax_forge": ["morvax_forge", 1],
	"pet_room": ["pet_room", 1], "castle_chamber": ["castle_chamber", 4], "castle_kitchen": ["castle_kitchen", 4], "castle_garden": ["castle_garden", 4],
	"castle_library": ["castle_library", 4], "castle_armoury": ["castle_armoury", 4], "castle_war": ["castle_war", 4],
}
## The house at each of its sizes: the castle is its hall and the rooms off it.
const HOUSES := {
	1: ["town_house"], 2: ["town_house@2"], 3: ["town_house@3"],
	4: ["town_house@4", "castle_chamber", "castle_kitchen", "castle_garden", "castle_library", "castle_armoury", "castle_war"],
}
## What a fixture of the grid may be drawn as, by how its pieces' names begin.
const LOOKS := {
	"bed": ["bed_"], "hearth": ["hearth"], "forge": ["forge_hearth"], "coals": ["coal_bed"], "anvil": ["anvil"],
	"cauldron": ["cauldron"], "shelf": ["shelf_", "counter_bench"], "trophy_shelf": ["shelf_own", "shelf_trophies", "shelf_narrow"],
	"counter": ["counter_"], "garden": ["herb_"], "barrel": ["barrel"], "stairwell": ["stairwell"],
}
## Those E answers to in a room that isn't the hero's: a trade, a bed, a stair.
const USED := ["bed", "hearth", "forge", "coals", "anvil", "cauldron", "stairwell"]
## A seat may stand tucked under a table.
const SEATS := ["stool", "chair_left", "chair_right", "chair_front", "chair_back"]
## How much of the smaller of two pictures one may cover: the outline two
## neighbours share.
const TOUCH := 0.03
## What may stand before what all the same, by how their names begin, and why;
## the one behind keeps two thirds of itself in sight.
const TUCKED := [
	["table_", "chair_", "a chair drawn up to its table"],
	["desk", "chair_front", "the writer's, behind the desk"],
	["table_long", "stool", "a stool on the table's far side"],
	["stool", "table_long", "one on its near side, before its legs"],
	["chair_back", "table_reading", "the readers' near side"],
	["chair_back", "desk_letters", "the writer's, drawn up to it"],
	["window_seat", "window_bay", "the seat built into the bay"],
	["shelf_wall", "shelf_wall", "one long bookcase, its uprights shared"],
	["bed_", "hanging_", "the cloth hangs behind its head"],
	["", "glass_wall", "a garden stands before its glass"],
	["throne", "cloth_royal", "under its own canopy"],
]
const STEPS := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
## Every room, the folk's homes with ours (Homes; who lives in them and their
## doors are test_homes').
var ROOMS := {}


func before_all() -> void:
	ROOMS = OURS.duplicate()
	for id: String in Homes.all():
		ROOMS[id] = [id, 1]


func _map(key: String) -> MapData:
	var grown := [ROOMS[key][0]] if key.ends_with("@2") else []  # a shop with its wing; the house goes by its tier
	return MapData.load_tiered(ROOMS[key][0], grown, int(ROOMS[key][1]))


## The fixtures E answers to in a room.
func _used(key: String) -> Array:
	return Household.FIXTURES if RoomArt.at_home(ROOMS[key][0]) else USED


## Every way a room may be furnished: as it is, and the hero's house with
## each step of each improvement its tier takes, then with all of them.
func _furnished(key: String) -> Array:
	var out := [{}]
	var tier := int(ROOMS[key][1])
	if not RoomArt.at_home(ROOMS[key][0]):
		return out
	for entry: Dictionary in Town.improvements():
		for step in range(1, entry["steps"].size() + 1):
			if int(Town.improvement_step(entry["id"], step)["tier"]) <= tier:
				out.append({entry["id"]: step})
	out.append(Town.improvements_for(tier))
	return out


## The cells the hero can walk to from the door.
func _reach(map: MapData) -> Dictionary:
	var start := map.spawn
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		for side: Vector2i in STEPS:
			if not seen.has(at + side) and map.is_walkable(at + side):
				seen[at + side] = true
				queue.append(at + side)
	return seen


func _beside(reach: Dictionary, cell: Vector2i) -> bool:
	return STEPS.any(func(side: Vector2i) -> bool: return reach.has(cell + side))


## The cells folk are given in a room: a keeper's, a settler's home, where one
## comes of an evening, and where whoever lives there stands.
func _folk(map_id: String) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for row: Dictionary in Homes.of(map_id).get("folk", []):
		if not row.has("bed"):
			out.append(Homes.at([row["x"], row["y"]]))
	for who: Dictionary in Npcs.townsfolk() + Npcs.recruits():
		for at: Dictionary in [who, who.get("evening", {}), who.get("home", {})]:
			if at.get("mapId", "") == map_id:
				out.append(Vector2i(int(at["x"]), int(at["y"])))
	return out


## Straight walls, no stub nor notch standing into the room, its door clear of
## the HUD's dock (PIX-402), and a shell drawn for exactly that.
func test_every_shell_is_as_large_as_its_room() -> void:
	for key: String in ROOMS:
		var map := _map(key)
		var shell: String = RoomArt.layouts()[key]["shell"]
		var sheet := RoomArt.shells(RoomArt.layouts()[key])
		assert_true(WorldArt.has(sheet, shell), "%s's shell %s" % [key, shell])
		assert_eq(WorldArt.size(sheet, shell), (map.size + Vector2i.DOWN) * RoomArt.TILE, "%s: its cells and a row over them" % key)
		var inside := map.grid.keys().filter(func(cell: Vector2i) -> bool: return map.grid[cell] != "wall" and not map.grid[cell].begins_with("door"))
		var cut := int(Homes.of(key).get("corners", 0))  # a round house's four, each a staircase of cells
		assert_eq(inside.size(), (map.size.x - 4) * (map.size.y - 4) - 2 * cut * (cut + 1), "%s: a stub or a notch inside its walls" % key)
		# Whole between the HUD's lines; the castle's hall is taller, and there
		# the view goes down with the hero (test_camera_rig: its doorstep, over
		# the dock).
		assert_lte(map.size.y, 22 if key == Bearing.CASTLE else 14, "%s: its door clear of the dock" % key)
	for id: String in RoomArt.ROOMS + RoomArt.WINGS:
		assert_true(RoomArt.layouts().has(id), "%s is laid out" % id)


## Each piece stands on the floor, hangs on the back wall or lies inside the
## room; none stands on another (but for a seat tucked under a table), on the
## cells about a keeper that the room itself leaves open, in the way in or
## about a stair (RoomArt.reserved).
func test_every_piece_has_its_own_place() -> void:
	for key: String in ROOMS:
		var bare := _map(key)
		var kept := RoomArt.reserved(bare)
		var floor := Rect2i(Vector2i(2, 2), bare.size - Vector2i(4, 4))
		for steps: Dictionary in _furnished(key):
			var said := "%s %s" % [key, steps]
			var stood := {}
			for piece: Dictionary in RoomArt.plan(key, _map(key).grid, steps)["pieces"]:
				var cells: Rect2i = piece["cells"]
				if piece["way"] == "hung":
					assert_between(piece["foot"].x, 40.0, float(bare.size.x * RoomArt.TILE - 40), "%s: the %s on the back wall" % [said, piece["name"]])
					continue
				assert_true(floor.encloses(cells), "%s: the %s at %s inside the walls" % [said, piece["name"], cells])
				for y in range(cells.position.y, cells.end.y) if piece["way"] == "stands" else []:
					for x in range(cells.position.x, cells.end.x):
						var cell := Vector2i(x, y)
						assert_false(kept.has(cell) and bare.grid[cell] == "floor", "%s: the %s in the way at %s" % [said, piece["name"], cell])
						if piece["name"] in SEATS:
							continue
						assert_false(stood.has(cell), "%s: the %s at %s on the %s" % [said, piece["name"], cell, stood.get(cell, "")])
						stood[cell] = piece["name"]


## Nothing stands on anything (Tom, before a basket drawn over a cooking pot):
## no picture covers more than an outline of another, whatever the house has
## bought, but for a seat at its table (TUCKED).
func test_no_picture_covers_another() -> void:
	var masks := {}
	for key: String in ROOMS:
		var bare := _map(key).grid
		for steps: Dictionary in _together(key):
			var pieces := (RoomArt.plan(key, bare, steps)["pieces"] as Array).filter(func(piece: Dictionary) -> bool: return piece["way"] != "flat")
			pieces.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _nearness(a) < _nearness(b))
			for i in pieces.size():
				for j in i:
					var shared := Rect2i(_drawn(pieces[i]).intersection(_drawn(pieces[j])))
					if not shared.has_area():
						continue
					var front := _mask(masks, pieces[i])
					var behind := _mask(masks, pieces[j])
					var hidden := 0
					for y in range(shared.position.y, shared.end.y):
						for x in range(shared.position.x, shared.end.x):
							var at := Vector2i(x, y)
							if front.get_bitv(at - Vector2i(_drawn(pieces[i]).position)) and behind.get_bitv(at - Vector2i(_drawn(pieces[j]).position)):
								hidden += 1
					var said := "%s %s: the %s at %s over the %s at %s" % [key, steps, pieces[i]["name"], pieces[i]["foot"], pieces[j]["name"], pieces[j]["foot"]]
					if (TUCKED + Homes.of(key).get("tucked", [])).any(func(pair: Array) -> bool: return pieces[i]["name"].begins_with(pair[0]) and pieces[j]["name"].begins_with(pair[1])):
						assert_lt(hidden, behind.get_true_bit_count() / 3, said)
					elif hidden > 0:
						assert_lt(hidden, mini(front.get_true_bit_count(), behind.get_true_bit_count()) * TOUCH, said)


## Whoever walks up against a piece from below is before it, however far it is nudged
## down off its cells: the king stood inside their own throne.
func test_who_walks_up_to_a_piece_is_before_it() -> void:
	for key: String in ROOMS:
		for piece: Dictionary in RoomArt.plan(key, _map(key).grid)["pieces"]:
			if piece["way"] == "stands":
				assert_lte(RoomsLayer.row_of(piece), (piece["cells"] as Rect2i).end.y * RoomArt.TILE + 1.0, "%s: the %s" % [key, piece["name"]])


## The ways that bring every two pieces a room may hold side by side: bare,
## then every two steps of two of the house's improvements.
func _together(key: String) -> Array:
	var alone := _furnished(key).filter(func(steps: Dictionary) -> bool: return steps.size() == 1)
	var out := [{}]
	for one: Dictionary in alone:
		out.append(one)
		out.append_array(alone.filter(func(other: Dictionary) -> bool: return other.keys()[0] > one.keys()[0]).map(func(other: Dictionary) -> Dictionary: return one.merged(other)))
	return out


## What is drawn over what: what hangs under all, then by the row each sorts by.
func _nearness(piece: Dictionary) -> float:
	return -1.0 if piece["way"] == "hung" else RoomsLayer.row_of(piece)


## The pixels `piece` draws, read once.
func _mask(masks: Dictionary, piece: Dictionary) -> BitMap:
	# Two groups of homes may each have a chair of the same name.
	var key := [piece["family"], piece["name"]]
	if not masks.has(key):
		var picture := WorldArt.texture(piece["family"], piece["name"])
		if not masks.has(piece["family"]):
			masks[piece["family"]] = picture.atlas.get_image()
		var mask := BitMap.new()
		mask.create_from_image_alpha((masks[piece["family"]] as Image).get_region(Rect2i(picture.region)))
		masks[key] = mask
	return masks[key]


## Something stands on every fixture's cell, and what the hero uses by facing
## it is drawn as what it is.
func test_every_fixture_looks_like_what_it_is() -> void:
	for key: String in ROOMS:
		for steps: Dictionary in _furnished(key):
			var grid := _map(key).grid
			if RoomArt.at_home(ROOMS[key][0]):
				RoomArt.unbuilt(grid, steps)
			var pieces: Array = RoomArt.plan(key, grid, steps)["pieces"]
			for cell: Vector2i in grid:
				var tile: String = grid[cell]
				if tile in ["wall", "floor"] or tile.begins_with("door"):
					continue
				var on := pieces.filter(func(piece: Dictionary) -> bool: return piece["cells"].has_point(cell) and (piece["way"] == "stands" or tile == "stairwell"))
				assert_false(on.is_empty(), "%s %s: nothing for the %s at %s" % [key, steps, tile, cell])
				if tile in _used(key):
					assert_true(on.any(func(piece: Dictionary) -> bool: return LOOKS[tile].any(func(look: String) -> bool: return piece["name"].begins_with(look))),
					"%s %s: the %s at %s is drawn as %s" % [key, steps, tile, cell, on.map(func(piece: Dictionary) -> String: return piece["name"])])


## Whatever stands there: the spawn, every one of the folk and every fixture
## that could be reached in the empty room still can, and at least half the
## floor stays open.
func test_every_room_is_furnished_and_still_walkable() -> void:
	for key: String in ROOMS:
		for steps: Dictionary in _furnished(key):
			var said := "%s %s" % [key, steps]
			var map := _map(key)
			if RoomArt.at_home(map.id):
				RoomArt.unbuilt(map.grid, steps)
			var before := _reach(map)
			var plan := RoomArt.plan(key, map.grid, steps)
			assert_gt(plan["pieces"].size(), 12, "%s is furnished" % said)
			var fixtures := map.grid.duplicate()
			for cell: Vector2i in plan["blocked"]:
				map.grid[cell] = "wall"
			var reach := _reach(map)
			assert_true(reach.has(map.spawn), "%s: the spawn" % said)
			for at in _folk(map.id):
				assert_true(map.is_walkable(at) and _beside(reach, at), "%s: whoever is at %s can be talked to" % [said, at])
			for cell: Vector2i in fixtures:
				if fixtures[cell] in _used(key) and (_beside(before, cell) or before.has(cell)):
					# From any cell of the piece it is: the chamber's great bed is met from its side.
					var whole: Array = [cell] + plan["over"].keys().filter(func(at: Vector2i) -> bool: return plan["over"][at] == fixtures[cell])
					assert_true(whole.any(func(at: Vector2i) -> bool: return _beside(reach, at) or reach.has(at)), "%s: the %s at %s" % [said, fixtures[cell], cell])
			var shut_in := before.keys().filter(func(cell: Vector2i) -> bool: return map.is_walkable(cell) and not reach.has(cell))
			assert_eq(shut_in, [], "%s: floor nobody can walk to" % said)
			var open := fixtures.values().count("floor")
			assert_gt(reach.size(), open / 2, "%s keeps its floor" % said)


## Every bed is a bed (PIX-237): its foot is the bed's when E meets it, never
## stood on, and reached from the door; the inn wakes its guests beside one.
func test_every_bed_can_be_slept_in() -> void:
	for key: String in ROOMS:
		var map := _map(key)
		var plan := RoomArt.plan(key, map.grid)
		for cell: Vector2i in plan["blocked"]:
			map.grid[cell] = "wall"
		var reach := _reach(map)
		for cell: Vector2i in map.grid:
			if map.grid[cell] != "bed":
				continue
			assert_eq(plan["over"].get(cell + Vector2i.DOWN), "bed", "%s: E at the foot of %s rests" % [key, cell])
			var whole: Array = [cell] + plan["over"].keys().filter(func(at: Vector2i) -> bool: return plan["over"][at] == "bed")
			assert_true(whole.any(func(at: Vector2i) -> bool: return _beside(reach, at)), "%s: the bed at %s can be reached" % [key, cell])
			assert_false(reach.has(cell + Vector2i.DOWN), "%s: nobody stands on the bed at %s" % [key, cell])
	# Defeat wakes the hero in the inn's bed: they get up on the floor beside it.
	var rest: Dictionary = Catalog._data()["innRest"]
	var up := Vector2i(int(rest["x"]), int(rest["y"]))
	var inn := RoomArt.plan("town_inn", _map("town_inn").grid)
	assert_eq(inn["over"].get(up + Vector2i.LEFT), "bed", "where defeat wakes the hero")
	assert_false(inn["blocked"].has(up), "on open floor")


## PIX-628: each step of each improvement a house takes shows there, its own
## pieces and no step's but it, in one room of it, a castle having several; the
## bare house has none, and the manor's cauldron comes with the herb rack's
## last step.
func test_every_improvement_shows_in_every_house_that_takes_it() -> void:
	for tier: int in HOUSES:
		for key: String in HOUSES[tier]:
			assert_true(RoomArt.plan(key, _map(key).grid)["corners"].is_empty(), "%s bare" % key)
		for entry: Dictionary in Town.improvements():
			var id: String = entry["id"]
			var laid: Array = HOUSES[tier].filter(func(room: String) -> bool: return not RoomArt.improved(room, {id: 1}).is_empty())
			assert_eq(laid.size(), 1, "tier %d: %s has its one room" % [tier, id])
			var key: String = laid[0]
			var bare := RoomArt.plan(key, _map(key).grid)
			var last: Array = []
			for step in range(1, entry["steps"].size() + 1):
				if int(Town.improvement_step(id, step)["tier"]) > tier:
					continue
				var plan := RoomArt.plan(key, _map(key).grid, {id: step})
				assert_false((plan["corners"].get(id, []) as Array).is_empty(), "%s: %s step %d shows" % [key, id, step])
				var names: Array = plan["pieces"].map(func(piece: Dictionary) -> String: return "%s at %s" % [piece["name"], piece["foot"]])
				assert_ne(names, bare["pieces"].map(func(piece: Dictionary) -> String: return "%s at %s" % [piece["name"], piece["foot"]]), "%s: %s step %d changes the room" % [key, id, step])
				assert_ne(names, last, "%s: %s step %d is more than the one before" % [key, id, step])
				last = names
	for herbs: int in [0, 2, 3]:
		for key: String in ["town_house@3", "castle_garden"]:
			var house := _map(key)
			RoomArt.unbuilt(house.grid, {"herbs": herbs})
			assert_eq(house.grid.values().has("cauldron"), herbs == 3, "%s: the alchemy nook's cauldron at step %d" % [key, herbs])


## What is bought hangs where the room's own things hung, as it stands where
## they stood, and nothing is left behind a high case: the map comes down for
## the weapon rack, the lamp for the bread shelf.
func test_what_is_bought_takes_the_place_of_the_rooms_own() -> void:
	var hung := func(steps: Dictionary) -> Array:
		var pieces: Array = RoomArt.plan("town_house@2", _map("town_house@2").grid, steps)["pieces"]
		return pieces.map(func(piece: Dictionary) -> String: return piece["name"])
	assert_has(hung.call({}), "wall_map")
	assert_does_not_have(hung.call({"rack": 1}), "wall_map")
	assert_eq(hung.call({"hearth": 2}).count("wall_lamp"), hung.call({}).count("wall_lamp") - 1, "no lamp behind the bread")


## No window behind what hangs on a wall or stands against it (PIX-582: the
## sun came in through the swords). Every room that isn't cut in the rock has
## one, and every room something to see by at night.
func test_every_window_is_seen_whole() -> void:
	for key: String in ROOMS:
		for steps: Dictionary in _furnished(key):
			var pieces: Array = RoomArt.plan(key, _map(key).grid, steps)["pieces"]
			var windows := pieces.filter(func(piece: Dictionary) -> bool: return WorldArt.about(piece["family"], piece["name"]).has("panes"))
			assert_eq(windows.is_empty(), ROOMS[key][0] in RoomArt.WINDOWLESS, "%s: its windows" % key)
			assert_true(pieces.any(func(piece: Dictionary) -> bool: return WorldArt.about(piece["family"], piece["name"]).has("flame")), "%s: a light" % key)
			for window: Dictionary in windows:
				var panes: Array = WorldArt.about(window["family"], window["name"])["panes"]
				var glass := Rect2(_drawn(window).position + Vector2(panes[0], panes[1]), Vector2(panes[2], panes[3]))
				for piece: Dictionary in pieces:
					if piece != window and piece["way"] != "flat":
						var hidden := _drawn(piece).intersection(glass)
						assert_lt(hidden.get_area(), glass.get_area() / 4.0, "%s %s: the %s over the window at %s" % [key, steps, piece["name"], window["foot"]])


func _drawn(piece: Dictionary) -> Rect2:
	return Rect2(piece["foot"] - WorldArt.foot(piece["family"], piece["name"]), WorldArt.size(piece["family"], piece["name"]))


## The rooms shaped by their keepers (PIX-402): the hall is the grandest, the
## inn wider than a shop, the house small, and the way from the inn's door to
## its bar open (PIX-593).
func test_rooms_are_shaped_by_their_keepers() -> void:
	var area := func(key: String) -> int: return _map(key).size.x * _map(key).size.y
	assert_gt(area.call("town_hall"), area.call("town_inn"), "the hall is the grandest")
	assert_gt(area.call("town_inn"), area.call("town_shop"), "the inn wider than a shop")
	assert_lt(area.call("town_house"), area.call("town_shop"), "the house is small")
	var inn := _map("town_inn")
	var blocked: Array = RoomArt.plan("town_inn", inn.grid)["blocked"]
	assert_eq([inn.grid[Vector2i(7, 3)], inn.grid[Vector2i(9, 3)]], ["counter", "counter"], "the bar either side of Sela")
	for y in range(4, 10):
		assert_false(Vector2i(8, y) in blocked, "the way from the door to the bar open at (8, %d)" % y)
	assert_false(Vector2i(20, 3) in blocked, "the hearth's front open")
	assert_eq(Economy.station_job("town_smith", "coals"), "smithing", "E at the coal bed crafts, as at the forge")
