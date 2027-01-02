class_name WorldScreens
extends Node
## areas: screen title lang
## What opens over the game: the title, the pause menu, the hero's screens
## and the saves, each put on the world, which is what a screen reads; and
## what lies over them all, the CRT scanlines, with the window's shape. Who
## takes a key, and in what order, is World._unhandled_input's and Screen's.

## The hero's pages, each by its own key: from the world, and from one another
## (Screen._page_for).
const PAGES := ["journal", "stats", "skills", "animal", "codex", "inventory", "map"]

var world: World
## The CRT scanlines' layer, while they are on.
var crt: CanvasLayer


## The title screen (a launch, or back from the pause menu).
func open_title() -> void:
	var title := preload("res://scripts/title_screen.gd").new()
	title.world = world
	world.add_child(title)


## The pause menu (Esc).
func open_pause() -> void:
	var pause := preload("res://scripts/pause_screen.gd").new()
	pause.world = world
	world.add_child(pause)


## The pause menu again over a world rebuilt in a language, lit for its hour
## before the menu's hold stops its first frame.
func back_to_options() -> void:
	open_pause()
	_light_now()


## The hour's light, the air and the storm set at once: they are set frame
## by frame, and a screen that holds the world from its first frame (the
## pause menu back after a language) left it in plain daylight at night. The
## light before the storm, whose wet ground reads how dark it is, and again
## after it, whose clouds dim it.
func _light_now() -> void:
	for piece: Node in [world.atmosphere, world.lights, world.storm, world.lights]:
		if piece != null:
			piece._process(0.0)


## One of the hero's screens, from its key or the panel's button.
func open_screen(screen: String) -> void:
	if world.player.dead or get_tree().paused:
		return
	turn_to(screen)


## The same over a page already open, which holds the world meanwhile.
func turn_to(screen: String) -> void:
	if screen == "journal":
		world.hud.hints.hint_learnt("journal")
	match screen:
		"inventory":
			open_inventory()
		"map":
			var chart := preload("res://scripts/map_screen.gd").new()
			chart.world = world
			world.add_child(chart)
		"photo":
			var finder := PhotoScreen.new()
			finder.world = world
			world.add_child(finder)
		"menu":
			open_pause()
		_:
			world.add_child(load("res://scripts/%s_screen.gd" % screen).new())


## The pack (I, or the dock's menu).
func open_inventory() -> void:
	var screen := preload("res://scripts/inventory_screen.gd").new()
	screen.world = world
	world.add_child(screen)


## Vex's cauldron, from close by.
func open_brew() -> BrewScreen:
	var brew := BrewScreen.new()
	brew.on_done = func(_grade: int) -> void: pass
	world.add_child(brew)
	return brew


## The bench of `trades`, `item` under the hand where it hangs there.
func open_bench(trades: Array[String], item := "") -> BenchScreen:
	var bench := BenchScreen.new()
	bench.trades = trades
	bench.at_home = RoomArt.at_home(world.map.id)
	bench.first = item
	world.add_child(bench)
	return bench


## The saves screen.
func open_saves() -> void:
	world.add_child(preload("res://scripts/saves_screen.gd").new())


## The CRT scanlines over everything, and fullscreen (never in harness runs).
func apply_video() -> void:
	var settings := GameState.settings
	# Large reading text applies at once to what's on the HUD.
	var messages := world.messages
	if messages != null and messages.message_label != null:
		UiStyle.sized(messages.message_label, UiStyle.reading(16))
		# Their tags the size of their words.
		UiStyle.sized(messages.message_tag, UiStyle.reading(16), true)
		messages.message_box.reset_size()
		UiStyle.sized(world.hud.next.objective_label, UiStyle.reading(16))
		UiStyle.sized(world.hud.next.objective_tag, UiStyle.reading(16), true)
		world.hud.next.fit_line()
	if settings.scanlines and crt == null:
		crt = CanvasLayer.new()
		crt.layer = 20
		var lines := ColorRect.new()
		lines.set_anchors_preset(Control.PRESET_FULL_RECT)
		lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var material := ShaderMaterial.new()
		material.shader = preload("res://shaders/crt.gdshader")
		lines.material = material
		crt.add_child(lines)
		world.add_child(crt)
	elif not settings.scanlines and crt != null:
		crt.queue_free()
		crt = null
	if world.harness:
		return
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if settings.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)
