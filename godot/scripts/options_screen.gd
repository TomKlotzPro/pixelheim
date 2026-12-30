class_name OptionsScreen
extends GoodsPage
## areas: screen
## Options (Options.tsx), a page of the courier's book, in tabs (PIX-546):
## Sound (music, effects and ambience, PIX-411), Display, Access and
## Controls, the journal's ribbons over the right-hand page. On the left the
## tab's picture and under it what the chosen row does, or what the tab holds
## while the keys are on the tabs (PIX-550). They open on the tabs: A/D turn
## them, W/S go down into a tab's rows and back up to the tabs past either
## end. On a row A/D move a bead along its line or strike a switch's stamp, E
## strikes it too and rebinds a key (the next key pressed takes it; Esc
## cancels); on a key's row A/D cross to the other column (PIX-484).
## Everything is saved at once in GameSettings. Esc closes.

## The tabs, by the names they show, and the picture of each.
const TABS := ["Sound", "Display", "Access", "Controls"]
const PICTURES := ["opt_sound", "opt_display", "opt_access", "opt_keys"]
## How many of the keys stand in the Controls' left column.
const KEYS_LEFT := 8
## What each tab holds, said under its rows while the keys are on the tabs
## (PIX-550), in TABS' order.
const TAB_HELP := [
	"All the sound at once, the music, the effects and the ambience each on its own slider, and which recording of the music plays.",
	"How the picture is drawn: the window, the glow, and how the lights of the night fall.",
	"The language, larger text, calmer motion and light, and the help the game gives along the way.",
	"Every key you can change. The arrows, Enter, Space, Tab and L always work beside them.",
]
## Every key's line: how one is rebound, said once for them all.
const KEYS_HELP := "Choose a key and press {key:interact}, then its new key; Esc keeps the old. A key another action holds swaps with it."

## The row the next Options open on and its tab, set as a language rebuilds
## the world in it (PIX-428: the reload closed Options and every screen
## under them); the title or the pause menu opens them again there. -1: none.
static var back_at := -1
static var back_tab := 0

var world: World
## Whether the tabs themselves are chosen: left and right then turn them, and
## no row is lit.
var on_tabs := true
var tabs_row: Control
## The action waiting for its new key, "" when none.
var listening := ""
## The line under the picture (PIX-550): what the chosen row does, or what
## the tab holds.
var help: Label
## The loop round the chosen row.
var _pen: NinePatchRect


func _open() -> void:
	open_goods("ledger", Text.t("Options"))
	# Over the title and the pause menu.
	layer = 7
	marks = marks["options"]
	sheet("picture")
	help = Book.ink("", int(marks["help"]["size"]), UiStyle.INK)
	help.add_theme_constant_override("line_spacing", int(marks["help"]["pitch"]) - roundi(_height(int(marks["help"]["size"]), false)))
	book.add_child(Book.write(help, marks["help"]["box"]))
	tabs_row = sheet("tabs")
	sheet("rows")
	sheet("news")
	book.add_child(Book.piece("fold"))
	if back_at >= 0:
		tab = back_tab
		selected = back_at
		on_tabs = false
		back_at = -1
	_refresh()


## The keys' footer, written again with the keys as they are now (PIX-480:
## it kept "W S choose" after Move up went to Q, till Options were
## reopened), and only the keys that act on what is chosen (PIX-484): on
## the tabs left and right turn them; a slider moves by left and right
## alone, a switch by those or E, and on a key's row left and right cross
## to the other column and E rebinds.
func _name_keys() -> void:
	if listening != "":
		say_keys(Text.t("Press the new key") + "      Esc  " + Text.t("keep the old one"))
		return
	var row: Dictionary = rows[selected]
	var acts := "{key:move_left}/{key:move_right} / {key:interact}  change      "
	if on_tabs:
		acts = "{key:move_left}/{key:move_right}  tabs      "
	elif _slides(row):
		acts = "{key:move_left}/{key:move_right}  adjust      "
	elif row.has("rebind") or row.has("act"):
		acts = "{key:move_left}/{key:move_right}  other column      " + ("{key:interact}  rebind      " if row.has("rebind") else "{key:interact}  reset      ")
	say_keys("{key:move_up}/{key:move_down}  choose      " + acts + "Esc  close")


## The keys' line under the rows names them too, so all of it again.
func _hands_changed() -> void:
	_refresh()


## Whether `row` is a slider (a volume), which only left and right move.
func _slides(row: Dictionary) -> bool:
	return row.has("share")


## A switch's row on tab `at`, for the setting named `setting`.
func _switch_row(at: int, label: String, setting: String, says: String) -> Dictionary:
	return {"tab": at, "label": label, "switch": GameState.settings.get(setting), "value": "On" if GameState.settings.get(setting) else "Off", "adjust": _flip.bind(setting), "help": says}


## Every tab's rows, each with its `tab` (TABS' index), a control and its
## `help`: what it does and when to turn it off, written from what the
## setting's readers do (PIX-550).
func _build() -> Array[Dictionary]:
	var settings := GameState.settings
	var out: Array[Dictionary] = []
	out.append({"tab": 0, "label": "Sound", "switch": not settings.muted, "value": "Off" if settings.muted else "On", "adjust": _flip.bind("muted"), "help": "Everything the game plays, at once. Off silences it and keeps your three volumes."})
	out.append({"tab": 0, "label": "Music volume", "share": settings.music_volume, "value": Text.percent(roundi(settings.music_volume * 100)), "adjust": _volume.bind("music"), "help": "The music alone. At its lowest the world is left to its own sounds."})
	out.append({"tab": 0, "label": "Effects volume", "share": settings.sfx_volume, "value": Text.percent(roundi(settings.sfx_volume * 100)), "adjust": _volume.bind("sfx"), "help": "Fights, spells, the menus and the short jingles. The slider ticks at the level it sets."})
	out.append({"tab": 0, "label": "Ambience volume", "share": settings.ambience_volume, "value": Text.percent(roundi(settings.ambience_volume * 100)), "adjust": _volume.bind("ambience"), "help": "The weather, the birds and the fires. Lower it when a long rain wears on you."})
	out.append({"tab": 0, "label": "Soundtrack", "value": "Orchestral" if settings.soundtrack == "orchestral" else "Retro", "adjust": _soundtrack, "help": "The same tunes in two recordings: a full orchestra, or the chiptune of an old console. The music changes at once."})
	out.append(_switch_row(1, "Fullscreen", "fullscreen", "The game takes the whole screen. Off, it stays in a window."))
	out.append(_switch_row(1, "CRT scanlines", "scanlines", "A dark line every third row and darker corners, like an old television. For the look alone."))
	out.append(_switch_row(1, "Glow", "glow", "Flames, lamps and other bright things bloom softly. Off, the picture is crisper."))
	out.append(_switch_row(1, "Shadows", "shadows", "In the dark, lamps, torches and fires cast long shadows, and lightning under the open sky. Off, the ground stays plain to read."))
	# The lamps and the lantern shaping the art (PIX-528).
	out.append(_switch_row(1, "Light relief", "relief", "Lamps and your lantern shape what they light: the side facing the flame catches it. Off, light falls flat."))
	# Every light's rim on what stands (PIX-531, PIX-546).
	out.append(_switch_row(1, "Rim light", "rim", "Lamps, fires, the moon and lightning outline what stands near them at night. Off, nothing is outlined."))
	out.append(_switch_row(1, "HUD always shown", "hud_always", "Skills and potions stay on the screen, and your next step through a fight. Off, they fade and are back the moment they matter."))
	# Accessibility (PIX-160).
	out.append({"tab": 2, "label": "Language", "value": _language_name(settings.language), "adjust": _language, "help": "The language the game speaks. The world reloads in it at once, right where you stand."})
	out.append(_switch_row(2, "Large reading text", "large_text", "Dialogue, story, hints and the log in bigger type, and messages stay on screen half as long again."))
	out.append(_switch_row(2, "Reduce motion", "reduce_motion", "No screen shake, pops or rushing camera; the wind drops, the water lies still and lightning turns soft."))
	# Lightning as a soft brightening instead (PIX-491).
	out.append(_switch_row(2, "Flashes", "flashes", "Lightning flashes across the whole sky. Off, a strike is one slow, soft brightening."))
	out.append(_switch_row(2, "Clear warnings", "clear_warnings", "Attack marks wear hazard stripes and a dark outline, and bites and shots show their path: read by pattern, not by red."))
	out.append(_switch_row(2, "Hints", "hints", "A tip the first time something new comes up, each said once. Turn them off once you know your way."))
	out.append(_switch_row(2, "Quest markers", "quest_marks", "Marks over people with something to ask or tell, and the arrow to your next step, on the map too. Off, you find your own way."))
	var keys := 0
	for action: String in Controls.BINDABLE:
		var waiting := listening == action
		out.append({
			"tab": 3, "label": Controls.BINDABLE[action][0],
			"value": "Press a key..." if waiting else Controls.key_label(Controls.key_for(action, settings.bindings)),
			"rebind": action, "column": 0 if keys < KEYS_LEFT else 1, "help": KEYS_HELP,
		})
		keys += 1
	out.append({"tab": 3, "label": "Reset keys to defaults", "value": "", "act": _reset_keys, "column": 1, "help": "Every key back to the one the game came with."})
	return out


## The rows of tab `at`.
func rows_of(at: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	out.assign(_build().filter(func(row: Dictionary) -> bool: return row["tab"] == at))
	return out


func _refresh() -> void:
	rows = rows_of(tab)
	selected = clampi(selected, 0, rows.size() - 1)
	_name_keys()
	_show_tabs()
	var on := sheet("picture")
	Layout.clear(on)
	on.add_child(Book.drawn(art("ledger/" + PICTURES[tab]), Vector2(marks["picture"][0], marks["picture"][1])))
	help.text = Controls.say(Text.t(TAB_HELP[tab] if on_tabs else String(rows[selected]["help"])))
	var list := sheet("rows")
	Layout.clear(list)
	for index in rows.size():
		_show_row(list, index)
	var news := sheet("news")
	Layout.clear(news)
	if status.text != "":
		var mark: Dictionary = marks["news"]
		slip(news, "shared/label_on", mark["words"], mark["strip"], Text.t(status.text), float(mark["words"]["box"][0]) + float(mark["words"]["box"][2]) / 2.0, UiStyle.LAMP)


## The four ribbons, the open one's red, ringed while the keys stand on them
## (PIX-546 review: nothing on screen said where they stood).
func _show_tabs() -> void:
	Layout.clear(tabs_row)
	var m: Dictionary = marks["tabs"]
	var wide := TABS.map(func(name: String) -> float: return roundf(Book.wide(Text.t(name), int(m["size"]), true) / Book.PX) + 2.0 * float(m["pad"]))
	var x: float = float(m["right"]) - wide.reduce(func(sum: float, one: float) -> float: return sum + one + float(m["gap"]), 0.0)
	for at in TABS.size():
		var open := at == tab
		var chip := Control.new()
		chip.position = Vector2(x, 0) * Book.PX
		chip.size = Vector2(wide[at], float(m["touch"])) * Book.PX
		chip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		chip.set_meta("chosen", open)  # What play.py's `focus` reads (PlayBridge.chosen).
		chip.gui_input.connect(_on_tab_click.bind(at))
		tabs_row.add_child(chip)
		var ribbon := "shared/ribbon_tab_open" if open else "shared/ribbon_tab"
		chip.add_child(stretched(ribbon, Rect2(-1, float(m["top"]) - 1.0, wide[at] + 4.0, art(ribbon).get_size().y)))
		chip.add_child(Book.line(Text.t(TABS[at]), Vector2(wide[at] / 2.0, float(m["middle_open" if open else "middle"])), int(m["size"]), LIT if open else UiStyle.INK, open, "center"))
		if open and on_tabs:
			chip.set_meta("lit", true)
			chip.add_child(ring(Rect2(1, float(m["top"]) + 1.0, wide[at] - 2.0, 13), LIT))
		x += float(wide[at]) + float(m["gap"])


## One row: its name and what moves it, a bead on its line, a switch's stamp,
## a key's cap or a value in words; the chosen one in the red pen's loop.
func _show_row(list: Control, index: int) -> void:
	var row: Dictionary = rows[index]
	var keys: bool = row.has("column")
	var m: Dictionary = marks["keys" if keys else "rows"]
	var at: Array = m["at"][row["column"]] if keys else m["at"]
	var down := index - KEYS_LEFT if keys and row["column"] == 1 else index
	var chosen := index == selected and not on_tabs
	var line := Control.new()
	line.position = Vector2(at[0], int(at[1]) + down * int(m["step"])) * Book.PX
	line.size = Vector2(m["wide"], m["tall"]) * Book.PX
	line.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	line.set_meta("chosen", chosen)  # What play.py's `focus` reads (PlayBridge.chosen).
	line.gui_input.connect(_on_row_click.bind(index))
	list.add_child(line)
	var ink := UiStyle.LAMP if chosen else UiStyle.INK
	var label: Dictionary = m["alone" if row.has("act") else "label"]
	if _slides(row):  # Its name keeps clear of its line.
		var box: Array = label["box"]
		label = label.merged({"box": [box[0], box[1], m["line"][0] - box[0] - 3.0, box[3]]}, true)
	word(line, label, Text.t(String(row["label"])), ink, chosen).name = "label"
	var value := Text.t(String(row["value"]))
	if _slides(row):
		var piece: Dictionary = Book.doc("ledger/ledger")["pieces"]
		var from := Vector2(m["line"][0], m["line"][1])
		line.add_child(Book.drawn(art("ledger/line"), from))
		var track: Array = piece["line"]["track"]
		var bead := Vector2(roundf(lerpf(track[0], track[1], float(row["share"]))), track[2])
		line.add_child(Book.drawn(art("ledger/bead"), from + bead - Vector2(piece["bead"]["middle"][0], piece["bead"]["middle"][1])))
		word(line, m["share"], value, ink)
	elif row.has("switch"):
		line.add_child(Book.drawn(art("ledger/on" if row["switch"] else "ledger/off"), Vector2(m["stamp"][0], m["stamp"][1])))
		word(line, m["state"], value, ink if row["switch"] else UiStyle.FADED)
	elif row.has("rebind"):
		var cap := UiStyle.keycap("..." if listening == row["rebind"] else String(row["value"]), true)
		line.add_child(cap)
		cap.position = Vector2(m["cap"][0], m["cap"][1]) * Book.PX - Vector2(cap.get_combined_minimum_size().x, cap.get_combined_minimum_size().y / 2.0).round()
	elif value != "":
		word(line, m["value"], value, ink, true)
	if chosen:
		_pen = Book.stretched("first/loop", float(m["wide"]), Vector2(0, (float(m["tall"]) - 16.0) / 2.0), 3)
		line.add_child(_pen)


## The choice moved: the pen draws its loop round the row.
func _draw_loop() -> void:
	_refresh()
	if not on_tabs and not GameState.settings.reduce_motion:
		var pen := _pen
		pen.create_tween().tween_method(func(step: int) -> void: pen.region_rect = Book.frame("first/loop", step), 0, 3, STROKE_S)


## "" follows the system's language: shown as what that is.
func _language_name(code: String) -> String:
	if Text.LANGUAGES.has(code):
		return Text.LANGUAGES[code]
	return tr("System (%s)") % Text.LANGUAGES[Text.language_for("")]


## The next language (or the system's), spoken at once: the town reloads in
## it, Options open again on this row over what they were over.
func _language(step: int) -> void:
	var choices: Array = [""] + Text.LANGUAGES.keys()
	var settings := GameState.settings
	settings.language = choices[wrapi(choices.find(settings.language) + step, 0, choices.size())]
	settings.save_file()
	Text.apply(settings.language)
	GameState.save_now()
	back_at = selected
	back_tab = tab
	reload_world()


## A press on a row does what E does; on a slider's line it puts the bead
## there, and held, takes it along.
func _on_row_click(event: InputEvent, index: int) -> void:
	var click := event as InputEventMouseButton
	var pressed := click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT
	var held := event as InputEventMouseMotion
	if not pressed and not (held != null and held.button_mask & MOUSE_BUTTON_MASK_LEFT and _slides(rows[index])):
		return
	selected = index
	on_tabs = false
	listening = ""
	if not _slides(rows[index]):
		_act(1)
		return
	var track: Array = Book.doc("ledger/ledger")["pieces"]["line"]["track"]
	var at := (event as InputEventMouse).position.x / Book.PX - float(marks["rows"]["line"][0])
	var steps := roundi(inverse_lerp(track[0], track[1], at) * 10.0) - roundi(float(rows[index]["share"]) * 10.0)
	if steps != 0 and at > 0.0:
		_act(steps)
	else:
		_refresh()


## A click on a tab opens it.
func _on_tab_click(event: InputEvent, at: int) -> void:
	var click := event as InputEventMouseButton
	if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		turn(at - tab)


func _input(event: InputEvent) -> void:
	super(event)
	# While a rebind is armed the next key is the binding, before anything
	# else can take it (Escape cancels).
	var pressed := event as InputEventKey
	if listening == "" or pressed == null or not pressed.pressed or pressed.echo:
		return
	get_viewport().set_input_as_handled()
	var key: int = pressed.physical_keycode if pressed.physical_keycode != 0 else pressed.keycode
	# A key with a fixed job keeps it (PIX-201): one key, one thing.
	var taken := Controls.fixed_use(key, listening)
	if key != KEY_ESCAPE and taken != "":
		status.text = Text.t("%s already does %s. Choose another key.") % [Controls.key_label(key), taken]
	elif key != KEY_ESCAPE:
		var settings := GameState.settings
		var named := Text.t(Controls.BINDABLE[listening][0])
		var swapped := Controls.taken_from(settings.bindings, listening, key)
		var old_key := Controls.key_for(listening, settings.bindings)
		var before := settings.bindings
		settings.bindings = Controls.rebind(settings.bindings, listening, key)
		settings.save_file()
		Controls.apply(settings.bindings)
		status.text = Text.t("%s is now %s.") % [named, Controls.key_label(key)]
		if swapped != "":
			status.text = Text.t("%s is now %s, and %s takes %s.") % [named, Controls.key_label(key), Text.t(Controls.BINDABLE[swapped][0]), Controls.key_label(old_key)]
		for moved: String in Controls.own_moves(before, settings.bindings):
			status.text += " " + moved
	listening = ""
	_refresh()


func _command(event: InputEvent) -> Callable:
	var command := Callable()
	if event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		command = _move.bind(-1)
	elif event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		command = _move.bind(1)
	elif event.is_action_pressed("move_left") or event.is_action_pressed("move_right"):
		var by := -1 if event.is_action_pressed("move_left") else 1
		# A key's row has nothing to adjust (PIX-484: left and right armed a
		# rebind, as E does): they cross to the other column.
		command = turn.bind(by) if on_tabs else (_cross if rows[selected].has("column") else _act.bind(by))
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		# On the tabs E goes down into the rows, as down does.
		command = _move.bind(1) if on_tabs else _press
	return command


## The tab `by` on from the one shown, the tabs chosen.
func turn(by: int) -> void:
	tab = wrapi(tab + by, 0, TABS.size())
	listening = ""
	on_tabs = true
	selected = 0
	status.text = ""
	_refresh()


## E on the chosen row: a switch flips, a key waits for its new one. On a
## slider it does nothing (PIX-484: it raised the volume a tenth, which
## left and right are for).
func _press() -> void:
	if not _slides(rows[selected]):
		_act(1)


## From a key's row to the row level with it in the other column.
func _cross() -> void:
	status.text = ""
	selected = mini(selected + KEYS_LEFT, rows.size() - 1) if selected < KEYS_LEFT else selected - KEYS_LEFT
	_draw_loop()


## Down from the tabs to the first row (up, to the last), along the rows,
## and past either end back up to the tabs.
func _move(step: int) -> void:
	# What the last rebind said was about the row left (PIX-571: "Codex is
	# now F." stood by whatever row was chosen next).
	status.text = ""
	if on_tabs:
		on_tabs = false
		selected = 0 if step > 0 else rows.size() - 1
	elif selected + step < 0 or selected + step >= rows.size():
		on_tabs = true
	else:
		selected += step
	_draw_loop()


func _act(direction: int) -> void:
	var row: Dictionary = rows[selected]
	if row.has("adjust"):
		row["adjust"].call(direction)
	elif row.has("rebind"):
		listening = row["rebind"]
		status.text = ""
	elif row.has("act"):
		row["act"].call()
	_refresh()


## A slider ("music", "sfx" or "ambience") a tenth up or down.
func _volume(direction: int, bus: String) -> void:
	var settings := GameState.settings
	var key := bus + "_volume"
	settings.set(key, clampf(snappedf(float(settings.get(key)) + direction * 0.1, 0.1), 0.0, 1.0))
	settings.save_file()
	Sound.apply_volumes()
	if bus == "sfx":
		Sound.play("ui_volume")


## The other soundtrack, heard at once (`Sound.set_soundtrack`).
func _soundtrack(_direction: int) -> void:
	var settings := GameState.settings
	settings.soundtrack = GameSettings.SOUNDTRACKS[1 - GameSettings.SOUNDTRACKS.find(settings.soundtrack)]
	settings.save_file()
	Sound.set_soundtrack(settings.soundtrack)


func _flip(_direction: int, setting: String) -> void:
	var settings := GameState.settings
	settings.set(setting, not settings.get(setting))
	settings.save_file()
	Sound.apply_volumes()
	if world != null:
		world.screens.apply_video()


func _reset_keys() -> void:
	GameState.settings.bindings = {}
	GameState.settings.save_file()
	Controls.apply({})
	_name_keys()
	status.text = "Keys are back to the defaults."
