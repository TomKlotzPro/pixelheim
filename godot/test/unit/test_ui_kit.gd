extends GutTest
## GegX's UI kit in UiStyle (PIX-385): each piece ui_kit.json names keeps its
## nine slices inside its art, and the builders wear the kit's pieces, at
## scale 1.

func _pieces() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(UiStyle.KIT))["pieces"]


## The art of `piece`, as the kit installs it.
func _art(piece: String) -> Texture2D:
	return load(UiStyle.KIT_ART + String(_pieces()[piece]["file"]))


## Every builder that may wear the kit, by the piece it wears then.
func _built() -> Dictionary:
	var shown := {
		"window": UiStyle.window(16),
		"panel": UiStyle.window(8),
		"button": UiStyle.plank(false),
		"button_hover": UiStyle.plank(true),
		"button_disabled": UiStyle.plank(false, 6, true),
		"tab": UiStyle.tab(false),
		"tab_selected": UiStyle.tab(true),
		"slot": UiStyle.slot(),
	}
	for colourway: String in ["ready", "spent", "focus", "fine", "epic"]:
		shown["slot_" + colourway] = UiStyle.slot(colourway)
	# A roomy card is a window; a page is too.
	shown["box"] = UiStyle.box(UiStyle.CARD, UiStyle.RIM, 16)
	var page: Panel = autofree(UiStyle.page(Rect2(0, 0, 100, 100)))
	shown["page"] = page.get_theme_stylebox("panel")
	return shown


func test_every_piece_keeps_its_slices_inside_its_art() -> void:
	var pieces := _pieces()
	for name: String in pieces:
		var piece: Dictionary = pieces[name]
		for key: String in ["margins", "content"]:
			assert_eq((piece[key] as Array).size(), 4, "%s: %s left, top, right, bottom" % [name, key])
		assert_true(piece["axis"] in ["tile", "stretch"], "%s: tile or stretch" % name)
	for name: String in pieces:
		var m: Array = pieces[name]["margins"]
		var size := _art(name).get_size()
		assert_lt(m[0] + m[2], size.x, "%s: its left and right slices leave a middle" % name)
		assert_lt(m[1] + m[3], size.y, "%s: its top and bottom slices leave a middle" % name)


func test_the_builders_wear_the_kit() -> void:
	var built := _built()
	for name: String in built:
		var piece := "window" if name in ["box", "page"] else name
		assert_eq((built[name] as StyleBoxTexture).texture, _art(piece), "%s wears the kit's %s" % [name, piece])
	assert_eq(UiStyle.bar_frame().texture, _art("bar_frame"))
	# At scale 1: the manifest's margins as they are, not doubled.
	var window := UiStyle.window(16)
	assert_eq(window.texture_margin_left, float(_pieces()["window"]["margins"][0]))
	assert_eq(window.content_margin_left, float(_pieces()["window"]["content"][0]), "the words keep off the frame")
	assert_eq(UiStyle.window(30).content_margin_left, 30.0, "a roomier padding wins")
	var button: Button = autofree(UiStyle.button("Go", func() -> void: pass))
	for pair: Array in [["normal", "button"], ["hover", "button_hover"], ["pressed", "button_pressed"], ["disabled", "button_disabled"]]:
		assert_eq((button.get_theme_stylebox(pair[0]) as StyleBoxTexture).texture, _art(pair[1]), pair[0])
	assert_eq(button.get_theme_color("font_color"), UiStyle.INK, "ink on the kit's page-faced plank")
	UiStyle.focus(button)
	assert_eq((button.get_theme_stylebox("normal") as StyleBoxTexture).texture, _art("button_chosen"), "the chosen one")
	assert_eq(button.get_theme_color("font_color"), UiStyle.LAMP)
	UiStyle.tab_button(button, false)
	assert_eq((button.get_theme_stylebox("normal") as StyleBoxTexture).texture, _art("tab"), "a tab")
	assert_eq((button.get_theme_stylebox("hover") as StyleBoxTexture).texture, _art("tab_selected"), "lit under the mouse")


## The boss bar's strips stand inside the kit's frame, not over it.
func test_the_boss_bar_fills_inside_its_frame() -> void:
	var bar: Control = add_child_autofree(preload("res://scripts/boss_bar.gd").new())
	var frame: Panel = bar.fill.get_parent()
	var style := frame.get_theme_stylebox("panel") as StyleBoxTexture
	assert_eq(style.texture, _art("bar_frame"))
	var inside := Rect2(Vector2(style.content_margin_left, style.content_margin_top), frame.custom_minimum_size - style.get_minimum_size())
	for strip: Control in [bar.fill, bar.ghost]:
		assert_true(inside.encloses(Rect2(strip.position, strip.size)), "%s inside %s" % [Rect2(strip.position, strip.size), inside])
	for notch: Control in bar.notches:
		assert_true(inside.encloses(Rect2(notch.position, notch.size)), "a notch inside")


## PIX-395: a keyed plank's cap stands inside the kit's face (22 px between
## its trims, a row under the content box's top, which is trim), not over
## its frame; the plank stays PLANK tall. The cap is the face's height
## (PIX-576: an accent over a capital needs its 22).
func test_a_keyed_planks_cap_fits_inside_the_kits_face() -> void:
	var button: Button = add_child_autofree(UiStyle.button("Continue", func() -> void: pass, "Esc"))
	await wait_process_frames(1)
	assert_eq(button.size.y, float(UiStyle.PLANK))
	var frame := button.get_theme_stylebox("normal") as StyleBoxTexture
	var face := Rect2(frame.content_margin_left, frame.content_margin_top + 1, button.size.x - frame.content_margin_left - frame.content_margin_right, UiStyle.PLANK - frame.content_margin_top - frame.content_margin_bottom)
	var cap: Keycap = button.get_node("keyed").get_child(0)
	for pressed: bool in [false, true]:
		var style := UiStyle.keycap_style(pressed, true, UiStyle.UI_SCALE, cap.slim)
		var drawn := Rect2(cap.get_parent().position + cap.position, cap.size).grow_individual(style.expand_margin_left, style.expand_margin_top, style.expand_margin_right, style.expand_margin_bottom)
		assert_true(face.encloses(drawn), "pressed %s: the cap %s inside the face %s" % [pressed, drawn, face])
	# Held down, the kit's face drops a row and the cap with it (PIX-576):
	# left where it stood, its outline was on the pressed plank's trim.
	button.toggle_mode = true
	button.set_pressed_no_signal(true)
	await wait_process_frames(2)
	var held := button.get_theme_stylebox("pressed") as StyleBoxTexture
	var sunk := Rect2(held.content_margin_left, held.content_margin_top + 1, button.size.x - held.content_margin_left - held.content_margin_right, UiStyle.PLANK - held.content_margin_top - held.content_margin_bottom)
	assert_eq(sunk.position.y, face.position.y + 1, "the pressed face is a row down")
	var row: Control = cap.get_parent()
	for pressed: bool in [false, true]:
		var style := UiStyle.keycap_style(pressed, true, UiStyle.UI_SCALE, cap.slim)
		var drawn := Rect2(row.position + cap.position, cap.size).grow_individual(style.expand_margin_left, style.expand_margin_top, style.expand_margin_right, style.expand_margin_bottom)
		assert_true(sunk.encloses(drawn), "held, cap pressed %s: the cap %s inside the pressed face %s" % [pressed, drawn, sunk])



## PIX-576: « Échap » on a keyed plank's slim cap stood a pixel out of it,
## the É's accent over its top outline and the p's foot under its bottom
## one ("Esc" has neither): its 22 px of ink have no room in the kit's 22 px
## face. A slim cap reads in capitals, so every named key's French is
## inside the cap's outline, up and pressed, and the plank is no taller.
func test_a_slim_cap_holds_a_named_keys_french() -> void:
	Text.apply("fr")
	for key: String in Controls.NAMED:
		var button: Button = add_child_autofree(UiStyle.button("Garder", func() -> void: pass, key))
		await wait_process_frames(1)
		assert_eq(button.size.y, float(UiStyle.PLANK))
		var cap: Keycap = button.get_node("keyed").get_child(0)
		assert_eq(cap.label.text, Controls.named(key).to_upper(), "in capitals: no foot under the line")
		var font := cap.label.get_theme_font("font")
		var size := cap.label.get_theme_font_size("font_size")
		var ink := Ink.of_text(cap.label.text, font, size)
		for pressed: bool in [false, true]:
			var style := UiStyle.keycap_style(pressed, true, UiStyle.UI_SCALE, true)
			# The label's line, centred in the cap's content box.
			var box := cap.size.y - style.content_margin_top - style.content_margin_bottom
			var top := style.content_margin_top + (box - cap.label.get_line_height()) / 2.0
			# Inside the outline the style draws (a pixel, on the kit's grid).
			# Pressed, its top comes down one.
			var inside := Vector2(-style.expand_margin_top + (2.0 if pressed else 1.0), cap.size.y + style.expand_margin_bottom - 1.0)
			assert_gte(top + ink.position.y, inside.x, "%s pressed %s: its top under the cap's outline" % [cap.label.text, pressed])
			assert_lte(top + ink.end.y, inside.y, "%s pressed %s: its foot over the cap's outline" % [cap.label.text, pressed])
	Text.apply("en")
