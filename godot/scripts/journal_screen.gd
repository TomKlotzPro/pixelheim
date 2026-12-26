class_name JournalScreen
extends BookPage
## areas: quest
## The journal (PIX-239, after Tom's playtest: « le journal c'est pas
## clair »), five pages of the courier's book, a ribbon each:
## - Quests: on the left the map the hero draws of the story - a chapter
##   reached is painted, one to come is in pencil, Maren's letters lie where
##   they go - and pinned over it what to do next, where, and how far along
##   (Bearing, the words of the Next line), a red thread from there to the
##   place, or to the row followed. On the right every open thread, grouped
##   (Journal.rows), and the chosen one's card: who asks, what, where, what
##   it pays. E, the pad's A or a click follows it: the slip, the Next line,
##   the arrow at the view's edge and the map's goal all turn to it.
## - Letters (PIX-253 step 2): Maren's five, pulled out of her biscuit tin.
##   One delivered is read beside the answer that came back; a sealed one
##   isn't - a courier never reads the post.
## - Post (PIX-320): what the box on the square holds, the pieces carried,
##   sealed, and those delivered, read as the letters are.
## - Postmarks (PIX-321): a page a place, stamped the day its first piece
##   came, who had post there and what the courier kept.
## - Feats (PIX-219): every long goal, done or how far along, its medal.
## The words are the size the drawn pages leave them (assets/ui/book/
## journal.json, letters.json); Large reading text has marks of its own.

const TABS := ["quests", "letters", "post", "book", "feats"]
const TAB_NAMES := {"quests": "Quests", "letters": "Letters", "post": "Post", "book": "Postmarks", "feats": "Feats"}
## The pages the journal had before (its three quest tabs, PIX-239; "pages",
## PIX-253 step 2), as the harness's --tab still names them.
const OLD_TABS := {"main": "quests", "side": "quests", "bounties": "quests", "story": "letters", "pages": "letters", "deeds": "feats"}
## Which thread the slip is about, said plainly.
const KINDS := {"main": "Main story", "quest": "Quest you follow", "bounty": "Bounty you follow", "after": "Still to do"}
## Where each of Maren's letters stands in the tin, and on the map.
const ORDER := ["letter_wenna", "letter_pell", "letter_hale", "letter_aske", "letter_morvax"]
const CREAM := Color("fff6df")
const PRICE := Color("fffaea")
const PLATE := Color("ffe2ae")
const TAB_INK := Color("5a4024")
## The last pieces a postmark's page names, the rest counted.
const BOOK_LINES := 6
## Where the left page's lines end, before the fold's shade, and where words
## begin on the right one after it, in the art's pixels.
const LEFT_ENDS := 203.0
const RIGHT_BEGINS := 234.0
const RIGHT_ENDS := 408.0
const RING_S := 0.16
const LIFT_S := 0.12
const FADE_S := 0.3
const SNORE_S := 0.7

var tab := "quests"
## What the open page chooses among: threads, letters, pieces of post,
## places; and the one chosen.
var selected := 0
var tabs_row: Control
## The page's layers, back to front: what never changes on it, the slip, the
## mark of the chosen row, the list, the chosen one's card, the thread.
var content: Control
var slip: Control
var lit: Control
var listed: Control
var about: Control
var over: Control
## The threads (Journal.rows) and the one followed (Journal.STORY for the
## main story).
var rows: Array[Dictionary] = []
var followed := Journal.STORY
## The slip's step - the words of the Next line - and where to go (null once
## the story is told and nothing is followed), and how far along it is.
var now_step: Label
var now_place: Label
var now_count: Label
## The chosen thread's longer word, in a window that pages when it runs long.
var detail: Label
var reader: ScrollContainer
## The letters ({quest, delivered}), pieces of post ({entry, delivered}) or
## feats of the open page.
var pages: Array[Dictionary] = []
## The courier's book (PIX-321): the places shown this hero (Post.pages).
var places: Array[String] = []
## The list: its marks, its lines ({kind, text, index, tall}: a heading, a
## note, or the row of `index`), the first that shows, and where the rows
## stand ({index, y, tall, wide}).
var lines: Array[Dictionary] = []
var first := 0
var standing: Array[Dictionary] = []
var _list := {}
var _draws: Callable
var _dragged := 0.0
## The leaf open of a letter, or of the feats, with Large reading text.
var leaf := 0
var _art: BookSheet
var _tin: BookSheet
var _large := false


func _open() -> void:
	closing_actions = [&"journal"]
	_art = BookSheet.of("journal")
	_tin = BookSheet.of("letters")
	_large = GameState.settings.large_text
	open_book("Journal", _art.marks["title"])
	content = _sheet("content")
	slip = _sheet("slip")
	lit = _sheet("lit")
	listed = _sheet("listed")
	about = _sheet("about")
	tabs_row = _sheet("tabs")
	book.add_child(Book.piece("fold"))
	over = _sheet("over")
	tab = OLD_TABS.get(tab, tab)
	if tab not in _tabs():
		tab = TABS[0]
	_show()


func _sheet(called: String) -> Control:
	var sheet := Control.new()
	sheet.name = called
	sheet.size = Touch.DESIGN
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.add_child(sheet)
	return sheet


func _command(event: InputEvent) -> Callable:
	if is_instance_valid(reader):
		var page := Layout.paging(reader, event)
		if page.is_valid():
			return page
	if event.is_action_pressed("move_left") or event.is_action_pressed("move_right"):
		var side := -1 if event.is_action_pressed("move_left") else 1
		# The postmarks lie in rows: across one first, then the next tab.
		var beside := _place_beside(side) if tab == "book" else -1
		return _choose.bind(beside) if beside >= 0 else _switch.bind(side)
	# A held key runs down a list, and stops at its end.
	var held := event.is_echo()
	var by := -1 if event.is_action_pressed("move_up", true) else (1 if event.is_action_pressed("move_down", true) else 0)
	if by != 0:
		match tab:
			"quests", "post":
				if _count() > 1:
					return _choose.bind(clampi(selected + by, 0, _count() - 1) if held or tab == "post" else wrapi(selected + by, 0, _count()))
			"letters":
				if _count() > 1:
					return _choose.bind(clampi(selected + by, 0, _count() - 1))
			"book":
				if _count() > 1:
					return _choose.bind(_place_by(by))
			"feats":
				if _leaves() > 1:
					return _turn.bind(by)
	if event.is_action_pressed("interact"):
		if tab == "quests" and _can_follow():
			return _follow.bind(selected)
		if tab == "letters" and _leaves() > 1:
			return _turn.bind(1)
	return Callable()


func _count() -> int:
	match tab:
		"quests":
			return rows.size()
		"book":
			return places.size()
	return pages.size()


func _switch(by: int) -> void:
	var shown := _tabs()
	_switch_to(shown[wrapi(shown.find(tab) + by, 0, shown.size())])


## The tabs this hero has: the Post's and the courier's book's once it's
## open (PIX-320, PIX-321).
func _tabs() -> Array:
	return TABS.filter(func(id: String) -> bool: return id not in ["post", "book"] or GameState.posting.is_open())


func _switch_to(id: String) -> void:
	tab = id
	_show()
	Sound.play("ui_page")


## The ribbons, the page shown and its keys.
func _show() -> void:
	for layer: Control in [content, slip, lit, listed, about, over]:
		Layout.clear(layer)
	rows.clear()
	pages.clear()
	places.clear()
	lines.clear()
	standing.clear()
	now_step = null
	now_place = null
	now_count = null
	detail = null
	reader = null
	selected = 0
	first = 0
	leaf = 0
	_ribbons()
	match tab:
		"quests":
			_quests()
		"letters":
			_letters()
		"post":
			_post()
		"book":
			_book()
		"feats":
			_feats()
	_set_footer()


## The five ribbons, the open one's red: as wide as their words, up to the
## page's right edge.
func _ribbons() -> void:
	Layout.clear(tabs_row)
	var mark := _art.marked("tabs")
	var shown := _tabs()
	var x: float = mark["right"] + mark["gap"]
	# As big as leaves them all on the right page.
	var rooms := func(size: int) -> float: return shown.reduce(func(sum: float, id: String) -> float: return sum + Book.wide(Text.t(TAB_NAMES[id]), size, id == tab) / Book.PX + 2.0 * mark["pad"] + mark["gap"], 0.0)
	var sizes := range(int(mark["size"]), 15, -1)
	var fits := sizes.find_custom(func(size: int) -> bool: return rooms.call(size) <= x - 214.0)
	var px: int = sizes[fits]
	for back in range(shown.size() - 1, -1, -1):
		var id: String = shown[back]
		var open := id == tab
		var called := Text.t(TAB_NAMES[id])
		var room := roundf(Book.wide(called, px, open) / Book.PX + 2.0 * mark["pad"])
		x -= room + mark["gap"]
		var chip := Control.new()
		chip.name = id
		chip.position = Vector2(x, 0) * Book.PX
		chip.size = Vector2(room, mark["touch"] + 1) * Book.PX
		chip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		chip.set_meta("chosen", open)  # what play.py's `focus` reads (PlayBridge.chosen)
		tabs_row.add_child(chip)
		tabs_row.move_child(chip, 0)
		_art.stretch(chip, "shared/ribbon_tab_open" if open else "shared/ribbon_tab", Vector2(0, mark["top"]), room + 4)
		BookSheet.say(chip, called, Vector2(room / 2.0, mark["middle_open" if open else "middle"]), px, CREAM if open else TAB_INK, open, "center")
		_pressed(chip, _switch_to.bind(id))


## A press on `room` does `does`.
func _pressed(room: Control, does: Callable) -> void:
	room.gui_input.connect(func(event: InputEvent) -> void:
		var click := event as InputEventMouseButton
		if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			does.call())


## A room on the page to press, in the art's pixels.
func _press_on(layer: Control, box: Array, does: Callable) -> Control:
	var room := Control.new()
	room.position = Book.box(box).position
	room.size = Book.box(box).size
	room.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	layer.add_child(room)
	_pressed(room, does)
	return room


## Only the keys that do something now (PIX-571): no choosing among one
## row or none, no E on the thread already followed (the only quest's), no
## turning a single leaf.
func _set_footer() -> void:
	var line := "{key:move_left}/{key:move_right}  tabs      {key:journal} / Esc  close"
	match tab:
		"quests":
			if _can_follow():
				line = "{key:interact}  follow      " + line
			if rows.size() > 1:
				line = "{key:move_up}/{key:move_down}  choose      " + line
		"feats":
			if _leaves() > 1:
				line = "{key:move_up}/{key:move_down}  turn      " + line
		_:
			if tab == "letters" and _leaves() > 1:
				line = "{key:interact}  turn      " + line
			if _count() > 1:
				line = "{key:move_up}/{key:move_down}  choose      " + line
	# The chosen one's words page when they run long (PIX-484).
	if is_instance_valid(reader):
		line = Layout.footer_for(reader, line)
	say_keys(line)


func _hands_changed() -> void:
	_set_footer()
	if tab == "quests" and not rows.is_empty():
		_card()


## What's chosen: its mark, its card, its keys; by the keys the list brings
## it into view.
func _choose(index: int, reveal := true) -> void:
	if index < 0 or index >= _count():
		return
	selected = index
	leaf = 0
	match tab:
		"quests", "post":
			if reveal:
				_reveal()
			_mark()
			if tab == "quests":
				_card()
			else:
				_piece()
		"letters":
			_tin_out()
			_letter()
		"book":
			_place()
	_set_footer()


## The sizes a line may take: the drawn page's own, a third bigger with
## Large reading text.
func _sizes(sizes: Array) -> Array:
	return sizes.map(func(px: int) -> int: return roundi(px * 1.35)) if _large else sizes


## How many of them, at the left page's head beside its title: on one line, or
## two where a language says it at length, and never over the fold.
func _count_line(said: String, mark: Array) -> void:
	var room := [mark[0], mark[1], LEFT_ENDS - mark[0], mark[3]]
	var sizes := [24, 22, 20, 18, 17, 16] if _large else [18, 17, 16]
	if Book.wide(said, sizes[-1]) > room[2] * Book.PX:
		room[1] -= 3.0
	BookSheet.write(content, said, room, sizes, UiStyle.FADED, false, "right")


# ---- a list, down one page ------------------------------------------------------------

## A list of `lines` in the window `mark` gives, `draws` writing a row: only
## the rows that show are built. Pointing chooses, a click does what E does,
## the wheel and a dragging finger run it.
func _start_list(mark: Dictionary, all: Array[Dictionary], draws: Callable) -> void:
	_list = mark
	lines = all
	_draws = draws
	var window: Array = _list["window"]
	var press := Control.new()
	press.name = "rows"
	press.position = Book.box(window).position
	press.size = Book.box(window).size + Vector2(0, 6 * Book.PX)
	press.gui_input.connect(_on_list_input)
	content.add_child(press)
	_fill_list()


func _head(text: String, faded := false) -> Dictionary:
	return {"kind": "head", "text": text, "index": -1, "tall": float(_list_mark()["heading"]), "faded": faded}


func _note(text: String) -> Dictionary:
	var px: int = _sizes([18])[0]
	var broken := BookSheet.wrapped(text, (_list_mark()["window"][2] - 8) * Book.PX, px)
	return {"kind": "note", "text": "\n".join(broken), "index": -1, "tall": broken.size() * BookSheet.leading(px) + 2.5}


func _row(index: int) -> Dictionary:
	return {"kind": "row", "text": "", "index": index, "tall": float(_list_mark()["row"])}


func _list_mark() -> Dictionary:
	if tab == "quests":
		return _art.marked("list")
	var own: Dictionary = _art.marks["post"]["list"].duplicate()
	if _large:
		own.merge({"row": 20, "heading": 16}, true)
	return own


func _fill_list() -> void:
	Layout.clear(listed)
	standing.clear()
	var window: Array = _list["window"]
	var foot: float = window[1] + window[3] + 0.5
	var px: int = _sizes([18])[0]
	var y: float = window[1]
	var next := first
	while next < lines.size() and y + lines[next]["tall"] <= foot:
		var line := lines[next]
		match line["kind"]:
			"head":
				var mid: float = y + line["tall"] * 0.42
				BookSheet.say(listed, line["text"], Vector2(window[0] + 3, mid), px, UiStyle.FADED if line["faded"] else UiStyle.LAMP, true)
				var from: float = window[0] + 7 + Book.wide(line["text"], px, true) / Book.PX
				if not line["faded"]:
					_art.stretch(listed, "shared/heading_rule", Vector2(from, roundf(mid) + 1), window[0] + window[2] - 2 - from)
			"note":
				BookSheet.say(listed, line["text"], Vector2(window[0] + 4, y + 1.0 + BookSheet.leading(px) / 2.0), px, UiStyle.FADED, false, "left", BookSheet.leading(px))
			"row":
				var mid := y + floorf(line["tall"] / 2.0)
				var wide: float = _draws.call(line["index"], float(window[0]), mid)
				standing.append({"index": line["index"], "y": y, "mid": mid, "tall": line["tall"], "wide": wide})
		y += line["tall"]
		next += 1
	if first > 0:
		# In Large the rows' words come up to the window's head: beside them.
		_art.stamp(listed, "shared/more_above", [window[0] + window[2] - 6, window[1] + 3] if _large else _list.get("more_up", [window[0] + window[2] / 2, window[1]]))
	if next < lines.size():
		var left := lines.slice(next).filter(func(line: Dictionary) -> bool: return line["index"] >= 0).size()
		var said := Text.more(left) if left > 0 else Text.t("and what's done")
		var at: Array = _list.get("more", [window[0] + window[2] / 2, window[1] + window[3] - 2])
		BookSheet.say(listed, said, Vector2(at[0], at[1]), px, UiStyle.FADED, false, "center")
		for side: int in [-1, 1]:
			_art.stamp(listed, "shared/more_below", [at[0] + side * (Book.wide(said, px) / Book.PX / 2.0 + 7), at[1]])
	_mark()


## The ring round the chosen row's name, the light under it, and the bow on
## the row followed, the thread falling to it from the slip.
func _mark() -> void:
	Layout.clear(lit)
	var window: Array = _list["window"]
	for row in standing:
		if row["index"] != selected:
			continue
		if tab == "quests":
			_art.stamp(lit, "shared/lit_row", [window[0], row["mid"]])
		var ring := _art.stretch(lit, "shared/pen_ring", Vector2(window[0] + _list["ring"][0], row["mid"]), maxf(56.0, row["wide"] + 13.0))
		if not GameState.settings.reduce_motion:
			var full := ring.size.x
			ring.size.x = 56.0
			ring.create_tween().tween_property(ring, "size:x", full, RING_S)
	if tab == "quests":
		_thread()


## Brings the chosen row into view, with the words over it (its group's
## heading); the last one brings the list to its end, whose notes have no row
## of their own for a key to reach (PIX-613).
func _reveal() -> void:
	var at := lines.find_custom(func(line: Dictionary) -> bool: return line["index"] == selected)
	if at < 0:
		return
	var top := at
	while top > 0 and lines[top - 1]["index"] < 0:
		top -= 1
	var was := first
	first = mini(first, top)
	if selected == _count() - 1:
		first = maxi(first, _last_first())
	while first < at and _tall(first, at + 1) > _list["window"][3]:
		first += 1
	first = mini(first, at)
	if first != was:
		_fill_list()


func _tall(from: int, to: int) -> float:
	return lines.slice(from, to).reduce(func(sum: float, line: Dictionary) -> float: return sum + line["tall"], 0.0)


## The line the list starts on once it can run no further.
func _last_first() -> int:
	var at := lines.size()
	while at > 0 and _tall(at - 1, lines.size()) <= _list["window"][3]:
		at -= 1
	return at


func _run(by: int) -> void:
	var next := clampi(first + by, 0, _last_first())
	if next != first:
		first = next
		_fill_list()


func _on_list_input(event: InputEvent) -> void:
	var y: float = _list["window"][1] + (event as InputEventMouse).position.y / Book.PX if event is InputEventMouse else 0.0
	var at := standing.find_custom(func(row: Dictionary) -> bool: return y >= row["y"] and y < row["y"] + row["tall"])
	var click := event as InputEventMouseButton
	var moved := event as InputEventMouseMotion
	if moved != null:
		if Touch.enabled():
			_dragged += moved.relative.y if moved.button_mask & MOUSE_BUTTON_MASK_LEFT else 0.0
			var step: float = _list["row"] * Book.PX
			if absf(_dragged) >= step:
				_run(-int(_dragged / step))
				_dragged = fmod(_dragged, step)
		elif at >= 0 and standing[at]["index"] != selected:
			_choose(standing[at]["index"], false)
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
				if y >= _list["window"][1] + _list["window"][3] - 6:
					_run(3)
			elif tab == "quests" and (not Touch.enabled() or standing[at]["index"] == selected):
				_follow(standing[at]["index"])
			else:
				_choose(standing[at]["index"], false)
		_:
			return
	get_viewport().set_input_as_handled()


## A row's name, as big as it goes on one line, else on two: how wide it is.
func _name(text: String, x: float, mid: float, room: float) -> float:
	var sizes := _sizes([20, 19, 18, 17, 16])
	for px: int in sizes:
		if Book.wide(text, px, true) <= room * Book.PX:
			BookSheet.say(listed, text, Vector2(x, mid), px, UiStyle.INK, true)
			return Book.wide(text, px, true) / Book.PX
	var px: int = sizes[-1]
	var two := BookSheet.wrapped(text, room * Book.PX, px, true)
	if two.size() > 2:
		two = Book.broken(text, 2, px, true)
	var lead := 6.2 * (1.35 if _large else 1.0)
	BookSheet.say(listed, "\n".join(two), Vector2(x, mid - lead / 2.0 * (two.size() - 1)), px, UiStyle.INK, true, "left", lead)
	return Book.widest(two, px, true) / Book.PX


# ---- the quests -----------------------------------------------------------------------

func _quests() -> void:
	var progression := GameState.progression
	rows = Journal.rows(progression, GameState.settlement, GameState.pack.items, GameState.world.discovered, GameState.questing.first_skill_heals(), Gathering.day_of(GameState.world.steps))
	followed = Journal.followed(progression, GameState.settlement, GameState.pack.items)
	# The choice starts on the thread followed.
	selected = maxi(0, rows.find_custom(func(row: Dictionary) -> bool: return row["id"] == followed))
	_map()
	_fill_now()
	_start_list(_list_mark(), _threads(), _thread_row)
	if rows.is_empty():
		_art.lay(about, _art.marked("card").get("picture", "journal/card.png").trim_suffix(".png"))
		return
	_choose(selected)


## The chapter the story is at, told by the map's marks: 9 once it's all
## told, 1 while Pixelheim burns.
func _chapter() -> int:
	if GameState.progression.prologue != Prologue.DONE:
		return 1
	var step := MainQuest.next_step(GameState.progression, GameState.settlement)
	return 9 if step.is_empty() else int(step["chapter_number"])


func _told() -> bool:
	return GameState.progression.prologue == Prologue.DONE and MainQuest.next_step(GameState.progression, GameState.settlement).is_empty()


## The map as far as the story has filled it: the places, the letters still
## to deliver where they go, the satchel as full as it is, the dragon, the
## courier where the chapter plays.
func _map() -> void:
	var marks := _art.marks
	var chapter: Dictionary = marks["chapters"][str(_chapter())]
	var done: Dictionary = marks["chapter_9_done"] if _told() else {}
	for layer: String in chapter["layers"] + chapter["marks"]:
		_art.lay(content, String(done.get("swap", {}).get(layer, layer)).trim_suffix(".png"))
	var carried := Letters.satchel(GameState.progression).filter(func(letter: Dictionary) -> bool: return not letter["delivered"])
	for letter: Dictionary in carried:
		_envelope(letter["quest"])
	_art.stamp(content, "journal/satchel", marks["satchel"], mini(carried.size(), 4))
	var far: bool = _large and _chapter() < 7
	_art.stamp(content, String(chapter["dragon"][0]).trim_suffix(".png"), marks["large"]["dragon"] if far else chapter["dragon"][1])
	if chapter["zzz"] != null:
		_snores(_art.stamp(content, "journal/zzz", marks["large"]["dragon"] if far else chapter["zzz"], 1))
	content.add_child(Book.stamp("courier", done["courier"] if not done.is_empty() else marks["stops"][chapter["stop"]]["courier"]))
	if _large:
		return
	# The chapter's name, on a slip of the page's own paper.
	var title: String = rows[0]["title"] if not rows.is_empty() and rows[0]["id"] == Journal.STORY else MainQuest.title_of(_chapter())
	var box: Array = marks["label"]
	var px := Book.fitting(title, (box[2] - 2) * Book.PX, [18, 17, 16], true)
	_paper(content, Rect2(box[0] - 2, box[1], minf(box[2], Book.wide(title, px, true) / Book.PX + 4.0), box[3]))
	BookSheet.write(content, title, box, [px], UiStyle.INK, true, "left", 1, box[3])


func _paper(on: Control, room: Rect2) -> void:
	var gap := NinePatchRect.new()
	gap.texture = Book.texture("name_gap")
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		gap.set_patch_margin(side, 4)
	gap.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE
	gap.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gap.position = room.position.round() * Book.PX
	gap.size = room.size.round()
	gap.scale = Vector2.ONE * Book.PX
	on.add_child(gap)


## The dragon's sleep, a puff at a time.
func _snores(puffs: TextureRect) -> void:
	if GameState.settings.reduce_motion:
		return
	var tween := puffs.create_tween().set_loops()
	for frame: int in [2, 0, 1]:
		tween.tween_interval(SNORE_S)
		tween.tween_callback(func() -> void: puffs.texture = _art.picture("journal/zzz", frame))


## Whom one of Maren's letters is for, and where they live.
static func whose(quest_id: String) -> Array[String]:
	match quest_id:
		"letter_wenna":
			return [Text.t("Old Wenna"), Text.t("Saltmere")]
		"letter_pell":
			return [Text.t("Old Pell"), Text.t("Blackiron")]
		"letter_hale":
			return [Text.t("Captain Hale"), Text.t("Greyhold")]
		"letter_aske":
			return [Text.t("Aske"), Text.t("The Frostgate")]
	return [Text.t("Morvax"), Text.t("The mountain")]


## A letter still to deliver, on the map where it goes: whose, where, and
## what it pays on its stamp.
func _envelope(quest: Dictionary) -> void:
	var mark := _art.marked("letters")
	var at: Array = mark["at"].get(quest["id"], [])
	if at.is_empty():
		return
	_art.stretch(content, "journal/envelope", Vector2(at[0], at[1]), mark["envelope"][0] + 4, mark["envelope"][1] + 4)
	var gold := int(quest["reward"].get("gold", 0))
	if gold > 0 and quest["id"] != ORDER[4]:
		_art.stamp(content, "shared/postage", [at[0] + mark["postage"][0], at[1] + mark["postage"][1]])
		BookSheet.say(content, str(gold), Vector2(at[0] + mark["price"][0], at[1] + mark["price"][1]), 18, PRICE, true, "center")
	var who := whose(quest["id"])
	var name: Array = mark["name"]
	var sizes := _sizes([18, 17, 16])
	# « La vieille Wenna » is wider than her envelope.
	var called := who[0]
	if Book.wide(called, sizes[-1], true) > name[2] * Book.PX:
		called = called.get_slice(" ", called.get_slice_count(" ") - 1)
	BookSheet.write(content, called, [at[0] + name[0], at[1] + name[1], name[2], name[3]], sizes, UiStyle.INK, true)
	if mark["place"] != null:
		var place: Array = mark["place"]
		BookSheet.write(content, who[1], [at[0] + place[0], at[1] + place[1], place[2], place[3]], sizes, UiStyle.FADED)


## The slip: what to do next, as the Next line says it - whose thread it is,
## the step, where, and how far along. It grows with its words.
func _fill_now() -> void:
	Layout.clear(slip)
	now_step = null
	now_place = null
	now_count = null
	var progression := GameState.progression
	var items := GameState.pack.items
	var lead := Bearing.active(progression, GameState.settlement, items, GameState.world.discovered, GameState.post)
	if lead.is_empty():
		_write_slip(Text.t("The story is told"), "", MainQuest.hint(progression, GameState.settlement), "", "", false)
		return
	# A thread that carries the story (a letter in the satchel, Maren's
	# relics) is the main story's too, as the arrow's gold says (PIX-253).
	# Nothing followed and no story left: what's still open (Bearing.after).
	var kind := "main" if Bearing.tells_story(lead) else ("after" if progression.tracked == "" else ("bounty" if String(lead["named"]) != "" else "quest"))
	# A step that's a sentence loses its full stop, as on the Next line.
	var step := String(lead["step"]).trim_suffix(".")
	var place := String(lead["place"])
	var progress := String(lead["progress"])
	# On the night of the fire the Next line is the night's.
	if progression.prologue != Prologue.DONE:
		# A bucket in hand says so here too (PIX-461), as the Next line does.
		var world := get_parent() as World
		var bucket: bool = world != null and world.interaction != null and world.interaction.prologue_bucket
		step = Prologue.objective(progression.prologue, progression.prologue_doused.size(), GameState.questing.first_skill_heals(), bucket)
		place = ""
		progress = ""
	var quest := Quests.by_id(String(lead["quest_id"]))
	var ready := not quest.is_empty() and Quests.is_ready(quest, progression.quests, items)
	# Where to go: the place, or for a quest that roams, where it's found.
	if place == "" and not quest.is_empty() and progression.prologue == Prologue.DONE:
		place = Quests.where(quest, Town.done_projects(GameState.settlement))
	_write_slip(Text.t("Next"), Text.t(KINDS[kind]), step, place, Text.t("READY") if ready else progress, ready)


func _write_slip(word: String, kind: String, step: String, place: String, count: String, ready: bool) -> void:
	var mark := _art.marked("slip")
	var box: Array = mark["box"]
	var line: float = mark["line"]
	var px: int = _sizes([18])[0]
	# Two lines for the step, three when that would make them small.
	var sizes := _sizes([20, 19, 18, 17, 16])
	var fit := sizes.find_custom(func(size: int) -> bool: return BookSheet.wrapped(step, (LEFT_ENDS - mark["step"][0]) * Book.PX, size, true).size() <= 2)
	var size: int = sizes[fit] if fit >= 0 else sizes[2]
	var words := BookSheet.wrapped(step, (LEFT_ENDS - mark["step"][0]) * Book.PX, size, true)
	var first_line: float = mark.get("kind_line", line)
	var top: float = box[1] + 3.0 + first_line / 2.0
	var from: float = box[1] + 3.0 + first_line + line / 2.0
	var told := now_told(word)
	var beside: float = LEFT_ENDS - mark["place"][0] - (Book.wide(count, px, true) / Book.PX + 4.0 if count != "" else 0.0)
	var spots := _sizes([18, 17, 16])
	var whereabouts := BookSheet.wrapped(place, beside * Book.PX, Book.fitting(place, beside * Book.PX, spots))
	var tall: float = first_line + line * (words.size() + (0 if place == "" and count == "" else whereabouts.size())) + 4.0
	# The paper first, then what it says.
	_art.stretch(slip, "shared/slip", Vector2(box[0], box[1]), box[2] + 3, tall + 3)
	BookSheet.say(slip, word, Vector2(mark["kind"][0], top), px, UiStyle.LAMP, true)
	var after: float = mark["kind"][0] + Book.wide(word, px, true) / Book.PX + 4.0
	if kind != "":
		BookSheet.say(slip, kind, Vector2(after, top), px, UiStyle.FADED)
		after += Book.wide(kind, px) / Book.PX
	var following := Text.t("FOLLOWING").to_lower()
	var edge := LEFT_ENDS
	if not told and not _large and GameState.progression.tracked == "" and after + 6.0 + Book.wide(following, px, true) / Book.PX <= edge:
		BookSheet.say(slip, following, Vector2(edge, top), px, UiStyle.LAMP, true, "right")
	var said := BookSheet.say(slip, "\n".join(words), Vector2(mark["step"][0], from), size, UiStyle.INK, true, "left", line)
	if told:
		return
	now_step = said
	var y := from + line * words.size()
	if place != "":
		_art.stamp(slip, "journal/place", [mark["diamond"][0], roundf(y)])
		now_place = BookSheet.say(slip, "\n".join(whereabouts), Vector2(mark["place"][0], y), Book.fitting(place, beside * Book.PX, spots), UiStyle.FADED, false, "left", line)
	if count != "":
		now_count = BookSheet.say(slip, count, Vector2(edge, y), px, UiStyle.GAIN if ready else UiStyle.INK, true, "right")


## Whether the slip says there is nothing next.
func now_told(word: String) -> bool:
	return word == Text.t("The story is told")


## The list's lines: every open thread by its group, what each group says
## besides, and last what is done.
func _threads() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var index := 0
	for group: String in Journal.GROUPS:
		var members := rows.filter(func(row: Dictionary) -> bool: return row["group"] == group)
		var notes := _notes(group, members.is_empty())
		var firsts := _board_firsts() if group == "bounties" else ""
		if members.is_empty() and notes.is_empty() and firsts == "":
			continue
		out.append(_head(Text.t(Journal.GROUP_NAMES[group])))
		if firsts != "":
			out.append(_note(firsts))
		for at in members.size():
			# The courier's satchel (PIX-253 step 2), named over the first letter.
			if members[at]["letter"] and (at == 0 or not members[at - 1]["letter"]):
				out.append(_head(Text.t("The courier's satchel"), true))
			out.append(_row(index))
			index += 1
		for note in notes:
			out.append(_note(note))
	var kept := Journal.kept(GameState.progression)
	if not kept.is_empty():
		var last: Array[String] = []
		for quest: Dictionary in kept.slice(maxi(0, kept.size() - 3)):
			last.append(quest["name"])
		# One quest is no "1 quests" (PIX-567); a plain list, in the book's
		# order, and past three only some, said so (PIX-601: "the latest First
		# Catch, The Saltmere Mermaid" named the book's first as the latest).
		out.append(_note(Text.t("Done: 1 quest: %s.") % last[0] if kept.size() == 1 \
				else (Text.t("Done: %d quests: %s.") if kept.size() <= 3 else Text.t("Done: %d quests, among them %s.")) % [kept.size(), ", ".join(last)]))
	return out


## What a group says besides its rows: why it's empty, what's coming.
func _notes(group: String, empty: bool) -> Array[String]:
	var out: Array[String] = []
	match group:
		"story":
			if empty:
				out.append(Text.t("The story is told"))
			# The letters behind them are a line, read on their own page.
			var delivered := Letters.satchel(GameState.progression).filter(func(carried: Dictionary) -> bool: return carried["delivered"]).size()
			if delivered > 0:
				out.append(Text.t("Maren's letters delivered: %d. They're kept on the Letters page.") % delivered)
		"people":
			# None open now, though some may be done (PIX-614: "No quests taken
			# yet" stood two lines over "Done: 1 quest").
			if empty:
				out.append(Text.t("No quests open now. Someone with a ! over their head has one for you."))
		"bounties":
			var floors := Bearing.board_floors(GameState.progression, GameState.settlement)
			var next := Hunts.next_notice(floors)
			var when := BountyScreen.goes_up_when(next)
			if Hunts.notices(floors, GameState.progression.hunted).is_empty():
				if when != "":
					out.append(Text.t("No notices on the bounty board now. The next goes up when %s.") % when)
				elif not next.is_empty():
					out.append(Text.t("No notices on the bounty board now."))
			elif when != "":
				out.append(Text.t("Another notice goes up when %s.") % when)
	return out


## The bounty board's own two, which are no hunts, first under the
## Bounties (PIX-657: the journal named the hunts alone, never the foe
## keeping the hero's gold nor the week's legend), or "".
static func _board_firsts() -> String:
	var firsts: PackedStringArray = []
	var held := GameState.spoils.grudge()
	if not held.is_empty():
		firsts.append(Text.t("%s, who has your gold") % held["name"])
	var legend := GameState.spoils.legend()
	if not legend.is_empty():
		firsts.append(Text.t("%s, this week's legend") % legend["name"])
	return "" if firsts.is_empty() else Text.t("On the bounty board: %s.") % Text.listed(firsts)


## One thread's row: its name, how far along it is (a tally of pen strokes,
## or "ready"), and what it pays. A letter wears its envelope, a bounty its
## skull.
func _thread_row(index: int, x: float, mid: float) -> float:
	var row := rows[index]
	var count: float = x + _list["count"][0]
	var px: int = _sizes([18])[0]
	var progress: String = row["progress"]
	var bare: bool = progress == "" and not row["ready"] and int(row["bounty"]) == 0 and not row["letter"]
	var name: Array = _list["name"]
	# The ring round it stops short of the tally.
	# A letter has no tally: its envelope leaves a long name more room.
	var aside: float = 13.0 if row["letter"] and progress == "" and not row["ready"] and not _large else 0.0
	var wide := _name(row["title"], x + name[0], mid, _list["window"][2] - 16.0 if bare else name[2] - (8.0 if _large else 0.0) + maxf(0.0, aside - 4.0))
	var end := count + aside
	if row["ready"]:
		_art.stamp(listed, "shared/tick", [count, mid + 1])
		var said := Text.t("READY").to_lower()
		BookSheet.say(listed, said, Vector2(count + 11, mid), px, UiStyle.GAIN, true)
		end += 11 + Book.wide(said, px, true) / Book.PX
	elif progress != "":
		var have := int(progress.get_slice("/", 0))
		var need := int(progress.get_slice("/", 1))
		var at: float = x + _list["tally"][0]
		if need <= _list["tally_most"]:
			for i in need:
				_art.stamp(listed, "journal/tally_ink" if i < have else "journal/tally_pencil", [at + i * _list["tally_step"], mid], i)
			at += need * _list["tally_step"] + 3
		BookSheet.say(listed, progress, Vector2(at, mid), px, UiStyle.INK, true)
		end = at + Book.wide(progress, px, true) / Book.PX
	elif row["letter"]:
		_art.stamp(listed, "journal/post_letter", [end + 6, mid])
		end += 14
	elif int(row["bounty"]) > 0:
		_art.stamp(listed, "journal/bounty", [count + 6, mid])
		end += 12
	if _list["pay"] != null:
		var pays := _pays(row)
		var edge: float = x + _list["window"][2] - 3
		px = Book.fitting(pays, (edge - end - 3) * Book.PX, [18, 17, 16])
		if pays != "" and Book.wide(pays, px) <= (edge - end - 3) * Book.PX:
			BookSheet.say(listed, pays, Vector2(edge, mid), px, UiStyle.FADED, false, "right")
	return wide


## What a thread pays in money, for its row: its card says the rest.
static func _pays(row: Dictionary) -> String:
	if int(row["bounty"]) > 0:
		return Text.t("%d gold") % int(row["bounty"])
	if row["pay"] == "":
		return ""
	var quest := Quests.by_id(row["id"])
	var parts: PackedStringArray = []
	for part: Array in [["gold", Text.t("%d gold")], ["xp", Text.t("%d XP")]]:
		if int(quest.get("reward", {}).get(part[0], 0)) > 0 and not quest.has("choice"):
			parts.append(part[1] % int(quest["reward"][part[0]]))
	return ", ".join(parts)


func _can_follow() -> bool:
	return selected < rows.size() and rows[selected]["follows"] and rows[selected]["id"] != followed


## The chosen thread's card: who asks, with their face when the words leave
## it room, what they ask and where, what it pays, and what E does.
func _card() -> void:
	Layout.clear(about)
	var row := rows[selected]
	var mark := _art.marked("card")
	_art.lay(about, String(mark.get("picture", "journal/card.png")).trim_suffix(".png"))
	# The step is the card's when it isn't the row's tally: said first.
	var step: String = row["line"] if row["progress"] == "" else ""
	var asked := String(row["detail"]).replace(" (%s)" % row["from"], "") if row["from"] != "" else String(row["detail"])
	var pay: String = row["pay"]
	var face: Texture2D = null
	if row["who"] != "" and mark["face"] != null:
		face = Faces.of(String(Npcs.by_id(row["who"], GameState.settlement.settlers).get("sprite", "")))
	var foot: float = mark["key"][1] - 0.5
	var bare: Dictionary = mark["without_face"]
	# Beside the face while its words keep to 18 px, else over the whole card,
	# else in a window that pages.
	var tries: Array = [[true, 18]] if face != null else []
	for px: int in ([UiStyle.BIG, 27, 24] if _large else [20, 18, 17, 16]):
		tries.append([false, px])
	var layer := Control.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	about.add_child(layer)
	var x := 0.0
	for attempt: Array in tries:
		Layout.clear(layer)
		var faced: bool = attempt[0]
		var px: int = attempt[1]
		var last: bool = attempt == tries[-1]
		x = mark["words"][0] if faced or _large else bare["x"]
		var wide: float = mark["words"][2] if faced or _large else bare["w"]
		var small := _sizes([18])[0] as int
		var y := BookSheet.write(layer, row["title"], [x, mark["title"][1], wide - (0 if faced else 6), 0], _sizes([24, 22, 20, 18]), UiStyle.INK, true, "left", 1 if faced or _large else 1)
		if row["from"] != "":
			y = BookSheet.write(layer, row["from"], [x, y, wide, 0], _sizes([18, 17, 16]), UiStyle.FADED, false, "left", 1)
		if step != "":
			y = BookSheet.write(layer, step, [x, y, wide, 0], [mini(px, 24)], UiStyle.INK, true, "left", 1)
		var said := BookSheet.wrapped(asked, wide * Book.PX, px)
		var after := y + BookSheet.leading(px) * said.size()
		# What it pays under the words, or on E's line where that has room.
		var under := pay != "" and after + BookSheet.leading(small) <= foot + 0.5
		var free := _act_line(layer, x, mark) + 4.0
		var beside: float = bare["pays_right"][0] - free
		if after > foot + 0.5 or (pay != "" and not under and Book.wide(pay, small - 2) > beside * Book.PX):
			if not last:
				continue
		# Words that fit stand broken as counted, so no line more stands on the
		# pay; only words that run past the card break beside a bar.
		var runs_over := after > foot + 0.5
		var words := asked if runs_over else "\n".join(said)
		detail = BookSheet.say(layer, words, Vector2(x, y + BookSheet.leading(px) / 2.0), px, UiStyle.INK, false, "left", BookSheet.leading(px))
		var top := detail.position.y
		layer.remove_child(detail)
		reader = Layout.reader(detail, wide * Book.PX)
		if not runs_over:
			reader.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			detail.autowrap_mode = TextServer.AUTOWRAP_OFF
		layer.add_child(reader)
		reader.position = Vector2(x * Book.PX, top)
		var room := maxi(1, Book.lines_in(detail, foot * Book.PX - top + 3.0))
		Layout.read(reader, words, room, 1)
		if not reader.get_v_scroll_bar().changed.is_connected(_set_footer):
			reader.get_v_scroll_bar().changed.connect(_set_footer)
		if pay != "":
			var paid: float = after if under else mark["act"][1] + 1.0
			if under:
				BookSheet.write(layer, pay, [x, paid, wide, 0], [small, small - 1, small - 2], UiStyle.FADED)
			else:
				BookSheet.write(layer, pay, [free, paid, beside, 0], [small, small - 1, small - 2], UiStyle.FADED, false, "right")
		if faced:
			_art.stamp(layer, "shared/frame", mark["face"])
			layer.add_child(Book.drawn(face, Vector2(mark["face"][0], mark["face"][1])))
		break


## What E does with the thread chosen, its key beside it; on the one
## followed, that it is. Returns where the line ends.
func _act_line(layer: Control, x: float, mark: Dictionary) -> float:
	var row := rows[selected]
	if not row["follows"]:
		return x
	var px: int = _sizes([20])[0]
	var y: float = mark["key"][1] + mark["key"][3] / 2.0
	if not _can_follow():
		_art.stamp(layer, "shared/bow", [x + 6, y])
		return x + 15.0 + BookSheet.say(layer, Text.t("FOLLOWING").to_lower(), Vector2(x + 15, y), px, UiStyle.LAMP, true).size.x / Book.PX
	var from := x
	if not Touch.enabled():
		var cap := UiStyle.keys("{key:interact}")
		layer.add_child(cap)
		cap.position = Vector2(x * Book.PX, y * Book.PX - cap.get_combined_minimum_size().y / 2.0).round()
		from += cap.get_combined_minimum_size().x / Book.PX + 3.0
	var said := BookSheet.say(layer, Text.t("follow it"), Vector2(from, y), px, UiStyle.LAMP, true)
	_press_on(layer, [x, y - 8, said.size.x / Book.PX + from - x + 4, 16], _follow_chosen)
	return from + said.size.x / Book.PX


func _follow_chosen() -> void:
	_follow(selected)


## Follows a row (E, the pad's A, a click): the slip, the thread and the HUD
## turn to it, and the save keeps it. A row that leads nowhere (market day,
## the house) is only chosen.
func _follow(index: int) -> void:
	if index < 0 or index >= rows.size():
		return
	selected = index
	if rows[index]["follows"] and Journal.follow(GameState.progression, rows[index]["id"]):
		GameState.mark_dirty()
		followed = Journal.followed(GameState.progression, GameState.settlement, GameState.pack.items)
		_fill_now()
		_tell_hud()
		Sound.play("ui_open")
	_choose(index, false)


## The HUD looks again now - the Next line, the arrow, the map's
## goal - rather than at its next half-second.
func _tell_hud() -> void:
	var hud := _hud()
	if hud != null:
		hud.next.look_again()


## The world's HUD (the journal stands on the world), or null where there's
## none (a test's stand-in).
func _hud() -> Hud:
	var world := get_parent() as World
	return world.hud if world != null else null


## The red thread, from the slip's pin to the place on the map the story is
## at, or down the fold to the row followed, tied there with a bow.
func _thread() -> void:
	var fresh := over.get_child_count() == 0
	Layout.clear(over)
	if now_step == null:
		return
	var mark := _art.marks["slip"] as Dictionary
	var at: float = _art.marks["list"]["thread_x"]
	var row := standing.find_custom(func(shown: Dictionary) -> bool: return rows[shown["index"]]["id"] == followed)
	if followed == Journal.STORY:
		var stop: String = "pixelheim" if _told() else _art.marks["chapters"][str(_chapter())]["stop"]
		_art.lay(over, "journal/thread_" + stop)
		_art.stamp(over, "shared/bow", _art.marks["stops"][stop]["bow"])
		over.add_child(Book.stamp("pin", mark["pin_left"] if stop in ["pixelheim", "blackiron", "frostgate"] else mark["pin_right"]))
		if row >= 0:
			_art.stamp(over, "shared/bow", [at, standing[row]["mid"]])
	elif rows.any(func(thread: Dictionary) -> bool: return thread["id"] == followed):
		# Run out of the window, the thread goes over the edge it left by, its
		# bow with it (tied there, it was read as the next row's).
		var window: Array = _list["window"]
		var order := rows.find_custom(func(thread: Dictionary) -> bool: return thread["id"] == followed)
		var y: float = standing[row]["mid"] if row >= 0 else (float(window[1]) + 3.0 if standing.is_empty() or order < standing[0]["index"] else float(window[1] + window[3]))
		_art.lay(over, "journal/thread_rows")
		_art.stretch(over, "journal/thread_fall", Vector2(at, 33), 0.0, maxf(2.0, y - 33.0))
		if row >= 0:
			_art.stamp(over, "shared/bow", [at, y])
		over.add_child(Book.stamp("pin", mark["pin_right"]))
	if fresh and not GameState.settings.reduce_motion:
		over.modulate.a = 0.0
		over.create_tween().tween_property(over, "modulate:a", 1.0, FADE_S)


# ---- the letters ----------------------------------------------------------------------

## The Letters page: Maren's letters on the left, in the satchel's order,
## the chosen one pulled up; on the right its words and the answer.
func _letters() -> void:
	for carried: Dictionary in Letters.satchel(GameState.progression):
		pages.append(carried)
	if pages.is_empty():
		# The Chancellor's letter rides in the pack till Maren has it (PIX-434):
		# "nothing" was untrue with it listed there.
		var empty := Text.t("Only the Chancellor's letter so far, and it isn't yours to read.") if GameState.pack.items.has("chancellors_letter") else Text.t("Nothing in your satchel yet but the dust of the road.")
		_art.stamp(content, "journal/satchel", _tin.marks["empty"]["satchel"])
		BookSheet.write(content, empty, _tin.marks["empty"]["words"], _sizes([20, 19, 18]), UiStyle.FADED, false, "center", 3)
		return
	# The fifth, while Maren keeps it (PIX-253 step 8: she gives it at the
	# shrine once she's told it all). It's listed, so it's counted (PIX-614).
	if Letters.fifth_kept(GameState.progression):
		pages.append({"quest": Letters.fifth_quest(), "delivered": false, "note": Letters.fifth()["note"]})
	var delivered := pages.filter(func(letter: Dictionary) -> bool: return letter["delivered"]).size()
	_count_line(Text.t("Maren's letters - %d of %d delivered") % [delivered, pages.size()], _tin.marks["count"])
	for i in pages.size():
		_press_on(content, _tin.marks["letters"][i]["touch"], _choose.bind(i))
	# The first still to deliver, wherever it stands among them.
	var first_left := pages.find_custom(func(letter: Dictionary) -> bool: return not letter["delivered"] and not letter.has("note"))
	_choose(first_left if first_left >= 0 else (pages.size() - 1 if not pages[-1].has("note") else pages.size() - 2))


## The five envelopes, the chosen one a little out of the row: whose each
## is, whether it's delivered (its stamp struck) or sealed (its wax whole),
## and the thread to its words.
func _tin_out() -> void:
	Layout.clear(listed)
	Layout.clear(over)
	for i in pages.size():
		var letter := pages[i]
		var quest: Dictionary = letter["quest"]
		var mark: Dictionary = _tin.marks["letters"][i]
		var on := i == selected
		var layer := Control.new()
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		listed.add_child(layer)
		_tin.lay(layer, "letters/letter_%d%s" % [i + 1, "_lit" if on else ""])
		var who := whose(quest["id"])
		var called := who[0] if _large or quest["id"] == ORDER[4] else "%s, %s" % [who[0], Text.mid(who[1])]
		BookSheet.write(layer, called, mark["name"], _sizes([20, 19, 18, 17, 16]), UiStyle.INK, true)
		var state: Array = mark["state"]
		if letter["delivered"]:
			_tin.stamp(layer, "shared/tick", mark["tick"])
		if letter.has("note") and not _large:
			BookSheet.write(layer, letter["note"], [state[0], state[1], 140, state[3]], [18, 17, 16], UiStyle.FADED)
		elif not _large:
			var kept := 9 if letter["delivered"] else 0
			BookSheet.write(layer, (Text.t("DELIVERED") if letter["delivered"] else Text.t("SEALED")).to_lower(), [state[0] + kept, state[1], state[2], state[3]], [18], UiStyle.GAIN if letter["delivered"] else UiStyle.FADED, letter["delivered"])
		var gold := int(quest["reward"].get("gold", 0))
		# The fifth was never meant for the post: no stamp on it.
		if gold > 0 and quest["id"] != ORDER[4]:
			_tin.stamp(layer, "shared/postage", mark["postage"])
			BookSheet.say(layer, str(gold), Vector2(mark["price"][0], mark["price"][1]), 18, PRICE, true, "center")
		if letter["delivered"]:
			_tin.stamp(layer, "letters/cancel_%d" % (i + 1), mark["postage"])
		elif not letter.has("note"):
			_tin.stamp(layer, "letters/wax", mark["seal"])
		if on:
			var up: float = _tin.marks["pulls"] * Book.PX
			layer.position.y = -up
			if not GameState.settings.reduce_motion:
				layer.position.y = 0.0
				layer.create_tween().tween_property(layer, "position:y", -up, LIFT_S)
	# The tin stands before them.
	_tin.lay(listed, "letters/tin")
	var plate: Array = _tin.marks["tin_plate"]
	BookSheet.say(listed, Text.t("Biscuits"), Vector2(plate[0] + plate[2] / 2.0, plate[1] + plate[3] / 2.0), 26, PLATE, true, "center")
	_tin.lay(over, "letters/thread_%d" % (selected + 1))
	over.add_child(Book.stamp("pin", _tin.marks["letters"][selected]["pin"]))
	over.add_child(Book.stamp("pin", [222, 32]))


## The chosen letter: sealed, its envelope and the courier's rule; once
## delivered Maren's words on their sheet and, under them, the answer that
## came back, round the face of who sent it. With Large reading text these
## are two leaves, turned with E.
func _letter() -> void:
	Layout.clear(about)
	var letter := pages[selected]
	var quest: Dictionary = letter["quest"]
	var marks := _tin.marks
	var big: Dictionary = marks["large"]
	if not letter["delivered"]:
		_tin.lay(about, "letters/sealed")
		var sealed: Dictionary = marks["sealed"]
		var wide := RIGHT_ENDS - RIGHT_BEGINS
		var down := BookSheet.write(about, String(quest["addressed"]), [RIGHT_BEGINS, sealed["heading"][1], wide, 0], [30, 27, 24] if _large else [24, 22, 20], UiStyle.INK, true, "left", 2)
		if not letter.has("note"):
			down = BookSheet.write(about, String(quest["brief"]), [RIGHT_BEGINS, down + 2, wide, 0], _sizes([20, 19, 18]), UiStyle.INK, false, "left", 5)
		BookSheet.write(about, String(letter.get("note", Text.t("A courier never reads the post."))), [RIGHT_BEGINS, down + 3, wide, 0], _sizes([18]), UiStyle.FADED, false, "left", 2)
		return
	var hers := "\n".join(quest["letter"])
	# How she signs: « - Maren », or a hurried « - M. ».
	var signed := "M." if hers.ends_with("M.") else "Maren"
	hers = hers.trim_suffix(signed).strip_edges().trim_suffix("-").trim_suffix("\u00a0").strip_edges()
	if leaf == 0:
		var sheet: Array = big["sheet"] if _large else marks["sheet"]
		var room: Array = big["sheet_words"] if _large else marks["sheet_words"]
		var lead: float = big["line"] if _large else marks["line"]
		var sizes := _sizes([20, 19, 18, 17, 16])
		var most := 180.0 if _large else 96.0
		var fit := sizes.find_custom(func(px: int) -> bool: return BookSheet.wrapped(hers, room[2] * Book.PX, px).size() * lead + 22.0 <= most)
		var px: int = sizes[fit]
		var words := BookSheet.wrapped(hers, room[2] * Book.PX, px)
		var tall := maxf(68.0, words.size() * lead + 22.0)
		_tin.stretch(about, "letters/sheet", Vector2(sheet[0], sheet[1]), 0.0, tall + 3.0)
		BookSheet.say(about, "\n".join(words), Vector2(room[0], room[1] + 4), px, UiStyle.INK, false, "left", lead)
		var sign := Vector2(marks["signature"][0], room[1] + words.size() * lead + marks["signature"][1])
		BookSheet.say(about, signed, sign, 26, UiStyle.LAMP, true, "right")
		_tin.stamp(about, "letters/flourish", [sign.x, sign.y])
		_portrait("maren", marks["maren"], "letters/frame_lilac")
		if _large:
			_press_on(about, [222, 25, 188, 184], _turn.bind(1))
			return
		_answer(quest, maxf(sheet[1] + tall, 95.0) + 6.0, [RIGHT_BEGINS, 0, RIGHT_ENDS - RIGHT_BEGINS], marks["answerer"], [[19, 7.2], [18, 6.9], [17, 6.6], [16, 6.2]], func(_top: float, foot: float) -> Array:
			return [RIGHT_BEGINS, (marks["answerer"][0] - 5.0 if foot > marks["answerer"][1] - 1 else RIGHT_ENDS) - RIGHT_BEGINS])
		return
	var beside: Array = big["answer_beside"]
	var under: Array = big["answer"]
	_answer(quest, big["answered"][1], big["answered"], big["answerer"], [[24, big["answer_line"]], [22, 8.4], [20, 7.7]], func(top: float, _foot: float) -> Array:
		return [float(beside[0]), float(beside[1])] if top < under[1] else [RIGHT_BEGINS, RIGHT_ENDS - RIGHT_BEGINS])
	_press_on(about, [222, 25, 188, 184], _turn.bind(1))


## What came back, from `y` down: who answered, then their words beside or
## round their face, in the first of `sizes` ([px, lead]) that holds them.
## Words too long for that take the whole page, and the face gives way.
func _answer(quest: Dictionary, y: float, heading: Array, face: Array, sizes: Array, room: Callable) -> void:
	var from := BookSheet.write(about, Homecoming.answered(quest, GameState.progression), [heading[0], y, heading[2], 0], _sizes([18]), UiStyle.LAMP, true, "left", 6) + 1.0
	var whole := func(_top: float, _foot: float) -> Array: return [RIGHT_BEGINS, RIGHT_ENDS - RIGHT_BEGINS]
	for around: Callable in [room, whole]:
		for size: Array in sizes:
			var runs := _flowed(Letters.answer(quest), from, 209.0, around, size[0], size[1])
			if runs.is_empty():
				continue
			for run: Dictionary in runs:
				BookSheet.say(about, run["text"], Vector2(run["x"], run["y"]), size[0], UiStyle.INK, false, "left", size[1])
			if around == room:
				_portrait(String(Npcs.by_id(quest["objective"]["to"], []).get("sprite", "")), face)
			return


## `texts` down the page from `y`, each line where `room` puts it (from its
## top and its foot: [x, wide]): [{text, x, y}], lines that begin alike in
## one; empty when they run past `foot`.
func _flowed(texts: Array, y: float, foot: float, room: Callable, px: int, lead: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for text: String in texts:
		var left := text
		var fresh := true
		while left != "":
			if y + lead > foot + 1.0:
				return []
			var at: Array = room.call(y, y + lead)
			var line := BookSheet.wrapped(left, at[1] * Book.PX, px)[0]
			if not fresh and out[-1]["x"] == at[0]:
				out[-1]["text"] += "\n" + line
			else:
				out.append({"text": line, "x": at[0], "y": y + lead / 2.0})
			fresh = false
			left = left.substr(line.length()).strip_edges()
			y += lead
		y += 1.6
	return out


## A face in its frame, its corner on `mark`; nothing for one nobody drew.
func _portrait(sprite: String, mark: Array, frame := "shared/frame") -> void:
	var face := Faces.of(sprite)
	if face == null:
		return
	_tin.stamp(about, frame, mark)
	about.add_child(Book.drawn(face, Vector2(mark[0], mark[1])))


## How many leaves the open page has: a letter delivered has two with Large
## reading text, the feats as many as they fill.
func _leaves() -> int:
	match tab:
		"letters":
			return 2 if _large and selected < pages.size() and pages[selected]["delivered"] else 1
		"feats":
			return ceili(float(pages.size()) / (2 * _feat_rows()))
	return 1


func _turn(by: int) -> void:
	leaf = wrapi(leaf + by, 0, _leaves()) if tab == "letters" else clampi(leaf + by, 0, _leaves() - 1)
	Sound.play("ui_page")
	if tab == "letters":
		_letter()
	else:
		_medals()
	_set_footer()


# ---- the post -------------------------------------------------------------------------

## The Post's page: what the box on the square holds this morning, then the
## pieces in the satchel, sealed, and the ones delivered, newest first.
func _post() -> void:
	var post := GameState.post
	var mark: Dictionary = _art.marks["post"]
	var waiting := GameState.posting.in_box().size()
	var box_line := Text.t("Nothing in the post box today. Fresh post comes in the morning.")
	if waiting == 1:
		box_line = Text.t("The post box on the square holds one piece this morning.")
	elif waiting > 1:
		box_line = Text.t("The post box on the square holds %d pieces this morning.") % waiting
	elif post.taken >= GameState.posting.today():
		box_line = Text.t("You've taken today's post. The box fills again in the morning.")
	_art.stamp(content, "journal/post_box", mark["box"], 1 if waiting > 0 else 0)
	# Clear of the box's flag.
	var said_at: float = mark["said"][0] + 4.0
	BookSheet.write(content, box_line, [said_at, mark["said"][1], LEFT_ENDS - said_at, 0], _sizes([20, 18, 17, 16]), UiStyle.INK, false, "left", 5 if _large else 4)
	var all: Array[Dictionary] = [_head(Text.t("In your satchel"))]
	for id: String in post.bag:
		if not Post.piece(id).is_empty():
			pages.append({"entry": Post.piece(id), "delivered": false})
			all.append(_row(pages.size() - 1))
	if pages.is_empty():
		all.append(_note(Text.t("Nothing to deliver just now.")))
	if not post.delivered.is_empty():
		all.append(_head(Text.t("Delivered: %d") % post.delivered.size()))
	for at in range(post.delivered.size() - 1, -1, -1):
		if not Post.piece(post.delivered[at]).is_empty():
			pages.append({"entry": Post.piece(post.delivered[at]), "delivered": true})
			all.append(_row(pages.size() - 1))
	_start_list(_list_mark(), all, _post_row)
	if pages.is_empty():
		# Nothing to read yet: the notice the Post went up with.
		_tin.stretch(about, "letters/sheet", Vector2(253, 52), 0.0, 100.0)
		BookSheet.write(about, Post.opened_line(), [263, 60, 104, 0], _sizes([20, 18]), UiStyle.INK, false, "left", 9)
		return
	_choose(0)


## A piece of the post on its row: what it is (a letter, a note, a parcel),
## whose, and a tick once it's delivered.
func _post_row(index: int, x: float, mid: float) -> float:
	var entry: Dictionary = pages[index]["entry"]
	var kind := "journal/post_" + String(entry["kind"])
	_art.stamp(listed, kind if ResourceLoader.exists(Book.DIR + kind + ".png") else "journal/post_letter", [x + _list["piece"][0], mid])
	if pages[index]["delivered"]:
		_art.stamp(listed, "shared/tick", [x + _list["state"][0] - 10, mid + 1])
	return _name(String(entry["addressed"]), x + _list["name"][0], mid, _list["name"][2])


## The chosen piece: sealed, what its outside says (a courier never reads
## the post); delivered, its words beside its sender's face, and what was
## said as it was handed over. Its thread, and where it goes or went.
func _piece() -> void:
	Layout.clear(about)
	var entry: Dictionary = pages[selected]["entry"]
	var delivered: bool = pages[selected]["delivered"]
	var mark: Dictionary = _art.marks["post"]
	var title := String(Post.thread(Post.thread_of(String(entry["id"]))).get("title", ""))
	var where := Post.where(entry, GameState.progression, GameState.settlement)
	var went := String(GameState.post.places.get(entry["id"], ""))
	if delivered and went != "":
		where = Catalog.place_name(went)
	var written := "\n".join(entry["words"]) if delivered else String(entry["note"])
	var room: Array = mark["sheet_words"]
	var sheet: Array = mark["sheet"]
	var sizes := _sizes([20, 19, 18, 17, 16])
	var k := 1.35 if _large else 1.0
	var fit := sizes.find_custom(func(px: int) -> bool: return BookSheet.wrapped(written, room[2] * Book.PX, px).size() * 8.0 * k + 14.0 <= 82.0)
	var px: int = sizes[fit]
	var words := BookSheet.wrapped(written, room[2] * Book.PX, px)
	var lead := 8.0 * k if fit >= 0 else BookSheet.leading(px)
	var tall := maxf(68.0, words.size() * lead + 14.0)
	_tin.stretch(about, "letters/sheet", Vector2(sheet[0], sheet[1]), 0.0, tall + 3.0)
	BookSheet.say(about, "\n".join(words), Vector2(room[0], room[1] + 4), px, UiStyle.INK if delivered else UiStyle.FADED, false, "left", lead)
	_portrait(String(Npcs.by_id(Post.sender(entry), GameState.settlement.settlers).get("sprite", "")), mark["face"])
	# Under them, from as big as it goes: whose, its thread, what was said.
	var top := maxf(sheet[1] + tall, 95.0) + 4.0
	var under := Control.new()
	under.mouse_filter = Control.MOUSE_FILTER_IGNORE
	about.add_child(under)
	var x := RIGHT_BEGINS
	var wide := RIGHT_ENDS - x
	for size: int in _sizes([20, 19, 18, 17, 16]):
		Layout.clear(under)
		var small: int = mini(size, _sizes([18])[0])
		var y := BookSheet.write(under, String(entry["addressed"]), [x, top, wide, 0], _sizes([24, 22, 20]) if not _large else [27, 24], UiStyle.INK, true, "left", 2)
		y = BookSheet.write(under, "%s (%s)" % [Text.t("%s - %s") % [title, where] if where != "" else title, Post.tags(entry)[1 if delivered else 0].to_lower()], [x, y, wide, 0], [small], UiStyle.FADED)
		if delivered:
			y = BookSheet.write(under, Text.t("As it was handed over:"), [x, y + 2, wide, 0], [small], UiStyle.LAMP, true)
			for said: String in entry["said"]:
				y = BookSheet.write(under, said, [x, y + 1, wide, 0], [size], UiStyle.INK, false, "left", 99)
		if y <= 210.0:
			break


# ---- the postmarks --------------------------------------------------------------------

## The courier's book: nine postmarks to earn, three by three - struck in
## their ink, or an empty ring for a place still to be stamped, its name
## kept back until the hero has been there.
func _book() -> void:
	var post := GameState.post
	places = Post.pages(post, GameState.world.discovered)
	var mark: Dictionary = _art.marks["postmarks"]
	var all := Post.book()
	# Counted against the rings drawn (PIX-689), reached or not.
	var stamped := all.filter(func(page: Dictionary) -> bool: return post.stamps.has(page["place"])).size()
	_count_line(Text.t("%d of %d stamped") % [stamped, all.size()], mark["count"])
	for i in all.size():
		var place: String = all[i]["place"]
		var at := _ring_at(place)
		var known := place in places
		_art.stamp(content, "journal/album_" + (place if post.stamps.has(place) else "empty"), at)
		var corner := Vector2(at[0], at[1]) - Vector2(mark["mark"][0], mark["mark"][1])
		var name: Array = mark["name"]
		if not known:
			BookSheet.say(content, "?", Vector2(at[0] + 0.5, at[1]), 24, UiStyle.FADED, true, "center")
			continue
		BookSheet.write(content, Catalog.place_name(place), [corner.x + name[0], corner.y + name[1], name[2], name[3]], _sizes([18, 17, 16]) if not _large else [20, 18, 16], UiStyle.INK if post.stamps.has(place) else UiStyle.FADED, post.stamps.has(place), "center", 2, 6.4)
		_press_on(content, [corner.x, corner.y, mark["cell"][0] - 2, mark["cell"][1]], _choose.bind(places.find(place)))
	if places.is_empty():
		BookSheet.write(about, Text.t("No pages yet. Deliver a piece of post and its place gets a page."), [230, 90, 170, 0], _sizes([20, 18]), UiStyle.FADED, false, "center", 4)
		return
	_choose(0)


func _ring_at(place: String) -> Array:
	var mark: Dictionary = _art.marks["postmarks"]
	var at := Post.book().find_custom(func(page: Dictionary) -> bool: return page["place"] == place)
	var columns := int(mark["columns"])
	return [mark["grid"][0] + (at % columns) * mark["cell"][0] + mark["mark"][0], mark["grid"][1] + (at / columns) * mark["cell"][1] + mark["mark"][1]]


## The place under or over the chosen one; from the foot of a column the
## next one's head, so W/S alone reach them all.
func _place_by(by: int) -> int:
	var columns := int(_art.marks["postmarks"]["columns"])
	var order: Array[String] = []
	for column in columns:
		for at in range(column, Post.book().size(), columns):
			if Post.book()[at]["place"] in places:
				order.append(Post.book()[at]["place"])
	return places.find(order[wrapi(order.find(places[selected]) + by, 0, order.size())])


## The known place to the left or right of the chosen one on its row, -1 past
## the last.
func _place_beside(by: int) -> int:
	if places.is_empty():
		return -1
	var book := Post.book()
	var columns := int(_art.marks["postmarks"]["columns"])
	var at := book.find_custom(func(page: Dictionary) -> bool: return page["place"] == places[selected])
	var to := at + by
	while to >= 0 and to < book.size() and to / columns == at / columns:
		if book[to]["place"] in places:
			return places.find(book[to]["place"])
		to += by
	return -1


## The chosen place's page: its postmark, the day it was first stamped, who
## had post there, what the courier kept from it, and what was delivered.
func _place() -> void:
	Layout.clear(lit)
	Layout.clear(about)
	var place := places[selected]
	var post := GameState.post
	var mark: Dictionary = _art.marks["postmarks"]
	_art.stamp(lit, "journal/album_chosen", _ring_at(place))
	var leaf_page := Control.new()
	leaf_page.name = "book_page"
	leaf_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	about.add_child(leaf_page)
	var stamped := post.stamps.has(place)
	_art.stamp(leaf_page, "journal/album_" + (place if stamped else "empty"), mark["mark_at"])
	var name: Array = mark["place"]
	var down := BookSheet.write(leaf_page, Catalog.place_name(place), name, [30, 27, 24, 22, 20], UiStyle.INK, true, "left", 1)
	var dated := Text.t("First stamped on day %d.") % (int(post.stamps[place]) + 1) if stamped else Text.t("Not stamped yet: no post delivered here.")
	BookSheet.write(leaf_page, dated, [mark["dated"][0], down + 1, mark["dated"][2], 0], _sizes([18]), UiStyle.FADED, false, "left", 2)
	var x := RIGHT_BEGINS
	var wide := RIGHT_ENDS - x
	var y: float = mark["post_for"][1]
	var px: int = _sizes([18])[0]
	var ids := Post.delivered_at(post, place)
	var who: Array[String] = []
	var kept: Array[String] = []
	for id: String in ids:
		var entry := Post.piece(id)
		var person := String(Npcs.by_id(Post.addressee(entry), []).get("name", ""))
		if String(entry.get("to", "")) == "fafnyr":
			person = Text.t("Fafnyr, care of Hilda")
		# Inside the sentence: « le maire Aldric », not « Le maire ».
		person = Text.mid(person)
		if person != "" and person not in who:
			who.append(person)
		var things := Post.kept(entry)
		if things["gift"] != "":
			kept.append(Catalog.item_name(things["gift"]))
		if things["recipe"] != "":
			kept.append(_recipe_line(things["recipe"]))
	if not who.is_empty():
		y = BookSheet.write(leaf_page, Text.t("Post for: %s") % ", ".join(who), [x, y, wide, 0], _sizes([20, 18, 17, 16]), UiStyle.INK, false, "left", 2) + 3.0
	# The biggest catch at each of the place's fishing spots (PIX-620).
	for spot: Dictionary in Bestiary.fishing_spots():
		var best: Dictionary = GameState.world.fish_records.get(spot["id"], {})
		if spot["mapId"] == place and not best.is_empty():
			y = BookSheet.write(leaf_page, Text.t("Biggest catch, %s: %s, %d cm.") % [Text.mid(Text.t(spot["name"])), Text.t(Catalog.item_name(best["item"])), best["size"]], [x, y, wide, 0], [px, px - 1, px - 2], UiStyle.INK, false, "left", 2)
			leaf_page.get_child(-1).set_meta("fish_record", spot["id"])
	if ids.is_empty():
		return
	if not kept.is_empty():
		y = BookSheet.write(leaf_page, Text.t("Kept from here:"), [x, y + 2, wide, 0], [px], UiStyle.LAMP, true)
		for line in kept:
			y = BookSheet.write(leaf_page, line, [x, y, wide, 0], [px, px - 1, px - 2], UiStyle.INK, false, "left", 2)
	# The page's ledger: what was delivered here, newest first, the oldest
	# past what the page holds counted.
	y = BookSheet.write(leaf_page, Text.t("Delivered here: %d") % ids.size(), [x, y + 2, wide, 0], [px], UiStyle.LAMP, true)
	var lead := BookSheet.leading(px)
	var shown := 0
	while shown < mini(ids.size(), BOOK_LINES) and y + lead * (1 if shown == ids.size() - 1 else 2) <= 210.0:
		var entry := Post.piece(ids[ids.size() - 1 - shown])
		var title := String(Post.thread(Post.thread_of(String(entry["id"]))).get("title", ""))
		var line := Text.t("%s - %s") % [entry["addressed"], title]
		# A long one takes two lines while the page has them, else it goes
		# without its thread.
		var long := Book.wide(line, px - 2) > wide * Book.PX
		if long and y + lead * 3.0 > 210.0:
			line = entry["addressed"]
		y = BookSheet.write(leaf_page, line, [x, y, wide, 0], [px, px - 1, px - 2], UiStyle.FADED, false, "left", 2 if long else 1)
		shown += 1
	if ids.size() > shown:
		BookSheet.write(leaf_page, Text.t("and %s") % Text.more(ids.size() - shown), [x, y, wide, 0], [px], UiStyle.FADED)


## A recipe the post wrote into the book: what it makes, from what, where
## and at what trade's level.
func _recipe_line(recipe_id: String) -> String:
	var recipe := Economy.recipe(recipe_id)
	if recipe.is_empty():
		return ""
	var needs: Array[String] = []
	var wants: Dictionary = recipe["needs"]
	for item_id: String in wants:
		needs.append(Text.count(int(wants[item_id]), Catalog.item_name(item_id)))
	var job: Dictionary = recipe["job"]
	var station := Text.t("Vex's cauldron, Alchemy %d") if job["id"] == "alchemy" else Text.t("Hilda's forge, Smithing %d")
	return Text.t("Recipe: %s, from %s (%s)") % [Catalog.item_name(String(recipe["itemId"])), ", ".join(needs), station % int(job["level"])]


# ---- the feats ------------------------------------------------------------------------

## Feats (Deeds in the code): every long goal, done or how far along, and
## its medal; two columns, a leaf turned with W/S once they fill more.
func _feats() -> void:
	for deed: Dictionary in Deeds.all():
		pages.append(deed)
	_medals()


func _feat_rows() -> int:
	return int((_art.marks["feats"]["large"] if _large else _art.marks["feats"])["rows"])


func _medals() -> void:
	Layout.clear(listed)
	var state := GameState
	var mark: Dictionary = _art.marks["feats"].duplicate()
	if _large:
		mark.merge(mark["large"], true)
	var in_column := _feat_rows()
	for spot in mini(2 * in_column, pages.size() - leaf * 2 * in_column):
		var deed := pages[leaf * 2 * in_column + spot]
		var corner: Array = mark["columns"][spot / in_column]
		var x: float = corner[0]
		var y: float = corner[1] + (spot % in_column) * mark["size"][1]
		var done: bool = deed["id"] in state.progression.deeds
		var medal := [x + mark["medal"][0], y + mark["medal"][1]]
		_art.stamp(listed, "journal/medal" if done else "journal/medal_pencil", medal)
		var icon := Book.drawn(ItemIcons.texture(deed["itemId"]), Vector2(medal[0] + mark["icon"][0], medal[1] + mark["icon"][1]))
		icon.modulate.a = 1.0 if done else 0.35
		listed.add_child(icon)
		var counted := Deeds.count(deed, state.hero, state.pack, state.progression, state.settlement, state.post)
		var name: Array = mark["name"]
		var count: Array = mark["count"]
		BookSheet.write(listed, Text.t(deed["name"]), [x + name[0], y + name[1], name[2], name[3]], _sizes([20, 19, 18, 17, 16]), UiStyle.LAMP if done else UiStyle.INK, true)
		var ends := LEFT_ENDS if spot < in_column else RIGHT_ENDS
		BookSheet.write(listed, Text.t("Done") if done else "%d/%d" % [counted[0], counted[1]], [ends - count[2], y + count[1], count[2], count[3]], _sizes([18, 17, 16]) if not _large else [24, 22, 20, 18], UiStyle.GAIN if done else UiStyle.FADED, done, "right")
		var wide: float = ends - x - mark["line"][0]
		var next := BookSheet.write(listed, Text.t(deed["line"]), [x + mark["line"][0], y + (12.0 if _large else 10.5), wide, 0], _sizes([18, 17, 16]), UiStyle.INK, false, "left", 2, 0.0 if _large else 6.8)
		BookSheet.write(listed, Text.t("Brings home: %s") % Catalog.item_name(deed["itemId"]), [x + mark["line"][0], next, wide, 0], _sizes([18, 17, 16]), UiStyle.FADED, false, "left", 1, 0.0 if _large else 6.8)
