class_name Screen
extends CanvasLayer
## areas: screen
## What every screen shares (PIX-136): the menus, pages and conversations
## that open over the world. A screen
## - keeps running while the world is paused, and holds the world still while
##   it is open. Holds are counted, so the world runs again only when the
##   last screen lets go: options over the pause menu or the title, a rank-up
##   over a conversation, a shop opening as a conversation closes;
## - may stand on the courier's table or dim the world behind it (`dim`), and
##   then has the whole canvas: the HUD steps aside while it's open (PIX-346);
## - takes its keys one way: `_command` turns an event into what to do, the
##   event is marked handled, then it runs. Handled first, because an action
##   that reloads the scene frees the screen, and a key must never reach a
##   second screen as well (PIX-131);
## - closes on Esc, the menu key and its own keys (`closing_actions`), when
##   `_command` doesn't claim the event first; one of the hero's pages turns
##   to another by that one's key.
## A screen builds itself in `_open` (not `_ready`).

## Screens holding the world still right now.
static var _holds := 0
## GameState's changes as the first of them took hold: anything changed
## since is saved as the last lets go (PIX-302 step 4).
static var _changes_at := 0
## The screens open now, in the order they opened: the keys go to the top
## one only (PIX-199) - the highest layer, the latest among equals - so a
## screen hidden under another (the throne under a rank-up) never takes them.
static var _shown: Array[Screen] = []
## Screens that dimmed the world, the HUD's layer they put aside, and
## whether it showed before the first of them (PIX-346).
static var _asides := 0
static var _hud_layer: CanvasLayer
static var _hud_showed := true
## Screens that dimmed the world and so hid what floats over it (PIX-562).
static var _dims := 0

## How long E does nothing once a talk ends or the world's E opens a screen
## (PIX-486), in seconds, and the physics tick that wait ends on. A hand
## turning a talk's pages with E went on into the counter and bought bread.
const SETTLE := 0.4
static var _quiet_until := 0

## How long a page nobody asked for takes no key nor click at all, and then
## none until all that was held as it came is let go (a stick that drifts
## never is: HELD_MOST): « next » pressed once more at the end of a reveal
## closed the chapter's page before a word of it was written.
const ARRIVES := 0.6
const HELD_MOST := 2.0
## Whether this one comes by itself.
var unasked := false
## The physics tick it begins to take keys at, 0 once it does.
var _hears_at := 0

## Actions besides Esc and the menu key that close this screen (its own key:
## I closes the pack).
var closing_actions: Array[StringName] = []
var _holding := false
var _aside := false
var _dimming := false
## The hands this screen's keys were last named for (Controls.pad).
var _pad := false
## What the mouse chose last (`clicked_again`), alone in an array; [] before.
var _clicked := []
## Left for another of the hero's pages (_leave_for).
var _leafed := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_pad = Controls.pad
	_shown.append(self)
	# On a phone the canvas outgrows 1280x720: the screen keeps to the middle
	# (PIX-162). On a desktop this is no offset at all.
	offset = Touch.center_offset(self)
	_hold()
	_open()
	# Every screen eases in and is heard opening and closing (PIX-212: those
	# opened from another screen were silent), but the two with entrances of
	# their own.
	if _eases_in():
		UiStyle.enter(self)
	if Touch.enabled() and _wants_tap_bar():
		_tap_bar()
	if unasked:
		_hears_at = Engine.get_physics_frames() + roundi(ARRIVES * Engine.physics_ticks_per_second)
		get_tree().physics_frame.connect(_let_keys_in)


func _let_keys_in() -> void:
	# Its world left under it, a tick before both are gone.
	if not is_inside_tree():
		return
	var late := Engine.get_physics_frames() - _hears_at
	if late >= 0 and not Input.is_anything_pressed() or late > HELD_MOST * Engine.physics_ticks_per_second:
		_hears_at = 0
		get_tree().physics_frame.disconnect(_let_keys_in)


func _eases_in() -> bool:
	return true


## Builds the screen.
func _open() -> void:
	pass


## The hands on the game changed (a pad taken up, or put down for the
## keyboard) while the screen is open: a footer that names keys is written
## again in their caps (PIX-487).
func _hands_changed() -> void:
	pass


## What this screen does for `event`, or an empty Callable to let it pass
## (on to closing, then to whatever is under the screen).
func _command(_event: InputEvent) -> Callable:
	return Callable()


## The right button backs out of a page as Esc does, wherever it is pressed:
## taken here, before a list or a card under it stops the mouse. A scene that
## passes by itself keeps it from skipping all of it.
func _input(event: InputEvent) -> void:
	if _hears_at > 0 and event.is_pressed() and on_top():
		get_viewport().set_input_as_handled()
		return
	var click := event as InputEventMouseButton
	if click != null and click.pressed and click.button_index == MOUSE_BUTTON_RIGHT and _wants_tap_bar() and not _is_scene() and on_top():
		get_viewport().set_input_as_handled()
		Controls.press(KEY_ESCAPE)


## Whether the click on `what` follows another on it: the first on a thing
## only chooses it, lit or not. The book's player sold, drank and took a path
## at the first touch of the row a page had opened on.
func clicked_again(what: Variant) -> bool:
	var again := _clicked == [what]
	_clicked = [what]
	return again


func _unhandled_input(event: InputEvent) -> void:
	# Nor one that closed a moment ago: two keys in one frame closed it twice.
	if not on_top() or is_queued_for_deletion():
		return
	if _pad != Controls.pad:
		_pad = Controls.pad
		_hands_changed()
	if not _reads_at_once() and hushed(event):
		get_viewport().set_input_as_handled()
		return
	var command := _command(event)
	if not command.is_valid() and _closes_on(event):
		command = close
	if not command.is_valid():
		command = _page_for(event)
	if command.is_valid():
		get_viewport().set_input_as_handled()
		command.call()


## Another of the hero's pages by its own key, from one of theirs: told « Key C:
## your 3 points. Key K: a new skill. », a newcomer spends the points and presses
## K there. Not while a name is being written.
func _page_for(event: InputEvent) -> Callable:
	var world := get_parent() as World
	if world == null or get_viewport().gui_get_focus_owner() is LineEdit or not closing_actions.any(func(own: StringName) -> bool: return String(own) in WorldScreens.PAGES):
		return Callable()
	for page: String in WorldScreens.PAGES:
		if event.is_action_pressed(page):
			return _leave_for.bind(world, page)
	return Callable()


## The other page lies on the desk before this one goes, so the world neither
## shows nor runs in between, and one sheet is heard, not two.
func _leave_for(world: World, page: String) -> void:
	_leafed = true
	world.screens.turn_to(page)
	close()


## E, and the keys that stand in for it, do nothing for SETTLE from now.
static func hush() -> void:
	_quiet_until = Engine.get_physics_frames() + roundi(SETTLE * Engine.physics_ticks_per_second)


## Whether `event` is an E pressed too soon after `hush` to mean anything.
## Each one starts the wait again, so E pressed over and over never acts;
## a key held sends no second press.
static func hushed(event: InputEvent) -> bool:
	if Engine.get_physics_frames() >= _quiet_until:
		return false
	if not (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or event.is_action_pressed("attack")):
		return false
	hush()
	return true


## Whether E acts here even right after `hush`: a conversation's pages turn
## as fast as they're read.
func _reads_at_once() -> bool:
	return false


func _closes_on(event: InputEvent) -> bool:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
		return true
	# A pad has the dock's button for most pages' own key, and their key lines say so.
	return closing_actions.any(func(action: StringName) -> bool: return event.is_action_pressed(action) \
			or event.is_action_pressed("dock_menu") and Controls.PAD_NAMES.get(action) == Controls.PAD_NAMES["dock_menu"])


## `screen` opened from this one: its child a layer over it, so the keys are
## its and Esc hands back here, one level (PIX-427). `aside` (this screen's
## own card and keys) hides meanwhile, so nothing of it shows round a
## smaller screen (Saves over the pause menu), and comes back as it goes.
func open_over(screen: Screen, aside: Array = []) -> void:
	for item: CanvasItem in aside:
		item.visible = false
	screen.tree_exited.connect(func() -> void:
		for item: CanvasItem in aside:
			if is_instance_valid(item):
				item.visible = true
	)
	add_child(screen)
	screen.layer = layer + 1


## Leaves; the world runs again unless another screen still holds it.
func close() -> void:
	_let_go()
	queue_free()


## The world started over (the scene reloaded: another slot, a language, the
## title, a new hero), under Loading's dark: its first map is built a few
## units a frame there (PIX-616; until then the whole world was built in
## the reload's one long frame, over half a second of a still picture).
func reload_world() -> void:
	var world := get_tree().current_scene as World
	if world != null and world.arrival != null:
		world.arrival.over = true
	await _cover_world()
	get_tree().paused = false
	get_tree().reload_current_scene()


## The dark the next world is built under, risen over the hush (PIX-616:
## World finds it, builds its first map a few units a frame and lifts it).
## Sound outlives the world (an autoload), so on the web the music is hushed
## first, as a door's build hushes it (PIX-420, Sound.hush_first). The screen
## takes nothing more meanwhile: a second press would act twice.
func _cover_world() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	var cover := Loading.cover(get_tree(), Sound.HUSH_S)
	await Sound.hush_first()
	if cover != null and not Sound.hushes_builds and not GameState.settings.reduce_motion:
		await get_tree().create_timer(Sound.HUSH_S).timeout


## What lies behind the screen, edge to edge whatever its shape: the
## courier's table under a page, or the world dimmed by `alpha` round a small
## box (the pause menu).
func dim(alpha := 1.0) -> ColorRect:
	var backdrop := ColorRect.new()
	backdrop.color = Color(UiStyle.BACKDROP, alpha)
	backdrop.position = -offset
	backdrop.size = Touch.view_size(self)
	if alpha == 1.0:
		UiStyle.lay_table(backdrop, offset)
	add_child(backdrop)
	_put_hud_aside()
	_show_floats(false)
	return backdrop


## What floats over the world (WorldFx: the numbers, the words, a win's
## rows, the coins) hides while a screen dims it (PIX-562: held half-risen
## by the pause, "Forest Herb x2" stood behind the pack's header and its
## tabs, a "+1" between the Stats' panels), and rises on as the last such
## screen goes. A screen with a dark of its own (the rank-up) calls it
## itself. Not under a screen that shows the world (a
## reveal's dust, a cutscene): those never dim it.
func _show_floats(on: bool) -> void:
	if _dimming != on:
		return
	_dimming = not on
	_dims = maxi(0, _dims + (-1 if on else 1))
	var scene := get_tree().current_scene as World
	if scene != null and is_instance_valid(scene.fx):
		scene.fx.visible = _dims == 0


## A screen that dims the world has the whole canvas (PIX-346): the HUD - the
## dock, the clock, the quill and every line over the world - steps aside
## while it's open, as it did for the journal and the map (PIX-265), so no
## title, key or caption stands on them. Counted like the holds: it comes
## back, as it was, when the last of them goes.
func _put_hud_aside() -> void:
	var scene := get_tree().current_scene as World
	var hud: Hud = scene.hud if scene != null else null
	if _aside or hud == null or hud.root == null:
		return
	_aside = true
	if _asides == 0:
		_hud_layer = hud.root
		_hud_showed = _hud_layer.visible
	_asides += 1
	_hud_layer.visible = false


func _bring_hud_back() -> void:
	if not _aside:
		return
	_aside = false
	_asides = maxi(0, _asides - 1)
	if _asides == 0 and is_instance_valid(_hud_layer):
		_hud_layer.visible = _hud_showed


## The screen's own commands for the tap bar (PIX-214), [{label, call}]:
## those only a key reached.
func _tap_actions() -> Array[Dictionary]:
	return []


## Whether this is a story scene: Esc skips the whole of it, so a right click
## doesn't.
func _is_scene() -> bool:
	return false


## Whether this screen takes the tap bar on a phone; a story scene that
## moves on by itself, or by any tap, doesn't need it.
func _wants_tap_bar() -> bool:
	return true


## Keys for fingers (PIX-162): buttons that send the actions every screen
## already understands - the arrows, OK (E) and Back (Esc). They stand in
## the room a phone leaves beside the 1280x720 layout (a column at the side
## when held sideways, a row below when upright), over its corner when
## there is none.
func _tap_bar() -> void:
	var size := Touch.view_size(self)
	# A thumb's size in CSS pixels, whatever the screen (PIX-214).
	var button_px := Touch.css(self, 48.0)
	var gap := Touch.css(self, 8.0)
	var spare := (size - Touch.DESIGN) / 2.0
	# The arrows as the keycaps draw them (PIX-213), not ASCII; then the
	# screen's own commands (PIX-214): what only a key did - dropping and
	# sorting the pack, putting a skill on a key, forgetting.
	var keys: Array = [[UiStyle.ARROWS["Left"], "move_left"], [UiStyle.ARROWS["Up"], "move_up"], [UiStyle.ARROWS["Down"], "move_down"], [UiStyle.ARROWS["Right"], "move_right"], ["OK", "interact"], [Text.t("Back"), "ui_cancel"]]
	for extra: Dictionary in _tap_actions():
		keys.append([Text.t(extra["label"]), extra["call"]])
	var column := spare.x >= button_px * 1.15 + gap * 2
	var bar: BoxContainer = VBoxContainer.new() if column else HBoxContainer.new()
	bar.add_theme_constant_override("separation", int(gap))
	for key: Array in keys:
		var word: String = key[0]
		var mine: bool = key[1] is Callable
		var button := Button.new()
		button.text = word
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(button_px * (1.15 if column else 1.0), button_px)
		button.add_theme_font_override("font", UiStyle.pixel_font())
		# An arrow reads big; a word smaller, so it fits its button.
		button.add_theme_font_size_override("font_size", roundi(button_px * (0.4 if word.length() == 1 else 0.24)))
		var face := Color(UiStyle.WOOD_DARK, 0.85) if mine else Color(UiStyle.NIGHT, 0.8)
		button.add_theme_stylebox_override("normal", UiStyle.box(face, UiStyle.RIM, 8))
		button.add_theme_stylebox_override("pressed", UiStyle.box(Color(UiStyle.LAMP, 0.8), UiStyle.RIM, 8))
		button.add_theme_stylebox_override("hover", UiStyle.box(face, UiStyle.RIM, 8))
		button.add_theme_color_override("font_color", UiStyle.CREAM)
		if mine:
			button.pressed.connect(key[1])
		else:
			var action: String = key[1]
			button.button_down.connect(func() -> void: _tap(action))
		bar.add_child(button)
	add_child(bar)
	bar.reset_size()
	# Too long for the screen, the bar shrinks to fit rather than run off it.
	var room := (size.y if column else size.x) - gap * 4
	var length := bar.size.y if column else bar.size.x
	if length > room:
		bar.scale = Vector2.ONE * (room / length)
	var shown := bar.size * bar.scale
	var at := Vector2(size.x - shown.x - gap * 2, size.y - shown.y - gap * 2)
	if column:
		at = Vector2(size.x - spare.x / 2.0 - shown.x / 2.0, (size.y - shown.y) / 2.0)
	elif spare.y >= button_px + gap * 2:
		at = Vector2((size.x - shown.x) / 2.0, size.y - spare.y / 2.0 - shown.y / 2.0)
	bar.position = (at - offset).round()


func _tap(action: String) -> void:
	var press := InputEventAction.new()
	press.action = action
	press.pressed = true
	Input.parse_input_event(press)
	var lift := InputEventAction.new()
	lift.action = action
	lift.pressed = false
	Input.parse_input_event(lift)


## How many screens hold the world (what the tests read).
static func holds() -> int:
	return _holds


func _hold() -> void:
	if _holding:
		return
	_holding = true
	if _holds == 0:
		_changes_at = GameState.changes
	_holds += 1
	get_tree().paused = true


func _let_go() -> void:
	if not _holding:
		return
	_holding = false
	_holds = maxi(0, _holds - 1)
	if _holds == 0:
		# Never inside a physics tick (PIX-571): a pause begun between two
		# ticks leaves the moving bodies on the physics server's list of
		# queries to answer, which only a running server empties, at a tick's
		# start; run again mid-tick, it steps on them a second time and the
		# console says « p_elem->_root » (self_list.h:46). So from a tick (a
		# key play.py presses on a screen a preset opened) the world runs
		# again at the frame, the first moment outside a tick: a turn of the
		# main loop catching up on a slow frame runs its other ticks first,
		# still held, so wait for the frame, not for ticks (PIX-591).
		if Engine.is_in_physics_frame():
			if not get_tree().process_frame.is_connected(Screen._run_on):
				get_tree().process_frame.connect(Screen._run_on, CONNECT_ONE_SHOT)
		else:
			get_tree().paused = false
		# What was done in the screens is kept now (PIX-200), a moment the
		# quill shows (PIX-302 step 4): saved again even when the autosave
		# kept it while they were open, so leaving after a change shows it.
		if GameState.dirty or GameState.changes != _changes_at:
			GameState.save_now()


## The world runs again, unless a screen took hold since (_let_go).
static func _run_on() -> void:
	if _holds == 0:
		(Engine.get_main_loop() as SceneTree).paused = false


## Freed without closing (the scene reloading under it): its hold goes too.
func _exit_tree() -> void:
	_shown.erase(self)
	_bring_hud_back()
	_show_floats(true)
	_let_go()


## Whether the keys are this screen's: no open screen stands above it.
func on_top() -> bool:
	var top: Screen = null
	for screen: Screen in _shown:
		if is_instance_valid(screen) and screen.is_inside_tree() and (top == null or screen.layer >= top.layer):
			top = screen
	return top == self
