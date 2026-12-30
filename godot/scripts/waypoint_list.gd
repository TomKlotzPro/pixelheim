class_name WaypointList
extends Control
## areas: travel
## The waypoints beside the map (MapScreen): every one under the place it
## stands in, those not found yet or with no one keeping them greyed, the
## chosen one in a red frame. It scrolls to the one chosen, or a row at a time,
## and its window always starts and ends on whole rows. It is the list's room
## (the side panel's height less its heading, and less the legend's rows when
## they stand under it), the window inside it.

## How wide a waypoint card's words run before they wrap: the list's width
## less the card's margins.
const CARD_TEXT := MapScreen.LIST_WIDTH - 20

var screen: MapScreen
var scroll: ScrollContainer
## Every card in the list, in its order: {card, usable, heading (the
## place's heading when it's the first under it, else null)}.
var cards: Array[Dictionary] = []
## The top of the row the list's window starts on (`_frame_from`).
var _top := 0.0
var _framing := false
## The pen's marks that the list goes on: up past its window, and down.
var _more: Array[TextureRect] = []


func _init(of: MapScreen) -> void:
	screen = of
	custom_minimum_size = Vector2(MapScreen.LIST_WIDTH, 0)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Framed again when the legend's rows change the room.
	resized.connect(_reveal)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.size = Vector2(MapScreen.LIST_WIDTH, 0)
	scroll.get_v_scroll_bar().value_changed.connect(_on_list_scrolled)
	add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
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
	for waypoint: Dictionary in Atlas.listed(Routes.every_waypoint(GameState.settlement)):
		var place_heading: Label = null
		if waypoint["mapId"] != group:
			group = waypoint["mapId"]
			# Wrapped: « La Marche des Cendres » ran the list past its room.
			place_heading = Layout.wrapped(UiStyle.strong(_unbroken(Catalog.place_name(group)), 12, UiStyle.FADED), MapScreen.LIST_WIDTH)
			list.add_child(place_heading)
			# A place of the crown's realm says so, and what it is owed.
			var realm := Realm.said_of(group, GameState.settlement)
			if realm != "":
				list.add_child(Layout.wrapped(UiStyle.label(_unbroken(realm), 12, UiStyle.FADED), MapScreen.LIST_WIDTH))
		var open := Interactables.waypoint_usable(
			waypoint, GameState.world.discovered, GameState.settlement.settlers
		)
		var card := PanelContainer.new()
		var lines := VBoxContainer.new()
		lines.add_theme_constant_override("separation", 0)
		lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(lines)
		# Wrapped to the panel: a long line in French breaks instead of
		# pushing the panel off the screen, between words.
		lines.add_child(Layout.wrapped(UiStyle.label(_unbroken(waypoint["name"]), 16, UiStyle.INK if open else UiStyle.FADED), CARD_TEXT))
		var note := _note(waypoint, open)
		if note != "":
			lines.add_child(Layout.wrapped(UiStyle.label(_unbroken(note), 12, UiStyle.FADED), CARD_TEXT))
		list.add_child(card)
		cards.append({"card": card, "usable": open, "heading": place_heading})
		if open:
			# A click on a card chooses it, another travels.
			# Passed on to the list, which a finger's drag runs.
			card.mouse_filter = Control.MOUSE_FILTER_PASS
			card.gui_input.connect(screen.on_card_input.bind(screen.usable.size()))
			screen.usable.append(waypoint)


## `text` in the player's language, its hyphens no-break, as the catalogue
## holds a French question's (i18n.py's set_line): in the list's 208 px a
## place's name broke at its hyphen (« Le passage des Bois- / Profonds »).
static func _unbroken(text: String) -> String:
	return Text.t(text).replace("-", "\u2011")


## What a card says under the waypoint's name: where it sets you down when
## it's open (the region, where the map names its regions), else why it
## isn't - not found yet, or no one keeps the post.
func _note(waypoint: Dictionary, open: bool) -> String:
	if not Interactables.waypoint_discovered(waypoint, GameState.world.discovered):
		return Text.t("Not found yet")
	if not open:
		return Text.t("Unstaffed: no one keeps this post yet")
	# A waystation on a post road says where its road goes.
	if waypoint.has("route"):
		return Text.t("Halfway to %s") % Text.mid(Catalog.place_name(String(waypoint["route"])))
	return Waypoints.region_name(waypoint, screen.map_of(waypoint["mapId"]))


## The chosen open waypoint wears the red frame, scrolled into view.
func highlight() -> void:
	var usable_index := 0
	for entry: Dictionary in cards:
		var chosen := false
		if entry["usable"]:
			chosen = usable_index == screen.selected
			usable_index += 1
		entry["card"].add_theme_stylebox_override("panel", UiStyle.box(
			UiStyle.CARD if entry["usable"] else Color(UiStyle.CARD, 0.4), UiStyle.LAMP if chosen else UiStyle.RIM, 8
		))
	_reveal()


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
				if foot - row.position.y <= size.y:
					top = row.position.y
					break
	_frame_from(top)


## The list's window from the row at `top`: it starts on a row's top and ends
## at the foot of the last card that fits the room whole, as the counters'
## lists do; the rows here are as tall as their words, so the window's height
## follows them. No further down than the row the list's end shows from.
func _frame_from(top: float) -> void:
	var list: Control = scroll.get_child(0)
	for row: Control in list.get_children():
		if list.size.y - row.position.y <= size.y:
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
		if card.position.y >= top and foot <= size.y:
			height = maxf(height, foot)
	_framing = true
	scroll.size.y = height
	# The bar's page now, not at the next layout: it bounds the value.
	scroll.get_v_scroll_bar().page = height
	scroll.scroll_vertical = int(top)
	_framing = false
	_top = top
	_more[0].visible = top > 0.0
	_more[0].position = Vector2(MapScreen.LIST_WIDTH - _more[0].size.x, -24.0)
	_more[1].visible = top + height < list.size.y - 1.0
	_more[1].position = Vector2(floorf((MapScreen.LIST_WIDTH - _more[1].size.x) / 2.0), height + 6.0)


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
