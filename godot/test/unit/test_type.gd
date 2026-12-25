extends GutTest
## The game's type (PIX-533): Alegreya for every word read, its line box cut to
## the pixel face's so pages keep their room; every character the catalogues
## hold drawn by Alegreya or the pixel face behind it, never a box or a system
## font; French's narrow space and no-break hyphen as Alegreya draws them; its
## figures in columns and its quotes a printer's (tools/type_cut.py); the
## pixel face at its own 9 px for the keycaps.


func _glyphs(text: String, font: Font, size := UiStyle.TEXT) -> Array[Dictionary]:
	var line := TextLine.new()
	line.add_string(text, font, size)
	return TextServerManager.get_primary_interface().shaped_text_get_glyphs(line.get_rid())


func test_each_size_keeps_the_pixel_faces_line() -> void:
	for font: Font in [UiStyle.body_font(), UiStyle.bold_font()]:
		assert_eq(font.get_ascent(UiStyle.TEXT), 18.0, "the baseline where it was")
		assert_eq(font.get_height(UiStyle.TEXT), 22.0, "a line of 22")
	for font: Font in [UiStyle.body_font(true), UiStyle.bold_font(true)]:
		assert_eq(font.get_ascent(UiStyle.BIG), 27.0, "the big baseline where it was")
		assert_eq(font.get_height(UiStyle.BIG), 33.0, "a big line of 33")


func test_a_control_nobody_sized_reads_in_the_trimmed_face() -> void:
	UiStyle.setup()
	var words: Label = add_child_autofree(Label.new())
	var press: Button = add_child_autofree(Button.new())
	for control: Control in [words, press]:
		assert_eq(control.get_theme_font("font"), UiStyle.body_font(), "%s: the trimmed cut, not the bare file" % control.get_class())
		assert_eq(control.get_theme_font_size("font_size"), UiStyle.TEXT)


func test_every_character_of_the_catalogues_has_a_glyph() -> void:
	var chars := {}
	var paths: Array[String] = ["res://locale/fr.po", "res://locale/en.po"]
	# The data's words too: names, letters and lines that reach Text.t from there.
	for file: String in DirAccess.get_files_at("res://assets/data"):
		if file.ends_with(".json"):
			paths.append("res://assets/data/" + file)
	for path: String in paths:
		for c in FileAccess.get_file_as_string(path):
			if c.unicode_at(0) >= 0x20:
				chars[c] = true
	assert_gt(chars.size(), 100, "the catalogues were read")
	for font: Font in [UiStyle.body_font(), UiStyle.bold_font()]:
		var own := font.get_rids()
		assert_eq(own.size(), 2, "Alegreya and the pixel face behind it")
		var missing: Array[String] = []
		for c: String in chars:
			for glyph in _glyphs(c, font):
				if glyph["font_rid"] not in own:
					missing.append("U+%04X" % c.unicode_at(0))
		assert_eq(missing, [] as Array[String], "drawn by the game's own faces")


func test_a_heros_name_keeps_the_face_in_any_script() -> void:
	for font: Font in [UiStyle.body_font(), UiStyle.bold_font()]:
		for glyph in _glyphs("Łukasz Nguyễn Дмитрий Ελένη", font):
			assert_eq(glyph["font_rid"], font.get_rids()[0])


func test_the_narrow_space_is_narrow() -> void:
	var font := UiStyle.body_font()
	var width := func(text: String) -> float: return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.TEXT).x
	assert_gt(width.call("a\u202fb"), width.call("ab"), "a gap")
	assert_lt(width.call("a\u202fb"), width.call("a b"), "narrower than a space")


func test_the_no_break_hyphen_is_the_faces_own_hyphen() -> void:
	var font := UiStyle.body_font()
	assert_eq(font.get_string_size("êtes\u2011vous", HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.TEXT),
		font.get_string_size("êtes-vous", HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.TEXT))
	assert_eq(_glyphs("\u2011", font).size(), 1, "shaped")
	for glyph in _glyphs("\u2011", font):
		assert_eq(glyph["font_rid"], font.get_rids()[0], "Alegreya's own")


func test_figures_stand_in_columns() -> void:
	for font: Font in [UiStyle.body_font(), UiStyle.bold_font()]:
		for figure in "0123456789":
			assert_eq(font.get_string_size(figure.repeat(3), HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.TEXT).x, 33.0, "%s is 11 px wide" % figure)


func test_letters_close_up_by_pairs() -> void:
	var wide := func(text: String) -> float: return UiStyle.title_font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.TITLE).x
	assert_lt(wide.call("AV"), wide.call("A") + wide.call("V"), "the cut kept its kerning")
	assert_almost_eq(wide.call("L’A"), wide.call("L") + wide.call("’") + wide.call("A"), 1.0, "but an apostrophe stands clear")


## The strings are typed with ' and " alone: the face curls them, by what
## stands beside them.
func test_typed_quotes_print_as_a_printers() -> void:
	var drawn := func(text: String) -> Array:
		return _glyphs(text, UiStyle.body_font()).map(func(glyph: Dictionary) -> int: return glyph["index"])
	assert_eq(drawn.call("L'âme n'a rien, d'or."), drawn.call("L’âme n’a rien, d’or."), "an apostrophe")
	assert_eq(drawn.call("Write 'whole'. ('one')"), drawn.call("Write ‘whole’. (‘one’)"), "a word quoted")
	assert_eq(drawn.call("\"Let her. 'It's kinder.'\""), drawn.call("“Let her. ‘It’s kinder.’”"), "a quote in a quote")


func test_an_arrow_comes_from_the_pixel_face() -> void:
	var pixel: Array[RID] = []
	pixel.assign((load("res://assets/fonts/PixeloidSans.ttf") as Font).get_rids())
	assert_eq(_glyphs("↑", UiStyle.body_font()).size(), 1, "shaped")
	for glyph in _glyphs("↑", UiStyle.body_font()):
		assert_has(pixel, glyph["font_rid"])
	for glyph in _glyphs("↑", UiStyle.bold_font()):
		assert_has(UiStyle.pixel_font().get_rids(), glyph["font_rid"])


func test_the_pixel_face_keeps_its_own_pixels() -> void:
	assert_eq(UiStyle.pixel_font().fixed_size, UiStyle.BODY_PX)
	assert_eq(UiStyle.pixel_font().antialiasing, TextServer.FONT_ANTIALIASING_NONE)
