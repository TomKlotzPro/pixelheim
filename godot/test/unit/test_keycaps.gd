extends GutTest
## Keycaps that look like keys (PIX-193): every key the game names is drawn
## by UiStyle as a raised cap, pairs side by side, alternatives with a slash,
## the arrows as their glyphs; a cap dips when its key is pressed.

## The names a footer may give a key: one letter or digit, or one of these.
const NAMED := ["Esc", "Enter", "Space", "Tab", "Shift", "PgUp", "PgDn", "Arrows", "Up", "Down", "Left", "Right", "1-6"]


func _caps(row: Control) -> Array:
	return row.get_children().filter(func(node: Node) -> bool: return node is Keycap).map(
		func(cap: Keycap) -> String: return cap.label.text)


func test_a_pair_sits_side_by_side_and_alternatives_take_a_slash() -> void:
	assert_eq(_caps(autofree(UiStyle.keys("W/S"))), ["W", "S"])
	var either: HBoxContainer = autofree(UiStyle.keys("I / Esc"))
	assert_eq(_caps(either), ["I", "Esc"])
	assert_eq((either.get_child(1) as Label).text, "/")
	assert_eq(_caps(autofree(UiStyle.keys("Up/Down"))), ["↑", "↓"])
	assert_eq(_caps(autofree(UiStyle.keys("Arrows"))), ["←", "↑", "↓", "→"])


func test_a_footer_draws_every_key_as_a_cap() -> void:
	var footer: HBoxContainer = autofree(UiStyle.footer("A/D  tabs      E  equip / use      I / Esc  close", Vector2.ZERO))
	var caps: Array = []
	for row in footer.get_children():
		if row is HBoxContainer:
			caps.append_array(_caps(row))
	assert_eq(caps, ["A", "D", "E", "I", "Esc"])


func test_every_footer_names_its_keys_the_same_way() -> void:
	# Wherever a script writes one: a key's name, two spaces, what it does.
	var literal := RegEx.create_from_string('"([^"\\n]*(?:\\{key:\\w+\\}|Esc|Enter|Space)  [^"\\n]+)"')
	var checked := 0
	for file in DirAccess.get_files_at("res://scripts"):
		if not file.ends_with(".gd"):
			continue
		var source := FileAccess.get_file_as_string("res://scripts/" + file)
		for found in literal.search_all(source):
			for command in RegEx.create_from_string(" {4,}").sub(found.get_string(1).strip_edges(), "\t", true).split("\t"):
				var cut := command.find("  ")
				if cut <= 0:
					continue
				for choice in command.substr(0, cut).split(" / "):
					for key in choice.strip_edges().split("/"):
						assert_true(key.length() == 1 or key in NAMED or key.begins_with("{key:"), "%s: a key named %s" % [file, key])
						checked += 1
	assert_gt(checked, 40, "the footers were read")


func test_a_cap_dips_when_its_key_is_pressed() -> void:
	var cap: Keycap = autofree(UiStyle.keycap("Esc"))
	add_child(cap)
	var up := cap.get_theme_stylebox("panel").content_margin_top
	var press := InputEventKey.new()
	press.keycode = KEY_ESCAPE
	press.pressed = true
	cap._input(press)
	assert_gt(cap.get_theme_stylebox("panel").content_margin_top, up, "the face drops")
	cap._process(1.0)
	assert_eq(cap.get_theme_stylebox("panel").content_margin_top, up, "and comes back up")
	var other := InputEventKey.new()
	other.keycode = KEY_E
	other.pressed = true
	cap._input(other)
	assert_eq(cap.get_theme_stylebox("panel").content_margin_top, up, "another key leaves it be")


func test_a_rebound_key_relabels_its_cap() -> void:
	var cap: Keycap = autofree(UiStyle.keycap("E"))
	UiStyle.keycap_text(cap, "F")
	assert_eq(cap.label.text, "F")
	assert_true("F" in cap.keys)


## A cap's letter is pixel art like the cap round it (PIX-533): Alegreya is
## the words', and has no arrows.
func test_a_caps_letter_is_in_the_pixel_face() -> void:
	var cap: Keycap = autofree(UiStyle.keycap("↑"))
	assert_eq(cap.label.get_theme_font("font"), UiStyle.pixel_font())
	assert_eq(cap.label.get_theme_font_size("font_size"), UiStyle.BODY_PX * UiStyle.UI_SCALE, "at 2x")


## The tag in the world is the HUD's own key, in its hand and at its scale: a
## letter or a word, its point under the middle, whole pixels on the screen.
func test_the_worlds_tag_widens_to_a_word_and_keeps_its_point_in_the_middle() -> void:
	var tag: PromptTag = autofree(PromptTag.new())
	tag.show_key("E")
	var one := tag.size
	assert_almost_eq(one.x * CameraRig.ZOOM, PromptTag.WIDE, 0.01, "a letter's")
	tag.show_key("Espace")
	assert_gt(tag.size.x, one.x, "a word's")
	assert_eq(tag.size.y, one.y)
	var wide := roundi(tag.size.x * CameraRig.ZOOM)
	assert_eq((wide - int(PromptTag.POINT.x)) % 4, 0, "its point on the art's own pixels")
	tag.show_key("↑")
	assert_eq(tag._face(), UiStyle.pixel_font(), "an arrow, which the titles' face lacks")
