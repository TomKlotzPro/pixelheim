class_name GoodsPage
extends BookPage
## areas: screen
## What the pack and a counter are both made of, as tools/pack_art.py draws
## them: seven tabs along the right-hand page, a list that builds only the
## rows it shows (so sixty things move as six do), the chosen one's card
## under it and the red thread from its row to the card. A page that extends
## it says what its tabs, rows and card hold, and draws the other side of the
## fold.

## The pen's loop round the chosen row, then the thread to its card.
const STROKE_S := 0.16
## A thing crossing the page: to the hero, to the satchel.
const FLY_S := 0.25
const MOTH_S := 0.15
## The middle of the card, across.
const CARD_MIDDLE := 317.0
## Where the right-hand page begins, past the fold: no ribbon is glued before it.
const FOLD := 214.0
## Words on a stamp's dark foot, and on the tab that is open.
const LIT := Color("fff6df")

## The page's json (pack.json, shop.json), and its marks with Large reading
## text's own laid over them.
var paper := {}
var marks := {}
var tab := 0
var selected := 0
var rows: Array[Dictionary] = []
## What the list shows: the tab's rows, or at a counter's Buy the pack; which
## of them is chosen (-1: none), and the first it has room for.
var listed: Array[Dictionary] = []
var lit := -1
var first := 0
## What just happened, in words.
var status: Label
## The card's words, in a window that pages when they run long.
var about: Label
var reader: ScrollContainer
var _large := ""
var _sheets: Dictionary[String, Control] = {}
var _art_kept: Dictionary[String, Texture2D] = {}
## The pen's loop round what is chosen, and the strip it's drawn from.
var _loop: TextureRect
var _loop_layer := ""
var _moving: Tween
var _held_at := 0.0
var _rolled := false
## What is lifted off the page by its picture, over everything (`_lifts`).
var carry: Carry


## The book open at the page `of`, `title` its keeper's name or its own.
func open_goods(of: String, title: String) -> void:
	status = Label.new()
	tree_exiting.connect(status.free)
	paper = Book.doc(of)
	marks = (paper["marks"] as Dictionary).duplicate()
	if GameState.settings.large_text:
		_large = "_large"
		var large: Dictionary = marks["large"]
		for name: String in large:
			marks[name] = (marks[name] as Dictionary).merged(large[name], true)
	var mark: Dictionary = marks["title"]
	var box: Array = mark["box"]
	open_book(title, box)
	carry = Carry.new()
	carry.changed.connect(_aloft)
	book.add_child(carry)
	var heading := book.get_node("title") as Label
	if Layout.words_width(heading) > float(box[2]) * Book.PX:
		Book.sized(heading, Book.fitting(heading.text, float(box[2]) * Book.PX, mark["size"], true), true)


## Everything over the left-hand page: called once that is laid.
func open_list() -> void:
	sheet("tabs")
	sheet("list")
	var m: Dictionary = marks["list"]
	var hand := press(Rect2(m["at"][0], m["at"][1], m["wide"], int(m["step"]) * int(m["rows"])), Callable())
	hand.name = "hand"
	hand.gui_input.connect(_on_list)
	sheet("card")
	about = UiStyle.label("", 18, UiStyle.INK)
	about.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	reader = Layout.reader(about, 0)
	reader.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	reader.get_v_scroll_bar().changed.connect(_paged)
	reader.get_v_scroll_bar().value_changed.connect(func(_at: float) -> void: _paged())
	book.add_child(reader)
	sheet("more").add_child(stamp("shared/more", marks["card"]["more"][0], marks["card"]["more"][1]))
	sheet("thread")
	sheet("flying")
	book.add_child(Book.piece("fold"))
	book.move_child(carry, -1)


# ---- laying things ---------------------------------------------------------------------

## A layer of the page, everything of it in the page's own pixels, made the
## first time it is asked for.
func sheet(called: String) -> Control:
	if not _sheets.has(called):
		_sheets[called] = super(called)
	return _sheets[called]


## A drawn layer, or one picture of a strip (its last, unless told), kept
## while the page is open so that a step of the choice never reads a file.
func art(layer: String, frame := -1) -> Texture2D:
	var key := "%s %d" % [layer, frame]
	if not _art_kept.has(key):
		var strip: Array = (paper.get("strips", {}) as Dictionary).get(layer + ".png", [])
		var whole := Book.texture(layer)
		_art_kept[key] = whole if strip.is_empty() else Ink.part(whole, Rect2(int(strip[0]) * posmod(frame, int(strip[2])), 0, strip[0], strip[1]))
	return _art_kept[key]


## `layer` in its one place on the page.
func piece(layer: String, frame := -1) -> TextureRect:
	var place: Array = paper["places"][layer + ".png"]
	return Book.drawn(art(layer, frame), Vector2(place[0], place[1]))


## `layer` stamped on the art pixel `x`, `y` of what it is laid on.
func stamp(layer: String, x: float, y: float, frame := -1) -> TextureRect:
	var stands: Array = paper["stamps"][layer + ".png"]
	return Book.drawn(art(layer, frame), Vector2(roundf(x) - float(stands[0]), roundf(y) - float(stands[1])))


## `layer` stretched between its edges to `room`, in the art's pixels.
func stretched(layer: String, room: Rect2) -> NinePatchRect:
	var cut: Array = paper["slices"][layer + ".png"]
	var out := NinePatchRect.new()
	out.texture = art(layer)
	out.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	out.patch_margin_left = cut[0]
	out.patch_margin_top = cut[1]
	out.patch_margin_right = cut[2]
	out.patch_margin_bottom = cut[3]
	out.position = room.position.round() * Book.PX
	out.size = room.size.round()
	out.scale = Vector2.ONE * Book.PX
	return out


## A thing's icon, 16 by 16 round the art pixel `x`, `y`.
static func icon(picture: Texture2D, x: float, y: float) -> TextureRect:
	if picture == null:
		return Book.drawn(null, Vector2(x, y))
	var size := picture.get_size()
	if size.x > 16 or size.y > 16:
		var node := Book.drawn(picture, Vector2(x - 8, y - 8))
		node.size = Vector2(16, 16) * Book.PX
		node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		return node
	return Book.drawn(picture, Vector2(x, y) - (size / 2.0).round())


## `text` written on `on` as `mark` has it, `by` art pixels further: at the
## first of its sizes that keeps to its box, ending in an ellipsis past the
## last. `span` says where it came to.
func word(on: Control, mark: Dictionary, text: String, color: Color, bold := false, by := Vector2.ZERO) -> Label:
	var room := Book.box(mark["box"])
	var sizes: Array = mark["size"] if mark["size"] is Array else [mark["size"]]
	var most := int(mark.get("lines", 1))
	var px := int(sizes[-1])
	for one: int in sizes:
		if (Book.wide(text, one, bold) <= room.size.x) if most == 1 else (lines_of(text, one, room.size.x, bold) <= most):
			px = one
			break
	var label := Book.ink(text, px, color, bold)
	label.position = room.position + by * Book.PX
	label.horizontal_alignment = {"left": HORIZONTAL_ALIGNMENT_LEFT, "center": HORIZONTAL_ALIGNMENT_CENTER, "right": HORIZONTAL_ALIGNMENT_RIGHT}[mark["align"]]
	var wide := Book.wide(text, px, bold)
	if most > 1:
		Layout.wrapped(label, room.size.x)
		label.add_theme_constant_override("line_spacing", int(mark["pitch"]) - roundi(_height(px, bold)))
		label.max_lines_visible = most
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	elif wide > room.size.x:
		Layout.ellipsis(label)
	label.set_meta("wide", minf(wide, room.size.x))
	on.add_child(label)
	# In the tree first: until then it keeps the width its words asked for.
	label.size = room.size
	return label


## Where `label`'s words begin and end on what it's written on, in the
## art's pixels.
static func span(label: Label) -> Vector2:
	var wide := float(label.get_meta("wide"))
	var from := label.position.x
	match label.horizontal_alignment:
		HORIZONTAL_ALIGNMENT_RIGHT:
			from += label.size.x - wide
		HORIZONTAL_ALIGNMENT_CENTER:
			from += (label.size.x - wide) / 2.0
	return Vector2(from, from + wide) / Book.PX


static func _height(px: int, bold: bool) -> float:
	return (UiStyle.bold_font(px >= 24) if bold else UiStyle.body_font(px >= 24)).get_height(px)


static func lines_of(text: String, px: int, room: float, bold := false) -> int:
	var face := UiStyle.bold_font(px >= 24) if bold else UiStyle.body_font(px >= 24)
	return roundi(face.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, room, px).y / face.get_height(px))


## A paper slip under `text`, as wide as its words, its middle on the art
## pixel `middle`: `mark` says how its words lie and `strip` its height by
## their lines. More lines than it was drawn for make it taller upward.
func slip(on: Control, layer: String, mark: Dictionary, strip: Dictionary, text: String, middle: float, color: Color) -> Label:
	var tall: Array = strip["tall"]
	var room := float(mark["box"][2]) * Book.PX
	var sizes: Array = mark["size"] if mark["size"] is Array else [mark["size"]]
	var px := int(sizes[0])
	for one: int in sizes:
		px = one
		if lines_of(text, one, room) <= tall.size():
			break
	var lines := lines_of(text, px, room)
	var label := Book.ink(text, px, color)
	Layout.wrapped(label, room)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var pitch := int(mark["pitch"])
	label.add_theme_constant_override("line_spacing", pitch - roundi(_height(px, false)))
	# On one line it is as wide as its words; on more, as its box.
	var half := roundf((Book.wide(text, px) if lines == 1 else room) / Book.PX / 2.0) + float(strip["wider"]) / 2.0 - 1.0
	var over := maxi(0, lines - tall.size()) * pitch / float(Book.PX)
	var top := float(strip["top"]) - ceilf(over)
	on.add_child(stretched(layer, Rect2(middle - half, top, half * 2.0 + 2.0, float(tall[mini(lines, tall.size()) - 1]) + ceilf(over))))
	label.position = Vector2(middle * Book.PX - room / 2.0, float(mark["box"][1]) * Book.PX - ceilf(over) * Book.PX)
	on.add_child(label)
	label.size = Vector2(room, 0)
	return label


## A place that takes the mouse or a finger, `room` in the art's pixels.
func press(room: Rect2, does: Callable, tip := "") -> Control:
	var out := Control.new()
	out.position = room.position * Book.PX
	out.size = room.size * Book.PX
	out.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	out.tooltip_text = tip
	# Its tooltip is a window that samples as its owner does: crisp (PIX-384).
	out.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if does.is_valid():
		UiStyle.clicks(out, does)
	book.add_child(out)
	return out


## `picture` across the page from one art pixel to another, over everything.
func fly(picture: Texture2D, from: Vector2, to: Vector2) -> void:
	if GameState.settings.reduce_motion:
		return
	var thing := icon(picture, from.x, from.y)
	sheet("flying").add_child(thing)
	var tween := thing.create_tween()
	tween.tween_property(thing, "position", thing.position + (to - from) * Book.PX, FLY_S).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(thing.queue_free)


# ---- the tabs --------------------------------------------------------------------------

## The tabs along the page's top: each its "word", its "kind" (its colour),
## its "icon" and its "count" (-1: it counts nothing); an empty one is
## pencilled in. A page with more of them than the tab's own width leaves
## room for says how wide each is, after its corner.
func show_tabs(tabs: Array[Dictionary]) -> void:
	var on := sheet("tabs")
	Layout.clear(on)
	var m: Dictionary = marks["tabs"]
	for index in tabs.size():
		var one := tabs[index]
		var count := int(one["count"])
		var chosen := index == tab
		var holder := Control.new()
		holder.position = Vector2(m["at"][index][0], m["at"][index][1]) * Book.PX
		var full := int(m["box"][2])
		var wide := int(m["at"][index][2]) if (m["at"][index] as Array).size() > 2 else full
		holder.size = Vector2(wide, m["box"][3]) * Book.PX
		holder.set_meta("chosen", chosen)  # What play.py's `focus` reads.
		UiStyle.clicks(holder, _switch.bind(index))
		on.add_child(holder)
		var paper_tab := stamp("shared/tab_" + ("on" if chosen else "none" if count == 0 else String(one["kind"])), 0, 0)
		holder.add_child(_narrowed(paper_tab, full - wide) if wide < full else paper_tab)
		var lift := Vector2(0, m["on"]) if chosen else Vector2.ZERO
		var tone := LIT if chosen else UiStyle.FADED if count == 0 else UiStyle.INK
		var digits := 0 if chosen or count <= 0 else mini(2, str(count).length())
		var at: Array = m["icon"][digits]
		var picture: Texture2D = one["icon"]
		var by := Vector2(-floorf((full - wide) / 2.0), 0)
		holder.add_child(icon(SkillsScreen.pencilled(picture, "far") if count == 0 and not chosen else picture, float(at[0]) + by.x, float(at[1]) + lift.y))
		if digits > 0:
			word(holder, m["count"][digits], str(mini(count, 99)), tone, true, by)
		var under: Dictionary = m["word"]
		word(holder, under.merged({"box": [0, under["box"][1], wide, under["box"][3]]}, true), String(one["word"]), tone, chosen and Book.wide(String(one["word"]), int(under["size"]), true) <= (wide - 3) * Book.PX, lift)


## `tab` with `less` of its middle left out, its two ends side by side.
func _narrowed(whole: TextureRect, less: int) -> Control:
	var out := Control.new()
	out.position = whole.position
	var size := whole.texture.get_size()
	var left := floorf((size.x - less) / 2.0)
	out.add_child(Book.drawn(Ink.part(whole.texture, Rect2(0, 0, left, size.y)), Vector2.ZERO))
	out.add_child(Book.drawn(Ink.part(whole.texture, Rect2(left + less, 0, size.x - less - left, size.y)), Vector2(left, 0)))
	whole.free()
	return out


# ---- the ribbons -----------------------------------------------------------------------

## Ribbons along the top of the right-hand page instead of its tabs, up to
## its edge and the open one's red: `m` says how they lie, `names` what they
## say, `pick` takes the one pressed. `signs` has a stamp to go after the
## word of some of them, by their place. As large as leaves them all on the
## page.
func show_ribbons(m: Dictionary, names: Array, pick: Callable, signs := {}, lit_at := tab) -> void:
	var on := sheet("tabs")
	Layout.clear(on)
	var px := int(m["size"]) + 1
	var pad := float(m["pad"])
	var after: Array[float] = []
	var wide: Array[float] = []
	var x := 0.0
	while x < FOLD and px > 16:
		px -= 1
		x = float(m["right"])
		after.clear()
		wide.clear()
		for at in names.size():
			after.append(art(signs[at]).get_width() + float(m["gap"]) if signs.has(at) else 0.0)
			wide.append(roundf(Book.wide(Text.t(names[at]), px, true) / Book.PX) + after[at] + 2.0 * pad)
			x -= wide[at] + float(m["gap"])
	for at in names.size():
		var open := at == lit_at
		var middle := float(m["middle_open" if open else "middle"])
		var chip := Control.new()
		chip.position = Vector2(x, 0) * Book.PX
		chip.size = Vector2(wide[at], float(m["touch"])) * Book.PX
		chip.set_meta("chosen", open)  # What play.py's `focus` reads (PlayBridge.chosen).
		UiStyle.clicks(chip, pick.bind(at))
		on.add_child(chip)
		var ribbon := "shared/ribbon_tab_open" if open else "shared/ribbon_tab"
		chip.add_child(stretched(ribbon, Rect2(-1, float(m["top"]) - 1.0, wide[at] + 4.0, art(ribbon).get_size().y)))
		chip.add_child(Book.line(Text.t(names[at]), Vector2((wide[at] - after[at]) / 2.0, middle), px, LIT if open else UiStyle.INK, open, "center"))
		if signs.has(at):
			var stamped := art(signs[at])
			chip.add_child(Book.drawn(stamped, Vector2(wide[at] - pad - stamped.get_width(), roundf(middle - stamped.get_height() / 2.0))))
		x += wide[at] + float(m["gap"])


# ---- the list --------------------------------------------------------------------------

## The rows of `things` the page has room for, from `first`, which follows
## the chosen one (`on_row`, -1 for none).
func show_rows(things: Array[Dictionary], on_row: int) -> void:
	listed = things
	lit = on_row
	var on := sheet("list")
	Layout.clear(on)
	_loop = null
	var m: Dictionary = marks["list"]
	var most := int(m["rows"])
	if lit >= 0:
		first = clampi(first, lit - most + 1, lit)
	first = clampi(first, 0, maxi(0, listed.size() - most))
	var last := mini(first + most, listed.size())
	var tall := String(m.get("tall", _large))
	for index in range(first, last):
		var row := Control.new()
		row.position = Vector2(m["at"][0], int(m["at"][1]) + (index - first) * int(m["step"])) * Book.PX
		row.size = Vector2(m["wide"], m["step"]) * Book.PX
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var chosen := index == lit
		row.set_meta("chosen", chosen)  # What play.py's `focus` reads.
		row.set_meta("row", index)
		on.add_child(row)
		if chosen:
			row.add_child(stamp("shared/row_light" + tall, 0, 0))
		_fill_row(row, listed[index], chosen)
		if not carry.aloft.is_empty() and carry.holds(_lifts(index).get("id", "-")):
			row.modulate.a = Carry.PALE
		if chosen:
			loop(row, "shared/row_loop" + tall, 0, 0)
		elif index + 1 < last and index + 1 != lit:
			row.add_child(stamp("shared/row_line", m["rule"][0], m["rule"][1]))
	if listed.size() > most:
		on.add_child(piece("shared/scroll"))
		var s: Dictionary = marks["scroll"]
		on.add_child(stamp("shared/scroll_thumb", s["from"][0], lerpf(s["from"][1], s["to"][1], float(first) / (listed.size() - most))))
		if last < listed.size() and m.has("more"):
			on.add_child(stamp("shared/more", m["more"][0], m["more"][1]))


## A row's own words and marks on `row`, counted from its corner.
func _fill_row(_row: Control, _one: Dictionary, _chosen: bool) -> void:
	pass


## The pen's loop, whole, stamped on what is chosen.
func loop(on: Control, layer: String, x: float, y: float) -> void:
	_loop_layer = layer
	_loop = stamp(layer, x, y)
	on.add_child(_loop)


## A pen's line round `room`, in the art's pixels: what is chosen and is no
## row.
static func ring(room: Rect2, color := UiStyle.LAMP) -> Panel:
	var out := Panel.new()
	var line := StyleBoxFlat.new()
	line.draw_center = false
	line.border_color = color
	line.set_border_width_all(Book.PX)
	line.anti_aliasing = false
	out.add_theme_stylebox_override("panel", line)
	out.position = room.position * Book.PX
	out.size = room.size * Book.PX
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return out


## Nothing to show: an empty drawer, its moth and `says`.
func show_nothing(says: String) -> void:
	listed = []
	lit = -1
	var on := sheet("list")
	Layout.clear(on)
	on.add_child(piece("shared/nothing"))
	var moth := piece("shared/moth", 2)
	on.add_child(moth)
	flutter(moth, "shared/moth", MOTH_S)
	var words := word(on, marks["nothing"], says, UiStyle.FADED)
	words.name = "nothing"


## `node` through the pictures of its strip, over and over; still with
## Reduce motion.
func flutter(node: TextureRect, layer: String, seconds: float) -> void:
	if GameState.settings.reduce_motion:
		return
	var tween := node.create_tween().set_loops()
	for frame in int(paper["strips"][layer + ".png"][2]):
		tween.tween_callback(func() -> void: node.texture = art(layer, frame))
		tween.tween_interval(seconds)


## With something in the hand the keys wait, but Esc puts it back.
func _unhandled_input(event: InputEvent) -> void:
	if not carry.going() or not on_top():
		super(event)
		return
	get_viewport().set_input_as_handled()
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
		carry.put_back()


## What of row `index` can be carried off the list (Carry), {} for nothing.
func _lifts(_index: int) -> Dictionary:
	return {}


## Something was lifted, or is back on the page: the page's own to show.
func _aloft() -> void:
	pass


## What lies on the list at `at`, to be carried off it.
func _row_at(at: Vector2) -> Dictionary:
	var index := first + floori((at.y - float(marks["list"]["at"][1])) / float(marks["list"]["step"]))
	var thing := _lifts(index) if index >= 0 and index < listed.size() else {}
	return thing if thing.is_empty() else thing.merged({"at": row_icon(index)})


## The middle of a row's picture, on the page.
func row_icon(index: int) -> Vector2:
	var m: Dictionary = marks["list"]
	return Vector2(m["at"][0] + m["icon"][0], m["at"][1] + (index - first) * m["step"] + m["icon"][1])


## The list under the mouse or a finger: a tap chooses, another does what E
## does; a drag and the wheel run it, the choice kept in sight.
func _on_list(event: InputEvent) -> void:
	var step := float(marks["list"]["step"]) * Book.PX
	var click := event as InputEventMouseButton
	if (click != null or not _rolled) and carry.took(event, (book.get_node("hand") as Control).position, _row_at):
		return
	if click != null:
		if click.button_index == MOUSE_BUTTON_LEFT and click.pressed:
			_held_at = click.position.y
			_rolled = false
		elif click.button_index == MOUSE_BUTTON_LEFT and not _rolled:
			var index := first + floori(click.position.y / step)
			if index >= 0 and index < listed.size():
				_touched(index)
		elif click.pressed and click.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			_roll(-1 if click.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
	var drag := event as InputEventMouseMotion
	if drag != null and drag.button_mask & MOUSE_BUTTON_MASK_LEFT and absf(_held_at - drag.position.y) >= step:
		_rolled = true
		_roll(1 if _held_at > drag.position.y else -1)
		_held_at = drag.position.y


func _touched(index: int) -> void:
	if clicked_again(_thing(index)) and index == selected:
		_primary()
	else:
		_select(index)


## What stands at `index`, so a click tells it from what takes its place.
func _thing(index: int) -> Variant:
	return index


func _roll(by: int) -> void:
	var most := int(marks["list"]["rows"])
	var to := clampi(first + by, 0, maxi(0, listed.size() - most))
	if to == first:
		return
	first = to
	if lit < 0:
		show_rows(listed, lit)
	else:
		_select(clampi(selected, first, first + most - 1))


## Another tab, another row, and what E does: the page's own.
func _switch(_index: int) -> void:
	pass


func _select(_index: int) -> void:
	pass


func _primary() -> void:
	pass


# ---- the card --------------------------------------------------------------------------

## The chosen one's card: its "icon", "kind" and "rarity" (or a "picture", a
## stamp of its own), its "name", the
## "line" under it, its "words", its "numbers" ({"label", "now"}, with "then"
## and "better" where wearing it would change one), what E does to it
## ("verb", FADED unless "enabled"), its "worth", and "worn". Numbers there
## is no room for beside the button go before the words, which page. With
## "spare" they have a line of the foot, which holds its button alone. With
## its "words" alone, a card before anything is chosen.
func show_card(says: Dictionary) -> void:
	var on := sheet("card")
	Layout.clear(on)
	reader.visible = not says.is_empty()
	if says.is_empty():
		_paged()
		return
	var m: Dictionary = marks["card"]
	on.add_child(piece("shared/card"))
	about.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if says.has("name") else HORIZONTAL_ALIGNMENT_CENTER
	if not says.has("name"):
		_read(String(says["words"]), int(m["words"]["lines"]))
		reader.position.x = CARD_MIDDLE * Book.PX - reader.size.x / 2.0
		return
	var rarity := String(says.get("rarity", "common"))
	var spare: bool = says.get("spare", false) and _large == ""
	if _large == "":
		if not spare:
			on.add_child(piece("shared/card_line"))
		if says.get("picture") != null:
			var drawn: Texture2D = says["picture"]
			on.add_child(Book.drawn(drawn, Vector2(m["stamp"][0], m["stamp"][1]) - drawn.get_size() * 2.0 / Book.PX, 4))
		else:
			on.add_child(stamp("shared/stamp_" + (rarity if rarity in ["fine", "epic", "unique"] else "common"), m["stamp"][0], m["stamp"][1]))
			if says.get("face") != null:
				# Somebody's portrait on it (CouncilScreen), at two for one.
				var face: Texture2D = says["face"]
				on.add_child(Book.drawn(face, Vector2(m["stamp"][0], m["stamp"][1]) - face.get_size() / Book.PX, 2))
			else:
				on.add_child(stamp("shared/picture_" + String(says["kind"]), m["stamp"][0], m["stamp"][1]))
				if says.get("icon") != null:
					var picture: Texture2D = says["icon"]
					on.add_child(Book.drawn(picture, Vector2(m["icon"][0], m["icon"][1]) - (picture.get_size() / 2.0).round()))
		if String(says.get("worth", "")) != "":
			var worth := word(on, m["worth"], String(says["worth"]), LIT, true, Vector2(2.5, 0))
			on.add_child(stamp("shared/coin_small", span(worth).x + float(m["coin"][0]), m["coin"][1]))
		if says.get("worn", false):
			var great := stamp("shared/postmark_great", m["postmark"][0], m["postmark"][1])
			great.name = "postmark"
			on.add_child(great)
	var name := String(says["name"])
	var smallest: int = m["name"]["size"][-1]
	var two := Book.wide(name, smallest, true) > float(m["name"]["box"][2]) * Book.PX
	word(on, m["name_long" if two else "name"], name, tone(rarity), true)
	var down := Vector2(0, m["long"] if two else 0)
	# With nothing to say there the words take the line's place, as they do
	# under a name on two lines over a stack's foot, which takes a line more.
	var line := String(says.get("line", ""))
	var lines := int(says.get("lines", int(m["words"]["lines"]) - (1 if two else 0)))
	# That line of the foot's: the words a pixel up, the button one down.
	var foot := Vector2.ZERO
	if spare:
		lines += 1
		foot.y = 1.0
	if line == "" or (two and says.has("lines")):
		down.y += float(m["line"]["box"][1]) - float(m["words"]["box"][1])
		lines += 1 if line == "" else 0
	else:
		word(on, m["line"], line, UiStyle.FADED, false, down)
	var verb := String(says.get("verb", ""))
	var ends := float(m["button"]["box"][0]) + float(m["button"]["box"][2])
	if verb != "":
		var button := word(on, m["button"], verb, UiStyle.LAMP if says.get("enabled", true) else UiStyle.FADED, true, foot)
		button.name = "verb"
		ends = span(button).x + float(m["key"][0])
		on.add_child(_cap("{key:interact}", Vector2(ends, float(m["key"][1])) + foot))
		ends -= 2.0
	var left := _numbers(on, says.get("numbers", []), ends)
	var words := String(says.get("words", ""))
	if not left.is_empty():
		words = ("%s. %s" % [", ".join(left), words]).strip_edges()
	_read(words, lines, down - foot)


## A key's cap with its corner on the art pixel `at`.
func _cap(key: String, at: Vector2) -> Control:
	var cap := UiStyle.keys(key)
	cap.position = at * Book.PX
	return cap


## The ink a piece's name is written in, by its rank (InventoryState.rank).
static func tone(rank: String, plain := UiStyle.INK) -> Color:
	return {"fine": UiStyle.FINE, "epic": UiStyle.EPIC, "unique": UiStyle.UNIQUE}.get(rank, plain)


## The numbers along the card's foot, as many as end before `ends`; the
## others as words.
func _numbers(on: Control, numbers: Array, ends: float) -> PackedStringArray:
	var m: Dictionary = marks["card"]
	var out: PackedStringArray = []
	var from := float(m["label"]["box"][0])
	var x := from
	for one: Dictionary in numbers:
		var now := String(one["now"])
		var then := String(one.get("then", ""))
		var px: int = m["number"]["size"]
		var room := x + Book.wide(now, px, true) / Book.PX
		if then != "":
			room += float(m["then"]) + Book.wide(then, px, true) / Book.PX
		room = maxf(room, x + Book.wide(String(one["label"]), int(m["label"]["size"])) / Book.PX)
		if room > ends:
			out.append("%s %s" % [one["label"], now if then == "" else now + " \u203a " + then])
			continue
		word(on, m["label"], String(one["label"]), UiStyle.FADED, false, Vector2(x - from, 0))
		var far := span(word(on, m["number"], now, UiStyle.INK, true, Vector2(x - from, 0))).y
		if then != "":
			var better: bool = one["better"]
			on.add_child(stamp("shared/to_better" if better else "shared/to_worse", far + float(m["to"][0]), m["to"][1]))
			word(on, m["number"], then, UiStyle.GAIN if better else UiStyle.LAMP, true, Vector2(far + float(m["then"]) - from, 0))
		x = room + float(m["gap"])
	return out


## What wearing `piece` instead of `worn` would change, for the card's
## numbers: each before, after and whether it's for the better; those that
## stay the same after them, or left out. A weapon's is the hero's Attack.
static func changes(piece: Dictionary, worn: Dictionary, same_too := false) -> Array[Dictionary]:
	var mine := Trade.numbers(piece)
	var steps := GameState.trade.gains(piece, worn)
	var out: Array[Dictionary] = []
	var same: Array[Dictionary] = []
	for key: String in steps:
		var step := int(steps[key])
		var has := int(mine.get(key, 0))
		var label := number_name(key)
		if key == "damage":
			has = HeroRules.attack(GameState.hero, GameState.pack) + step
			label = Text.t("attack").capitalize()
		var plus := "" if key in ["damage", "armor"] else "+"
		if step != 0:
			out.append({"label": label, "now": plus + str(has - step), "then": plus + str(has), "better": step > 0})
		elif same_too:
			same.append({"label": label, "now": plus + str(has)})
	return out + same


static func number_name(key: String) -> String:
	match key:
		"damage":
			return Text.t("Damage")
		"armor":
			return Text.t("Armour")
	return Text.t(Skills.ABBR.get(key, key))


## `words` in the card's window, `lines` of them at once.
func _read(words: String, lines: int, down := Vector2.ZERO) -> void:
	var mark: Dictionary = marks["card"]["words"]
	var room := Book.box(mark["box"])
	var px := int(mark["size"])
	Book.sized(about, px)
	about.add_theme_constant_override("line_spacing", int(mark["pitch"]) - roundi(_height(px, false)))
	reader.position = room.position + down * Book.PX
	reader.custom_minimum_size.x = room.size.x
	reader.size.x = room.size.x
	Layout.read(reader, words, lines, lines)
	# Lines set closer than the type asks: the last one's tails hang lower.
	reader.custom_minimum_size.y += maxi(0, roundi(_height(px, false)) - int(mark["pitch"]))
	reader.size.y = reader.custom_minimum_size.y
	_paged()


## The arrow at the words' foot, there while more of them are to come.
func _paged() -> void:
	sheet("more").visible = goes_on(reader)
	_set_footer()


static func goes_on(words: ScrollContainer) -> bool:
	var bar := words.get_v_scroll_bar()
	return Layout.runs_long(words) and bar.value + bar.page < bar.max_value - 2.0


func _set_footer() -> void:
	pass


# ---- the choice ------------------------------------------------------------------------

## The thread from the chosen row's middle down to the card's pin, `out` of
## it drawn.
func pull(out := 1.0) -> void:
	var on := sheet("thread")
	Layout.clear(on)
	if lit < 0:
		return
	var m: Dictionary = marks["list"]
	var place: Array = paper["places"]["shared/thread.png"]
	var from := int(m["at"][1]) + (lit - first) * int(m["step"]) + int(m["step"]) / 2
	_thread(on, "shared/thread", Vector2(0, from - int(place[1])), out, Vector2.DOWN)


## What is left of the thread `layer` past `cut`, `out` of it, growing `way`;
## its pin on the card.
func _thread(on: Control, layer: String, cut: Vector2, out: float, way: Vector2) -> void:
	var line := piece(layer)
	var rest := art(layer).get_size() - cut
	var shown := Ink.part(art(layer), Rect2(cut, Vector2(rest.x if way.x == 0.0 else roundf(rest.x * out), rest.y if way.y == 0.0 else roundf(rest.y * out))))
	line.position += cut * Book.PX
	line.texture = shown
	line.size = shown.region.size * Book.PX
	on.add_child(line)
	on.add_child(stamp("shared/pin", marks["pin"][0], marks["pin"][1]))


## The choice moved: the pen loops the row, then the thread runs to the card.
func draw_choice() -> void:
	if _moving != null:
		_moving.kill()
	if GameState.settings.reduce_motion or _loop == null:
		pull()
		return
	pull(0.0)
	var pen := _loop
	var layer := _loop_layer
	pen.texture = art(layer, 0)
	_moving = pen.create_tween()
	_moving.tween_method(func(frame: int) -> void: pen.texture = art(layer, frame), 0, 3, STROKE_S)
	_moving.tween_method(pull, 0.0, 1.0, STROKE_S)
