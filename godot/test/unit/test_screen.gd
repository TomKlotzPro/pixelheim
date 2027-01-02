extends GutTest
## Screen (PIX-136): the world holds still while any screen is open and runs
## again only when the last one lets go; Esc, the menu key and a screen's own
## key close it, unless the screen claims the key first.


class Probe:
	extends Screen
	var claims_esc := false

	func _command(event: InputEvent) -> Callable:
		if claims_esc and event.is_action_pressed("ui_cancel"):
			return func() -> void: pass
		return Callable()


class SpyScreens extends WorldScreens:
	var turned: Array = []

	func turn_to(screen: String) -> void:
		turned.append(screen)


func after_each() -> void:
	get_tree().paused = false


func _screen() -> Probe:
	var screen := Probe.new()
	add_child_autofree(screen)
	return screen


func _press(action: StringName) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	return event


func test_the_world_runs_when_the_last_screen_closes() -> void:
	var before := Screen.holds()
	var first := _screen()
	var second := _screen()
	assert_true(get_tree().paused, "a screen holds the world")
	assert_eq(Screen.holds(), before + 2)
	first.close()
	assert_true(get_tree().paused, "the other screen still holds it")
	second.close()
	assert_eq(Screen.holds(), before)
	assert_false(get_tree().paused, "the last one let go")


## PIX-571: closed from inside a physics tick (a key play.py presses on a
## screen a preset opened between two ticks), the world ran again mid-tick
## and the physics server stepped on queries left from before the pause:
## « p_elem->_root » (self_list.h:46) in the console. From a tick the world
## runs again at the frame; a screen that took hold meanwhile keeps it.
func test_the_world_never_runs_again_inside_a_physics_tick() -> void:
	var screen := _screen()
	await get_tree().physics_frame
	assert_true(Engine.is_in_physics_frame())
	screen.close()
	assert_true(get_tree().paused, "not inside the tick")
	await get_tree().process_frame
	assert_false(get_tree().paused, "at the frame")
	var first := _screen()
	await get_tree().physics_frame
	first.close()
	var second := _screen()
	await get_tree().process_frame
	assert_true(get_tree().paused, "a screen opened meanwhile still holds the world")
	second.close()
	await get_tree().process_frame
	assert_false(get_tree().paused)


## PIX-591: a turn of the main loop catching up on a slow frame runs several
## ticks before its frame. Closed in the first of them, the world stays held
## through the others and runs at the frame: a test waiting ticks for it
## (test_screens did) fails then, and only then.
func test_closed_in_a_tick_the_world_waits_for_the_frame_however_many_ticks_come_first() -> void:
	var screen := _screen()
	await get_tree().process_frame
	# A slow frame: the next turn runs about six ticks to catch up.
	OS.delay_msec(100)
	await get_tree().physics_frame
	screen.close()
	var held: Array[bool] = []
	var tick := func() -> void: held.append(get_tree().paused)
	get_tree().physics_frame.connect(tick)
	await get_tree().process_frame
	get_tree().physics_frame.disconnect(tick)
	assert_gt(held.size(), 1, "ticks ran between the close and the frame")
	assert_false(held.has(false), "none of them ran the world")
	assert_false(get_tree().paused, "the frame did")


func test_closing_twice_lets_go_once() -> void:
	var before := Screen.holds()
	var first := _screen()
	var second := _screen()
	first.close()
	first.close()
	assert_eq(Screen.holds(), before + 1)
	assert_true(get_tree().paused, "the second screen's hold stands")
	second.close()


func test_a_screen_freed_without_closing_lets_go() -> void:
	var before := Screen.holds()
	var screen := Probe.new()
	add_child(screen)
	screen.free()
	assert_eq(Screen.holds(), before)
	assert_false(get_tree().paused)


func test_esc_the_menu_key_and_its_own_key_close_it() -> void:
	for action: StringName in [&"ui_cancel", &"menu", &"journal"]:
		var screen := _screen()
		screen.closing_actions = [&"journal"]
		screen._unhandled_input(_press(action))
		assert_true(screen.is_queued_for_deletion(), "%s closes it" % action)


class Counted extends Probe:
	var closed := 0

	func close() -> void:
		closed += 1
		super()


## Two keys in one long frame: a reveal past its last word was asked for the next.
func test_a_screen_closed_takes_no_more_keys() -> void:
	var screen: Counted = add_child_autofree(Counted.new())
	for press in 2:
		screen._unhandled_input(_press(&"ui_cancel"))
	assert_eq(screen.closed, 1)


## « Next » pressed once more at the end of a reveal closed the chapter's page
## before a word of it was written. A page that comes by itself takes no key
## for a breath, and none while one held as it came is still down.
func test_a_page_nobody_asked_for_takes_no_key_at_first() -> void:
	var page := Probe.new()
	page.unasked = true
	add_child_autofree(page)
	var closes := func() -> bool:
		get_viewport().push_input(_press(&"ui_cancel"))
		return page.is_queued_for_deletion()
	Input.action_press(&"move_left")
	assert_false(closes.call(), "it has only just come")
	for tick in roundi(Screen.ARRIVES * Engine.physics_ticks_per_second) + 2:
		await get_tree().physics_frame
	assert_false(closes.call(), "the hero was walking, and still is")
	Input.action_release(&"move_left")
	for tick in 2:
		await get_tree().physics_frame
	assert_true(closes.call(), "then Esc closes it as any other")


func test_another_screens_key_does_not_close_it() -> void:
	var screen := _screen()
	screen.closing_actions = [&"journal"]
	screen._unhandled_input(_press(&"codex"))
	assert_false(screen.is_queued_for_deletion())
	screen.close()


## Told « Key C: your 3 points. Key K: a new skill. », the newcomer pressed K on
## C's page and nothing happened: one had to close it first.
func test_one_of_the_heros_pages_turns_to_another_by_its_key() -> void:
	var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
	var spy := SpyScreens.new()
	world.screens = spy
	var before := Screen.holds()
	for own: Array in [[&"stats", ["skills"]], [&"interact", []]]:
		spy.turned = []
		var page := Probe.new()
		world.add_child(page)
		page.closing_actions = [own[0]]
		page._unhandled_input(_press(&"skills"))
		assert_eq(spy.turned, own[1], "from a screen closed by %s" % own[0])
		assert_eq(page.is_queued_for_deletion(), own[1] != [], "the page left goes")
		page.free()
	assert_eq(Screen.holds(), before)


func test_a_key_the_screen_claims_does_not_close_it() -> void:
	var screen := _screen()
	screen.claims_esc = true
	screen._unhandled_input(_press(&"ui_cancel"))
	assert_false(screen.is_queued_for_deletion(), "its own use of Esc comes first")
	screen.close()


func test_every_screen_is_a_screen_and_compiles() -> void:
	var scripts := Array(DirAccess.get_files_at("res://scripts")).filter(func(file: String) -> bool:
		return file.ends_with("_screen.gd") or file == "dialogue_box.gd"
	)
	assert_gt(scripts.size(), 15)
	for file: String in scripts:
		var script: GDScript = load("res://scripts/" + file)
		assert_not_null(script, file)
		assert_true(script.can_instantiate(), "%s compiles" % file)
		var base := script.get_base_script()
		while base != null and base.resource_path != "res://scripts/screen.gd":
			base = base.get_base_script()
		assert_not_null(base, "%s extends Screen" % file)


## PIX-669: in French a rank's long line made the dock wider than a talk's
## window, its ends out either side of the Kings' Deep stair's question. A
## talk puts the dock aside, through a close that opens the next talk, and
## it comes back once the last has gone, its visibility left to the dawn,
## which hides it while a talk opened before it closes.
func test_a_talk_puts_the_dock_aside() -> void:
	var world: World = preload("res://test/bare_world.gd").new()
	world.hud = Hud.new()
	world.hud.dock = HudDock.new()
	world.hud.add_child(world.hud.dock)
	add_child_autofree(world)
	var first := DialogueBox.new()
	first.npc = {"id": "stair", "name": "The stair", "lines": ["Down?"]}
	world.add_child(first)
	assert_eq(world.hud.dock.modulate.a, 0.0, "aside under the talk")
	var next := DialogueBox.new()
	next.npc = first.npc
	world.add_child(next)
	first.free()
	assert_eq(world.hud.dock.modulate.a, 0.0, "still aside under the next")
	world.hud.dock.visible = false
	next.free()
	assert_eq(world.hud.dock.modulate.a, 1.0, "back once the last has gone")
	assert_false(world.hud.dock.visible, "hidden still, as the dawn left it")


## PIX-688: the dawn's « Pixelheim / Day one » card said « E next » and took
## no E, where a chapter's card has always gone on E. Every card goes on E
## or a strike, as it goes on Esc: what holds the world for a breath and has
## nothing to hear moves on with the story's key.
func test_every_card_goes_on_e() -> void:
	var dawn: DawnScreen = autofree(DawnScreen.new())
	dawn._phase = "card"
	var chapter: ChapterScreen = autofree(ChapterScreen.new())
	for action: StringName in [&"interact", &"attack"]:
		assert_true(dawn._command(_press(action)).is_valid(), "the dawn's card goes on %s" % action)
		assert_true(chapter._command(_press(action)).is_valid(), "a chapter's card goes on %s" % action)
	dawn._phase = "fires"
	assert_false(dawn._command(_press(&"interact")).is_valid(), "the pan takes no E: its footer names Esc alone")
