class_name MapScreen
extends Screen
## areas: travel
## The map screen (M/Tab): a chart of the land drawn by hand on parchment
## (MapGround), inked in where the hero has been and bare where they
## haven't, the hero, the waypoints and the lairs the bounty board has
## posted (PIX-156) marked; beside it the waypoints, and fast travel to the
## open ones. Pauses the world.
## Every map the hero has found is a page (PIX-266, Atlas): left and right
## turn them in the world's order, the title names each, the page names its
## regions and its ways to other places, and the Ashenreach shows the
## village small inside its walls, as the overworld draws it.
## The waypoint chosen in the list is ringed on the map and named there with
## the region it sets you down in (PIX-241), so you see where you'd land
## before you go; one on another map turns the map to that map's page.
## The list holds every waypoint under the place it stands in (PIX-266):
## those not found yet, or with no one keeping them, greyed there and on
## their page; it scrolls to the one chosen (and with none open yet, up and
## down read down it).
## Up and down or the pad choose, and so does pointing at a card; E, the
## pad's A or a click on the chosen card travels.
## The Reach is one page (One Reach, PIX-269, step 7): the Ashenreach and
## each region found round it drawn together where the plane puts them, the
## ranges running on between them, every mark at its map's offset, and
## each region named over its ground; the village, the rooms and the caves
## keep their own pages (Atlas.sheets).
## The Post's roads (PIX-322, Routes) run over the Reach's page in gold once
## they have carried anything, and the waystations built are waypoints in
## the list, marked like the rest.

## The map's room and the list's width inside the side panel, each in a
## window INSET round it, a GAP apart, filling the title's margins (x 80 to
## 1200, PIX-388). PIX-670: the whole Reach drew 3 px a cell in 720 x 540,
## and « The Whispering Forest » had no room on its own ground; at 800 it
## draws as tall as the room allows, 3.7 px a cell (Atlas.tile_px), the
## village 9. Less isn't room: at 3.52 (760 wide, the list 248) the forest
## goes unnamed again, at 3.67 (536 tall) the marsh does.
const MAP_BOX := Vector2(800, 540)
const LIST_WIDTH := 208.0
## The legend stands in the title's row past the pager, BAND_ROWS of it
## centred on the title from BAND_TOP to the frame (PIX-670's review: under
## the waypoints, its rows took the list's, three cards left from the Reach
## in French), and only a legend longer than that goes under the waypoints.
const BAND_TOP := 20.0
const BAND_ROWS := 2
## How far past the pager the legend starts in the title's row.
const BAND_GAP := 24.0
## The map's frame's top left corner, under the title; the list's beside it.
const PAGE_AT := Vector2(UiStyle.TITLE_AT.x, 72)
## How far up or down reads the list while there's nothing to choose.
const SCROLL_STEP := 60

var world: World
## The chosen open waypoint, by its place in `usable`; -1 while none is
## (none on the page shown, and choosing one turns the page).
var selected := -1
## Where the list stood as a press on a card began: run since, it was a drag.
var _held := 0
## The pages of the maps the hero has found, in the order they turn
## (Atlas.pages), and the one shown, by its map's id (the Reach's goes by
## the Ashenreach's).
var pages: Array[String] = []
var page := ""
## The page the bounty board's « where » asked for (PIX-639: « Its lair is
## marked on your map », and M opened on the village, the lair a page away),
## and the map it was read on, by its MapData's instance id: the next
## opening shows it, once, and only on that map (PIX-639's review: read,
## then a walk to Saltmere or another save loaded, a late M opened on the
## lair; each loads a map anew). {page, on}
static var asked := {}
var painting: Painting
## The waypoints over the legend, or alone.
var side_column: VBoxContainer
## The title's row, the legend past `band_start` there, or nothing.
var band: HBoxContainer
## As wide as the title and the pager, and BAND_GAP.
var band_start: Control
var frame: PanelContainer
var title: Label
## "2 / 6" beside the title, between the planks that turn the page.
var pager: HBoxContainer
var counter: Label
## What the marks mean, wrapped to the width of what it stands under
## (PIX-647's review: one row, it ran on under the waypoints in French).
var legend: HFlowContainer
## The page the legend was filled for.
var _legend_for := ""
var footer: Control
## Which keys the footer shows now: what's to choose, whether E travels and
## whether there are pages to turn.
var _footer_for := -1
var scroll: ScrollContainer
## The list's room: the side panel's height less its heading, and less
## the legend's rows when they stand under it.
var room: Control
## The top of the row the list's window starts on (`_frame_from`).
var _top := 0.0
var _framing := false
## The pen's marks that the list goes on: up past its window, and down.
var _more: Array[TextureRect] = []
## Every card in the list, in its order: {card, usable, heading (the
## place's heading when it's the first under it, else null)}.
var cards: Array[Dictionary] = []
var usable: Array[Dictionary] = []
## Other maps drawn for a page, loaded once a visit, by id.
var _maps := {}
## The village's block as the Ashenreach's page draws it, worked out once.
var _village := {}
var _village_for := ""


## How wide a waypoint card's words run before they wrap: the list's width
## less the card's margins.
const CARD_TEXT := LIST_WIDTH - 20

func _open() -> void:
	closing_actions = [&"map"]
	layer = 5
	dim()
	var heading := HBoxContainer.new()
	heading.position = UiStyle.TITLE_AT
	heading.add_theme_constant_override("separation", 20)
	add_child(heading)
	title = UiStyle.title(Depths.page_title(world.map.id))
	heading.add_child(title)
	pager = HBoxContainer.new()
	pager.add_theme_constant_override("separation", 10)
	pager.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	heading.add_child(pager)
	pager.add_child(UiStyle.button("<", _turn.bind(-1)))
	counter = UiStyle.label("", 12, UiStyle.DUSK)
	pager.add_child(counter)
	pager.add_child(UiStyle.button(">", _turn.bind(1)))

	# The map's frame, as big on every page.
	frame = PanelContainer.new()
	frame.position = PAGE_AT
	frame.add_theme_stylebox_override("panel", UiStyle.window(UiStyle.INSET))
	add_child(frame)
	painting = Painting.new()
	painting.world = world
	painting.room = MAP_BOX
	# A ring at the map's edge (the Mirefen Pass) runs off the page, not
	# over the frame.
	painting.clip_contents = true
	painting.lie_on(frame)
	painting.gui_input.connect(_on_flag_input)
	frame.add_child(painting)

	# The waypoints, as tall as the frame, over the legend when the title's
	# row leaves it no room.
	side_column = VBoxContainer.new()
	side_column.position = PAGE_AT + Vector2(MAP_BOX.x + 2 * UiStyle.INSET + UiStyle.GAP, 0)
	side_column.size = Vector2(LIST_WIDTH, MAP_BOX.y) + Vector2.ONE * 2 * UiStyle.INSET
	side_column.add_theme_constant_override("separation", 10)
	# Nothing of the page under it (PIX-647's review: in French the legend's
	# row ran on under it, « Objectif » and « Quête » gone, and overflow=0).
	side_column.set_meta(Layout.CLEAR, true)
	add_child(side_column)
	var side := PanelContainer.new()
	side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_theme_stylebox_override("panel", UiStyle.window(UiStyle.INSET))
	side_column.add_child(side)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	side.add_child(column)
	column.add_child(UiStyle.strong("Waypoints", 16, UiStyle.LAMP))
	# The list scrolls (the wheel, or the choice moving) a row at a time,
	# its window inside the list's room: as tall as the whole cards in it,
	# framed again when the legend's rows change the room.
	room = Control.new()
	room.custom_minimum_size = Vector2(LIST_WIDTH, 0)
	room.size_flags_vertical = Control.SIZE_EXPAND_FILL
	room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	room.resized.connect(_reveal)
	column.add_child(room)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.size = Vector2(LIST_WIDTH, 0)
	scroll.get_v_scroll_bar().value_changed.connect(_on_list_scrolled)
	room.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	# Its window is framed again whenever its rows are laid out: a card's
	# words wrap a frame after it is built.
	list.sort_children.connect(_reveal_now)
	for way: String in ["above", "below"]:
		_more.append(Book.drawn(Book.texture("shared/more_" + way), Vector2.ZERO))
		room.add_child(_more[-1])
	var group := ""
	for waypoint: Dictionary in Atlas.listed(Routes.every_waypoint(GameState.settlement)):
		var place_heading: Label = null
		if waypoint["mapId"] != group:
			group = waypoint["mapId"]
			# Wrapped (PIX-670: « La Marche des Cendres » ran the list past
			# its room).
			place_heading = Layout.wrapped(UiStyle.strong(_unbroken(Catalog.place_name(group)), 12, UiStyle.FADED), LIST_WIDTH)
			list.add_child(place_heading)
		var open := Interactables.waypoint_usable(
			waypoint, GameState.world.discovered, GameState.settlement.settlers
		)
		var card := PanelContainer.new()
		var lines := VBoxContainer.new()
		lines.add_theme_constant_override("separation", 0)
		lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(lines)
		# Wrapped to the panel (Solid Ground): a long line in French breaks
		# instead of pushing the panel off the screen, between words.
		lines.add_child(Layout.wrapped(UiStyle.label(_unbroken(waypoint["name"]), 16, UiStyle.INK if open else UiStyle.FADED), CARD_TEXT))
		var note := _note(waypoint, open)
		if note != "":
			lines.add_child(Layout.wrapped(UiStyle.label(_unbroken(note), 12, UiStyle.FADED), CARD_TEXT))
		list.add_child(card)
		cards.append({"card": card, "usable": open, "heading": place_heading})
		if open:
			# Pointing at a card chooses it; clicking the chosen one travels.
			# Passed on to the list, which a finger's drag runs.
			card.mouse_filter = Control.MOUSE_FILTER_PASS
			card.gui_input.connect(_on_card_input.bind(usable.size()))
			usable.append(waypoint)

	# The title's row to the waypoints' right edge, laid out rather than
	# placed by hand, which the screen's easing in undid (PIX-266); clicks
	# go through it to the pager.
	band = HBoxContainer.new()
	band.position = Vector2(UiStyle.TITLE_AT.x, BAND_TOP)
	band.size = Vector2(side_column.get_rect().end.x - UiStyle.TITLE_AT.x, PAGE_AT.y - 2 - BAND_TOP)
	band.add_theme_constant_override("separation", 0)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(band)
	band_start = Control.new()
	band_start.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.add_child(band_start)
	var indent := MarginContainer.new()
	indent.add_theme_constant_override("margin_left", 8)
	indent.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	indent.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	band.add_child(indent)
	legend = HFlowContainer.new()
	legend.add_theme_constant_override("h_separation", 12)
	legend.add_theme_constant_override("v_separation", 4)
	indent.add_child(legend)
	pages = Atlas.pages(GameState.world.discovered, world.map.id)
	page = Atlas.page_of(world.map.id)
	selected = Waypoints.first_on(usable, world.map.id)
	var wanted: String = asked.get("page", "")
	if asked.get("on", 0) == world.map.get_instance_id() and wanted in pages and wanted != page:
		page = wanted
		selected = Waypoints.first_on_page(usable, page)
	asked = {}
	_show()


## `text` in the player's language, its hyphens no-break, as the catalogue
## holds a French question's (i18n.py's set_line): in the list's 208 px a
## place's name broke at its hyphen (PIX-670's review: « Le passage des
## Bois- / Profonds »).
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
	# A waystation on a post road (PIX-322) says where its road goes.
	if waypoint.has("route"):
		return Text.t("Halfway to %s") % Text.mid(Catalog.place_name(String(waypoint["route"])))
	return Waypoints.region_name(waypoint, _map(waypoint["mapId"]))


func _command(event: InputEvent) -> Callable:
	if pages.size() > 1 and event.is_action_pressed("move_left"):
		return _turn.bind(-1)
	if pages.size() > 1 and event.is_action_pressed("move_right"):
		return _turn.bind(1)
	if usable.is_empty():
		# Nothing to choose yet: up and down read down the list of what's
		# to find.
		if event.is_action_pressed("move_down"):
			return func() -> void: scroll.scroll_vertical += SCROLL_STEP
		if event.is_action_pressed("move_up"):
			return func() -> void: scroll.scroll_vertical -= SCROLL_STEP
		return Callable()
	if event.is_action_pressed("move_down"):
		return _choose.bind(Waypoints.step(selected, 1, usable.size()))
	if event.is_action_pressed("move_up"):
		return _choose.bind(Waypoints.step(selected, -1, usable.size()))
	if event.is_action_pressed("interact"):
		# Nothing chosen yet: E shows the first before it takes you anywhere.
		return _travel if selected >= 0 else _choose.bind(0)
	return Callable()


## Pointing at a card chooses it, once the mouse moves: the page opened by a
## click chose whatever lay under it, and turned away from where the hero is.
## A click on the card already chosen travels. A
## finger points at nothing: its first tap chooses, the next one travels, and
## a drag over the cards only runs the list (it travelled, 3 times out of 3).
func _on_card_input(event: InputEvent, index: int) -> void:
	var move := event as InputEventMouseMotion
	if move != null and move.relative != Vector2.ZERO and not Touch.enabled():
		_choose(index)
	var click := event as InputEventMouseButton
	if click == null or click.button_index != MOUSE_BUTTON_LEFT:
		return
	if click.pressed:
		_held = scroll.scroll_vertical
	elif scroll.scroll_vertical == _held:
		if index == selected and (clicked_again(index) or not Touch.enabled()):
			_travel()
		else:
			clicked_again(index)
			_choose(index)


## An open waypoint's flag on the page answers as its card does.
func _on_flag_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouse
	if mouse == null:
		return
	for index in usable.size():
		if painting.flag_under(usable[index], mouse.position):
			_on_card_input(event, index)
			return


func _choose(index: int) -> void:
	if index == selected or index < 0 or index >= usable.size():
		return
	selected = index
	page = Atlas.page_of(usable[index]["mapId"])
	Sound.play("ui_tick")
	_show()


## Another page (left and right, the pad, the planks by the title): the
## list's choice moves to the first open waypoint on it, or to none.
func _turn(delta: int) -> void:
	if pages.size() < 2:
		return
	page = Atlas.turn(pages, page, delta)
	selected = Waypoints.first_on_page(usable, page)
	Sound.play("ui_page")
	_show()


func _travel() -> void:
	var destination := usable[selected]
	close()
	world.departure.travel_to(destination)


## The chosen waypoint's id, "" while none is (the harness reports it).
func destination_id() -> String:
	return String(usable[selected]["id"]) if selected >= 0 else ""


## The page shown, by map id (the harness reports it).
func page_id() -> String:
	return page


## Chooses the open waypoint `id`, as pointing at its card would (the look
## book's map, PIX-266): its page shown, the list scrolled to it.
func show_waypoint(id: String) -> void:
	for index in usable.size():
		if usable[index]["id"] == id:
			_choose(index)


## The list and the map agree on the choice: its card wears the red rim,
## and the map turns to the page it's on, ringed and named there; the title,
## the legend and the keys follow the page.
func _show() -> void:
	_highlight()
	var destination: Dictionary = usable[selected] if selected >= 0 else {}
	var on_page := Atlas.sheets(page, GameState.world.discovered, world.map.id)
	var sizes := {}
	var home := false
	for sheet: Dictionary in on_page:
		sheet["map"] = _map(sheet["id"])
		sizes[sheet["id"]] = sheet["map"].size
		home = home or sheet["map"] == world.map
	var size := Atlas.page_size(on_page, sizes)
	var px := Atlas.tile_px(size, MAP_BOX)
	Atlas.centre(on_page, size, MAP_BOX / px)
	painting.village = _village_on(on_page)
	painting.paint(on_page, px, home, destination)
	title.text = Depths.page_title(page)
	pager.visible = pages.size() > 1
	# "Map" before it: alone beside a dungeon's name it read as its floor.
	counter.text = Text.t("Map %d / %d") % [pages.find(page) + 1, pages.size()]
	# The legend's marks are the page's: a choice on it (W or S) keeps them.
	if _legend_for != page:
		_legend_for = page
		_fill_legend(home)
	var key := legend.get_parent()
	band_start.custom_minimum_size.x = (title.get_parent() as Control).get_combined_minimum_size().x + BAND_GAP
	var room_left := band.size.x - band_start.custom_minimum_size.x - (key as MarginContainer).get_theme_constant("margin_left")
	var under: Control = band if _rows(room_left) <= BAND_ROWS else side_column
	if key.get_parent() != under:
		key.reparent(under, false)
	_set_footer()


## Another map's page, as the town has grown, loaded once.
func _map(map_id: String) -> MapData:
	if map_id == world.map.id:
		return world.map
	if not _maps.has(map_id):
		_maps[map_id] = world.load_map(map_id)
	return _maps[map_id]


## The village on the Reach's page, as the overworld draws it now
## (village_block), once the hero knows the town, in the page's cells; {} on
## the other pages.
func _village_on(on_page: Array[Dictionary]) -> Dictionary:
	if not Atlas.found(GameState.world.discovered, "town"):
		return {}
	for sheet: Dictionary in on_page:
		var map: MapData = sheet["map"]
		if map.id not in PunyTerrain.SKYLINE_MAPS:
			continue
		if _village_for != map.id:
			_village = village_block(map)
			_village_for = map.id
		return village_at(_village, sheet["at"])
	return {}


## The village small inside its walls on `map` (Atlas.village): the town as
## it has grown, its burnt houses ash.
static func village_block(map: MapData) -> Dictionary:
	var done := Town.done_projects(GameState.settlement)
	var ruins: Array = Town.ruins(done).map(func(ruin: Dictionary) -> Rect2i: return ruin["rect"])
	return Atlas.village(map, MapData.load_tiered("town", done, 1), ruins)


## `block`'s cells on a page that draws its map at `at`.
static func village_at(block: Dictionary, at: Vector2i) -> Dictionary:
	var out := {}
	for cell: Vector2i in block:
		out[cell + at] = block[cell]
	return out


## The chosen open waypoint wears the red frame, scrolled into view.
func _highlight() -> void:
	var usable_index := 0
	for entry: Dictionary in cards:
		var chosen := false
		if entry["usable"]:
			chosen = usable_index == selected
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
			if usable_index == selected:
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
				if foot - row.position.y <= room.size.y:
					top = row.position.y
					break
	_frame_from(top)


## The list's window from the row at `top` (PIX-590: with nothing charted
## it ended through « Not found yet », the frame's foot across the words).
## It starts on a row's top and ends at the foot of the last card that fits
## the room whole, as the counters' lists do (PIX-571); the rows here are
## as tall as their words, so the window's height follows them. No further
## down than the row the list's end shows from.
func _frame_from(top: float) -> void:
	var list: Control = scroll.get_child(0)
	for row: Control in list.get_children():
		if list.size.y - row.position.y <= room.size.y:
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
		if card.position.y >= top and foot <= room.size.y:
			height = maxf(height, foot)
	_framing = true
	scroll.size.y = height
	# The bar's page now, not at the next layout: it bounds the value.
	scroll.get_v_scroll_bar().page = height
	scroll.scroll_vertical = int(top)
	_framing = false
	_top = top
	_more[0].visible = top > 0.0
	_more[0].position = Vector2(LIST_WIDTH - _more[0].size.x, -24.0)
	_more[1].visible = top + height < list.size.y - 1.0
	_more[1].position = Vector2(floorf((LIST_WIDTH - _more[1].size.x) / 2.0), height + 6.0)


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


## What the marks on this page mean: "You" only where the hero is, the grey
## mark only where a waypoint isn't open yet.
func _fill_legend(home: bool) -> void:
	Layout.clear(legend)
	# [its word, how the page draws it (Swatch)].
	var marks: Array[Array] = []
	if home:
		marks.append(["You", "you"])
	marks.append(["Waypoint", "open"])
	if painting.shows_closed():
		marks.append(["Not yet open", "closed"])
	if not painting.lairs().is_empty():
		marks.append(["Lair", "lair"])
	# The lair of the one keeping the hero's gold (PIX-658), ringed, under
	# its name and kind, as the waking line said it; then the week's
	# legend's (PIX-647), under the legend's name.
	if painting.grudge_lair() != Bearing.NOWHERE:
		marks.append([Grudge.called(GameState.spoils.grudge()), Swatch.GRUDGE])
	if painting.legend_lair() != Bearing.NOWHERE:
		marks.append([GameState.spoils.legend()["name"], Swatch.LEGEND])
	# The post roads carried along (PIX-322).
	if not painting.mapped().is_empty():
		marks.append(["Post roads", Swatch.ROAD])
	if home and not Painting.givers(world).is_empty():
		marks.append(["Quest", "quest"])
	# Whom the satchel's post is for (PIX-320).
	if not painting.post_cells().is_empty():
		marks.append(["Post", "post"])
	if painting.forgetter_cell() != Bearing.NOWHERE:
		marks.append(["Hessa's shrine", "shrine"])
	# The goal and the main story behind it as the page draws them, diamonds
	# (PIX-253 step 2).
	if painting.goal_cell() != Bearing.NOWHERE:
		marks.append(["Goal", Swatch.FILLED])
	if painting.story_cell() != Bearing.NOWHERE:
		marks.append(["Story", Swatch.HOLLOW])
	# Each mark beside its word, the marks a little further apart, on as
	# many rows as they take.
	for mark: Array in marks:
		var entry := HBoxContainer.new()
		entry.add_theme_constant_override("separation", 6)
		var swatch := Swatch.new(mark[1])
		swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		entry.add_child(swatch)
		# On the dark wherever the legend stands, so the dark's ink (ui.md).
		entry.add_child(UiStyle.label(mark[0], 12, UiStyle.DUSK))
		legend.add_child(entry)


## How many rows the legend's marks take wrapped at `width`, as its
## HFlowContainer lays them out.
func _rows(width: float) -> int:
	var rows := 1
	var x := 0.0
	for entry: Control in legend.get_children():
		var wide := entry.get_combined_minimum_size().x
		if x > 0.0 and x + wide > width:
			rows += 1
			x = 0.0
		x += wide + legend.get_theme_constant("h_separation")
	return rows


## The keys as they stand: up and down choose, or with nothing to choose
## read down the list; E travels only once a waypoint is chosen; left and
## right turn the page only when there is another.
func _set_footer() -> void:
	var choosing := 0 if usable.is_empty() else (1 if selected < 0 else 2)
	var state := choosing * 2 + (1 if pages.size() > 1 else 0)
	if state == _footer_for:
		return
	_footer_for = state
	if footer != null:
		remove_child(footer)
		footer.queue_free()
	match state:
		0:
			footer = UiStyle.screen_footer("{key:move_up}/{key:move_down}  scroll      {key:map} / Esc  close")
		1:
			footer = UiStyle.screen_footer("{key:move_up}/{key:move_down}  scroll      {key:move_left}/{key:move_right}  maps      {key:map} / Esc  close")
		2:
			footer = UiStyle.screen_footer("{key:move_up}/{key:move_down}  choose      {key:map} / Esc  close")
		3:
			footer = UiStyle.screen_footer("{key:move_up}/{key:move_down}  choose      {key:move_left}/{key:move_right}  maps      {key:map} / Esc  close")
		4:
			footer = UiStyle.screen_footer("{key:move_up}/{key:move_down}  choose      {key:interact}  travel      {key:map} / Esc  close")
		_:
			footer = UiStyle.screen_footer("{key:move_up}/{key:move_down}  choose      {key:move_left}/{key:move_right}  maps      {key:interact}  travel      {key:map} / Esc  close")
	add_child(footer)



## A mark in the legend, on a scrap of the map's paper: as the page draws it,
## whatever the dark behind (PIX-253 step 2: the goal's diamond filled, the
## main story's hollow).
class Swatch extends Control:
	const FILLED := "filled"
	const HOLLOW := "hollow"
	## A post road (PIX-322): a short run of it.
	const ROAD := "road"
	## The legend's lair (PIX-647) and the grudge's (PIX-658), each in its ring.
	const LEGEND := "legend"
	const GRUDGE := "grudge"
	const SIDE := 21
	## One of these, or one of the sheet's marks (Painting.MARKS).
	var shape := FILLED

	func _init(kind := FILLED) -> void:
		shape = kind
		custom_minimum_size = Vector2.ONE * SIDE
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_style_box(UiStyle.box(UiStyle.CARD, UiStyle.RIM, 0), Rect2(Vector2.ZERO, size))
		var at := (size / 2.0).floor()
		match shape:
			ROAD:
				Painting.draw_road(self, [[at - Vector2(6, 0), at - Vector2(2, 0)], [at + Vector2(3, 0), at + Vector2(7, 0)]])
			FILLED, HOLLOW:
				draw_colored_polygon(Painting._points(at, 8.0), UiStyle.NIGHT)
				draw_colored_polygon(Painting._points(at, 6.0), Painting.GOAL)
				if shape == HOLLOW:
					draw_colored_polygon(Painting._points(at, 4.0), UiStyle.NIGHT)
					draw_colored_polygon(Painting._points(at, 2.0), UiStyle.CARD)
			LEGEND, GRUDGE:
				Painting.draw_circle_on(self, at, 9.0, Painting.LEGEND if shape == LEGEND else Painting.GRUDGE, UiStyle.CARD)
				Painting.stamp_on(self, at, "lair")
			_:
				Painting.stamp_on(self, at, shape)


class Painting extends Control:
	## How much wider than a marker a framed lair's ring is (PIX-647).
	const LAIR_FRAME := 10.0
	## The ring round the grudge's lair (PIX-658: one more plain Lair among the
	## hunts'), the house's rubric red for a grudge; the week's legend's, the
	## gilt of an old map.
	const GRUDGE := UiStyle.LAMP
	const LEGEND := Color("c08a1e")
	## Where the hero is headed (PIX-240): the quest marks' gold.
	const GOAL := Color("f2c14e")
	## How much wider than a marker the main story's hollow diamond is (the
	## goal's is 6): a hole that shows the page.
	const STORY_GROW := 10.0
	## The sheet's marks (tools/map_ink.py's MARKS), in its order.
	const MARKS := ["you", "open", "closed", "lair", "quest", "post", "shrine", "shut"]
	## The gates shut on this page whose ground was seen (PIX-254): [{gate,
	## cell}], `cell` its middle on the page.
	var _gates: Array[Dictionary] = []
	## The paper left bare round a name's letters: how far (px) and how bare,
	## widest first; and the room a name keeps past its letters.
	const BARE := [[16, 0.30], [11, 0.55], [6, 0.95]]
	const PLATE := Vector2(4, 1)
	## What the names are lettered in: the ways', the regions', and the paper
	## round both (the lookout's, by night, in others).
	var ways_ink := UiStyle.INK
	var region_ink := Color("8a2c14")
	var paper_ink := Color("efe0b6")
	## What the sheet is seen by: day, or the lookout's night.
	var night := Color.WHITE
	## Between the rose and the page's edges.
	const ROSE_GAP := 12.0
	var world: World
	## The page shown, by the map it's named for: the hero's map, or another
	## the hero has found (the Ashenreach for the Reach's page).
	var map: MapData
	## The maps drawn on it, each where its cell (0, 0) lies on the page:
	## [{"id", "at", "map"}] (Atlas.sheets); `map` alone at (0, 0) while unset.
	var sheets: Array[Dictionary] = []
	## How big the page is, in cells.
	var cells := Vector2i.ZERO
	var tile_px := 4.0
	## Whether the hero is on this page (their marker, the quest givers).
	var home := true
	## The chosen waypoint, ringed and named; {} while none is.
	var destination := {}
	## When it was chosen (ms): its ring starts wide from there.
	var chosen_at := 0
	var tag: PanelContainer
	## The village's block on this page (Atlas.village) in the page's cells,
	## set before `paint`.
	var village := {}
	## The page worked out whole (MapGround.chart) and how much of each cell
	## the hero has seen (MapGround.known): kept while the page stands, so a
	## choice in the list draws nothing of it again.
	var _chart: MapGround.Chart
	var _seen := PackedByteArray()
	## What each map had seen when a page last showed it: map id -> its cells,
	## in the game `_shown_in` (its WorldState's instance id).
	static var _shown_of := {}
	static var _shown_in := 0
	## The sheet it's painted on, and its picture.
	var _sheet: MapGround.Sheet
	var _paper: Texture2D
	## The frame the sheet lies on (`lie_on`).
	var _bed: Control
	## Where the rose is drawn: a corner with nothing seen in it, or none.
	var _rose := Rect2()
	## What the page names, placed: [{text, at (px), size, way}].
	var _labels: Array[Dictionary] = []
	## What the page names, before it's placed (Atlas.page_labels).
	var _named: Array[Dictionary] = []
	## How far the chosen waypoint's ring has grown and the hero's pin hopped
	## (px), as last drawn.
	var _pose := Vector2i.ZERO
	## A hop of the pin's: how long (ms) and how high (px).
	const HOP_MS := 900.0
	const HOP_PX := 3.0
	## The box (px) the page fills, its maps in the middle; none, and it's as
	## big as they are (the Lookout's).
	var room := Vector2.ZERO
	## The page's px to the screen's when it was last drawn (PIX-267): the
	## marks are snapped to the screen's pixels through it, so a move or a
	## new window draws them again.
	var _shown := Transform2D()

	## The villagers here with a word for the hero (PIX-171): a quest to
	## offer, or one ready to turn in; none with the quest marks off in
	## Options, as over their heads (PIX-601: the map still marked Wren).
	static func givers(on: Node2D) -> Array[Npc]:
		var out: Array[Npc] = []
		if not GameState.settings.quest_marks:
			return out
		for villager: Npc in on.get_tree().get_nodes_in_group("npcs"):
			if not villager.away and Quests.awaits_word(villager.data["id"], GameState.progression.quests, GameState.pack.items, GameState.questing.quest_open):
				out.append(villager)
		return out

	## Turns to the page of `on_page` (Atlas.sheets, each with its map) at
	## `px` pixels a tile, with `chosen` ringed on it. A choice on the page
	## shown (W or S) keeps its ground and the names it writes, and places
	## them anew round the tag (PIX-670: the Reach's page drawn larger; kept
	## as placed, they stood under the new tag or its ring at nearly every
	## press, the waypoints standing by the doors they name).
	func paint(on_page: Array[Dictionary], px: float, hero_here: bool, chosen: Dictionary) -> void:
		var turned := on_page != sheets or px != tile_px
		sheets = on_page
		map = sheets[0]["map"]
		tile_px = px
		home = hero_here
		destination = chosen
		chosen_at = GameClock.msec()
		if turned:
			_lay_out()
		_name_destination(_named)
		_place_labels(_named)
		queue_redraw()

	## The page's ground, its paper, its shut gates and the names it writes,
	## from `sheets` at `tile_px`.
	func _lay_out() -> void:
		cells = Vector2i((room / tile_px).ceil())
		for sheet: Dictionary in sheets:
			cells = cells.max(sheet["at"] + sheet["map"].size)
		custom_minimum_size = room if room != Vector2.ZERO else Vector2(MapGround.page_px(cells, tile_px))
		var discovered: Dictionary = GameState.world.discovered
		if _sheet == null:
			_sheet = MapGround.Sheet.new()
			add_child(_sheet)
		_chart = MapGround.chart(_on_page(), cells, tile_px, village)
		_seen = MapGround.known(_chart, _on_page(), discovered, village)
		_sheet.show_page(_chart, custom_minimum_size, _seen, _seen_before(discovered))
		_paper = _sheet.get_texture()
		if _bed != null:
			_bed.queue_redraw()
		_gates = _shut_gates()
		_named = Atlas.page_labels(_on_page(), discovered)
		_rose = _bare_corner()

	## What the page last showed of itself in this game, as `_seen`: what the
	## hero has seen since inks itself in. All of it with nothing new, or with
	## motion reduced.
	func _seen_before(discovered: Dictionary) -> PackedByteArray:
		if _shown_in != GameState.world.get_instance_id():
			_shown_in = GameState.world.get_instance_id()
			_shown_of = discovered.duplicate(true)
		var since := _on_page().filter(func(sheet: Dictionary) -> bool: return discovered.get(sheet["id"], {}).size() != _shown_of.get(sheet["id"], {}).size())
		if since.is_empty():
			return _seen
		var before := MapGround.known(_chart, _on_page(), _shown_of, village)
		for sheet: Dictionary in since:
			_shown_of[sheet["id"]] = discovered.get(sheet["id"], {}).duplicate()
		return _seen if GameState.settings.reduce_motion or not is_inside_tree() else before

	## Lays the page's sheet on `bed` (its frame), under the painting: the
	## sheet's rim runs out over the frame's mat, where this, clipped to the
	## page for the rings at its edge, draws nothing.
	func lie_on(bed: Control) -> void:
		_bed = bed
		item_rect_changed.connect(bed.queue_redraw)
		bed.draw.connect(func() -> void:
			if _paper != null:
				bed.draw_texture(_paper, position - Vector2.ONE * MapGround.RIM, night))

	## The first of the page's corners with nothing seen and no waypoint in
	## it, for the rose; an empty box with none.
	func _bare_corner() -> Rect2:
		var shape: Array = MapGround.STAMPS["compass"]
		var size := Vector2(shape[1], shape[2])
		var spare := custom_minimum_size - size - Vector2.ONE * ROSE_GAP * 2.0
		if spare.x < 0.0 or spare.y < 0.0:
			return Rect2()
		for corner: Vector2 in [Vector2(0, 1), Vector2(1, 1), Vector2(0, 0), Vector2(1, 0)]:
			var box := Rect2(Vector2.ONE * ROSE_GAP + spare * corner, size).abs()
			box.position = box.position.floor()
			var over := Rect2i(Rect2(box.grow(ROSE_GAP).position / tile_px, box.grow(ROSE_GAP).size / tile_px))
			var bare := true
			for y in range(maxi(over.position.y, 0), mini(over.end.y + 1, cells.y)):
				for x in range(maxi(over.position.x, 0), mini(over.end.x + 1, cells.x)):
					bare = bare and _seen[y * cells.x + x] == 0
			if bare and not _waypoints().any(func(entry: Dictionary) -> bool: return box.has_point(_center(entry["cell"]))):
				return box
		return Rect2()

	## The maps on the page: `sheets`, or the page's map alone at (0, 0).
	func _on_page() -> Array[Dictionary]:
		if not sheets.is_empty() or map == null:
			return sheets
		return [{"id": map.id, "at": Vector2i.ZERO, "map": map}]

	## Whether `map_id` is drawn on this page.
	func holds(map_id: String) -> bool:
		return _on_page().any(func(sheet: Dictionary) -> bool: return sheet["id"] == map_id)

	## Where `map_id`'s cell (0, 0) lies on the page (it must be on it).
	func at_of(map_id: String) -> Vector2i:
		for sheet: Dictionary in _on_page():
			if sheet["id"] == map_id:
				return sheet["at"]
		return Vector2i.ZERO

	## The waypoints drawn on this page, each with its cell on the page:
	## [{waypoint, cell}].
	func _waypoints() -> Array[Dictionary]:
		var out: Array[Dictionary] = []
		for waypoint: Dictionary in Routes.every_waypoint(GameState.settlement):
			if holds(waypoint["mapId"]):
				out.append({"waypoint": waypoint, "cell": Waypoints.cell(waypoint) + at_of(waypoint["mapId"])})
		return out

	## Whether `at`, on the page, is on `waypoint`'s flag.
	func flag_under(waypoint: Dictionary, at: Vector2) -> bool:
		return _waypoints().any(func(entry: Dictionary) -> bool:
			return entry["waypoint"]["id"] == waypoint["id"] and _center(entry["cell"]).distance_to(at) < 14.0)

	## The lairs of the named monsters the board has posted (PIX-156) on the
	## page's maps, each on the page.
	func lairs() -> Array[Vector2i]:
		var out: Array[Vector2i] = []
		for sheet: Dictionary in _on_page():
			for entry in Hunts.living_on(sheet["id"], GameState.questing.board_floors(), GameState.progression.hunted):
				out.append(Hunts.lair(entry) + sheet["at"])
		return out

	## The week's legend's lair on the page (PIX-641), or NOWHERE: framed in
	## gold and named in the legend (PIX-647: among the hunts' lairs, all one
	## purple square, the one the board had just named couldn't be told).
	func legend_lair() -> Vector2i:
		return _home_of(GameState.spoils.legend())

	## Where the one that keeps the hero's gold lives (PIX-622) on the page,
	## or NOWHERE: framed in red and named in the legend (PIX-658).
	func grudge_lair() -> Vector2i:
		return _home_of(GameState.spoils.grudge())

	## `entry`'s pack's home (Grudge.home) on the page, or NOWHERE.
	func _home_of(entry: Dictionary) -> Vector2i:
		var home := Grudge.home(entry)
		for sheet: Dictionary in _on_page():
			if home.get("mapId", "") == sheet["id"]:
				return Vector2i(home["x"], home["y"]) + sheet["at"]
		return Bearing.NOWHERE

	## The framed lairs, drawn in this order: [{cell, frame (px wider than
	## a marker), color}]. The grudge's frame goes round the legend's when
	## both keep one pack (a fall to the legend's pack-mate).
	func framed_lairs() -> Array[Dictionary]:
		var out: Array[Dictionary] = []
		var grudge := grudge_lair()
		var legend := legend_lair()
		if grudge != Bearing.NOWHERE:
			out.append({"cell": grudge, "frame": LAIR_FRAME * (2.0 if grudge == legend else 1.0), "color": GRUDGE})
		if legend != Bearing.NOWHERE:
			out.append({"cell": legend, "frame": LAIR_FRAME, "color": LEGEND})
		return out

	## The box a framed lair covers, its dark line and all.
	func _framed_box(framed: Dictionary) -> Rect2:
		return Rect2(_center(framed["cell"]), Vector2.ZERO).grow(floorf((_mark() + float(framed["frame"])) / 2.0) + 2.0)

	## The gates the story keeps shut on this page (PIX-254), once the
	## ground they stand on has been seen: each marked and named where it
	## stands, [{gate, cell}].
	func _shut_gates() -> Array[Dictionary]:
		var out: Array[Dictionary] = []
		for sheet: Dictionary in _on_page():
			var seen: Dictionary = GameState.world.discovered.get(sheet["id"], {})
			for gate: Dictionary in Gates.closed_on(sheet["id"], GameState.progression, GameState.settlement, GameState.world.discovered):
				if Gates.cells_of(gate).any(func(cell: Vector2i) -> bool: return seen.has(cell)):
					out.append({"gate": gate, "cell": Gates.middle(gate) + sheet["at"]})
		return out

	## The chosen waypoint's ring breathes and the hero's pin hops, unless
	## motion is reduced; and the marks are drawn again on the screen's pixels
	## when the page has moved on the screen (the screen easing in, a new
	## window).
	func _process(_delta: float) -> void:
		var still := GameState.settings.reduce_motion
		var pose := Vector2i.ZERO
		if not destination.is_empty():
			pose.x = Waypoints.ring_grow(GameClock.msec() - chosen_at, still)
		if home and not still:
			pose.y = roundi(absf(sin(GameClock.msec() / HOP_MS * PI)) * HOP_PX)
		if pose != _pose or _on_screen() != _shown:
			_pose = pose
			queue_redraw()

	## The hero's pin's box, its point where they stand.
	func _hero_box() -> Rect2:
		var shape: Array = MapGround.STAMPS["pin"]
		return Rect2((_center(hero_cell()) - Vector2(shape[1] / 2.0, shape[2] - 2.0)).floor(), Vector2(shape[1], shape[2]))

	## The page's px to the screen's: its canvas layer and the window's
	## stretch, a browser's uneven one included.
	func _on_screen() -> Transform2D:
		return get_viewport().get_final_transform() * get_global_transform_with_canvas()

	## How big a mark is taken to be (px): a little bigger than a tile.
	func _mark() -> float:
		return maxf(tile_px * 1.6, 9.0)

	func _center(cell: Vector2i) -> Vector2:
		return Waypoints.mark_at(cell, tile_px)

	## Where a diamond `size` px across stands for `cell`: on it, kept whole
	## inside the page, dark rim and all (PIX-601: the goal's way off the
	## page's foot stood half under the frame).
	func _diamond_at(cell: Vector2i, size: float) -> Vector2:
		var half := Vector2.ONE * (floorf(size / 2.0) + 3.0)
		return _center(cell).clamp(half, (custom_minimum_size - half).max(half))

	## Whether a waypoint on this page isn't open yet (the legend's grey).
	func shows_closed() -> bool:
		return _waypoints().any(func(entry: Dictionary) -> bool: return not _open(entry["waypoint"]))

	func _open(waypoint: Dictionary) -> bool:
		return Interactables.waypoint_usable(waypoint, GameState.world.discovered, GameState.settlement.settlers)

	## Every mark drawn on the page as the box it covers (PIX-403): the
	## waypoints', the shut gates', the lairs', the post's, the forgetter's,
	## the hero's and the quest givers', the goal's and the story's diamonds,
	## and the chosen waypoint's ring at its widest and its tag.
	func mark_boxes() -> Array[Rect2]:
		var mark := _mark()
		var marked: Array[Vector2i] = []
		for entry: Dictionary in _waypoints():
			marked.append(entry["cell"])
		for gate: Dictionary in _gates:
			marked.append(gate["cell"])
		marked.append_array(lairs())
		marked.append_array(post_cells())
		if forgetter_cell() != Bearing.NOWHERE:
			marked.append(forgetter_cell())
		var boxes: Array[Rect2] = []
		if home:
			boxes.append(_hero_box().grow(1.0))
			for villager in givers(world):
				marked.append(Vector2i((villager.position / 16.0).floor()) + at_of(world.map.id))
		for cell in marked:
			boxes.append(Rect2(_center(cell), Vector2.ZERO).grow(floorf(mark / 2.0) + 2.0))
		for framed: Dictionary in framed_lairs():
			boxes.append(_framed_box(framed))
		var goal := goal_cell()
		if goal != Bearing.NOWHERE:
			boxes.append(Rect2(_diamond_at(goal, mark + 6.0), Vector2.ZERO).grow(floorf((mark + 6.0) / 2.0) + 3.0))
		var story := story_cell()
		if story != Bearing.NOWHERE:
			boxes.append(Rect2(_diamond_at(story, mark + STORY_GROW), Vector2.ZERO).grow(floorf((mark + STORY_GROW) / 2.0) + 3.0))
		if tag != null:
			boxes.append(Rect2(_center(destination_cell()), Vector2.ZERO).grow(Waypoints.ring_half(mark, Waypoints.PULSE_PX) + 2.0))
			boxes.append(Rect2(tag.position, tag.get_combined_minimum_size()))
		return boxes

	## The village's block (Atlas.village) as the box it's drawn in, px.
	func village_box() -> Rect2:
		var box := Rect2i()
		for cell: Vector2i in village:
			box = Rect2i(cell, Vector2i.ONE) if box.size == Vector2i.ZERO else box.expand(cell).expand(cell + Vector2i.ONE)
		return Rect2(box.position * tile_px, box.size * tile_px)

	## Each name's plate as drawn: its letters and the shade past them.
	func label_boxes() -> Array[Rect2]:
		var boxes: Array[Rect2] = []
		for label: Dictionary in _labels:
			boxes.append(Rect2(label["at"], label["size"]).grow_individual(label["air"].x, label["air"].y, label["air"].x, label["air"].y))
		return boxes

	## The names the page writes, as placed (the harness's gather= reads them).
	func names() -> Array:
		return _labels.map(func(label: Dictionary) -> String: return label["text"])

	## The page's names (`page`: Atlas.page_labels, in its order) placed on
	## it, in the labels' type, by Atlas.label_at's solver (PIX-403): each
	## plate clear of every mark and of the plates placed before it, inside
	## the map it names (a wild region's name inside its region, PIX-662)
	## where it fits, never over another map's or region's ground (PIX-670),
	## a way's name nearer its door than any other mark and than any other
	## name (PIX-670's review), or left off. A way's or a region's name left
	## off that has room among the marks goes first the next round, and the
	## round leaving the fewest off is kept (PIX-670:
	## from the Blackiron Valley, « The Ash Fields » under the Mountain Road's
	## door left that road's name no room); the maps' own names only yield.
	func _place_labels(page: Array[Dictionary]) -> void:
		var font := UiStyle.body_font()
		var bounds := custom_minimum_size
		var marked := mark_boxes()
		var marks: Array[Vector2] = []
		marks.assign(marked.map(func(box: Rect2) -> Vector2: return box.get_center()))
		# Off the village's block too, its own drawing (PIX-601: from
		# Saltmere, « The Whispering Forest » lay across it).
		if not village.is_empty():
			marked.append(village_box())
		if _rose.has_area():
			marked.append(_rose)
		# Each map's ground on the page and each wild region's (PIX-670: « The
		# Ash Fields » hung a third over the Blackiron Valley).
		var grounds: Array[Rect2] = []
		for sheet: Dictionary in _on_page():
			var on: MapData = sheet["map"]
			var at: Vector2i = sheet["at"]
			grounds.append(Rect2(Vector2(at * tile_px), Vector2(on.size * tile_px)))
			if Atlas.names_regions(on):
				for box: Rect2i in Atlas.region_boxes(on).values():
					grounds.append(Rect2(Vector2((box.position + at) * tile_px), Vector2(box.size * tile_px)))
		# A shut gate's name first (PIX-254): it says why the way past it is shut.
		var order: Array[Dictionary] = []
		for gate: Dictionary in _gates:
			order.append({"text": Gates.mark(gate["gate"]), "at": Vector2(gate["cell"]) + Vector2(0.5, 0.5), "way": true})
		# A way the chosen waypoint stands on and names is said by its tag
		# (PIX-689: by « Porte de Pixelheim » the gate's « Pixelheim » had no
		# room left but the Sunken Marsh's ground).
		order.append_array(page.filter(func(label: Dictionary) -> bool: return not said_by_tag(label)))
		var fewest := -1
		for round in ROUNDS:
			var placed := _placed(order, marked, marks, grounds, font, bounds)
			var off := _unsaid(order, placed)
			if fewest < 0 or off.size() < fewest:
				_labels = placed
				fewest = off.size()
			if round == ROUNDS - 1:
				break
			# Only a name with room among the marks alone is worth a round
			# (charted from the Ashenreach, « The Whispering Forest » has
			# none: see test_map_screen's CROWDED).
			var hope := off.filter(func(label: Dictionary) -> bool: return _unsaid([label], _placed([label], marked, marks, grounds, font, bounds)).is_empty())
			if hope.is_empty():
				break
			order.assign(hope + order.filter(func(label: Dictionary) -> bool: return label not in hope))

	## Whether the chosen waypoint's tag says `label` already: a way's name
	## its own name holds, its door the waypoint's cell.
	func said_by_tag(label: Dictionary) -> bool:
		return label["way"] and not destination.is_empty() and Text.t(String(destination["name"])).contains(String(label["text"])) \
			and Vector2i((label["at"] as Vector2).floor()) == destination_cell()

	## How many orders _place_labels tries.
	const ROUNDS := 3

	## The ways' and the wild regions' names in `order` that `placed` leaves
	## off, or writes a word a line: a way's last resort (_placed).
	static func _unsaid(order: Array[Dictionary], placed: Array[Dictionary]) -> Array:
		var said := {}
		for label: Dictionary in placed:
			said[label["text"]] = not label["way"] or label["lines"].size() < 3
		return order.filter(func(label: Dictionary) -> bool: return (label["way"] or label.has("within")) and not said.get(label["text"], false))

	## `order`'s names placed one by one as _place_labels says, clear of
	## `marked` (px boxes, `marks` their middles) and of the `grounds` (px)
	## not their own, and none nearer a named door than that door's own name
	## (Atlas.label_at's `doors`).
	func _placed(order: Array[Dictionary], marked: Array[Rect2], marks: Array[Vector2], grounds: Array[Rect2], font: Font, bounds: Vector2) -> Array[Dictionary]:
		var out: Array[Dictionary] = []
		var taken := marked.duplicate()
		# Each door the page names kept as far as its own name's first tries
		# till that's placed (« Morvax's Forge » lay over the Gilded Stair's
		# door), then as far as it lies.
		var doors: Array[Vector3] = []
		for label: Dictionary in order:
			if label["way"]:
				var door: Vector2 = label["at"] * tile_px
				doors.append(Vector3(door.x, door.y, Atlas.door_gap(_mark())))
		var door := -1
		for label: Dictionary in order:
			var spot: Vector2 = label["at"] * tile_px
			var nearest := INF
			for plate: Rect2 in taken.slice(marked.size()):
				nearest = minf(nearest, Atlas.edge(spot, plate))
			var others := doors
			if label["way"]:
				door += 1
				others = doors.slice(0, door) + doors.slice(door + 1)
			var within := _sheet_box(Vector2i(label["at"].floor()))
			# A wild region's name inside its own region (PIX-662: on its
			# map's whole, the marsh's was written on the forest's side).
			if label.has("within"):
				var box: Rect2i = label["within"]
				within = Rect2(box.position * tile_px, box.size * tile_px)
			# A region's name never over another's ground: its own, the ridge
			# or its map's roads (shrunk: label_at keeps GAP off what's taken).
			var clear := taken.duplicate()
			if not label["way"]:
				for ground: Rect2 in grounds:
					if not ground.encloses(within):
						clear.append(ground.grow(-Atlas.GAP))
			# One line inside its map where it fits there, then two, then a
			# wild region's a word a line (PIX-670: « The Sunken Marsh » on
			# its 96 px); only then mostly over it (PIX-403); a way's a word a
			# line last of all (PIX-670's review: from the Frostgate, the tag
			# over the hero leaves « The Greyhold Cellars » no other room by
			# its door), or off.
			var text: String = label["text"]
			var words := text.split(" ")
			var stacks: Array = []
			for lines: PackedStringArray in [_lines(text, font, within.size.x - PLATE.x * 2.0), _lines(text, font, 1.0)] + ([words] if label.has("within") else []):
				if lines not in stacks:
					stacks.append(lines)
			var tries: Array = []
			for mostly: bool in [false, true]:
				for lines: PackedStringArray in stacks:
					tries.append([lines, mostly, PLATE])
			if label["way"] and words not in stacks:
				tries.append_array([[words, false, PLATE], [words, true, PLATE]])
			# A wild region's last of all, a pixel off its neighbours' ground
			# (« murmurante » is 116 px of the forest's 119).
			if label.has("within"):
				tries.append([stacks[0], true, Vector2.ONE])
			# Off the houses and the landmarks where there's room, over them
			# where there's none.
			for each: Array in tries:
				var lines: PackedStringArray = each[0]
				var size := Vector2(0, font.get_height(UiStyle.TEXT) * lines.size())
				for line: String in lines:
					size.x = maxf(size.x, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.TEXT).x)
				var plate: Vector2 = size + each[2] * 2.0
				var at := Atlas.label_at(spot, plate, bounds, label["way"], _mark(), clear, within, each[1], marks, others, nearest)
				if at != Atlas.NOWHERE:
					if _chart.sights.any(func(sight: Rect2) -> bool: return sight.intersects(Rect2(at, plate))):
						var aside := Atlas.label_at(spot, plate, bounds, label["way"], _mark(), clear + _chart.sights, within, each[1], marks, others, nearest)
						at = aside if aside != Atlas.NOWHERE else at
					taken.append(Rect2(at, plate))
					if label["way"]:
						doors[door].z = Atlas.edge(spot, Rect2(at, plate))
					out.append({"text": label["text"], "lines": lines, "at": at + each[2], "size": size, "way": label["way"], "air": each[2]})
					break
		return out

	## `text` on one line, or on two split at the space nearest its middle
	## when it's wider than `room` px (a long name on a narrow region: the
	## Greyhold Cellars on Greyhold's strip of the Reach, PIX-403).
	static func _lines(text: String, font: Font, room: float) -> PackedStringArray:
		if room <= 0.0 or font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.TEXT).x <= room or not " " in text:
			return PackedStringArray([text])
		var split := -1
		var half := text.length() / 2.0
		for i in text.length():
			if text[i] == " " and (split < 0 or absf(i - half) < absf(split - half)):
				split = i
		return PackedStringArray([text.left(split), text.substr(split + 1)])

	## The box (px) of the map drawn at page cell `cell`, none off them.
	func _sheet_box(cell: Vector2i) -> Rect2:
		for sheet: Dictionary in _on_page():
			var box := Rect2i(sheet["at"], sheet["map"].size)
			if box.has_point(cell):
				return Rect2(box.position * tile_px, box.size * tile_px)
		return Rect2()

	## The chosen waypoint's tag: a card like the chosen one in the list, its
	## name and the region it sets you down in, over its ring, off the doors
	## of the ways the page names (`named`: Atlas.page_labels).
	func _name_destination(named: Array[Dictionary]) -> void:
		if tag != null:
			remove_child(tag)
			tag.queue_free()
			tag = null
		if destination.is_empty():
			return
		tag = PanelContainer.new()
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var frame := UiStyle.box(UiStyle.CARD, UiStyle.LAMP, 6)
		# A label on the map, not a choice: play.py's `focus` passes it over.
		frame.set_meta("chosen", false)
		tag.add_theme_stylebox_override("panel", frame)
		var lines := VBoxContainer.new()
		lines.add_theme_constant_override("separation", 0)
		lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag.add_child(lines)
		lines.add_child(UiStyle.strong(destination["name"], 16, UiStyle.INK))
		var region := Waypoints.region_name(destination, _map_of(destination["mapId"]))
		if region != "":
			lines.add_child(UiStyle.label(region, 12, UiStyle.FADED))
		add_child(tag)
		tag.reset_size()
		# Clear of the ring at its widest, dark line and all, of the hero's
		# mark and of the framed lairs (PIX-658), and of the doors the page
		# names (PIX-670: from the Blackiron Valley, the Miners' Camp's tag lay
		# on the Shafts' door, so its name had no room by it).
		var widest := Waypoints.ring_half(_mark(), Waypoints.PULSE_PX) + 2.0
		var avoid: Array[Rect2] = []
		if home:
			avoid.append(_hero_box().grow(1.0))
		for framed: Dictionary in framed_lairs():
			avoid.append(_framed_box(framed))
		for label: Dictionary in named:
			var door: Vector2 = label["at"]
			if label["way"]:
				avoid.append(Rect2(door * tile_px, Vector2.ZERO).grow(floorf(_mark() / 2.0) + 2.0))
		var sights := _chart.sights.duplicate()
		if not village.is_empty():
			sights.append(village_box())
		tag.position = Waypoints.tag_at(
			_center(destination_cell()).floor(), widest, tag.get_combined_minimum_size(), custom_minimum_size, avoid, sights
		)

	## The map `map_id` drawn on the page.
	func _map_of(map_id: String) -> MapData:
		for sheet: Dictionary in _on_page():
			if sheet["id"] == map_id:
				return sheet["map"]
		return map

	## The chosen waypoint's cell on the page.
	func destination_cell() -> Vector2i:
		return Waypoints.cell(destination) + at_of(destination["mapId"])

	## Where the hero stands on the page (when it's theirs).
	func hero_cell() -> Vector2i:
		return world.player_cell + at_of(world.map.id)

	func _draw() -> void:
		if map == null:
			return
		_shown = _on_screen()
		if _rose.has_area():
			var shape: Array = MapGround.STAMPS["compass"]
			draw_texture_rect_region(MapGround.SHEET, _rose, Rect2(0, shape[0], shape[1], shape[2]), Color(1, 1, 1, 0.8))
		_draw_roads()
		_draw_labels()
		var mark := _mark()
		# Every waypoint where it stands, greyed until it's open.
		for entry: Dictionary in _waypoints():
			_stamp(_center(entry["cell"]), "open" if _open(entry["waypoint"]) else "closed")
		# The lairs of the named monsters the board has posted (PIX-156).
		for lair: Vector2i in lairs():
			_stamp(_center(lair), "lair")
		# The grudge's and the week's legend's, each lair in a ring of its own
		# (PIX-658, PIX-647).
		for framed: Dictionary in framed_lairs():
			_circle(_center(framed["cell"]), floorf((mark + float(framed["frame"])) / 2.0), framed["color"])
			_stamp(_center(framed["cell"]), "lair")
		# Who the satchel's post is for (PIX-320).
		for cell: Vector2i in post_cells():
			_stamp(_center(cell), "post")
		var keeper := forgetter_cell()
		if keeper != Bearing.NOWHERE:
			_stamp(_center(keeper), "shrine")
		# The gates the story keeps shut (PIX-254), a red cross named beside it.
		for gate: Dictionary in _gates:
			_stamp(_center(gate["cell"]), "shut")
		if home:
			var hero_at := at_of(world.map.id)
			for villager in givers(world):
				_stamp(_center(Vector2i((villager.position / 16.0).floor()) + hero_at), "quest")
		# The chosen waypoint (PIX-241), under the hero's own mark.
		if not destination.is_empty():
			_circle(_center(destination_cell()), Waypoints.ring_half(mark, _pose.x), UiStyle.LAMP)
		# The main story's next place while something else leads (PIX-253
		# step 2), a hollow diamond; where the hero is headed (PIX-240), a
		# diamond; both under the hero's mark.
		var story := story_cell()
		if story != Bearing.NOWHERE:
			_diamond(_diamond_at(story, mark + STORY_GROW), mark + STORY_GROW, true)
		var goal := goal_cell()
		if goal != Bearing.NOWHERE:
			_diamond(_diamond_at(goal, mark + 6.0), mark + 6.0)
		if home:
			var shape: Array = MapGround.STAMPS["pin"]
			draw_texture_rect_region(MapGround.SHEET, Rect2(_hero_box().position - Vector2(0, _pose.y), Vector2(shape[1], shape[2])), Rect2(0, shape[0], shape[1], shape[2]))

	## The post roads drawn on this page (PIX-322): the routes that have
	## carried anything, where the Ashenreach is drawn, by place.
	func mapped() -> Array[String]:
		if not holds(Routes.MAP):
			var none: Array[String] = []
			return none
		return Routes.carried(GameState.post)

	## Each post road in gold along its road (Routes.path_cells), over the
	## ground the hero has seen and nowhere else.
	func _draw_roads() -> void:
		var roads := mapped()
		if roads.is_empty():
			return
		var seen: Dictionary = GameState.world.discovered.get(Routes.MAP, {})
		var at := at_of(Routes.MAP)
		var runs: Array = []
		for place: String in roads:
			var path := Routes.path_cells(place)
			for i in range(1, path.size()):
				# A stitch two cells long, a cell between: by the ground, so two
				# roads running together keep one thread.
				if (path[i].x + path[i].y) % 3 != 0 and seen.has(path[i - 1]) and seen.has(path[i]):
					runs.append([_center(path[i - 1] + at).floor(), _center(path[i] + at).floor()])
		draw_road(self, runs)

	## A post road's stitches (`runs`: [from, to] px), gold in the pen's ink,
	## the ink of all first so none lies over another's gold.
	static func draw_road(canvas: CanvasItem, runs: Array) -> void:
		for stroke: Array in [[2, UiStyle.INK], [1, GOAL]]:
			for run: Array in runs:
				var from: Vector2 = run[0]
				var to: Vector2 = run[1]
				canvas.draw_rect(Rect2(from.min(to), (to - from).abs()).grow(stroke[0]), stroke[1])

	## The page's names lettered on the chart, a way's in the pen's brown and a
	## region's in the scribe's red, the paper left bare close round their
	## letters so they read on any ground.
	func _draw_labels() -> void:
		var font := UiStyle.body_font()
		var ascent := font.get_ascent(UiStyle.TEXT)
		for pass_ in BARE.size() + 1:
			for label: Dictionary in _labels:
				var lines: PackedStringArray = label["lines"]
				for i in lines.size():
					var width := font.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.TEXT).x
					var base: Vector2 = label["at"] + Vector2(floorf((label["size"].x - width) / 2.0), ascent + i * font.get_height(UiStyle.TEXT))
					if pass_ < BARE.size():
						draw_string_outline(font, base, lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.TEXT, BARE[pass_][0], Color(paper_ink, BARE[pass_][1]))
					else:
						draw_string(font, base, lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.TEXT, ways_ink if label["way"] else region_ink)

	## Where the hero is headed on this page (PIX-240): the person the bearing
	## is about where they stand now, its spot when it's on this map, or the
	## door here that starts the way to its map; NOWHERE when there's none,
	## or with the quest marks turned off.
	func goal_cell() -> Vector2i:
		return _cell_of(_lead("bearing"))

	## Where the main story goes next on this page while a side quest or a
	## bounty leads (PIX-253 step 2), found as the goal is: the hollow gold
	## diamond, so the main goal is never lost. NOWHERE while the story leads
	## (the goal is it), and where the two meet (the goal's diamond says it).
	func story_cell() -> Vector2i:
		var cell := _cell_of(_lead("story"))
		return Bearing.NOWHERE if cell == goal_cell() else cell

	## The HUD's lead `which` ("bearing", or "story" behind it), or {} where
	## there's no saying: no HUD, no page, the quest marks turned off.
	func _lead(which: String) -> Dictionary:
		var hud: Hud = world.hud if world != null else null
		if hud == null or map == null or not GameState.settings.quest_marks:
			return {}
		var lead: Variant = hud.get(which)
		return lead if lead is Dictionary else {}

	## Where `lead` points on this page, in its cells: the person it's about
	## where they stand now, its spot when it's on a map drawn here, or the
	## door on the page where the hero's way to its map leaves it (on
	## another page, only one that way crosses); NOWHERE for nowhere.
	func _cell_of(lead: Dictionary) -> Vector2i:
		if lead.is_empty():
			return Bearing.NOWHERE
		if home and String(lead["who"]) != "":
			for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
				if not villager.away and String(villager.data.get("id", "")) == lead["who"]:
					return Vector2i((villager.position / 16.0).floor()) + at_of(world.map.id)
		var to := String(lead["map_id"])
		if holds(to):
			var cell: Vector2i = lead["cell"]
			return cell + at_of(to) if cell != Bearing.NOWHERE else cell
		var ids: Array = _on_page().map(func(sheet: Dictionary) -> String: return sheet["id"])
		# Another page: where the hero's way crosses it, if it does.
		var exit := Atlas.way_off(ids, Atlas.way_in(ids, world.map.id, to), to)
		if exit.is_empty():
			return Bearing.NOWHERE
		return exit["cell"] + at_of(exit["map"])

	## A gold diamond with a dark rim, `size` px across, its points on the
	## screen's pixels; `hollow` (the main story's, behind the goal) a ring of
	## gold between dark lines, the page showing through.
	func _diamond(center: Vector2, size: float, hollow := false) -> void:
		var at := Waypoints.snap_point(center, _shown)
		for band: Array in Waypoints.diamond_bands(floorf(size / 2.0), hollow, _shown):
			var color := GOAL if band[2] else UiStyle.NIGHT
			var outer := _points(at, band[0])
			if band[1] <= 0.0:
				draw_colored_polygon(outer, color)
				continue
			# A band with a hole: its four sides, each from the outer edge in.
			var inner := _points(at, band[1])
			for side in 4:
				var next := (side + 1) % 4
				draw_colored_polygon(PackedVector2Array([outer[side], outer[next], inner[next], inner[side]]), color)

	## A diamond's four points, `reach` px from `at`: top, right, bottom, left.
	static func _points(at: Vector2, reach: float) -> PackedVector2Array:
		return PackedVector2Array([at + Vector2(0, -reach), at + Vector2(reach, 0), at + Vector2(0, reach), at + Vector2(-reach, 0)])

	## Where the satchel's post goes on this page (PIX-320): each piece's
	## addressee where they stand now - on the hero's map where the hero
	## sees them, else where they live on a map drawn here - or, for one
	## in a room of a place on this page (Wenna at the inn), the door into
	## it. Each cell once.
	func post_cells() -> Array[Vector2i]:
		var out: Array[Vector2i] = []
		for npc_id: String in Post.addressees(GameState.post):
			var cell := _person_cell(npc_id)
			if cell != Bearing.NOWHERE and cell not in out:
				out.append(cell)
		return out

	## Where the shrine's keeper stands (PIX-331), on the village's page;
	## NOWHERE on the others.
	func forgetter_cell() -> Vector2i:
		if not holds("town"):
			return Bearing.NOWHERE
		var keeper := Npcs.by_id(Skills.FORGETTER, [])
		return Vector2i(keeper["x"], keeper["y"]) + at_of("town")

	func _person_cell(npc_id: String) -> Vector2i:
		if home:
			for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
				if not villager.away and String(villager.data.get("id", "")) == npc_id:
					return Vector2i((villager.position / 16.0).floor()) + at_of(world.map.id)
		var at := Evenings.at(Post.spot(npc_id, GameState.progression, GameState.settlement), GameState.progression, GameState.settlement, GameState.world)
		if at.is_empty():
			return Bearing.NOWHERE
		var to := String(at["mapId"])
		if holds(to):
			return Vector2i(int(at["x"]), int(at["y"])) + at_of(to)
		var ids: Array = _on_page().map(func(sheet: Dictionary) -> String: return sheet["id"])
		if not ids.any(func(id: String) -> bool: return Catalog.place_name(id) == Catalog.place_name(to)):
			return Bearing.NOWHERE
		var exit := Atlas.way_off(ids, world.map.id if home and holds(world.map.id) else String(ids[0]), to)
		return exit["cell"] + at_of(exit["map"]) if not exit.is_empty() else Bearing.NOWHERE

	## A mark from the sheet (`which` of MARKS) on `center`.
	func _stamp(center: Vector2, which: String) -> void:
		stamp_on(self, center, which)

	static func stamp_on(canvas: CanvasItem, center: Vector2, which: String) -> void:
		var shape: Array = MapGround.STAMPS["mark"]
		var size := Vector2(shape[1], shape[2])
		canvas.draw_texture_rect_region(MapGround.SHEET, Rect2((center - size / 2.0).ceil(), size), Rect2(MARKS.find(which) * (size.x + 1), shape[0], size.x, size.y))

	## A circle of the pen's round `center`, two pixels of `color` between
	## bare `paper`, `reach` px out: a pixel at a time, as the stamps are drawn.
	static func draw_circle_on(canvas: CanvasItem, center: Vector2, reach: float, color: Color, paper: Color) -> void:
		var at := center.floor()
		for ring: Array in [[reach + 1.0, paper], [reach - 2.0, paper], [reach, color], [reach - 1.0, color]]:
			var out: float = ring[0]
			for i in roundi(out * 0.71) + 1:
				var j := roundf(sqrt(out * out - i * i))
				for spot: Vector2 in [Vector2(i, j), Vector2(j, i), Vector2(-i, j), Vector2(-j, i), Vector2(i, -j), Vector2(j, -i), Vector2(-i, -j), Vector2(-j, -i)]:
					canvas.draw_rect(Rect2(at + spot, Vector2.ONE), ring[1])

	func _circle(center: Vector2, reach: float, color: Color) -> void:
		draw_circle_on(self, center, reach, color, paper_ink)
