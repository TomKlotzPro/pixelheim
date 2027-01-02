class_name JournalList
extends RefCounted
## areas: quest
## A list down one page of the journal (JournalScreen): the threads on the
## Quests page, the pieces of post on the Post's. Only the rows that show are
## built, the page writing each (`_draws`); headings and notes stand between
## them. Pointing chooses, a click does what E does, the wheel and a dragging
## finger run it.

const RING_S := 0.16

var journal: JournalScreen
## What the drawn page says of its list: the window, a row's height, where its
## name and its count stand.
var marks := {}
## Its lines ({kind, text, index, tall}: a heading, a note, or the row of
## `index`), the first that shows, and where the rows stand ({index, y, mid,
## tall, wide}).
var lines: Array[Dictionary] = []
var first := 0
var standing: Array[Dictionary] = []
var _draws: Callable
var _dragged := 0.0


func _init(of: JournalScreen) -> void:
	journal = of


## A list of `all` (`head`, `note` and `row` make its lines), `draws` writing
## a row: its index, the window's left edge, the row's middle; it returns how
## wide the name is.
func start(all: Array[Dictionary], draws: Callable) -> void:
	marks = _page_marks()
	lines = all
	_draws = draws
	var window: Array = marks["window"]
	var press := Control.new()
	press.name = "rows"
	press.position = Book.box(window).position
	press.size = Book.box(window).size + Vector2(0, 6 * Book.PX)
	press.gui_input.connect(_on_list_input)
	journal.content.add_child(press)
	_fill()


func head(text: String, faded := false) -> Dictionary:
	return {"kind": "head", "text": text, "index": -1, "tall": float(_page_marks()["heading"]), "faded": faded}


func note(text: String) -> Dictionary:
	var px: int = journal.sizes([18])[0]
	var broken := BookSheet.wrapped(text, (_page_marks()["window"][2] - 8) * Book.PX, px)
	return {"kind": "note", "text": "\n".join(broken), "index": -1, "tall": broken.size() * BookSheet.leading(px) + 2.5}


func row(index: int) -> Dictionary:
	return {"kind": "row", "text": "", "index": index, "tall": float(_page_marks()["row"])}


## The open page's marks for its list.
func _page_marks() -> Dictionary:
	if journal.tab == "quests":
		return journal.art.marked("list")
	var own: Dictionary = journal.art.marks["post"]["list"].duplicate()
	if journal.large:
		own.merge({"row": 20, "heading": 16}, true)
	return own


func _fill() -> void:
	Layout.clear(journal.listed)
	standing.clear()
	var window: Array = marks["window"]
	var foot: float = window[1] + window[3] + 0.5
	var px: int = journal.sizes([18])[0]
	var y: float = window[1]
	var next := first
	while next < lines.size() and y + lines[next]["tall"] <= foot:
		var line := lines[next]
		match line["kind"]:
			"head":
				var mid: float = y + line["tall"] * 0.42
				BookSheet.say(journal.listed, line["text"], Vector2(window[0] + 3, mid), px, UiStyle.FADED if line["faded"] else UiStyle.LAMP, true)
				var from: float = window[0] + 7 + Book.wide(line["text"], px, true) / Book.PX
				if not line["faded"]:
					journal.art.stretch(journal.listed, "shared/heading_rule", Vector2(from, roundf(mid) + 1), window[0] + window[2] - 2 - from)
			"note":
				BookSheet.say(journal.listed, line["text"], Vector2(window[0] + 4, y + 1.0 + BookSheet.leading(px) / 2.0), px, UiStyle.FADED, false, "left", BookSheet.leading(px))
			"row":
				var mid := y + floorf(line["tall"] / 2.0)
				var wide: float = _draws.call(line["index"], float(window[0]), mid)
				standing.append({"index": line["index"], "y": y, "mid": mid, "tall": line["tall"], "wide": wide})
		y += line["tall"]
		next += 1
	if first > 0:
		# Clear of a note's words, right at the window's head; in Large they fill it: beside them.
		journal.art.stamp(journal.listed, "shared/more_above", [window[0] + window[2] - 6, window[1] + 3] if journal.large else marks.get("more_up", [window[0] + window[2] / 2, window[1] - 2]))
	if next < lines.size():
		var left := lines.slice(next).filter(func(line: Dictionary) -> bool: return line["index"] >= 0).size()
		var said := Text.more(left) if left > 0 else Text.t("and what's done")
		var at: Array = marks.get("more", [window[0] + window[2] / 2, window[1] + window[3] - 2])
		BookSheet.say(journal.listed, said, Vector2(at[0], at[1]), px, UiStyle.FADED, false, "center")
		for side: int in [-1, 1]:
			journal.art.stamp(journal.listed, "shared/more_below", [at[0] + side * (Book.wide(said, px) / Book.PX / 2.0 + 7), at[1]])
	mark_chosen()


## The ring round the chosen row's name, the light under it, and the bow on
## the row followed, the thread falling to it from the slip.
func mark_chosen() -> void:
	Layout.clear(journal.lit)
	var window: Array = marks["window"]
	for shown in standing:
		if shown["index"] != journal.selected:
			continue
		if journal.tab == "quests":
			journal.art.stamp(journal.lit, "shared/lit_row", [window[0], shown["mid"]])
		var ring := journal.art.stretch(journal.lit, "shared/pen_ring", Vector2(window[0] + marks["ring"][0], shown["mid"]), maxf(56.0, shown["wide"] + 13.0))
		if not GameState.settings.reduce_motion:
			var full := ring.size.x
			ring.size.x = 56.0
			ring.create_tween().tween_property(ring, "size:x", full, RING_S)
	if journal.tab == "quests":
		journal.map.tie_thread()


## Brings the chosen row into view, with the words over it (its group's
## heading); the last one brings the list to its end, whose notes have no row
## of their own for a key to reach.
func reveal() -> void:
	var at := lines.find_custom(func(line: Dictionary) -> bool: return line["index"] == journal.selected)
	if at < 0:
		return
	var top := at
	while top > 0 and lines[top - 1]["index"] < 0:
		top -= 1
	var was := first
	first = mini(first, top)
	if journal.selected == journal.count() - 1:
		first = maxi(first, _last_first())
	while first < at and _tall(first, at + 1) > marks["window"][3]:
		first += 1
	first = mini(first, at)
	if first != was:
		_fill()


func _tall(from: int, to: int) -> float:
	return lines.slice(from, to).reduce(func(sum: float, line: Dictionary) -> float: return sum + line["tall"], 0.0)


## The line the list starts on once it can run no further.
func _last_first() -> int:
	var at := lines.size()
	while at > 0 and _tall(at - 1, lines.size()) <= marks["window"][3]:
		at -= 1
	return at


func _run(by: int) -> void:
	var next := clampi(first + by, 0, _last_first())
	if next != first:
		first = next
		_fill()


func _on_list_input(event: InputEvent) -> void:
	var y: float = marks["window"][1] + (event as InputEventMouse).position.y / Book.PX if event is InputEventMouse else 0.0
	var at := standing.find_custom(func(shown: Dictionary) -> bool: return y >= shown["y"] and y < shown["y"] + shown["tall"])
	var click := event as InputEventMouseButton
	var moved := event as InputEventMouseMotion
	if moved != null:
		if Touch.enabled():
			_dragged += moved.relative.y if moved.button_mask & MOUSE_BUTTON_MASK_LEFT else 0.0
			var step: float = marks["row"] * Book.PX
			if absf(_dragged) >= step:
				_run(-int(_dragged / step))
				_dragged = fmod(_dragged, step)
		elif at >= 0 and standing[at]["index"] != journal.selected:
			journal.choose(standing[at]["index"], false)
	if click == null or not click.pressed:
		return
	match click.button_index:
		MOUSE_BUTTON_WHEEL_UP:
			_run(-1)
		MOUSE_BUTTON_WHEEL_DOWN:
			_run(1)
		MOUSE_BUTTON_LEFT:
			_dragged = 0.0
			if at < 0:
				# On the words that say more lie under.
				if y >= marks["window"][1] + marks["window"][3] - 6:
					_run(3)
			elif journal.tab == "quests" and (not Touch.enabled() or standing[at]["index"] == journal.selected):
				journal.quests.follow(standing[at]["index"])
			else:
				journal.choose(standing[at]["index"], false)
		_:
			return
	journal.get_viewport().set_input_as_handled()


## A row's name, as big as it goes on one line, else on two: how wide it is.
func write_name(text: String, x: float, mid: float, room: float) -> float:
	var sizes := journal.sizes([20, 19, 18, 17, 16])
	for px: int in sizes:
		if Book.wide(text, px, true) <= room * Book.PX:
			BookSheet.say(journal.listed, text, Vector2(x, mid), px, UiStyle.INK, true)
			return Book.wide(text, px, true) / Book.PX
	var px: int = sizes[-1]
	var two := BookSheet.wrapped(text, room * Book.PX, px, true)
	if two.size() > 2:
		two = Book.broken(text, 2, px, true)
	var lead := 6.2 * (1.35 if journal.large else 1.0)
	BookSheet.say(journal.listed, "\n".join(two), Vector2(x, mid - lead / 2.0 * (two.size() - 1)), px, UiStyle.INK, true, "left", lead)
	return Book.widest(two, px, true) / Book.PX
