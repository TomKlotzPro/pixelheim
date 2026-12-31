class_name WorldBoot
## areas: all
## How a launch starts, step by step as World._ready asks: the runs with no
## game in them (`refused`), the window (`open_window`), the hero, their
## settings and what is made ready before anything is drawn (`wake`); then,
## once a first screen stands, the web page told (`shown`) and the harness or
## a played session put at the keys (`drive`). A harness run's own hero and
## presets are HarnessBoot's.


## Whether this launch has no game to start: `--help`, the paid packs missing,
## a harness's flags without `--screenshot`, or a harness run sent to no map. It
## has said why, stands still and quits, but for a player without the packs, who
## reads the notice.
static func refused(world: World, flags: HarnessFlags) -> bool:
	if flags.has("--help"):
		# The table, and nothing else: no slot is read or written.
		print(HarnessFlags.help())
		world.process_mode = Node.PROCESS_MODE_DISABLED
		world.get_tree().quit()
		return true
	if flags.astray():
		push_error("harness flags without --screenshot: the player's own save would be played")
		world.process_mode = Node.PROCESS_MODE_DISABLED
		world.get_tree().quit(1)
		return true
	UiStyle.setup()
	# The game requires its paid packs: without them it says which and how to
	# fetch them, and a run nobody watches fails.
	var packs := PaidArt.missing()
	if not packs.is_empty():
		push_error(PaidArt.error(packs))
		world.add_child(PaidArt.notice(packs))
		world.process_mode = Node.PROCESS_MODE_DISABLED
		if flags.has("--screenshot") or DisplayServer.get_name() == "headless":
			world.get_tree().quit(1)
		return true
	if flags.has("--screenshot") and not flags.has_place():
		# No world to hold still: the run would idle for ever.
		push_error("no map " + flags.value("--map"))
		world.process_mode = Node.PROCESS_MODE_DISABLED
		world.get_tree().quit(1)
		return true
	return false


## The window as the screen or the harness wants it.
static func open_window(world: World, flags: HarnessFlags) -> void:
	# The phone version: on a touch screen (or a harness run with `touch`) the
	# canvas fills the screen's own shape instead of letterboxing it.
	Touch.forced = flags.has("touch")
	if Touch.enabled():
		world.get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	if world.harness:
		# The harness window opens on the desktop of someone who may be typing
		# elsewhere: it doesn't take the keyboard (and harness.gd drops anything
		# but its own presses), and it stays on top, because macOS stops drawing
		# a covered window and the run would never reach its screenshot.
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true)


## The hero and the settings read and applied, a harness run's presets set
## and the shaders set compiling, before the first map is drawn.
static func wake(world: World, flags: HarnessFlags) -> void:
	# A harness run boots its own throwaway hero.
	if world.harness:
		HarnessBoot.boot(flags, GameState)
	else:
		GameState.boot(int(flags.value("--slot", "-1")))
		Seasons.held = ""
		Seasons.scene_steps = -1.0
	Sound.set_soundtrack(GameState.settings.soundtrack)
	Sound.apply_volumes()
	# The keys, as the player bound them.
	Controls.apply(GameState.settings.bindings)
	world.screens.apply_video.call_deferred()
	# A harness run's presets (`--town-tier`, `--built`, `--bells`...).
	if world.harness:
		HarnessBoot.before_first_map(flags)
	# The shaders compiled a frame each from the start, not as each is first
	# seen; not under the harness, whose flows end before a player would meet
	# the stutter and whose software renderer compiles every shader slowly
	# (CI's windowed shares ran past their 30 minutes with it). A session
	# played (tools/play.py) warms as a player's does: its frames are read
	# as theirs.
	if not world.harness or flags.has("play"):
		world.add_child(ShaderWarm.new())
		world.add_child(BookAhead.new())
	# The hero in hand back in their place, should the opening's village stand
	# there still (New Game given up).
	GameState.unstage()


## The web page's loading screen fades as the first screen rises out of the
## same picture (web/shell.html): it waits for this word.
static func shown() -> void:
	if not OS.has_feature("web"):
		return
	var page: Variant = JavaScriptBridge.get_interface("window")
	if page.pixelheimBoard:
		Controls.learn_board(JSON.parse_string(str(page.pixelheimBoard)))
	if page.pixelheimShown:
		page.pixelheimShown()


## The harness's driver on a harness run, and tools/play.py's session.
static func drive(world: World, flags: HarnessFlags) -> void:
	if world.harness and not HarnessBoot.failed_to_load(world.get_tree(), [preload("res://scripts/harness.gd")]):
		var driver := preload("res://scripts/harness.gd").new()
		driver.world = world
		driver.process_mode = Node.PROCESS_MODE_ALWAYS
		world.add_child(driver)
	# `play`: on the web only; on the root, once, so a world reloaded
	# mid-command (New Game) keeps it.
	if flags.has("play") and OS.has_feature("web") and world.get_tree().root.get_node_or_null("play_bridge") == null:
		var bridge := preload("res://scripts/play_bridge.gd").new()
		bridge.name = "play_bridge"
		bridge.page = JavaScriptBridge.get_interface("pixelheimPlay")
		world.get_tree().root.add_child.call_deferred(bridge)
