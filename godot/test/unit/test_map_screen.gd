extends GutTest
## The map screen's waypoint list (PIX-241), driven as a player would: the
## arrows, the pad's D-pad and A, pointing and clicking. The choice is what
## the map shows - a waypoint elsewhere turns the page to its map - and what
## E or a click travels to. A stand-in world: GUT doesn't load world.gd.


var _discovered := {}
var _settlers: Array[String] = []
var _worlds: Array[Node] = []


class StandIn extends "res://test/bare_world.gd":
	var went := {}

	func _init() -> void:
		player_cell = Vector2i(40, 30)
		departure = Leaving.new()
		departure.world = self

	func load_map(map_id: String) -> MapData:
		return MapData.load_by_id(map_id)


## Fast travel, noted and not gone on.
class Leaving extends Departure:
	func travel_to(waypoint: Dictionary) -> void:
		(world as StandIn).went = waypoint


func before_each() -> void:
	Controls.apply({})
	_discovered = GameState.world.discovered.duplicate(true)
	_settlers = GameState.settlement.settlers.duplicate()
	GameState.settlement.settlers.clear()
	# Every waypoint found and nothing else; the square's post still unstaffed.
	GameState.world.discovered = {}
	for waypoint: Dictionary in Interactables.waypoints():
		Discovery.discover_around(GameState.world.discovered, MapData.load_by_id(waypoint["mapId"]), Waypoints.cell(waypoint))


func after_each() -> void:
	GameState.world.discovered = _discovered
	GameState.settlement.settlers.assign(_settlers)
	Controls.pad = false
	# The world goes with its screen, as in the game; what the screen let go
	# of goes at the frame's end.
	for world in _worlds:
		if is_instance_valid(world):
			world.queue_free()
	_worlds.clear()
	await wait_process_frames(2)
	get_tree().paused = false


func _open(map_id: String) -> Array:
	var world := StandIn.new()
	world.map = MapData.load_by_id(map_id)
	add_child(world)
	_worlds.append(world)
	return [_open_on(world), world]


## A map screen on `world`: screens stand on the world, as WorldScreens.open_screen
## puts them.
func _open_on(world: World) -> MapScreen:
	var screen := MapScreen.new()
	screen.world = world
	world.add_child(screen)
	return screen


## The City's board on `world` (its notices up without the relics), its
## first notice's « where » asked: that notice.
func _ask_where(world: World) -> Dictionary:
	var tier := GameState.settlement.town_tier
	GameState.settlement.town_tier = 4
	var board := BountyScreen.new()
	world.add_child(board)
	GameState.settlement.town_tier = tier
	assert_false(board.rows.is_empty(), "a notice up")
	(board.rows[0]["action"] as Callable).call()
	var entry := Hunts.named(String(board.rows[0]["named"]))
	board.close()
	return entry


func _key(screen: Node, keycode: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.keycode = keycode
	event.pressed = true
	screen._unhandled_input(event)


func _pad(screen: Node, button: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = true
	screen._unhandled_input(event)


func _click(card: Control) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	for down: bool in [true, false]:
		event.pressed = down
		card.gui_input.emit(event)


func _staffed_card(screen: Node, index: int) -> Control:
	return screen.list.cards.filter(func(entry: Dictionary) -> bool: return entry["usable"])[index]["card"]


func test_in_town_the_map_opens_on_the_town_and_choosing_turns_the_page() -> void:
	var opened := _open("town")
	var screen: Node = opened[0]
	assert_eq(screen.destination_id(), "", "every waypoint is out on the Ashenreach: none chosen yet")
	assert_eq(screen.painting.map.id, "town", "the map opens on where you are")
	assert_null(screen.painting.tag, "nothing named")
	_key(screen, KEY_S)
	assert_eq(screen.destination_id(), "town_gate", "down takes the first")
	assert_eq(screen.painting.map.id, "overworld", "the page turns to where it leads")
	assert_eq(screen.title.text, Catalog.place_name("overworld"))
	assert_not_null(screen.painting.tag, "named on the map")
	assert_false(screen.painting.home, "the hero's mark stays on their own page")
	_key(screen, KEY_S)
	assert_eq(screen.destination_id(), "mountain_gate", "the ring moves with the choice")
	_key(screen, KEY_W)
	_key(screen, KEY_W)
	assert_eq(screen.destination_id(), "greyhold_keep", "up from the first wraps to the last, under the list's last place")
	assert_eq(screen.painting.map.id, "overworld", "on the Reach's page (PIX-269)")
	assert_true(screen.painting.holds("greyhold"), "Greyhold drawn on it")
	assert_eq(screen.title.text, Catalog.place_name("overworld"))
	screen.close()


## A room drew a scrap of floor on a bare page: from inside one the map opens on
## the place its door gives on, the hero's pin at that door.
func test_in_a_room_the_map_opens_on_the_place_outside() -> void:
	var opened := _open("town_inn")
	var screen: MapScreen = opened[0]
	assert_eq([screen.painting.map.id, screen.title.text], ["town", Catalog.place_name("town")])
	assert_true(screen.painting.home, "the hero is on it")
	assert_eq(screen.painting.places.hero_cell() - screen.painting.at_of("town"), Vector2i(50, 12), "at the inn's door")
	assert_false("town_inn" in screen.pages, "the room is no page")
	assert_false(screen.painting.sees_folk(), "its people are not on the village's streets")
	screen.close()


## PIX-639: the board said « Its lair is marked on your map », and M opened
## on the village, the lair a page away: its « where » opens the map on it.
func test_the_boards_where_opens_the_map_on_the_lairs_page() -> void:
	var opened := _open("town")
	var world: World = opened[1]
	(opened[0] as MapScreen).close()
	var entry := _ask_where(world)
	var screen := _open_on(world)
	assert_eq(screen.painting.map.id, Atlas.page_of(entry["mapId"]), "%s's page" % entry["name"])
	screen.close()
	screen = _open_on(world)
	assert_eq(screen.painting.map.id, "town", "once: then where the hero stands")
	screen.close()


## PIX-639's review: the « where » was kept until the map next opened, so
## M after a walk to Saltmere, or with another save loaded, turned to the
## lair. It holds on the map it was read on alone: any map since, the town
## come to again or loaded with a save, is loaded anew.
func test_the_boards_where_holds_only_on_the_map_it_was_read_on() -> void:
	var opened := _open("town")
	var world: World = opened[1]
	(opened[0] as MapScreen).close()
	_ask_where(world)
	world.map = MapData.load_by_id("town")
	var screen := _open_on(world)
	assert_eq(screen.painting.map.id, "town", "the town come to again: where the hero stands")
	screen.close()
	_ask_where(world)
	screen = _open("town")[0]
	assert_eq(screen.painting.map.id, "town", "another world, as a save loaded: where the hero stands")
	screen.close()
	assert_true(MapScreen.asked.is_empty(), "and the « where » goes with that opening")


func test_e_shows_the_first_before_it_travels() -> void:
	var opened := _open("town")
	var screen: Node = opened[0]
	var world: StandIn = opened[1]
	_key(screen, KEY_E)
	assert_eq(screen.destination_id(), "town_gate", "E with nothing chosen chooses")
	assert_true(world.went.is_empty(), "and goes nowhere yet")
	_key(screen, KEY_E)
	assert_eq(world.went.get("id", ""), "town_gate", "the second E travels to what the map shows")


func test_on_the_ashenreach_the_first_waypoint_is_chosen_as_before() -> void:
	var opened := _open("overworld")
	var screen: Node = opened[0]
	assert_eq(screen.destination_id(), "town_gate")
	assert_true(screen.painting.home, "its own page, the hero on it")
	screen.close()


func test_the_pad_chooses_and_a_travels() -> void:
	var opened := _open("overworld")
	var screen: Node = opened[0]
	var world: StandIn = opened[1]
	Controls.pad = true
	_pad(screen, JOY_BUTTON_DPAD_DOWN)
	_pad(screen, JOY_BUTTON_DPAD_DOWN)
	assert_eq(screen.destination_id(), "deepwood_pass")
	_pad(screen, JOY_BUTTON_DPAD_UP)
	assert_eq(screen.destination_id(), "mountain_gate")
	assert_true(screen.footer.find_children("*", "Label", true, false).any(func(word: Label) -> bool: return word.text == "travel"), "nothing to click with")
	_pad(screen, JOY_BUTTON_A)
	assert_eq(world.went.get("id", ""), "mountain_gate")


func test_a_click_chooses_and_a_second_travels() -> void:
	var opened := _open("overworld")
	var screen: Node = opened[0]
	var world: StandIn = opened[1]
	var mirefen := _staffed_card(screen, 3)
	var move := InputEventMouseMotion.new()
	move.relative = Vector2(2, 0)
	mirefen.gui_input.emit(move)
	assert_ne(screen.destination_id(), "mirefen_pass", "pointing at a card changes nothing")
	_click(mirefen)
	assert_eq(screen.destination_id(), "mirefen_pass", "a click chooses it")
	var tag: Control = screen.painting.tag
	assert_true(Rect2(Vector2.ZERO, screen.painting.custom_minimum_size).encloses(Rect2(tag.position, tag.size)), "its tag kept on the map at the edge")
	_click(_staffed_card(screen, 1))
	assert_eq(screen.destination_id(), "mountain_gate", "one on another card chooses that")
	assert_true(world.went.is_empty())
	_click(_staffed_card(screen, 1))
	assert_eq(world.went.get("id", ""), "mountain_gate", "a second travels")


## The card a page opened on is lit already: the first click on it still goes
## nowhere (the player's was taken out of a cave by it).
func test_the_first_click_on_the_card_already_lit_goes_nowhere() -> void:
	var opened := _open("overworld")
	var screen: MapScreen = opened[0]
	var world: StandIn = opened[1]
	assert_eq(screen.selected, 0)
	_click(_staffed_card(screen, 0))
	assert_true(world.went.is_empty())
	_key(screen, KEY_E)
	assert_eq(world.went.get("id", ""), "town_gate", "E goes")


func test_a_flag_on_the_page_answers_as_its_card_does() -> void:
	var opened := _open("overworld")
	var screen: MapScreen = opened[0]
	var world: StandIn = opened[1]
	for entry: Dictionary in screen.painting.places.waypoints():
		if entry["waypoint"]["id"] == "mirefen_pass":
			for down: bool in [true, false, true, false]:
				assert_true(world.went.is_empty(), "the first click only chooses")
				var click := InputEventMouseButton.new()
				click.button_index = MOUSE_BUTTON_LEFT
				click.pressed = down
				click.position = screen.painting._center(entry["cell"]) + Vector2(6, -5)
				screen.painting.gui_input.emit(click)
	assert_eq(world.went.get("id", ""), "mirefen_pass", "the second travels")


## A left click where a player would point, through all that lies over it.
func _point(at: Vector2) -> void:
	for down: bool in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = down
		click.position = at
		click.global_position = at
		get_viewport().push_input(click, true)


func test_the_mouse_reaches_the_arrows_the_rows_and_the_flags() -> void:
	var motion: bool = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = true
	var screen: MapScreen = _open("overworld")[0]
	# Over GUT's own window, which would take the clicks on the right-hand page.
	screen.layer = 1000
	await wait_process_frames(3)
	var count: Array = screen.art.marks["count"]
	var turn: int = screen.art.marks["turn"]
	var first := screen.page
	_point(Book.at([count[0] + turn, count[1]]))
	assert_ne(screen.page, first, "the arrow on")
	_point(Book.at([count[0] - turn, count[1]]))
	assert_eq(screen.page, first, "and the arrow back")
	await wait_process_frames(3)
	_point(_staffed_card(screen, 1).get_global_rect().get_center())
	assert_eq(screen.selected, 1, "a row in the list")
	await wait_process_frames(3)
	_point(screen.painting.global_position + screen.painting.flag_at(screen.usable[2]))
	assert_eq(screen.selected, 2, "a flag on the land")
	GameState.settings.reduce_motion = motion


func test_a_page_next_to_blank_says_how_it_fills() -> void:
	GameState.world.discovered = {}
	var screen: MapScreen = _open("town")[0]
	assert_true(screen.blank.visible, "a first day's page")
	screen.close()
	GameState.world.discovered = {}
	for waypoint: Dictionary in Interactables.waypoints():
		Discovery.discover_around(GameState.world.discovered, MapData.load_by_id(waypoint["mapId"]), Waypoints.cell(waypoint))
	screen = _open("overworld")[0]
	assert_false(screen.blank.visible, "the Reach's page names its places: nothing written over them")
	screen.close()
	Atlas.walk_all(GameState.world.discovered)
	screen = _open("town")[0]
	assert_false(screen.blank.visible, "walked, its roads speak for themselves")
	screen.close()


func test_a_list_that_goes_on_says_so() -> void:
	var screen: MapScreen = _open("overworld")[0]
	await wait_process_frames(3)
	assert_eq(screen.list._more.map(func(mark: Control) -> bool: return mark.visible), [false, true], "more under it")
	for step in 40:
		screen.list._on_list_scrolled(screen.list._top + 1.0)
	assert_eq(screen.list._more.map(func(mark: Control) -> bool: return mark.visible), [true, false], "at its end, more above")


func test_an_unstaffed_post_is_never_chosen() -> void:
	var opened := _open("town")
	var screen: Node = opened[0]
	assert_eq(screen.usable.size(), Interactables.waypoints().size() - 1, "the square waits on its keeper")
	assert_eq(screen.list.cards.size(), Interactables.waypoints().size(), "but it's listed, greyed")
	assert_false(screen.usable.any(func(waypoint: Dictionary) -> bool: return waypoint["id"] == "town_square"))
	screen.close()


func test_with_its_keeper_the_square_is_chosen_in_town() -> void:
	GameState.settlement.settlers.append("settler_wren")
	var opened := _open("town")
	var screen: Node = opened[0]
	assert_eq(screen.destination_id(), "town_square", "the waypoint where you are")
	assert_true(screen.painting.home)
	screen.close()


## The words under a card's name.
func _note(card: Control) -> String:
	var lines: Node = card.get_child(0)
	return (lines.get_child(1) as Label).text if lines.get_child_count() > 1 else ""


func test_every_map_found_is_a_page_and_each_is_drawn() -> void:
	# The caves found too: each a page of its own.
	for cave: String in ["seacave", "cellars"]:
		Discovery.discover_around(GameState.world.discovered, MapData.load_by_id(cave), MapData.load_by_id(cave).spawn)
	var opened := _open("town")
	var screen: Node = opened[0]
	var found: Array[String] = ["overworld", "town", "seacave", "cellars"]
	assert_eq(screen.pages, found, "the Reach's page, then the village and the caves, in the world's order")
	var drawn := {}
	for turn in found.size():
		var page: String = screen.page_id()
		var painting: Control = screen.painting
		assert_eq(painting.map.id, page, "the page turned to is the one drawn")
		assert_eq(screen.title.text, Catalog.place_name(page), "and named")
		assert_eq(painting.custom_minimum_size, MapScreen.MAP_BOX, "%s fills the frame" % page)
		var on: Dictionary = painting.sheets[0]
		assert_true(Rect2(Vector2.ZERO, MapScreen.MAP_BOX).encloses(Rect2(on["at"] * painting.tile_px, on["map"].size * painting.tile_px)), "%s drawn whole" % page)
		assert_between(painting.tile_px, {Atlas.REACH: 3.0, "town": MapGround.CLOSE}.get(page, 7.0), float(Atlas.MAX_TILE), "%s at a size to read" % page)
		assert_lt(painting._seen.count(0), painting._seen.size(), "%s: what's been seen of it drawn" % page)
		drawn[page] = true
		_key(screen, KEY_D)
	assert_eq(drawn.size(), found.size(), "every page drawn")
	assert_eq(screen.page_id(), "town", "and round to where the hero stands")
	screen.close()


func test_turning_the_page_chooses_the_first_waypoint_there() -> void:
	var opened := _open("town")
	var screen: Node = opened[0]
	assert_eq(screen.page_id(), "town")
	_key(screen, KEY_D)
	assert_eq(screen.page_id(), "overworld", "round to the Reach's page")
	assert_eq(screen.destination_id(), "town_gate", "its first waypoint chosen")
	assert_not_null(screen.painting.tag, "named on its page")
	_key(screen, KEY_A)
	assert_eq(screen.page_id(), "town")
	assert_eq(screen.destination_id(), "", "none open in town: none chosen")
	screen.close()


func test_the_reach_and_its_regions_are_one_page() -> void:
	Atlas.walk_all(GameState.world.discovered)
	var opened := _open("saltmere")
	var screen: Node = opened[0]
	var world: StandIn = opened[1]
	var painting: Control = screen.painting
	assert_eq(screen.page_id(), "overworld", "Saltmere opens the Reach's page")
	assert_eq(screen.title.text, Catalog.place_name("overworld"))
	assert_eq(screen.destination_id(), "saltmere_hamlet", "on the waypoint where the hero is")
	assert_eq(painting.sheets.size(), ReachPlane.maps().size() - 1, "the Ashenreach and its six regions")
	var village: Dictionary = painting.village
	for sheet: Dictionary in painting.sheets:
		var map: MapData = sheet["map"]
		var at: Vector2i = sheet["at"]
		assert_eq(at - painting.at_of("overworld"), ReachPlane.origin(map.id), "%s at its place in the plane" % map.id)
		var wrong := 0
		for cell: Vector2i in map.grid:
			if not village.has(cell + at) and not (_seen(painting, cell + at) and _wash(painting, cell + at).to_rgba32() == MapGround.wash_of(map.grid[cell], map.regions.get(cell, "")).to_rgba32()):
				wrong += 1
		assert_eq(wrong, 0, "every cell of %s drawn where it lies on the page" % map.id)
	# The hero's mark and the marks on the maps, each at its map's offset.
	assert_true(painting.home, "the hero is on this page")
	assert_eq(painting.places.hero_cell(), world.player_cell + painting.at_of("saltmere"))
	assert_eq(painting.places.destination_cell(), Waypoints.cell(screen.usable[screen.selected]) + painting.at_of("saltmere"))
	var on_page: Array = painting.places.waypoints().map(func(entry: Dictionary) -> String: return entry["waypoint"]["id"])
	for waypoint: Dictionary in Interactables.waypoints():
		assert_eq(waypoint["id"] in on_page, ReachPlane.holds(waypoint["mapId"]), "%s on the page if its map is" % waypoint["id"])
	screen.close()


func test_fast_travel_from_the_reachs_page_lands_where_it_did() -> void:
	var opened := _open("overworld")
	var screen: Node = opened[0]
	var world: StandIn = opened[1]
	for id: String in ["saltmere_hamlet", "greyhold_keep"]:
		screen.show_waypoint(id)
		assert_eq(screen.destination_id(), id)
		assert_eq(screen.page_id(), "overworld", "%s chosen on the same page: no page turned" % id)
	var keep: Dictionary = screen.usable[screen.selected]
	_key(screen, KEY_E)
	assert_eq(world.went.get("id", ""), "greyhold_keep", "E travels to the one ringed")
	assert_eq(Waypoints.landing(world.went), Waypoints.landing(keep), "and sets the hero down where it always did")
	assert_eq(world.went["mapId"], "greyhold", "on its own map's cells")


func test_waypoints_not_found_yet_are_listed_greyed_where_they_stand() -> void:
	# A hero who has only seen the town around the hall.
	GameState.world.discovered = {}
	Discovery.discover_around(GameState.world.discovered, MapData.load_by_id("town"), Vector2i(40, 22))
	var opened := _open("town")
	var screen: Node = opened[0]
	assert_eq(screen.list.cards.size(), Interactables.waypoints().size(), "every waypoint listed")
	assert_true(screen.usable.is_empty(), "none of them open yet")
	assert_eq(screen.pages, ["town"] as Array[String], "the town the only map found")
	assert_eq(_note(screen.list.cards[0]["card"]), Text.t("Not found yet"), "the gate not found yet")
	assert_true(screen.painting.places.shows_closed(), "the square's post greyed on the town's page")
	var down := InputEventKey.new()
	down.physical_keycode = KEY_S
	down.keycode = KEY_S
	down.pressed = true
	assert_true(screen._command(down).is_valid(), "with nothing to choose, down reads down the list")
	assert_eq(screen.destination_id(), "", "and chooses nothing")
	screen.close()


## Whether the list's window starts on a row's top and ends at a card's foot.
func _whole(screen: MapScreen) -> bool:
	var top := float(screen.list.scroll.scroll_vertical)
	var foot := top + screen.list.scroll.size.y
	var starts := false
	for row: Control in screen.list.scroll.get_child(0).get_children():
		starts = starts or is_equal_approx(row.position.y, top)
	var ends := false
	for entry: Dictionary in screen.list.cards:
		ends = ends or is_equal_approx(entry["card"].position.y + entry["card"].size.y, foot)
	return starts and ends and screen.list.scroll.size.y <= screen.list.size.y


## PIX-590: with nothing charted, in French, the list ended through « Pas
## encore trouvé ». Its window ends on a whole card and starts on a whole
## row, as it opens and at every step down it and back, the keys' or the
## chosen card's.
func test_the_list_starts_and_ends_on_whole_rows() -> void:
	Text.apply("fr")
	var all_found: Dictionary = GameState.world.discovered
	GameState.world.discovered = {}
	Discovery.discover_around(GameState.world.discovered, MapData.load_by_id("town"), Vector2i(40, 22))
	for found: Dictionary in [GameState.world.discovered, all_found]:
		GameState.world.discovered = found
		var screen: MapScreen = _open("town")[0]
		await wait_process_frames(3)
		assert_true(_whole(screen), "as it opens")
		assert_gt(screen.list.scroll.size.y, screen.list.size.y - 120.0, "and the room is used")
		var seen := {}
		for key: Key in [KEY_S, KEY_S, KEY_S, KEY_S, KEY_S, KEY_S, KEY_S, KEY_S, KEY_S, KEY_S, KEY_S, KEY_S, KEY_W, KEY_W, KEY_W]:
			_key(screen, key)
			await wait_process_frames(3)
			seen[screen.list.scroll.scroll_vertical] = true
			assert_true(_whole(screen), "after %s, from %d" % [OS.get_keycode_string(key), screen.list.scroll.scroll_vertical])
		assert_gt(seen.size(), 2, "the list moved")
		screen.close()
		await wait_process_frames(2)
	Text.apply("en")


func test_the_list_and_the_tag_name_where_you_land_alike() -> void:
	var opened := _open("overworld")
	var screen: Node = opened[0]
	_key(screen, KEY_S)
	assert_eq(screen.destination_id(), "mountain_gate")
	var card: Control = _staffed_card(screen, screen.selected)
	var tag_lines: Node = screen.painting.tag.get_child(0)
	assert_eq(_note(card), Atlas.region_title("ash"), "the card says where you land, not the Ashenreach again")
	assert_eq((tag_lines.get_child(1) as Label).text, _note(card), "and the tag says the same")
	assert_eq(screen.list.cards[0]["heading"].text, Catalog.place_name("overworld"), "the place heads its waypoints")
	# On a map that is one region, the place is the region: said once.
	_key(screen, KEY_W)
	_key(screen, KEY_W)
	assert_eq(screen.destination_id(), "greyhold_keep")
	assert_eq(_note(_staffed_card(screen, screen.selected)), "", "not Greyhold under Greyhold")
	assert_eq(screen.painting.tag.get_child(0).get_child_count(), 1, "nor on its tag")
	screen.close()


func test_the_ashenreach_draws_the_village_in_its_walls() -> void:
	var opened := _open("overworld")
	var screen: Node = opened[0]
	var village: Dictionary = screen.painting.village
	# In the page's cells: the regions found lie round the Ashenreach.
	var at: Vector2i = screen.painting.at_of("overworld")
	assert_eq(village.get(Vector2i(48, 42) + at, ""), "door", "its gate where the road comes in")
	assert_eq(village.get(Vector2i(36, 42) + at, ""), "wall", "its rampart")
	assert_true(village.values().any(func(tile: String) -> bool: return tile.begins_with("roof")), "its houses")
	assert_true(village.values().has("path"), "its streets")
	assert_true(_seen(screen.painting, Vector2i(50, 50) + at), "drawn though only the road to its gate was walked")
	assert_eq(_wash(screen.painting, Vector2i(50, 50) + at).to_rgba32(), MapGround.wash_of(village[Vector2i(50, 50) + at], "").to_rgba32(), "in its own ground's colour")
	screen.close()


## PIX-403: the Reach's page painted from its ground - the grass, the sea,
## the snow and the Ash each in their own colours, the woods darker than the
## grass - and every name on it clear of the others and of every mark, in
## English and in French.
func test_the_reach_is_painted_from_its_ground_and_its_names_are_clear() -> void:
	Atlas.walk_all(GameState.world.discovered)
	for lang: String in ["en", "fr"]:
		Text.apply(lang)
		var opened := _open("overworld")
		var screen: Node = opened[0]
		var painting: Control = screen.painting
		assert_eq(painting._sheet.size, Vector2i(MapScreen.MAP_BOX) + Vector2i.ONE * MapGround.RIM * 2, "the page painted whole, its rim round it")
		var tone := {}
		for sheet: Dictionary in painting.sheets:
			for cell: Vector2i in sheet["map"].grid:
				var tile: String = sheet["map"].grid[cell]
				if tile in ["grass", "forest", "sea", "snow", "ash"] and not tone.has(tile) and not painting.village.has(cell + sheet["at"]):
					tone[tile] = _wash(painting, cell + sheet["at"])
		assert_eq(tone.size(), 5, "grass, woods, sea, snow and the Ash all on the page")
		assert_gt(tone["snow"].get_luminance(), tone["grass"].get_luminance() + 0.15, "the snow white over the grass")
		assert_lt(tone["forest"].get_luminance(), tone["grass"].get_luminance(), "the woods darker")
		assert_gt(tone["sea"].b, tone["sea"].g, "the sea blue")
		assert_lt(tone["ash"].s, tone["grass"].s, "the Ash grey beside the grass")
		var labels: Array[Rect2] = painting.names.label_boxes()
		var marks: Array[Rect2] = painting.mark_boxes()
		assert_gt(labels.size(), 8, "%s: the regions and the ways named" % lang)
		for i in labels.size():
			assert_true(Rect2(Vector2.ZERO, painting.custom_minimum_size).encloses(labels[i]), "%s: %s on the page" % [lang, painting.names._labels[i]["text"]])
			for j in range(i + 1, labels.size()):
				assert_false(labels[i].intersects(labels[j]), "%s: %s clear of %s" % [lang, painting.names._labels[i]["text"], painting.names._labels[j]["text"]])
			for mark: Rect2 in marks:
				assert_false(labels[i].intersects(mark), "%s: %s clear of the mark at %s" % [lang, painting.names._labels[i]["text"], mark.get_center()])
		screen.close()
		await wait_process_frames(1)
	Text.apply("en")


## The region names the Reach's page may still leave off, by the map the
## hero stands on (PIX-403): a name goes on its own ground or not at all,
## never over another region's (PIX-670), and the maps' own names yield to
## the ways' and the wild regions'. PIX-670, Tom's call, a larger page: at
## 3 px a cell the forest's room between the village's block and the
## Deepwood's ground was too narrow for its name's longest word at the
## house's 20 px, 106 px (« Whispering ») or 116 (« murmurante »); at 3.7
## (MAP_BOX) it is 118 to the ridge's far side. Still off: the English
## valley's own name from the Blackiron, whose strip holds the Shafts'
## door's name and the Miners' Camp.
const CROWDED := {
	"blackiron": ["The Blackiron Valley"],
}


## PIX-403: every region's name on the Reach's page is placed wherever on
## it the hero stands (the middle of each of its maps), in English and in
## French: a long name on a narrow region goes on two lines inside it.
func test_every_region_is_named_wherever_the_hero_stands() -> void:
	Atlas.walk_all(GameState.world.discovered)
	var ids: Array = Atlas.sheets("overworld", GameState.world.discovered, "overworld").map(func(sheet: Dictionary) -> String: return sheet["id"])
	assert_gt(ids.size(), 4, "the Reach's maps")
	for lang: String in ["en", "fr"]:
		Text.apply(lang)
		for id: String in ids:
			var world := StandIn.new()
			world.map = MapData.load_by_id(id)
			world.player_cell = world.map.size / 2
			add_child(world)
			_worlds.append(world)
			var screen: Node = MapScreen.new()
			screen.world = world
			world.add_child(screen)
			var painting: Control = screen.painting
			var placed: Array = painting.names._labels.map(func(label: Dictionary) -> String: return label["text"])
			# The chosen waypoint's tag names the region it sets you down in.
			if painting.tag != null:
				placed.append(Waypoints.region_name(painting.destination, MapData.load_by_id(painting.destination["mapId"])))
			var maps := {}
			for named: Dictionary in Atlas.page_labels(painting.on_page(), GameState.world.discovered):
				maps[named["text"]] = maps.get(named["text"], []) + [painting.names._sheet_box(Vector2i(named["at"].floor()))]
				if not named["way"] and not named["text"] in CROWDED.get(id, []):
					assert_has(placed, named["text"], "%s, the hero in %s: %s named" % [lang, id, named["text"]])
			# Each name mostly over the map it names, never on the next one's
			# ground (« Le col de la Porte-Givre » on Greyhold's grass).
			var plates: Array[Rect2] = painting.names.label_boxes()
			for i in plates.size():
				var text: String = painting.names._labels[i]["text"]
				var over: bool = maps.get(text, []).any(func(box: Rect2) -> bool: return box.has_point(plates[i].get_center()) or plates[i].intersection(box).get_area() * 2.0 >= plates[i].get_area())
				# A way's may stand on its map's ridge, clear of the landmark it names.
				var next: bool = maps.keys().any(func(other: String) -> bool: return other != text and maps[other].any(func(box: Rect2) -> bool: return not maps.get(text, []).has(box) and box.has_point(plates[i].get_center())))
				assert_true(over or not maps.has(text) or (painting.names._labels[i]["way"] and not next), "%s, the hero in %s: %s over its own map" % [lang, id, text])
				if id == "greyhold" and text == Catalog.place_name("cellars"):
					for sight: Rect2 in painting.chart.sights:
						assert_false(sight.intersects(plates[i]), "%s: the keep's towers clear of its cellars' name" % lang)
			screen.close()
			await wait_process_frames(1)
	Text.apply("en")


## PIX-662: charted, from the village, « Le Marais englouti » was written
## east of it on the forest's side (« The Ash Fields » in English), and
## « Pixelheim » on the marsh: a wild region's name slid anywhere on its
## map. Every region's name a page writes lies over its own ground - a wild
## region's over that region's cells, a map's on the Reach's page over that
## map - on every page, walked or charted, from the village and from the
## Reach, in English and in French. From the village the Reach's page names
## the Ashenreach's regions (theirs alone counted: the maps' names passed a
## page naming none), charted the marsh.
## PIX-670: « The Ash Fields » hung a third over the Blackiron Valley, by
## the 'mostly' rule: no plate lies over another region's ground, a cell of
## it.
func test_every_region_name_lies_over_its_own_ground() -> void:
	var walked: Dictionary = GameState.world.discovered
	var charted := {}
	Atlas.walk_all(charted)
	# A fresh hero too, nothing found: the ticket's uncharted page.
	for discovered: Dictionary in [walked, charted, {}]:
		var charting := is_same(discovered, charted)
		GameState.world.discovered = discovered
		for lang: String in ["en", "fr"]:
			Text.apply(lang)
			for from: String in ["town", "overworld"]:
				var screen: MapScreen = _open(from)[0]
				for turn in screen.pages.size():
					var painting := screen.painting
					var wild := {}
					var ground := _grounds(painting, wild)
					var named := 0
					var plates := painting.names.label_boxes()
					for i in plates.size():
						var label := painting.names._labels[i]
						var text: String = label["text"]
						if label["way"] or not ground.has(text):
							continue
						named += int(wild.has(text))
						var middle := Vector2i(((label["at"] + label["size"] / 2.0) / painting.tile_px).floor())
						assert_true(ground[text].has(middle), "%s, from %s, on %s's page: %s over its own ground" % [lang, from, screen.page, text])
						assert_eq(_others_under(plates[i], text, ground, painting.tile_px), [], "%s, from %s, on %s's page: %s over no other's ground" % [lang, from, screen.page, text])
					if screen.page == Atlas.REACH and from == "town":
						assert_gt(named, 0, "%s: the Ashenreach's regions named" % lang)
						# The ticket's page: the marsh named, west of the village.
						if charting:
							assert_has(painting.names.written(), "Le Marais englouti" if lang == "fr" else "The Sunken Marsh")
					_key(screen, KEY_D)
				screen.close()
				await wait_process_frames(1)
	Text.apply("en")


## PIX-689: from the Ashenreach at 48,27, French, « Pixelheim » (the
## village's gate, a way) stood on the Sunken Marsh's ground west of the
## village: by its door the gate's marks, the hero's and the chosen tag left
## it no room. The tag of the waypoint on its door, « Porte de Pixelheim »,
## says it already: the page leaves it to the tag. Charted, in English and
## in French.
func test_the_gates_tag_says_the_villages_name() -> void:
	Atlas.walk_all(GameState.world.discovered)
	for lang: String in ["en", "fr"]:
		Text.apply(lang)
		var world := StandIn.new()
		world.map = MapData.load_by_id("overworld")
		world.player_cell = Vector2i(48, 27)
		add_child(world)
		_worlds.append(world)
		var screen := _open_on(world)
		await wait_process_frames(1)
		var painting := screen.painting
		assert_eq(screen.destination_id(), "town_gate", "%s: the gate chosen first" % lang)
		assert_does_not_have(painting.names.written(), "Pixelheim", "%s: the gate's tag says it" % lang)
		assert_true(painting.names.said_by_tag({"text": "Pixelheim", "way": true, "at": Vector2(painting.places.destination_cell()) + Vector2(0.5, 0.5)}))
		screen.close()
		await wait_process_frames(1)
	Text.apply("en")


## The goal's diamond stood on the land alone, and its name was looked for: it
## stands before the name of where the hero is headed, on the page or in the
## chosen waypoint's tag, after the title where no name on the page says it,
## and after the waypoint to travel to for it.
func test_the_place_to_go_to_is_marked_by_its_name() -> void:
	Atlas.walk_all(GameState.world.discovered)
	for row: Array in [["overworld", "mirefen", Vector2i(30, 20), "The Mirefen", "The Mirefen Pass"], ["overworld", "town", Vector2i(24, 33), "Pixelheim", "Pixelheim Gate"], ["overworld", "overworld", Vector2i(12, 40), "The Sunken Marsh", "The Mirefen Pass"], ["town", "town", Vector2i(24, 33), "", ""], ["town", "saltmere", Vector2i(20, 20), "The Ashenreach", "Saltmere Hamlet"]]:
		var world := StandIn.new()
		world.map = MapData.load_by_id(row[0])
		world.hud = Hud.new()
		autofree(world.hud)
		world.hud.next.bearing = {"who": "", "map_id": row[1], "cell": row[2]}
		add_child(world)
		_worlds.append(world)
		var screen := _open_on(world)
		await wait_process_frames(1)
		var names := screen.painting.names
		var marked := names._labels.filter(func(label: Dictionary) -> bool: return label["points"] > 0.0).map(func(label: Dictionary) -> String: return label["text"])
		if screen.painting.tag != null and screen.painting.tag.find_children("*", "Control", true, false).any(func(node: Node) -> bool: return node is MapLegend.Swatch):
			marked.append("tag")
		var by_tag := not names.goal.is_empty() and names.said_by_tag(names.goal)
		assert_eq(marked, [] if row[3] == "" else ["tag"] if by_tag else [row[3]], "%s to %s" % [row[0], row[1]])
		assert_eq(screen.goal.visible, row[3] == "", "%s to %s: the title says it when nothing else does" % [row[0], row[1]])
		var listed := screen.list.cards.filter(func(entry: Dictionary) -> bool: return entry["card"].get_child(0).get_child(0).get_child_count() > 0).map(func(entry: Dictionary) -> String: return (entry["card"].get_child(0).get_child(0) as Label).text)
		assert_eq(listed, [] if row[4] == "" else [row[4]], "%s to %s: the waypoint to take" % [row[0], row[1]])
		screen.close()
		await wait_process_frames(1)


## PIX-662's review: a way's name reads as its door's - « La Grotte de
## glace », swept across the Frostgate, lay at its foot by Gunnar's camp,
## 115 px from the observatory, « The Sea Cave » by Saltmere Hamlet. Every
## way's name a page writes lies nearer its own door than any other mark,
## and than any other name (PIX-670's review: « The Frostgate Pass » lay by
## the Ice Cave's door, « Greyhold » by the Cellars'), on every page, walked,
## charted or fresh, in English and in French, opened from the village and
## from each of the Reach's maps.
func test_every_way_name_lies_by_its_own_door() -> void:
	var walked: Dictionary = GameState.world.discovered
	var charted := {}
	Atlas.walk_all(charted)
	var starts: Array = ["town"] + Atlas.sheets("overworld", charted, "overworld").map(func(sheet: Dictionary) -> String: return sheet["id"])
	for discovered: Dictionary in [walked, charted, {}]:
		GameState.world.discovered = discovered
		var state: String = "charted" if is_same(discovered, charted) else ("walked" if is_same(discovered, walked) else "fresh")
		for lang: String in ["en", "fr"]:
			Text.apply(lang)
			for from: String in starts:
				var screen: MapScreen = _open(from)[0]
				for turn in screen.pages.size():
					var painting := screen.painting
					var doors := {}
					for gate: Dictionary in painting.gates:
						doors[Gates.mark(gate["gate"])] = [Vector2(gate["cell"]) + Vector2(0.5, 0.5)]
					for named: Dictionary in Atlas.page_labels(painting.on_page(), GameState.world.discovered):
						if named["way"]:
							doors[named["text"]] = doors.get(named["text"], []) + [named["at"]]
					var marks: Array[Rect2] = painting.mark_boxes()
					var plates := painting.names.label_boxes()
					for i in plates.size():
						var label := painting.names._labels[i]
						if not label["way"]:
							continue
						var middle: Vector2 = label["at"] + label["size"] / 2.0
						var door: Vector2 = doors[label["text"]].map(func(at: Vector2) -> Vector2: return at * painting.tile_px).reduce(func(a: Vector2, b: Vector2) -> Vector2: return a if a.distance_to(middle) <= b.distance_to(middle) else b)
						var own := middle.distance_to(door)
						for mark: Rect2 in marks:
							# The marks on its door aside (its waypoint, the goal's
							# diamond): those the solver's first tries stand past.
							if mark.get_center().distance_to(door) > Atlas.door_gap(painting.mark_px()):
								assert_lt(own, middle.distance_to(mark.get_center()), "%s, %s, from %s, on %s's page: %s nearer its door than the mark at %s" % [lang, state, from, screen.page, label["text"], mark.get_center()])
						# Its plate's edge the nearest to its door of all the names'.
						for j in plates.size():
							if j != i:
								assert_lt(Atlas.edge(door, plates[i]), Atlas.edge(door, plates[j]), "%s, %s, from %s, on %s's page: %s nearer its door than %s" % [lang, state, from, screen.page, label["text"], painting.names._labels[j]["text"]])
					_key(screen, KEY_D)
				screen.close()
				await wait_process_frames(1)
	Text.apply("en")


## PIX-670: charted, from the village, the Reach's page left « The
## Blackiron Shafts » (« Les puits de Fernoir ») unnamed: « The Blackiron
## Valley » lay over its door. Charted, in English and in French, opened from
## the village and from each of the Reach's maps, the page names every
## way's door and every wild region but CROWDED's, each over no other
## region's ground; from the village, the Shafts, the ash, the marsh and the
## forest (PIX-670, the page larger: at 3 px a cell the forest had no room,
## and from Saltmere in French the Hamlet's tag left « La Grotte marine »
## none nearer its door).
func test_the_charted_reach_names_its_doors_and_regions() -> void:
	Atlas.walk_all(GameState.world.discovered)
	var starts: Array = ["town"] + Atlas.sheets("overworld", GameState.world.discovered, "overworld").map(func(sheet: Dictionary) -> String: return sheet["id"])
	for lang: String in ["en", "fr"]:
		Text.apply(lang)
		for from: String in starts:
			var screen: MapScreen = _open(from)[0]
			if screen.page != Atlas.REACH:
				_key(screen, KEY_A)
			assert_eq(screen.page, Atlas.REACH, "from %s, the Reach's page" % from)
			var painting := screen.painting
			var names := painting.names.written()
			for label: Dictionary in Atlas.page_labels(painting.on_page(), GameState.world.discovered):
				# Or said by the chosen waypoint's tag (PIX-689).
				var crowded: bool = label["text"] in CROWDED.get(from, []) or not (label["way"] or label.has("within")) or painting.names.said_by_tag(label)
				if not crowded:
					assert_has(names, label["text"], "%s, from %s" % [lang, from])
			var wild := {}
			var ground := _grounds(painting, wild)
			var plates := painting.names.label_boxes()
			for i in plates.size():
				var text: String = painting.names._labels[i]["text"]
				if not painting.names._labels[i]["way"]:
					assert_eq(_others_under(plates[i], text, ground, painting.tile_px), [], "%s, from %s: %s over no other's ground" % [lang, from, text])
					# PIX-670's review: a word a line is a wild region's alone.
					assert_true(wild.has(text) or painting.names._labels[i]["lines"].size() < 3, "%s, from %s: %s on two lines at most" % [lang, from, text])
			if from == "town":
				for region: String in ["shafts", "ash", "marsh", "forest"]:
					var name := Catalog.place_name(region) if region == "shafts" else Atlas.region_title(region)
					assert_has(names, name, "%s, from the village" % lang)
			screen.close()
			await wait_process_frames(1)
	Text.apply("en")


## PIX-670: every W or S worked the page's ground, its ridge and the names
## it writes out anew, on the web 60-80 ms a press on the charted Reach's
## page from the Blackiron Valley. A choice on the page shown
## keeps its ground and the names it writes, and places them round the new
## tag: after every press down the list, charted, from the village and from
## the Ashenreach, the ground is the one painted and every plate stands
## clear of every mark, the tag's too; a page turned works its own out.
func test_a_choice_keeps_the_ground_and_the_names_clear_of_the_tag() -> void:
	Atlas.walk_all(GameState.world.discovered)
	var turned := 0
	for from: String in ["town", "overworld"]:
		var screen: MapScreen = _open(from)[0]
		var painting := screen.painting
		for press in screen.usable.size():
			var chart := painting.chart
			var page := screen.page
			_key(screen, KEY_S)
			if screen.page != page:
				turned += 1
				assert_false(is_same(painting.chart, chart), "from %s, %s's page its own ground" % [from, screen.page])
				continue
			assert_true(is_same(painting.chart, chart), "from %s, %s chosen: the ground kept" % [from, screen.destination_id()])
			var marks := painting.mark_boxes()
			var plates := painting.names.label_boxes()
			for i in plates.size():
				for mark: Rect2 in marks:
					assert_false(plates[i].intersects(mark), "from %s, %s chosen: %s clear of the mark at %s" % [from, screen.destination_id(), painting.names._labels[i]["text"], mark.get_center()])
		screen.close()
		await wait_process_frames(1)
	assert_gt(turned, 0, "a choice on another page turned it")


## The page of the book round the land (map.json): the title and the pager
## over it, the list and the legend down its side, each clear of the others
## and on the paper, with whole cards in the list, four at least (three in
## Large text). In English and in French, charted, opened from the village and
## from the Ashenreach with a grudge, the week's legend and a quest to mark.
const WHOLE_CARDS := 4
## The open book's paper, canvas px.
const PAPER := Rect2(36, 24, 1212, 612)


func test_the_land_the_list_and_the_legend_keep_clear_of_each_other() -> void:
	Atlas.walk_all(GameState.world.discovered)
	var grudges := GameState.world.grudges.duplicate(true)
	var fall := GameState.world.legend.duplicate()
	GameState.world.legend = {"fell": -1, "slain": "old_biscuit", "next": "old_biscuit"}
	GameState.world.grudges = [{"spawn": "forest_1", "kind": "goblin", "name": "Nigel", "gold": 20}]
	# Where it stands, not where it rises from (UiStyle.enter).
	var motion: bool = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = true
	for how: Array in [["en", "town", false], ["fr", "town", false], ["en", "overworld", false], ["fr", "overworld", false], ["fr", "overworld", true]]:
		Text.apply(how[0])
		GameState.settings.large_text = how[2]
		var world := StandIn.new()
		world.map = MapData.load_by_id(how[1])
		add_child(world)
		_worlds.append(world)
		var sela := Giver.new()
		sela.data = {"id": "innkeeper"}
		sela.position = Vector2(20, 30) * 16.0
		world.add_child(sela)
		var screen := _open_on(world)
		for turn in 2:
			await wait_process_frames(3)
			var at := "%s, on %s's page" % [how, screen.page]
			var frame: Control = screen.legend.get_parent()
			var boxes := {
				"the title": Rect2(screen.title.get_global_rect().position, Vector2(Layout.words_width(screen.title), screen.title.size.y)),
				"the pager": Rect2(screen.counter.get_global_rect()), "the list": screen.list.scroll.get_global_rect(),
				"the legend": frame.get_global_rect(), "the land": Rect2(screen.painting.global_position, MapScreen.MAP_BOX),
			}
			for one: String in boxes:
				assert_true(PAPER.encloses(boxes[one]), "%s: %s on the paper, %s" % [at, one, boxes[one]])
				for other: String in boxes:
					assert_false(one < other and (boxes[one] as Rect2).intersects(boxes[other]), "%s: %s clear of %s" % [at, one, other])
			var edge := frame.get_global_rect()
			for entry: Control in screen.legend.get_children():
				assert_true(edge.encloses(entry.get_global_rect()), "%s: a mark's line in the frame, %s" % [at, entry.get_global_rect()])
			assert_true(_whole(screen), "%s: the list's cards whole" % at)
			var top := float(screen.list.scroll.scroll_vertical)
			var shown := screen.list.cards.filter(func(entry: Dictionary) -> bool: return entry["card"].position.y >= top and entry["card"].position.y + entry["card"].size.y <= top + screen.list.scroll.size.y)
			assert_gte(shown.size(), WHOLE_CARDS - int(how[2]), "%s: cards in the list" % at)
			if screen.page == Atlas.REACH and how[1] == "overworld":
				assert_gt(screen.legend.get_child_count(), 4, "%s: a busy legend" % at)
			_key(screen, KEY_A)
		screen.close()
		await wait_process_frames(1)
	Text.apply("en")
	GameState.settings.large_text = false
	GameState.settings.reduce_motion = motion
	GameState.world.grudges = grudges
	GameState.world.legend = fall


## The red thread runs from the chosen waypoint's flag to its row, and hangs
## nowhere on a page where none is chosen.
func test_the_thread_ties_the_flag_to_its_row() -> void:
	var motion: bool = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = true
	var screen: MapScreen = _open("overworld")[0]
	for turn in screen.usable.size():
		await wait_process_frames(3)
		var card: Rect2 = screen.list._chosen_card()["card"].get_global_rect()
		var flag := screen.painting.position + screen.painting.flag_at(screen.usable[screen.selected])
		assert_true(screen.thread.visible, "tied")
		assert_almost_eq((screen.thread.from * Book.PX).distance_to(flag), screen.painting.ring_reach(0), 5.0, "from the ring")
		assert_true(card.grow(3.0).has_point(screen.thread.to * Book.PX), "to the row")
		_key(screen, KEY_S)
	screen.page = "town"
	screen.selected = -1
	screen._show()
	await wait_process_frames(3)
	assert_false(screen.thread.visible, "none chosen, no thread")
	GameState.settings.reduce_motion = motion


## Each region name `painting`'s page may write -> the page's cells of its
## ground: each wild region's cells, and each map's but the page's own (the
## title names that one). The wild regions' names go in `wild` too.
func _grounds(painting: MapPainting, wild: Dictionary) -> Dictionary:
	var out := {}
	var sheets := painting.on_page()
	for i in sheets.size():
		var map: MapData = sheets[i]["map"]
		var at: Vector2i = sheets[i]["at"]
		if i > 0:
			var cells := {}
			var inside := Rect2i(Vector2i.ZERO, map.size).grow(-MapNames.RIDGE)
			for cell: Vector2i in map.grid:
				cells[cell + at] = inside.has_point(cell)
			out[Catalog.place_name(sheets[i]["id"])] = cells
		if Atlas.names_regions(map):
			for cell: Vector2i in map.regions:
				var name := Atlas.region_title(map.regions[cell], map)
				wild[name] = true
				if not out.has(name):
					out[name] = {}
				out[name][cell + at] = true
	return out


## The names in `ground` (_grounds) other than `text` with a cell under
## `plate` (px), sorted. The ridge that shuts a map in is no other's.
func _others_under(plate: Rect2, text: String, ground: Dictionary, px: float) -> Array:
	var out := []
	for y in range(floori(plate.position.y / px), ceili(plate.end.y / px)):
		for x in range(floori(plate.position.x / px), ceili(plate.end.x / px)):
			for name: String in ground:
				if name != text and name not in out and ground[name].get(Vector2i(x, y), false):
					out.append(name)
	out.sort()
	return out


## PIX-403's review: the page tones a cell by its region as the world does
## (PunyTerrain.toned_as): the Frostgate's rock, pines and snow read as snow
## on the Reach's page and the Mountain Road's rock and ash as ash on its
## own, never the grass's green, the rock darker than the ground it shuts in;
## and the ridge that runs on between the maps and past them is no green.
func test_the_page_tones_each_region_as_the_world_does() -> void:
	Atlas.walk_all(GameState.world.discovered)
	for page: Array in [["overworld", "frostgate", "snow"], ["mountain_road", "mountain_road", "ash"]]:
		var opened := _open(page[0])
		var painting: MapPainting = (opened[0] as MapScreen).painting
		var map := MapData.load_by_id(page[1])
		var at: Vector2i = painting.at_of(page[1])
		var green := []
		var light := {}
		for cell: Vector2i in map.regions:
			var tile := map.tile_at(cell)
			if tile in ["mountain", "forest", page[2]]:
				var wash := _wash(painting, cell + at)
				light[tile] = wash.get_luminance()
				if wash.g > maxf(wash.r, wash.b) + 0.02:
					green.append(tile)
		assert_eq(green, [], "%s's rock, pines and %s, never green" % [page[1], page[2]])
		assert_lt(light["mountain"], light[page[2]], "%s's rock darker than its %s" % [page[1], page[2]])
		for i in range(0, painting.chart.beyond.size(), 3):
			var cell := Vector2i(painting.chart.beyond[i] % painting.cells.x, painting.chart.beyond[i] / painting.cells.x)
			if _wash(painting, cell).g > _wash(painting, cell).b and _wash(painting, cell).g > _wash(painting, cell).r:
				green.append(cell)
		assert_eq(green, [], "%s: the ridges round the maps grey" % page[0])
		(opened[0] as MapScreen).close()
		await wait_process_frames(1)


## What page cell `cell` is washed with, and whether the page shows it.
func _wash(painting: MapPainting, cell: Vector2i) -> Color:
	return painting.chart.washes.get_pixelv(cell)


func _seen(painting: MapPainting, cell: Vector2i) -> bool:
	return painting._seen[cell.y * painting.cells.x + cell.x] == 255


## What the hero has seen since the map last showed it inks itself in, and
## is then whole; nothing moves with Reduce motion, on a game's first look or
## with nothing new.
func test_new_ground_inks_itself_in() -> void:
	var still := GameState.settings.reduce_motion
	var far := Vector2i(16, 45)
	for reduced: bool in [false, true]:
		GameState.settings.reduce_motion = reduced
		MapPainting._shown_in = 0
		var world: World = _open("overworld")[1]
		for look: String in ["first", "again", "since"]:
			if look == "since":
				Discovery.discover_around(GameState.world.discovered, world.map, far)
			var screen := _open_on(world)
			var sheet := screen.painting._sheet
			var inking := sheet._inking != null and sheet._inking.is_valid()
			assert_eq(inking, look == "since" and not reduced, "%s look, motion reduced %s" % [look, reduced])
			if inking:
				assert_ne(sheet.drawing.seen, screen.painting._seen, "what was seen before, first")
				assert_gt(sheet.fresh.seen.count(255), 0, "the new ground coming up")
				sheet._inking.custom_step(sheet.INKING * 2.0)
			assert_eq(sheet.drawing.seen, screen.painting._seen, "%s look: then the whole" % look)
			screen.close()
		GameState.world.discovered["overworld"].erase(far)
	GameState.settings.reduce_motion = still


## PIX-571: the legend's mark for Old Hessa names her shrine ("Forgetting"
## said a verb, with nothing to explain it).
func test_the_legend_names_hessas_shrine() -> void:
	var opened := _open("town")
	await wait_process_frames(2)
	var screen: MapScreen = opened[0]
	var words: Array = screen.legend.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	assert_has(words, "Hessa's shrine")
	assert_does_not_have(words, "Forgetting")


## PIX-658: the grudge's lair was one more plain Lair square among the
## hunts'. It is framed in its own colour and named in the legend, and round
## the legend's gold when both keep one pack (a fall to Old Biscuit's goblins).
func test_the_grudges_lair_is_framed_apart_and_named() -> void:
	var grudges := GameState.world.grudges.duplicate(true)
	var fall := GameState.world.legend.duplicate()
	GameState.world.legend = {"fell": -1, "slain": "old_biscuit", "next": "old_biscuit"}
	for spawn: String in ["forest_1", "forest_2"]:
		GameState.world.grudges = [{"spawn": spawn, "kind": "goblin", "name": "Nigel", "gold": 20}]
		var opened := _open("overworld")
		await wait_process_frames(2)
		var screen: MapScreen = opened[0]
		var painting := screen.painting
		var shared := spawn == "forest_2"
		assert_does_not_have(painting.places.lairs(), painting.places.grudge_lair(), "%s: not a plain lair" % spawn)
		assert_eq(painting.places.grudge_lair() == painting.places.legend_lair(), shared, "%s: the legend's pack" % spawn)
		var frames: Array = painting.places.framed_lairs().map(func(framed: Dictionary) -> Array: return [framed["frame"], framed["color"]])
		var grudge_frame := MapPlaces.LAIR_FRAME * (2.0 if shared else 1.0)
		assert_eq(frames, [[grudge_frame, MapPlaces.GRUDGE], [MapPlaces.LAIR_FRAME, MapPlaces.LEGEND]], "%s: the grudge's frame first, round the legend's on one pack" % spawn)
		var words: Array = screen.legend.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
		assert_has(words, "Nigel the goblin", "%s: the grudge's row" % spawn)
		assert_has(words, "Old Biscuit", "%s: the legend's" % spawn)
		screen.close()
		await wait_process_frames(1)
	GameState.world.grudges = grudges
	GameState.world.legend = fall


## PIX-601: the goal's way off the Ashenreach's page, on its last row,
## stood half under the frame. A diamond stands whole on the page, its dark
## rim too, wherever its cell.
func test_a_diamond_at_the_pages_edge_stands_whole_on_it() -> void:
	var opened := _open("overworld")
	var painting: MapPainting = (opened[0] as MapScreen).painting
	var page := Rect2(Vector2.ZERO, painting.custom_minimum_size)
	for size: float in [painting.mark_px() + 6.0, painting.mark_px() + MapPainting.STORY_GROW]:
		for cell: Vector2i in [Vector2i.ZERO, painting.cells - Vector2i.ONE, Vector2i(0, painting.cells.y - 1)]:
			var box := Rect2(painting._diamond_at(cell, size), Vector2.ZERO).grow(floorf(size / 2.0) + 3.0)
			assert_true(page.encloses(box), "%s px at %s: %s inside %s" % [size, cell, box, page])
	assert_eq(painting._diamond_at(painting.cells / 2, 10.0), painting._center(painting.cells / 2), "in the middle, on its cell")
	(opened[0] as MapScreen).close()


## PIX-601: the Ashenreach's page opened from Saltmere wrote « The
## Whispering Forest » across the village's block. No name lies on it, from
## any map, in English and in French.
func test_no_name_lies_on_the_villages_block() -> void:
	for lang: String in ["en", "fr"]:
		Text.apply(lang)
		for from: String in ["saltmere", "overworld", "mirefen"]:
			var opened := _open(from)
			var screen: MapScreen = opened[0]
			for turn in 3:
				var painting: MapPainting = screen.painting
				if not painting.village.is_empty():
					var block := painting.village_box()
					assert_true(block.has_area())
					for plate: Rect2 in painting.names.label_boxes():
						assert_false(plate.intersects(block), "%s, from %s: a name over the village at %s" % [lang, from, plate])
				_key(screen, KEY_D)
			screen.close()
			await wait_process_frames(1)
	Text.apply("en")


## A villager as the map reads one: who, where, and in the group.
class Giver extends Npc:
	func _ready() -> void:
		add_to_group("npcs")
		process_mode = Node.PROCESS_MODE_DISABLED


## PIX-601: with Quest markers off in Options, the map still marked Wren's
## ask in green and its legend still said "Quest". Off, neither shows, as
## over their heads; on, both.
func test_quest_marks_off_leave_the_givers_off_the_map() -> void:
	var marks := GameState.settings.quest_marks
	var opened := _open("town")
	var world: Node = opened[1]
	(opened[0] as MapScreen).close()
	var sela := Giver.new()
	sela.data = {"id": "innkeeper"}
	sela.position = Vector2(20, 30) * 16.0
	world.add_child(sela)
	for on: bool in [true, false]:
		GameState.settings.quest_marks = on
		var screen: MapScreen = MapScreen.new()
		screen.world = world
		world.add_child(screen)
		await wait_process_frames(2)
		var words: Array = screen.legend.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
		assert_eq(MapPlaces.givers(world).is_empty(), not on, "Sela's ask marked: %s" % on)
		assert_eq("Quest" in words, on, "the legend's Quest: %s" % on)
		screen.close()
		await wait_process_frames(1)
	GameState.settings.quest_marks = marks


# --- The crown's realm ----------------------------------------------------------

## Everything free, every place joined, Saltmere still owed; a country called
## `name`, or none yet.
func _reign(name: String) -> void:
	var realm := {"freed": {}, "joined": {}}
	for entry: Dictionary in Realm.camps():
		realm["freed"][entry["id"]] = 1
	for entry: Dictionary in Realm.places():
		realm["joined"][entry["id"]] = {"day": 2, "kept": entry["id"] != "saltmere"}
	if name != "":
		realm["country"] = {"name": name, "cloth": "green", "device": "feather", "day": 3}
	GameState.settlement.realm = realm


## The country's name lies across the land clear of every mark, of every other
## name and of its cartouche, whichever name it bears; its places' names keep
## the room of their standard; and it is laid out with no waypoint chosen too.
func test_the_country_is_lettered_across_the_land_clear_of_all() -> void:
	Atlas.walk_all(GameState.world.discovered)
	for lang: String in ["en", "fr"]:
		Text.apply(lang)
		for named: Dictionary in Realm.birth()["names"]:
			_reign(named["id"])
			var screen: MapScreen = _open("overworld")[0]
			var painting := screen.painting
			var said := "%s, %s" % [lang, named["name"]]
			assert_eq("".join(painting.country.letters.map(func(each: Dictionary) -> String: return each["letter"])), Country.born(GameState.settlement)["name"].to_upper(), said)
			assert_true(painting.country.cartouche.has_area(), said)
			assert_eq(painting.places.camps().size(), Realm.camps().size(), said)
			var page := Rect2(Vector2.ZERO, painting.custom_minimum_size)
			for box: Rect2 in painting.country.boxes() + ([painting.country.cartouche] as Array[Rect2]):
				assert_true(page.encloses(box), "%s: %s on the page" % [said, box])
				for mark: Rect2 in painting.mark_boxes():
					assert_false(box.intersects(mark), "%s: %s clear of the mark at %s" % [said, box, mark.get_center()])
				for i in painting.names.label_boxes().size():
					assert_false(box.intersects(painting.names.label_boxes()[i]), "%s: %s clear of %s" % [said, box, painting.names._labels[i]["text"]])
			var flying := painting.names._labels.filter(func(label: Dictionary) -> bool: return label["flies"] > 0.0)
			assert_between(flying.size(), 4, Realm.places().size(), said)
			# Laid out anew with nothing chosen, after a page whose choice had its tag.
			painting.paint(painting.sheets, painting.tile_px - 0.5, true, {})
			assert_gt(painting.country.letters.size(), 0, said)
			screen.close()
			await wait_process_frames(1)
	Text.apply("en")
	GameState.settlement.realm = {}


## Before the country the crown's own marks are there, and the legend says
## them; with none, the page is as it was.
func test_the_crowns_camps_and_safe_roads_are_on_the_page() -> void:
	Atlas.walk_all(GameState.world.discovered)
	var words := func(screen: MapScreen) -> Array: return screen.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	var screen: MapScreen = _open("overworld")[0]
	assert_eq([screen.painting.places.camps().size(), screen.painting.safe.size(), "Our camps" in words.call(screen)], [0, 0, false])
	screen.close()
	_reign("")
	screen = _open("overworld")[0]
	for entry: Dictionary in Realm.places():
		assert_has(screen.painting.safe, entry["mapId"], "the road there is safe")
	assert_eq([screen.painting.country.letters.size(), screen.painting.country.cartouche.has_area()], [0, false], "no country yet")
	var said: Array = words.call(screen)
	assert_true("Our camps" in said and "Safe roads" in said, str(said.slice(0, 12)))
	assert_false("Post roads" in said, "all safe")
	GameState.settlement.realm["freed"].erase("goblins")
	assert_lt(screen.painting.places.safe_roads().size(), screen.painting.safe.size(), "a camp by a road is the foes' again")
	assert_eq(Realm.said_of("saltmere", GameState.settlement), "With the crown. Still owed: a bell for the fog.")
	assert_eq([Realm.said_of("blackiron", GameState.settlement), Realm.said_of("overworld", GameState.settlement)], ["With the crown.", ""])
	assert_eq([screen.painting.places.company_cell(), "The company" in said], [Bearing.NOWHERE, false], "at home")
	screen.close()
	GameState.settlement.realm["out"] = {"camp": "goblins", "since": 0}
	screen = _open("overworld")[0]
	assert_ne(screen.painting.places.company_cell(), Bearing.NOWHERE, "out in the field")
	assert_true("The company" in words.call(screen))
	screen.close()
	GameState.settlement.realm = {}
