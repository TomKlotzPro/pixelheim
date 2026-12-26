extends GutTest
## The courier's desk in UiStyle (tools/desk_art.py): each piece desk.json
## names keeps its nine slices inside its art, the builders wear them, and
## words read on them.

func _pieces() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(UiStyle.DESK + "desk.json"))["pieces"]


## Every builder, by the piece it wears.
func _built() -> Dictionary:
	var shown := {
		"card": UiStyle.box(UiStyle.CARD, UiStyle.RIM),
		"card_read": UiStyle.box(UiStyle.CARD, UiStyle.WOOD_DARK),
		"card_chosen": UiStyle.box(UiStyle.CARD, UiStyle.LAMP),
		"card_empty": UiStyle.box(Color(UiStyle.CARD, 0.4), UiStyle.RIM),
		"row": UiStyle.box(Color(UiStyle.CARD, 0.5), UiStyle.RIM),
		"ring": UiStyle.box(Color(UiStyle.CARD, 0), UiStyle.LAMP),
		"tooltip": UiStyle.tooltip(),
		"bar_frame": UiStyle.bar_frame(),
		"button": UiStyle.plank(false),
		"button_hover": UiStyle.plank(true),
		"button_disabled": UiStyle.plank(false, 6, true),
		"tab": UiStyle.tab(false),
		"tab_selected": UiStyle.tab(true),
		"slot": UiStyle.slot(),
	}
	for colourway: String in ["ready", "spent", "focus", "fine", "epic"]:
		shown["slot_" + colourway] = UiStyle.slot(colourway)
	return shown


func test_every_piece_keeps_its_slices_inside_its_art() -> void:
	var pieces := _pieces()
	for name: String in pieces:
		var piece: Dictionary = pieces[name]
		for key: String in ["margins", "content", "expand"]:
			assert_eq((piece[key] as Array).size(), 4, "%s: %s left, top, right, bottom" % [name, key])
	for name: String in pieces:
		var m: Array = pieces[name]["margins"]
		var size := UiStyle.desk(name).get_size()
		assert_lt(m[0] + m[2], size.x, "%s: its left and right slices leave a middle" % name)
		assert_lt(m[1] + m[3], size.y, "%s: its top and bottom slices leave a middle" % name)


func test_the_builders_wear_the_desk() -> void:
	var built := _built()
	for name: String in built:
		assert_eq((built[name] as StyleBoxTexture).texture, UiStyle.desk(name), name)
	# At scale 1: the manifest's margins as they are, not doubled.
	assert_eq(UiStyle.slot().texture_margin_left, float(_pieces()["slot"]["margins"][0]))
	var button: Button = autofree(UiStyle.button("Go", func() -> void: pass))
	for pair: Array in [["normal", "button"], ["hover", "button_hover"], ["pressed", "button_pressed"], ["disabled", "button_disabled"]]:
		assert_eq((button.get_theme_stylebox(pair[0]) as StyleBoxTexture).texture, UiStyle.desk(pair[1]), pair[0])
	assert_eq(button.get_theme_color("font_color"), UiStyle.INK, "ink on the label")
	UiStyle.focus(button)
	assert_eq((button.get_theme_stylebox("normal") as StyleBoxTexture).texture, UiStyle.desk("button_chosen"), "the chosen one")
	assert_eq((button.get_theme_stylebox("pressed") as StyleBoxTexture).texture, UiStyle.desk("button_chosen_pressed"), "a ribbon pressed too")
	assert_eq((button.get_theme_stylebox("disabled") as StyleBoxTexture).texture, UiStyle.desk("button_chosen"), "and under its white words when it can't be")
	for state: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		assert_eq(button.get_theme_color(state), UiStyle.plank_ink(true), "white on the ribbon: %s" % state)
	UiStyle.tab_button(button, false)
	assert_eq((button.get_theme_stylebox("normal") as StyleBoxTexture).texture, UiStyle.desk("tab"), "a tab")
	assert_eq((button.get_theme_stylebox("hover") as StyleBoxTexture).texture, UiStyle.desk("tab_selected"), "lit under the mouse")


## A window is a sheet of paper cut to size, as are a page and a card with a
## window's room; its words keep off its edge.
func test_a_window_is_paper_cut_to_size() -> void:
	var page: Panel = autofree(UiStyle.page(Rect2(0, 0, 100, 100)))
	for sheet: StyleBox in [UiStyle.window(16), UiStyle.box(UiStyle.CARD, UiStyle.RIM, 16), page.get_theme_stylebox("panel")]:
		assert_true(sheet is UiStyle.Sheet)
		assert_eq(sheet.content_margin_left, 22.0)
	assert_eq(UiStyle.window(8).content_margin_left, 20.0, "a small box's note")
	assert_eq(UiStyle.window(30).content_margin_left, 30.0, "a roomier padding wins")
	var paper := UiStyle.desk("paper").get_size()
	assert_true(paper.x >= 1280 and paper.y >= 720, "a sheet as large as the layout is cut, not stretched")


func _light(tone: Color) -> float:
	var linear := tone.srgb_to_linear()
	return 0.2126 * linear.r + 0.7152 * linear.g + 0.0722 * linear.b + 0.05


## Words keep 4.5 to 1 on every tone the paper is made of (a fleck isn't one),
## and on the ribbon.
func test_the_words_read_on_the_paper_and_the_ribbon() -> void:
	var tones := _tones(UiStyle.desk("paper").get_image(), Rect2i(Vector2i.ZERO, UiStyle.desk("paper").get_size()), 8)
	var counted := 0
	for tone: String in tones:
		if tones[tone] < 0.02:
			continue
		counted += 1
		for ink: Color in [UiStyle.INK, UiStyle.FADED, UiStyle.LAMP, UiStyle.FINE, UiStyle.EPIC, UiStyle.GAIN]:
			assert_gte(_light(Color(tone)) / _light(ink), 4.5, "%s on %s" % [ink.to_html(false), tone])
	assert_gt(counted, 1, "the paper is stained")
	assert_gte(_light(UiStyle.plank_ink(true)) / _light(UiStyle.LAMP), 4.5, "on the ribbon")


## What part of `room` in `art` each tone covers, every `step` pixels.
func _tones(art: Image, room: Rect2i, step := 1) -> Dictionary:
	var tones := {}
	for y in range(room.position.y, room.end.y, step):
		for x in range(room.position.x, room.end.x, step):
			var tone := art.get_pixel(x, y)
			assert_eq(tone.a, 1.0, "solid under its words")
			tones[tone.to_html(false)] = tones.get(tone.to_html(false), 0.0) + float(step * step) / room.get_area()
	return tones


## What stands over the world is solid paper or silk, so its words read
## whatever is under it, snow in the sun or a cave.
func test_the_words_read_on_what_stands_over_the_world() -> void:
	for made: Array in [
			[UiStyle.plate(), [UiStyle.INK, UiStyle.LAMP, UiStyle.FADED]], [(autofree(UiStyle.tag("1")) as Panel).get_theme_stylebox("panel"), [UiStyle.INK]],
			[UiStyle.paper_tag(), [HudDock.PRINT]], [UiStyle.title_plate(), [UiStyle.INK, UiStyle.LAMP]],
			[(autofree(UiStyle.plate_tag("Next")) as Label).get_theme_stylebox("normal"), [UiStyle.KEY_LIGHT]]]:
		var style: StyleBoxTexture = made[0]
		var art := style.texture.get_image()
		# Where its words stand, whatever length it is drawn out to.
		var across := Vector2i(ceili(style.texture_margin_left), art.get_width() - ceili(style.texture_margin_right))
		var down := Vector2i(ceili(maxf(style.content_margin_top, style.texture_margin_top)), art.get_height() - ceili(maxf(style.content_margin_bottom, style.texture_margin_bottom)))
		var tones := _tones(art, Rect2i(across.x, down.x, across.y - across.x, down.y - down.x))
		assert_false(tones.is_empty())
		for tone: String in tones:
			for ink: Color in made[1]:
				var pair := [_light(Color(tone)), _light(ink)]
				assert_gte(pair.max() / pair.min(), 4.5 if tones[tone] >= 0.02 else 1.0, "%s on %s" % [ink.to_html(false), tone])


## The boss bar's strips stand inside its glass, not over its brass.
func test_the_boss_bar_fills_inside_its_frame() -> void:
	var bar: BossBar = add_child_autofree(preload("res://scripts/boss_bar.gd").new())
	for strip: Control in [bar.tube.fill, bar.ghost] + bar.notches:
		assert_true(bar.tube.room.encloses(Rect2(strip.position, strip.size)), "%s inside %s" % [Rect2(strip.position, strip.size), bar.tube.room])
	assert_true(Rect2(Vector2.ZERO, bar.tube.size).encloses(bar.tube.room))


## A tube is cut where its level is, in whole art pixels, never empty while
## something is left in it, never past its glass.
func test_a_tubes_level() -> void:
	for told: Array in [[0.0, 0.0], [0.001, 2.0], [0.5, 90.0], [0.999, 178.0], [1.0, 180.0], [1.4, 180.0], [-1.0, 0.0]]:
		assert_eq(HudArt.Tube.level(told[0], 180.0), told[1], "at %s" % told[0])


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


## The boss's bar wears a head for every kind of foe, and a named one's own
## (tools/hud_art.py).
func test_every_kind_of_foe_has_its_head_on_the_bar() -> void:
	for kind: String in PunyArt.MONSTERS.keys() + Bestiary.named_foes().keys():
		assert_true(ResourceLoader.exists(HudArt.DIR + "foe/%s.png" % kind), kind)
