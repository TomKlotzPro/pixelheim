extends GutTest
## The loading screen (PIX-296): the title's night drawn in code
## (tools/splash.py, assets/splash.png), the desktop app's boot splash and
## the web page's picture, with the page's life in web/shell.html (PIX-517:
## the courier on the road, the lamps, the page's words in two languages,
## whose own rules tools/test_splash.py holds); no words in the markup, and
## the logo where the title draws it; a launch's title
## rises out of the picture into its entrance (PIX-392): in a build players
## get the picture is the title's own first frame (PIX-574, made at deploy),
## here the drawn stand-in, and either way it lifts off the scene with the
## name where the title draws it.

const SHELL := "res://web/shell.html"

var _reduce_motion: bool


func before_each() -> void:
	_reduce_motion = GameState.settings.reduce_motion


func after_each() -> void:
	GameState.settings.reduce_motion = _reduce_motion
	get_tree().paused = false
	Sound.stop_all()


func _picture() -> Image:
	return Image.load_from_file(ProjectSettings.globalize_path(TitleScreen.SPLASH))


func test_the_boot_splash_is_the_drawn_night() -> void:
	assert_eq(ProjectSettings.get_setting("application/boot_splash/image"), TitleScreen.SPLASH)
	assert_true(ProjectSettings.get_setting("application/boot_splash/show_image", true), "shown")
	assert_false(ProjectSettings.get_setting("application/boot_splash/use_filter", true), "in whole pixels, unsmoothed")
	assert_eq(ProjectSettings.get_setting("application/boot_splash/bg_color"), Color.BLACK, "black bars, like the game's canvas")
	var picture := _picture()
	assert_eq(Vector2(picture.get_size()) * 2.0, TitleScreen.VIEW, "the drawn stand-in: half the canvas, 2x on it (the key art made at deploy is the canvas's own size)")
	var corner := picture.get_pixel(0, 0)
	assert_lt(maxf(corner.r, maxf(corner.g, corner.b)), 0.1, "the night's top corner, darker under the vignette")


func test_the_logo_is_where_the_title_draws_it() -> void:
	# PIXELHEIM's face starts at canvas (336, 84) (title_screen.gd: the word
	# centred at LOGO_Y, 64 px a letter and 4 between): art (168, 42), its
	# lighter top first, the gold under it, nothing gold above it.
	var picture := _picture()
	var left := 168
	var top := int(TitleScreen.LOGO_Y / 2.0)
	assert_eq(picture.get_pixel(left + 1, top + 1), Color("ffe08f"), "P's top, lit")
	assert_eq(picture.get_pixel(left + 1, top + 20), Color("f2c14e"), "P's stem, gold")
	assert_ne(picture.get_pixel(left + 1, top - 1), Color("ffe08f"), "nothing above the word")
	# M, the ninth letter: its last column 34 art pixels a letter on.
	assert_eq(picture.get_pixel(left + 8 * 34 + 6 * 4 + 1, top + 1), Color("ffe08f"), "M's top right")


func test_the_web_page_is_the_games_shell() -> void:
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	assert_string_contains(presets, "html/custom_html_shell=\"%s\"" % SHELL)
	assert_string_contains(presets, "html/head_include=\"\"", "everything is in the shell")
	var page := FileAccess.get_file_as_string(SHELL)
	for placeholder: String in ["$GODOT_URL", "$GODOT_CONFIG", "$GODOT_SPLASH", "$GODOT_THREADS_ENABLED", "$GODOT_HEAD_INCLUDE", "$GODOT_PROJECT_NAME"]:
		assert_string_contains(page, placeholder)
	# The picture's life draws before the engine's script is even asked for.
	assert_lt(page.find("window.pixelheimShown"), page.find("<script src=\"$GODOT_URL\">"), "alive before the engine arrives")


func test_the_page_plays_in_one_tab_at_a_time() -> void:
	var page := FileAccess.get_file_as_string(SHELL)
	assert_string_contains(page, "navigator.locks.request('pixelheim'")
	assert_string_contains(page, "if (!navigator.locks) {", "a browser without locks plays")
	assert_eq(page.count("engine.startGame("), page.count("alone().then(() => engine.startGame("), "the game never starts without its turn")


func test_the_pages_markup_has_no_words() -> void:
	# What a player could read before the script has chosen their language:
	# the body's markup, less its scripts and its tags. The page's words are
	# the script's, English or French (PIX-517), never the markup's.
	var page := FileAccess.get_file_as_string(SHELL)
	var body := page.substr(page.find("<body>"))
	for block: String in ["<script[\\s\\S]*?</script>", "<!--[\\s\\S]*?-->", "<[^>]*>"]:
		body = RegEx.create_from_string(block).sub(body, " ", true)
	assert_null(RegEx.create_from_string("[A-Za-z]{2,}").search(body), "no words: %s" % body.strip_edges())
	assert_string_contains(page, "alt=\"\"", "the picture says nothing either")


func test_the_pages_live_points_fit_the_picture() -> void:
	var page := FileAccess.get_file_as_string(SHELL)
	var found := RegEx.create_from_string("const SCENE = (\\{.*\\});").search(page)
	assert_not_null(found, "tools/splash.py wrote the scene's points")
	var scene: Dictionary = JSON.parse_string(found.get_string(1))
	var size := Rect2(Vector2.ZERO, TitleScreen.VIEW / 2.0)
	assert_gt(scene["windows"].size(), 6, "the village's windows")
	var picture := _picture()
	for pane: Array in scene["windows"]:
		assert_true(size.encloses(Rect2(pane[0], pane[1], pane[2], pane[3])), "a window in the picture")
		assert_eq(Color(pane[5]), picture.get_pixel(int(pane[0]) + 4, int(pane[1])), "its frame is the picture's")
	for star: Array in scene["stars"]:
		assert_ne(Color(star[2]), picture.get_pixel(int(star[0]), int(star[1])), "a twinkling star shines in the picture")
	# The road the courier walks, under the houses, and its lamps (PIX-517).
	var road: Dictionary = scene["road"]
	assert_true(size.has_point(Vector2(road["from"], road["y"])) and size.has_point(Vector2(road["to"], road["y"])), "the road in the picture")
	for x: float in scene["lamps"]["xs"]:
		assert_true(size.has_point(Vector2(x, scene["lamps"]["y"])), "a lamp in the picture")
	assert_eq(scene["words"].keys(), ["en", "fr"], "the page's words, English and French")


func test_a_launch_rises_out_of_the_picture() -> void:
	GameState.settings.reduce_motion = false
	TitleScreen._risen = false
	var title := TitleScreen.new()
	add_child(title)
	# The launch's entrance (PIX-392) begins under its veil: the loading
	# picture when it is the title's own first frame (a build's key art, at
	# the canvas's size), which lifts off the scene it shows.
	assert_not_null(title.entrance, "a launch plays its entrance")
	var veil := title.entrance.veil as Control
	assert_gt(veil.get_index(), title.logo.get_index(), "over everything, the name too")
	assert_eq(veil.modulate.a, 1.0, "whole at first")
	title.entrance.hold(TitleEntrance.VEIL_S / 2.0)
	assert_between(veil.modulate.a, 0.5, 0.99, "lifting slowly")
	title.entrance.hold(TitleEntrance.VEIL_S)
	assert_almost_eq(veil.modulate.a, 0.0, 0.001, "lifted before the name is struck")
	# The repo's picture is the drawn night, half the canvas: never laid
	# over the sunlit square (its moon and mountain showed through as it
	# lifted), so a run from the repo, or a build whose key art failed,
	# rises out of the night's colour, as a phone's wider canvas does.
	var loaded: Texture2D = load(TitleScreen.SPLASH)
	if TitleScreen.key_art(loaded) and Touch.view_size(title) == Touch.DESIGN:
		assert_eq((veil as TextureRect).texture, loaded, "the loading picture over the scene")
		assert_eq(veil.size, TitleScreen.VIEW, "the canvas, as the boot splash fills it")
		assert_eq(veil.modulate, Color.WHITE, "as the loading screen showed it: nothing between the two")
	else:
		assert_eq((veil as ColorRect).color, UiStyle.NIGHT, "the night's colour")
	title.close()
	await get_tree().process_frame


func test_only_the_games_own_picture_is_the_key_art() -> void:
	assert_true(TitleScreen.key_art(ImageTexture.create_from_image(Image.create(1280, 720, false, Image.FORMAT_RGB8))), "the title's first frame, drawn at the canvas's size")
	assert_false(TitleScreen.key_art(ImageTexture.create_from_image(Image.create(640, 360, false, Image.FORMAT_RGB8))), "tools/splash.py's stand-in")
	assert_false(TitleScreen.key_art(null), "no picture")
	assert_false(TitleScreen.key_art(load(TitleScreen.SPLASH)), "the repo holds the stand-in, never the key art")
	# Back from the saves: the night's colour, not the loading screen again.
	var again := TitleScreen.new()
	add_child(again)
	assert_null(again.entrance, "the entrance plays once a launch")
	var night := again.get_children().filter(func(child: Node) -> bool: return child is ColorRect and (child as ColorRect).color == UiStyle.NIGHT)
	assert_eq(night.size(), 1, "the night's colour")
	assert_true(again.get_children().all(func(child: Node) -> bool: return not (child is TextureRect and (child as TextureRect).texture != null and (child as TextureRect).texture.resource_path == TitleScreen.SPLASH)), "no picture")
	again.close()
	await get_tree().process_frame


func test_reduced_motion_cuts_to_the_title() -> void:
	GameState.settings.reduce_motion = true
	TitleScreen._risen = false
	var title := TitleScreen.new()
	add_child(title)
	assert_true(title.get_children().all(func(child: Node) -> bool: return not (child is TextureRect and (child as TextureRect).texture != null and (child as TextureRect).texture.resource_path == TitleScreen.SPLASH)), "no fade to hold")
	title.close()
	await get_tree().process_frame
