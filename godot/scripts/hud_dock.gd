class_name HudDock
extends Control
## areas: screen
## The hero's own HUD, the courier's small things (HudArt) in the screen's
## bottom corners, so the world is what is seen first. At the left the hero
## looks out of a brass medallion, dressed as they are, experience filling the
## groove round them and their level in red wax at its foot; health and energy
## stand beside it in tubes of glass, the purse under them. At the right lies
## the book, shut, which opens the menu and counts the points waiting to be
## spent, and beside it the potions in their pocket (PIX-694) and the skills,
## each a stamp with its key over it and its price in its corner, none for an
## empty key. In calm play the skills and the potions fade away (`rests`) and
## come back the moment they matter; the medallion and the book always stand,
## and Options keeps it all. The menu lists every screen, an icon, a name and a
## key each. What a piece means stands on a slip over it while the mouse is on
## it, never on its neighbours.

## Between the HUD's corner pieces and the screen's edges, in canvas pixels.
const EDGE := Vector2(24, 16)
## Where the pieces' feet stand.
const FOOT := 704.0
## Between the potion's pocket and the book; wider on touch, where a tap on the
## pocket is the only way to drink and one just off it opened the Menu.
const MENU_GAP := 14
const MENU_GAP_TOUCH := 40
## The hero's corner: its room, and the medallion in it, the seal hanging out at
## its left.
const PLATE := Vector2(314, 112)
const MEDALLION := Vector2(10, 0)
## Where the tubes begin in it, and the line over them a companion's has.
const TUBES := 24.0
const COMPANY_FOOT := 21.0
## Calm this long, the skills and the potions rest; how fast they go, and
## how fast they are back.
const REST_AFTER_S := 4.0
const REST_FADE_S := 0.4
const WAKE_FADE_S := 0.08
## A stamp, its shade and all; the ground its picture stands on; how far a
## key's cap stands over it.
const STAMP := Vector2(62, 74)
const FACE := Rect2(8, 8, 46, 44)
const CAP_RISE := 10
## A price the hero can't pay, a number of health near its end.
const TOO_DEAR := UiStyle.LAMP
const LOW := Color("ffb0a0")
const PRINT := Color("2b1a10")
## What wears on the hero and fills the health's tube with its own colour
## while it does (PIX-484: poison drained them with nothing on the bar).
const AILING := ["poison", "burn"]
## A slot whose key did nothing (refuse): lit red, back in this long.
const REFUSED := Color(1.9, 0.75, 0.7)
const REFUSED_S := 0.3
## Below a quarter of health (PIX-210) the bar beats like a heart (held
## bright under reduced motion) and, in a fight, a quiet heartbeat sounds.
const LOW_HP := 0.25
const HEARTBEAT_S := 0.9
## How long a blow reddens the medallion's window, and how long between two
## blinks.
const STRUCK_S := 0.35
const BLINK_EVERY_S := 4.6
## How much of the hero's corner shows while the hero stands behind it.
const SEEN_THROUGH := 0.35
const SCREENS := [
	["inventory", "Pack"], ["map", "Map"], ["stats", "Stats"],
	["skills", "Skills"], ["codex", "Codex"], ["journal", "Journal"],
	# Options and the saves, for a finger: it had no way to them.
	["menu", "Pause"],
]
## What the menu's icons stand in (32, Shade's 16 at 2x).
const ICON := 32
## The widest a slip's words run.
const SLIP_WIDE := 330.0
## The skills a pad has buttons for (LB and the triggers); 4-6 it takes
## from the menu.
const PAD_SKILLS := 3

var world: World
## The hero's corner, at the bottom left, and what stands in it, let down as a
## companion's line grows over it.
var plate: Control
var _inside: Control
## Over the hero's tubes, empty and hidden: where a companion's health goes
## (show it once it holds one).
var company: VBoxContainer
var level_label: Label
var purse: HBoxContainer
var _purse_tag: PanelContainer
## "hp" and "res": {"tube", "value"}.
var bars := {}
var _emblem: TextureRect
## The medallion: its window, the hero in it (body cut to it, head free to stand
## out), experience in its groove.
var _window: TextureRect
var _body: Control
var _head: Control
var _lids: TextureRect
var ring: TextureRect
var _worn := {"": ""}
var _struck := 0.0
var _blink := BLINK_EVERY_S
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
var _cover: TextureRect
## The points waiting to be spent, in wax on the book.
var points: TextureRect
var points_label: Label
## The Menu's key over it as a skill's is, the pad's Back, shown while a pad
## plays (the keyboard has none: its screens each have their own, listed in
## it).
var menu_key: Panel
## What the piece under the mouse means, and which that is.
var slip: PanelContainer
var _slip_name: Label
var _slip_says: Label
var _over: Control
var _slip_shown: Array = []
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
## When the skills' shared turn began (PIX-388: the slots' sweep), in
## GameClock.played seconds; -1 while the hero may cast.
var _turn_from := -1.0
var _pad_shown := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_plate()
	skills_row = _skills()
	add_child(skills_row)
	add_child(_book())
	_build_menu()
	_build_slip()
	refresh()
	for piece: Control in [company, skills_row, menu]:
		piece.resized.connect(_place)
	company.visibility_changed.connect(_place)
	_place.call_deferred()


## The hero's corner at the left, the book in the right one with the skills at
## its left, all on one foot; the menu opens over the book.
func _place() -> void:
	# A companion's line past its own room lifts the corner's top.
	var over := maxf(0.0, company.size.y - COMPANY_FOOT) if company.visible else 0.0
	plate.size = PLATE + Vector2(0, over)
	plate.position = Vector2(EDGE.x - MEDALLION.x - 4.0, FOOT + 4.0 - plate.size.y)
	_inside.position.y = over
	company.position = Vector2(MEDALLION.x + 96.0, COMPANY_FOOT - company.size.y)
	menu_button.position = Vector2(1280 - EDGE.x + 4.0 - menu_button.size.x, FOOT + 4.0 - menu_button.size.y)
	var gap := MENU_GAP_TOUCH if Touch.enabled() else MENU_GAP
	skills_row.position = Vector2(menu_button.position.x - gap - skills_row.size.x, FOOT + 2.0 - STAMP.y)
	menu.position = Vector2(1280 - EDGE.x - menu.size.x, menu_button.position.y + points.position.y - menu.size.y - 4)


## Where the pieces begin, resting or not, for what stands above them (a
## message, the battle log) and for the camera, which so never moves as they
## come and go. The medallion and a companion's line stand higher, in their
## corner alone (`corner_top`).
func top() -> float:
	return minf(FOOT + 4.0 - PLATE.y + TUBES, skills_row.position.y - CAP_RISE)


## The top of what stands at the medallion's right, for the battle log's line
## over it: the tubes, or a companion's line.
func corner_top() -> float:
	return plate.position.y + (_inside.position.y + company.position.y if company.visible else TUBES)


## Where the pieces stand on the screen now, for a screen's words to keep off:
## nowhere while a talk or the dawn puts the dock aside. The hero's corner is
## two of them, the medallion and what it holds out at its right, with the
## world over that.
func pieces() -> Array[Rect2]:
	if not is_visible_in_tree() or modulate.a <= 0.0:
		return []
	var corner := plate.get_global_rect()
	var beside := corner.position.x + MEDALLION.x + 92.0
	var over := corner_top() - plate.position.y
	var out: Array[Rect2] = [
		Rect2(corner.position + Vector2(0, _inside.position.y), Vector2(beside - corner.position.x, PLATE.y)),
		Rect2(beside, corner.position.y + over, corner.end.x - beside, corner.size.y - over),
		menu_button.get_global_rect().merge(points.get_global_rect()) if points.visible else menu_button.get_global_rect()]
	if skills_row.modulate.a > 0.0:
		out.append(skills_row.get_global_rect().grow_side(SIDE_TOP, CAP_RISE))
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
	return world.foes.in_fight() or not world.player.skills.skill_ready \
		or hero.hp * 2 < int(hero.stats["maxHp"]) \
		or (world.messages != null and world.messages.hint_up().begins_with("skill")) \
		or story.prologue != Prologue.DONE or story.bells != Bells.NONE \
		or menu.visible or skills_row.get_rect().has_point(get_local_mouse_position())


## The skills and the potions back at once, or gone softly. Asked before
## the slots are drawn, so what changes there wakes them the frame after.
func _rest(delta: float) -> void:
	var hp := GameState.hero.hp
	if hp < _hp_was:
		_struck = STRUCK_S
	calm = 0.0 if hp < _hp_was or busy() else calm + delta
	_hp_was = hp
	var resting := rests(calm, GameState.settings.hud_always or Touch.enabled())
	var pace := 1.0 if GameState.settings.reduce_motion else delta / (REST_FADE_S if resting else WAKE_FADE_S)
	skills_row.modulate.a = move_toward(skills_row.modulate.a, 0.0 if resting else 1.0, pace)


## The hero in their medallion, and beside it what they have: health and energy
## in their tubes, the numbers on the glass, and the purse.
func _build_plate() -> void:
	plate = Control.new()
	plate.mouse_filter = Control.MOUSE_FILTER_STOP
	_speaks(plate)
	add_child(plate)
	_inside = Control.new()
	_inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(_inside)
	var beside := MEDALLION.x + 92.0
	_bar("hp", HudArt.Tube.new("health", "hp"), Vector2(beside, TUBES), 130.0)
	_bar("res", HudArt.Tube.new("energy", "en"), Vector2(beside, TUBES + 30.0), 130.0)
	_purse_tag = PanelContainer.new()
	_purse_tag.add_theme_stylebox_override("panel", UiStyle.paper_tag())
	_purse_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_purse_tag.position = Vector2(beside + 4.0, TUBES + 58.0)
	purse = UiStyle.purse(0, 16, PRINT)
	(purse.get_node("sum") as Label).add_theme_font_size_override("font_size", HudArt.FIGURE + 1)
	_purse_tag.add_child(purse)
	_inside.add_child(_purse_tag)
	_window = HudArt.piece("window_well", MEDALLION)
	_inside.add_child(_window)
	_body = _layer()
	_inside.add_child(HudArt.piece("medallion", MEDALLION))
	ring = HudArt.piece("medallion_xp", MEDALLION)
	ring.material = ShaderMaterial.new()
	(ring.material as ShaderMaterial).shader = preload("res://shaders/groove.gdshader")
	_inside.add_child(ring)
	_head = _layer()
	_inside.add_child(HudArt.piece("heart", Vector2(beside + 4.0, TUBES + 4.0)))
	_emblem = HudArt.piece("bolt", Vector2(beside + 6.0, TUBES + 32.0))
	_inside.add_child(_emblem)
	_inside.add_child(HudArt.piece("seal", Vector2(0, 74)))
	level_label = HudArt.figure(Rect2(0, 73, 40, 40), HudArt.ON_BRASS, Color("5a180e"))
	_inside.add_child(level_label)
	company = VBoxContainer.new()
	company.mouse_filter = Control.MOUSE_FILTER_IGNORE
	company.visible = false
	_inside.add_child(company)


func _layer() -> Control:
	var layer := Control.new()
	layer.position = MEDALLION
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_inside.add_child(layer)
	return layer


func _bar(key: String, tube: HudArt.Tube, at: Vector2, wide: float) -> void:
	tube.position = at
	_inside.add_child(tube)
	var value := HudArt.figure(Rect2(tube.room.end.x - wide - 4.0, tube.room.position.y - 2.0, wide, tube.room.size.y + 2.0), HudArt.ON_BRASS, PRINT, HORIZONTAL_ALIGNMENT_RIGHT)
	tube.add_child(value)
	bars[key] = {"tube": tube, "value": value}


## The hero in the window as they are dressed: the book's drawing of them
## (HeroDoll), as large as it is there.
func _dress() -> void:
	var worn := GameState.pack.worn_items()
	if worn == _worn:
		return
	_worn = worn
	Layout.clear(_body)
	Layout.clear(_head)
	var spots: Dictionary = HudArt.doc()["hero"]
	for layer: Dictionary in HeroDoll.layers(worn) + [{"name": "blink", "tint": Color.WHITE}]:
		var name: String = layer["name"]
		if not spots.has(name):
			continue
		var part := HudArt.piece("hero/" + name, Vector2(spots[name][0], spots[name][1]))
		part.modulate = layer["tint"]
		(_body if name.begins_with("body/") else _head).add_child(part)
	_lids = _head.get_child(-1)
	_lids.visible = false


## What the window shows behind the hero: an ailment's colour, red while a blow
## is fresh or their health is low, else a clear sky. And their eyes shut now
## and then.
func _look(delta: float) -> void:
	_struck = maxf(0.0, _struck - delta)
	var wearing := _ailing()
	var ground := HudArt.ground(wearing if wearing != "" else "hurt" if _low or _struck > 0.0 else "well")
	if _window.texture != ground:
		_window.texture = ground
	_blink = fposmod(_blink - delta, BLINK_EVERY_S)
	_lids.visible = _blink < HeroDoll.BLINK_S and not GameState.settings.reduce_motion


## A stamp per skill key, unseen while it holds none: the skill's icon
## (Shade's, ItemIcons) on its bright ground, faded and postmarked while it
## can't be cast; its key on a cap over its top edge; after a cast a veil over
## every icon draws back up as the skills' shared turn runs out (PIX-388). A
## click casts it too. A skill with no icon shows its initials. After them, the
## potion's pocket.
func _skills() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for index in Controls.SKILL_KEYS.size():
		slots.append(_slot(row, func() -> void: world.player.skills.press_skill(index), "stamp"))
		_key_tag(index)
	# The potion the heal key drinks (PIX-694), a little apart: how many are
	# left stands on its pocket.
	var gap := Control.new()
	gap.custom_minimum_size.x = 8
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(gap)
	potion = _slot(row, func() -> void: world.player.health.press_heal(), "pocket_back")
	return row


## One slot added to `row`, drawn on `paper`, a click on it doing as its key
## does (`press`).
func _slot(row: Control, press: Callable, paper: String) -> Dictionary:
	var pocketed := paper == "pocket_back"
	var slot := Control.new()
	slot.custom_minimum_size = STAMP
	slot.mouse_filter = Control.MOUSE_FILTER_STOP
	slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_speaks(slot)
	slot.gui_input.connect(func(event: InputEvent) -> void:
		var click := event as InputEventMouseButton
		if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
			press.call()
	)
	var under := HudArt.piece(paper)
	slot.add_child(under)
	var mark := UiStyle.strong("", 16, UiStyle.INK)
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mark.position = FACE.position
	mark.size = FACE.size
	slot.add_child(mark)
	var art := TextureRect.new()
	art.size = Vector2(32, 32)
	art.position = Vector2(15, 8 if pocketed else 14)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(art)
	var veil := ColorRect.new()
	veil.color = Color(PRINT, 0.5)
	veil.position = FACE.position
	veil.size = Vector2(FACE.size.x, 0)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(veil)
	# Over the flask, the pocket it stands in; over the stamp, the postmark.
	var over := HudArt.piece("pocket" if pocketed else "postmark")
	slot.add_child(over)
	# The key on a cap over the middle of the slot's top edge: a pad's button
	# once a pad plays (refresh).
	var key := UiStyle.tag("")
	key.position.y = -CAP_RISE
	slot.add_child(key)
	# What it costs, printed in the stamp's corner as a stamp's price is
	# (PIX-442); how many are left, on the pocket.
	var cost := HudArt.figure(Rect2(4, 47, 54, 20), HudArt.ON_BRASS, Color("46260f")) if pocketed \
		else HudArt.figure(Rect2(10, 47, 41, 20), PRINT, Color.TRANSPARENT, HORIZONTAL_ALIGNMENT_RIGHT)
	slot.add_child(cost)
	row.add_child(slot)
	return {"slot": slot, "under": under, "mark": mark, "art": art, "veil": veil, "over": over, "key": key, "cost": cost}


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
	key.size = key.custom_minimum_size
	key.position.x = roundf((key.get_parent_control().custom_minimum_size.x - key.size.x) / 4.0) * 2.0


## The book, shut, that opens the menu of screens: its cover lit under the
## mouse and while the menu is open.
func _book() -> Button:
	menu_button = Button.new()
	menu_button.focus_mode = Control.FOCUS_NONE
	menu_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state: String in ["normal", "hover", "pressed", "focus"]:
		menu_button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	menu_button.pressed.connect(toggle_menu)
	_cover = HudArt.piece("book")
	menu_button.custom_minimum_size = _cover.size
	menu_button.size = _cover.size
	menu_button.add_child(_cover)
	var name := HudArt.figure(Rect2(14, 12, 54, 20), HudArt.ON_BRASS, Color("54301a"))
	name.text = "Menu"
	menu_button.add_child(name)
	menu_button.add_child(HudArt.piece("envelope", Vector2(26, 40)))
	points = HudArt.piece("seal", Vector2(50, -14))
	points_label = HudArt.figure(Rect2(0, -1, 40, 40), HudArt.ON_BRASS, Color("5a180e"))
	points.add_child(points_label)
	menu_button.add_child(points)
	menu_key = UiStyle.tag("")
	menu_key.position.y = -CAP_RISE
	menu_button.add_child(menu_key)
	for sign: Signal in [menu_button.mouse_entered, menu_button.mouse_exited]:
		sign.connect(_light_book)
	return menu_button


func _light_book() -> void:
	_cover.texture = HudArt.texture("book_lit" if menu.visible or menu_button.is_hovered() else "book")


## `piece` says what it is (its "slip", [name, words]) while the mouse is on it.
func _speaks(piece: Control) -> void:
	piece.mouse_entered.connect(func() -> void: _over = piece)
	piece.mouse_exited.connect(func() -> void:
		if _over == piece:
			_over = null
	)


func _build_slip() -> void:
	slip = PanelContainer.new()
	slip.add_theme_stylebox_override("panel", UiStyle.tooltip())
	slip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slip.visible = false
	slip.z_index = 6
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 2)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slip.add_child(lines)
	_slip_name = UiStyle.strong("", 16, UiStyle.INK)
	lines.add_child(_slip_name)
	_slip_says = UiStyle.label("", 16, UiStyle.FADED)
	_slip_says.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lines.add_child(_slip_says)
	add_child(slip)


## The slip over the piece the mouse is on, above its cap and clear of its
## neighbours (Tom: the engine's own, at the mouse, lay across four stamps);
## none on touch, where a tap has the mouse stay where it was.
func _show_slip() -> void:
	var says: Array = _over.get_meta("slip", []) if _over != null and _over.is_visible_in_tree() and not menu.visible and not Touch.enabled() else []
	slip.visible = not says.is_empty() and (_over == plate or skills_row.modulate.a > 0.0)
	if not slip.visible:
		return
	if says != _slip_shown:
		_slip_shown = says
		_slip_name.text = says[0]
		_slip_says.text = says[1]
		_slip_says.visible = says[1] != ""
		var wide := UiStyle.body_font().get_string_size(says[1], HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.TEXT).x
		# As Hud.fit_line: a wrapping label measures its height at the width it has.
		_slip_says.custom_minimum_size.x = minf(ceilf(wide) + 2.0, SLIP_WIDE)
		_slip_says.size = Vector2(_slip_says.custom_minimum_size.x, 0)
		_slip_says.update_minimum_size()
		_slip_says.reset_size()
		slip.size = Vector2.ZERO
		slip.reset_size()
	var on := _over.get_global_rect()
	var foot := corner_top() if _over == plate else on.position.y - CAP_RISE
	slip.position = Vector2(clampf(roundf(on.get_center().x - slip.size.x / 2.0), 8.0, 1272.0 - slip.size.x), foot - 6.0 - slip.size.y)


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
			_close_menu()
			world.screens.open_screen(screen[0])
		var row := _menu_line(lines, open, ItemIcons.screen(screen[0]))
		row["id"] = screen[0]
		menu_rows[screen[0]] = {"cap": row["cap"], "word": row["word"], "name": screen[1], "row": row}
	# Skills 4-6, for a pad with no keys for them (PIX-215).
	for index: int in [3, 4, 5]:
		var cast := func() -> void:
			_close_menu()
			world.player.skills.press_skill(index)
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
	_light_book()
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
	_light_book()
	_show_focus()
	_place()


func _process(delta: float) -> void:
	_warn_low_hp(delta)
	_rest(delta)
	_look(delta)
	_show_slip()
	_stand_aside(delta)
	(bars["hp"]["tube"] as HudArt.Tube).hold(health_holds())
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
		return not skill.is_empty() and Skills.cast_block(hero, skill) == "" and world.player.skills.skill_ready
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
		var slot: Control = slots[index]["slot"]
		var mark: Label = slots[index]["mark"]
		var has: bool = index < skills.size() and not skills[index].is_empty()
		var ready: bool = has and states[index]
		slot.visible = has
		if not has:
			continue
		# The turn's veil says it while it runs; faded and postmarked, a skill
		# can't be cast for itself. Never its key nor its price, which must read
		# most when it's too dear (PIX-442).
		var spent: bool = not ready and _turn_from < 0.0
		(slots[index]["under"] as TextureRect).texture = HudArt.texture("stamp_faded" if spent else "stamp")
		(slots[index]["over"] as Control).visible = spent
		var icon := ItemIcons.skill(skills[index]["name"])
		var art: TextureRect = slots[index]["art"]
		art.texture = icon
		for piece: CanvasItem in [art, mark]:
			piece.modulate.a = 0.5 if spent else 1.0
		mark.text = _initials(skills[index]["name"]) if icon == null else ""
		slot.set_meta("slip", _describe(skills[index]))
		var cost: Label = slots[index]["cost"]
		cost.text = costs[index][0]
		cost.add_theme_color_override("font_color", TOO_DEAR if costs[index][1] else PRINT)
	# Back to the width of the skills there are.
	skills_row.reset_size()


## The hero's corner thins while the hero stands behind it, at the foot of a
## map's west side.
func _stand_aside(delta: float) -> void:
	var behind: bool = world.player != null and world.hud != null and world.hud.root != null and plate.get_rect().intersects(world.hud.hero_on_screen())
	plate.modulate.a = move_toward(plate.modulate.a, SEEN_THROUGH if behind else 1.0, delta / 0.15)


## The potion the heal key would drink now and how many are left (a red 0 and
## the flask dim with none); in a fight it rises back out of its pocket as the
## next one comes due.
func _show_potion() -> void:
	var id: String = _potion_now[0]
	var gives: int = _potion_now[2]
	var wait: float = world.player.health.drink_wait()
	var turn := float(Bestiary.drink_rules()["cooldown"])
	var art: TextureRect = potion["art"]
	art.position.y = 8.0 + veil_height(26.0, turn - wait, turn)
	var shown := _potion_now + [wait > 0.0]
	if shown == _potion_shown:
		return
	_potion_shown = shown
	wake()
	art.texture = ItemIcons.texture(id if id != "" else "potion_hp")
	art.modulate.a = 1.0 if id != "" else 0.45
	(potion["slot"] as Control).set_meta("slip", [Catalog.item_name(id), Text.t("%d HP") % gives] if id != "" else [Text.t("No potions left."), ""])
	var left: Label = potion["cost"]
	left.text = "x%d" % shown[1]
	left.add_theme_color_override("font_color", HudArt.ON_BRASS if id != "" else LOW)


## What wears on the hero that the health's tube shows, or "".
func _ailing() -> String:
	var player: Variant = world.get("player") if world != null else null
	var kind: String = player.ailments.wearing() if player != null else ""
	return kind if kind in AILING else ""


## What fills the health's tube now: an ailment's colour while one wears on the
## hero, else its own red.
func health_holds() -> String:
	var kind := _ailing()
	return kind if kind != "" else "hp"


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


## The skills' shared turn after a cast (PlayerSkills.SKILL_TURN): a veil over
## each skill's icon, drawing back up as the turn runs out.
func _sweep(skills: Array) -> void:
	if world.player.skills.skill_ready:
		_turn_from = -1.0
	elif _turn_from < 0.0:
		_turn_from = GameClock.played()
	var high := veil_height(FACE.size.y, GameClock.played() - _turn_from, PlayerSkills.SKILL_TURN) if _turn_from >= 0.0 else 0.0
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
	var fill: TextureRect = (bars["hp"]["tube"] as HudArt.Tube).fill
	var value: Label = bars["hp"]["value"]
	var low := low_hp(hero.hp, int(hero.stats["maxHp"]))
	if low != _low:
		_low = low
		value.add_theme_color_override("font_color", LOW if low else HudArt.ON_BRASS)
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


## A skill's slip: its name, then what it costs and does.
func _describe(skill: Dictionary) -> Array:
	var cost := "%d %s" % [skill["mpCost"], Skills.resource_label(GameState.hero.role_id)]
	if int(skill.get("hpCost", 0)) > 0:
		cost += Text.t(" +%d HP") % skill["hpCost"]
	return [skill["name"], "%s\n%s" % [cost, skill.get("description", "")]]


## Everything again from the hero: called on any change GameState reports.
func refresh() -> void:
	var hero := GameState.hero
	var pack := GameState.pack
	level_label.text = str(hero.level)
	UiStyle.purse_set(purse, pack.gold)
	_purse_tag.reset_size()
	_dress()
	_set_bar("hp", hero.hp, int(hero.stats["maxHp"]), health_holds())
	var stamina: bool = Catalog.role(hero.role_id)["resource"] == "endurance"
	_set_bar("res", hero.mp, int(hero.stats["maxMp"]), "en" if stamina else "mp")
	_emblem.texture = HudArt.texture("bolt" if stamina else "drop")
	(ring.material as ShaderMaterial).set_shader_parameter("share", clampf(float(hero.xp) / maxi(1, hero.xp_to_next), 0.0, 1.0))
	plate.set_meta("slip", [hero.hero_name, "%s · %s" % [Text.t("Lv %d") % hero.level, Text.t("XP %d/%d") % [hero.xp, hero.xp_to_next]]])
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
	# Points to spend are counted on the book, in wax, so they're never missed.
	points.visible = waiting_all > 0
	points_label.text = "+%d" % waiting_all


## A screen's key on its menu line: the keyboard's, or a pad's button when
## the screen has one of its own (the pack's Y). The rest a pad opens from
## this menu: their lines carry no cap (PIX-388: they read I, C, K...).
func _screen_key(screen: String, keys: Dictionary) -> String:
	if not Controls.pad:
		return Controls.key_label(KEY_ESCAPE if screen == "menu" else Controls.key_for(screen, keys))
	var button := String(Controls.PAD_NAMES.get(screen, ""))
	return "" if button == Controls.PAD_NAMES["dock_menu"] else button


func _set_bar(key: String, value: int, most: int, holds: String) -> void:
	var tube: HudArt.Tube = bars[key]["tube"]
	tube.hold(holds)
	tube.show_share(float(value) / maxi(1, most))
	bars[key]["value"].text = "%d/%d" % [value, most]


## A level gained (PIX-211): the groove flashes bright and settles.
func flash_xp() -> void:
	ring.modulate = Color(1.8, 1.7, 1.2)
	ring.create_tween().tween_property(ring, "modulate", Color.WHITE, 0.9).set_ease(Tween.EASE_IN)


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
			_light_book()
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
