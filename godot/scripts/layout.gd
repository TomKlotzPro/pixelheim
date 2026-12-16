class_name Layout
## areas: screen lang
## Where a screen's pieces may go (Solid Ground, PIX-229/230): inside the
## canvas the player sees. Text grows (French runs a third longer than
## English), and a label that won't wrap widens its panel until the panel
## leaves the screen. Pure helpers: what runs past the view, for the harness
## and the tests.

## How far past the view's edge still counts as inside (a border's shadow).
const SLACK := 2.0
## Meta on a piece that moves past the edge on purpose (a shine sweeping in).
const DECOR := &"layout_decor"
## Meta on a screen's piece no other piece of it may stand on (PIX-373: the
## ledger's info card grew under its status line and keys, still on the
## canvas in English). Opt-in, so no screen fails on a rule it never had.
const CLEAR := &"layout_clear"
## The keys `paging` takes, as a footer names them (the pad's while a pad
## plays: Controls, PIX-487), and the line a page turned keeps in sight
## where what scrolls has no words to measure.
const PAGE_KEYS := "{key:page_up}/{key:page_down}"
const PAGE_LINE := 32
## Between a paged card's words and its scrollbar.
const BAR_GAP := 8
## What must never start a wrapped line, when a space stands before it.
const MARKS := "?!:;»-"
## A plain, a no-break and a narrow no-break space.
const SPACES := " \u00a0\u202f"


## Every visible Control under the open screens of `root` whose rect runs
## past a `view`-sized canvas, or a list wider than it was laid out
## (`spills`): "screen path rect" lines, the outermost culprit of each branch
## only; a line cut short with no ellipsis (`cut`); a wrapped line that
## starts with a mark (`stranded`, said as "^ ?!:;-"); and every piece standing on one
## its screen keeps clear (`crowded`).
static func overflows(root: Node, view: Vector2) -> Array[String]:
	var out: Array[String] = []
	var bounds := Rect2(Vector2.ZERO, view).grow(SLACK)
	for layer in root.find_children("*", "", true, false):
		if layer is Screen and (layer as Screen).visible:
			_scan(layer, layer as CanvasLayer, bounds, out)
			out.append_array(crowded(layer as Screen))
	return out


## The screen's own pieces (its children) that stand on one it keeps clear
## (`CLEAR`), or two such on each other: "screen path ^ path" lines. What
## stands all round a kept piece (the dim, a page) is its ground, not on it.
static func crowded(screen: Screen) -> Array[String]:
	var out: Array[String] = []
	var pieces: Array[Control] = []
	for child in screen.get_children():
		if child is Control and (child as Control).is_visible_in_tree():
			pieces.append(child)
	for i in pieces.size():
		for j in range(i + 1, pieces.size()):
			var a := pieces[i]
			var b := pieces[j]
			var at := a.get_global_rect()
			var bt := b.get_global_rect()
			if at.intersects(bt) and (a.has_meta(CLEAR) and not bt.encloses(at) or b.has_meta(CLEAR) and not at.encloses(bt)):
				out.append("%s %s ^ %s" % [screen.get_script().resource_path.get_file(), screen.get_path_to(a), screen.get_path_to(b)])
	return out


static func _scan(node: Node, layer: CanvasLayer, bounds: Rect2, out: Array[String]) -> void:
	for child in node.get_children():
		if child is Control:
			var control := child as Control
			if not control.is_visible_in_tree() or control.has_meta(DECOR):
				continue
			var rect := Rect2(control.get_global_rect().position + layer.offset, control.get_global_rect().size)
			if rect.size.x > 0.0 and rect.size.y > 0.0 and not bounds.encloses(rect):
				out.append("%s %s %s" % [layer.get_script().resource_path.get_file(), layer.get_path_to(control), rect])
				continue
			if control is Label and cut(control as Label):
				out.append("%s %s %d < %d" % [layer.get_script().resource_path.get_file(), layer.get_path_to(control), control.size.x, words_width(control as Label)])
				continue
			if control is Label and stranded(control as Label):
				out.append("%s %s ^ ?!:;-" % [layer.get_script().resource_path.get_file(), layer.get_path_to(control)])
				continue
			var spill := spills(control)
			if spill != "":
				out.append("%s %s %s" % [layer.get_script().resource_path.get_file(), layer.get_path_to(control), spill])
				continue
			# What scrolls may run long: its window is what must fit.
			if control is ScrollContainer:
				continue
		_scan(child, layer, bounds, out)


## Every visible label under the open screens of `root` standing on one of
## `rects` on the dark (PIX-346: the HUD's dock, clock and quill, when a
## screen leaves them showing, read through round the words): "screen path
## rect ^ rect" lines. Words on a panel of their own screen that covers the
## spot (a conversation's window over the dock) stand on the panel.
static func over(root: Node, rects: Array[Rect2]) -> Array[String]:
	var out: Array[String] = []
	for layer in root.find_children("*", "", true, false):
		if not (layer is Screen and (layer as Screen).visible):
			continue
		var screen := layer as Screen
		for node in screen.find_children("*", "", true, false):
			var label := node as Label
			if label == null or not label.is_visible_in_tree() or label.text.strip_edges() == "":
				continue
			var rect := Rect2(label.get_global_rect().position + screen.offset, label.get_global_rect().size)
			for hud in rects:
				if rect.intersects(hud) and not _on_a_panel(label, screen, rect.intersection(hud)):
					out.append("%s %s %s ^ %s" % [screen.get_script().resource_path.get_file(), screen.get_path_to(label), rect, hud])
	return out


static func _on_a_panel(label: Label, screen: Screen, spot: Rect2) -> bool:
	var node := label.get_parent()
	while node is Control:
		if node is PanelContainer or node is Panel:
			var panel := (node as Control).get_global_rect()
			if Rect2(panel.position + screen.offset, panel.size).encloses(spot):
				return true
		node = node.get_parent()
	return false


## Whether a wrapped `label` starts a line with a mark that belongs to the
## word before it (PIX-478: « Qui êtes-vous » and, alone on the next line,
## « ? »): a mark after a space, the hyphen only as a dash (a space after it
## too, so "-5" may start a line). The catalogues hold the dash and French's
## marks to their word (`tools/i18n.py`'s `set_line`, release.py's spaces);
## this finds a line typed or built without them.
static func stranded(label: Label) -> bool:
	if label.autowrap_mode == TextServer.AUTOWRAP_OFF:
		return false
	var said := label.atr(label.text) if label.can_auto_translate() else label.text
	for at in range(2, said.length()):
		if not (said[at] in MARKS and said[at - 1] in SPACES and said[at - 2] not in SPACES + "\n"):
			continue
		if said[at] == "-" and (at + 1 >= said.length() or said[at + 1] != " "):
			continue
		if label.get_character_bounds(at).position.y > label.get_character_bounds(at - 2).position.y + 1.0:
			return true
	return false


## Whether `label`'s one line is cut where its room ends with nothing to
## say so (PIX-482: the Skills page's line stopped mid-sentence at the
## page's edge). One that gives way (`ellipsis`) says so.
static func cut(label: Label) -> bool:
	return label.clip_text and label.autowrap_mode == TextServer.AUTOWRAP_OFF \
		and label.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING and words_width(label) > label.size.x + SLACK


## Why `control` runs wider than its page, or "" (PIX-298): a scrolling
## window, or a list standing free on the screen, laid out at a width (its
## minimum's) that its rows pushed wider, or a scrolling window whose rows
## run under its scrollbar. The pack's rows, a long French name each, stood
## 75 px past its page, still well inside the canvas. A box inside another
## container is that container's to fit. Said as "<width> > <laid out>", or
## "<rows> > <room> |" beside a scrollbar: numbers only, no words for the
## catalogue to take for the player's.
static func spills(control: Control) -> String:
	var laid := control.custom_minimum_size.x
	var free := control is BoxContainer and not control.get_parent() is Container
	if (control is ScrollContainer or free) and laid > 0.0 and control.size.x > laid + SLACK:
		return "%d > %d" % [control.size.x, laid]
	if control is ScrollContainer:
		var scroll := control as ScrollContainer
		var bar := scroll.get_v_scroll_bar()
		var room := scroll.size.x - (bar.size.x if bar.visible else 0.0)
		for content in scroll.get_children():
			if content is Control and (content as Control).visible and (content as Control).size.x > room + SLACK:
				return "%d > %d |" % [(content as Control).size.x, room]
	return ""


## Whether what `scroll` holds runs past its window: there is more to read
## than shows (PIX-477, PIX-483: large reading text on a card that keeps
## its size).
static func runs_long(scroll: ScrollContainer) -> bool:
	# A window not shown has nothing to read (PIX-614: Furnish's hidden card
	# offered "PgUp PgDn read").
	var bar := scroll.get_v_scroll_bar()
	return scroll.is_visible_in_tree() and bar.max_value - bar.page > SLACK


## What Page Up or Page Down, or a pad's right stick pushed up or down
## (PIX-487), does to `scroll` when it runs long (PIX-483: the counter's
## card drew a scrollbar no key moved), else nothing: the one way a screen
## pages (What's new too). `Controls.paged` reads them: the keys by their
## codes, as hero creation takes them, not Godot's ui_page actions, which
## are one device's and so miss the harness's keys. They are named outright
## in the footer (`PAGE_KEYS`), W/S and A/D being the rows' and the tabs'.
static func paging(scroll: ScrollContainer, event: InputEvent) -> Callable:
	return turned(scroll, Controls.paged(event))


## `scroll` turned `pages` on (back, below zero) when it runs long, else
## nothing: the whole lines its window holds, less one, so the last line
## read stays in sight and a page starts on a line, not through one.
static func turned(scroll: ScrollContainer, pages: int) -> Callable:
	if pages == 0 or not runs_long(scroll):
		return Callable()
	var line := line_of(scroll)
	var by := maxi(1, int(scroll.size.y) / line - 1) * line * pages
	return func() -> void: scroll.scroll_vertical += by


## The height of a line of what `scroll` holds, its tallest type's with the
## space under it (a line of Large reading text is 36 px: a fixed 32 left
## the line just read sliced through its letters at the card's top), or
## PAGE_LINE where it holds no words.
static func line_of(scroll: ScrollContainer) -> int:
	var line := 0
	for node in scroll.find_children("*", "", true, false):
		var label := node as Label
		if label != null:
			line = maxi(line, label.get_line_height() + label.get_theme_constant("line_spacing"))
	return line if line > 0 else PAGE_LINE


## `scroll` in a holder that takes its place on the card, its window ending
## on a whole line (PIX-543: a paged card's last line was cut through its
## letters wherever the card's foot fell): the window is drawn back to the
## top of the line its foot would cut. Looked at every frame it is on the
## tree, not as the scrollbar says its words changed: a label still settles
## a frame after that (it stood 18 px down as it rewrapped, in the web
## build, and the window stopped mid-line). A list of rows (a VBoxContainer)
## ends on its last whole row instead (`whole_rows`). Add what it returns
## where the scroll would go.
static func lined(scroll: ScrollContainer) -> Control:
	var holder := Control.new()
	holder.size_flags_horizontal = scroll.size_flags_horizontal
	holder.size_flags_vertical = scroll.size_flags_vertical
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(scroll)
	# By id (PIX-503's rule): the frame's signal outlives a card freed at once.
	# A lambda, one each: Godot holds two binds of one method equal whatever
	# they bind, so a second window on a screen (the ledger's list beside its
	# card, PIX-657) was never watched.
	var id := holder.get_instance_id()
	var fit := func() -> void: Layout._fit_lines(id)
	holder.resized.connect(fit)
	holder.tree_entered.connect(Layout._watch_lines.bind(id, fit, true))
	holder.tree_exiting.connect(Layout._watch_lines.bind(id, fit, false))
	return holder


static func _fit_lines(id: int) -> void:
	var holder := instance_from_id(id) as Control
	if holder != null and holder.is_visible_in_tree():
		var scroll := holder.get_child(0) as ScrollContainer
		if scroll.get_child_count() > 0 and scroll.get_child(0) is VBoxContainer:
			scroll.size = Vector2(holder.size.x, whole_rows(scroll, holder.size.y))
			return
		scroll.size = Vector2(holder.size.x, whole_lines(scroll, holder.size.y))
		# The words run on to a whole page (PIX-543: the last page, the
		# scroll held at its end, began through a line's letters): their
		# reach past the window a whole number of lines, as a page turns,
		# by room under them in their `beside_bar` margin.
		var words := scroll.get_child(0) as MarginContainer
		if words == null:
			return
		var below := words.get_theme_constant("margin_bottom")
		var over := words.get_minimum_size().y - below - scroll.size.y
		var pad := roundi(fposmod(-over, line_of(scroll))) if over > SLACK else 0
		if pad != below:
			words.add_theme_constant_override("margin_bottom", pad)


static func _watch_lines(id: int, fit: Callable, on: bool) -> void:
	var frame := (instance_from_id(id) as Control).get_tree().process_frame
	if on and not frame.is_connected(fit):
		frame.connect(fit)
	elif not on and frame.is_connected(fit):
		frame.disconnect(fit)


## `words` in a paged card's window, a gap clear of its scrollbar (PIX-543:
## a full line's last letters met it). The lists keep the slim bar's room.
static func beside_bar(words: Control) -> MarginContainer:
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_right", BAR_GAP)
	margin.add_child(words)
	return margin


## How much of `room` under `scroll`'s top shows whole lines only, where it
## stands in its words: `room` less the part of a line its foot would cut.
static func whole_lines(scroll: ScrollContainer, room: float) -> float:
	var tall := room
	for node in scroll.find_children("*", "", true, false):
		var label := node as Label
		if label == null or not label.is_visible_in_tree():
			continue
		var line := label.get_line_height() + label.get_theme_constant("line_spacing")
		# From where the words lie in what scrolls: at a page turned the
		# window hasn't moved them yet.
		var top := label.global_position.y - (scroll.get_child(0) as Control).global_position.y - scroll.scroll_vertical
		var cut := floori((room - top) / line)
		var shown := room - top - cut * line
		if cut >= 0 and cut < label.get_line_count() and shown > 0.5 and shown < label.get_line_height() - SLACK:
			tall = minf(tall, top + cut * line)
	return tall if tall > 0.0 else room


## How much of `room` under `scroll`'s top shows whole rows of its list only
## (PIX-657): to the foot of the last row, or note, wholly in it. A label's
## line was not enough: a row's frame and a wrapped row (the French board's
## « Parterres de fleurs ») fell across the foot. As it stood while new
## rows wait to be laid out; the room where no row fits whole.
static func whole_rows(scroll: ScrollContainer, room: float) -> float:
	var from := float(scroll.scroll_vertical)
	var tall := 0.0
	var above := 0.0
	for row: Control in scroll.get_child(0).get_children():
		if not row.visible:
			continue
		# New rows stand on one another at the top until the list sorts.
		if row.position.y < above - 0.5:
			return scroll.size.y
		above = row.get_rect().end.y
		if row.get_rect().end.y - from <= room + 0.5:
			tall = maxf(tall, row.get_rect().end.y - from)
	return tall if tall > 0.0 else room


## A footer's `line` with the page keys named before its own, for a screen
## whose card runs long.
static func paged_footer(line: String) -> String:
	return "%s  %s      %s" % [PAGE_KEYS, Text.t("read"), line]


## A screen's footer `line`, the page keys before it while `scroll` runs
## long: before `paging_line` then, when the screen has one, its line with
## a key or two left out for the two the page keys take (the pack's eight
## keys and the page's ran past the canvas in French, the big type).
static func footer_for(scroll: ScrollContainer, line: String, paging_line := "") -> String:
	if not runs_long(scroll):
		return line
	return paged_footer(paging_line if paging_line != "" else line)


## A window on `label`'s words, `width` wide, for a description that keeps
## its place on a page (PIX-484: the pack's, the journal's, the Skills
## page's): the words wrap in it, beside its scrollbar when they run past
## it, and it pages as a card does (`paging`). `read` gives it its words.
static func reader(label: Label, width: float) -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size.x = width
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = 0
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(label)
	return scroll


## `text` in a `reader`, from its top, the window as tall as its lines:
## `least` at least (a place that mustn't move as the words change), `most`
## at most, past which it pages. Measured in the label's own type, so Large
## reading text has its taller lines.
static func read(scroll: ScrollContainer, text: String, most: int, least := 0) -> void:
	var label := scroll.get_child(0) as Label
	if label.text != text:
		scroll.scroll_vertical = 0
	label.text = text
	var font := label.get_theme_font("font")
	var size := label.get_theme_font_size("font_size")
	var tall := font.get_multiline_string_size(label.tr(text), HORIZONTAL_ALIGNMENT_LEFT, scroll.custom_minimum_size.x, size).y if text != "" else 0.0
	var lines := clampi(ceili(tall / font.get_height(size) - 0.01), least, most)
	scroll.custom_minimum_size.y = lines * (label.get_line_height() + label.get_theme_constant("line_spacing"))
	scroll.size.y = scroll.custom_minimum_size.y


## Empties `container` for a redraw: the old pieces leave at once, not at the
## frame's end, so for one frame the old and the new don't stand together
## (a menu twice its height for a blink).
static func clear(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()


## `label` wrapping at `width`: a line too long for its panel breaks instead
## of widening the panel off the screen.
static func wrapped(label: Label, width: float) -> Label:
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = width
	return label


## `text` for `label`, each line that starts with spaces wrapped here to the
## label's width with those spaces before every line it runs to (PIX-571: a
## recipe's "picked from..." hint, indented under its making, came back to
## the card's edge where the label wrapped it, and read as a line of its
## own). A label has no hanging indent, so the breaks are put in by hand.
static func hanging(label: Label, text: String) -> String:
	var font := label.get_theme_font("font")
	var px := label.get_theme_font_size("font_size")
	var room := label.custom_minimum_size.x - SLACK
	var out: PackedStringArray = []
	for line in text.split("\n"):
		var words := line.lstrip(" ")
		var indent := line.substr(0, line.length() - words.length())
		if indent == "" or room <= 0.0:
			out.append(line)
			continue
		var run := ""
		for word in words.split(" "):
			var longer := word if run == "" else run + " " + word
			if run != "" and font.get_string_size(indent + longer, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > room:
				out.append(indent + run)
				run = word
			else:
				run = longer
		out.append(indent + run)
	return "\n".join(out)


## `label` on one line that gives way (PIX-298): it takes what its row
## leaves it, and words that run longer end in an ellipsis instead of
## widening the row past its page.
static func ellipsis(label: Label) -> Label:
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return label


## `label` as `ellipsis` makes it, in a row that leaves it `room`: true when
## its words will be cut, so the whole words can be shown elsewhere (the
## pack's strip under its list). Measured in the label's own font, so it
## holds before the label is in the tree.
static func shortened(label: Label, room: float) -> bool:
	ellipsis(label)
	return words_width(label) > room


## `label` no wider than `width` (PIX-298): words that run longer wrap onto
## a second line; shorter, it keeps its own width (unlike `wrapped`). For a
## row's note beside a name, so a long note (a salvage's materials, a
## trophy's power) never leaves the name no room.
static func narrowed(label: Label, width: float) -> Label:
	if words_width(label) > width:
		wrapped(label, width)
	return label


## How wide `label`'s words are on one line, in its font and size, in the
## player's language (a label translates what it's given as it draws it).
static func words_width(label: Label) -> float:
	var font := label.get_theme_font("font")
	return font.get_string_size(label.tr(label.text), HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x


## `control`, standing free on a screen (placed, not in a container), kept
## to what it holds: a free Control grows with its content but never shrinks
## back, and a wrapped line measures itself tall for a frame before it knows
## its width, so the saves window's column stood 1366 px tall round a
## 530 px window, off the bottom of the canvas (PIX-230).
static func hugging(control: Control) -> Control:
	control.minimum_size_changed.connect(control.reset_size)
	return control


## A row of buttons that flows onto a second line when the words are long
## (French), instead of widening its panel.
static func flow(separation := 10) -> HFlowContainer:
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", separation)
	row.add_theme_constant_override("v_separation", separation)
	return row
