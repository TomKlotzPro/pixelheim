class_name ChangelogScreen
extends Screen
## areas: title
## What's new (the web's Changelog page): every release, newest first, its
## version, codename and date over its notes, in one scrolling window. Opened
## from the version line on the title. W/S or the wheel scroll, A/D or the
## page keys turn a page; Esc closes. A key always lands on a line: the
## window starts at a line's top and ends under a whole one (PIX-571: a page
## turned left the first and last lines cut through their letters by the
## frame); the wheel scrolls freely. The notes come from
## assets/data/changelog.json, whose newest release is the game's version;
## the "Behind the scenes" ones, nothing a player sees, are left out
## (PIX-444), and so is a release with no other note.

## The lines W or S moves by.
const STEP_LINES := 2
const BEHIND := "Behind the scenes"
## The date's room off the scrollbar (PIX-571: it ended flush against it).
const DATE_GAP := 14

var scroll: ScrollContainer
var column: VBoxContainer
## The scroll's place in the window: the scroll itself is drawn back to
## the last whole line (`_fit`).
var holder: Control
## Every line's top in the column, top down, and a line's height, as they
## were measured at the column's height `_measured`.
var _tops := PackedInt32Array()
var _line := 22
var _measured := -1.0


static func releases() -> Array:
	var doc: Dictionary = SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/data/changelog.json"))
	for release: Dictionary in doc["releases"]:
		release["notes"] = release["notes"].filter(func(note: String) -> bool: return not note.begins_with(BEHIND))
	return Text.localize(doc)["releases"]


func _open() -> void:
	layer = 8
	dim(1.0)
	var title := UiStyle.heading("What's new", 20, UiStyle.CREAM, Vector2(0, 28))
	title.custom_minimum_size = Vector2(1280, 0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)

	var window := PanelContainer.new()
	window.position = Vector2(140, 76)
	window.custom_minimum_size = Vector2(1000, 560)
	window.size = Vector2(1000, 560)
	window.add_theme_stylebox_override("panel", UiStyle.window(18))
	add_child(window)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	holder = Control.new()
	holder.add_child(scroll)
	holder.resized.connect(_fit)
	window.add_child(holder)
	scroll.get_v_scroll_bar().value_changed.connect(func(_at: float) -> void: _fit())
	column = VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 14)
	# The notes wrap a frame after they are added: the window is fitted
	# again once they have their lines.
	column.resized.connect(_fit)
	scroll.add_child(column)
	for release: Dictionary in releases():
		if not release["notes"].is_empty():
			column.add_child(_release(release))

	add_child(UiStyle.screen_footer("{key:move_up}/{key:move_down}  scroll      {key:move_left}/{key:move_right}  page      Esc  close"))


## One release: "v0.70.0  Timber and Plaster" with its date, then its notes.
func _release(release: Dictionary) -> Control:
	var card := VBoxContainer.new()
	card.add_theme_constant_override("separation", 4)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	card.add_child(head)
	head.add_child(UiStyle.strong("v%s" % release["version"], 16, UiStyle.LAMP))
	var name := UiStyle.strong(release["codename"], 16, UiStyle.INK)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(name)
	var date := UiStyle.label(Text.date(release["date"]), 12, UiStyle.FADED)
	var room := StyleBoxEmpty.new()
	room.content_margin_right = DATE_GAP
	date.add_theme_stylebox_override("normal", room)
	head.add_child(date)
	for note: String in release["notes"]:
		var line := UiStyle.label("·  " + note, 12, UiStyle.INK)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.custom_minimum_size = Vector2(940, 0)
		card.add_child(line)
	return card


func _command(event: InputEvent) -> Callable:
	# A page, as every screen turns one (Layout.paging): by Page Up and Page
	# Down, and here by left and right too.
	var pages := Controls.paged(event)
	var command := _page.bind(pages) if pages != 0 else Callable()
	if event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		command = _step.bind(STEP_LINES)
	elif event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		command = _step.bind(-STEP_LINES)
	elif event.is_action_pressed("move_right"):
		command = _page.bind(1)
	elif event.is_action_pressed("move_left"):
		command = _page.bind(-1)
	return command


## Every line's top in the column. Measured again when the column's height
## has changed (its notes wrap after they are added), never every frame:
## the changelog is thousands of lines.
func _lines() -> PackedInt32Array:
	if _measured != column.size.y:
		_measured = column.size.y
		var tops := {}
		for node in column.find_children("*", "", true, false):
			var label := node as Label
			if label == null:
				continue
			_line = label.get_line_height() + label.get_theme_constant("line_spacing")
			var top := label.global_position.y - column.global_position.y
			for index in label.get_line_count():
				tops[roundi(top + index * _line)] = true
		_tops = PackedInt32Array(tops.keys())
		_tops.sort()
	return _tops


## The line at the window's top, by its place in `_lines`: the first one
## not scrolled past.
func _top_line() -> int:
	return mini(_lines().bsearch(scroll.scroll_vertical), _lines().size() - 1)


## `lines` lines on (back, below zero), a line at the window's top.
func _step(lines: int) -> void:
	_show_from(_top_line() + lines)


## A page on or back: the last whole line shown becomes the first, so the
## place read is kept; back, the first becomes the last.
func _page(pages: int) -> void:
	var tops := _lines()
	var top := _top_line()
	if pages > 0:
		# The first line the window's foot doesn't show whole, less one.
		var cut := tops.bsearch(scroll.scroll_vertical + int(scroll.size.y) - _line + 1)
		_show_from(maxi(top + 1, cut - 1))
	else:
		var from := tops.bsearch(tops[top] + 2 * _line - int(holder.size.y))
		_show_from(mini(top - 1, from))


func _show_from(line: int) -> void:
	var tops := _lines()
	if tops.is_empty():
		return
	scroll.scroll_vertical = tops[clampi(line, 0, tops.size() - 1)]
	_fit()


## The window ends under a whole line: drawn back to the top of the line
## its foot would cut.
func _fit() -> void:
	if holder == null or column == null or holder.size.y <= 0.0:
		return
	var tops := _lines()
	var tall := holder.size.y
	if not tops.is_empty():
		var foot := scroll.scroll_vertical + int(tall)
		var cut := tops.bsearch(foot - _line + 1)
		if cut < tops.size() and tops[cut] < foot:
			tall = float(tops[cut] - scroll.scroll_vertical)
	if scroll.size != Vector2(holder.size.x, tall):
		scroll.size = Vector2(holder.size.x, tall)


## Whether the window's top and foot each lie between two lines, for the
## harness and the tests: "" when they do, else what is cut.
func cut_lines() -> String:
	var tops := _lines()
	var out: PackedStringArray = []
	for edge: int in [scroll.scroll_vertical, scroll.scroll_vertical + int(scroll.size.y)]:
		var before := tops.bsearch(edge + 1) - 1
		if before >= 0 and edge > tops[before] and edge < tops[before] + _line - 3:
			out.append("%d/%d" % [edge, tops[before]])
	return ", ".join(out)
