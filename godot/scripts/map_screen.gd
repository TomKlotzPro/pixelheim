class_name MapScreen
extends Screen
## areas: travel
## The map screen (M/Tab): the chart of the land (MapPainting), beside it
## every waypoint (WaypointList) and over it what its marks mean (MapLegend);
## the pages, the choice, the mouse and fast travel to the open waypoints are
## here. Pauses the world.
## Every map the hero has found is a page: left and right turn them in the
## world's order, the title names each, the page names its regions and its
## ways to other places, and the Ashenreach shows the village inside its
## walls, as the overworld draws it. The Reach is one page: the Ashenreach and
## each region found round it drawn together where the plane puts them, every
## mark at its map's offset; the village, the rooms and the caves keep their
## own pages (Atlas.sheets).
## The waypoint chosen in the list is ringed on the map and named there with
## the region it sets you down in, so you see where you'd land before you go;
## one on another map turns the map to that map's page. Up and down or the pad
## choose, and so does a click on a card or on a flag; E, the pad's A or a
## second click travels, as everywhere in the book.

## The map's room and the list's width inside the side panel, each in a
## window INSET round it, a GAP apart, filling the title's margins (x 80 to
## 1200): the whole Reach draws as tall as the room allows, 3.7 px a cell
## (Atlas.tile_px), the village 9. Less isn't room: at 3.52 (760 wide, the
## list 248) the forest goes unnamed, at 3.67 (536 tall) the marsh does.
const MAP_BOX := Vector2(800, 540)
const LIST_WIDTH := 208.0
## The legend stands in the title's row past the pager, BAND_ROWS of it
## centred on the title from BAND_TOP to the frame (under the waypoints, its
## rows took the list's, three cards left from the Reach in French), and only
## a legend longer than that goes under the waypoints.
const BAND_TOP := 20.0
const BAND_ROWS := 2
## How far past the pager the legend starts in the title's row.
const BAND_GAP := 24.0
## The map's frame's top left corner, under the title; the list's beside it.
const PAGE_AT := Vector2(UiStyle.TITLE_AT.x, 72)
## How far up or down reads the list while there's nothing to choose.
const SCROLL_STEP := 60

var world: World
## The open waypoints, in the list's order.
var usable: Array[Dictionary] = []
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
## The map the hero is on, or from a room the one outside it (Atlas.outside).
var here := ""
## The page the bounty board's « where » asked for, and the map it was read
## on, by its MapData's instance id: the next opening shows it, once, and only
## on that map (each loads a map anew, so a walk or another save lets it go).
## {page, on}
static var asked := {}
var painting: MapPainting
var list: WaypointList
## What a page with next to nothing on it says (the first day's stood blank).
var blank: Label
## The waypoints over the legend, or alone.
var side_column: VBoxContainer
## The title's row, the legend past `band_start` there, or nothing.
var band: HBoxContainer
## As wide as the title and the pager, and BAND_GAP.
var band_start: Control
var title: Label
## "2 / 6" beside the title, between the planks that turn the page.
var pager: HBoxContainer
var counter: Label
var legend: MapLegend
## The page the legend was filled for.
var _legend_for := ""
var footer: Control
## Which keys the footer shows now: what's to choose, whether E travels and
## whether there are pages to turn.
var _footer_for := -1
## Other maps drawn for a page, loaded once a visit, by id.
var _maps := {}
## The village's block as the Ashenreach's page draws it, worked out once.
var _village := {}
var _village_for := ""


func _open() -> void:
	closing_actions = [&"map"]
	layer = 5
	here = Atlas.outside(world.map).get("mapId", world.map.id)
	dim()
	_add_title()
	_add_page()
	_add_list()
	_add_legend()
	pages = Atlas.pages(GameState.world.discovered, here)
	page = Atlas.page_of(here)
	selected = Waypoints.first_on(usable, here)
	var wanted: String = asked.get("page", "")
	if asked.get("on", 0) == world.map.get_instance_id() and wanted in pages and wanted != page:
		page = wanted
		selected = Waypoints.first_on_page(usable, page)
	asked = {}
	_show()


## The page's name, and the planks that turn it with the count between.
func _add_title() -> void:
	var heading := HBoxContainer.new()
	heading.position = UiStyle.TITLE_AT
	heading.add_theme_constant_override("separation", 20)
	add_child(heading)
	title = UiStyle.title(_named(here))
	heading.add_child(title)
	pager = HBoxContainer.new()
	pager.add_theme_constant_override("separation", 10)
	pager.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	heading.add_child(pager)
	pager.add_child(UiStyle.button("<", _turn.bind(-1)))
	counter = UiStyle.label("", 12, UiStyle.DUSK)
	pager.add_child(counter)
	pager.add_child(UiStyle.button(">", _turn.bind(1)))


## Page `map_id`'s name, with the country it is part of (Country).
static func _named(map_id: String) -> String:
	var country := Country.over(map_id, GameState.settlement)
	return Depths.page_title(map_id) if country == "" else "%s, %s" % [Depths.page_title(map_id), country]


## The map in its frame, as big on every page.
func _add_page() -> void:
	var frame := PanelContainer.new()
	frame.position = PAGE_AT
	frame.add_theme_stylebox_override("panel", UiStyle.window(UiStyle.INSET))
	add_child(frame)
	painting = MapPainting.new()
	painting.world = world
	painting.room = MAP_BOX
	# A ring at the map's edge (the Mirefen Pass) runs off the page, not
	# over the frame.
	painting.clip_contents = true
	painting.lie_on(frame)
	painting.gui_input.connect(_on_flag_input)
	frame.add_child(painting)
	blank = UiStyle.label("This page is drawn as you walk.", 16, UiStyle.FADED)
	blank.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 24)
	painting.add_child(blank)


## The waypoints, as tall as the frame, over the legend when the title's
## row leaves it no room.
func _add_list() -> void:
	side_column = VBoxContainer.new()
	side_column.position = PAGE_AT + Vector2(MAP_BOX.x + 2 * UiStyle.INSET + UiStyle.GAP, 0)
	side_column.size = Vector2(LIST_WIDTH, MAP_BOX.y) + Vector2.ONE * 2 * UiStyle.INSET
	side_column.add_theme_constant_override("separation", 10)
	# Nothing of the page under it: the legend's row could run on under it in
	# French, unseen by `overflow`.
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
	list = WaypointList.new(self)
	column.add_child(list)
	list.fill()


## The title's row to the waypoints' right edge, the legend in it, laid out
## rather than placed by hand, which the screen's easing in undoes; clicks
## go through it to the pager.
func _add_legend() -> void:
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
	legend = MapLegend.new()
	indent.add_child(legend)


# --- The keys and the mouse ----------------------------------------------------

func _command(event: InputEvent) -> Callable:
	if pages.size() > 1 and event.is_action_pressed("move_left"):
		return _turn.bind(-1)
	if pages.size() > 1 and event.is_action_pressed("move_right"):
		return _turn.bind(1)
	if usable.is_empty():
		# Nothing to choose yet: up and down read down the list of what's
		# to find.
		if event.is_action_pressed("move_down"):
			return func() -> void: list.scroll.scroll_vertical += SCROLL_STEP
		if event.is_action_pressed("move_up"):
			return func() -> void: list.scroll.scroll_vertical -= SCROLL_STEP
		return Callable()
	if event.is_action_pressed("move_down"):
		return _choose.bind(Waypoints.step(selected, 1, usable.size()))
	if event.is_action_pressed("move_up"):
		return _choose.bind(Waypoints.step(selected, -1, usable.size()))
	if event.is_action_pressed("interact"):
		# Nothing chosen yet: E shows the first before it takes you anywhere.
		return _travel if selected >= 0 else _choose.bind(0)
	return Callable()


## A click or a tap on a card chooses it, another on it travels: pointing
## alone chose, and the first click took a player out of their cave. A drag
## over the cards only runs the list.
func on_card_input(event: InputEvent, index: int) -> void:
	var click := event as InputEventMouseButton
	if click == null or click.button_index != MOUSE_BUTTON_LEFT:
		return
	if click.pressed:
		_held = list.scroll.scroll_vertical
	elif list.scroll.scroll_vertical == _held:
		if clicked_again(index) and index == selected:
			_travel()
		else:
			_choose(index)


## An open waypoint's flag on the page answers as its card does.
func _on_flag_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouse
	if mouse == null:
		return
	for index in usable.size():
		if painting.flag_under(usable[index], mouse.position):
			on_card_input(event, index)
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


## Chooses the open waypoint `id`, as a click on its card would (the look
## book's map): its page shown, the list scrolled to it.
func show_waypoint(id: String) -> void:
	for index in usable.size():
		if usable[index]["id"] == id:
			_choose(index)


# --- The page shown ------------------------------------------------------------

## The list and the map agree on the choice: its card wears the red rim,
## and the map turns to the page it's on, ringed and named there; the title,
## the legend and the keys follow the page.
func _show() -> void:
	list.highlight()
	var destination: Dictionary = usable[selected] if selected >= 0 else {}
	var on_page := Atlas.sheets(page, GameState.world.discovered, here)
	var sizes := {}
	var home := false
	for sheet: Dictionary in on_page:
		sheet["map"] = map_of(sheet["id"])
		sizes[sheet["id"]] = sheet["map"].size
		home = home or sheet["id"] == here
	var size := Atlas.page_size(on_page, sizes)
	var px := Atlas.tile_px(size, MAP_BOX)
	Atlas.centre(on_page, size, MAP_BOX / px)
	painting.village = _village_on(on_page)
	painting.paint(on_page, px, home, destination)
	blank.visible = painting.bare()
	# The country's own name is on the page where it has its cartouche.
	title.text = _named(page) if not painting.country.cartouche.has_area() else Depths.page_title(page)
	pager.visible = pages.size() > 1
	# "Map" before it: alone beside a dungeon's name it read as its floor.
	counter.text = Text.t("Map %d / %d") % [pages.find(page) + 1, pages.size()]
	# The legend's marks are the page's: a choice on it (W or S) keeps them.
	if _legend_for != page:
		_legend_for = page
		legend.fill(painting)
	var key := legend.get_parent()
	band_start.custom_minimum_size.x = (title.get_parent() as Control).get_combined_minimum_size().x + BAND_GAP
	var room_left := band.size.x - band_start.custom_minimum_size.x - (key as MarginContainer).get_theme_constant("margin_left")
	var under: Control = band if legend.rows(room_left) <= BAND_ROWS else side_column
	if key.get_parent() != under:
		key.reparent(under, false)
	_set_footer()


## Another map's page, as the town has grown, loaded once.
func map_of(map_id: String) -> MapData:
	if map_id == world.map.id:
		return world.map
	if not _maps.has(map_id):
		_maps[map_id] = world.load_map(map_id)
	return _maps[map_id]


## The village on the Reach's page, as the overworld draws it now
## (MapPainting.village_block), once the hero knows the town, in the page's
## cells; {} on the other pages.
func _village_on(on_page: Array[Dictionary]) -> Dictionary:
	if not Atlas.found(GameState.world.discovered, "town"):
		return {}
	for sheet: Dictionary in on_page:
		var map: MapData = sheet["map"]
		if map.id not in PunyTerrain.SKYLINE_MAPS:
			continue
		if _village_for != map.id:
			_village = MapPainting.village_block(map)
			_village_for = map.id
		return MapPainting.village_at(_village, sheet["at"])
	return {}


## The keys as they stand: up and down choose, or with nothing to choose
## read down the list; E travels only once a waypoint is chosen, and the mouse
## as it does, at a second click; left and right turn the page only when there
## is another.
func _set_footer() -> void:
	var choosing := 0 if usable.is_empty() else 1 if selected < 0 else 2 if Controls.pad or Touch.enabled() else 3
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
		5:
			footer = UiStyle.screen_footer("{key:move_up}/{key:move_down}  choose      {key:move_left}/{key:move_right}  maps      {key:interact}  travel      {key:map} / Esc  close")
		6:
			footer = UiStyle.screen_footer("{key:move_up}/{key:move_down}  choose      {key:interact}  travel, or click again      {key:map} / Esc  close")
		_:
			footer = UiStyle.screen_footer("{key:move_up}/{key:move_down}  choose      {key:move_left}/{key:move_right}  maps      {key:interact}  travel, or click again      {key:map} / Esc  close")
	add_child(footer)


func _hands_changed() -> void:
	_footer_for = -1
	_set_footer()
