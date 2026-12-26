extends GutTest
## The ledgers read in the world (PIX-338, Tom's playtest: « ça ressemble
## pas à un registre »): each a book open on its table, drawn by our own hand.
## Captain Hale's by his map under his dagger, the village's in the hall (E
## there opens it), Mirelle's on her counting table by the hall with her coin
## stacks and strongbox (E there opens her bank). And the prompt stands over
## what it's for, never on it.

## The order book's table in Hale's hall, and the village's in the hall.
const HALE := ["keep", "desk_orders"]
const HALL := ["town_hall", "desk"]


## Its table stands in its room, a candle on it to read by at night, on the
## cells the reading is read from.
func test_each_ledger_lies_open_on_its_table() -> void:
	for ledger: Array in [HALE, HALL]:
		var room := RoomArt.plan(ledger[0], MapData.load_by_id(ledger[0]).grid)
		var tables: Array = room["pieces"].filter(func(piece: Dictionary) -> bool: return piece["name"] == ledger[1])
		assert_eq(tables.size(), 1, "%s has its %s" % ledger)
		assert_eq(tables[0]["cells"], RoomArt.placed(ledger[0], ledger[1]))
		assert_true(WorldArt.about("furniture", ledger[1]).has("flame"), "%s: its candle" % ledger[0])
	assert_eq(RoomArt.placed(HALE[0], HALE[1]), Letters.reading_rect(Letters.reading("hale_order_book")), "read from every cell of Hale's table")


## PIX-348: Hale's order book lay open while its line said « shut on his
## table »: it's drawn shut until Maren's letter is delivered, and the
## hall's ledger (no letter's) is always open.
func test_hales_book_lies_shut_until_the_letter_is_delivered() -> void:
	var progression := ProgressionState.new()
	var drawn := func(room_id: String) -> Array:
		var plan := RoomArt.plan(room_id, MapData.load_by_id(room_id).grid, {}, Letters.shut_on(room_id, progression))
		return plan["pieces"].map(func(piece: Dictionary) -> String: return piece["name"])
	assert_has(drawn.call("keep"), "desk_orders_shut", "his book shut")
	assert_does_not_have(drawn.call("keep"), "desk_orders")
	assert_has(drawn.call("town_hall"), "desk", "the village's ledger is open to read")
	assert_eq(WorldArt.about("furniture", "desk_orders_shut")["cells"], WorldArt.about("furniture", "desk_orders")["cells"], "the same table")
	progression.quests["letter_hale"] = {"progress": 1, "done": true}
	assert_has(drawn.call("keep"), "desk_orders", "delivered: open")


func test_mirelles_table_stands_by_the_hall_below_her() -> void:
	var desk := Town.bank_desk()
	assert_eq(desk.size, Vector2i(1, 2), "a cell wide, two long")
	var mirelle := Npcs.by_id("settler_mirelle", ["settler_mirelle"])
	assert_eq(Vector2i(int(mirelle["x"]), int(mirelle["y"])), desk.position + Vector2i.UP, "she stands at its head")
	# Open ground at every age she can come home in, the City's flower beds
	# round it.
	var recruit: Dictionary = Npcs._data()["recruits"].filter(func(entry: Dictionary) -> bool: return entry["id"] == "settler_mirelle")[0]
	for tier in range(int(recruit["minTownTier"]), Town.ages().size() + 1):
		var town := MapData.load_tiered("town", Town.projects_through(tier), 1)
		for y in range(desk.position.y, desk.end.y):
			assert_true(town.is_walkable(Vector2i(desk.position.x, y)), "age %d: %s" % [tier, Vector2i(desk.position.x, y)])
	assert_eq(WorldArt.about("furniture", "desk_counting")["cells"], [1.0, 2.0], "as large as it is drawn")


func test_the_prompt_never_hides_what_its_for() -> void:
	var cap := UiStyle.world_keycap("Shift")
	add_child_autofree(cap)
	cap.reset_size()
	var size := cap.size
	assert_gt(size.y, 0.0)
	# Hale's order book: E reads it from any of the table's cells, and the
	# prompt stands over the table drawn there.
	var hale := Letters.reading_rect(Letters.reading("hale_order_book"))
	var table := _view(HALE[0]).drawn_in(hale)
	assert_true(table.has_area(), "Hale's table")
	_assert_clear(_cells(hale), table, table, size, HALE[1])
	# The village's on its table, and Mirelle's: the prompt over her at its
	# head, as when she's spoken to.
	var desk := RoomArt.placed(HALL[0], HALL[1])
	var ledger := _view(HALL[0]).drawn_in(desk)
	_assert_clear(_cells(desk), ledger, ledger, size, HALL[1])
	var bank := Town.bank_desk()
	_assert_clear(_cells(bank), _pixels(bank.grow_side(SIDE_TOP, 1)), _drawn("desk_counting", bank), size, "desk_counting")
	# Anything a cell big (a chest, the stairs down) is clear of its cell.
	var cell := Vector2i(5, 5)
	_assert_clear([cell], _pixels(Rect2i(cell, Vector2i.ONE)), _pixels(Rect2i(cell, Vector2i.ONE)), size, "a cell")


## Faced from above, the prompt stands under the spot (PIX-465: over it,
## it covered the hero whole): clear of the spot and of the hero above it,
## bobbed a pixel either way.
func test_the_prompt_stands_under_a_spot_faced_from_above() -> void:
	var size := Vector2(14, 16)
	var cell := Vector2i(5, 5)
	var target := _pixels(Rect2i(cell, Vector2i.ONE))
	var hero := Rect2(MapView.center(cell + Vector2i.UP) + Hud.HERO_BODY.position, Hud.HERO_BODY.size)
	for bob: int in [-1, 1]:
		var prompt := Rect2(Interaction.prompt_spot(target, cell, size, true) + Vector2(0, bob), size)
		assert_false(prompt.intersects(target), "clear of the spot, bobbed %d" % bob)
		assert_false(prompt.intersects(hero), "clear of the hero, bobbed %d" % bob)
	assert_true(Rect2(Interaction.prompt_spot(target, cell, size), size).intersects(hero), "over the spot it would stand on the hero")


## The prompt, `size` big, over `target` (pixels) faced from each of
## `faced`: clear of the pixels `sprite` covers, bobbed a pixel down too.
func _assert_clear(faced: Array, target: Rect2, sprite: Rect2, size: Vector2, what: String) -> void:
	# But for its outline, past its cells by a pixel or two.
	assert_true(target.grow(2).encloses(sprite), "%s: drawn inside what the prompt stands over" % what)
	for cell: Vector2i in faced:
		var prompt := Rect2(Interaction.prompt_spot(target, cell, size) + Vector2(0, 1), size)
		assert_false(prompt.intersects(sprite), "%s: the prompt %s faced at %s clear of it %s" % [what, prompt, cell, sprite])


func _pixels(cells: Rect2i) -> Rect2:
	return Rect2(Vector2(cells.position * MapView.TILE), Vector2(cells.size * MapView.TILE))


## `map_id` drawn as a door draws it, in the tree.
func _view(map_id: String) -> MapView:
	var map := MapData.load_tiered(map_id, [], 1)
	var root := Node2D.new()
	add_child_autofree(root)
	var actors := Node2D.new()
	root.add_child(actors)
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	view.build(root)
	return view


## The pixels `name` is drawn in, standing on `cells`.
func _drawn(name: String, cells: Rect2i) -> Rect2:
	var foot := Vector2(cells.position.x + cells.size.x / 2.0, cells.end.y) * MapView.TILE
	return Rect2(foot - WorldArt.foot("furniture", name), WorldArt.size("furniture", name)).grow(-1)


func _cells(rect: Rect2i) -> Array:
	var out := []
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			out.append(Vector2i(x, y))
	return out
