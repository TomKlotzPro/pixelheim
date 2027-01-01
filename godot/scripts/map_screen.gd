class_name MapScreen
extends BookPage
## areas: travel
## The map screen (M/Tab): the land painted across a double page of the
## courier's book (MapPainting), and down the side of it every waypoint
## (WaypointList) and what its marks mean (MapLegend); the pages, the choice,
## the mouse and fast travel to the open waypoints are here. Pauses the world.
## Every map the hero has found is a page: left and right turn them in the
## world's order, the title names each, the page names its regions and its
## ways to other places, and the Ashenreach shows the village inside its
## walls, as the overworld draws it. The Reach is one page: the Ashenreach and
## each region found round it drawn together where the plane puts them, every
## mark at its map's offset; the village, the rooms and the caves keep their
## own pages (Atlas.sheets).
## The waypoint chosen in the list is ringed on the map and named there with
## the region it sets you down in, the red thread running from it to its row,
## so you see where you'd land before you go; one on another map turns the map
## to that map's page. Up and down or the pad choose, and so does a click on a
## row or on a flag; E, the pad's A or a second click travels, as everywhere
## in the book.

## The land's room on the book (its corner: map.json's `land`): the whole
## Reach draws as tall as the pages allow under the title, 3.7 px a cell
## (Atlas.tile_px), the village 9. Less isn't room: at 3.52 (760 wide) the
## forest goes unnamed, at 3.67 (536 tall) the marsh does.
const MAP_BOX := Vector2(800, 540)
## How far up or down reads the list while there's nothing to choose.
const SCROLL_STEP := 60
## The book's paper, bare round the names.
const PAPER := Color("f4e6bf")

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
var art := BookSheet.of("map")
var painting: MapPainting
## From the chosen waypoint to the pin at its row, under the marks and the names.
var thread: SkillsScreen.RedThread
var pin: TextureRect
var list: WaypointList
## What a page with next to nothing on it says (the first day's stood blank).
var blank: Label
## The waypoints, and the legend at their foot.
var side_column: VBoxContainer
var title: Label
## The goal's diamond after the title, where only the title names its place.
var goal := MapLegend.Swatch.new()
## Then what the page's own place lacks, as by the other names (MapNames).
var slates := HBoxContainer.new()
## « Map 2 / 6 », between the pen's arrows that turn the page.
var pager: Control
var counter: Label
var legend: MapLegend
## The page the legend was filled for.
var _legend_for := ""
## Other maps drawn for a page, loaded once a visit, by id.
var _maps := {}
## The village's block as the Ashenreach's page draws it, worked out once.
var _village := {}
var _village_for := ""


func _open() -> void:
	closing_actions = [&"map"]
	here = Atlas.outside(world.map).get("mapId", world.map.id)
	open_book(_named(here), art.marks["title"])
	title = book.get_node("title")
	title.add_child(goal)
	title.add_child(slates)
	_add_land()
	_add_side()
	_add_pager()
	book.move_child(title, -1)
	pages = Atlas.pages(GameState.world.discovered, here)
	page = Atlas.page_of(here)
	selected = Waypoints.first_on(usable, here)
	var wanted: String = asked.get("page", "")
	if asked.get("on", 0) == world.map.get_instance_id() and wanted in pages and wanted != page:
		page = wanted
		selected = Waypoints.first_on_page(usable, page)
	asked = {}
	_show()


## Page `map_id`'s name, with the country it is part of (Country).
static func _named(map_id: String) -> String:
	var country := Country.over(map_id, GameState.settlement)
	return Depths.page_title(map_id) if country == "" else "%s, %s" % [Depths.page_title(map_id), country]


## The land across the two pages, as big on every one.
func _add_land() -> void:
	var ground := sheet("ground")
	book.add_child(Book.piece("fold"))
	thread = SkillsScreen.RedThread.new()
	thread.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.add_child(thread)
	painting = MapPainting.new()
	painting.world = world
	painting.room = MAP_BOX
	painting.in_book = true
	painting.paper_ink = PAPER
	painting.position = Vector2(art.marks["land"][0], art.marks["land"][1]) * Book.PX
	painting.lie_on(ground)
	painting.gui_input.connect(_on_flag_input)
	book.add_child(painting)
	var bare: Array = art.marks["blank"]
	var says := "\n".join(BookSheet.wrapped(Text.t("This page is drawn as you walk."), bare[2] * Book.PX, 20))
	blank = BookSheet.say(sheet("blank"), says, Vector2(bare[0], bare[1]), 20, UiStyle.FADED, false, "center")


## The waypoints down the side of the page, the legend at their foot.
func _add_side() -> void:
	var room := Book.box(art.marks["side"])
	side_column = VBoxContainer.new()
	side_column.position = room.position
	side_column.size = room.size
	side_column.add_theme_constant_override("separation", 12)
	side_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	side_column.set_meta(Layout.CLEAR, true)
	book.add_child(side_column)
	var head: Array = art.marks["head"]
	BookSheet.say(sheet("head"), Text.t("Waypoints"), Vector2(head[0], head[1]), 24, UiStyle.INK, true)
	list = WaypointList.new(self)
	side_column.add_child(list)
	list.fill()
	legend = MapLegend.new()
	side_column.add_child(legend.framed(art))
	pin = art.stamp(sheet("pin"), "shared/pin", [0, 0])


## « Map 1 / 15 » at the page's outer corner, a pen's arrow either side: always
## in the one place, so a click on one goes on turning.
func _add_pager() -> void:
	pager = sheet("pager")
	var at: Array = art.marks["count"]
	counter = Book.ink("", 22 if GameState.settings.large_text else 20, UiStyle.FADED)
	pager.add_child(counter)
	for side: int in [-1, 1]:
		var mark := [at[0] + side * art.marks["turn"], at[1]]
		art.stamp(pager, "map/turn_back" if side < 0 else "map/turn_on", mark)
		var room := Control.new()
		room.position = Book.at(mark) - Vector2.ONE * 24.0
		room.size = Vector2.ONE * 48.0
		UiStyle.clicks(room, _turn.bind(side))
		pager.add_child(room)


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

## The list and the map agree on the choice: the pen loops its row, and the
## map turns to the page it's on, ringed and named there; the title, the
## legend and the keys follow the page.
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
	goal.visible = painting.titled()
	goal.position = Vector2(Layout.words_width(title) + 10.0, roundf((title.get_minimum_size().y - MapLegend.Swatch.SIDE) / 2.0))
	for slate in slates.get_children():
		slate.free()
	for item_id in Wants.on_map(page, GameState):
		var slate := TextureRect.new()
		slate.texture = Slate.tag(item_id)
		slate.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		slate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		slate.custom_minimum_size = slate.texture.get_size() * MapNames.SLATE_PX
		slates.add_child(slate)
	slates.position = Vector2(goal.position.x + (MapLegend.Swatch.SIDE + 10.0 if goal.visible else 0.0), 2.0)
	pager.visible = pages.size() > 1
	# "Map" before it: alone beside a dungeon's name it read as its floor.
	counter.text = Text.t("Map %d / %d") % [pages.find(page) + 1, pages.size()]
	var middle: Array = art.marks["count"]
	counter.position = (Book.at(middle) - Vector2(Layout.words_width(counter), counter.get_minimum_size().y) / 2.0).round()
	# The legend's marks are the page's: a choice on it (W or S) keeps them.
	if _legend_for != page:
		_legend_for = page
		legend.fill(painting)
	_set_footer()


## The thread from the chosen waypoint to its row, `to` in the book's canvas
## pixels: none while none is chosen, or its row is out of sight.
func tie(to: Vector2, out := 1.0) -> void:
	thread.visible = selected >= 0 and to != Vector2.INF
	pin.visible = thread.visible
	if not thread.visible:
		return
	var flag := painting.position + painting.flag_at(usable[selected])
	thread.from = ((flag + (to - flag).normalized() * painting.ring_reach(0)) / Book.PX).floor()
	thread.to = (to / Book.PX).floor()
	thread.out = out
	pin.position = (thread.to - Vector2(2, 2)) * Book.PX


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
	var line := "{key:map} / Esc  close"
	if selected >= 0:
		line = ("{key:interact}  travel      " if Controls.pad or Touch.enabled() else "{key:interact}  travel, or click again      ") + line
	if pages.size() > 1:
		line = "{key:move_left}/{key:move_right}  maps      " + line
	say_keys(("{key:move_up}/{key:move_down}  scroll      " if usable.is_empty() else "{key:move_up}/{key:move_down}  choose      ") + line)


func _hands_changed() -> void:
	_set_footer()
