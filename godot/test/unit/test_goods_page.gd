extends GutTest
## The pack and the counters as pages of the courier's book (GoodsPage).

var screen: GoodsPage


func after_each() -> void:
	if is_instance_valid(screen):
		screen.free()
	Text.apply("en")
	GameState.settings.large_text = false
	GameState.new_game("Tester", "warrior")


## Sixty things of every kind in the pack, the longest names among them.
func _sixty() -> void:
	var kinds := {}
	for item_id: String in Catalog._data()["items"]:
		var item := Catalog.item(item_id)
		if item.has("slot"):
			if int(kinds.get("gear", 0)) < 38:
				kinds["gear"] = int(kinds.get("gear", 0)) + 1
				GameState.pack.add_item(item_id)
		elif int(kinds.get("stack", 0)) < 25:
			kinds["stack"] = int(kinds.get("stack", 0)) + 1
			GameState.pack.items[item_id] = 1 + kinds["stack"] % 4


func _pack() -> InventoryScreen:
	var pack := InventoryScreen.new()
	screen = pack
	add_child(pack)
	return pack


func _counter(map_id: String, tab := "Buy") -> ShopScreen:
	GameState.trade.stall_shop = Economy.shop_at(map_id)
	var counter := ShopScreen.new()
	counter.start_tab = tab
	screen = counter
	add_child(counter)
	return counter


## The rows drawn: a holder each, with what is chosen on it.
func _drawn() -> Array:
	return screen.sheet("list").get_children().filter(func(node: Node) -> bool: return node.has_meta("chosen"))


## Sixty things build the rows the page shows and no more, whichever is
## chosen; a held key goes through them all and comes round.
func test_sixty_things_build_only_the_rows_the_page_shows() -> void:
	_sixty()
	var pack := _pack()
	var most := int(pack.marks["list"]["rows"])
	assert_gte(pack.rows.size(), 60)
	var seen := {}
	for step in pack.rows.size():
		assert_eq(_drawn().size(), most, "at %d" % pack.selected)
		var lit := _drawn().filter(func(row: Control) -> bool: return row.get_meta("chosen"))
		assert_eq(lit.size(), 1, "the chosen one in sight at %d" % pack.selected)
		seen[pack.selected] = true
		pack._command(_action(&"move_down")).call()
	assert_eq(seen.size(), pack.rows.size(), "every one of them reached")
	assert_eq(pack.selected, 0, "and round to the first")


## No words of a page run into others or off it, in French as in English,
## at both sizes of text: every tab of the pack and of the two counters
## with the most to say, on a row of each kind.
func test_no_words_run_into_others() -> void:
	for language: String in ["fr", "en"]:
		for large: bool in [false, true]:
			for at: String in ["", "town_smith", "town_alchemist"]:
				GameState.new_game("Tester", "warrior")
				_sixty()
				Text.apply(language)
				GameState.settings.large_text = large
				var page: GoodsPage = _pack() if at == "" else _counter(at)
				var tabs := page.sheet("tabs").get_child_count()
				for tab in tabs:
					page._switch(tab)
					for step in 4:
						if not page.rows.is_empty():
							page._select(page.rows.size() * step / 4)
						_apart("%s %s%s, tab %d, row %d" % [at, language, " large" if large else "", tab, page.selected])
				page.free()


func _apart(where: String) -> void:
	for name: String in ["tabs", "list", "card", "head", "gold", "shelves", "order"]:
		if not screen._sheets.has(name):
			continue
		var words: Array[Rect2] = []
		var said: Array[String] = []
		for label: Label in screen.sheet(name).find_children("*", "Label", true, false):
			if label.text == "" or not label.has_meta("wide"):
				continue
			var ends := GoodsPage.span(label) * Book.PX
			var left := label.get_global_rect().position.x - label.position.x
			words.append(Rect2(left + ends.x + 1, label.global_position.y + 5, maxf(1.0, ends.y - ends.x - 2), maxf(1.0, label.size.y - 10)))
			said.append(label.text)
		for one in words.size():
			assert_true(words[one].position.x >= 40.0 and words[one].end.x <= 1240.0, "%s: \"%s\" on the page, %s" % [where, said[one], words[one]])
			for other in range(one + 1, words.size()):
				if words[one].intersects(words[other]):
					fail_test("%s: \"%s\" over \"%s\"" % [where, said[one], said[other]])


## The arrows reach every good on the shelves, whatever number there are,
## and leave them only past their first and last column.
func test_the_arrows_reach_every_good() -> void:
	var ways: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	for shelves: Vector2i in [Vector2i(10, 4), Vector2i(8, 3)]:
		for count in range(1, 26):
			var reached := {0: true}
			var next: Array[int] = [0]
			while not next.is_empty():
				var from: int = next.pop_back()
				for way in ways:
					var to := ShopScreen.toward(from, way, count, shelves.x, shelves.y)
					if to < 0:
						assert_true(way.x != 0, "up and down never leave them")
					elif not reached.has(to):
						assert_lt(to, count)
						reached[to] = true
						next.append(to)
			assert_eq(reached.size(), count, "%d goods, %s to a page and a board" % [count, shelves])


## Over the fold Buy becomes Sell and back, each with its own choice kept.
func test_crossing_the_fold_turns_buy_into_sell() -> void:
	_sixty()
	var counter := _counter("town_smith")
	counter._command(_action(&"move_right")).call()
	assert_eq(counter.tabs[counter.tab], "Sell", "nothing chosen on the shelves yet: the tabs")
	counter._command(_action(&"move_down")).call()
	counter._command(_action(&"move_left")).call()
	assert_eq(counter.tabs[counter.tab], "Buy")
	for step in 3:
		counter._command(_action(&"move_right")).call()
	assert_eq(counter.selected, 3, "along the board")
	counter._command(_action(&"move_right")).call()
	assert_eq(counter.tabs[counter.tab], "Sell", "past its last column")
	assert_eq(counter.selected, 1, "on the row left there")
	counter._command(_action(&"move_left")).call()
	assert_eq([counter.tabs[counter.tab], counter.selected], ["Buy", 3], "and back to the good left")


func _action(action: StringName) -> InputEventAction:
	var press := InputEventAction.new()
	press.action = action
	press.pressed = true
	return press
