class_name HudDock
extends Control
## areas: screen
## The hero's own HUD, the courier's small things (HudArt) in the screen's
## bottom corners, so the world is what is seen first: the hero at the left
## (HudCorner), at the right the book, shut, which opens the menu of screens
## (HudMenu) and counts the points waiting to be spent, and beside it the skills
## and the potions (HudSlots), which fade away in calm play. The medallion and
## the book always stand, and Options keeps it all. Here is where each of them
## stands, and the slip over the one the mouse is on, never on its neighbours.

## Between the HUD's corner pieces and the screen's edges, in canvas pixels.
const EDGE := Vector2(24, 16)
## Where the pieces' feet stand.
const FOOT := 704.0
## Between the potion's pocket and the book; wider on touch, where a tap on the
## pocket is the only way to drink and one just off it opened the Menu.
const MENU_GAP := 14
const MENU_GAP_TOUCH := 40
## A number of health near its end, a potion's when none is left; and the ink of
## what is printed.
const LOW := Color("ffb0a0")
const PRINT := Color("2b1a10")
## The widest a slip's words run.
const SLIP_WIDE := 330.0

var world: World
## The hero's corner, at the bottom left.
var plate: HudCorner
## The animal beside them, at its right.
var animal: HudAnimal
## The skills and the potion, left of the Menu: what rests in calm play.
var skills_row: HudSlots
## The hero's health a frame ago.
var _hp_was := 0
var menu_button: Button
var _cover: TextureRect
## The points waiting to be spent, in wax on the book.
var points: TextureRect
var points_label: Label
## The Menu's key over it as a skill's is, the pad's Back, shown while a pad
## plays (the keyboard has none: its screens each have their own, listed in
## it).
var menu_key: Panel
var menu: HudMenu
## What the piece under the mouse means, and which that is.
var slip: PanelContainer
var _slip_name: Label
var _slip_says: Label
var _over: Control
var _slip_shown: Array = []
var _pad_shown := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	plate = HudCorner.new(self)
	add_child(plate)
	animal = HudAnimal.new(self)
	add_child(animal)
	skills_row = HudSlots.new(self)
	add_child(skills_row)
	add_child(_book())
	menu = HudMenu.new(self)
	add_child(menu)
	_build_slip()
	refresh()
	for piece: Control in [plate.company, skills_row, menu]:
		piece.resized.connect(place)
	plate.company.visibility_changed.connect(place)
	place.call_deferred()


## The hero's corner at the left, the book in the right one with the skills at
## its left, all on one foot; the menu opens over the book.
func place() -> void:
	plate.place_corner()
	animal.position = Vector2(plate.position.x + HudCorner.PLATE.x + HudAnimal.AT.x, FOOT - HudAnimal.AT.y)
	menu_button.position = Vector2(1280 - EDGE.x + 4.0 - menu_button.size.x, FOOT + 4.0 - menu_button.size.y)
	var gap := MENU_GAP_TOUCH if Touch.enabled() else MENU_GAP
	skills_row.position = Vector2(menu_button.position.x - gap - skills_row.size.x, FOOT + 2.0 - HudSlots.STAMP.y)
	menu.position = Vector2(1280 - EDGE.x - menu.size.x, menu_button.position.y + points.position.y - menu.size.y - 4)


## Where the pieces begin, resting or not, for what stands above them (a
## message, the battle log) and for the camera, which so never moves as they
## come and go. The medallion and a companion's line stand higher, in their
## corner alone (HudCorner.corner_top).
func top() -> float:
	return minf(FOOT + 4.0 - HudCorner.PLATE.y + HudCorner.TUBES, skills_row.position.y - HudSlots.CAP_RISE)


## The middle of the foot they leave bare, between the hero's corner (their
## animal's face beside it) and the skills, for the lantern of a long wait
## (Loading.touch).
func bare() -> float:
	return roundf(((animal if animal.visible else plate as Control).get_rect().end.x + skills_row.position.x) / 2.0)


## Where the pieces stand on the screen now, for a screen's words to keep off:
## nowhere while a talk or the dawn puts the dock aside. The hero's corner is
## two of them (HudCorner.corner_pieces).
func pieces() -> Array[Rect2]:
	if not is_visible_in_tree() or modulate.a <= 0.0:
		return []
	var out := plate.corner_pieces()
	if animal.visible:
		out.append(animal.get_global_rect())
	out.append(menu_button.get_global_rect().merge(points.get_global_rect()) if points.visible else menu_button.get_global_rect())
	if skills_row.modulate.a > 0.0:
		out.append(skills_row.get_global_rect().grow_side(SIDE_TOP, HudSlots.CAP_RISE))
	return out


## The book, shut, that opens the menu of screens: its cover lit under the
## mouse and while the menu is open.
func _book() -> Button:
	menu_button = Button.new()
	menu_button.focus_mode = Control.FOCUS_NONE
	menu_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state: String in ["normal", "hover", "pressed", "focus"]:
		menu_button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	menu_button.pressed.connect(func() -> void: menu.toggle_menu())
	_cover = HudArt.piece("book")
	menu_button.custom_minimum_size = _cover.size
	menu_button.size = _cover.size
	menu_button.add_child(_cover)
	var name := HudArt.figure(Rect2(14, 12, 54, 20), HudArt.ON_BRASS, Color("54301a"))
	name.text = "Menu"
	menu_button.add_child(name)
	menu_button.add_child(HudArt.piece("envelope", Vector2(26, 40)))
	points = HudArt.piece("seal", Vector2(50, -14))
	# It hangs past the book, where a click did nothing (Tom).
	points.mouse_filter = Control.MOUSE_FILTER_STOP
	UiStyle.clicks(points, func() -> void: menu.open_waiting())
	points_label = HudArt.figure(Rect2(0, -1, 40, 40), HudArt.ON_BRASS, Color("5a180e"))
	points.add_child(points_label)
	menu_button.add_child(points)
	menu_key = UiStyle.tag("")
	menu_key.position.y = -HudSlots.CAP_RISE
	menu_button.add_child(menu_key)
	for sign: Signal in [menu_button.mouse_entered, menu_button.mouse_exited]:
		sign.connect(light_book)
	return menu_button


func light_book() -> void:
	_cover.texture = HudArt.texture("book_lit" if menu.visible or menu_button.is_hovered() else "book")


## `piece` says what it is (its "slip", [name, words]) while the mouse is on it.
func speaks(piece: Control) -> void:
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
	slip.visible = not says.is_empty() and (_over == plate or _over == animal or skills_row.modulate.a > 0.0)
	if not slip.visible:
		return
	if says != _slip_shown:
		_slip_shown = says
		_slip_name.text = says[0]
		_slip_says.text = says[1]
		_slip_says.visible = says[1] != ""
		var wide := UiStyle.body_font().get_string_size(says[1], HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.TEXT).x
		# As HudNext.fit_line: a wrapping label measures its height at the width it has.
		_slip_says.custom_minimum_size.x = minf(ceilf(wide) + 2.0, SLIP_WIDE)
		_slip_says.size = Vector2(_slip_says.custom_minimum_size.x, 0)
		_slip_says.update_minimum_size()
		_slip_says.reset_size()
		slip.size = Vector2.ZERO
		slip.reset_size()
	var on := _over.get_global_rect()
	var foot := plate.corner_top() if _over == plate else on.position.y - HudSlots.CAP_RISE
	slip.position = Vector2(clampf(roundf(on.get_center().x - slip.size.x / 2.0), 8.0, 1272.0 - slip.size.x), foot - 6.0 - slip.size.y)


func _process(delta: float) -> void:
	var hp := GameState.hero.hp
	var struck := hp < _hp_was
	_hp_was = hp
	plate.update_corner(delta, struck)
	skills_row.rest(delta, struck)
	_show_slip()
	# The keys a pad or a keyboard shows follow the hands (the Menu's cap).
	if Controls.pad != _pad_shown:
		skills_row.wake()
		refresh()
	skills_row.update_slots()


## Everything again from the hero: called on any change GameState reports.
func refresh() -> void:
	plate.refresh_corner()
	var waiting := menu.refresh_menu()
	_pad_shown = Controls.pad
	skills_row.refresh_slots()
	HudSlots.tag_key(menu_key, Controls.PAD_NAMES["dock_menu"] if _pad_shown else "")
	# Points to spend and gear to wear are counted on the book, in wax, so
	# they're never missed.
	points.visible = waiting > 0
	points_label.text = "+%d" % waiting
