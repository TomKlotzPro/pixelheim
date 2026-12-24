extends GutTest
## Every screen fits the window it's played in, whatever the window's shape
## (PIX-230). A desktop window or a browser full screen, wide or narrow,
## shows the whole 1280x720 canvas letterboxed, so on a computer what must
## fit is that canvas; a phone stretches the canvas to its own shape and
## stands each screen in its middle. Each screen opens in a view of each of
## those sizes, in English and in French (the longer), and nothing it shows
## may run past the view (Layout.overflows). The saves screen opens with
## every slot full: a full slot's line ("Niveau 18, nécromancien - Le col de
## la Porte-Givre") widened its window and ran its right column 86 px off
## the canvas, which no run with empty slots ever showed.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## Three heroes with the longest lines a slot card shows (`--slots` in the
## harness reads them too).
const FULL_SLOTS := "res://test/fixtures/slots"

## The views a screen is laid out in: the canvas any computer shows (a 16:9,
## 16:10, 21:9 or 4:3 window, the canvas letterboxed in it), then the
## canvases a phone or tablet stretches it to: 16:10, 21:9 and 4:3
## sideways, and a phone held upright.
const VIEWS: Array[Vector2i] = [
	Vector2i(1280, 720), Vector2i(1280, 800), Vector2i(1707, 720), Vector2i(1280, 960), Vector2i(1280, 2773),
]
const LANGUAGES: Array[String] = ["en", "fr"]

var _lent: Node
var _kept := {}


## The map's world, standing in: nothing of it built.
class StandIn extends "res://test/bare_world.gd":
	func _init() -> void:
		player_cell = Vector2i(40, 30)

	func load_map(map_id: String) -> MapData:
		return MapData.load_by_id(map_id)

	func travel_to(_waypoint: Dictionary) -> void:
		pass


func before_each() -> void:
	Controls.apply({})
	_kept = {
		"hero": GameState.hero, "pack": GameState.pack, "settlement": GameState.settlement,
		"progression": GameState.progression, "dirty": GameState.dirty, "slots": GameState.slots,
		"reduce_motion": GameState.settings.reduce_motion, "stall": GameState.trade.stall_shop,
	}
	# A hero with a long name, quests taken and things in the pack, lent to
	# GameState and given back after.
	_lent = GameStateScript.new()
	_lent.new_game("Aldegonde-Marie", "necromancer")
	GameState.hero = _lent.hero
	GameState.pack = _lent.pack
	GameState.settlement = _lent.settlement
	GameState.progression = _lent.progression
	GameState.progression.quests.merge({
		"slime_trouble": {"progress": 2, "done": false},
		"cheese_run": {"progress": 0, "done": false},
		"maren_relics": {"progress": 0, "done": false},
	})
	GameState.pack.items.merge({"potion_hp": 4, "gem": 1})
	GameState.slots = SaveSlots.new(FULL_SLOTS, true)
	# Laid out where they settle, not 10 px down mid-entrance.
	GameState.settings.reduce_motion = true


func after_each() -> void:
	for key: String in ["hero", "pack", "settlement", "progression", "slots"]:
		GameState.set(key, _kept[key])
	GameState.dirty = _kept["dirty"]
	GameState.settings.reduce_motion = _kept["reduce_motion"]
	GameState.trade.stall_shop = _kept["stall"]
	_lent.free()
	Text.apply("en")
	await get_tree().process_frame
	get_tree().paused = false


## `kind` opened in a view of each of VIEWS' sizes, side by side; what runs
## past each, as Layout.overflows lines, each led by the view and the
## language. One screen built in each view (a screen lays itself out for
## its view as it opens), all of them settling in the same frames: one wait
## for the five, not five (PIX-354).
func _overflows(kind: String, language: String) -> Array[String]:
	Text.apply(language)
	var opened: Array[Array] = []
	for size in VIEWS:
		var view := SubViewport.new()
		view.size = size
		view.disable_3d = true
		add_child(view)
		var screen := _make(kind, view)
		if screen.get_parent() == null:
			view.add_child(screen)
		opened.append([view, screen])
	# Lines wrap once they know their width, panels settle round them.
	await wait_process_frames(3)
	var out: Array[String] = []
	for pair: Array in opened:
		var view: SubViewport = pair[0]
		for line in Layout.overflows(view, Vector2(view.size)):
			out.append("%s %dx%d %s: %s" % [kind, view.size.x, view.size.y, language, line])
		pair[1].close()
		view.queue_free()
	await get_tree().process_frame
	return out


func _make(kind: String, view: SubViewport) -> Screen:
	match kind:
		"saves":
			return SavesScreen.new()
		"map", "map, the Reach":
			# The Reach's page (PIX-269 step 7) from Saltmere, its south edge.
			var world := StandIn.new()
			world.map = MapData.load_by_id("town" if kind == "map" else "saltmere")
			view.add_child(world)
			var chart: Screen = MapScreen.new()
			chart.world = world
			world.add_child(chart)
			return chart
		"shop":
			# The general store's counter, as talking to its keeper opens it.
			GameState.trade.stall_shop = Economy.shop_at("town_shop")
	return load("res://scripts/%s_screen.gd" % kind).new()


func _fits(kinds: Array[String]) -> Array[String]:
	var out: Array[String] = []
	for kind in kinds:
		for language in LANGUAGES:
			out.append_array(await _overflows(kind, language))
	return out


func test_the_saves_screen_fits_with_every_slot_full() -> void:
	var out := await _fits(["saves"])
	assert_eq(out.size(), 0, "\n".join(out))


func test_the_saves_screen_fits_with_saves_it_cant_read() -> void:
	# PIX-303: a damaged and a newer version's card, then a hero from the
	# save before, its line said on the card; PIX-302: an older version's.
	for folder in ["res://test/fixtures/slots_unread", "res://test/fixtures/slots_backup", "res://test/fixtures/slots_older"]:
		GameState.slots = SaveSlots.new(folder, true)
		var out := await _fits(["saves"])
		assert_eq(out.size(), 0, "%s\n%s" % [folder, "\n".join(out)])


func test_the_saves_window_keeps_its_width_and_its_place() -> void:
	# Set, not grown by what it holds: the window is WINDOW.x wide in the
	# middle of the canvas, and the column it stands in hugs it.
	for language in LANGUAGES:
		Text.apply(language)
		var screen: Screen = SavesScreen.new()
		add_child(screen)
		await wait_process_frames(3)
		var window: PanelContainer = screen.window
		var stack := window.get_parent() as Control
		assert_eq(window.size.x, SavesScreen.WINDOW.x, "%s: the window's width" % language)
		assert_eq(stack.position.x + window.size.x / 2.0, Touch.DESIGN.x / 2.0, "%s: in the middle" % language)
		assert_eq(stack.size, stack.get_combined_minimum_size(), "%s: the column hugs the window" % language)
		assert_lt(stack.get_global_rect().end.y, UiStyle.FOOTER_Y - 16.0, "%s: clear of the keys below" % language)
		screen.close()
		await get_tree().process_frame


func test_every_screen_fits_every_view() -> void:
	var kinds: Array[String] = [
		"title", "create", "pause", "options", "journal", "inventory", "stats", "skills", "codex", "map", "shop",
		"changelog", "bank", "town_hall", "bounty", "home", "ring_toss",
	]
	var out := await _fits(kinds)
	assert_eq(out.size(), 0, "\n".join(out))


## PIX-442: the stat sheet's and the skill tree's icons and tag in large text.
func test_stats_and_skills_fit_in_large_text() -> void:
	var before: bool = GameState.settings.large_text
	GameState.settings.large_text = true
	# And every card that reads in it (PIX-477, PIX-483): it keeps its size.
	# And the descriptions that grow with it (PIX-484): the pack's, the journal's.
	var kinds: Array[String] = ["stats", "skills", "shop", "bank", "town_hall", "bounty", "home", "inventory", "journal", "ring_toss"]
	var out := await _fits(kinds)
	GameState.settings.large_text = before
	assert_eq(out.size(), 0, "\n".join(out))


## PIX-683: with Large reading text the French Next line ran off both edges
## of the canvas, « À suivre » and the count cut. Every step the line can
## say (the story's and every quest's, after the longest place and with a
## count), in English and French at either size, keeps to the top left, clear
## of the clock, on two lines at most, three in Large reading text, as a message's
## plate does (test_hint_turns).
func test_the_next_line_keeps_to_the_canvas() -> void:
	var before: bool = GameState.settings.large_text
	var doc: Dictionary = SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/data/progression.json"))
	var steps: Array[String] = []
	for chapter: Dictionary in doc["mainQuest"]["chapters"]:
		for step: Dictionary in chapter["steps"]:
			steps.append(String(step["text"]))
	# A quest's words as Bearing.of_quest has them: its objective's label, or
	# its brief (a thing carried to someone else says its brief).
	for quest: Dictionary in doc["quests"]:
		var objective: Dictionary = quest["objective"]
		steps.append(String(objective.get("label", quest.get("brief", ""))))
		if objective["kind"] == "deliverTo":
			steps.append(String(quest["brief"]))
	var catalog: Dictionary = SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/data/catalog.json"))
	var layer := CanvasLayer.new()
	add_child_autofree(layer)
	var hud: Hud = autofree(Hud.new())
	hud.build_line(layer)
	var most := 0
	for language in LANGUAGES:
		Text.apply(language)
		var place := ""
		for name: String in catalog["places"].values():
			place = Text.t(name) if Text.t(name).length() > place.length() else place
		for large: bool in [false, true]:
			GameState.settings.large_text = large
			UiStyle.sized(hud.objective_label, UiStyle.reading(16))
			UiStyle.sized(hud.objective_tag, UiStyle.reading(16), true)
			for step in steps:
				if step == "":
					continue
				var line := Bearing.line({"step": Text.t(step), "place": place, "progress": "10/10"})
				hud.objective_label.text = line
				hud.fit_line()
				var box := hud.objective_box.get_rect()
				var lines := hud.objective_label.get_line_count()
				most = maxi(most, lines)
				assert_true(box.position == HudDock.EDGE and box.end.x <= 800.0 and lines <= (3 if large else 2), "%s, %s: %s (%s, %d lines)" % [language, "large" if large else "normal", line, box, lines])
	gut.p("the most lines a Next line takes: %d" % most)
	GameState.settings.large_text = before


## PIX-672: the Ring Toss's score and its throw's word grow with Large
## reading text, as the ledger's status line does (they stayed small), and
## its longest word, a prize won, keeps inside its page in either language.
func test_the_ring_toss_reads_large() -> void:
	var before: bool = GameState.settings.large_text
	GameState.settings.large_text = true
	var page := Rect2(200, 150, 880, 400).grow(-UiStyle.INSET)
	for language in LANGUAGES:
		Text.apply(language)
		var toss := RingTossScreen.new()
		add_child(toss)
		toss.status.text = Text.t("The prize is yours: +%d gold and %s!") % [120, Text.count(3, Catalog.item_name(Town.festival("prizeItem")))] \
				+ Controls.say(Text.t(" Press {key:interact} to throw again."))
		await wait_process_frames(3)
		for label: Label in [toss.score, toss.status]:
			assert_eq(label.get_theme_font_size("font_size"), UiStyle.BIG, "%s: %s at the reading size" % [language, label.text])
			assert_true(page.encloses(label.get_global_rect()), "%s: %s in %s" % [language, label.get_global_rect(), page])
		toss.close()
		await get_tree().process_frame
	GameState.settings.large_text = before


## PIX-626: the doll's numbers in the kit's look keep to its page's inset,
## overloaded (a line more under the bar) and with three-figure stats, in
## either language: 178 px under the slots is all the page has. The gear's
## "+1" stands inside its card (the review: on the icon's corner it stood
## over the card's rim).
func test_the_dolls_numbers_keep_to_its_page() -> void:
	for stat: String in StatBlock.ROW:
		GameState.hero.stats[stat] = 188
	GameState.pack.add_item("wolf_pelt", 300)
	var ring := InventoryState.create_gear("band_of_grit")
	GameState.pack.gear.append(ring)
	GameState.upkeep.equip(ring["uid"])
	# In the doll's own frame: the screen may still be coming in.
	var page := Rect2(Vector2.ZERO, InventoryScreen.DOLL.size).grow(-UiStyle.INSET)
	for language in LANGUAGES:
		Text.apply(language)
		var pack := InventoryScreen.new()
		add_child(pack)
		await wait_process_frames(3)
		var numbers := pack.doll.find_child("carry", true, false).get_parent() as Control
		assert_string_ends_with(String(numbers.find_child("carry", true, false).get_meta("said")), " over", language)
		assert_true(page.encloses(numbers.get_rect()), "%s: %s in %s" % [language, numbers.get_rect(), page])
		assert_eq(numbers.size.x, numbers.custom_minimum_size.x, "%s: no wider than laid out" % language)
		var tags := 0
		for card: Control in numbers.get_child(1).get_children():
			for tag: Panel in card.find_children("*", "Panel", true, false):
				tags += 1
				assert_true(card.get_global_rect().encloses(tag.get_global_rect()), "%s: the tag %s in its card %s" % [language, tag.get_global_rect(), card.get_global_rect()])
		assert_gt(tags, 0, "%s: the ring's share tagged" % language)
		pack.close()
		await get_tree().process_frame


## PIX-298: Tom's level-15 mage in Frostweave, with the longest names a
## piece can carry (deep-forged, two affixes: "Grande hache d'acier cendré
## des forges profondes de perspicacité") worn: no row is wider than its
## list in the pack (every tab), at the smithy's counter (every tab), the
## town's ledger with holdings and every fixture of the house, in either
## language. The pack's rows ran 75 px past its page in French, "E retirer"
## under the scrollbar, the Forge's 200 px.
func test_long_names_keep_to_their_lists() -> void:
	var saved := SaveCodec.parse_any(FileAccess.get_file_as_string("res://test/fixtures/frostweave_mage.json"))
	GameState.pack.gear.assign(saved["gear"])
	GameState.pack.equipped = saved["equipped"].duplicate()
	GameState.pack.items.merge(saved["inventory"])
	for trophy: String in Town.trophy_buffs():
		GameState.pack.items[trophy] = 1
	GameState.hero.jobs["smithing"]["level"] = 8
	GameState.settlement.properties.assign(["town_shop", "town_smith"])
	var screens: Array[Array] = []
	for index in InventoryScreen.TABS.size():
		screens.append(["pack " + String(InventoryScreen.TABS[index][0]), func() -> Screen:
			var pack: Screen = InventoryScreen.new()
			pack.tab = index
			return pack])
	for tab: String in ["Buy", "Sell", "Forge", "Salvage", "Reforge", "Quench"]:
		screens.append(["smithy " + tab, func() -> Screen:
			GameState.trade.stall_shop = Economy.shop_at("town_smith")
			var counter: Screen = ShopScreen.new()
			counter.start_tab = tab
			return counter])
	# Odo's home improvements (PIX-628), their tags and names in French too.
	screens.append(["odo Home", func() -> Screen:
		GameState.trade.stall_shop = Economy.shop_at("town_shop")
		GameState.settlement.house["owned"] = true
		var counter: Screen = ShopScreen.new()
		counter.start_tab = "Home"
		return counter])
	screens.append(["town hall", func() -> Screen: return TownHallScreen.new()])
	for mode: String in ["storage", "workbench", "trophies", "nook"]:
		screens.append(["house " + mode, func() -> Screen:
			var fixture: Screen = HomeScreen.new()
			fixture.mode = mode
			return fixture])
	var out: Array[String] = []
	for language in LANGUAGES:
		Text.apply(language)
		for entry: Array in screens:
			var view := SubViewport.new()
			view.size = VIEWS[0]
			view.disable_3d = true
			add_child(view)
			var screen: Screen = entry[1].call()
			view.add_child(screen)
			await wait_process_frames(3)
			for line in Layout.overflows(view, Vector2(VIEWS[0])):
				out.append("%s %s: %s" % [entry[0], language, line])
			screen.close()
			view.queue_free()
			await get_tree().process_frame
	assert_eq(out.size(), 0, "\n".join(out))


func test_the_reachs_page_fits_every_view() -> void:
	# A hero who has walked the whole Reach: every region on the page, every
	# name on it, in both languages.
	var discovered: Dictionary = GameState.world.discovered
	GameState.world.discovered = {}
	Atlas.walk_all(GameState.world.discovered)
	var out := await _fits(["map, the Reach"] as Array[String])
	GameState.world.discovered = discovered
	assert_eq(out.size(), 0, "\n".join(out))


## PIX-388: a screen's tabs stand on its page's top edge, side by side and
## never on each other, clear of its corners: the last ends INSET in from
## the right one (the pack's « Artisanat » ran onto it), the first no
## nearer the left one than INSET less the kit tab's clear shoulder (4), in
## either language, with the kit and drawn without it. The counter's
## tabs over its goods, the smithy's over its wide page.
func test_tabs_stand_apart_on_their_pages_edge() -> void:
	var screens: Array[Array] = [
		["pack", InventoryScreen.PAGE, func() -> Screen: return InventoryScreen.new()],
		["store", ShopScreen.GOODS, func() -> Screen:
			GameState.trade.stall_shop = Economy.shop_at("town_shop")
			return ShopScreen.new()],
		["smithy", ShopScreen.WIDE, func() -> Screen:
			GameState.trade.stall_shop = Economy.shop_at("town_smith")
			var counter: Screen = ShopScreen.new()
			counter.start_tab = "Forge"
			return counter],
		["journal", Rect2(JournalScreen.AT, JournalScreen.SIZE), func() -> Screen: return JournalScreen.new()],
		["codex", CodexScreen.CARD, func() -> Screen: return CodexScreen.new()],
		["options", OptionsScreen.PAGE, func() -> Screen: return OptionsScreen.new()],
	]
	for language in LANGUAGES:
		Text.apply(language)
		for entry: Array in screens:
			var view := SubViewport.new()
			view.size = VIEWS[0]
			view.disable_3d = true
			add_child(view)
			var screen: Screen = entry[2].call()
			view.add_child(screen)
			await wait_process_frames(3)
			var page: Rect2 = entry[1]
			var row: Array = screen.tab_buttons if screen is ShopScreen else (screen.tab_row if screen is InventoryScreen else screen.tabs_row).get_children()
			var said := "%s %s" % [entry[0], language]
			assert_gt(row.size(), 1, said)
			for index in row.size():
				var tab := (row[index] as Control).get_global_rect()
				assert_eq(tab.end.y, page.position.y, "%s: tab %d on the page's top edge" % [said, index])
				if index + 1 < row.size():
					assert_true(tab.end.x <= (row[index + 1] as Control).get_global_rect().position.x, "%s: tab %d clear of the next" % [said, index])
			assert_true((row[0] as Control).get_global_rect().position.x >= page.position.x + UiStyle.INSET - 4, "%s: clear of the left corner" % said)
			assert_true((row[-1] as Control).get_global_rect().end.x <= page.end.x - UiStyle.INSET, "%s: clear of the right corner, %s" % [said, (row[-1] as Control).get_global_rect()])
			screen.close()
			view.queue_free()
			await get_tree().process_frame


## PIX-565: Hilda's tabs are one strip, in one place whatever tab is open,
## at both text sizes and in either language: each on the pages' top edge
## and touching the one before, the last ending inside the pages. Kept each
## to one page's edge at Buy and Sell (PIX-543: the fifth stood over the
## card's corner), five broke in two there, three over the goods and two
## over the card, and came together again at Forge. All seven here: a
## smith of level 8 reforges, a piece from the deep is quenched.
func test_the_smithys_tabs_are_one_strip_on_every_tab() -> void:
	var before: bool = GameState.settings.large_text
	GameState.hero.jobs["smithing"]["level"] = 8
	var deep := InventoryState.create_gear("iron_sword")
	deep["deep"] = 1
	GameState.pack.gear.append(deep)
	GameState.trade.stall_shop = Economy.shop_at("town_smith")
	for large: bool in [false, true]:
		GameState.settings.large_text = large
		for language in LANGUAGES:
			Text.apply(language)
			var counter := ShopScreen.new()
			add_child_autofree(counter)
			await wait_process_frames(3)
			assert_eq(counter.tabs.size(), 7, "every tab Hilda has: %s" % [counter.tabs])
			var first: Array[Rect2] = []
			for at in counter.tabs.size():
				counter.switch(at)
				await wait_process_frames(2)
				var said := "%s%s, on %s" % [language, " large" if large else "", counter.tabs[at]]
				var strip: Array[Rect2] = []
				for button in counter.tab_buttons:
					strip.append(button.get_global_rect())
				for index in strip.size():
					assert_almost_eq(strip[index].end.y, ShopScreen.GOODS.position.y, 0.01, "%s: tab %d on the pages' top edge" % [said, index])
					if index > 0:
						assert_almost_eq(strip[index].position.x, strip[index - 1].end.x + ShopScreen.TAB_GAP, 0.01, "%s: tab %d touching the one before" % [said, index])
				assert_almost_eq(strip[0].position.x, ShopScreen.GOODS.position.x + UiStyle.INSET, 0.01, "%s: from the first page's corner" % said)
				assert_true(strip[-1].end.x <= ShopScreen.PACK.end.x - UiStyle.INSET, "%s: ends inside the pages, %s" % [said, strip[-1]])
				if at == 0:
					first = strip
				else:
					assert_eq(strip, first, "%s: where it stood on %s" % [said, counter.tabs[0]])
	GameState.settings.large_text = before
	Text.apply("en")


## PIX-543: the journal's page stands as high as the title, whose foot sat on
## the first tab: its tabs start a gap past the title's words.
func test_the_journals_tabs_stand_past_its_title() -> void:
	for language in LANGUAGES:
		Text.apply(language)
		var journal := JournalScreen.new()
		add_child_autofree(journal)
		await wait_process_frames(3)
		var title: Label = journal.get_children().filter(func(child: Node) -> bool: return child is Label)[0]
		assert_gte(journal.tabs_row.get_global_rect().position.x, title.position.x + Layout.words_width(title) + UiStyle.GAP, language)
	Text.apply("en")


## PIX-488: the hall's card starts on the chosen work's word, so a card that
## runs long (large text, French) never hides what a work does under its foot.
func test_the_halls_card_starts_on_the_chosen_work() -> void:
	var screen: Screen = TownHallScreen.new()
	add_child(screen)
	await wait_process_frames(2)
	# It opens with no row chosen (PIX-486): the village's own word first.
	assert_true(screen._chosen_project().is_empty(), "none chosen as it opens")
	screen._select(0)
	assert_false(screen._chosen_project().is_empty(), "a work is chosen")
	assert_true(screen.info.text.begins_with(String(screen._chosen_project().get("name", "?"))), screen.info.text)
	screen._select(1)
	assert_true(screen.info.text.begins_with(String(screen._chosen_project().get("name", "?"))), screen.info.text)
	screen.close()
	await get_tree().process_frame


## PIX-657: at the Town the board's eleven rows ran past its window, the
## last cut through its name; in French « Parterres de fleurs » wraps onto
## two lines, and a window sized by the first row's height still ended
## through « Les cuves de Mira ». The window starts on a row's top and ends
## on a row's foot, in either language and text size, at every row chosen.
func test_the_halls_list_ends_on_a_whole_row() -> void:
	var tier := GameState.settlement.town_tier
	var projects := GameState.settlement.projects.duplicate()
	var before: bool = GameState.settings.large_text
	GameState.settlement.town_tier = 3
	GameState.settlement.projects.assign(Town.projects_through(3))
	for large: bool in [false, true]:
		GameState.settings.large_text = large
		for language in LANGUAGES:
			Text.apply(language)
			var screen: TownHallScreen = TownHallScreen.new()
			add_child(screen)
			await wait_process_frames(3)
			var said := "%s%s" % [language, " large" if large else ""]
			assert_gt(screen.list.size.y, LedgerScreen.LIST.size.y, "%s: more rows than the page holds" % said)
			var heights := {}
			for row: Control in screen.list.get_children():
				heights[row.size.y] = true
			if language == "fr":
				assert_gt(heights.size(), 1, "%s: a row wrapped" % said)
			assert_true(_whole_rows(screen.scroll, LedgerScreen.LIST.size.y), "%s: as it opens" % said)
			for index in screen.rows.size() + 1:
				screen._select(index)
				await wait_process_frames(3)
				var chosen := (screen.list.get_child(screen.selected) as Control).get_global_rect()
				assert_true(_whole_rows(screen.scroll, LedgerScreen.LIST.size.y), "%s: row %d chosen, from %d" % [said, screen.selected, screen.scroll.scroll_vertical])
				assert_true(screen.scroll.get_global_rect().grow(0.5).encloses(chosen), "%s: row %d in sight" % [said, screen.selected])
			screen.close()
			await get_tree().process_frame
	GameState.settings.large_text = before
	Text.apply("en")
	GameState.settlement.town_tier = tier
	GameState.settlement.projects.assign(projects)


## Whether `scroll`'s window, no taller than `room`, starts on a row's top
## and ends on a row's foot.
func _whole_rows(scroll: ScrollContainer, room: float) -> bool:
	var top := float(scroll.scroll_vertical)
	var foot := top + scroll.size.y
	var starts := false
	var ends := false
	for row: Control in scroll.get_child(0).get_children():
		starts = starts or absf(row.position.y - top) < 0.5
		ends = ends or absf(row.get_rect().end.y - foot) < 0.5
	return starts and ends and scroll.size.y <= room + 0.5


## PIX-540: the age's perks read mid-sentence and keep their people's
## capitals (lower-cased whole, they said "odo pays", "hilda forges").
func test_the_halls_perks_name_people_with_capitals() -> void:
	Text.apply("en")
	var screen: Screen = TownHallScreen.new()
	add_child(screen)
	await wait_process_frames(2)
	assert_string_contains(screen.info.text, "When it's done: every door open again")
	assert_string_contains(screen.info.text, "; Odo pays a tenth more, Hilda forges and Vex brews")
	screen.close()
	await get_tree().process_frame
