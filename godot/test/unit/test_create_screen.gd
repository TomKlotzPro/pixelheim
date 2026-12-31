extends GutTest
## Hero creation, the book's first page (FirstPage): the name is written by
## the quill, a class is circled, the first night is played or skipped and
## the ribbon begins. The right page turns from the trade to the looks, which
## the hero keeps in play. The first night reads as a setting (PIX-228), apart
## from Begin, flipped by the arrows once Tab or the pad's Y leads there, by a
## click on its words or on the sky. The pad reaches every control, and the
## keys on screen are the device's. The hero is shown as they start (PIX-391).

const Words := preload("res://test/book_words.gd")

var screen: CreateScreen


func before_each() -> void:
	Controls.apply({})


func after_each() -> void:
	if is_instance_valid(screen):
		screen.close()
	screen = null
	Controls.pad = false
	Text.apply("en")
	# What a redraw cleared, and the screen itself, go at the frame's end.
	await get_tree().process_frame


func _open() -> CreateScreen:
	screen = CreateScreen.new()
	add_child(screen)
	return screen


func _shown(choice: Control) -> Color:
	return (choice.get_child(0) as Label).get_theme_color("font_color")


func _pad(button: JoyButton) -> InputEventJoypadButton:
	var press := InputEventJoypadButton.new()
	press.button_index = button
	press.pressed = true
	return press


func _key(code: Key, echo := false) -> InputEventKey:
	var press := InputEventKey.new()
	press.keycode = code
	press.pressed = true
	press.echo = echo
	return press


func _click() -> InputEventMouseButton:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	return click


func _caps(root: Node) -> Array[String]:
	var out: Array[String] = []
	for node in root.find_children("*", "", true, false):
		if node is Keycap and not node.is_queued_for_deletion() and not node.get_parent().get_parent().is_queued_for_deletion():
			out.append((node as Keycap).label.text)
	return out


func _labels(root: Node) -> Array[String]:
	var out: Array[String] = []
	for node in root.find_children("*", "Label", true, false):
		out.append((node as Label).text)
	return out


## Everything the card says, its lines run together.
func _card() -> String:
	return " ".join(_labels(screen.details))


func test_the_first_night_is_a_setting_with_its_state_marked() -> void:
	_open()
	assert_true(screen.play_night, "a new hero plays the first night unless told otherwise")
	assert_eq((screen.night_play.get_child(0) as Label).text, "the first night (tutorial)")
	assert_eq((screen.night_skip.get_child(0) as Label).text, "skip to the morning")
	assert_eq(_shown(screen.night_play), UiStyle.LAMP, "the state in force is marked")
	assert_eq(_shown(screen.night_skip), UiStyle.FADED)
	assert_true(screen._skies[true].visible, "the village burns behind the hero")
	assert_false(screen._skies[false].visible)
	assert_string_contains(screen.night_play.tooltip_text, "A guided first night", "what it is, for a mouse that asks")


## Tab and the pad's Y go from the trade to the looks to the first night, and
## round; the arrows act where they lead.
func test_tab_and_the_pads_y_go_round_and_the_arrows_act_there() -> void:
	_open()
	assert_eq([screen.in_hand, screen.leaf], ["trade", "trade"])
	screen._command(_key(KEY_TAB)).call()
	assert_eq([screen.in_hand, screen.leaf], ["looks", "looks"], "Tab turns to the looks")
	assert_eq(screen.rows.size(), 0, "in the place of the seven")
	screen._command(_pad(JOY_BUTTON_Y)).call()
	assert_eq([screen.in_hand, screen.leaf], ["night", "looks"], "then the first night, the page as it was")
	screen._command(_key(KEY_LEFT)).call()
	assert_false(screen.play_night, "an arrow skips it")
	assert_eq(_shown(screen.night_skip), UiStyle.LAMP, "and the mark moves")
	screen._command(_pad(JOY_BUTTON_DPAD_DOWN)).call()
	assert_true(screen.play_night, "another plays it")
	screen._command(_key(KEY_TAB)).call()
	assert_eq([screen.in_hand, screen.leaf], ["trade", "trade"], "and round")
	var back := _key(KEY_TAB)
	back.shift_pressed = true
	screen._command(back).call()
	assert_eq(screen.in_hand, "night", "with Shift, back")


func test_a_click_flips_the_first_night() -> void:
	_open()
	screen.night_skip.gui_input.emit(_click())
	assert_false(screen.play_night, "a click on the morning skips it")
	screen.night_skip.gui_input.emit(_click())
	assert_false(screen.play_night, "a state is chosen, not toggled, by the mouse")
	screen.night_play.gui_input.emit(_click())
	assert_true(screen.play_night)


## Night turns to morning, one sky through the other, and is still with
## Reduce motion.
func test_the_sky_turns_and_is_still_with_reduce_motion() -> void:
	var before: bool = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = false
	_open()
	screen._toggle_night()
	assert_true(screen._skies[false].visible and screen._skies[true].visible, "both while it turns")
	await get_tree().create_timer(FirstPage.TURN_S + 0.1).timeout
	assert_false(screen._skies[true].visible, "then the morning alone")
	assert_eq(screen._skies[false].modulate.a, 1.0)
	screen._toggle_night()
	screen._toggle_night()
	await get_tree().create_timer(FirstPage.TURN_S + 0.1).timeout
	assert_false(screen._skies[true].visible, "turned back halfway, it ends on the one in force")
	assert_true(screen._skies[false].visible)
	var rests := screen.pet.position
	screen._pick_role(3)
	assert_ne(screen.pet.position, rests, "the animal runs from the list")
	await get_tree().create_timer(CreateScreen.RUN_S + 0.1).timeout
	assert_almost_eq(screen.pet.get_rect().get_center().x, rests.x + 25.0, 12.0, "to the hero's feet")
	GameState.settings.reduce_motion = true
	screen._toggle_night()
	assert_false(screen._skies[false].visible, "at once")
	rests = screen.pet.position
	screen._pick_role(4)
	assert_almost_eq(screen.pet.position.x, rests.x, 12.0, "already there")
	GameState.settings.reduce_motion = before


func test_begin_is_the_ribbon_and_waits_for_a_name() -> void:
	_open()
	var words := screen.begin.get_node("keyed").get_child(1) as Label
	assert_eq(words.text, "Begin the adventure")
	assert_true(screen.begin.disabled, "no name, no hero")
	screen.name_field.text = "   "
	screen.refresh()
	assert_true(screen.begin.disabled, "nor for spaces")
	screen.name_field.text = "Robin"
	screen.refresh()
	assert_false(screen.begin.disabled)


## Apart from the setting, and every press place a finger's: 44 px.
func test_what_takes_a_finger_has_room_and_stands_apart() -> void:
	for language: String in ["en", "fr"]:
		Text.apply(language)
		_open()
		await wait_process_frames(2)
		var places: Array[Control] = [screen.night_play, screen.night_skip, screen.begin]
		places.append_array(screen.rows)
		places.append_array(screen.skill_chips)
		for place in places + screen.tabs.values():
			assert_gte(place.size.y, 44.0, "%s: %s tall" % [language, _labels(place)])
			assert_gte(place.size.x, 44.0, "%s: %s wide" % [language, _labels(place)])
		for other in places.slice(0, 2) + places.slice(3):
			assert_false(other.get_global_rect().intersects(screen.begin.get_global_rect()), "%s: %s clear of Begin" % [language, _labels(other)])
		assert_false(screen.night_play.get_global_rect().intersects(screen.night_skip.get_global_rect()), language)
		screen._go("looks")
		await wait_process_frames(2)
		var looks: Array = screen.tabs.values()
		for line: Array in screen.choices.values():
			looks.append_array(line)
		assert_eq(looks.size(), 2 + 4 + 5 + 4)
		for at in looks.size():
			var room: Rect2 = looks[at].get_global_rect()
			assert_true(room.size.x >= 44.0 and room.size.y >= 44.0, "%s: %s" % [language, looks[at].tooltip_text])
			for other: Control in looks.slice(at + 1):
				assert_false(room.intersects(other.get_global_rect()), "%s: %s clear of %s" % [language, looks[at].tooltip_text, other.tooltip_text])
		screen.close()
		await get_tree().process_frame


## Each with a real click through the window: nothing drawn over it takes it.
func test_the_mouse_reaches_every_control() -> void:
	var motion: bool = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = true
	_open()
	screen.layer = 1000  # Over the runner's own panel, which takes the mouse.
	await wait_process_frames(2)
	for index in screen.rows.size():
		Words.click(screen.rows[index])
		assert_eq(screen.role_index, index, "class %d" % index)
		await wait_process_frames(1)
	for index in [2, 1, 0]:
		Words.click(screen.skill_chips[index])
		assert_eq(screen.skill_index, index, "skill %d" % index)
		await wait_process_frames(1)
	Words.click(screen.night_skip)
	assert_false(screen.play_night)
	await wait_process_frames(1)
	Words.click(screen.night_play)
	assert_true(screen.play_night)
	Words.click(screen.tabs["looks"])
	await wait_process_frames(1)
	for line: String in HeroArt.CHOICES:
		for index in range(HeroArt.CHOICES[line].size() - 1, -1, -1):
			Words.click(screen.choices[line][index])
			assert_eq(screen._kept(line), index, "%s %d" % [line, index])
			assert_true(screen.choices[line][index].get_meta("chosen"))
			await wait_process_frames(1)
	assert_eq(screen.look, {}, "the first of each is what there was")
	Words.click(screen.tabs["trade"])
	await wait_process_frames(1)
	assert_eq(screen.rows.size(), 7)
	Words.click(screen.begin)
	assert_eq(screen.sentence.text, "A hero needs a name.", "the pale ribbon says why")
	assert_true(screen.name_field.has_focus(), "and the name still takes the letters")
	GameState.settings.reduce_motion = motion


func test_the_pad_reaches_every_control() -> void:
	_open()
	screen._command(_pad(JOY_BUTTON_DPAD_DOWN)).call()
	assert_eq(screen.role_index, 1, "down picks the next role")
	screen._command(_pad(JOY_BUTTON_DPAD_UP)).call()
	assert_eq(screen.role_index, 0, "up the one before")
	screen._command(_pad(JOY_BUTTON_DPAD_RIGHT)).call()
	assert_eq(screen.skill_index, 1, "right reads the next skill")
	screen._command(_pad(JOY_BUTTON_DPAD_LEFT)).call()
	assert_eq(screen.skill_index, 0, "left the one before")
	assert_eq(screen._command(_pad(JOY_BUTTON_A)).get_method(), &"_begin", "A begins")
	var back := _pad(JOY_BUTTON_B)
	assert_false(screen._command(back).is_valid(), "B is left to go back")
	assert_true(screen._closes_on(back))


## The looks by the pad: a line up and down, what it is left and right, and
## the hero on the left page as chosen, whatever class they turn out.
func test_the_looks_are_chosen_and_worn() -> void:
	_open()
	screen._command(_pad(JOY_BUTTON_Y)).call()
	screen._command(_pad(JOY_BUTTON_DPAD_RIGHT)).call()
	assert_eq(screen.look, {"cut": "braid"}, "the first line is the hair's cut")
	screen._command(_pad(JOY_BUTTON_DPAD_DOWN)).call()
	screen._command(_pad(JOY_BUTTON_DPAD_LEFT)).call()
	assert_eq(screen.look, {"cut": "braid", "hair": "silver"}, "round from the first colour to the last")
	screen._command(_pad(JOY_BUTTON_DPAD_DOWN)).call()
	screen._command(_pad(JOY_BUTTON_DPAD_RIGHT)).call()
	screen._command(_pad(JOY_BUTTON_DPAD_DOWN)).call()
	assert_eq(screen.part, "cut", "and round to the first line")
	var chosen := {"cut": "braid", "hair": "silver", "skin": "tan"}
	assert_eq(screen.look, chosen)
	screen._command(_pad(JOY_BUTTON_DPAD_LEFT)).call()
	assert_eq(screen.look, {"hair": "silver", "skin": "tan"}, "as it was: nothing to keep")
	screen._command(_pad(JOY_BUTTON_DPAD_RIGHT)).call()
	screen._go("trade")
	screen._pick_role(3)
	assert_eq(screen.look, chosen, "another class, the same courier")
	var started: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	started.new_game("Robin", "cleric", false, screen.look)
	assert_eq(started.upkeep.hero_clad(), CreateScreen.starts_in("cleric", screen.look), "and so they start")


## A class or a skill runs on while its key is held; what decides doesn't.
func test_a_held_key_runs_the_list() -> void:
	_open()
	for step in CreateScreen.ROLES.size():
		screen._command(_key(KEY_DOWN, step > 0)).call()
	assert_eq(screen.role_index, 0, "round the seven")
	screen._command(_key(KEY_UP, true)).call()
	assert_eq(screen.role_index, 6)
	for key: Key in [KEY_TAB, KEY_ENTER, KEY_ESCAPE]:
		assert_false(screen._command(_key(key, true)).is_valid(), OS.get_keycode_string(key))
	screen._go("night")
	assert_false(screen._command(_key(KEY_LEFT, true)).is_valid(), "the night would flicker")


## The E that turns the opening's lines, given once too often, wrote an "e".
func test_a_tap_too_many_on_the_opening_is_no_letter_of_a_name() -> void:
	_open()
	await get_tree().process_frame
	var tap := _key(KEY_E)
	tap.physical_keycode = KEY_E
	tap.unicode = "e".unicode_at(0)
	get_viewport().push_input(tap)
	assert_eq(screen.name_field.text, "", "right after the opening")
	screen.opened -= CreateScreen.LATE_TAP_S
	get_viewport().push_input(tap)
	assert_eq(screen.name_field.text, "e", "half a second later, a name")


func test_the_keys_shown_are_the_devices() -> void:
	_open()
	var caps := _caps(screen)
	assert_has(caps, "Tab", "the keyboard goes on with Tab")
	assert_has(caps, "Enter")
	# Taken up while the page is open, the pad's caps take their place.
	Controls.pad = true
	screen._hands_changed()
	await wait_process_frames(1)
	caps = _caps(screen)
	assert_does_not_have(caps, "Tab", "a pad has no Tab")
	assert_has(caps, "Y", "the pad goes on with Y")
	assert_has(caps, "A", "and begins with A")
	assert_has(caps, "B")


# PIX-391: Tom - "pointless to have heroes of different colours on the start
# menu when we all start in the same skin, and the stats look ugly like that".

## The hero on the page is the hero as a new one of the class is dressed in
## play.
func test_the_hero_shown_is_the_hero_who_starts() -> void:
	_open()
	for role_id: String in screen.ROLES:
		var started: Node = autofree(preload("res://scripts/state/game_state.gd").new())
		started.new_game("Robin", role_id)
		assert_eq(HeroDoll.layers(CreateScreen.starts_in(role_id)), HeroDoll.layers(Figures.clad(role_id, started.pack.worn_items())), "%s as they start" % role_id)
	assert_eq(HeroDoll.shapes(CreateScreen.starts_in("ranger"))["weapon"], "bow", "the class's own weapon")


## Six numbers, each the short name the Stats sheet uses (PIX-571: the bars
## had a picture each and no word), itself, and its name in full in the
## tooltip.
func test_each_number_has_its_name_and_its_pencil() -> void:
	_open()
	screen._pick_role(screen.ROLES.find("warrior"))
	assert_eq(screen.cells.size(), 6, "six numbers")
	assert_eq(screen.cells[0].tooltip_text, "Health", "named in full")
	assert_eq(screen.cells[1].tooltip_text, "Energy", "a warrior's pool is energy")
	assert_true(screen.cells[2].tooltip_text.begins_with("Strength\n"), "with what it does")
	assert_eq(screen.cells.map(func(cell: Control) -> String: return _labels(cell)[0]), ["HP", "EN", "STR", "INT", "DEX", "DEF"], "each named")
	assert_eq(_labels(screen.cells[0])[1], "42", "the number")
	screen._pick_role(screen.ROLES.find("mage"))
	assert_eq(screen.cells[1].tooltip_text, "Mana", "a mage's is mana")


## A pencil is as long as the number's share of the roster's best, a pool
## against its own kind's: the most energy is a whole pencil, though a mage
## has more mana.
func test_a_pencil_is_a_share_of_the_rosters_best() -> void:
	assert_eq(CreateScreen.share("maxHp", "paladin"), 1.0)
	assert_eq(CreateScreen.share("maxMp", "mage"), 1.0)
	assert_eq(CreateScreen.share("maxMp", "rogue"), 1.0, "energy against energy")
	assert_almost_eq(CreateScreen.share("strength", "mage"), 3.0 / 9.0, 0.001)


## The three skills on the tree, the first read by default; left and right
## or a click read another, and a new class reads its first again.
func test_the_starting_skills_are_on_the_tree_and_one_is_read() -> void:
	_open()
	screen._pick_role(screen.ROLES.find("rogue"))
	var skills := Skills.craft("rogue")
	assert_eq(screen.skill_chips.size(), skills.size())
	assert_eq(screen.skill_index, 0, "the first by default")
	assert_string_contains(_card(), skills[0]["description"])
	screen._command(_key(KEY_RIGHT)).call()
	assert_eq(screen.skill_index, 1)
	assert_string_contains(_card(), skills[1]["description"], "its words on the card")
	assert_false(_card().contains(skills[0]["description"]))
	screen._command(_key(KEY_LEFT)).call()
	screen._command(_key(KEY_LEFT)).call()
	assert_eq(screen.skill_index, skills.size() - 1, "round from the first to the last")
	screen.skill_chips[1].gui_input.emit(_click())
	assert_eq(screen.skill_index, 1, "a click reads it")
	screen.rows[4].gui_input.emit(_click())
	assert_eq(screen.role_index, 4, "a click on a class circles it")
	assert_eq(screen.skill_index, 0, "a new class reads its first")
	assert_true(screen.rows[4].get_meta("chosen"))


## PIX-473: the skill read looked chosen, but the hero starts with the first
## whatever is read: the first says so, and the keys say read.
func test_the_skills_read_as_a_preview_not_a_choice() -> void:
	_open()
	screen._command(_key(KEY_RIGHT)).call()
	assert_eq(_labels(screen._names).count("start"), 1, "the first is the one they start with")
	assert_has(_labels(screen.footer), "read its skills")


## In pencil while it is only what a name could be; as big as its room lets
## it be, sixteen W too (PIX-481: they pushed the cards off the canvas).
func test_the_name_is_written_as_big_as_it_fits() -> void:
	var motion: bool = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = true  # The book lies still from the first frame.
	_open()
	assert_eq(screen.name_field.text, "")
	assert_eq(screen.name_field.max_length, 16)
	var pencil := screen.quill.position.x
	for name: String in ["R", "Robin", "Wolfram Ironhand", "WWWWWWWWWWWWWWWW"]:
		screen.name_field.text = name
		screen.name_field.caret_column = name.length()
		screen.refresh()
		await wait_process_frames(2)
		var size := screen.name_field.get_theme_font_size("font_size")
		assert_lt(screen.name_field.position.x + Book.wide(name, size, true), 215.0 * Book.PX, "%s keeps to its page" % name)
		assert_eq("\n".join(Layout.overflows(get_tree().root, Vector2(1280, 720))), "", "%s: nothing off the canvas" % name)
	assert_ne(screen.quill.position.x, pencil, "the quill goes where the next letter does")
	GameState.settings.reduce_motion = motion


## Enter on a blank name, or one Esc, left the name field taking no letters
## and saying nothing (crash hunt, 2026-11-16).
func test_a_refused_name_keeps_the_field_and_esc_closes() -> void:
	_open()
	assert_true(screen.name_field.keep_editing_on_text_submit, "a refused Enter keeps the caret")
	assert_has(screen.FIELD_KEYS, KEY_ESCAPE, "Esc is the screen's before the field swallows it")
	assert_eq(screen._key_command(_key(KEY_ESCAPE)).get_method(), &"close")


## PIX-515: "A hero needs a name." stayed up over a name typed, and a click
## on Begin with no name said nothing.
func test_the_name_warning_answers_a_click_and_goes_with_the_first_letter() -> void:
	_open()
	assert_eq(screen.sentence.text, "This book belongs to")
	screen.begin.gui_input.emit(_click())
	assert_eq(screen.sentence.text, "A hero needs a name.", "a click on the pale ribbon says why, as Enter does")
	assert_eq(screen.sentence.get_theme_color("font_color"), UiStyle.LAMP)
	screen.name_field.text = "T"
	screen.name_field.text_changed.emit("T")
	assert_eq(screen.sentence.text, "This book belongs to", "the first letter answers it")


## Every slot taken, Begin says so on a slip and makes no one.
func test_no_free_slot_is_said_on_the_slip() -> void:
	var kept: SaveSlots = GameState.slots
	GameState.slots = SaveSlots.new("res://test/fixtures/slots", true)
	_open()
	screen.name_field.text = "Robin"
	screen._begin()
	assert_string_contains(screen.status.text, "Every slot holds a hero")
	assert_true(screen._slip.visible)
	GameState.slots = kept


## No word on another, off its page or under 16 px, for each class, each
## skill read, both languages, plain and in Large reading text.
func test_no_word_stands_on_another() -> void:
	var large: bool = GameState.settings.large_text
	var out: Array[String] = []
	for language: String in ["en", "fr"]:
		Text.apply(language)
		for big: bool in [false, true]:
			GameState.settings.large_text = big
			_open()
			screen.name_field.text = "WWWWWWWWWWWWWWWW"
			screen.refresh()
			for role in CreateScreen.ROLES.size():
				screen._pick_role(role)
				for skill in 3:
					screen._pick_skill(skill)
					screen._toggle_night()
					for line in Words.crowded(screen.book):
						out.append("%s %s %s %d: %s" % [language, "large" if big else "plain", CreateScreen.ROLES[role], skill, line])
			for stop: String in ["looks", "night"]:
				screen._go(stop)
				for line in Words.crowded(screen.book):
					out.append("%s %s %s: %s" % [language, "large" if big else "plain", stop, line])
			screen.close()
			await get_tree().process_frame
	GameState.settings.large_text = large
	assert_eq(out.size(), 0, "\n".join(out.slice(0, 12)))
