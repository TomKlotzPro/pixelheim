class_name LedgerScreen
extends Screen
## areas: town
## Shared frame for the town's ledgers (town hall, bank): a title, a column of
## info text, and a list of actions to choose with W/S and take with E — every
## row clickable too. Subclasses fill `_title`, `_intro` and `_rows`. Pauses
## the world while open.

## The info card and the page of choices beside it (PIX-388): level, a gap
## apart, between the title's margins.
const CARD := Rect2(80, 104, 520, 456)
const PAGE := Rect2(616, 104, 584, 456)
## The list's window on the page, its inset in (PIX-388: it sat flush on
## the kit's frame): what runs past its foot scrolls (PIX-298: the
## workbench's every recipe stood 2250 px tall, off the canvas), and a row
## is never wider than it, its name giving way to an ellipsis.
const LIST := Rect2(PAGE.position + Vector2.ONE * UiStyle.INSET, PAGE.size - Vector2.ONE * 2 * UiStyle.INSET)
## The most of a row its note takes before it wraps, so the name keeps room.
const NOTE_SHARE := 0.45

var rows: Array[Dictionary] = []
var selected := 0
## The chosen row's label (PIX-572, as ShopScreen._kept): a list that changes
## under the choice keeps the thing chosen, not its place. The chest's "Take
## Bread Loaf" slid a row down as the loaf's "Store" row came in over it, and
## the next E put the loaf back. The place serves once the row is gone.
var _kept := ""
## No row chosen yet, as it opens (PIX-486): the first E, or up or down, only
## chooses one, as a question's answers wait (PIX-215), so the E that read a
## talk at any pace funds, banks and answers nothing.
var resting := true
var list: VBoxContainer
var scroll: ScrollContainer
var info: Label
var info_card: PanelContainer
## The info card's window (PIX-477): the card keeps its size and words that
## run longer (large reading text) scroll in it, by the key the footer names.
var info_scroll: ScrollContainer
var keys: Control
var purse: HBoxContainer
var status: Label
## The line under the title: it may count what's left (the Stats' points,
## PIX-542), so _refresh writes it again.
var intro: Label
var page: Panel


func _open() -> void:
	layer = 5
	dim()
	# The choices are written on a page beside the card.
	page = UiStyle.page(PAGE)
	add_child(page)
	add_child(UiStyle.title(_title()))
	intro = UiStyle.label(_intro(), 14, UiStyle.DUSK, Vector2(80, 66))
	add_child(intro)
	purse = UiStyle.purse(0, 18)
	purse.position = Vector2(1060, 20)
	add_child(purse)

	var card := PanelContainer.new()
	info_card = card
	card.position = CARD.position
	card.custom_minimum_size = CARD.size
	card.size = CARD.size
	card.add_theme_stylebox_override("panel", UiStyle.window(UiStyle.INSET))
	add_child(card)
	info_scroll = ScrollContainer.new()
	info_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	card.add_child(Layout.lined(info_scroll))
	# Large text reaches the page's words too (PIX-214). As wide as the
	# window leaves it: beside its scrollbar when there is one, a gap clear
	# of it (PIX-543: « 10 % au total. » ran into it).
	info = UiStyle.label("", UiStyle.reading(14), UiStyle.INK)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_scroll.add_child(Layout.beside_bar(info))
	# The footer names the key once there is more to read, and only then.
	info_scroll.get_v_scroll_bar().changed.connect(_set_keys)

	scroll = ScrollContainer.new()
	scroll.position = LIST.position
	scroll.custom_minimum_size = LIST.size
	scroll.size = LIST.size
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	list = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)

	# As big as the card's words with Large reading text (PIX-657: PIX-639
	# grew the counter's line alone, and the boards' stayed small).
	status = UiStyle.label("", UiStyle.reading(14), UiStyle.GOLD, Vector2(80, CARD.end.y + 20))
	status.custom_minimum_size = Vector2(1120, 0)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(status)
	# The info card keeps off both (PIX-373: Layout.overflows checks it).
	status.set_meta(Layout.CLEAR, true)
	_refresh()


## The keys along the bottom, as they act on the chosen row (PIX-484), the
## info's page keys among them while its words run past its card (PIX-477),
## in the caps of the hands on the game (PIX-487).
func _set_keys() -> void:
	keys = UiStyle.refooted(self, keys, Layout.footer_for(info_scroll, _footer()))
	keys.set_meta(Layout.CLEAR, true)


func _hands_changed() -> void:
	_set_keys()


## Override: the screen's name, its one-line intro, the info column, the actions.
func _title() -> String:
	return ""


func _intro() -> String:
	return ""


func _info() -> String:
	return ""


## What E does on the chosen row, for the footer; "" when it does nothing.
func _verb() -> String:
	return Text.t("do it")


## The keys along the bottom: E only while it does something, and nothing
## to choose or do on an empty list (PIX-601: the empty bounty board offered
## "W S choose" and "E where").
func _footer() -> String:
	if rows.is_empty():
		return "Esc  close"
	var verb := _verb()
	return "{key:move_up}/{key:move_down}  choose      " + ("{key:interact}  " + verb + "      " if verb != "" else "") + "Esc  close"


## Each row: {label, note, enabled, action: Callable returning a status line},
## and if it has them an icon (its Texture2D) before the label, a `bonus` (a
## stat's share from the gear, in gold right after it) and a tag after.
func _rows() -> Array[Dictionary]:
	return []


func _command(event: InputEvent) -> Callable:
	var command := Layout.paging(info_scroll, event)
	if command.is_valid():
		return command
	if resting:
		for action: String in ["move_up", "move_down", "interact"]:
			if event.is_action_pressed(action):
				command = _select.bind(selected)
	elif event.is_action_pressed("move_up"):
		command = _select.bind(selected - 1)
	elif event.is_action_pressed("move_down"):
		command = _select.bind(selected + 1)
	elif event.is_action_pressed("interact"):
		command = _act
	return command


func _select(index: int) -> void:
	if rows.is_empty():
		return
	selected = wrapi(index, 0, rows.size())
	_kept = ""
	resting = false
	# The last row's answer goes with it (PIX-631, as the counter's, PIX-571).
	status.text = ""
	_refresh()


func _act() -> void:
	if rows.is_empty():
		return
	var row := rows[selected]
	var asked := Sound.asked
	status.text = row["action"].call() if row["enabled"] else String(row.get("why", "Not possible right now."))
	if not row["enabled"]:
		Sound.play("ui_deny")
	elif Sound.asked == asked and status.text != "":
		# Done, and it made no sound of its own (the bank, the home's shelves).
		Sound.play("ui_confirm")
	_refresh()


func _refresh() -> void:
	UiStyle.purse_set(purse, GameState.pack.gold)
	intro.text = _intro()
	# The rows first: the info may speak of the chosen one.
	rows = _rows()
	# Two rows may wear one label (the workbench's two ways to a Greater
	# Healing Potion): of those, the one nearest the old place, itself when
	# it didn't move.
	var kept := -1
	for index in rows.size():
		if rows[index]["label"] == _kept and (kept < 0 or absi(index - selected) < absi(kept - selected)):
			kept = index
	selected = kept if kept >= 0 else clampi(selected, 0, maxi(0, rows.size() - 1))
	if not resting and not rows.is_empty():
		_kept = rows[selected]["label"]
	# Other words start at their top.
	var words := _info()
	if words != info.text:
		info_scroll.scroll_vertical = 0
	info.text = words
	info_card.visible = info.text != ""
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
	for index in rows.size():
		list.add_child(_row(index))
	# The chosen row in the window, by the rows' heights (a wrapped note
	# makes one taller).
	if not rows.is_empty():
		# The window ends on a whole row, as a counter's (PIX-571), by the
		# first row's height: the Town's eleven cut the ninth through its
		# name (PIX-657). A page that holds every row keeps its room.
		var gap := list.get_theme_constant("separation")
		var step := (list.get_child(0) as Control).get_combined_minimum_size().y + gap
		var window := LIST.size.y
		if list.get_combined_minimum_size().y > window:
			window = maxf(1.0, floorf((window + gap) / step)) * step - gap
		scroll.custom_minimum_size.y = window
		scroll.size.y = window
		var top := 0
		for index in selected:
			top += int((list.get_child(index) as Control).get_combined_minimum_size().y) + gap
		var tall := int((list.get_child(selected) as Control).get_combined_minimum_size().y)
		scroll.scroll_vertical = clampi(scroll.scroll_vertical, top + tall - int(window), top)
	_set_keys()


func _row(index: int) -> Control:
	var row: Dictionary = rows[index]
	var chosen := index == selected and not resting
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiStyle.box(
		UiStyle.CARD if chosen else Color(UiStyle.CARD, 0.5), UiStyle.LAMP if chosen else UiStyle.RIM, 10
	))
	panel.gui_input.connect(func(event: InputEvent) -> void:
		var click := event as InputEventMouseButton
		if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
			if click.double_click and index == selected:
				_act()
			else:
				_select(index)
	)
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override("separation", 10)
	panel.add_child(line)
	if row.get("icon") != null:
		line.add_child(UiStyle.row_icon(row["icon"]))
	var color := UiStyle.INK if row["enabled"] else UiStyle.FADED
	var name := UiStyle.label(row["label"], 16, color)
	if int(row.get("bonus", 0)) > 0:
		# A stat's short row keeps its words whole, its gear's share in gold
		# right after them (StatBlock.bonus).
		var valued := HBoxContainer.new()
		valued.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		valued.mouse_filter = Control.MOUSE_FILTER_IGNORE
		valued.add_child(name)
		valued.add_child(StatBlock.bonus(int(row["bonus"])))
		line.add_child(valued)
	else:
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(Layout.ellipsis(name))
	# A row's tag in the page's own ink, as the counter's rows wear theirs
	# (PIX-484: a dark chip here read as a selection, its last letter cut).
	if row.get("tag", "") != "":
		line.add_child(UiStyle.label(row["tag"], 16, UiStyle.FADED))
	# Payable in ink, never the red of "Short by" (PIX-614).
	var note := Layout.narrowed(UiStyle.label(row.get("note", ""), 16, UiStyle.INK if row["enabled"] else UiStyle.FADED), NOTE_SHARE * LIST.size.x)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	line.add_child(note)
	return panel
