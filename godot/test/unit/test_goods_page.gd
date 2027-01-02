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


## The same of the village's ledgers, the house's fixtures, Morvax's choice
## and the options, which are pages of the book as the pack is: on each of
## their rows, and as they open.
func test_no_words_run_into_others_on_the_ledgers() -> void:
	for language: String in ["fr", "en"]:
		for large: bool in [false, true]:
			for at: String in ["hall", "city", "bank", "bounty", "storage", "trophies", "nook", "throne", "council", "options"]:
				GameState.new_game("Tester", "warrior")
				GameState.pack.gold = 98765
				GameState.settlement.town_tier = 4 if at == "city" else 1
				GameState.settlement.projects.assign(Town.projects_through(GameState.settlement.town_tier))
				GameState.settlement.house = {"owned": true, "storage": {}}
				if at == "bounty":
					GameState.progression.hunted = ["tidecaller", "seam_warden", "greymaw", "cinderjaw"]
				if at in ["storage", "trophies"]:
					_sixty()
				if at == "council":
					GameState.mark_seen(Crowning.CROWNED)
				Text.apply(language)
				GameState.settings.large_text = large
				var page := _ledger(at)
				_apart("%s %s%s, as it opens" % [at, language, " large" if large else ""])
				for tab in OptionsScreen.TABS.size() if at == "options" else CouncilScreen.RIBBONS.size() if at == "council" else 1:
					for step in 5:
						if at == "options":
							page.on_tabs = false
							page.selected = page.rows.size() * step / 5
							page._refresh()
						else:
							page._select(page.rows.size() * step / 5)
						_apart("%s %s%s, tab %d, row %d" % [at, language, " large" if large else "", tab, page.selected])
					if at == "options":
						page.turn(1)
					elif at == "council":
						page._switch(wrapi(page.tab + 1, 0, CouncilScreen.RIBBONS.size()))
				page.free()


func _ledger(at: String) -> GoodsPage:
	var page: GoodsPage = {"hall": TownHallScreen, "city": TownHallScreen, "bank": BankScreen, "bounty": BountyScreen, "throne": ThroneScreen, "council": CouncilScreen, "options": OptionsScreen}.get(at, HomeScreen).new()
	if page is HomeScreen:
		page.mode = at
	screen = page
	add_child(page)
	return page


## The same of an armour stand's, bare and dressed: on each of the things to
## choose on either side.
func test_no_words_run_into_others_on_an_armour_stand() -> void:
	for language: String in ["fr", "en"]:
		for large: bool in [false, true]:
			for hung: Array in [[], ["warden_helm", "crownsguard_plate", "crownsguard_gauntlets", "crownsguard_boots", "steel_shield", "steel_axe"]]:
				GameState.new_game("Tester", "warrior")
				_sixty()
				GameState.settlement.house = {"owned": true, "storage": {}, "stands": [{}]}
				for id: String in hung:
					var made := InventoryState.create_gear(id)
					GameState.settlement.house["stands"][0][Catalog.item(id)["slot"]] = made
				Text.apply(language)
				GameState.settings.large_text = large
				var page := StandScreen.new()
				screen = page
				add_child(page)
				var where := "stand %s%s, %d hung" % [language, " large" if large else "", hung.size()]
				_apart(where)
				for spot in page._spots():
					page._choose(spot)
					_apart("%s, %s" % [where, spot])
				for step in 4:
					page._select(page.rows.size() * step / 4)
					_apart("%s, row %d" % [where, page.selected])
				page.free()


## A list longer than its page shows whole rows, the chosen one among them,
## and asks what a work takes in its coins and materials.
func test_a_ledger_shows_whole_rows_and_what_each_takes() -> void:
	GameState.settlement.town_tier = 3
	GameState.settlement.projects.assign(Town.projects_through(3))
	GameState.pack.gold = 20000
	var hall := _ledger("hall") as TownHallScreen
	for age in range(1, Town.MAX_TIER + 1):
		for work: Dictionary in Town.age(age).get("projects", []) + Town.works() + Town.commissions():
			assert_not_null(hall.picture_of(work["id"]), "%s has its stamp" % work["name"])
	var most := int(hall.marks["list"]["rows"])
	assert_gt(hall.rows.size(), most, "more works than the page holds")
	for step in hall.rows.size():
		hall._command(_action(&"move_down")).call()
		assert_eq(_drawn().size(), most)
		var lit := _drawn().filter(func(row: Control) -> bool: return row.get_meta("chosen"))
		assert_eq(lit.size(), 1, "the chosen one in sight at %d" % hall.selected)
		var cost: Dictionary = hall.rows[hall.selected]["cost"]
		var said: Array = lit[0].find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
		assert_has(said, Text.thousands(int(cost["gold"])), "%s: its coins" % hall.rows[hall.selected]["label"])
		for item_id: String in cost.get("items", {}):
			assert_has(said, str(int(cost["items"][item_id])), "%s: its %s" % [hall.rows[hall.selected]["label"], item_id])


## Every work tells itself whole on its card, in both languages: the first a
## newcomer reads stopped in the middle of a sentence, for a key few laptops
## have.
func test_every_work_is_told_whole() -> void:
	var kept := TranslationServer.get_locale()
	for language: String in ["en", "fr"]:
		TranslationServer.set_locale(language)
		GameState.settlement.town_tier = 0
		var hall := _ledger("hall") as TownHallScreen
		for age in range(1, Town.MAX_TIER + 1):
			for work: Dictionary in Town.age(age).get("projects", []) + (Town.works() if age == 1 else []):
				var row := {"label": work["name"], "project": work["id"], "picture": hall.picture_of(work["id"]), "enabled": true}
				hall.rows.assign([row])
				hall.selected = 0
				hall.resting = false
				hall.show_card(hall._card(row))
				await wait_process_frames(1)
				assert_false(Layout.runs_long(hall.reader), "%s: %s" % [language, work["name"]])
		hall.free()
	TranslationServer.set_locale(kept)


func _apart(where: String) -> void:
	for name: String in ["tabs", "list", "card", "head", "scene", "whole", "gold", "shelves", "order", "purse", "question", "letters", "view", "board", "rows"]:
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


## Down goes past every good on the shelves once and comes round, whatever
## number there are, and up is the same way back.
func test_up_and_down_reach_every_good() -> void:
	for shelves: Vector2i in [Vector2i(10, 4), Vector2i(8, 3)]:
		for count in range(1, 26):
			var reached := {}
			var at := 0
			for step in count:
				reached[at] = true
				var to := ShopScreen.along(at, 1, count, shelves.x, shelves.y)
				assert_eq(ShopScreen.along(to, -1, count, shelves.x, shelves.y), at, "and back")
				at = to
			assert_eq([reached.size(), at], [count, 0], "%d goods, %s to a page and a board" % [count, shelves])


## The arrows reach every poster on the board, whatever number there are,
## and leave them only past their first and last column.
func test_the_arrows_reach_every_poster() -> void:
	var ways: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	for shelves: Vector2i in [Vector2i(10, 4), Vector2i(8, 3)]:
		for count in range(1, 26):
			var reached := {0: true}
			var next: Array[int] = [0]
			while not next.is_empty():
				var from: int = next.pop_back()
				for way in ways:
					var to := BountyScreen.toward(from, way, count, shelves.x, shelves.y)
					if to < 0:
						assert_true(way.x != 0, "up and down never leave them")
					elif not reached.has(to):
						assert_lt(to, count)
						reached[to] = true
						next.append(to)
			assert_eq(reached.size(), count, "%d posters, %s to a page and a row" % [count, shelves])


## Left and right turn a counter's tabs at once, as on every page: two players
## bought two bows on their way to the forge. Each tab keeps its own choice.
func test_left_and_right_turn_a_counters_tabs_at_once() -> void:
	_sixty()
	var counter := _counter("town_smith")
	counter._command(_action(&"move_right")).call()
	assert_eq(counter.tabs[counter.tab], "Sell")
	counter._command(_action(&"move_down")).call()
	counter._command(_action(&"move_left")).call()
	assert_eq(counter.tabs[counter.tab], "Buy")
	for step in 3:
		counter._command(_action(&"move_down")).call()
	var chosen := counter.selected
	assert_eq(chosen, 1, "down the first column, then the next from its top")
	counter._command(_action(&"move_right")).call()
	assert_eq([counter.tabs[counter.tab], counter.selected], ["Sell", 1], "on the row left there")
	counter._command(_action(&"move_left")).call()
	assert_eq([counter.tabs[counter.tab], counter.selected], ["Buy", chosen], "and on the good left")


## A tap on a good chooses it and another buys it; one on the pack's side
## opens Sell on that row; the wheel turns the shelves' page.
func test_the_mouse_reaches_the_shelves_and_the_pack() -> void:
	GameState.pack.items = {"forest_herb": 10, "wolf_pelt": 3}
	GameState.settlement.town_tier = 4
	GameState.pack.gold = 1000
	GameState.trade.stall_shop = Economy.shop_at("town_smith")
	# In a view of its own: GUT's panel lies over this window's right side.
	var view := SubViewport.new()
	view.size = Vector2i(Touch.DESIGN)
	add_child_autofree(view)
	var counter := ShopScreen.new()
	screen = counter
	view.add_child(counter)
	await get_tree().create_timer(BookPage.RISE_S + 0.1).timeout
	var third := Vector2(counter.marks["shelves"]["columns"][2], float(counter.marks["shelves"]["boards"][0]) - 6.0) * Book.PX
	_tap(third)
	assert_eq([counter.selected, counter.resting, GameState.pack.gold], [2, false, 1000], "chosen, not bought")
	var cost := int(counter.rows[2]["cost"])
	_tap(third)
	assert_eq(GameState.pack.gold, 1000 - cost, "bought")
	_tap(third)
	assert_eq([GameState.pack.gold, GameState.pack.is_equipped(GameState.pack.gear[-1]["uid"])], [1000 - cost, true], "put on, not bought twice")
	_tap(third, MOUSE_BUTTON_WHEEL_DOWN)
	assert_eq(counter.shelves.shelf, 1, "the next page of the shelves")
	_tap((Vector2(counter.marks["list"]["at"][0], counter.marks["list"]["at"][1]) + Vector2(40, float(counter.marks["list"]["step"]) * 1.5)) * Book.PX)
	assert_eq([counter.tabs[counter.tab], counter.selected], ["Sell", 1], "over the fold, on the row tapped")


## Six sea glass sold to Odo hung « Verre de mer x6 » on two lines over his dried
## meat, whose second piece stood on the second.
func test_nothing_stands_two_deep_under_a_name_of_two_lines() -> void:
	var counter := _counter("town_shop")
	var loaves := func(over: String) -> int:
		counter.shelves.wares.assign([over, "Bread", "Bread", "Bread", "Bread"].map(func(label: String) -> Dictionary:
			return {"key": label, "icon": "bread", "label": label, "cost": 4, "enabled": true}))
		counter.shelves.lay()
		return counter.sheet("shelves").get_children().filter(func(node: Node) -> bool:
			return node is TextureRect and node.texture == ItemIcons.texture("bread")).size()
	assert_eq(loaves.call("Bread"), 10, "two deep, all five")
	assert_eq(loaves.call("Sea glass from afar"), 9, "but one alone under two lines")


## Wren's pelt went for 20 gold with the first E: what a quest waits for is
## marked, and asked about once.
func test_what_a_quest_waits_for_is_asked_about_before_it_sells() -> void:
	GameState.pack.items = {"wolf_pelt": 1}
	GameState.pack.gold = 0
	GameState.progression.quests["wren_leather"] = {"progress": 0, "done": false}
	GameState.trade.stall_shop = "odo"
	var counter := ShopScreen.new()
	counter.start_tab = "Sell"
	screen = counter
	add_child(counter)
	counter._select(0)
	assert_eq(counter.rows[0]["tag"], "for a quest")
	counter._act()
	assert_eq(GameState.pack.gold, 0, "asked first")
	counter._act()
	assert_gt(GameState.pack.gold, 0, "the same again sells it")


## The wheel reads a card that runs long, by whole lines, over its words or
## anywhere on the page but the list, which it runs.
func test_the_wheel_reads_a_long_card() -> void:
	GameState.trade.stall_shop = Economy.shop_at("town_smith")
	var view := SubViewport.new()
	view.size = Vector2i(Touch.DESIGN)
	add_child_autofree(view)
	var counter := ShopScreen.new()
	counter.start_tab = "Craft"
	screen = counter
	view.add_child(counter)
	await get_tree().create_timer(BookPage.RISE_S + 0.1).timeout
	counter._select(2)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_true(Layout.runs_long(counter.reader), "more to read")
	var line := Layout.line_of(counter.reader)
	_tap(counter.reader.get_global_rect().get_center(), MOUSE_BUTTON_WHEEL_DOWN)
	assert_eq(counter.reader.scroll_vertical, line, "over its words")
	var card: Array = counter.marks["card"]["stamp"]
	_tap(Vector2(card[0], card[1]) * Book.PX, MOUSE_BUTTON_WHEEL_DOWN)
	assert_eq([counter.reader.scroll_vertical, counter.selected], [line * 2, 2], "over its picture")
	_tap(counter.reader.get_global_rect().get_center(), MOUSE_BUTTON_WHEEL_UP)
	assert_eq(counter.reader.scroll_vertical, line, "and back")


## The pack's rows and the places round the hero, carried across the fold: a
## piece goes on where it belongs, and comes off onto the list.
func test_the_mouse_dresses_the_hero_from_the_pack() -> void:
	GameState.pack.gear.clear()
	GameState.pack.equipped.clear()
	for id: String in ["iron_helm", _any("ring"), _any("ring"), "iron_sword"]:
		GameState.pack.gear.append(InventoryState.create_gear(id))
	GameState.settings.reduce_motion = true
	var view := SubViewport.new()
	view.size = Vector2i(Touch.DESIGN)
	add_child_autofree(view)
	var pack := InventoryScreen.new()
	screen = pack
	view.add_child(pack)
	await get_tree().process_frame
	var hero := Vector2(112, 90)
	for step in GameState.pack.gear.size():
		var piece: Dictionary = GameState.pack.gear[step]
		_carry(pack.row_icon(pack._row_of(piece)), hero)
		assert_true(GameState.pack.is_equipped(piece["uid"]), "%s, on" % piece["itemId"])
	assert_eq(GameState.pack.equipped.size(), 4, "a ring on each hand")
	var helm: Dictionary = GameState.pack.gear[0]
	_carry(pack._place("head"), Vector2(112, 200))
	assert_true(GameState.pack.is_equipped(helm["uid"]), "let go beside the hero it stays on")
	_carry(pack._place("head"), Vector2(300, 100))
	assert_false(GameState.pack.is_equipped(helm["uid"]), "and over the list it comes off")
	_carry(pack._place("weapon"), Vector2(300, 100))
	assert_eq([GameState.pack.equipped.keys(), GameState.pack.gear.size()], [["ring1", "ring2"], 4], "nothing lost")
	# What is worn, and what nobody wears, stay on their rows.
	GameState.pack.items = {"potion_hp": 2}
	pack._refresh()
	for index in pack.rows.size():
		assert_eq(pack._lifts(index).is_empty(), pack.rows[index]["kind"] != "gear" or GameState.pack.is_equipped(pack.rows[index]["piece"]["uid"]))
	GameState.settings.reduce_motion = false


func _any(slot: String) -> String:
	for item_id: String in Catalog._data()["items"]:
		if Catalog.item(item_id).get("slot", "") == slot:
			return item_id
	return ""


## Pressed at `from`, in the art's pixels, moved to `to` and let go.
func _carry(from: Vector2, to: Vector2) -> void:
	for step in 5:
		var event: InputEventMouse = InputEventMouseButton.new() if step in [0, 4] else InputEventMouseMotion.new()
		event.position = from.lerp(to, minf(step / 3.0, 1.0)) * Book.PX
		event.global_position = event.position
		event.button_mask = MOUSE_BUTTON_MASK_LEFT if step < 4 else 0
		if event is InputEventMouseButton:
			event.button_index = MOUSE_BUTTON_LEFT
			event.pressed = step == 0
		screen.get_viewport().push_input(event, true)


func _tap(at: Vector2, button := MOUSE_BUTTON_LEFT) -> void:
	for down: bool in [true, false]:
		var click := InputEventMouseButton.new()
		click.position = at
		click.global_position = at
		click.button_index = button
		click.pressed = down
		screen.get_viewport().push_input(click, true)


func _action(action: StringName) -> InputEventAction:
	var press := InputEventAction.new()
	press.action = action
	press.pressed = true
	return press
