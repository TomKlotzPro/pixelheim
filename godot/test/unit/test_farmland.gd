extends GutTest
## The farmland round Pixelheim on the Reach by the town's age (PIX-397):
## every piece is laid where it's placed, at every age; nothing on a road, a
## portal, a foe region, the gate's fork, a settler's spot or pacing, the
## spawn or where the story starts, nothing standing under a fork's
## signpost or on a lamp's lantern, and no way closed; every fork keeps its
## signpost beside it; each age keeps the
## last's and adds to it; the pastures' animals graze inside their fences;
## nothing off the Reach.

const Hamlets := preload("res://test/unit/test_hamlet.gd")


## The Reach at `age` as MapView plans it: {map, kept, grown, planned}.
static func _reach(age: int) -> Dictionary:
	var map := MapData.load_by_id(Farmland.MAP)
	var kept := Hamlet.kept_on(map)
	var grown := Farmland.plan(map, age)
	return {"map": map, "kept": kept, "grown": grown, "planned": Hamlet.plan(map, kept, grown)}


## Every cell the story, the Post and the settlers stand anyone or anything
## on, round the town: the gate's fork, each settler found here and the
## square they pace, the prologue's start and the spawn.
static func _spots(map: MapData) -> Dictionary:
	var out := {map.spawn: true}
	for fork: Dictionary in Routes.forks():
		out[Vector2i(int(fork["at"][0]), int(fork["at"][1]))] = true
	for recruit: Dictionary in Npcs.recruits():
		var found: Dictionary = recruit.get("found", {})
		if found.get("mapId", "") == map.id:
			for offset: Vector2i in Npcs.LOOP:
				out[Vector2i(int(found["x"]), int(found["y"])) + offset] = true
	var start: Dictionary = Prologue.data()["start"]
	out[Vector2i(int(start["x"]), int(start["y"]))] = true
	return out


## The cells nothing may stand on: the one under each fork (a piece standing
## there is two cells tall, so it would hide the fork's signpost behind it,
## as the City's lamp did), and each lamp's lantern, the map's and the
## farmland's, with the cell over it (the Village's hay sat on the gate
## lamp's head).
static func _kept_clear(map: MapData, grown: Array) -> Dictionary:
	var out := {}
	for fork: Dictionary in Routes.forks():
		out[Vector2i(int(fork["at"][0]), int(fork["at"][1])) + Vector2i.DOWN] = true
	var lamps: Array = map.grid.keys().filter(func(cell: Vector2i) -> bool: return map.tile_at(cell) == "lamp")
	for piece: Dictionary in grown:
		if piece.get("lamp", false):
			lamps.append(piece["cell"])
	for lamp: Vector2i in lamps:
		out[lamp + Vector2i.UP] = true
		out[lamp + Vector2i.UP * 2] = true
	return out


func test_every_piece_is_laid_at_every_age() -> void:
	for age in Town.MAX_TIER + 1:
		var reach := _reach(age)
		var laid := {}
		for piece: Dictionary in reach["planned"]["pieces"]:
			laid[[piece["cell"], piece.get("tile", piece.get("art", "lamp"))]] = true
		for piece: Dictionary in reach["grown"]:
			assert_true(laid.has([piece["cell"], piece.get("tile", piece.get("art", "lamp"))]), "age %d: %s laid" % [age, piece])


func test_nothing_on_a_road_a_portal_a_region_or_a_spot() -> void:
	for age in Town.MAX_TIER + 1:
		var reach := _reach(age)
		var map: MapData = reach["map"]
		var spots := _spots(map)
		var clear := _kept_clear(map, reach["grown"])
		for piece: Dictionary in reach["planned"]["pieces"]:
			for cell: Vector2i in piece["cells"]:
				var at := "age %d: %s at %s" % [age, piece.get("set", ""), cell]
				assert_does_not_have(Hamlet.WAYS, map.tile_at(cell), at + " off the roads")
				assert_true(WorldTiles.is_walkable(map.tile_at(cell)), at + " on open ground")
				assert_false(map.portals.has(cell), at + " off the portals")
				assert_eq(map.region_at(cell), "", at + " in no foe region")
				assert_false(spots.has(cell), at + " off the story's spots")
				assert_false(reach["kept"].has(cell), at + " off the packs, chests and patches")
				if not piece.get("flat", false):
					assert_false(clear.has(cell), at + " not standing under a fork's signpost or on a lantern")


func test_no_way_is_closed() -> void:
	for age in Town.MAX_TIER + 1:
		var reach := _reach(age)
		var map: MapData = reach["map"]
		var before := Hamlets._reach(map, map.spawn)
		for cell: Vector2i in reach["planned"]["blocks"]:
			map.covered[cell] = true
		var after := Hamlets._reach(map, map.spawn)
		for cell: Vector2i in before:
			if cell not in reach["planned"]["blocks"]:
				assert_true(after.has(cell), "age %d: %s still reached from the spawn" % [age, cell])
		for portal: Vector2i in map.portals:
			assert_true(after.has(portal) or not before.has(portal), "age %d: the way out at %s" % [age, portal])


## Routes.plan comes after the farmland (MapView plans the settlements
## first), so a piece in a signpost's ring (Hamlet.fits) would drop it.
func test_every_fork_keeps_its_signpost() -> void:
	var post := PostState.new()
	for fork: Dictionary in Routes.forks():
		post.signs[fork["id"]] = "bram"
	for age in Town.MAX_TIER + 1:
		var reach := _reach(age)
		var map: MapData = reach["map"]
		for cell: Vector2i in reach["planned"]["blocks"]:
			map.covered[cell] = true
		var signed: Array[String] = []
		# Kept as MapView keeps it for the routes: no gathering patches.
		for piece: Dictionary in Routes.plan(map, post, SettlementState.new(), Hamlet.kept_on(map, {}))["pieces"]:
			if piece["kind"] == "signpost":
				signed.append(piece["fork"])
		assert_eq(signed, Routes.signposts(post), "age %d: every fork's signpost stands" % age)


func test_each_age_keeps_the_last_and_adds_to_it() -> void:
	# In the Ashes, one plot's bare soil (the ground's own, `tilled`).
	var before := {}
	for age in range(1, Town.MAX_TIER + 1):
		var cells := {}
		for piece: Dictionary in _reach(age)["planned"]["pieces"]:
			cells[piece["cell"]] = true
		assert_gt(cells.size(), before.size(), "age %d adds to the last" % age)
		for cell: Vector2i in before:
			assert_true(cells.has(cell), "age %d keeps %s" % [age, cell])
		before = cells
	var sets := {}
	for piece: Dictionary in _reach(Town.MAX_TIER)["planned"]["pieces"]:
		sets[piece["set"]] = true
	assert_eq(sets.keys().size(), 5, "the City's: fields, pastures, an orchard, a farmstead and lamps by the road")


func test_the_animals_graze_inside_their_fences() -> void:
	for age in Town.MAX_TIER + 1:
		var reach := _reach(age)
		var map: MapData = reach["map"]
		var herd := FarmAnimals.plan_herd(map, age, FarmAnimals.kept_on(map, null, reach["planned"]["pieces"]))
		var pens := FarmAnimals.REACH.filter(func(entry: Dictionary) -> bool: return int(entry["age"]) <= age)
		assert_eq(herd.size(), pens.size() + 1, "age %d: every animal finds a cell, and Wren's horse" % age)
		for animal: Dictionary in herd:
			for cell: Vector2i in animal["area"]:
				assert_false(cell in reach["planned"]["blocks"], "age %d: %s grazes off the fences" % [age, cell])
				assert_eq(map.region_at(cell), "", "age %d: %s in no foe region" % [age, cell])


func test_nothing_off_the_reach() -> void:
	assert_eq(Farmland.plan(MapData.load_by_id("saltmere"), Town.MAX_TIER).size(), 0)
	assert_true(Farmland.tilled(MapData.load_by_id("saltmere"), Town.MAX_TIER).is_empty())


## The soil under each field, dug from the age it's dug at (the ground's
## shader lays it: Streets.laid).
func test_the_fields_are_tilled_at_their_age() -> void:
	var map := MapData.load_by_id(Farmland.MAP)
	for age in Town.MAX_TIER + 1:
		var tilled := Farmland.tilled(map, age)
		for field: Dictionary in Farmland.FIELDS:
			assert_eq(tilled.has((field["rect"] as Rect2i).position), int(field["age"]) <= age, "age %d: %s" % [age, field["rect"]])
		assert_eq(tilled.values().filter(func(look: String) -> bool: return look != "soil").size(), 0)


func test_every_piece_is_our_own() -> void:
	for piece: Dictionary in range(Town.MAX_TIER + 1).reduce(func(all: Array, age: int) -> Array: return all + Farmland.plan(MapData.load_by_id(Farmland.MAP), age), []):
		assert_false(piece.has("tile"), "%s: no tile of the pack" % piece["cell"])
		if piece.has("art"):
			assert_true(HamletArt.ours(piece["art"]), "%s: one of ours" % piece["art"])
		var grows: Variant = piece.get("grows", [])
		for name: String in ([grows] if grows is String else grows.map(func(one: Array) -> String: return one[0])):
			assert_true(WorldArt.has(Woods.FAMILY, name), "%s: drawn" % name)
