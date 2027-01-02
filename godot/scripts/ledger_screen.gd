class_name LedgerScreen
extends GoodsPage
## areas: town
## A ledger of the village, a page of the courier's book (GoodsPage): on the
## left its view (assets/ui/book/ledger/, by tools/ledgers/) with what it
## tells under it, on the right the choices as a counter's rows, what each
## takes in coins and materials, and the chosen one's card. W/S choose, E
## does it, and everything takes the mouse or a finger. Subclasses fill
## `_title`, `_view`, `_info`, `_rows` and `_card`. Pauses the world while
## open.

## The chosen row's label (PIX-572, as ShopScreen._kept): a list that changes
## under the choice keeps the thing chosen, not its place. The chest's "Take
## Bread Loaf" slid a row down as the loaf's "Store" row came in over it, and
## the next E put the loaf back. The place serves once the row is gone.
var _kept := ""
## No row chosen yet, as it opens (PIX-486): the first E, or up or down, only
## chooses one, as a question's answers wait (PIX-215), so the E that read a
## talk at any pace funds, banks and answers nothing.
var resting := true
## What the ledger tells, in a window that pages when it runs long (PIX-477).
var info: Label
var info_scroll: ScrollContainer
var _refused := false


func _open() -> void:
	open_goods("ledger", Text.t(_title()))
	sheet("view")
	sheet("purse")
	_tells(marks[_words_at()])
	marks["news"] = marks.get(_words_at() + "_news", marks["news"])
	_lay()
	sheet("news")
	_refresh()


## What is laid over the fold: the line that heads the list, the list and the
## chosen one's card.
func _lay() -> void:
	word(sheet("head"), marks["head"], Text.t(_intro()), UiStyle.FADED).name = "intro"
	open_list()
	var touch: Array = marks["card"]["touch"]
	press(Rect2(touch[0], touch[1], touch[2], touch[3]), _act).name = "act"


## The mark the ledger's words stand at.
func _words_at() -> String:
	return "tells"


## The window the ledger's words stand in, as `mark` has it.
func _tells(mark: Dictionary) -> void:
	info = Book.ink("", int(mark["size"]), UiStyle.INK)
	info.add_theme_constant_override("line_spacing", int(mark["pitch"]) - roundi(_height(int(mark["size"]), false)))
	info_scroll = Layout.reader(info, float(mark["box"][2]) * Book.PX)
	info.custom_minimum_size.x = info_scroll.custom_minimum_size.x
	info_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	info_scroll.position = Vector2(mark["box"][0], mark["box"][1]) * Book.PX
	info_scroll.size.x = info_scroll.custom_minimum_size.x
	info_scroll.set_meta("lines", int(mark["lines"]))
	info_scroll.get_v_scroll_bar().changed.connect(_paged)
	info_scroll.get_v_scroll_bar().value_changed.connect(func(_at: float) -> void: _paged())
	book.add_child(info_scroll)
	sheet("tells_on").add_child(stamp("shared/more", mark["more"][0], mark["more"][1]))


## The arrow under each window with more to come.
func _paged() -> void:
	sheet("tells_on").visible = goes_on(info_scroll)
	if reader != null:
		super()
	else:
		_set_footer()


## The keys along the desk, as they act on the chosen row (PIX-484), the
## page keys among them while words run past their window (PIX-477), in the
## caps of the hands on the game (PIX-487).
func _set_footer() -> void:
	say_keys(Layout.footer_for(info_scroll if reader == null or Layout.runs_long(info_scroll) else reader, _footer()))


func _hands_changed() -> void:
	_set_footer()
	_show_choice()


## Override: the screen's name, the line that heads the list, the picture
## over the left page (ledger/<view>), what stands under it, the actions.
func _title() -> String:
	return ""


func _intro() -> String:
	return ""


func _view() -> String:
	return ""


func _info() -> String:
	return ""


## What choosing a row says at once, on the slip over the view.
func _word_on_choice() -> String:
	return ""


## What E does on the chosen row, for the footer and its card; "" when it does
## nothing.
func _verb() -> String:
	return String(rows[selected].get("verb", Text.t("do it")))


## The keys along the bottom: E only while it does something, and nothing
## to choose or do on an empty list (PIX-601: the empty bounty board offered
## "W S choose" and "E where").
func _footer() -> String:
	if rows.is_empty():
		return "Esc  close"
	var verb := _verb()
	return "{key:move_up}/{key:move_down}  choose      " + ("{key:interact}  " + verb + "      " if verb != "" else "") + "Esc  close"


## Each row: {label, enabled, action: Callable returning a status line}, `why`
## it isn't enabled, and if it has them a `picture` of the book's (a work's
## stamp) or an `icon` (a Texture2D) before the label, a `note` under it or
## what it takes (`cost`: {gold, items}, in ink while the pack has it), whether
## it is `done` (ticked), the `gold` it takes where its label says so, and what its card says (`name`,
## its label without one, `line`, `words`, `kind`, a piece of gear's `rarity`,
## and the `verb` E is).
func _rows() -> Array[Dictionary]:
	return []


## `name` of a row, in the language played: one the player gave (`typed`)
## stays as they wrote it.
static func _called(row: Dictionary, name: String) -> String:
	return name if row.get("typed", false) else Text.t(name)


## The chosen row's card (GoodsPage.show_card).
func _card(row: Dictionary) -> Dictionary:
	var says := {
		"name": _called(row, row.get("name", row["label"])), "line": String(row.get("line", "")), "words": String(row.get("words", "")),
		"picture": row.get("picture"), "icon": row.get("icon"), "kind": String(row.get("kind", "misc")),
		"rarity": String(row.get("rarity", "")), "verb": _verb(), "enabled": row["enabled"],
	}
	# What is left in the purse, as a counter says it (PIX-336).
	var gold := int(row.get("gold", (row.get("cost", {}) as Dictionary).get("gold", 0)))
	if gold > 0 and row["enabled"]:
		says["numbers"] = [{"label": Text.t("Gold after"), "now": Text.thousands(GameState.pack.gold - gold)}]
	return says


func _command(event: InputEvent) -> Callable:
	# Whichever window runs long turns; the two together when both do.
	var turns: Array[Callable] = []
	for words: ScrollContainer in [info_scroll, reader]:
		var turn := Layout.paging(words, event) if words != null else Callable()
		if turn.is_valid():
			turns.append(turn)
	if not turns.is_empty():
		return func() -> void:
			for turn in turns:
				turn.call()
	if resting:
		for action: String in ["move_up", "move_down", "interact"]:
			if event.is_action_pressed(action):
				return _select.bind(selected)
	elif event.is_action_pressed("move_up", true):
		return _select.bind(selected - 1)
	elif event.is_action_pressed("move_down", true):
		return _select.bind(selected + 1)
	elif event.is_action_pressed("interact"):
		return _act
	return Callable()


func _select(index: int) -> void:
	if rows.is_empty():
		return
	selected = wrapi(index, 0, rows.size())
	_kept = ""
	resting = false
	# The last row's answer goes with it (PIX-631, as the counter's, PIX-571).
	status.text = _word_on_choice()
	_refused = false
	Sound.play("ui_tick")
	_refresh()
	draw_choice()


func _thing(index: int) -> Variant:
	return rows[index]["label"]


func _touched(index: int) -> void:
	if clicked_again(_thing(index)) and index == selected and not resting:
		_act()
	else:
		_select(index)


func _act() -> void:
	_do("action")


## What the chosen row does, by its key in the row: E's `action`, or the
## barrel's `all`.
func _do(what: String) -> void:
	if rows.is_empty() or resting:
		return
	var row := rows[selected]
	var asked := Sound.asked
	_refused = not row["enabled"]
	status.text = row[what].call() if row["enabled"] else String(row.get("why", "Not possible right now."))
	if _refused:
		Sound.play("ui_deny")
	elif Sound.asked == asked and status.text != "":
		# Done, and it made no sound of its own (the bank, the home's shelves).
		Sound.play("ui_confirm")
	_refresh()


func _refresh() -> void:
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
	_show_purse()
	_show_view()
	var lines := int(info_scroll.get_meta("lines"))
	Layout.read(info_scroll, _info(), lines, lines)
	_show_choice()
	_tell()
	_paged()


func _show_purse() -> void:
	var on := sheet("purse")
	Layout.clear(on)
	on.add_child(Book.drawn(art("shop/money"), Vector2(marks["money"][0], marks["money"][1])))
	word(on, marks["gold"], Text.thousands(GameState.pack.gold), UiStyle.INK, true)


func _show_view() -> void:
	var on := sheet("view")
	Layout.clear(on)
	if _view() != "":
		on.add_child(Book.drawn(art("ledger/" + _view()), Vector2(marks["view"][0], marks["view"][1])))


func _show_choice() -> void:
	var row: Dictionary = {} if resting or rows.is_empty() else rows[selected]
	show_rows(rows, -1 if row.is_empty() else selected)
	show_card(_card(row) if not row.is_empty() else {"words": Text.t("Choose something to see what it is.")} if not rows.is_empty() else {})
	pull()


## What just happened, on a slip pinned over the view's foot: in ink, the red
## is a refusal's.
func _tell() -> void:
	var on := sheet("news")
	Layout.clear(on)
	if status.text != "":
		var mark: Dictionary = marks["news"]
		slip(on, "shared/label_on", mark["words"], mark["strip"], Text.t(status.text), float(mark["words"]["box"][0]) + float(mark["words"]["box"][2]) / 2.0, UiStyle.LAMP if _refused else UiStyle.INK)


func _fill_row(row: Control, one: Dictionary, chosen: bool) -> void:
	var m: Dictionary = marks["list"]
	var enabled: bool = one["enabled"]
	var at := Vector2(m["picture"][0], m["picture"][1])
	if one.get("picture") != null:
		# At two for one: a work's stamp is taller than a row.
		var picture: Texture2D = one["picture"]
		row.add_child(Book.drawn(picture, at - picture.get_size() / Book.PX, 2))
	elif one.get("icon") != null:
		var thing: Texture2D = one["icon"]
		# In colour once it is theirs, a sketch while it is out of reach.
		row.add_child(icon(thing if enabled or one.get("done", false) else SkillsScreen.pencilled(thing, "far"), at.x, at.y))
	var note := Text.t(String(one.get("note", "")))
	var ink := UiStyle.LAMP if chosen else tone(String(one.get("rarity", ""))) if enabled else UiStyle.FADED
	word(row, m["name_alone" if note == "" and (one.get("cost", {}) as Dictionary).is_empty() else "name"], _called(one, one["label"]), ink, true)
	if note != "":
		word(row, m["note"], note, UiStyle.FADED)
	elif one.has("cost"):
		_takes(row, one["cost"])
	# The tick is a thing done: on one the purse can pay for, it read as built.
	if one.get("done", false):
		row.add_child(stamp("shared/can", m["can"][0], m["can"][1]))


## What a row asks, under its name: the coins and each material with its
## icon, in ink those the pack holds (PIX-614: never the red of "Short by").
func _takes(row: Control, cost: Dictionary) -> void:
	var m: Dictionary = marks["list"]
	var at := Vector2(m["coin"][0], m["coin"][1])
	var parts: Array[Array] = []
	if int(cost.get("gold", 0)) > 0:
		parts.append([stamp("shared/coin", at.x, at.y), Text.thousands(int(cost["gold"])), GameState.pack.gold >= int(cost["gold"]), m["part"]])
	var items: Dictionary = cost.get("items", {})
	for id: String in items:
		var picture := ItemIcons.texture(id)
		var drawn := Book.drawn(picture, at - picture.get_size() / Book.PX, 2) if picture != null else Book.drawn(null, at)
		parts.append([drawn, "%d" % int(items[id]), Catalog.held(GameState.household.stock(), id) >= int(items[id]), m["thing"]])
	var by := 0.0
	for part in parts:
		var picture := part[0] as Control
		picture.position.x += by * Book.PX
		row.add_child(picture)
		var count := word(row, m["note"], part[1], UiStyle.INK if part[2] else UiStyle.FADED, true, Vector2(by + float(part[3]), 0))
		count.reset_size()
		by = span(count).y - float(m["note"]["box"][0]) + float(m["apart"])


## The page's picture of `called` (ledger/<called>), null while there is none.
func picture_of(called: String) -> Texture2D:
	return art("ledger/" + called) if ResourceLoader.exists(Book.DIR + "ledger/%s.png" % called) else null
