extends "res://test/pet_case.gd"
## The castle's bedchamber and library: Maren's letters in their five frames
## (LetterFrames), a line for each thing E reads there, and the great bed, gone
## round and not over, with the hero's animal at its foot.


func test_a_frame_holds_its_letter_once_it_is_delivered() -> void:
	var framed := func() -> Array:
		var pieces: Array = RoomArt.plan(LetterFrames.ROOM, MapData.load_by_id(LetterFrames.ROOM).grid)["pieces"]
		LetterFrames.fill(pieces, GameState.progression)
		return pieces.filter(func(piece: Dictionary) -> bool: return piece["name"] in [LetterFrames.EMPTY, LetterFrames.FRAMED]).map(func(piece: Dictionary) -> bool: return piece["name"] == LetterFrames.FRAMED)
	assert_eq(LetterFrames.places().size(), LetterFrames.quests().size(), "a frame for each")
	GameState.mark_seen(Letters.scene_id())
	assert_eq(framed.call(), [false, false, false, false, false])
	GameState.progression.quests["letter_hale"] = {"progress": 1, "done": true}
	GameState.progression.quests["letter_morvax"] = {"progress": 1, "done": true}
	assert_eq(framed.call(), [false, false, true, false, true], "each in its own, in the story's order")


func test_what_reads_a_line_is_in_the_rooms() -> void:
	var names := []
	for key: String in ["castle_chamber", LetterFrames.ROOM]:
		names.append_array(RoomArt.layouts()[key]["pieces"].map(func(laid: Array) -> String: return laid[0]))
	for thing: String in ["wardrobe", "bath_copper", "table_reading", "globe_great"]:
		assert_has(names, thing)
		assert_ne(preload("res://scripts/features/castle_reads/feature.gd").line(thing), "", thing)


func test_the_great_bed_is_gone_round() -> void:
	var map := MapData.load_by_id("castle_chamber")
	var plan := RoomArt.plan("castle_chamber", map.grid, {"bed": 3})
	var bed: Dictionary = plan["pieces"].filter(func(piece: Dictionary) -> bool: return piece["name"] == "bed_great")[0]
	for y in range(bed["cells"].position.y, bed["cells"].end.y):
		for x in range(bed["cells"].position.x, bed["cells"].end.x):
			assert_eq(plan["over"].get(Vector2i(x, y), map.grid[Vector2i(x, y)]), "bed", "E on it anywhere is E on the bed")
			assert_true(Vector2i(x, y) in plan["blocked"] or map.grid[Vector2i(x, y)] == "bed")
