extends GutTest
## The Kings' Vault, a king a floor (features/reigns): every large thing is
## drawn and stands where nobody walks, and a king is told in three lines at the
## most; and no chain of the last one's hangs before a room.


func _floors() -> Array:
	return Depths.floors(Vault.DUNGEON)


func test_every_floor_is_one_kings_and_told_in_a_few_lines() -> void:
	for entry: Dictionary in _floors():
		var sights: Array = entry["sights"]
		assert_between(sights.filter(func(sight: Dictionary) -> bool: return sight.has("piece")).size(), 3, 8, "%s has large things of its own" % entry["mapId"])
		assert_between(sights.filter(func(sight: Dictionary) -> bool: return sight.has("note")).size(), 1, 3, "%s is told in a few lines" % entry["mapId"])


func test_what_is_large_is_drawn_and_bars_no_way() -> void:
	for entry: Dictionary in _floors():
		var map := MapData.load_by_id(entry["mapId"])
		for sight: Dictionary in entry["sights"]:
			if not sight.has("piece"):
				continue
			var told := "%s's %s" % [entry["mapId"], sight["piece"]]
			assert_true(WorldArt.has(String(sight.get("art", DungeonArt.family(entry["reign"]))), sight["piece"]), "%s is drawn" % told)
			if sight["on"] == "wall":
				assert_true(DungeonLook.solid(map.grid, Vector2i(int(sight["x"]), int(float(sight["y"]) - 0.5))), "%s is on a wall" % told)
			for cell: Dictionary in sight.get("instead", []):
				var at := Vector2i(int(cell["x"]), int(cell["y"]))
				assert_false(map.is_walkable(at), "%s stands at %s, where one couldn't walk" % [told, at])


func test_no_chain_hangs_before_a_room() -> void:
	var map := MapData.load_by_id("vault_5")
	var hung := LampsAgain.chains(map)
	assert_gt(hung.size(), 8, "his lamps hang from the edge of his floor")
	for chain: Array in hung:
		for y in range(int(chain[0].y), int(chain[1].y) + 20, 8):
			assert_true(DungeonLook.solid(map.grid, Packs.cell_of(Vector2(chain[0].x, y))), "a chain at %s hangs in the dark" % chain[0])
