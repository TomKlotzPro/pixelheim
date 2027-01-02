class_name HudMenu
extends PanelContainer
## areas: screen
## The menu of screens, open over the book: every screen by its icon, its name
## and its key, the points waiting to be spent and the
## better gear waiting to be worn counted beside it, and for a pad
## the skills and the quick slot it has no button for. The mouse, a finger, a pad or the arrows
## choose a line.

const SCREENS := [
	["inventory", "Pack"], ["map", "Map"], ["stats", "Stats"],
	["skills", "Skills"], ["animal", "Your animal"], ["codex", "Codex"], ["journal", "Journal"],
	["photo", "Postcard"],
	# Options and the saves, for a finger: it had no way to them.
	["menu", "Pause"],
]
## What the menu's icons stand in (32: 16 at 2x).
const ICON := 32

var dock: HudDock
var menu_rows := {}
## The menu's lines in order (the screens, skills 4-6, the last quick slot), and the one a
## pad or the arrows are on, -1 when the mouse opened it.
var menu_lines: Array[Dictionary] = []
var menu_focus := -1
## The line under the mouse: lit as focus is, without taking the
## keys the way a pad's focus does.
var menu_hover := -1


func _init(of: HudDock) -> void:
	dock = of


## An icon, a name and a key each, points waiting in rubric red; the
## line chosen or under the mouse lit.
func _ready() -> void:
	add_theme_stylebox_override("panel", UiStyle.window(12))
	visible = false
	# Over the battle log and a message, which rise from the dock.
	z_index = 5
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 2)
	add_child(lines)
	for screen: Array in SCREENS:
		var open := func() -> void:
			close_menu()
			dock.world.screens.open_screen(screen[0])
		var row := _menu_line(lines, open, ItemIcons.screen(screen[0]))
		row["id"] = screen[0]
		menu_rows[screen[0]] = {"cap": row["cap"], "word": row["word"], "name": screen[1], "row": row}
	# Skills 4-6, for a pad with no keys for them.
	for index: int in [3, 4, 5]:
		var cast := func() -> void:
			close_menu()
			dock.world.player.skills.press_skill(index)
		var row := _menu_line(lines, cast, null)
		row["skill"] = index
		row["id"] = "skill%d" % (index + 1)
	# And the quick slot it has none for.
	_menu_line(lines, func() -> void:
		close_menu()
		dock.world.player.health.press_quick(2), null)["id"] = "quick_3"
	_show_focus()


## Whether the menu lists the skill on dock key `index` + 1: for a pad,
## which has no buttons for keys 4-6, and only once a skill sits there.
static func menu_skill_shown(pad: bool, docked: Array, index: int) -> bool:
	return pad and index < docked.size() and not (docked[index] as Dictionary).is_empty()


## One line of the menu: an icon, a word and its keycap, clicked or chosen
## to `run`; the mouse over it lights it.
func _menu_line(lines: VBoxContainer, run: Callable, icon: Texture2D) -> Dictionary:
	var line := PanelContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_STOP
	UiStyle.clicks(line, run)
	var at := menu_lines.size()
	line.mouse_entered.connect(func() -> void:
		menu_hover = at
		_show_focus()
	)
	line.mouse_exited.connect(func() -> void:
		if menu_hover == at:
			menu_hover = -1
			_show_focus()
	)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(row)
	var art := TextureRect.new()
	art.texture = icon
	art.custom_minimum_size = Vector2(ICON, ICON)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(art)
	var word := UiStyle.label("", 16, UiStyle.INK)
	word.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(word)
	var cap := UiStyle.keycap("", true)
	cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(cap)
	lines.add_child(line)
	var entry := {"line": line, "cap": cap, "word": word, "art": art, "run": run}
	menu_lines.append(entry)
	return entry


## Whether the menu has the pad's (or the arrows') attention now.
func steering() -> bool:
	return menu_focus >= 0 and visible


func close_menu() -> void:
	visible = false
	dock.light_book()
	menu_focus = -1
	menu_hover = -1


## The chosen line (or, with none, the one under the mouse) on a rubric
## card, its word in rubric red; the rest plain on the page; points waiting
## in rubric red too.
func _show_focus() -> void:
	var lit := menu_focus if menu_focus >= 0 else menu_hover
	for index in menu_lines.size():
		var row: Dictionary = menu_lines[index]
		var on := index == lit
		var rim := UiStyle.LAMP if on and menu_focus >= 0 else UiStyle.RIM if on else Color(0, 0, 0, 0)
		row["line"].add_theme_stylebox_override("panel", UiStyle.box(Color(UiStyle.CARD, 1.0 if on else 0.0), rim, 4))
		var waiting: bool = row.get("waiting", false)
		row["word"].add_theme_color_override("font_color", UiStyle.LAMP if on or waiting else UiStyle.INK)


## A click on the wax that counts what waits: the page it waits on, or the menu,
## which says in red where, when it is on several.
func open_waiting() -> void:
	dock.refresh()
	var on: Array = menu_lines.filter(func(row: Dictionary) -> bool: return row.get("waiting", false))
	if on.size() == 1:
		on[0]["run"].call()
	else:
		toggle_menu()


func toggle_menu() -> void:
	if not visible:
		dock.refresh()
	visible = not visible
	menu_focus = -1
	menu_hover = -1
	dock.light_book()
	_show_focus()
	dock.place()


## Its words and caps from the hero and the keys as they are (HudDock.refresh):
## the points waiting to be spent and the gear to be worn, in all.
func refresh_menu() -> int:
	var hero := GameState.hero
	var keys := GameState.settings.bindings
	var waiting_all := 0
	for screen: String in menu_rows:
		var line: Dictionary = menu_rows[screen]
		var key := _screen_key(screen, keys)
		UiStyle.keycap_text(line["cap"], key)
		line["cap"].visible = key != ""
		# A whole tree's spare points are spent in Stats.
		var waiting := hero.stat_points + (hero.skill_points if Skills.beyond_open(hero) else 0) if screen == "stats" else (hero.skill_points if screen == "skills" and Skills.tree_open(hero) else 0)
		if screen == "inventory":
			waiting = GameState.trade.better_waiting().size()
		elif screen == "animal":
			waiting = Pets.waiting(GameState.settlement)
		waiting_all += waiting
		line["word"].text = Text.t(line["name"]) + ("  +%d" % waiting if waiting > 0 else "")
		line["row"]["waiting"] = waiting > 0
	# Skills 4-6 by name, only for a pad (it has no buttons for
	# them) and only once learned: on a keyboard 4-6 are keys, and a menu of
	# screens listing attacks reads oddly.
	var docked := Skills.docked(hero)
	for row: Dictionary in menu_lines:
		if not row.has("skill"):
			continue
		var index: int = row["skill"]
		var has: bool = index < docked.size() and not (docked[index] as Dictionary).is_empty()
		row["line"].visible = menu_skill_shown(Controls.pad, docked, index)
		UiStyle.keycap_text(row["cap"], str(index + 1))
		# A pad chooses them here: the number row's cap is no key of its.
		row["cap"].visible = not Controls.pad
		row["word"].text = String(docked[index].get("name", "")) if has else ""
		row["art"].texture = ItemIcons.skill(docked[index]["name"]) if has else null
	var last: Dictionary = menu_lines[-1]
	var holds := GameState.upkeep.quick(2)
	last["line"].visible = Controls.pad and int(holds["left"]) > 0
	last["cap"].visible = false
	last["word"].text = Text.count(int(holds["left"]), Catalog.item_name(holds["id"])) if int(holds["left"]) > 0 else ""
	last["art"].texture = ItemIcons.texture(holds["id"]) if int(holds["left"]) > 0 else null
	_show_focus()
	return waiting_all


## A screen's key on its menu line: the keyboard's, or a pad's button when
## the screen has one of its own (the pack's Y). The rest a pad opens from
## this menu: their lines carry no cap (they read I, C, K...).
func _screen_key(screen: String, keys: Dictionary) -> String:
	if not Controls.pad:
		return Controls.key_label(KEY_ESCAPE if screen == "menu" else Controls.key_for(screen, keys))
	var button := String(Controls.PAD_NAMES.get(screen, ""))
	return "" if button == Controls.PAD_NAMES["dock_menu"] else button


func _unhandled_input(event: InputEvent) -> void:
	# The pad's Back opens the menu with its first line chosen.
	if event.is_action_pressed("dock_menu"):
		get_viewport().set_input_as_handled()
		if visible:
			close_menu()
		else:
			dock.refresh()
			visible = true
			menu_focus = 0
			dock.light_book()
			dock.place()
		_show_focus()
		return
	# The menu closes on Esc before the pause menu would open.
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu")):
		get_viewport().set_input_as_handled()
		close_menu()
		_show_focus()
		return
	if not steering():
		return
	for step: Array in [["move_up", -1], ["move_down", 1]]:
		if event.is_action_pressed(step[0]):
			get_viewport().set_input_as_handled()
			# Past the lines hidden (a keyboard's skills), to the next one shown.
			for _tries in menu_lines.size():
				menu_focus = posmod(menu_focus + int(step[1]), menu_lines.size())
				if (menu_lines[menu_focus]["line"] as Control).visible:
					break
			_show_focus()
			Sound.play("ui_tick")
			return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		var run: Callable = menu_lines[menu_focus]["run"]
		menu_focus = -1
		run.call()
		return
	# Nothing else reaches the world while the pad is in the menu.
	if event.is_action_pressed("attack") or event.is_action_pressed("dodge") or event.is_action_pressed("move_left") or event.is_action_pressed("move_right"):
		get_viewport().set_input_as_handled()
