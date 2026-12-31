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
		# The fights' strips stand on no foot: ItemIcons.effect reads them (test_skill_fx).
		if file.get_extension() != "json" or name == "spells" or not ResourceLoader.exists(WorldArt.SHEET % name):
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
				if not Rect2i(Vector2i.ZERO, box.size + Vector2i.ONE).has_point(Vector2i(WorldArt.foot(name, piece))):
					said = "stands outside its picture"
				# A trodden way's cell, or a lost rail's, may have nothing left on it.
				if said == "empty" and (piece.begins_with("worn_") or piece.begins_with("sleepers_")):
					continue
				if said != "":
					fail_test("%s's %s, frame %d: %s" % [name, piece, frame, said])
	pass_test("%d families" % families)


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
