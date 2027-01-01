extends GutTest
## areas: travel town
## Port Slippers (features/isle_pirates): those who play are people of the world, each
## piece of the map is somebody's, and both bowls grounds lie on open, dry cells.

const PIRATES := ["pirate_agatha", "pirate_bastien", "pirate_fingers", "pirate_hugh", "pirate_noll", "pirate_odile"]


func _doc() -> Dictionary:
	return Text.doc("isle_pirates")


func test_everybody_who_plays_lives_somewhere() -> void:
	var cups := []
	for row: Dictionary in _doc()["players"] + _doc()["village"] + [_doc()["partner"]]:
		assert_false((Catalog.one(Npcs.people(), row["id"]) as Dictionary).is_empty(), row["id"])
		assert_has(["foot", "cough", "string", "ruler", ""], row["cheat"])
		for key: String in ["start", "good", "bad", "caught", "won", "lost"]:
			assert_has(row["says"], key)
		if int(row["cup"]) >= 0:
			cups.append(int(row["cup"]))
	assert_eq(cups, [0, 1, 2, 3], "a cup each")


func test_the_map_is_in_five_heads() -> void:
	var pieces: Dictionary = _doc()["pieces"]
	var hear: Dictionary = Tales.by_id("pirates")["talk"]["hear"]
	for who: String in PIRATES:
		assert_has(hear, who)
		assert_eq(pieces.has(who), who != "pirate_agatha", who)
	assert_eq(pieces.values().size(), 5)


func test_the_isle_is_walked_all_over() -> void:
	var sea := MapData.load_by_id(Offing.MAP)
	for y in PortSlippersLayer.COURT.size.y:
		for x in PortSlippersLayer.COURT.size.x:
			assert_true(sea.is_walkable(PortSlippersLayer.at(PortSlippersLayer.COURT.position + Vector2i(x, y))))
	var blocked := PortSlippersLayer._blocked()
	for who: String in PIRATES:
		var npc: Dictionary = Catalog.one(Npcs.people(), who)
		var at := Vector2i(int(npc["x"]), int(npc["y"]))
		assert_true(sea.is_walkable(at) and at not in blocked, "%s stands on open ground" % who)
	# From the pier to the box behind the houses, with everything in its place.
	var seen := {Offing.ISLES["pirates"]["landings"][0]: true}
	var edge: Array = seen.keys()
	while not edge.is_empty():
		var cell: Vector2i = edge.pop_back()
		for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if sea.is_walkable(cell + step) and cell + step not in blocked and not seen.has(cell + step):
				seen[cell + step] = true
				edge.append(cell + step)
	for cell: Vector2i in PortSlippersLayer.SAYS:
		var at := PortSlippersLayer.at(cell)
		assert_true([Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].any(func(step: Vector2i) -> bool: return seen.has(at + step)), "one gets to %s" % cell)


func test_the_green_at_home_is_open_ground() -> void:
	for tier in [2, Town.MAX_TIER]:
		var town := MapData.load_tiered("town", Town.projects_through(tier), Crowning.CASTLE if tier == Town.MAX_TIER else 0)
		for y in PortSlippersLayer.GREEN.size.y:
			for x in PortSlippersLayer.GREEN.size.x:
				assert_true(town.is_walkable(PortSlippersLayer.GREEN.position + Vector2i(x, y)))
