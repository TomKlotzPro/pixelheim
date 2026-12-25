extends GutTest
## The loading screen (PIX-296): the title's painting at its first second
## (tools/splash.py, assets/splash.png), the desktop app's boot splash and
## the web page's picture, whose windows catch the sun one by one as the
## game arrives (web/shell.html; tools/test_splash.py holds its words); no
## words in the markup, and the logo where the title draws it; a launch's
## title is that picture come alive, later ones rise out of the night's
## colour.

const SHELL := "res://web/shell.html"
const SPLASH := "res://assets/splash.png"

var _reduce_motion: bool


func before_each() -> void:
	_reduce_motion = GameState.settings.reduce_motion


func after_each() -> void:
	GameState.settings.reduce_motion = _reduce_motion
	get_tree().paused = false
	Sound.stop_all()


func _picture() -> Image:
	return Image.load_from_file(ProjectSettings.globalize_path(SPLASH))


func test_the_boot_splash_is_the_canvas_whole() -> void:
	assert_eq(ProjectSettings.get_setting("application/boot_splash/image"), SPLASH)
	assert_true(ProjectSettings.get_setting("application/boot_splash/show_image", true), "shown")
	assert_false(ProjectSettings.get_setting("application/boot_splash/use_filter", true), "in whole pixels, unsmoothed")
	assert_eq(ProjectSettings.get_setting("application/boot_splash/bg_color"), Color.BLACK, "black bars, like the game's canvas")
	assert_eq(Vector2(_picture().get_size()), TitleScreen.VIEW)


func test_the_logo_is_where_the_title_draws_it() -> void:
	# PIXELHEIM's face starts at (336, 84) (title_screen.gd: the word centred
	# at LOGO_Y, 64 px a letter and 4 between), its lighter top first, the
	# gold under it, nothing gold above it.
	var picture := _picture()
	var top := int(TitleScreen.LOGO_Y)
	assert_eq(picture.get_pixel(338, top + 2), Color("ffe08f"), "P's top, lit")
	assert_eq(picture.get_pixel(338, top + 40), Color("f2c14e"), "P's stem, gold")
	assert_ne(picture.get_pixel(338, top - 2), Color("ffe08f"), "nothing above the word")
	# M, the ninth letter: its last column 68 px a letter on.
	assert_eq(picture.get_pixel(336 + 8 * 68 + 6 * 8 + 2, top + 2), Color("ffe08f"), "M's top right")


## The page lays each window's own dark glass over the picture until the
## sun finds it: the title's windows, each lit in the picture as the title
## lights it at its first second.
func test_the_pages_windows_are_the_titles() -> void:
	var found := RegEx.create_from_string("const SCENE = (\\{.*\\});").search(FileAccess.get_file_as_string(SHELL))
	assert_not_null(found, "tools/splash.py wrote them")
	var panes: Array = JSON.parse_string(found.get_string(1))["panes"]
	var title := TitlePicture.new()
	add_child_autofree(title)
	var spots := {}
	for lamp: Array in title.places["lamps"]:
		if title.sunlit(lamp):
			spots[title.position + Vector2(lamp[0], lamp[1]) * TitlePicture.PX] = true
	var picture := _picture()
	assert_gt(panes.size(), 12, "enough of them to tell how far it has got")
	for pane: Array in panes:
		assert_true(spots.has(Vector2(pane[0], pane[1])), "a window of the title's at %s, %s" % [pane[0], pane[1]])
		assert_eq([picture.get_pixel(pane[0], pane[1]), picture.get_pixel(pane[0], pane[1] + 3)], TitlePicture.SUN, "the sun in it")


func test_the_web_page_is_the_games_shell() -> void:
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	assert_string_contains(presets, "html/custom_html_shell=\"%s\"" % SHELL)
	assert_string_contains(presets, "html/head_include=\"\"", "everything is in the shell")
	var page := FileAccess.get_file_as_string(SHELL)
	for placeholder: String in ["$GODOT_URL", "$GODOT_CONFIG", "$GODOT_SPLASH", "$GODOT_THREADS_ENABLED", "$GODOT_HEAD_INCLUDE", "$GODOT_PROJECT_NAME"]:
		assert_string_contains(page, placeholder)
	# The page is alive before the engine's script is even asked for.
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


func test_a_launch_is_the_picture_come_alive() -> void:
	GameState.settings.reduce_motion = false
	TitleScreen._risen = false
	var title := TitleScreen.new()
	add_child(title)
	assert_not_null(title.entrance, "a launch plays its entrance (PIX-392)")
	assert_eq(_veils(title), 0, "nothing between the loading picture and the title")
	title.close()
	await get_tree().process_frame
	# Back from the pause menu: out of the night's colour, no entrance.
	var again := TitleScreen.new()
	add_child(again)
	assert_null(again.entrance, "the entrance plays once a launch")
	assert_eq(_veils(again), 1, "the night's colour")
	again.close()
	await get_tree().process_frame


func test_reduced_motion_cuts_to_the_title() -> void:
	GameState.settings.reduce_motion = true
	TitleScreen._risen = true
	var title := TitleScreen.new()
	add_child(title)
	assert_eq(_veils(title), 0, "no fade to hold")
	title.close()
	await get_tree().process_frame


func _veils(title: TitleScreen) -> int:
	return title.get_children().filter(func(child: Node) -> bool: return child is ColorRect and (child as ColorRect).color == UiStyle.NIGHT).size()
