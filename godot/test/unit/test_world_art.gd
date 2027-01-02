extends GutTest
## The world's own pictures (WorldArt): whatever family stands in
## assets/world, each of its pieces lies whole on its sheet, crisp, clear of
## its neighbours, on its foot, and shines at night within its own outline.

const FOLDER := "res://assets/world"
## How wide a sheet is that has its autumn and its winter beside its summer, or its spring too (kit.py's BAND).
const YEARS := [3 * 1024, 4 * 1024]


func test_every_piece_is_whole_crisp_and_on_its_foot() -> void:
	var families := 0
	var files := DirAccess.get_files_at(FOLDER) if DirAccess.dir_exists_absolute(FOLDER) else PackedStringArray()
	for file: String in files:
		var name := file.get_basename()
		# The fights' strips stand on no foot: ItemIcons.effect reads them (test_skill_fx); nor
		# do the tiles of the ground's plan, which PunySheet does.
		if file.get_extension() != "json" or name in ["spells", "ground"] or not ResourceLoader.exists(WorldArt.SHEET % name):
			continue
		families += 1
		var sheet := _image(WorldArt.SHEET % name)
		var night: Image = _image(WorldArt.LIT % name) if ResourceLoader.exists(WorldArt.LIT % name) else null
		# A sheet with its year in it (shaders/season.gdshaderinc) shines alike in
		# every season, so its night is as wide as summer's part alone.
		if night != null and sheet.get_width() not in YEARS:
			assert_eq(night.get_size(), sheet.get_size(), "%s: its night is as large as its day" % name)
		for piece: String in WorldArt.named(name):
			var about := WorldArt.about(name, piece)
			for frame in int(about["frames"]):
				var box := Rect2i(WorldArt.texture(name, piece, frame).region)
				var said := _wrong(sheet, night, box)
				# `over`: laid over another piece, from that one's foot (Hilda's blue fire on her house).
				if not about.get("over", false) and not Rect2i(Vector2i.ZERO, box.size + Vector2i.ONE).has_point(Vector2i(WorldArt.foot(name, piece))):
					said = "stands outside its picture"
				# A trodden way's cell, or a lost rail's, may have nothing left on it.
				if said == "empty" and (piece.begins_with("worn_") or piece.begins_with("sleepers_")):
					continue
				# What a letter's paper drank shows the paper through it.
				if name == "hands_post" and piece.begins_with("mark_") and said.begins_with("half-transparent"):
					continue
				# And the lamp over the bench is a light.
				if name == "bench" and piece == "light" and said.begins_with("half-transparent"):
					continue
				if said != "":
					fail_test("%s's %s, frame %d: %s" % [name, piece, frame, said])
	pass_test("%d families" % families)


## Whatever stands in the open has its autumn and its winter on its sheet, and in
## the winter's a good part of it is another picture; a sheet of a year's width
## that has none in it would be read as if it had (season.gdshaderinc).
func test_what_stands_outdoors_has_its_year() -> void:
	for name: String in ["nature", "houses_town", "houses_grown", "houses_homes", "houses_quarter", "houses_hero", "houses_hubs", "houses_castle", "houses_sites", "houses_pets", "houses_bank", "things", "places", "royal", "steads", "tents",
			"headframe", "hill", "neighbours", "quarter_yard", "pets_yard", "signs", "story"]:
		var sheet := _image(WorldArt.SHEET % name)
		assert_has(YEARS, sheet.get_width(), name)
		var band := Vector2i(int(WorldArt.SEASON_BAND), sheet.get_height())
		assert_ne(sheet.get_region(Rect2i(Vector2i.ZERO, band)).get_data(), sheet.get_region(Rect2i(Vector2i(band.x * 2, 0), band)).get_data(), "%s in winter" % name)
	for file: String in DirAccess.get_files_at(FOLDER):
		if file.get_extension() == "png" and not WorldArt.SHEET.get_file() == file and _image(FOLDER.path_join(file)).get_width() in YEARS:
			assert_true(FileAccess.file_exists(FOLDER.path_join(file.get_basename() + ".json")), "%s: a year's width, and none of the families'" % file)


## What a mirror and a room's yard read by hand is what the shader reads: summer's
## in summer, one look a season, and each thing its own moment between two.
func test_a_thing_turns_at_its_own_moment() -> void:
	var sheet: Texture2D = load(WorldArt.SHEET % "nature")
	var looks := {}
	for x in 40:
		var at := Vector2(x * 16.0 + 8.0, 40.0)
		assert_eq(WorldArt.season_px(sheet, at, Vector4(0, 1, 0, 0)), 0.0)
		assert_eq(WorldArt.season_px(sheet, at, Vector4(0, 0, 0, 1)), 2.0 * WorldArt.SEASON_BAND)
		looks[WorldArt.season_px(sheet, at, Vector4(0, 0, 0.5, 0.5))] = true
	assert_has(looks, WorldArt.SEASON_BAND, "some still red")
	assert_has(looks, 2.0 * WorldArt.SEASON_BAND, "some already bare")
	assert_eq(WorldArt.season_px(load("res://assets/world/houses_town_lit.png"), Vector2.ZERO, Vector4(0, 0, 0, 1)), 0.0, "what shines is one all year")


func _wrong(sheet: Image, night: Image, box: Rect2i) -> String:
	if not Rect2i(Vector2i.ZERO, sheet.get_size()).encloses(box):
		return "past its sheet"
	var inked := 0
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			var alpha := sheet.get_pixel(x, y).a8
			if alpha != 0 and alpha != 255:
				return "half-transparent at %d,%d" % [x - box.position.x, y - box.position.y]
			inked += mini(alpha, 1)
			if alpha > 0 and (x == box.position.x or y == box.position.y or x == box.end.x - 1 or y == box.end.y - 1):
				return "touches its border"
			if night != null and night.get_pixel(x, y).a8 > 0 and alpha == 0:
				return "shines past its outline"
	return "" if inked > 0 else "empty"


func _image(path: String) -> Image:
	var image := (load(path) as Texture2D).get_image()
	if image.is_compressed():
		image.decompress()
	return image
