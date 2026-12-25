class_name HudDock
extends Control
## areas: screen
## The hero's own HUD, in small dark pieces in the screen's bottom corners, so
## the world is what is seen first. At the left a plate holds the level, the
## gold, health and energy in framed bars (PIX-388) and experience as a strip
## along its foot. At the right stands the Menu and, beside it, the skills
## (each on its number key, no slot for an empty key) and the potions left
## (PIX-694). In calm play the skills and the potions fade away (`rests`) and
## come back the moment they matter; the plate and the Menu always stand, and
## Options keeps it all. The menu opens a panel of every screen, an icon, a
## name and a key each, and counts points waiting to be spent.

## Between the HUD's corner pieces and the screen's edges, in canvas pixels.
const EDGE := Vector2(24, 16)
## Between the potion's slot and the Menu; wider on touch, where a tap on the
## slot is the only way to drink and one just off it opened the Menu.
const MENU_GAP := 14
const MENU_GAP_TOUCH := 40
## A bar's frame, the kit's; its strip fills the frame's content rect.
const BAR := Vector2(120, 20)
const XP_HEIGHT := 8
## Calm this long, the skills and the potions rest; how fast they go, and
## how fast they are back.
const REST_AFTER_S := 4.0
const REST_FADE_S := 0.4
const WAKE_FADE_S := 0.08
## A skill's icon room in its slot (PIX-388): the slot is this and its
## frame.
const FACE := 36
## A skill's key on a dark tag (UiStyle.tag), standing TAG_RISE above the
## slot's outer edge.
const TAG_RISE := 10
const BARS := {
	"hp": [Color("d8433f"), Color("ff8a80")],
	"mp": [Color("4f7cff"), Color("9fc0ff")],
	"en": [Color("5cbf4a"), Color("a6ea8a")],
	"xp": [Color("e8b33a"), Color("ffe08a")],
}
## The HP bar while an ailment wears on the hero (PIX-484: poison drained
## them with nothing on the bar): the colour of its numbers over their head.
const AILING := {
	"poison": [Color("b455c9"), Color("e8b0f2")],
	"burn": [Color("e8862a"), Color("ffc27a")],
}
## A slot whose key did nothing (refuse): lit red, back in this long.
const REFUSED := Color(1.9, 0.75, 0.7)
const REFUSED_S := 0.3
## Below a quarter of health (PIX-210) the bar beats like a heart (held
## bright under reduced motion) and, in a fight, a quiet heartbeat sounds.
const LOW_HP := 0.25
const HEARTBEAT_S := 0.9
const SCREENS := [
	["inventory", "Pack"], ["map", "Map"], ["stats", "Stats"],
	["skills", "Skills"], ["codex", "Codex"], ["journal", "Journal"],
]
## What the menu's icons stand in (32, Shade's 16 at 2x).
const ICON := 32
## The skills a pad has buttons for (LB and the triggers); 4-6 it takes
## from the menu.
const PAD_SKILLS := 3

var world: World
## The hero's plate, at the bottom left.
var plate: PanelContainer
## Over the hero's bars in their plate, empty and hidden: where a
## companion's health bar goes (show it once it holds one).
var company: VBoxContainer
var level_label: Label
var purse: HBoxContainer
var bars := {}
var xp_fill: ColorRect
var xp_track: ColorRect
var slots: Array[Dictionary] = []
## The skills and the potion, left of the Menu: what rests in calm play.
var skills_row: HBoxContainer
## Seconds since they last mattered (busy, wake), and the hero's health a
## frame ago.
var calm := 0.0
var _hp_was := 0
## The potion's slot, after the skills', and the place `refuse` knows it by.
const POTION := -1
var potion := {}
## The potion to drink now, how many are left and what it mends (refresh),
## and what the slot shows of them.
var _potion_now: Array = ["", 0, 0]
var _potion_shown: Array = []
var menu_button: Button
## The Menu's key on its top edge as a skill's is, the pad's Back, shown
## while a pad plays (the keyboard has none: its screens each have their
## own, listed in it).
var menu_key: Panel
var menu: PanelContainer
var menu_rows := {}
## The menu's lines in order (the screens, then skills 4-6), and the one a
## pad or the arrows are on, -1 when the mouse opened it (PIX-215).
var menu_lines: Array[Dictionary] = []
var menu_focus := -1
## The line under the mouse (PIX-388): lit as focus is, without taking the
## keys the way a pad's focus does.
var menu_hover := -1
var _shown: Array = []
## The skills on the keys, and the hash of what they were worked out from.
var _docked: Array = []
var _known := 0
var _beat_left := 0.0
var _low := false
var _xp_share := 0.0
## When the skills' shared turn began (PIX-388: the slots' sweep), in
## GameClock.played seconds; -1 while the hero may cast.
var _turn_from := -1.0
var _pad_shown := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	plate = PanelContainer.new()
	plate.add_theme_stylebox_override("panel", UiStyle.plate(10))
	plate.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(plate)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(column)
	company = VBoxContainer.new()
	company.mouse_filter = Control.MOUSE_FILTER_IGNORE
	company.visible = false
	column.add_child(company)
	column.add_child(_hero())
	column.add_child(_xp_line())
	skills_row = _skills()
	add_child(skills_row)
	add_child(_menu_plank())
	_build_menu()
	refresh()
	for piece: Control in [plate, skills_row, menu_button, menu]:
		piece.resized.connect(_place)
	_place.call_deferred()


## The plate in the bottom left corner, the Menu in the right one with the
## skills at its left, the tags hanging from their slots level with both
## feet; the menu opens over them.
func _place() -> void:
	var foot := 720.0 - EDGE.y
	plate.position = Vector2(EDGE.x, foot - plate.size.y)
	menu_button.position = Vector2(1280 - EDGE.x - menu_button.size.x, foot - menu_button.size.y)
	var gap := MENU_GAP_TOUCH if Touch.enabled() else MENU_GAP
	skills_row.position = Vector2(menu_button.position.x - gap - skills_row.size.x, foot - TAG_RISE - skills_row.size.y)
	menu.position = Vector2(1280 - EDGE.x - menu.size.x, top() - menu.size.y - 4)


## Where the pieces begin, resting or not, for what stands above them (the
## battle log, messages) and for the camera, which so never moves as they
## come and go.
func top() -> float:
	return minf(plate.position.y, skills_row.position.y - TAG_RISE)


## The pieces that stand on the screen now, for a screen's words to keep off:
## none while a talk or the dawn puts the dock aside.
func pieces() -> Array[Control]:
	if not is_visible_in_tree() or modulate.a <= 0.0:
		return []
	var out: Array[Control] = [plate, menu_button]
	if skills_row.modulate.a > 0.0:
		out.append(skills_row)
	return out


## Whether the skills and the potions step aside: calm for REST_AFTER_S,
## and nothing keeps them (Options, or a phone: its pad has no button to
## drink with, the potion's slot is it).
static func rests(calm_for: float, kept: bool) -> bool:
	return calm_for >= REST_AFTER_S and not kept


## Something they show has changed, or a key of theirs was pressed.
func wake() -> void:
	calm = 0.0


## Whether they are needed as things stand: a fight, less than half the
## hero's health (when the heal key is taught), a cast still holding the
## next, a new skill's hint up, the story's two nights (the first teaches
## the keys), the menu open or the mouse over them.
func busy() -> bool:
	var hero := GameState.hero
	var story := GameState.progression
	return world.foes.in_fight() or not world.player.skill_ready \
		or hero.hp * 2 < int(hero.stats["maxHp"]) \
		or (world.messages != null and world.messages.hint_up().begins_with("skill")) \
		or story.prologue != Prologue.DONE or story.bells != Bells.NONE \
		or menu.visible or skills_row.get_rect().has_point(get_local_mouse_position())


## The skills and the potions back at once, or gone softly. Asked before
## the slots are drawn, so what changes there wakes them the frame after.
func _rest(delta: float) -> void:
	var hp := GameState.hero.hp
	calm = 0.0 if hp < _hp_was or busy() else calm + delta
	_hp_was = hp
	var resting := rests(calm, GameState.settings.hud_always or Touch.enabled())
	var pace := 1.0 if GameState.settings.reduce_motion else delta / (REST_FADE_S if resting else WAKE_FADE_S)
	skills_row.modulate.a = move_toward(skills_row.modulate.a, 0.0 if resting else 1.0, pace)


## Experience: a strip along the plate's foot (PIX-388): the dark outline, a
## wooden trough, the gold fill lit along its top; its numbers under the mouse.
func _xp_line() -> Control:
	xp_track = ColorRect.new()
	xp_track.color = UiStyle.NIGHT
	xp_track.custom_minimum_size = Vector2(0, XP_HEIGHT)
	xp_track.mouse_filter = Control.MOUSE_FILTER_STOP
	xp_track.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var trough := ColorRect.new()
	trough.color = UiStyle.WOOD_DARK
	trough.set_anchors_preset(Control.PRESET_FULL_RECT)
	trough.offset_left = 2
	trough.offset_top = 2
	trough.offset_right = -2
	trough.offset_bottom = -2
	trough.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xp_track.add_child(trough)
	xp_fill = ColorRect.new()
	xp_fill.color = BARS["xp"][0]
	xp_fill.position = Vector2(2, 2)
	xp_fill.size = Vector2(0, XP_HEIGHT - 4)
	xp_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xp_track.add_child(xp_fill)
	var shine := ColorRect.new()
	shine.color = BARS["xp"][1]
	shine.size = Vector2(0, 2)
	shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xp_fill.add_child(shine)
	xp_track.resized.connect(_draw_xp)
	return xp_track


## The hero: the level over the gold, then health and energy.
func _hero() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var worth := _lines()
	row.add_child(worth)
	level_label = UiStyle.strong("", 12, UiStyle.GOLD)
	worth.add_child(level_label)
	purse = UiStyle.purse(0)
	worth.add_child(purse)
	var lines := _lines()
	row.add_child(lines)
	for key: String in ["hp", "res"]:
		lines.add_child(_bar(key))
	return row


func _lines() -> VBoxContainer:
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 0)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return lines


## A bar in a frame (PIX-388): the kit's, or a brass rim drawn here; inside
## it a dark trough and the fill with a lit top edge; its tag before it and
## its numbers after, on the plate where they read.
func _bar(key: String) -> Control:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 6)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tag := UiStyle.strong("", 12, UiStyle.DUSK)
	tag.custom_minimum_size = Vector2(28, 0)
	line.add_child(tag)
	var style := UiStyle.bar_frame()
	var frame := Panel.new()
	frame.add_theme_stylebox_override("panel", style)
	frame.custom_minimum_size = BAR
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inset := Vector2(style.content_margin_left, style.content_margin_top)
	var inner := BAR - inset - Vector2(style.content_margin_right, style.content_margin_bottom)
	var trough := ColorRect.new()
	trough.color = UiStyle.WOOD_DARK
	trough.position = inset
	trough.size = inner
	frame.add_child(trough)
	var fill := ColorRect.new()
	fill.position = inset
	fill.size = inner
	frame.add_child(fill)
	var shine := ColorRect.new()
	shine.size = Vector2(inner.x, 2)
	fill.add_child(shine)
	line.add_child(frame)
	var value := UiStyle.label("", 12, UiStyle.CREAM)
	value.custom_minimum_size = Vector2(56, 0)
	line.add_child(value)
	bars[key] = {"tag": tag, "fill": fill, "shine": shine, "value": value, "inner": inner.x}
	return line


## A slot per skill key, unseen while it holds none: the skill's icon
## (Shade's, ItemIcons) in a dark slot, rimmed in brass when it can be cast;
## its key on a dark tab over its top edge; after a cast a veil over every
## icon draws back up as the skills' shared turn runs out (PIX-388). A click
## casts it too. A skill with no icon shows its initials. After them, the
## potion's.
func _skills() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for index in Controls.SKILL_KEYS.size():
		slots.append(_slot(row, func() -> void: world.player.press_skill(index)))
		_key_tag(index)
	# The potion the heal key drinks (PIX-694), a little apart: how many are
	# left stands where a skill's cost does.
	var gap := Control.new()
	gap.custom_minimum_size.x = 4
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(gap)
	potion = _slot(row, func() -> void: world.player.press_heal())
	return row


## One slot added to `row`, a click on it doing as its key does (`press`).
func _slot(row: Control, press: Callable) -> Dictionary:
	# How far in the icon sits: the slot's frame.
	var inset := UiStyle.dark_slot(false).content_margin_left
	var slot := PanelContainer.new()
	slot.mouse_filter = Control.MOUSE_FILTER_STOP
	# Its tooltip is a window that samples as its owner does: crisp (PIX-384).
	slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	slot.gui_input.connect(func(event: InputEvent) -> void:
		var click := event as InputEventMouseButton
		if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
			press.call()
	)
	var face := Control.new()
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# The icon's room: the slot grows round it in its frame (PIX-385).
	face.custom_minimum_size = Vector2(FACE, FACE)
	slot.add_child(face)
	var mark := UiStyle.strong("", 16, UiStyle.CREAM)
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mark.set_anchors_preset(Control.PRESET_FULL_RECT)
	mark.offset_top = 6
	face.add_child(mark)
	var art := TextureRect.new()
	art.custom_minimum_size = Vector2(32, 32)
	art.size = Vector2(32, 32)
	art.position = Vector2(2, 2)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.add_child(art)
	var veil := ColorRect.new()
	veil.color = Color(UiStyle.NIGHT, 0.6)
	veil.size = Vector2(FACE, 0)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.add_child(veil)
	# The key on a dark tag over the middle of the slot's top edge, as the
	# pack's tabs count theirs: a fixed rise from the slot's outer edge,
	# so it sits on the frame, clear of the icon, in either look; a
	# pad's button once a pad plays (refresh).
	var key := UiStyle.tag("")
	key.anchor_left = 0.5
	key.anchor_right = 0.5
	key.offset_top = -inset - TAG_RISE
	key.offset_bottom = key.offset_top + key.custom_minimum_size.y
	face.add_child(key)
	# What it costs on a tag at the slot's foot corner, the key's rise
	# below its outer edge, clear of the icon (PIX-442); a dearer number
	# grows leftwards, inside the slot.
	var cost := UiStyle.tag("")
	cost.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	cost.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	cost.grow_vertical = Control.GROW_DIRECTION_BEGIN
	cost.offset_left = inset
	cost.offset_right = inset
	cost.offset_top = inset + TAG_RISE
	cost.offset_bottom = inset + TAG_RISE
	face.add_child(cost)
	row.add_child(slot)
	return {"slot": slot, "mark": mark, "art": art, "veil": veil, "key": key, "cost": cost}


## A slot's key on its tag, centred over the slot: the number row's digit,
## or while a pad plays its button for skills 1-3 (Controls.PAD_NAMES) and
## none for 4-6, which the pad takes from the menu (PIX-388).
func _key_tag(index: int) -> void:
	var key: Panel = slots[index]["key"]
	var shown := str(index + 1)
	if Controls.pad:
		shown = String(Controls.PAD_NAMES["skill_%d" % (index + 1)]) if index < PAD_SKILLS else ""
	_tag_key(key, shown)


func _tag_key(key: Panel, shown: String) -> void:
	key.visible = shown != ""
	UiStyle.tag_text(key, shown)
	key.offset_left = -key.custom_minimum_size.x / 2.0
	key.offset_right = key.custom_minimum_size.x / 2.0


## The menu of screens, on a dark plank like the plates'.
func _menu_plank() -> Button:
	menu_button = UiStyle.button("Menu", toggle_menu)
	for state: String in ["normal", "hover", "pressed"]:
		menu_button.add_theme_stylebox_override(state, UiStyle.dark_slot(state != "normal", 10))
	for ink: String in ["font_hover_color", "font_pressed_color"]:
		menu_button.add_theme_color_override(ink, UiStyle.GOLD)
	menu_key = UiStyle.tag("")
	menu_key.anchor_left = 0.5
	menu_key.anchor_right = 0.5
	menu_key.offset_top = -TAG_RISE
	menu_key.offset_bottom = menu_key.offset_top + menu_key.custom_minimum_size.y
	menu_button.add_child(menu_key)
	return menu_button


## The panel of screens over the Menu (PIX-388): an icon, a
## name and a key each, points waiting in rubric red; the line chosen or
## under the mouse lit.
func _build_menu() -> void:
	menu = PanelContainer.new()
	menu.add_theme_stylebox_override("panel", UiStyle.window(12))
	menu.visible = false
	# Over the battle log and a message, which rise from the dock.
	menu.z_index = 5
	add_child(menu)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 2)
	menu.add_child(lines)
	for screen: Array in SCREENS:
		var open := func() -> void:
			menu.visible = false
			world.open_screen(screen[0])
		var row := _menu_line(lines, open, ItemIcons.screen(screen[0]))
		row["id"] = screen[0]
		menu_rows[screen[0]] = {"cap": row["cap"], "word": row["word"], "name": screen[1], "row": row}
	# Skills 4-6, for a pad with no keys for them (PIX-215).
	for index: int in [3, 4, 5]:
		var cast := func() -> void:
			_close_menu()
			world.player.press_skill(index)
		var row := _menu_line(lines, cast, null)
		row["skill"] = index
		row["id"] = "skill%d" % (index + 1)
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
	line.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	line.gui_input.connect(func(event: InputEvent) -> void:
		var click := event as InputEventMouseButton
		if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
			run.call()
	)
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
	return menu_focus >= 0 and menu.visible


func _close_menu() -> void:
	menu.visible = false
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


func toggle_menu() -> void:
	if not menu.visible:
		refresh()
	menu.visible = not menu.visible
	menu_focus = -1
	menu_hover = -1
	_show_focus()
	_place()


func _process(delta: float) -> void:
	_warn_low_hp(delta)
	_rest(delta)
	var colors := hp_colors()
	if bars["hp"]["fill"].color != colors[0]:
		bars["hp"]["fill"].color = colors[0]
		bars["hp"]["shine"].color = colors[1]
	# The keys a pad or a keyboard shows follow the hands (PIX-388: the Menu's cap).
	if Controls.pad != _pad_shown:
		wake()
		refresh()
	# The skills change state on their own (a cast spent, energy back), so the
	# slots follow every frame, redrawn only when something changed.
	var hero := GameState.hero
	# What the hero put on each key (PIX-190), an empty key where there's none;
	# worked out again only as what it comes from changes.
	var known := [hero.role_id, hero.skill_nodes, hero.skill_dock, HeroRules.walked(hero), hero.stats.get("maxMp")].hash()
	if known != _known:
		_known = known
		_docked = Skills.docked(hero).slice(0, slots.size())
	var skills := _docked
	_sweep(skills)
	_show_potion()
	var states := skills.map(func(skill: Dictionary) -> bool:
		return not skill.is_empty() and Skills.cast_block(hero, skill) == "" and world.player.skill_ready
	)
	# Each cost and whether the hero is short of it, on its tag.
	var costs := skills.map(func(skill: Dictionary) -> Array:
		return [] if skill.is_empty() else [str(int(skill["mpCost"])), Skills.cant_pay(hero, skill)]
	)
	# The turn too: its end dims what still can't be cast (slot alpha below).
	var shown := [skills.map(func(skill: Dictionary) -> String: return skill.get("name", "")), states, _turn_from >= 0.0, costs]
	if shown == _shown:
		return
	_shown = shown
	wake()
	for index in slots.size():
		var slot: PanelContainer = slots[index]["slot"]
		var mark: Label = slots[index]["mark"]
		var has: bool = index < skills.size() and not skills[index].is_empty()
		var ready: bool = has and states[index]
		# Ready to cast: a brass rim; spent or too dear: its icon dim.
		slot.visible = has
		slot.add_theme_stylebox_override("panel", UiStyle.dark_slot(ready))
		var icon := ItemIcons.skill(skills[index]["name"]) if has else null
		var art: TextureRect = slots[index]["art"]
		art.texture = icon
		# The turn's veil says it while it runs; dimmed, a skill can't be cast
		# for itself. Never its key, washed out over snow, nor its cost, which
		# must read most when it's too dear (PIX-442).
		for piece: CanvasItem in [art, mark]:
			piece.modulate.a = 1.0 if ready or not has or _turn_from >= 0.0 else 0.55
		mark.text = _initials(skills[index]["name"]) if has and icon == null else ""
		slot.tooltip_text = _describe(skills[index]) if has else ""
		var cost: Panel = slots[index]["cost"]
		cost.visible = has
		if has:
			UiStyle.tag_text(cost, costs[index][0])
			(cost.get_node("words") as Label).add_theme_color_override("font_color", BARS["hp"][1] if costs[index][1] else UiStyle.CREAM)
	# Back to the width of the skills there are.
	skills_row.reset_size()


## The potion the heal key would drink now, how many are left (a red 0 and
## the icon dim with none) and the veil till the next one in a fight.
func _show_potion() -> void:
	var id: String = _potion_now[0]
	var gives: int = _potion_now[2]
	var wait: float = world.player.drink_wait()
	var turn := float(Bestiary.drink_rules()["cooldown"])
	(potion["veil"] as ColorRect).size.y = veil_height(FACE, turn - wait, turn)
	var shown := _potion_now + [wait > 0.0]
	if shown == _potion_shown:
		return
	_potion_shown = shown
	wake()
	var slot: PanelContainer = potion["slot"]
	slot.add_theme_stylebox_override("panel", UiStyle.dark_slot(id != "" and wait <= 0.0))
	(potion["art"] as TextureRect).texture = ItemIcons.texture(id if id != "" else "potion_hp")
	(potion["art"] as TextureRect).modulate.a = 1.0 if id != "" else 0.55
	slot.tooltip_text = "%s  -  %s" % [Catalog.item_name(id), Text.t("%d HP") % gives] if id != "" else Text.t("No potions left.")
	UiStyle.tag_text(potion["cost"], str(shown[1]))
	((potion["cost"] as Panel).get_node("words") as Label).add_theme_color_override("font_color", UiStyle.CREAM if id != "" else BARS["hp"][1])


## The HP bar's fill and shine now: an ailment's while one wears on the
## hero, else its own red.
func hp_colors() -> Array:
	var player: Variant = world.get("player") if world != null else null
	return AILING.get(player.ailments.wearing() if player != null else "", BARS["hp"])


## A skill's key pressed for nothing (PIX-484: not ready, too dear, no foe):
## its slot flashes red, whole, and settles.
func refuse(index: int) -> void:
	if index < POTION or index >= slots.size():
		return
	wake()
	var on: Dictionary = potion if index == POTION else slots[index]
	var slot: Control = on["slot"]
	var last: Tween = on.get("flash")
	if last != null and last.is_valid():
		last.kill()
	slot.modulate = REFUSED
	var flash := slot.create_tween()
	flash.tween_property(slot, "modulate", Color.WHITE, REFUSED_S)
	on["flash"] = flash


## The skills' shared turn after a cast (Player.SKILL_TURN): a veil over
## each skill's icon, drawing back up as the turn runs out.
func _sweep(skills: Array) -> void:
	if world.player.skill_ready:
		_turn_from = -1.0
	elif _turn_from < 0.0:
		_turn_from = GameClock.played()
	var high := veil_height(FACE, GameClock.played() - _turn_from, world.player.SKILL_TURN) if _turn_from >= 0.0 else 0.0
	for index in slots.size():
		var veil: ColorRect = slots[index]["veil"]
		var has: bool = index < skills.size() and not (skills[index] as Dictionary).is_empty()
		veil.size.y = high if has else 0.0


## The veil over a `full`-pixel icon `since` seconds into a `turn`: as tall
## as the share of the turn left, in whole art pixels (two canvas pixels).
static func veil_height(full: float, since: float, turn: float) -> float:
	return floorf(full * clampf(1.0 - since / turn, 0.0, 1.0) / 2.0) * 2.0


static func low_hp(hp: int, most: int) -> bool:
	return hp > 0 and hp < most * LOW_HP


## Low health's beat, 0 to 1 and back every HEARTBEAT_S: the bar's, and the
## screen's edges breathing with it (hurt_edge.gd, PIX-447).
static func beat() -> float:
	return 0.5 + 0.5 * sin(GameClock.seconds() * TAU / HEARTBEAT_S)


func _warn_low_hp(delta: float) -> void:
	var hero := GameState.hero
	var fill: ColorRect = bars["hp"]["fill"]
	var value: Label = bars["hp"]["value"]
	var low := low_hp(hero.hp, int(hero.stats["maxHp"]))
	if low != _low:
		_low = low
		value.add_theme_color_override("font_color", BARS["hp"][1] if low else UiStyle.CREAM)
	if not low:
		fill.modulate = Color.WHITE
		_beat_left = 0.0
		return
	var bright := Color(1.6, 1.5, 1.5)
	if GameState.settings.reduce_motion:
		fill.modulate = bright
	else:
		fill.modulate = Color.WHITE.lerp(bright, beat())
	if world != null and world.foes.in_fight():
		_beat_left -= delta
		if _beat_left <= 0.0:
			_beat_left = HEARTBEAT_S
			Sound.play("heartbeat")


## "Power Strike" -> "PS": what a slot shows until the skills have icons.
static func _initials(name: String) -> String:
	var letters := ""
	for word: String in name.split(" ", false):
		letters += word.left(1)
	return letters.left(2).to_upper()


func _describe(skill: Dictionary) -> String:
	var cost := "%d %s" % [skill["mpCost"], Skills.resource_label(GameState.hero.role_id)]
	if int(skill.get("hpCost", 0)) > 0:
		cost += Text.t(" +%d HP") % skill["hpCost"]
	return "%s  -  %s" % [skill["name"], cost]


## Everything again from the hero: called on any change GameState reports.
func refresh() -> void:
	var hero := GameState.hero
	var pack := GameState.pack
	level_label.text = Text.t("Lv %d") % hero.level
	UiStyle.purse_set(purse, pack.gold)
	var resource := Skills.resource_label(hero.role_id)
	_set_bar("hp", Text.t("HP"), hero.hp, int(hero.stats["maxHp"]), hp_colors())
	var stamina: bool = Catalog.role(hero.role_id)["resource"] == "endurance"
	_set_bar("res", resource, hero.mp, int(hero.stats["maxMp"]), BARS["en"] if stamina else BARS["mp"])
	_set_xp(hero.xp, hero.xp_to_next)
	var keys := GameState.settings.bindings
	var waiting_all := 0
	for screen: String in menu_rows:
		var line: Dictionary = menu_rows[screen]
		var key := _screen_key(screen, keys)
		UiStyle.keycap_text(line["cap"], key)
		line["cap"].visible = key != ""
		# A whole tree's spare points are spent in Stats (PIX-217).
		var waiting := hero.stat_points + (hero.skill_points if Skills.beyond_open(hero) else 0) if screen == "stats" else (hero.skill_points if screen == "skills" and Skills.tree_open(hero) else 0)
		waiting_all += waiting
		line["word"].text = Text.t(line["name"]) + ("  +%d" % waiting if waiting > 0 else "")
		line["row"]["waiting"] = waiting > 0
	# Skills 4-6 by name (PIX-215), only for a pad (it has no buttons for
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
	_show_focus()
	_pad_shown = Controls.pad
	for index in slots.size():
		_key_tag(index)
	_tag_key(potion["key"], Controls.say("{key:heal}"))
	var drink := GameState.upkeep.best_potion()
	_potion_now = [drink, GameState.upkeep.potions_left(), GameState.upkeep.mends(Catalog.item(drink)) if drink != "" else 0]
	_tag_key(menu_key, Controls.PAD_NAMES["dock_menu"] if _pad_shown else "")
	# Points to spend are counted on the Menu, in gold, so they're never missed.
	menu_button.text = Text.t("Menu") + ("  +%d" % waiting_all if waiting_all > 0 else "")
	menu_button.add_theme_color_override("font_color", UiStyle.GOLD if waiting_all > 0 else UiStyle.CREAM)
	# Back to the size their words need now (less gold, no points left).
	menu_button.reset_size()
	plate.reset_size()


## A screen's key on its menu line: the keyboard's, or a pad's button when
## the screen has one of its own (the pack's Y). The rest a pad opens from
## this menu: their lines carry no cap (PIX-388: they read I, C, K...).
func _screen_key(screen: String, keys: Dictionary) -> String:
	if not Controls.pad:
		return Controls.key_label(Controls.key_for(screen, keys))
	var button := String(Controls.PAD_NAMES.get(screen, ""))
	return "" if button == Controls.PAD_NAMES["dock_menu"] else button


func _set_bar(key: String, tag: String, value: int, most: int, colors: Array) -> void:
	var bar: Dictionary = bars[key]
	bar["tag"].text = tag
	bar["fill"].color = colors[0]
	bar["shine"].color = colors[1]
	# Whole art pixels: the fill grows two canvas pixels at a time.
	bar["fill"].size.x = floorf(float(bar["inner"]) * clampf(float(value) / maxi(1, most), 0.0, 1.0) / 2.0) * 2.0
	bar["shine"].size.x = bar["fill"].size.x
	bar["value"].text = "%d/%d" % [value, most]


## A level gained (PIX-211): the experience strip flashes bright and settles.
func flash_xp() -> void:
	var flash := xp_fill.create_tween()
	xp_track.modulate = Color(1.8, 1.7, 1.2)
	flash.tween_property(xp_track, "modulate", Color.WHITE, 0.9).set_ease(Tween.EASE_IN)


func _set_xp(xp: int, to_next: int) -> void:
	_xp_share = clampf(float(xp) / maxi(1, to_next), 0.0, 1.0)
	xp_track.tooltip_text = Text.t("XP %d/%d") % [xp, to_next]
	_draw_xp()


## The strip's fill at its width now (it's known once laid out).
func _draw_xp() -> void:
	var inner := maxf(0.0, xp_track.size.x - 4.0)
	xp_fill.size.x = floorf(inner * _xp_share / 2.0) * 2.0
	(xp_fill.get_child(0) as Control).size.x = xp_fill.size.x


func _unhandled_input(event: InputEvent) -> void:
	# The pad's Back opens the menu with its first line chosen (PIX-215).
	if event.is_action_pressed("dock_menu"):
		get_viewport().set_input_as_handled()
		if menu.visible:
			_close_menu()
		else:
			refresh()
			menu.visible = true
			menu_focus = 0
			_place()
		_show_focus()
		return
	# The menu closes on Esc before the pause menu would open.
	if menu.visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu")):
		get_viewport().set_input_as_handled()
		_close_menu()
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
