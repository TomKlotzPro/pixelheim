extends GutTest
## The title: a painting that lives (TitlePicture), with no world behind it.
## Its layers as they were agreed with whoever paints them, the evening that
## falls on it and the first second it shares with the loading picture; its
## words, which stay in their boxes; the village New Game's opening is
## played in while the hero in hand waits aside; and the launch's entrance
## (PIX-392): the name struck, the menu last, any key skipping it.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var _reduce_motion: bool


func before_each() -> void:
	_reduce_motion = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = false


func after_each() -> void:
	GameState.settings.reduce_motion = _reduce_motion
	GameState.unstage()
	get_tree().paused = false
	# The title starts its music: it mustn't play on past the tests.
	Sound.stop_all()


func _painted(name: String) -> Image:
	return (load(TitlePicture.DIR + name + ".png") as Texture2D).get_image()


func _picture(seconds := 0.0) -> TitlePicture:
	var picture := TitlePicture.new()
	picture.seconds = seconds
	add_child_autofree(picture)
	return picture


func test_the_layers_are_there_at_their_size() -> void:
	for name: String in TitlePicture.LAYERS + ["perch"]:
		var wide := 840 if TitlePicture.CLOUDS.has(name) else TitlePicture.SIZE.x
		assert_eq(_painted(name).get_size(), Vector2i(wide, TitlePicture.SIZE.y), name)
	var frames: Dictionary = _picture().places["frames"]
	for name: String in frames:
		assert_eq(_painted(name).get_width() % int(frames[name]), 0, "%s: its frames as wide as each other" % name)


## A pixel says its column of hours.png: none past the last, and none half
## see-through, which would show whatever hour lies under it.
func test_every_colour_has_its_column() -> void:
	var hours := _painted("hours")
	assert_eq(hours.get_height(), TitlePicture.HOURS.size() * 3, "a row an hour: the land as it is, in autumn, under snow")
	var keys := {}
	for x in hours.get_width():
		keys[hours.get_pixel(x, 0)] = true
	assert_eq(keys.size(), hours.get_width(), "each colour once in the first row, the key")
	for name: String in TitlePicture.LAYERS + ["perch", "courier", "cat", "letter", "dragon"]:
		var image := _painted(name)
		var lost := 0
		for y in image.get_height():
			for x in image.get_width():
				var pixel := image.get_pixel(x, y)
				if pixel.a8 not in [0, 255] or (pixel.a8 == 255 and pixel.r8 >= hours.get_width()):
					lost += 1
		assert_eq(lost, 0, name)


func test_the_evening_falls_once_and_the_night_stays() -> void:
	assert_eq(TitlePicture.hour_at(0.0), float(TitlePicture.GOLDEN))
	assert_eq(TitlePicture.hour_at(TitlePicture.DUSK_S), float(TitlePicture.DUSK))
	assert_eq(TitlePicture.hour_at(TitlePicture.DUSK_S + TitlePicture.NIGHT_S), float(TitlePicture.NIGHT))
	assert_eq(TitlePicture.hour_at(9999.0), float(TitlePicture.NIGHT))
	var picture := _picture()
	var last := 0
	for second in range(0, 120, 5):
		picture.seconds = second
		assert_gte(picture.lit(), last, "none goes out")
		last = picture.lit()
	assert_eq(last, picture.places["lamps"].size(), "every lamp lit by the night")


## The loading picture is this one with nothing moved (tools/splash.py): what
## moves sets off from there, and only by whole pixels.
func test_it_sets_off_from_the_loading_picture() -> void:
	var picture := _picture()
	assert_eq(picture.lit(), 0)
	for name: String in picture.layers:
		assert_eq(picture.layers[name].position, Vector2.ZERO, name)
		assert_eq(picture.layers[name].region_rect.position, Vector2.ZERO, name)
	assert_eq([picture.courier.frame, picture.cat.frame, picture.letter.visible, picture.dragon.visible], [0, 0, false, false])
	ShaderWarm.warming = true
	picture._process(1.0)
	ShaderWarm.warming = false
	assert_eq(picture.seconds, 0.0, "not while that one hides it")
	for i in 700:
		picture._process(1.0)
	assert_almost_eq(picture.seconds, 700 * TitleScreen.STEP_S, 0.01, "a long frame moves it a step")
	for name: String in picture.layers:
		assert_eq(picture.layers[name].position, Vector2.ZERO, "%s where it was painted" % name)


func test_reduce_motion_holds_it() -> void:
	GameState.settings.reduce_motion = true
	var picture := _picture()
	for i in 40:
		picture._process(0.05)
	assert_eq(picture.seconds, 0.0)


## The longest name, French, Large text, and each word the title may have to
## say: the planks and the note hold them, on the screen and clear of the
## version at its foot.
func test_no_word_leaves_its_box() -> void:
	var was := {"locale": TranslationServer.get_locale(), "large": GameState.settings.large_text, "standing": GameState.standing_in, "name": GameState.hero.hero_name}
	GameState.standing_in = false
	GameState.hero.hero_name = "W".repeat(16)
	for locale: String in ["en", "fr"]:
		TranslationServer.set_locale(locale)
		for large: bool in [false, true]:
			GameState.settings.large_text = large
			var title := _launch(true)
			for plank: Button in title.planks:
				assert_lte(plank.get_combined_minimum_size().x, TitleScreen.PLANK_WIDTH, "%s: %s" % [locale, plank.text])
			for words: String in [
				"Every slot holds a save. Delete one in Saves to start a new hero.",
				"This browser window won't keep your saves (a private window?). Your hero lasts only while it's open.",
				"%s %s" % [SavesScreen.last_room("W".repeat(16)), Text.t("New Game again to go on.")],
				Text.t("You deleted %s. Saves can bring them back, until another hero takes slot %d.") % ["W".repeat(16), 1],
			]:
				title._say("full", words)
				assert_lte(title.slip.get_rect().end.y, title.footer.position.y, "%s, large %s: %s" % [locale, large, words])
			title.close()
	TranslationServer.set_locale(was["locale"])
	GameState.settings.large_text = was["large"]
	GameState.standing_in = was["standing"]
	GameState.hero.hero_name = was["name"]


func test_continue_names_the_hero_in_hand() -> void:
	var standing_in := GameState.standing_in
	GameState.standing_in = false
	var held: Dictionary = GameState.to_dict()["hero"]
	GameState.stage_opening()
	var title := _launch(true)
	GameState.standing_in = standing_in
	assert_string_contains(title.options[0]["label"], String(held["name"]), "not the stand-in the opening is played with")


func test_the_openings_village_stands_in_while_the_hero_waits_aside() -> void:
	var state: Node = autofree(GameStateScript.new())
	state.new_game("Hrafna")
	state.pack.gold = 777
	state.settlement.town_tier = 1
	state.world.steps = 4321.0
	state.hero.level = 7
	var held: Dictionary = state.to_dict()
	assert_same(state.hero_in_hand(), state.hero, "the sections' own, off the opening")
	assert_same(state.pack_in_hand(), state.pack)
	state.stage_opening()
	assert_true(state.staged())
	assert_eq(state.hero_in_hand().hero_name, "Hrafna", "whoever says the hero reads the one kept aside")
	assert_eq(state.hero_in_hand().level, 7)
	assert_eq(state.hero_in_hand().hp, int(held["hero"]["hp"]))
	assert_eq(state.pack_in_hand().gold, 777)
	assert_eq(state.hero.level, 1, "never the stand-in")
	assert_eq(state.settlement.town_tier, Town.MAX_TIER, "the City")
	assert_eq(state.settlement.projects.size(), Town.projects_through(Town.MAX_TIER).size(), "everything built")
	assert_eq(state.world.map_id, "town")
	assert_eq(state.progression.prologue, Prologue.DONE, "no Night of Ash in it")
	assert_false(Lights.carried(state.pack.items), "no lantern's light in the scene")
	assert_ne(state.hero.hero_name, "Hrafna", "a stand-in's")
	assert_eq(state.to_dict(), held, "a save still holds the hero in hand")
	assert_false(state.dirty, "nothing of theirs changed")
	# Staged again (New Game asked for a second time).
	state.stage_opening()
	assert_eq(state.to_dict(), held, "the hero in hand still, not the stand-in")
	state.unstage()
	assert_false(state.staged())
	assert_eq(state.hero.hero_name, "Hrafna", "back as they were")
	assert_eq(state.pack.gold, 777)
	assert_eq(state.settlement.town_tier, 1)
	assert_eq(state.world.steps, 4321.0)
	assert_eq(state.to_dict(), held)


func test_another_hero_applied_ends_the_staging() -> void:
	var state: Node = autofree(GameStateScript.new())
	state.new_game("Hrafna")
	state.stage_opening()
	state.new_game("Sigrun")
	assert_false(state.staged(), "a new hero is the hero in hand")
	assert_eq(state.to_dict()["hero"]["name"], "Sigrun")
	state.unstage()
	assert_eq(state.hero.hero_name, "Sigrun", "nothing to bring back")


## The entrance's beats (PIX-392): in order and short, the menu last.
func test_the_entrance_keeps_its_beats() -> void:
	var last := -1.0
	for beat: Array in TitleEntrance.BEATS:
		assert_gt(float(beat[0]), last, "%s after the beat before it" % beat[1])
		last = beat[0]
	assert_eq(TitleEntrance.beat_at(0.0), "rise")
	assert_eq(TitleEntrance.beat_at(TitleEntrance.STRIKE_S), "strike")
	assert_eq(TitleEntrance.beat_at(TitleEntrance.END_S), "settled")
	assert_between(TitleEntrance.END_S, 2.0, 5.0, "short: the menu is what a launch is for")
	assert_gt(TitleEntrance.MENU.x, TitleEntrance.STRIKE_S, "the menu last")


func _launch(still: bool) -> TitleScreen:
	GameState.settings.reduce_motion = still
	TitleScreen._risen = false
	var title := TitleScreen.new()
	add_child_autofree(title)
	return title


## A launch starts on the loading picture, the name where the picture has
## it and the menu to come; a key goes straight to the settled title and
## does nothing else.
func test_a_key_skips_the_entrance_and_only_that() -> void:
	var title := _launch(false)
	var entrance: TitleEntrance = title.entrance
	assert_not_null(entrance, "a launch plays its entrance")
	assert_eq(title.beat(), "rise")
	assert_true(title.logo.visible, "the name under the picture's own")
	assert_eq(title.heat.modulate.a, 0.0, "not struck yet")
	for plank: Button in title.planks:
		assert_eq(plank.modulate.a, 0.0, "the menu comes last")
	entrance.hold(TitleEntrance.STRIKE_S + 0.1)
	assert_eq(title.beat(), "strike")
	assert_gt(title.heat.modulate.a, 0.8, "white hot")
	var key := InputEventKey.new()
	key.keycode = KEY_E
	key.pressed = true
	var command: Callable = title._command(key)
	assert_true(command.is_valid(), "the key is the entrance's")
	command.call()
	assert_null(title.entrance, "settled at once")
	assert_eq(title.beat(), "settled")
	assert_eq(title.get_children().filter(func(node: Node) -> bool: return node is Cutscene).size(), 0, "E did not start a new game")
	_assert_settled(title)


## A pad's button skips it as a key does, and starts nothing.
func test_a_pad_button_skips_the_entrance_and_only_that() -> void:
	var title := _launch(false)
	title.entrance.hold(TitleEntrance.STRIKE_S + 0.1)
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_A
	button.pressed = true
	var command: Callable = title._command(button)
	assert_true(command.is_valid(), "the button is the entrance's")
	command.call()
	assert_null(title.entrance, "settled at once")
	assert_eq(title.get_children().filter(func(node: Node) -> bool: return node is Cutscene).size(), 0, "A did not start a new game")
	_assert_settled(title)


## A click anywhere skips it too, through the catcher over the planks, and
## takes none of them.
func test_a_click_skips_the_entrance_and_only_that() -> void:
	var title := _launch(false)
	var entrance: TitleEntrance = title.entrance
	entrance.hold(TitleEntrance.MENU.x + 0.5)
	var screens := title.get_children().filter(func(node: Node) -> bool: return node is CanvasLayer).size()
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = title.planks[0].position + Vector2(20, 20)
	entrance.catcher.gui_input.emit(click)
	assert_null(title.entrance, "settled at once")
	assert_eq(title.get_children().filter(func(node: Node) -> bool: return node is CanvasLayer).size(), screens, "no plank taken: no screen opened over the title")
	_assert_settled(title)


## The strike shakes the name, never the canvas nor the painting, and it
## comes back home.
func test_the_strike_shakes_the_name_not_the_canvas() -> void:
	var title := _launch(false)
	var entrance: TitleEntrance = title.entrance
	var home: Vector2 = title.logo.position
	var canvas: Vector2 = title.offset
	entrance.hold(TitleEntrance.STRIKE_S + 0.05)
	assert_eq(title.offset, canvas, "the canvas holds still")
	assert_ne(title.logo.position, home, "the name shakes")
	assert_lte(title.logo.position.distance_to(home), TitleEntrance.SHAKE * 1.5)
	assert_gt(entrance.flash.modulate.a, 0.0, "in a burst of light")
	entrance.skip()
	assert_eq(title.logo.position, home)


func test_the_entrance_plays_out_into_the_menu() -> void:
	var title := _launch(false)
	var entrance: TitleEntrance = title.entrance
	for i in ceili(TitleEntrance.END_S * 60.0) + 1:
		if title.entrance != null:
			entrance._process(1.0 / 60.0)
	assert_null(title.entrance, "settled once it's over")
	_assert_settled(title)


## A word about the slot in hand (PIX-303) waits under the menu with the
## version: never alone before the planks.
func test_the_line_under_the_menu_rises_in_last() -> void:
	GameState.slot_note = "The save before."
	var title := _launch(false)
	var entrance: TitleEntrance = title.entrance
	assert_eq(title.said, "slot", "a launch with something to say")
	assert_eq(title.slip.modulate.a, 0.0, "not over the picture")
	entrance.hold(TitleEntrance.MENU.x)
	assert_eq(title.slip.modulate.a, 0.0, "nor before the planks")
	entrance.skip()
	assert_eq(title.slip.modulate.a, 1.0, "under the menu once it settles")


## A long first frame (a shader's first compile) moves the entrance on a
## step at most: no beat skipped.
func test_a_long_frame_skips_no_beat() -> void:
	var title := _launch(false)
	var entrance: TitleEntrance = title.entrance
	entrance._process(0.5)
	assert_eq(entrance.t, TitleEntrance.STEP_S)
	assert_eq(title.beat(), "rise")


## Reduce motion: the chosen plank is out of the row at once.
func test_the_choice_snaps_with_reduced_motion() -> void:
	var title := _launch(true)
	title._choose(1)
	title._process(1.0 / 60.0)
	assert_eq(title.planks[1].position, title.homes[1] + Vector2(TitleScreen.PULL, 0), "pulled out at once")
	assert_eq(title.planks[0].position, title.homes[0], "the last choice back at once")


## A plank the mouse rests on goes plain once the keys choose another: one
## plank lit, the chosen one.
func test_only_the_chosen_plank_is_lit_under_the_mouse() -> void:
	var title := _launch(true)
	title._choose(1)
	var resting: Button = title.planks[0]
	assert_eq(resting.get_theme_stylebox("hover"), resting.get_theme_stylebox("normal"), "plain under the mouse")
	assert_eq(resting.get_theme_color("font_hover_color"), UiStyle.plank_ink(false))
	var chosen: Button = title.planks[1]
	assert_eq(chosen.get_theme_color("font_hover_color"), UiStyle.plank_ink(true), "the choice lit")


func test_no_entrance_with_reduced_motion_nor_back_from_the_saves() -> void:
	var still := _launch(true)
	assert_null(still.entrance, "Reduce motion: straight to the title")
	_assert_settled(still)
	GameState.settings.reduce_motion = false
	var again := TitleScreen.new()
	add_child_autofree(again)
	assert_null(again.entrance, "once a launch")


func _assert_settled(title: TitleScreen) -> void:
	assert_true(title.logo.visible, "the name")
	assert_eq(title.heat.modulate.a, 0.0, "cooled to gold")
	for plank: Button in title.planks:
		assert_eq(plank.modulate.a, 1.0, "the menu up")
	assert_eq(title.planks[title.selected].position, title.homes[title.selected] + Vector2(TitleScreen.PULL, 0), "the chosen plank pulled out")
