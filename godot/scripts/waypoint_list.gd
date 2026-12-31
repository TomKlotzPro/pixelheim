class_name WaypointList
extends Control
## areas: travel
## The waypoints beside the map (MapScreen), a list of the courier's book:
## every one under the place it stands in, those not found yet or with no one
## keeping them pencilled in, the chosen one in the pen's loop, the red thread
## leading to it from the map. It scrolls to the one chosen, or a row at a
## time, and its window always starts and ends on whole rows. It is the list's
## room (the side of the page less the legend at its foot), the window inside
## it.

## How far in a waypoint's words stand from the pen's loop round them.
const INSET := {SIDE_LEFT: 21, SIDE_TOP: 5, SIDE_RIGHT: 12, SIDE_BOTTOM: 7}
## The room under its last row for the pen's mark that it goes on.
const FOOT := 18.0
## How long the pen takes round a row, then the thread to it.
const STROKE_S := 0.16

var screen: MapScreen
var scroll: ScrollContainer
## How wide it is, and what its words are written in: the names and the lines
## under them.
var wide := 0.0
var sizes := [20, 18]
## Every card in the list, in its order: {card, usable, heading (the
## place's heading when it's the first under it, else null)}.
var cards: Array[Dictionary] = []
## The top of the row the list's window starts on (`_frame_from`).
var _top := 0.0
var _framing := false
## The pen's marks that the list goes on: up past its window, and down.
var _more: Array[TextureRect] = []
## The row the thread is tied to, and the pen on its way round it.
var _tied := -2
var _moving: Tween
var _pulled := 1.0


func _init(of: MapScreen) -> void:
	screen = of
	wide = float(of.art.marks["side"][2]) * Book.PX
	if GameState.settings.large_text:
		sizes = [26, 22]
	custom_minimum_size = Vector2(wide, 0)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Framed again when the legend's rows change the room.
	resized.connect(_reveal)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.size = Vector2(wide, 0)
	scroll.get_v_scroll_bar().value_changed.connect(_on_list_scrolled)
	add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 1)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	# Its window is framed again whenever its rows are laid out: a card's
	# words wrap a frame after it is built.
	list.sort_children.connect(_reveal_now)
	for way: String in ["above", "below"]:
		_more.append(Book.drawn(Book.texture("shared/more_" + way), Vector2.ZERO))
		add_child(_more[-1])


## Every waypoint's card, the open ones' counted in the screen's `usable`.
func fill() -> void:
	var list := scroll.get_child(0)
	var group := ""
	var shut := Waypoints.shut(screen.world.map.id)
	if shut:
		list.add_child(Layout.wrapped(Book.ink(_unbroken(Waypoints.shut_line()), sizes[1], UiStyle.INK), wide))
	for waypoint: Dictionary in Atlas.listed(Routes.every_waypoint(GameState.settlement)):
		var place_heading: Label = null
		if waypoint["mapId"] != group:
			group = waypoint["mapId"]
			place_heading = _heading(Catalog.place_name(group), shut or not cards.is_empty())
			list.add_child(place_heading)
			# A place of the crown's realm says so, and what it is owed.
			var realm := Realm.said_of(group, GameState.settlement)
			if realm != "":
				list.add_child(Layout.wrapped(Book.ink(_unbroken(realm), sizes[1], UiStyle.FADED), wide))
		var kept := MapPlaces.is_open(waypoint)
		var open := kept and not shut
		var card := PanelContainer.new()
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var lines := VBoxContainer.new()
		lines.add_theme_constant_override("separation", -1)
		lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(lines)
		# Wrapped to the page: a long line in French breaks instead of
		# running off it, between words.
		var room: float = wide - INSET[SIDE_LEFT] - INSET[SIDE_RIGHT]
		lines.add_child(Layout.wrapped(Book.ink(_unbroken(waypoint["name"]), sizes[0], UiStyle.INK if open else UiStyle.FADED, open), room))
		var note := _note(waypoint, kept)
		if note != "":
			lines.add_child(Layout.wrapped(Book.ink(_unbroken(note), sizes[1], UiStyle.FADED), room))
		list.add_child(card)
		cards.append({"card": card, "usable": open, "heading": place_heading})
		if open:
			# A click on a card chooses it, another travels.
			# Passed on to the list, which a finger's drag runs.
			card.mouse_filter = Control.MOUSE_FILTER_PASS
			card.gui_input.connect(screen.on_card_input.bind(screen.usable.size()))
			screen.usable.append(waypoint)
	var goal := screen.painting.places.lead("bearing")
	var nearest := Waypoints.nearest(screen.usable, screen.here, goal.get("map_id", ""), goal.get("cell", Bearing.NOWHERE))
	if nearest >= 0:
		_point_out(cards.filter(func(entry: Dictionary) -> bool: return entry["usable"])[nearest]["card"])


## The goal's diamond after the name on `card`: the waypoint to travel to for
## where the hero is headed.
func _point_out(card: Control) -> void:
	var called := card.get_child(0).get_child(0) as Label
	var mark := MapLegend.Swatch.new()
	called.add_child(mark)
	# Its name keeps the room for it, on a line that wraps too.
	var room := called.custom_minimum_size.x - MapLegend.Swatch.SIDE - 4.0
	called.custom_minimum_size.x = room
	called.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var lines := BookSheet.wrapped(called.text, room, sizes[0], true)
	var tall := called.get_line_height() + called.get_theme_constant("line_spacing")
	mark.position = Vector2(Book.wide(lines[-1], sizes[0], true) + 6.0, (lines.size() - 1) * tall + floorf((called.get_line_height() - MapLegend.Swatch.SIDE) / 2.0))


## A place's name over its waypoints, in the red pen, ruled out to the edge.
func _heading(place: String, apart: bool) -> Label:
	var out := Layout.wrapped(Book.ink(_unbroken(place), sizes[1], UiStyle.LAMP, true), wide)
	var over := StyleBoxEmpty.new()
	over.content_margin_top = 9.0 if apart else 0.0
	out.add_theme_stylebox_override("normal", over)
	var from := ceilf((Book.wide(out.text, sizes[1], true) + 12.0) / Book.PX)
	if from * Book.PX < wide - 24.0:
		var line := screen.art.stretch(out, "shared/heading_rule", Vector2(from, 0), wide / Book.PX - from)
		line.position.y = over.content_margin_top + sizes[1] * 0.75
	return out


## `text` in the player's language, its hyphens no-break, as the catalogue
## holds a French question's (i18n.py's set_line): a place's name broke at
## its hyphen (« Le passage des Bois- / Profonds »).
static func _unbroken(text: String) -> String:
	return Text.t(text).replace("-", "\u2011")


## What a card says under the waypoint's name: where it sets you down when
## it's open (the region, where the map names its regions), else why it
## isn't - not found yet, or no one keeps the post.
func _note(waypoint: Dictionary, open: bool) -> String:
	if not Interactables.waypoint_discovered(waypoint, GameState.world.discovered):
		return Text.t("Its lamp is lit: %s will find it") % screen.world.pet.called if open else Text.t("Not found yet")
	if not open:
		return Text.t("Unstaffed: no one keeps this post yet")
	# A waystation on a post road says where its road goes.
	if waypoint.has("route"):
		return Text.t("Halfway to %s") % Text.mid(Catalog.place_name(String(waypoint["route"])))
	return Waypoints.region_name(waypoint, screen.map_of(waypoint["mapId"]))


## The pen loops the chosen open waypoint's row, then the thread runs to it
## from the map; scrolled into view.
func highlight() -> void:
	var usable_index := 0
	for entry: Dictionary in cards:
		var chosen := false
		if entry["usable"]:
			chosen = usable_index == screen.selected
			usable_index += 1
		_dress(3 if chosen else -1, entry["card"])
		if entry["usable"]:
			var lines: Control = entry["card"].get_child(0)
			(lines.get_child(0) as Label).add_theme_color_override("font_color", UiStyle.LAMP if chosen else UiStyle.INK)
			# In Large three rows filled the page: the chosen one alone says its region.
			if GameState.settings.large_text and lines.get_child_count() > 1:
				(lines.get_child(1) as Control).visible = chosen
	if _moving != null:
		_moving.kill()
	_pulled = 1.0
	var moved := _tied != screen.selected
	_tied = screen.selected
	if moved and screen.selected >= 0 and is_inside_tree() and not GameState.settings.reduce_motion:
		var card: Control = _chosen_card()["card"]
		_pulled = 0.0
		_dress(0, card)
		_moving = create_tween()
		_moving.tween_method(_dress.bind(card), 0, 3, STROKE_S)
		_moving.tween_method(_pull, 0.0, 1.0, STROKE_S)
	_reveal()


## `card` lit and in the pen's loop, its strokes up to `step`; under 0, bare.
func _dress(step: int, card: Control) -> void:
	var paper: StyleBox = StyleBoxEmpty.new()
	if step >= 0:
		var loop := screen.art.under("shared/row_loop", step)
		loop.on = screen.art.under("shared/row_light")
		paper = loop
		paper.set_meta("chosen", true)  # What play.py's `focus` reads.
	for side: Side in INSET:
		paper.set_content_margin(side, INSET[side])
	card.add_theme_stylebox_override("panel", paper)


## The thread, `out` of it, tied to the chosen row's near side; to none while
## that is scrolled out of sight.
func _pull(out := _pulled) -> void:
	_pulled = out
	var entry := _chosen_card()
	var to := Vector2.INF
	if not entry.is_empty():
		var card: Control = entry["card"]
		var middle := card.position.y + card.size.y / 2.0 - scroll.scroll_vertical
		if middle > 0.0 and middle < scroll.size.y:
			to = screen.side_column.position + position + Vector2(0, middle)
	screen.tie(to, out)


## The chosen card's entry in `cards`, {} while none is chosen.
func _chosen_card() -> Dictionary:
	var usable_index := 0
	for entry: Dictionary in cards:
		if entry["usable"]:
			if usable_index == screen.selected:
				return entry
			usable_index += 1
	return {}


## Scrolls the chosen card into the list's window, with its place's heading
## when it's the first under it, once the list is laid out: at the frame's
## end, and again just before the frame is drawn. With none chosen the
## window still ends on a whole card.
func _reveal() -> void:
	_reveal_now.call_deferred()
	if not RenderingServer.frame_pre_draw.is_connected(_reveal_now):
		RenderingServer.frame_pre_draw.connect(_reveal_now, CONNECT_ONE_SHOT)


func _reveal_now() -> void:
	if not is_instance_valid(scroll) or not scroll.is_inside_tree():
		return
	var entry := _chosen_card()
	var top := _top
	if not entry.is_empty():
		var card: Control = entry["card"]
		var first: Control = entry["heading"] if entry["heading"] != null else card
		var foot := card.position.y + card.size.y
		if first.position.y < top:
			top = first.position.y
		elif foot > top + scroll.size.y:
			# The first row the card's foot shows from.
			for row: Control in scroll.get_child(0).get_children():
				if foot - row.position.y <= _room():
					top = row.position.y
					break
	_frame_from(top)


## How tall its window may be: over the pen's mark, when there's more to it.
func _room() -> float:
	return size.y if (scroll.get_child(0) as Control).size.y <= size.y else size.y - FOOT


## The list's window from the row at `top`: it starts on a row's top and ends
## at the foot of the last card that fits the room whole, as the counters'
## lists do; the rows here are as tall as their words, so the window's height
## follows them. No further down than the row the list's end shows from.
func _frame_from(top: float) -> void:
	var list: Control = scroll.get_child(0)
	for row: Control in list.get_children():
		if list.size.y - row.position.y <= _room():
			top = minf(top, row.position.y)
			break
	# A row's own top in this list: kept from the map before, it cut a card
	# through its letters.
	var over := list.get_children().filter(func(row: Control) -> bool: return row.position.y <= top)
	top = (over[-1] as Control).position.y if not over.is_empty() else 0.0
	var height := 0.0
	for entry: Dictionary in cards:
		var card: Control = entry["card"]
		var foot := card.position.y + card.size.y - top
		if card.position.y >= top and foot <= _room():
			height = maxf(height, foot)
	_framing = true
	scroll.size.y = height
	# The bar's page now, not at the next layout: it bounds the value.
	scroll.get_v_scroll_bar().page = height
	scroll.scroll_vertical = int(top)
	_framing = false
	_top = top
	var middle := floorf((wide - _more[0].size.x) / 2.0)
	_more[0].visible = top > 0.0
	_more[0].position = Vector2(middle, -12.0)
	_more[1].visible = top + height < list.size.y - 1.0
	_more[1].position = Vector2(middle, height + 3.0)
	_pull()


## The wheel, or up and down with nothing to choose: a row a step.
func _on_list_scrolled(value: float) -> void:
	if _framing or is_equal_approx(value, _top):
		return
	var top := _top
	for row: Control in scroll.get_child(0).get_children():
		if value > _top and row.position.y > _top:
			top = row.position.y
			break
		if value < _top and row.position.y < _top:
			top = row.position.y
	_frame_from(top)
