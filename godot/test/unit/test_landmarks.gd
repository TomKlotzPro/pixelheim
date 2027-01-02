extends GutTest
## The open country's landmarks (Landmarks): every one placed is laid, with
## the Post's stations and signposts all standing too; off the roads, the
## portals, the packs, the chests, the story's spots and the waysides'
## moments, no way closed; ground left clear to fight on, a pack's home most
## of all; something worth looking at on every screen of green, and the
## trails that lead to it over ground the hero can walk.

const Hamlets := preload("res://test/unit/test_hamlet.gd")
const Farmlands := preload("res://test/unit/test_farmland.gd")

## The ground one fights on, by the land.
const OPEN := ["grass", "ash", "snow", "marsh"]
## Half a screen, in cells: a wide one shows 26 by 15 (1280 by 720 at three
## times the art). A thing this near its middle is well in it.
const HALF_SCREEN := Vector2i(12, 6)
## What the land itself has to look at.
const SIGHTS := ["forest", "water", "sea", "marsh", "sand", "roof", "door", "wall", "fence", "bridge", "ash", "snow"]


static func _laid(map_id: String) -> Dictionary:
	var map := MapData.load_by_id(map_id)
	return {"map": map, "laid": Landmarks.lay(map, Hamlet.kept_on(map, {}))}


## Every cell of `laid` that something is drawn on.
static func _cells(laid: Dictionary) -> Array:
	return Landmarks._cells(laid)


## What the Post's roads put up on the Reach once everything is built.
static func _stations(map: MapData) -> Dictionary:
	var out := {}
	if map.id != Routes.MAP:
		return out
	for place: String in Routes.places():
		var station := Routes.station(place)
		for part: String in ["lamp", "box", "bench", "arrival", "find", "visit"]:
			if station.has(part):
				out[Routes.cell_of(station[part])] = true
		if station.has("hut"):
			for cell in Routes.hut_cells(map, Routes.cell_of(station["hut"])):
				out[cell] = true
		if not Routes.lamp_of(place).is_empty():
			out[Routes.lamp_of(place)["cell"]] = true
	for fork: Dictionary in Routes.forks():
		out[Routes.cell_of(fork["at"])] = true
	return out


func test_every_letter_has_its_piece() -> void:
	for set_name: String in Landmarks.SETS:
		var rows: Array = Landmarks.SETS[set_name]
		for row: String in rows:
			assert_eq(row.length(), (rows[0] as String).length(), "%s's rows as wide as each other" % set_name)
			for i in row.length():
				if row[i] == "o":
					var wide := row.left(i).rstrip("o").length() - 1
					assert_gt(int(Landmarks.PIECES[row[wide]]["blocks"]), i - wide, "%s: an o after a wide piece" % set_name)
				elif row[i] not in [".", Landmarks.WALL, Landmarks.FLOOR, Landmarks.WATER, Landmarks.CLEAR]:
					assert_has(Landmarks.PIECES, row[i], "%s's %s" % [set_name, row[i]])
	for letter: String in Landmarks.PIECES:
		for piece: String in Landmarks.PIECES[letter]["in"]:
			assert_true(piece == Landmarks.WELL and HamletArt.ours(piece) or HouseArt.family_of(piece) != "" or not WorldArt.about(Woods.FAMILY, piece).is_empty(), "%s is a %s of our own" % [letter, piece])


func test_every_landmark_is_laid() -> void:
	for map_id: String in Landmarks.PLACES:
		assert_eq(_laid(map_id)["laid"]["sites"], Landmarks.PLACES[map_id], "%s: none left out for not fitting" % map_id)


func test_none_stands_where_something_else_does() -> void:
	for map_id: String in Landmarks.PLACES:
		var at := _laid(map_id)
		var map: MapData = at["map"]
		var spots := Farmlands._spots(map) if map_id == Routes.MAP else {map.spawn: true}
		var stations := _stations(map)
		var moments := WaysideMoments.spots_on(map_id)
		for cell: Vector2i in _cells(at["laid"]):
			var where := "%s: %s" % [map_id, cell]
			assert_true(map.is_walkable(cell), where + " on open ground")
			assert_false(Hamlet.is_way(map_id, map.tile_at(cell)), where + " off the roads")
			assert_false(map.portals.has(cell), where + " off the portals")
			assert_false(spots.has(cell), where + " off the story's spots")
			assert_false(stations.has(cell), where + " clear of the waystations and signposts")
			assert_false(cell in moments, where + " clear of a wayside moment")
		for chest: Dictionary in Interactables.chests_on(map_id):
			assert_false(Vector2i(int(chest["x"]), int(chest["y"])) in _cells(at["laid"]), "%s: the chest %s clear" % [map_id, chest["id"]])
		for npc: Dictionary in Npcs.on_map(map_id, Town.MAX_TIER, []):
			assert_false(Vector2i(int(npc["x"]), int(npc["y"])) in at["laid"]["blocks"], "%s: %s stands clear" % [map_id, npc["id"]])


func test_no_way_is_closed() -> void:
	for map_id: String in Landmarks.PLACES:
		var at := _laid(map_id)
		var map: MapData = at["map"]
		var before := Hamlets._reach(map, map.spawn)
		var blocks: Array = at["laid"]["blocks"]
		for cell: Vector2i in blocks:
			map.covered[cell] = true
		var after := Hamlets._reach(map, map.spawn)
		var lost: Array = before.keys().filter(func(cell: Vector2i) -> bool: return not after.has(cell) and cell not in blocks)
		assert_eq(lost, [], "%s: all still walked to but what a landmark stands on" % map_id)


## Room to fight: nothing in the way within two cells of a pack's home, nor
## on more than a twentieth of the open; and nothing standing at all, tree
## or bush, within three of a named monster's lair.
func test_there_is_ground_to_fight_on() -> void:
	for map_id: String in Landmarks.PLACES:
		var at := _laid(map_id)
		var map: MapData = at["map"]
		var blocks: Array = at["laid"]["blocks"]
		for spawn: Dictionary in Bestiary.spawns_on(map_id):
			var home := Vector2i(int(spawn["x"]), int(spawn["y"]))
			for cell: Vector2i in blocks:
				assert_gt(maxi(absi(cell.x - home.x), absi(cell.y - home.y)), 2, "%s: %s keeps off the pack's home at %s" % [map_id, cell, home])
		var standing: Array = blocks + at["laid"]["stand"].map(func(one: Dictionary) -> Vector2i: return one["cell"])
		for named: Dictionary in Bestiary.named_foes().values():
			if named["mapId"] == map_id:
				var lair := Vector2i(int(named["lair"]["x"]), int(named["lair"]["y"]))
				for cell: Vector2i in standing:
					assert_gt(maxi(absi(cell.x - lair.x), absi(cell.y - lair.y)), 3, "%s: %s keeps off %s's lair" % [map_id, cell, named["name"]])
		var open: Array = map.grid.keys().filter(func(cell: Vector2i) -> bool: return map.tile_at(cell) in OPEN)
		assert_lt(blocks.size(), open.size() / 20.0, "%s: %d of %d cells in the way" % [map_id, blocks.size(), open.size()])


func test_every_screen_of_green_has_something_to_look_at() -> void:
	for map_id: String in Landmarks.PLACES:
		var at := _laid(map_id)
		var map: MapData = at["map"]
		var sights := {}
		for cell: Vector2i in _cells(at["laid"]):
			sights[cell] = true
		for gate: Dictionary in Gates.on(map_id):
			for cell: Vector2i in Gates.cells_of(gate):
				sights[cell] = true
		for cell: Vector2i in map.grid:
			if map.tile_at(cell) in SIGHTS or map.tile_at(cell).begins_with("roof"):
				sights[cell] = true
		var bare := []
		for cell: Vector2i in map.grid:
			if map.tile_at(cell) != "grass":
				continue
			var seen := false
			for dy in range(-HALF_SCREEN.y, HALF_SCREEN.y + 1):
				for dx in range(-HALF_SCREEN.x, HALF_SCREEN.x + 1):
					seen = seen or sights.has(cell + Vector2i(dx, dy))
			if not seen:
				bare.append(cell)
		assert_eq(bare, [], "%s: a screen with nothing on it" % map_id)


func test_the_trails_run_over_open_ground() -> void:
	for map_id: String in Meadow.TRAILS:
		var at := _laid(map_id)
		var map: MapData = at["map"]
		var blocks: Array = at["laid"]["blocks"]
		for trail: Array in Meadow.TRAILS[map_id]:
			for leg in trail.size() - 1:
				var from := Vector2(trail[leg])
				var to := Vector2(trail[leg + 1])
				for i in ceili(from.distance_to(to)) + 1:
					var cell := Vector2i(from.move_toward(to, i).round())
					assert_true(map.is_walkable(cell), "%s: the trail at %s is walked" % [map_id, cell])
					assert_false(cell in blocks, "%s: nothing stands on the trail at %s" % [map_id, cell])


func test_the_view_lays_them_and_says_so() -> void:
	var actors := Node2D.new()
	add_child_autofree(actors)
	var map := MapData.load_by_id("saltmere")
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	assert_eq(view.get_meta("landmarks", {}).get("sites", []), Landmarks.PLACES["saltmere"])
	for cell: Vector2i in view.get_meta("landmarks")["blocks"]:
		assert_true(map.covered.has(cell), "%s blocks" % cell)
		assert_false(view.solid_scatter.has(cell), "%s: no bush under it" % cell)
	var drawn := _cells(view.get_meta("landmarks"))
	for day in 30:
		PatchesLayer.deal_patches(view, day)
		assert_eq(view.patches.size(), Gathering.patches_on(KeptGround.decks(map), day, "saltmere").size(), "day %d's patches all grow" % day)
		for cell: Vector2i in view.patches:
			assert_false(cell in drawn, "day %d's at %s clear of them" % [day, cell])
	assert_string_starts_with(Landmarks.describe(view), "birches 1 boulders 1 lupins 1 oak 1 pond 1 thicket 1 blocks ")


## The first errand asks for reeds: on the first day of every game one patch
## grew behind the kite's tree and the other behind the rampart's tower, and
## the arrow pointed at a roof; then one behind a croft's wall, at a stone; then
## one beside that wall's foot, under a bush.
func test_no_patch_grows_out_of_sight() -> void:
	var actors := Node2D.new()
	add_child_autofree(actors)
	var map := MapData.load_by_id("overworld")
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	var hidden := PatchesLayer._hidden(view)
	for cell: Vector2i in [Vector2i(30, 45), Vector2i(33, 38), Vector2i(25, 51), Vector2i(26, 53)]:
		assert_true(hidden.has(cell), "%s is behind something" % cell)
	for day in 30:
		PatchesLayer.deal_patches(view, day)
		assert_eq(view.patches.size(), Gathering.patches_on(view.patch_decks, day, map.id).size(), "day %d's patches all grow" % day)
		for cell: Vector2i in view.patches:
			assert_false(hidden.has(cell), "day %d's at %s is seen" % [day, cell])
