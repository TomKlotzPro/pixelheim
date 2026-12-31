extends GutTest
## The courier's postcards: the cut of the picture, its file's name, what is written on it, the letters a place's name
## is set in, the last twelve kept, and the Post's thanks.

const ALBUM := "user://test_postcards"

var _state: Node


func before_each() -> void:
	_state = preload("res://scripts/state/game_state.gd").new()
	Postcards.album = ALBUM
	_clear()


func after_each() -> void:
	_clear()
	Postcards.album = Postcards.ALBUM
	_state.free()


func _clear() -> void:
	for folder: String in [ALBUM.path_join("sent"), ALBUM]:
		for file in DirAccess.get_files_at(folder) if DirAccess.dir_exists_absolute(folder) else PackedStringArray():
			DirAccess.remove_absolute(folder.path_join(file))
		DirAccess.remove_absolute(folder)


## The world three of the screen's pixels each, drawn twice as large by the window: each comes back once.
func test_the_picture_is_the_worlds_own_pixels() -> void:
	var size := Postcards.CUT[0]
	var seen := Image.create_empty(2560, 1440, false, Image.FORMAT_RGB8)
	var tone := func(at: Vector2i) -> Color: return Color8((at.x * 7) % 256, (at.y * 5) % 256, (at.x + at.y) % 256)
	var frame := Rect2(Vector2(440, 204), Vector2(size) * 6.0)
	for y in size.y:
		for x in size.x:
			seen.fill_rect(Rect2i(Vector2i(frame.position) + Vector2i(x, y) * 6, Vector2i(6, 6)), tone.call(Vector2i(x, y)))
	var cut := Postcards.cut(seen, frame, size)
	assert_eq(cut.get_size(), size)
	for at: Vector2i in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(139, 85), size - Vector2i.ONE]:
		assert_eq(cut.get_pixelv(at), tone.call(at), str(at))


## Near or far, it fills the card's window, a whole number of the file's pixels to each of the world's.
func test_a_cut_fills_the_window() -> void:
	for size in Postcards.CUT:
		var each := Postcard.window().size * Postcard.PX / Vector2(size)
		assert_eq(each.x, each.y)
		assert_eq(each, each.round(), str(size))


func test_the_files_name() -> void:
	assert_eq(Postcards.file_name("town", 3), "pixelheim-town-3.png")
	assert_eq(Postcards.file_name("seacave_grotto", 128), "pixelheim-seacave-grotto-128.png")


func test_nothing_is_written_over() -> void:
	var card := Image.create_empty(4, 4, false, Image.FORMAT_RGB8)
	assert_eq(Postcards.send(card, "pixelheim-town-3.png"), "pixelheim-town-3.png")
	assert_eq(Postcards.send(card, "pixelheim-town-3.png"), "pixelheim-town-3-2.png")
	assert_eq(Postcards.send(card, "pixelheim-town-3.png"), "pixelheim-town-3-3.png")
	Postcards.album = ""
	assert_eq(Postcards.send(card, "pixelheim-town-3.png"), "", "a run with no folder writes nothing")


func test_the_same_card_is_saved_once() -> void:
	var frame: String = GameState.settings.postcard_frame
	var saved := func() -> int: return DirAccess.get_files_at(ALBUM.path_join("sent")).size()
	var table := PostcardScreen.new()
	table.picture = Image.create_empty(280, 172, false, Image.FORMAT_RGB8)
	add_child(table)
	await wait_process_frames(2)
	await table.send()
	await table.send()
	assert_eq([saved.call(), Postcards.kept().size()], [1, 1])
	table.turn(1)
	await table.send()
	assert_eq([saved.call(), Postcards.kept().size()], [2, 2], "in another frame it is another card")
	table.close()
	await wait_process_frames(1)
	GameState.settings.postcard_frame = frame


func test_the_last_twelve_are_kept() -> void:
	var card := Image.create_empty(Postcards.SIZE.x, Postcards.SIZE.y, false, Image.FORMAT_RGB8)
	for i in Postcards.KEPT + 3:
		Postcards.keep(card)
	var kept := Postcards.kept()
	assert_eq(kept.size(), Postcards.KEPT)
	assert_eq([kept[0], kept[-1]], ["card_000015.png", "card_000004.png"], "the last first, the oldest gone")
	Postcards.keep(card, Postcards.THANKS)
	Postcards.keep(card)
	assert_eq(Postcards.kept().size(), Postcards.KEPT + 1, "the Post's takes nobody's place")
	assert_eq(Postcards.kept()[0], Postcards.THANKS)


func test_each_place_and_hour_has_its_line() -> void:
	for map_id: String in Catalog._data()["places"]:
		for hour in 24:
			for day in 7:
				var line := Postcards.line(map_id, day, hour)
				assert_between(line.length(), 8, 60, "%s at %d" % [map_id, hour])


func test_the_crowns_frame_waits_for_the_crown() -> void:
	assert_false("crown" in Postcards.frames(false))
	assert_eq(Postcards.frames(true).size(), 5)
	for frame in Postcards.FRAMES:
		assert_true(Postcard.INKS.has(frame) and ResourceLoader.exists(Postcard.DIR + frame + ".png"), frame)


## Every place there is, in both languages, is written whole and within the card, in either lettering.
func test_every_places_name_can_be_set() -> void:
	var cuts: Dictionary = Postcard.doc()["gilt"]
	var was := TranslationServer.get_locale()
	for locale: String in ["en", "fr"]:
		Text.apply(locale)
		var names: Array = Catalog._data()["places"].values()
		names.append(Postcards.thanks()["name"])
		for map_id: String in Catalog._data()["places"]:
			names.append(Catalog.place_name(map_id))
		for name: String in names:
			var bare := name.replace(" ", "")
			assert_eq(Postcard.spelt(name).replace(" ", "").length(), bare.replace("Œ", "OE").replace("œ", "OE").length(), "every sign of %s" % name)
			var great := Postcard.great(name)
			assert_true(great["rows"].all(func(row: Dictionary) -> bool: return row["wide"] <= Postcard.GREAT_MOST.x), "%s in great letters" % name)
			assert_true(Array(Postcard.split(name, 2)).all(func(row: String) -> bool:
				return Postcard.row(row, cuts["small_first"], cuts["small_small"])["wide"] <= Postcard.window().size.x), "%s on two rows" % name)
	Text.apply(was)


func test_the_post_says_thank_you_once() -> void:
	var places: Array = Realm.places().map(func(place: Dictionary) -> String: return place["mapId"])
	assert_eq(places.size(), 5)
	assert_false(Postcards.thanked(_state, "town"), "not one of the five")
	for i in places.size():
		assert_eq(Postcards.thanked(_state, places[i]), i == 4, places[i])
	assert_false(Postcards.thanked(_state, places[0]), "once")


func test_the_stamp_is_the_countrys_once_there_is_one() -> void:
	assert_eq(Postcards.stamp(_state.settlement), Vector2i.ZERO)
	_state.settlement.realm["country"] = {"name": "hearthland", "cloth": "green", "device": "tower"}
	assert_eq(Postcards.stamp(_state.settlement), Vector2i(3, 2))
	var sheet := Postcard.art("stamps").get_size()
	assert_eq(sheet, Postcard.STAMP_SIZE * Vector2(1 + Realm.birth()["devices"].size(), Realm.birth()["cloths"].size()))
