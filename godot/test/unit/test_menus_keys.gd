extends GutTest
## The menus' keys do what their footers say (PIX-484, PIX-487): a footer
## names only the keys that act where the choice stands (the counter while
## it asks how many, the pack's Craft tab, a save's slot by what it holds,
## the stats with or without points, each of Options' rows); E on another
## hero's slot from the title plays them at once; on a key's row in Options
## left and right cross to the other column and only E arms a rebind, and E
## leaves a volume alone; Large reading text grows every reading text; and
## a pad's right stick pages a card that runs long, the footer in its caps.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const DIR := "user://test_menus_keys"

var _lent: Node
var _kept := {}
var _screen: Screen


## Saves that say when they would start the world over, and don't.
class QuietSaves extends "res://scripts/saves_screen.gd":
	var reloaded := false

	func reload_world() -> void:
		reloaded = true


func before_each() -> void:
	Controls.apply({})
	Text.apply("en")
	var settings := GameState.settings
	_kept = {
		"hero": GameState.hero, "pack": GameState.pack, "settlement": GameState.settlement,
		"progression": GameState.progression, "dirty": GameState.dirty, "slots": GameState.slots,
		"slot": GameState.slot, "standing_in": GameState.standing_in, "title_seen": GameState.title_seen,
		"stall": GameState.trade.stall_shop, "large": settings.large_text, "read_only": settings.read_only,
		"music": settings.music_volume, "bindings": settings.bindings, "reduce_motion": settings.reduce_motion,
	}
	settings.read_only = true
	# Laid out where they settle, not 10 px down mid-entrance.
	settings.reduce_motion = true
	_lent = GameStateScript.new()
	_lent.new_game("Robin", "warrior")
	GameState.hero = _lent.hero
	GameState.pack = _lent.pack
	GameState.settlement = _lent.settlement
	GameState.progression = _lent.progression


func after_each() -> void:
	if is_instance_valid(_screen):
		_screen.close()
	_screen = null
	for key: String in ["hero", "pack", "settlement", "progression", "slots", "slot", "standing_in", "title_seen"]:
		GameState.set(key, _kept[key])
	GameState.dirty = _kept["dirty"]
	GameState.trade.stall_shop = _kept["stall"]
	var settings := GameState.settings
	settings.large_text = _kept["large"]
	settings.music_volume = _kept["music"]
	settings.bindings = _kept["bindings"]
	settings.reduce_motion = _kept["reduce_motion"]
	settings.read_only = _kept["read_only"]
	Controls.apply(settings.bindings)
	Controls.pad = false
	Controls._page_held = 0
	_lent.free()
	if DirAccess.dir_exists_absolute(DIR):
		for file in DirAccess.get_files_at(DIR):
			DirAccess.remove_absolute("%s/%s" % [DIR, file])
		DirAccess.remove_absolute(DIR)
	await get_tree().process_frame
	get_tree().paused = false


func _open(screen: Screen) -> Screen:
	if is_instance_valid(_screen):
		_screen.close()
	_screen = screen
	add_child(screen)
	return screen


## What a footer says: its caps and its words, in order.
func _says(footer: Node) -> Array:
	return footer.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)


func _action(action: StringName) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	return event


## The pad's right stick at `value` (1 down, -1 up, 0 let go).
func _stick(value: float) -> InputEventJoypadMotion:
	var push := InputEventJoypadMotion.new()
	push.axis = JOY_AXIS_RIGHT_Y
	push.axis_value = value
	return push


func _counter(tab: String, at := "town_shop") -> ShopScreen:
	GameState.trade.stall_shop = Economy.shop_at(at)
	GameState.pack.items.merge({"forest_herb": 10})
	var counter := ShopScreen.new()
	counter.start_tab = tab
	_open(counter)
	return counter


# ---- PIX-487: a pad pages a card ------------------------------------------------

func test_the_right_stick_pages_once_a_push() -> void:
	assert_eq(Controls.paged(_stick(1.0)), 1, "pushed down: a page on")
	assert_eq(Controls.paged(_stick(0.9)), 0, "still held: no second page")
	assert_eq(Controls.paged(_stick(0.0)), 0, "let go")
	assert_eq(Controls.paged(_stick(-1.0)), -1, "pushed up: a page back")
	assert_eq(Controls.paged(_stick(0.2)), 0, "its drift is no push")
	Controls._page_held = 0
	assert_eq(Controls.paged(_stick(0.55)), 1, "a slow push, just past the mark")
	assert_eq(Controls.paged(_stick(0.45)), 0, "trembling back under it")
	assert_eq(Controls.paged(_stick(0.55)), 0, "and over again: still the one push")
	assert_eq(Controls.paged(_stick(0.2)), 0, "let go, lower than it was pushed")
	assert_eq(Controls.paged(_stick(0.55)), 1, "the next push pages")
	assert_eq(Controls.paged(_stick(-0.4)), 0, "half back the other way lets it go")
	assert_eq(Controls.paged(_stick(0.4)), 0, "and half a push is none")
	assert_eq(Controls.paged(_stick(0.8)), 1)
	var left := _stick(1.0)
	left.axis = JOY_AXIS_LEFT_Y
	assert_eq(Controls.paged(left), 0, "the left stick is the rows'")
	var key := InputEventKey.new()
	key.keycode = KEY_PAGEDOWN
	key.pressed = true
	assert_eq(Controls.paged(key), 1, "Page Down as ever")


func test_a_stick_let_go_in_the_world_is_let_go_at_the_next_screen() -> void:
	assert_eq(Controls.paged(_stick(1.0)), 1, "a page, and the screen closes on the push")
	# No screen reads the stick now: the game's own ear hears it let go.
	Controls.note_device(_stick(0.0))
	assert_eq(Controls.paged(_stick(1.0)), 1, "the next screen's first push pages")
	Controls.note_device(_stick(0.9))
	assert_eq(Controls.paged(_stick(1.0)), 0, "held is still held")
	var left := _stick(0.0)
	left.axis = JOY_AXIS_LEFT_Y
	Controls.note_device(left)
	assert_eq(Controls.paged(_stick(1.0)), 0, "and the left stick at rest lets nothing go")


func test_a_long_card_pages_by_the_stick_and_the_footer_wears_the_hands_caps() -> void:
	GameState.settings.large_text = true
	GameState.hero.stat_points = 0
	var stats := _open(StatsScreen.new()) as StatsScreen
	# A card of the big type that surely runs past its window.
	stats.info.text = "\n".join(range(40).map(func(line: int) -> String: return "Line %d" % line))
	await wait_process_frames(3)
	assert_true(Layout.runs_long(stats.info_scroll))
	assert_has(_says(stats.footer), "PgDn", "the keyboard's caps first")
	Controls.note_device(_stick(1.0))
	stats._unhandled_input(_stick(1.0))
	assert_gt(stats.info_scroll.scroll_vertical, 0, "the stick pushed down pages the card")
	var caps := _says(stats.footer)
	assert_has(caps, "R↓", "and the footer names the pad's")
	assert_does_not_have(caps, "PgDn", "with no keyboard cap for paging")
	assert_does_not_have(caps, "PgUp")
	var key := InputEventKey.new()
	key.keycode = KEY_PAGEUP
	key.pressed = true
	Controls.note_device(key)
	stats._unhandled_input(key)
	assert_eq(stats.info_scroll.scroll_vertical, 0, "Page Up brings it back")
	assert_has(_says(stats.footer), "PgUp", "and the keyboard's caps with it")


# ---- PIX-484: Large reading text grows every reading text ---------------------------

func test_large_reading_text_grows_every_reading_text() -> void:
	GameState.settings.large_text = true
	var counter := _counter("Buy")
	assert_gte(counter.about.get_theme_font_size("font_size"), 24, "the counter's card")
	assert_gte((counter.sheet("says").get_node("said") as Label).get_theme_font_size("font_size"), 20, "and what its keeper says (PIX-639)")
	counter.close()
	# PIX-657: PIX-639 grew the counter's line under its card alone; the
	# ledgers' (the projects board, the bounty board, the bank, the house)
	# kept their small one under their grown cards.
	for ledger: LedgerScreen in [TownHallScreen.new(), BountyScreen.new()]:
		_open(ledger)
		ledger.status.text = "Funded."
		ledger._tell()
		for label: Label in [ledger.info, ledger.sheet("news").find_children("*", "Label", true, false)[0]]:
			assert_gte(label.get_theme_font_size("font_size"), 24, "%s: what it tells and its slip" % ledger.get_script().get_global_name())
		ledger.close()
	var pack := _open(InventoryScreen.new()) as InventoryScreen
	assert_gte(pack.about.get_theme_font_size("font_size"), 24, "the pack's description")
	pack.close()
	GameState.progression.quests.merge({"slime_trouble": {"progress": 2, "done": false}})
	var journal := _open(JournalScreen.new()) as JournalScreen
	assert_eq(journal.quests.detail.get_theme_font_size("font_size"), UiStyle.BIG, "the journal's quest text")
	journal.close()
	var skills := _open(SkillsScreen.new()) as SkillsScreen
	assert_eq(skills.details.get_theme_font_size("font_size"), UiStyle.BIG, "the words of the skill chosen")
	var foot := Book.box(Book.marks("skills")["card"]["button"])
	assert_gte(skills.reader.size.y, Layout.line_of(skills.reader), "a line of them at least")
	assert_lte(skills.reader.position.y + skills.reader.size.y, foot.position.y, "over what E does, not on it")


func test_a_description_keeps_its_window_and_pages_past_it() -> void:
	var label := UiStyle.label("", 14, UiStyle.INK)
	var reader := Layout.reader(label, 300.0)
	add_child_autofree(reader)
	Layout.read(reader, "One line.", 3)
	var line := reader.custom_minimum_size.y
	assert_gt(line, 0.0)
	Layout.read(reader, "", 3)
	assert_eq(reader.custom_minimum_size.y, 0.0, "no words, no room")
	Layout.read(reader, "", 3, 2)
	assert_eq(reader.custom_minimum_size.y, 2 * line, "or the least it keeps, where the page mustn't move")
	Layout.read(reader, " ".join(range(200).map(func(_at: int) -> String: return "words")), 3)
	assert_eq(reader.custom_minimum_size.y, 3 * line, "never more than its most")
	await wait_process_frames(3)
	assert_true(Layout.runs_long(reader), "the rest pages")
	assert_lt(label.size.x, 300.0, "beside its scrollbar")


# ---- PIX-484: footers name only the keys that act ----------------------------------

func test_the_counters_footer_is_the_questions_while_it_asks_how_many() -> void:
	var counter := _counter("Sell")
	counter._select(counter.rows.find_custom(func(row: Dictionary) -> bool: return row.get("stack", "") == "forest_herb"))
	var before := _says(counter.footer)
	assert_has(before, "sell a stack", "Z on a stack")
	assert_has(before, "tabs")
	counter.selling.ask(10)
	var asking := _says(counter.footer)
	for word: String in ["how many", "all", "sell", "keep"]:
		assert_has(asking, word)
	for word: String in ["tabs", "choose", "sell a stack", "close"]:
		assert_does_not_have(asking, word, "nothing the question doesn't take")
	counter.selling.cancel()
	assert_has(_says(counter.footer), "close", "put down, the counter's keys again")
	counter.switch(0)
	assert_does_not_have(_says(counter.footer), "sell a stack", "no Z where nothing sells")


## PIX-570: a sale shelves a buy-back row at the top of Buy, and the tab
## came back on the place its choice had stood at, now another thing's: with
## the deed chosen, one sale lit the rug above it, and the next E bought
## the rug. The thing chosen is kept, and E buys it.
func test_after_a_sale_e_buys_the_row_left_chosen() -> void:
	var counter := _counter("Buy")
	GameState.pack.gold = 500
	counter._select(3)
	var chosen: Dictionary = counter.rows[3]
	counter.switch(1)
	counter._select(counter.rows.find_custom(func(row: Dictionary) -> bool: return row.get("stack", "") == "forest_herb"))
	counter.selling.ask(3)
	counter._command(_action("interact")).call()
	assert_eq(GameState.trade.sold_here.size(), 1, "three herbs sold, on the shelf")
	counter.switch(0)
	assert_eq(counter.rows[0]["tag"], "sold", "the buy-back row over the goods")
	assert_eq(counter.selected, 4, "a row down, with the thing")
	assert_eq(counter.rows[counter.selected]["key"], chosen["key"], "the thing chosen before the sale")
	var lit := counter.sheet("shelves").get_children().filter(func(node: Node) -> bool:
		return node is Label and (node as Label).text.replace("\n", " ") == chosen["label"] and (node as Label).get_theme_color("font_color") == UiStyle.LAMP)
	assert_eq(lit.size(), 1, "and it is the good drawn chosen")
	var gold := GameState.pack.gold
	counter._command(_action("interact")).call()
	assert_eq(GameState.pack.gold, gold - int(chosen["cost"]), "E buys it, at its price")
	assert_eq(counter.status.text, "Bought %s." % chosen["label"])
	assert_eq(counter.rows[counter.selected]["key"], chosen["key"], "still chosen after")


## PIX-570: the choice is the thing on every tab, across A/D and through a
## list that changes under it. Selling the last junk of a stack takes the
## "Sell all junk" row from over it: the stack stays chosen (the place
## alone chose the thing under it, which the next E sold). Once the thing
## is gone, the place it stood at.
func test_the_chosen_thing_is_kept_across_tabs_and_a_changed_list() -> void:
	var counter := _counter("Sell")
	var herbs := func() -> int: return counter.rows.find_custom(func(row: Dictionary) -> bool: return row.get("stack", "") == "forest_herb")
	assert_eq(counter.rows[0]["key"], "junk", "four herbs past what crafting keeps")
	var at: int = herbs.call()
	counter._select(at)
	counter.selling.ask(4)
	counter._act()
	assert_ne(counter.rows[0]["key"], "junk", "the lot's row gone")
	assert_eq(herbs.call(), at - 1, "the herbs a row up")
	assert_eq(counter.selected, at - 1, "and chosen still")
	counter.switch(0)
	counter._select(2)
	var ware: String = counter.rows[2]["key"]
	counter.switch(1)
	assert_eq(counter.rows[counter.selected].get("stack", ""), "forest_herb", "Sell kept its own across A/D")
	counter.switch(0)
	assert_eq(counter.rows[counter.selected]["key"], ware, "and Buy its own")
	counter.switch(1)
	counter.selling.ask(6)
	counter._act()
	assert_eq(herbs.call(), at - 1, "the story's first brew takes one: asked again")
	counter._act()
	assert_eq(herbs.call(), -1, "the last herbs sold")
	assert_eq(counter.selected, mini(at - 1, counter.rows.size() - 1), "the place, once the thing is gone")


## PIX-612: X asked "Press X again" and Z dropped the sword; so did X once
## a step off the row and back had cleared the question. A drop for good
## answers only its own key's question, and only while it is shown.
func test_a_drop_for_good_answers_only_the_question_shown() -> void:
	var piece := InventoryState.create_gear("iron_sword")
	GameState.pack.gear.append(piece)
	var pack := _open(InventoryScreen.new()) as InventoryScreen
	var here := func() -> bool: return not GameState.pack.gear_by_uid(piece["uid"]).is_empty()
	pack._select(pack.rows.find_custom(func(row: Dictionary) -> bool: return row["kind"] == "gear" and row["piece"]["uid"] == piece["uid"]))
	assert_gt(pack.rows.size(), 1, "a row to step to")
	pack._command(_action("drop")).call()
	assert_string_contains(pack.status.text, "Press X again")
	pack._command(_action("drop_all")).call()
	assert_true(here.call(), "Z doesn't answer X's question")
	assert_string_contains(pack.status.text, "Press Z again", "it asks its own")
	pack._command(_action("drop")).call()
	assert_true(here.call(), "nor X Z's")
	pack._command(_action("move_down")).call()
	pack._command(_action("move_up")).call()
	assert_eq(pack.status.text, "", "a step off the row and back clears the question")
	pack._command(_action("drop")).call()
	assert_true(here.call(), "and a question no longer shown confirms nothing")
	pack._command(_action("drop")).call()
	assert_false(here.call(), "X twice, the question shown: the sword goes")


## X threw a potion away without a word. All that isn't junk asks first.
func test_a_potion_asks_before_it_is_dropped_and_junk_does_not() -> void:
	GameState.pack.items = {"potion_hp": 3, "old_boot": 2, "forest_herb": 7}
	var pack := _open(InventoryScreen.new()) as InventoryScreen
	var drop := func(item_id: String, key: String) -> int:
		pack._select(pack.rows.find_custom(func(row: Dictionary) -> bool: return row.get("item_id", "") == item_id))
		pack._command(_action(key)).call()
		return int(GameState.pack.items.get(item_id, 0))
	assert_eq(drop.call("potion_hp", "drop"), 3, "asked, not dropped")
	assert_string_contains(pack.status.text, "Drop 1\u00a0×\u00a0Health Potion for good? Press X again.")
	pack._command(_action("drop")).call()
	assert_eq(GameState.pack.items["potion_hp"], 2, "one goes on the second")
	assert_eq(drop.call("forest_herb", "drop"), 6, "the one herb past what crafts keep is junk")
	assert_eq(drop.call("forest_herb", "drop"), 6, "the next isn't")
	assert_eq(drop.call("old_boot", "drop_all"), 0, "two old boots: junk whole")


## Vex's cauldron opened on the Antidote while only a Health Potion counted.
func test_craft_opens_on_what_a_quest_wants() -> void:
	var quest: Dictionary = Quests.all().filter(func(one: Dictionary) -> bool: return one["objective"].get("itemId", "") == "potion_hp" and one["objective"]["kind"] == "craft")[0]
	GameState.progression.quests[quest["id"]] = {"progress": 0, "done": false}
	var counter := _counter("Craft", "town_alchemist")
	assert_true(counter.resting)
	counter._command(_action("interact")).call()
	assert_eq(counter.rows[counter.selected]["recipe"]["itemId"], "potion_hp")
	var brews := counter.rows.filter(func(row: Dictionary) -> bool: return Brewing.is_brew(row["recipe"]))
	assert_eq(brews.map(func(row: Dictionary) -> String: return row["key"]), ["brew_potion_hp"], "the others are found, never listed")
	GameState.progression.quests[quest["id"]]["progress"] = 1
	assert_eq((counter.counters["Craft"] as CraftTab).wanted(), "", "made: nothing is wanted")
	for row: Dictionary in counter.counters["Craft"].rows():
		assert_string_contains(row["why_of"].call().replace("Still missing", "a seal you haven't got"), "a seal you haven't got", row["key"])
		assert_false(row["why_of"].call().contains("Vex"), "she doesn't say « Vex shows it » of herself: %s" % row["key"])


## Hilda hands over the reeds of a shield to weave « at my forge »: the tab of
## that name makes nothing. While she waits for it her counter opens on her
## bench's, the bench over it with the reeds in the pack; Esc comes back to
## that tab, whichever was walked past, and its E is the bench again. Vex's
## stall has her cauldron over it.
func test_a_counter_opens_where_what_its_keeper_waits_for_is_made() -> void:
	var benches := func(counter: ShopScreen) -> Array: return counter.get_children().filter(func(one: Node) -> bool: return one is BenchScreen and not one.is_queued_for_deletion())
	for giver: String in ["smith", "alchemist_vex"]:
		var shop_map := String(Npcs.by_id(giver, [])["mapId"])
		var quest: Dictionary = Quests.all().filter(func(one: Dictionary) -> bool: return one["giver"] == giver and one.has("gives") and one["objective"]["kind"] == "craft")[0]
		GameState.pack.items.clear()
		GameState.progression.quests[quest["id"]] = {"progress": 0, "done": false}
		var counter := _counter("", shop_map)
		var key := (counter.counters["Craft"] as CraftTab).wanted()
		assert_eq([benches.call(counter).size(), counter.tabs[counter.tab], counter.rows[counter.selected]["key"], counter.resting], [0, "Craft", key, false], "what it lacks, on the tab that makes it")
		counter.close()
		GameState.pack.items = Economy.recipe(key)["needs"].duplicate()
		counter = _counter("", shop_map)
		assert_eq(counter.tabs[counter.tab], "Craft")
		if giver == "smith":
			var under := func() -> Array: return benches.call(counter).map(func(bench: BenchScreen) -> String: return bench.recipe()["id"])
			assert_eq(under.call(), [key], "her bench, the shield under the hand")
			benches.call(counter)[0].close()
			counter.switch(counter.tabs.find("Craft") - 1)
			counter.switch(counter.tabs.find("Craft"))
			assert_eq([under.call(), counter.tabs[counter.tab]], [[key], "Craft"], "and not the tab walked past")
			benches.call(counter)[0].close()
			counter._act()
			assert_eq(under.call(), [key], "E there is the bench again")
		else:
			# In the brewery too, where the bench has only what is known.
			var stood := GameState.world.map_id
			GameState.world.map_id = shop_map
			(counter.counters["Craft"] as CraftTab).to_bench()
			GameState.world.map_id = stood
			var pots := counter.get_children().filter(func(one: Node) -> bool: return one is BrewScreen)
			var taught: String = Text.doc("brewing")["says"]["taught"]
			assert_eq(pots.map(func(pot: BrewScreen) -> String: return pot.word.text), [taught, taught], "her cauldron, and how a first brew is found")
		counter.close()
		GameState.progression.quests[quest["id"]] = {"progress": 1, "done": false}
		assert_eq([benches.call(_counter("", shop_map)).size(), _screen.tab], [0, 0], "made: the shelves again")


## Hilda asks for a ploughshare, her first lesson, and E at her counter bought
## a rusty sword: it opens on her bench for a lesson as for a quest.
func test_a_counter_opens_where_its_keepers_lesson_is_made() -> void:
	GameState.progression.story_seen.append("tale:smithing_1:begun")
	var counter := _counter("", "town_smith")
	var benches := counter.get_children().filter(func(one: Node) -> bool: return one is BenchScreen)
	assert_eq(benches.map(func(bench: BenchScreen) -> String: return bench.recipe()["id"]), ["craft_ploughshare"])
	benches[0].close()
	await get_tree().process_frame
	assert_false(counter.is_queued_for_deletion(), "nothing made: her shelves are still there to buy from")
	(counter.counters["Craft"] as CraftTab).open_awaited()
	GameState.pack.add_item("ploughshare")
	(counter.get_children().filter(func(one: Node) -> bool: return one is BenchScreen)[0] as BenchScreen).close()
	await get_tree().process_frame
	assert_true(not is_instance_valid(counter) or counter.is_queued_for_deletion(), "made, and come for it alone: one Esc leaves them both")
	assert_eq(_counter("", "town_smith").tab, 0, "made: the shelves again")


## Two tiny dots that took no press were all that told of more shelves.
func test_a_press_on_the_dots_turns_the_shelves() -> void:
	var counter := _counter("Buy", "town_smith")
	var goods := int(counter.marks["shelves"]["goods"])
	assert_gt(counter.rows.size(), goods, "more than one page of them")
	var middle: Array = counter.marks["shelves"]["pips"]["middle"]
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = (Vector2(middle[0], middle[1]) - ShopScreen.SHELVES.position) * Book.PX
	counter._on_shelves(press)
	assert_eq(counter.selected, goods, "the next page's first good")
	counter._on_shelves(press)
	assert_eq(counter.selected, 0, "and round to the first page")


## The shelves' footer says the way to the other tabs, as the lists' does.
func test_every_tab_says_how_to_reach_the_others() -> void:
	var counter := _counter("Buy", "town_smith")
	for name in counter.tabs:
		counter.switch(counter.tabs.find(name))
		assert_has(_says(counter.footer), "tabs", name)


## At Hilda's Salvage: E, E broke two pieces for good. A piece asks first,
## and once one is broken the next E only chooses.
func test_salvage_asks_and_leaves_nothing_chosen() -> void:
	var fine := InventoryState.create_gear("steel_axe")
	var worn := InventoryState.create_gear("iron_sword")
	var junk := InventoryState.create_gear("rusty_sword")
	GameState.pack.gear.assign([worn, fine, junk])
	GameState.pack.equipped = {"weapon": worn["uid"]}
	var counter := _counter("Salvage", "town_smith")
	var left := func() -> int: return GameState.pack.gear.size()
	var press := func() -> void: counter._command(_action("interact")).call()
	counter._select(counter.rows.find_custom(func(row: Dictionary) -> bool: return row["key"] == fine["uid"]))
	press.call()
	assert_eq(left.call(), 3)
	assert_string_contains(counter.status.text, "for good?")
	press.call()
	assert_eq(left.call(), 2, "the same again goes ahead")
	assert_true(counter.resting)
	press.call()
	assert_eq(left.call(), 2, "the next E chooses the next piece")
	press.call()
	assert_eq(left.call(), 1, "junk, and chosen: it goes without a question")


## The pack marks each piece not worn better, worse or mixed, by shape, and
## under the list the chosen one's numbers against what it would replace.
func test_the_pack_compares_a_piece_at_a_glance() -> void:
	var worse := InventoryState.create_gear("rusty_sword")
	var better := InventoryState.create_gear("iron_sword")
	better["affixes"] = {"strength": 2}
	GameState.pack.gear.append_array([worse, better])
	var worn := InventoryState.create_gear("iron_sword")
	GameState.pack.gear.append(worn)
	GameState.upkeep.equip(worn["uid"])
	var pack := _open(InventoryScreen.new()) as InventoryScreen
	var row_of := func(piece: Dictionary) -> int: return pack.rows.find_custom(func(row: Dictionary) -> bool: return row["kind"] == "gear" and row["piece"]["uid"] == piece["uid"])
	var mark := func(piece: Dictionary) -> String: return pack.verdict_mark(pack.rows[row_of.call(piece)])
	assert_eq(mark.call(better), "better")
	assert_eq(mark.call(worse), "worse")
	assert_eq(mark.call(worn), "postmark", "worn: stamped")
	pack._select(row_of.call(better))
	var numbers: Array = pack._card(pack.rows[pack.selected])["numbers"]
	assert_eq(numbers.map(func(one: Dictionary) -> String: return one["then"]), [str(HeroRules.attack(GameState.hero, GameState.pack) + 2), "+2"], "only what changes: the strength, and the attack it makes")
	assert_has(_says(pack.sheet("card")), "+2", "on the card")
	pack._select(row_of.call(worn))
	assert_does_not_have(_says(pack.sheet("card")), "+2", "nothing to set it against")


## PIX-569: with Talk / interact on R the pack's footer read "R equip / use
## ... R sort" and R only ever took the sword off. Sort moves to E, the key
## interact left, and the footer says so.
func test_talk_bound_to_r_leaves_the_pack_its_sort() -> void:
	var sorted := GameState.settings.pack_sort
	GameState.settings.bindings = Controls.rebind({}, "interact", KEY_R)
	Controls.apply(GameState.settings.bindings)
	var pack := _open(InventoryScreen.new()) as InventoryScreen
	await wait_process_frames(3)
	assert_has(_says(pack.sheet("order")), "E", "sort under E, over the list")
	var says := _says(pack.footer)
	assert_eq(says[says.find("take it off") - 1], "R", "what E does, under R")
	var press := func(key: Key) -> Callable:
		var event := InputEventKey.new()
		event.physical_keycode = key
		event.pressed = true
		return pack._command(event)
	assert_eq(press.call(KEY_R), Callable(pack, "_primary"), "R equips and uses")
	assert_eq(press.call(KEY_E), Callable(pack, "_sort"), "E sorts")
	press.call(KEY_E).call()
	assert_ne(GameState.settings.pack_sort, sorted, "and the pack is in its next order")
	GameState.settings.pack_sort = sorted


## PIX-572: the chest kept its choice by place. With no bread in the pack,
## taking a loaf brought its "Store" row in over the "Take" rows, the place
## lit that row, and the next E put the loaf back.
func test_the_chests_choice_stays_on_the_loaf_taken() -> void:
	GameState.settlement.house = {"owned": true, "storage": {"bread": 2, "potion_hp": 1}}
	GameState.pack.items.erase("bread")
	var chest := HomeScreen.new()
	chest.mode = "storage"
	_open(chest)
	var take := "Take %s" % Catalog.item_name("bread")
	var at := chest.rows.find_custom(func(row: Dictionary) -> bool: return row["label"] == take)
	chest._select(at)
	chest._command(_action("interact")).call()
	assert_eq(GameState.pack.items.get("bread", 0), 1, "one loaf taken")
	assert_eq(chest.selected, at + 1, "a row down, under the loaf's new Store row")
	assert_eq(chest.rows[chest.selected]["label"], take, "Take Bread Loaf still chosen")
	chest._command(_action("interact")).call()
	assert_eq(GameState.pack.items.get("bread", 0), 2, "the next E takes the other")
	assert_eq(GameState.settlement.house["storage"], {"potion_hp": 1})
	assert_eq(chest.selected, mini(at + 1, chest.rows.size() - 1), "the row gone, the place it stood at")
	chest._select(0)
	assert_eq(chest.selected, 0, "and W/S choose by place as ever")


## Everything one needn't carry goes in at the barrel's first row, and Z moves
## a whole stack where E moves one.
func test_the_barrel_takes_a_stack_or_everything_at_once() -> void:
	GameState.settlement.house = {"owned": true, "storage": {}}
	GameState.pack.items = {"wolf_pelt": 4, "gem": 3, "potion_hp": 2, "letter_hale": 1}
	var chest := HomeScreen.new()
	chest.mode = "storage"
	_open(chest)
	assert_false(chest.rows.any(func(row: Dictionary) -> bool: return String(row["label"]).contains(Catalog.item_name("letter_hale"))), "a quest's letter has no place there")
	assert_false(chest._command(_action("drop_all")).is_valid() and chest._has_all(), "nothing chosen, nothing for Z")
	chest._select(chest.rows.find_custom(func(row: Dictionary) -> bool: return row["label"] == "Store %s" % Catalog.item_name("wolf_pelt")))
	assert_string_contains(chest._footer(), "Z  all of it")
	chest._command(_action("drop_all")).call()
	assert_eq(GameState.settlement.house["storage"], {"wolf_pelt": 4}, "the whole stack")
	chest._select(0)
	assert_false("Z  all of it" in chest._footer(), "a row that is everything already")
	chest._command(_action("interact")).call()
	assert_eq(GameState.settlement.house["storage"], {"wolf_pelt": 4, "gem": 3})
	assert_eq(GameState.pack.items, {"potion_hp": 2, "letter_hale": 1})
	assert_string_contains(chest.status.text, "3")
	chest._command(_action("interact")).call()
	assert_eq(chest.status.text, "Nothing left here that wants putting away.")


## PIX-614 gave Furnish a page beside its list, and the nook, whose page
## said nothing, kept its list alone on the right (PIX-639). Every fixture
## of the house has its page.
func test_every_fixture_has_a_page_beside_its_list() -> void:
	GameState.settlement.house = {"owned": true, "storage": {}}
	for mode: String in ["storage", "trophies", "nook"]:
		var fixture := HomeScreen.new()
		fixture.mode = mode
		_open(fixture)
		assert_ne(fixture.info.text, "", "the %s's page beside its list" % mode)


func test_the_pack_says_what_its_keys_do_and_its_last_ribbon_is_the_trades() -> void:
	var pack := InventoryScreen.new()
	_open(pack)
	pack._switch(InventoryScreen.TABS.size() - 1)
	var over := pack.get_children().filter(func(node: Node) -> bool: return node is TradesScreen)
	assert_eq(over.size(), 1, "the notebook, over the pack")
	assert_eq(pack.tab, 0, "which stays where it was")
	over[0].free()
	GameState.pack.items["potion_hp"] = 3
	pack._refresh()
	pack._select(pack.rows.find_custom(func(row: Dictionary) -> bool: return row["item_id"] == "potion_hp"))
	# Laid out: the description's window knows whether its words run long.
	await wait_process_frames(3)
	for word: String in ["use", "drop", "drop all"]:
		assert_has(_says(pack.footer), word, "the pack's own keys on what it holds")
	assert_has(_says(pack.sheet("card")), "set key", "and on its card those of the quick slots")
	var caps := pack.sheet("card").find_children("*", "Control", true, false).filter(func(thing: Control) -> bool: return thing.has_meta(&"presses"))
	assert_eq(caps.map(func(cap: Control) -> int: return cap.get_meta(&"presses")), [KEY_H, KEY_G, KEY_N], "which a click presses too")
	assert_has(_says(pack.sheet("order")), "R", "and the sort's over the list")


## The page keys come before the pack's others, and the line still keeps on
## the desk, in either language.
func test_the_packs_keys_keep_on_the_desk() -> void:
	GameState.settings.large_text = true
	GameState.pack.items["potion_hp"] = 3
	for language: String in ["en", "fr"]:
		Text.apply(language)
		var pack := _open(InventoryScreen.new()) as InventoryScreen
		pack._select(pack.rows.find_custom(func(row: Dictionary) -> bool: return row["item_id"] == "potion_hp"))
		Layout.read(pack.reader, " ".join(range(200).map(func(_at: int) -> String: return "words")), 3)
		await wait_process_frames(3)
		assert_true(Layout.runs_long(pack.reader), "a description past its lines of the big type")
		var paged := _says(pack.footer)
		assert_has(paged, Text.t("read"), "the page keys")
		assert_has(paged, "drop all", "every key of the row still")
		var room := pack.footer.get_global_rect()
		assert_gte(room.position.x, 16.0, language)
		assert_lte(room.end.x, Touch.DESIGN.x - 16.0, "%s: on the desk" % language)
		assert_eq(Layout.footer_for(pack.reader, "A  one      B  two"), Layout.paged_footer("A  one      B  two"), "a screen with no shorter line keeps its own")
		pack.close()


func test_a_footer_closed_up_stands_in_the_canvas() -> void:
	# The first line of short hints too wide for the canvas: by less than
	# closing up its many gaps wins back.
	var row: HBoxContainer
	for hints in range(8, 60):
		row = UiStyle.screen_footer("      ".join(range(hints).map(func(_at: int) -> String: return "K  go")))
		if row.get_combined_minimum_size().x > 1280.0:
			break
		row.free()
	add_child_autofree(row)
	assert_gt(row.get_combined_minimum_size().x, 1280.0)
	await wait_process_frames(3)
	assert_lte(row.get_combined_minimum_size().x, 1280.0, "closed up, its words fit")
	assert_eq(row.size.x, 1280.0, "and it is the canvas's width again, its words about the middle")


func test_the_skills_footer_names_the_keys_the_card_takes() -> void:
	var hero := GameState.hero
	hero.level = 2
	hero.skill_points = 1
	var skills := _open(SkillsScreen.new()) as SkillsScreen
	var first: Vector2i = skills.cells.keys().filter(func(cell: Vector2i) -> bool: return Skills.can_buy(hero, skills.cells[cell]["entry"]))[0]
	skills.selected = first
	skills._layout()
	var open := _says(skills.footer)
	assert_has(open, "learn", "E on a skill a point can buy")
	assert_does_not_have(open, "set key", "no key takes a skill not yet known")
	assert_has(open, "forget")
	assert_true(GameState.training.buy_skill_node(skills.cells[first]["entry"]["id"]))
	skills._layout()
	var known := _says(skills.footer)
	assert_does_not_have(known, "learn", "learned: E has nothing more to do")
	assert_eq("set key" in known, skills.cells[first]["entry"]["kind"] == "active", "1-6 on a skill that is cast")
	assert_does_not_have(known, "walk")


func test_the_stats_footer_counts_the_points_and_drops_e_with_none() -> void:
	GameState.hero.stat_points = 3
	var stats := _open(StatsScreen.new()) as StatsScreen
	assert_has(_says(stats.footer), "spend a stat point (3 left)")
	assert_does_not_have(_says(stats.footer), "do it")
	assert_string_contains(stats.count.text, "3 stat points to spend")
	stats._act()
	assert_has(_says(stats.footer), "spend a stat point (2 left)", "counted down as they go")
	# PIX-542: the count over the acorns goes down with them.
	assert_string_contains(stats.count.text, "2 stat points to spend")
	assert_eq(stats.acorns.get_child_count(), 2, "an acorn each")
	GameState.hero.stat_points = 0
	stats._refresh()
	assert_eq(stats.count.text, "No points to spend")
	var none := _says(stats.footer)
	assert_does_not_have(none, Controls.say("{key:interact}"), "no E with nothing to spend")
	assert_has(none, "close")


func test_the_weapon_tag_is_ink_on_the_page_and_whole() -> void:
	var stats := _open(StatsScreen.new()) as StatsScreen
	await wait_process_frames(3)
	var tags: Array = stats.book.find_children("*", "Label", true, false).filter(func(label: Label) -> bool: return label.text == "Weapon")
	assert_eq(tags.size(), 1, "the stat the weapon in hand asks for")
	var tag: Label = tags[0]
	assert_eq(tag.get_theme_color("font_color"), UiStyle.FADED, "the page's own ink, no dark chip")
	assert_false(tag.get_parent() is Panel)
	assert_gte(tag.size.x, Layout.words_width(tag), "every letter of it")


func test_a_saves_pages_keys_follow_what_the_slot_holds() -> void:
	GameState.slots = SaveSlots.new(DIR)
	GameState.slot = GameState.NO_SLOT
	var game: Node = autofree(GameStateScript.new())
	game.new_game("Hrafna", "ranger")
	GameState.slots.write(1, game.to_dict())
	GameState.slots.write(2, game.to_dict())
	var saves := _open(SavesScreen.new()) as SavesScreen
	saves._select(0)
	for word: String in ["duplicate", "delete", "copy", "paste"]:
		assert_has(_says(saves._acts), word, "a hero's slot")
	assert_true(saves.begin.visible, "and the ribbon plays them")
	saves._select(2)
	var empty := _says(saves._acts)
	assert_has(empty, "paste", "an empty slot takes a code")
	for word: String in ["duplicate", "delete", "copy", "bring back"]:
		assert_does_not_have(empty, word, "and nothing else")
	assert_false(saves.begin.visible, "no one to play")
	saves._select(1)
	saves._delete()
	saves._delete()
	var deleted := _says(saves._acts)
	assert_has(deleted, "bring back", "R, while the deleted hero waits")
	assert_has(deleted, "R")
	saves._restore()
	assert_has(_says(saves._acts), "duplicate", "back, a hero's keys again")
	assert_true(saves.begin.visible)


func test_from_the_title_the_last_hero_is_last_played_and_e_on_another_plays_at_once() -> void:
	GameState.slots = SaveSlots.new(DIR)
	var mine: Dictionary = GameState.to_dict()
	var game: Node = autofree(GameStateScript.new())
	game.new_game("Tes", "ranger")
	GameState.slots.write(1, mine)
	GameState.slots.write(2, game.to_dict())
	GameState.slot = 1
	GameState.standing_in = false
	GameState.title_seen = false
	var saves := _open(QuietSaves.new()) as QuietSaves
	var words := _says(saves)
	assert_has(words, "bookmark: last played", "no one plays yet")
	assert_does_not_have(words, "bookmark: playing")
	saves._select(0)
	saves._delete()
	assert_eq(saves.said, "ask")
	assert_false("go back to the title" in saves.status.text, "already there")
	saves._keep()
	saves.close()
	GameState.title_seen = true
	saves = _open(QuietSaves.new()) as QuietSaves
	assert_has(_says(saves), "bookmark: playing", "over the world, the hero in hand plays")
	saves._delete()
	assert_string_contains(saves.status.text, "You'll go back to the title.")
	saves._keep()
	# E on the other hero, from the title: played, not handed back to it.
	GameState.title_seen = false
	saves._select(1)
	saves._continue()
	assert_true(saves.reloaded, "the world starts over round them")
	assert_true(GameState.title_seen, "past the title: no second Continue to press")
	assert_eq(GameState.hero.hero_name, "Tes")
	GameState.apply(mine)


# ---- PIX-484: Options' keys as said ----------------------------------------------

## Options open with the row labelled `label` chosen.
func _options(label: String) -> OptionsScreen:
	var options := _open(OptionsScreen.new()) as OptionsScreen
	for tab in OptionsScreen.TABS.size():
		var rows := options.rows_of(tab)
		for at in rows.size():
			if rows[at]["label"] == label:
				options.tab = tab
				options.selected = at
				options.on_tabs = false
	options._refresh()
	return options


func _chosen(options: OptionsScreen) -> Dictionary:
	return options.rows[options.selected]


## PIX-550: every tab and every row has a line saying what it is for, each
## row its own (the keys share theirs), with its French; the line under the
## rows is the tab's while the keys are on the tabs and the chosen row's once
## they are down among them, no taller than the page leaves it, in English
## and in French with Large reading text.
func test_options_say_what_each_tab_and_row_does() -> void:
	assert_eq(OptionsScreen.TAB_HELP.size(), OptionsScreen.TABS.size(), "a line a tab")
	var language := GameState.settings.language
	var large := GameState.settings.large_text
	var french := TranslationServer.get_translation_object("fr")
	var said := {}
	for wide: bool in [false, true]:
		GameState.settings.large_text = wide
		Text.apply("fr" if wide else "en")
		var options := _open(OptionsScreen.new()) as OptionsScreen
		for tab in OptionsScreen.TABS.size():
			assert_eq(options.help.text, Text.t(OptionsScreen.TAB_HELP[tab]), "%s: on the tabs, what the tab holds" % OptionsScreen.TABS[tab])
			await wait_process_frames(2)
			var room := Book.box(options.marks["help"]["box"])
			assert_true(room.encloses(options.help.get_global_rect()), "%s%s: the tab's line in its place" % [OptionsScreen.TABS[tab], " large, in French" if wide else ""])
			for at in options.rows_of(tab).size():
				options._command(_action(&"move_down")).call()
				var row := _chosen(options)
				var line := String(row.get("help", ""))
				assert_gt(line.length(), 20, "%s says what it does" % row["label"])
				assert_ne(String(french.get_message(line)), "", "%s: in French too" % row["label"])
				assert_eq(options.help.text, Controls.say(Text.t(line)), "%s: its line under the rows" % row["label"])
				assert_false("{key:" in options.help.text, "the key by its name")
				if not wide and not row.has("rebind"):
					assert_false(said.has(line), "%s: a line of its own" % row["label"])
					said[line] = true
				await wait_process_frames(2)
				assert_true(room.encloses(options.help.get_global_rect()), "%s%s: the line in its place, %s" % [row["label"], " large, in French" if wide else "", options.help.get_global_rect()])
				if options._slides(row):
					var name: Label = options.sheet("rows").get_child(at).get_node("label")
					assert_lt(name.position.x + float(name.get_meta("wide")), float(options.marks["rows"]["line"][0]) * Book.PX, "%s%s: its name clear of its slider" % [row["label"], " large, in French" if wide else ""])
			options.turn(1)
	GameState.settings.large_text = large
	Text.apply(language)


## PIX-546: Options open on their tabs, where left and right turn them (round
## past either end) and change nothing; down or E goes into the rows, and
## past the last (or up past the first) is the tabs again.
func test_options_open_on_their_tabs_and_the_rows_lead_back_to_them() -> void:
	var settings := GameState.settings
	var muted := settings.muted
	var options := _open(OptionsScreen.new()) as OptionsScreen
	assert_true(options.on_tabs, "the tabs chosen first")
	var lit := func() -> int: return options.tabs_row.get_children().filter(func(chip: Node) -> bool: return chip.get_meta("lit", false)).size()
	assert_eq(lit.call(), 1, "the chosen tab framed while the keys stand on the tabs")
	assert_has(_says(options.footer), "tabs")
	assert_does_not_have(_says(options.footer), "change", "nothing to change on the tabs")
	var seen: Array[String] = []
	for turn in OptionsScreen.TABS.size():
		seen.append(OptionsScreen.TABS[options.tab])
		var across := {}
		for row: Control in options.sheet("rows").get_children():
			across[row.position.x] = true
		assert_eq(across.size(), 2 if seen[-1] == "Controls" else 1, "%s: the keys alone fill two columns" % seen[-1])
		options._command(_action(&"move_right")).call()
	assert_eq(seen, ["Sound", "Display", "Access", "Controls"])
	assert_eq(options.tab, 0, "round to the first")
	options._command(_action(&"move_left")).call()
	assert_eq(OptionsScreen.TABS[options.tab], "Controls", "and back past it to the last")
	options._command(_action(&"move_right")).call()
	assert_eq(settings.muted, muted, "left and right on the tabs changed nothing")
	options._command(_action(&"interact")).call()
	assert_false(options.on_tabs, "E goes into the rows")
	assert_eq(lit.call(), 0, "and no tab framed once they are in the rows")
	assert_eq(String(_chosen(options)["label"]), "Sound")
	assert_has(_says(options.footer), "change")
	options._command(_action(&"move_up")).call()
	assert_true(options.on_tabs, "up past the first row: the tabs")
	options._command(_action(&"move_up")).call()
	assert_eq(String(_chosen(options)["label"]), "Soundtrack", "up from the tabs: the last row")
	options._command(_action(&"move_down")).call()
	assert_true(options.on_tabs, "down past the last: the tabs")
	var all: Array[String] = []
	for tab in OptionsScreen.TABS.size():
		for column in 2:
			# The keys stand closer: ten of them end on the page, and an eleventh is cut by its foot.
			assert_lte(options.rows_of(tab).filter(func(row: Dictionary) -> bool: return row.get("column", 0) == column).size(), 10 if OptionsScreen.TABS[tab] == "Controls" else 9, "%s: column %d ends on the page" % [OptionsScreen.TABS[tab], column])
		for row: Dictionary in options.rows_of(tab):
			all.append(row["label"])
	assert_eq(all.size(), options._build().size(), "every row on a tab")
	assert_has(all, "Rim light")


func test_on_a_key_row_left_and_right_cross_columns_and_only_e_rebinds() -> void:
	var options := _options("Move up")
	var says := _says(options.footer)
	assert_has(says, "other column")
	assert_has(says, "rebind")
	assert_does_not_have(says, "adjust")
	for action: StringName in [&"move_left", &"move_right"]:
		options.selected = options.rows.find_custom(func(row: Dictionary) -> bool: return row.get("rebind", "") == "move_up")
		options._command(_action(action)).call()
		assert_eq(options.listening, "", "%s arms no rebind" % action)
		assert_eq(int(_chosen(options).get("column", 0)), 1, "it crosses to the other column")
		assert_eq(String(_chosen(options)["label"]), "Your horse", "to the row level with it")
		options._command(_action(action)).call()
		assert_eq(String(_chosen(options)["label"]), "Move up", "and back")
	options = _options("Move up")
	options._command(_action(&"interact")).call()
	assert_eq(options.listening, "move_up", "E arms it")
	assert_has(_says(options.footer), "Press the new key")


func test_e_leaves_a_volume_alone_and_flips_a_switch() -> void:
	var settings := GameState.settings
	settings.music_volume = 0.5
	var options := _options("Music volume")
	assert_has(_says(options.footer), "adjust")
	assert_does_not_have(_says(options.footer), Controls.say("{key:interact}"), "no E named on a slider")
	options._command(_action(&"interact")).call()
	assert_almost_eq(settings.music_volume, 0.5, 0.001, "E does nothing to it")
	options._command(_action(&"move_right")).call()
	assert_almost_eq(settings.music_volume, 0.6, 0.001, "right raises it")
	options._command(_action(&"move_left")).call()
	assert_almost_eq(settings.music_volume, 0.5, 0.001, "left lowers it")
	options = _options("Large reading text")
	assert_has(_says(options.footer), "change")
	var was: bool = settings.large_text
	options._command(_action(&"interact")).call()
	assert_eq(settings.large_text, not was, "E flips a switch")
	options = _options("Reset keys to defaults")
	assert_has(_says(options.footer), "reset")


# ---- PIX-571: the playtest's nits on menus, lists and words ----------------------

## French names the keys in French, at the one place that names them: a
## key by its action, a key named outright in a footer, a key in a line.
## A pad still reads its own buttons.
func test_french_names_the_named_keys() -> void:
	assert_eq(Controls.key_label(KEY_SHIFT), "Shift")
	Text.apply("fr")
	assert_eq(Controls.key_label(KEY_SHIFT), "Maj")
	assert_eq(Controls.key_label(KEY_ESCAPE), "Échap")
	assert_eq(Controls.key_label(KEY_SPACE), "Espace")
	assert_eq(Controls.shown("Esc"), "Échap")
	assert_eq(Controls.shown("Enter"), "Entrée")
	# The page keys as a French keyboard prints them (PIX-590).
	assert_eq(Controls.shown("PgUp"), "Pg préc")
	assert_eq(Controls.key_label(KEY_PAGEDOWN), "Pg suiv")
	assert_eq(Controls.say("{key:dodge}", {}), "Maj", "a hint's key too")
	assert_eq(Controls.shown("E"), "E", "a letter is a letter")
	var cap: Keycap = autofree(UiStyle.keycap(Controls.shown("Esc")))
	var press := InputEventKey.new()
	press.keycode = KEY_ESCAPE
	press.pressed = true
	add_child(cap)
	cap._input(press)
	assert_gt(cap._dipped, 0.0, "the cap still dips under its key")
	Controls.pad = true
	assert_eq(Controls.shown("Esc"), "B")
	# What's worn agrees with any piece: « Épée rouillée » was « (porté) ».
	assert_eq(Text.t("  (worn)").strip_edges(), "(sur vous)")
	Text.apply("en")


## A counter's footer names no dead key: no E before a row is lit (the
## first E only chooses), neither rows' keys nor E on an empty tab.
func test_the_counters_footer_names_only_live_keys() -> void:
	var counter := _counter("Buy")
	assert_true(counter.resting)
	assert_does_not_have(_says(counter.footer), "buy", "no row lit: E buys nothing yet")
	assert_has(_says(counter.footer), "choose")
	counter._command(_action(&"move_down")).call()
	assert_has(_says(counter.footer), "buy", "a row lit")
	GameState.trade.stall_shop = Economy.shop_at("town_smith")
	GameState.pack.gear.assign(GameState.pack.gear.filter(func(piece: Dictionary) -> bool: return GameState.pack.is_equipped(piece["uid"])))
	var smithy := ShopScreen.new()
	smithy.start_tab = "Salvage"
	_open(smithy)
	assert_eq(smithy.rows.size(), 0, "nothing to break down")
	var says := _says(smithy.footer)
	assert_does_not_have(says, "choose")
	assert_does_not_have(says, "salvage")
	assert_has(says, "tabs")
	assert_has(says, "close")


## W from the first board is the last, as the pack's Craft tab turns, and
## its page of the shelves; the word about the thing left goes with it.
func test_a_counters_shelves_turn_and_forget_the_thing_left() -> void:
	# The City's Odo, his goods more than his page holds (PIX-628: the
	# furniture that filled it went).
	GameState.settlement.town_tier = Town.MAX_TIER
	var counter := _counter("Buy")
	counter._command(_action(&"move_up")).call()
	assert_eq(counter.selected, 0, "the first key only chooses")
	counter.status.text = "Still missing: 1 × Marsh Reed."
	counter._command(_action(&"move_up")).call()
	var goods := int(counter.marks["shelves"]["goods"])
	assert_eq(counter.shelves.shelf, (counter.rows.size() - 1) / goods, "up from the first board is the last page")
	assert_eq(counter.selected, ShopScreen.along(0, -1, counter.rows.size(), goods, 4), "its last column")
	assert_eq(counter.status.text, "", "what was said of the thing left is gone")
	counter._command(_action(&"move_down")).call()
	assert_eq(counter.selected, 0, "and down from the last the first")
	assert_eq(counter.shelves.shelf, 0)
	# Four of ten herbs are junk, in plain words.
	counter.switch(1)
	var herbs: Dictionary = counter.rows[counter.rows.find_custom(func(row: Dictionary) -> bool: return row.get("stack", "") == "forest_herb")]
	assert_eq(herbs["junk"], "Junk: 4 more than crafting needs, safe to sell.")


## Vex's two Elixirs and two Greater Health Potions say what each is made
## from; a recipe alone for its thing says nothing more.
func test_two_recipes_for_one_thing_are_told_apart() -> void:
	for brew: Dictionary in Brewing.all():
		Trades.keep("alchemy", brew["id"], Afternoons.GOOD, GameState.hero)
	GameState.trade.stall_shop = Economy.shop_at("town_alchemist")
	var counter := ShopScreen.new()
	counter.start_tab = "Craft"
	_open(counter)
	assert_eq(counter.tabs[counter.tab], "Craft")
	var seen := {}
	for row: Dictionary in counter.rows:
		var said := "%s %s" % [row["label"], row["tag"]]
		assert_false(seen.has(said), "%s twice" % said)
		seen[said] = true
	var tags := func(item: String) -> Array: return counter.rows.filter(func(row: Dictionary) -> bool: return row["icon"] == item).map(func(row: Dictionary) -> String: return row["tag"])
	assert_eq(tags.call("elixir"), ["from Mana Potion", "from Forest Herb, …"])
	assert_eq(tags.call("antidote"), [""], "one recipe: its name is enough")
	# What a recipe lacks is said under its own card, at E, and goes with it.
	var lacking := counter.rows.find_custom(func(row: Dictionary) -> bool: return not row["enabled"])
	counter._select(lacking)
	counter._act()
	assert_ne(counter.status.text, "", "said at once")
	assert_eq((counter.sheet("says").get_node("said") as Label).text, Text.t(counter.status.text), "by the keeper")
	counter._select(lacking + 1)
	assert_eq(counter.status.text, "", "gone from the next card")


## PIX-657: E on a piece tempered to its cap said « Not possible right
## now. »: it says the piece has had its last temper, and when more
## Smithing would take it further.
func test_a_piece_at_its_cap_says_so_at_the_forge() -> void:
	var piece := InventoryState.create_gear("iron_sword")
	piece["bonus"] = Economy.forge_cap_for(1)
	var top := InventoryState.create_gear("iron_sword")
	top["bonus"] = Economy.masterwork_max()
	GameState.pack.gear.append_array([piece, top])
	GameState.hero.jobs["smithing"]["level"] = 1
	GameState.trade.stall_shop = Economy.shop_at("town_smith")
	var counter := ShopScreen.new()
	counter.start_tab = "Forge"
	_open(counter)
	for entry: Array in [[piece, "It has had every temper Hilda can give it: +7. More Smithing takes it further."], [top, "It has had its last temper: +12 is as far as any piece goes."]]:
		counter._select(counter.rows.find_custom(func(row: Dictionary) -> bool: return row["key"] == entry[0]["uid"]))
		assert_eq(counter.rows[counter.selected]["price"], "max")
		counter._act()
		assert_eq(counter.status.text, entry[1])


## « The inn: work finished » wore the red of « Not enough gold ».
func test_a_ledger_tells_good_news_in_ink() -> void:
	GameState.pack.gold = 0
	var hall := _open(TownHallScreen.new()) as TownHallScreen
	var told := func() -> Color: return (hall.sheet("news").find_children("*", "Label", true, false)[0] as Label).get_theme_color("font_color")
	hall._select(0)
	hall._act()
	assert_eq(told.call(), UiStyle.LAMP, "too dear")
	hall.rows[0].merge({"enabled": true, "action": func() -> String: return "Funded."}, true)
	hall._act()
	assert_eq(told.call(), UiStyle.INK, "done")


## The Town Hall offered "E fund it" on a work already built.
func test_a_finished_work_asks_for_nothing() -> void:
	var works: Array = Town.age(Town.current_age(GameState.settlement))["projects"]
	GameState.settlement.projects.append(works[0]["id"])
	GameState.pack.items.clear()
	var hall := _open(TownHallScreen.new()) as TownHallScreen
	var row_of := func(work: Dictionary) -> int: return hall.rows.find_custom(func(row: Dictionary) -> bool: return row["project"] == work["id"])
	hall._select(row_of.call(works[0]))
	assert_does_not_have(_says(hall), "fund it")
	assert_eq(hall.status.text, "", "nor where its makings grow")
	hall._select(row_of.call(works[1]))
	assert_has(_says(hall), "fund it", "one still to build does")


## What is paid for on the square rises there: the board leaves by itself a
## breath after, nothing more paid for meanwhile. In the hall there is nothing
## to see yet, and it stays; so it does for a wish, up tomorrow.
func test_the_board_makes_way_for_what_it_built() -> void:
	var kept := GameState.world.map_id
	var hall: TownHallScreen
	for bought: Array in [["town", "odos_store", true], ["town_hall", "odos_store", false], ["town", "wish_bram_fence", false]]:
		GameState.settlement.town_tier = 1 if String(bought[1]).begins_with("wish") else 0
		GameState.settlement.projects.clear()
		GameState.reveals.clear()
		GameState.world.map_id = bought[0]
		GameState.pack.gold = 5000
		GameState.pack.items = {"marsh_reed": 9, "wolf_pelt": 9}
		hall = _open(TownHallScreen.new()) as TownHallScreen
		hall._select(hall.rows.find_custom(func(row: Dictionary) -> bool: return row["project"] == bought[1]))
		hall._act()
		var left := GameState.pack.gold
		assert_lt(left, 5000, "%s: paid for" % [bought])
		assert_false(hall.is_queued_for_deletion(), "%s: its line has its moment" % [bought])
		assert_ne(hall._command(_action(&"move_down")).is_valid(), bought[2], "%s: whether the keys still choose" % [bought])
		if bought[2]:
			hall._act()
			assert_eq(GameState.pack.gold, left, "one thing at a time")
		await get_tree().create_timer(TownHallScreen.LEAVES_S + 0.2).timeout
		assert_eq(not is_instance_valid(hall) or hall.is_queued_for_deletion(), bought[2], "%s: whether it leaves" % [bought])
	GameState.reveals.clear()
	GameState.world.map_id = kept


## The goal says "Rebuild Sela's inn": the board's first choice is the inn, and
## its first row when the story asks for no work.
func test_the_boards_first_choice_is_the_work_the_story_asks_for() -> void:
	GameState.settlement.town_tier = 0
	for asked: Array in [[{}, "odos_store"], [{"slime_trouble": {"progress": 3, "done": true}}, "the_inn"]]:
		GameState.progression.quests = asked[0]
		GameState.progression.story_seen.assign(["maren_tin"])
		var hall := _open(TownHallScreen.new()) as TownHallScreen
		assert_true(hall.resting, "nothing chosen yet")
		hall._command(_action(&"interact")).call()
		assert_eq(hall.rows[hall.selected]["project"], asked[1])


## A recipe's hint keeps its indent on every line it runs to.
func test_an_indented_line_keeps_its_indent_when_it_wraps() -> void:
	var label: Label = autofree(UiStyle.label("", 14, UiStyle.INK))
	label.custom_minimum_size.x = 304
	var hint := "    picked from patches and foraged after fights in the Ash Fields"
	var lines := Layout.hanging(label, "Needs:\n  Ember Shard 0/2\n" + hint).split("\n")
	assert_gt(lines.size(), 4, "the hint runs to more lines")
	assert_eq(lines[1], "  Ember Shard 0/2", "a line that fits is left alone")
	var font := label.get_theme_font("font")
	for line: String in lines.slice(2):
		assert_true(line.begins_with("    ") and not line.begins_with("     "), "indented as its first: '%s'" % line)
		assert_lt(font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x, 304.0, "and within the card")
	assert_eq(" ".join(Array(lines.slice(2)).map(func(line: String) -> String: return line.strip_edges())), hint.strip_edges(), "no word lost")


## Options > Controls: what a rebind said goes when the choice moves on.
func test_a_rebinds_word_goes_when_the_choice_moves() -> void:
	for action: StringName in [&"move_down", &"move_right"]:
		var options := _options("Codex")
		options.status.text = "Codex is now F."
		options._command(_action(action)).call()
		assert_eq(options.status.text, "", "after %s" % action)


## The journal names no dead key: no E on the thread already followed (the
## only quest's), no choosing among one row, no turning an empty page.
func test_the_journals_footer_names_only_live_keys() -> void:
	var journal := _open(JournalScreen.new()) as JournalScreen
	assert_eq(journal.quests.rows.size(), 1, "a new hero's one thread")
	var says := _says(journal.footer)
	assert_does_not_have(says, "follow")
	assert_does_not_have(says, "choose")
	assert_has(says, "tabs")
	journal.switch_to("letters")
	assert_true(journal.pages.is_empty(), "no letter yet")
	assert_does_not_have(_says(journal.footer), "turn")
	GameState.progression.quests.merge({"slime_trouble": {"progress": 0, "done": false}, "cheese_run": {"progress": 0, "done": false}})
	journal = _open(JournalScreen.new()) as JournalScreen
	assert_has(_says(journal.footer), "choose", "three threads")
	var other := journal.quests.rows.find_custom(func(row: Dictionary) -> bool: return row["follows"] and row["id"] != journal.quests.followed)
	journal.choose(other)
	assert_has(_says(journal.footer), "follow", "on a thread not followed")
	journal.quests.follow(other)
	assert_does_not_have(_says(journal.footer), "follow", "once followed")


## Old Hessa's price is said one way, the rules' own: the Stats header and
## the hint after the dawn. The board on the square speaks of no "outside",
## and no project's perk of "+1s".
func test_the_words_agree_with_the_rules_and_the_place() -> void:
	GameState.hero.stat_points = 3
	var stats: StatsScreen = autofree(StatsScreen.new())
	var price := "free once, then for gold."
	assert_string_ends_with(stats._intro(), price)
	var hints: Dictionary = SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/data/hints.json"))
	assert_string_ends_with(String(hints["forget"]["text"]), price)
	var hall: TownHallScreen = autofree(TownHallScreen.new())
	assert_false("outside" in hall._intro())
	for tier in range(1, Town.MAX_TIER + 1):
		for project: Dictionary in Town.age(tier).get("projects", []):
			assert_false("+1" in String(project.get("perk", "")), "%s: %s" % [project["id"], project.get("perk", "")])


# ---- PIX-576: the pack's list ends on a whole row --------------------------------------

## At normal size the pack's window was six rows and a half: the seventh
## (« Potion de soin x2 ») was cut through its name. At both sizes of reading
## text it shows whole rows alone, over its card, the chosen one among them.
func test_the_packs_list_ends_on_a_whole_row() -> void:
	for id: String in ["potion_hp", "potion_mp", "greater_potion", "elixir", "antidote", "ember_salve", "stamina_draught", "dragon_tonic", "troll_salve"]:
		GameState.pack.items[id] = 2
	for large: bool in [false, true]:
		GameState.settings.large_text = large
		var pack := _open(InventoryScreen.new()) as InventoryScreen
		var shown := func() -> Array: return pack.sheet("list").get_children().filter(func(row: Node) -> bool: return row.has_meta("row"))
		for step in pack.rows.size() + 1:
			var rows: Array = shown.call()
			assert_eq(rows.size(), int(pack.marks["list"]["rows"]), "large %s: only what the page has room for" % large)
			assert_has(rows.map(func(row: Control) -> int: return row.get_meta("row")), pack.selected, "large %s: the chosen one in sight" % large)
			assert_lte((rows[-1] as Control).get_rect().end.y, float(pack.marks["card"]["box"][1]) * Book.PX, "large %s: over the card" % large)
			pack._command(_action(&"move_down")).call()
		pack.close()


## On Stats too, what was said of a row goes when another is chosen
## (PIX-631: « Deeper power: … 1/10. » stood under Blood price's card).
func test_stats_says_nothing_of_the_row_left() -> void:
	var stats := _open(StatsScreen.new()) as StatsScreen
	stats.status = "Deeper power: +3% skill power a rank. 1/10."
	stats._select(stats.selected + 1)
	assert_eq(stats.status, "", "the line goes with the row")
	assert_eq(stats.intro.text, stats._intro(), "and the card's foot is its own again")


# ---- the mouse (v0.484: it opened every page and closed none) ---------------------

func _press_at(at: Vector2, button := MOUSE_BUTTON_LEFT) -> void:
	for down: bool in [true, false]:
		var click := InputEventMouseButton.new()
		click.position = at
		click.global_position = at
		click.button_index = button
		click.pressed = down
		get_viewport().push_input(click, true)
	await wait_process_frames(2)


func test_the_right_button_leaves_a_page_wherever_it_is_pressed() -> void:
	_open(InventoryScreen.new())
	await _press_at((_screen as InventoryScreen).book.get_node("hand").get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	assert_false(is_instance_valid(_screen) and not _screen.is_queued_for_deletion(), "closed, over the list that takes every click")


func test_a_footers_words_do_as_the_key_beside_them() -> void:
	_open(InventoryScreen.new())
	var keys: Array = (_screen as InventoryScreen).footer.find_children("*", "Control", true, false).filter(func(thing: Control) -> bool: return thing.has_meta(&"presses"))
	var words: Array = keys.filter(func(thing: Control) -> bool: return thing is Label and thing.get_meta(&"presses") == KEY_ESCAPE)
	assert_eq(words.size(), 1, "« close »: %s" % [keys.map(func(thing: Control) -> int: return thing.get_meta(&"presses"))])
	await _press_at((words[0] as Control).get_global_rect().get_center())
	assert_false(is_instance_valid(_screen) and not _screen.is_queued_for_deletion(), "closed by its own words")


## The page opens on its first row, lit: a click there only chooses it.
func test_the_first_click_on_a_lit_row_only_chooses_it() -> void:
	GameState.pack.items = {"potion_hp": 3}
	GameState.hero.hp = 1
	_open(InventoryScreen.new())
	var pack := _screen as InventoryScreen
	var at := pack.rows.find_custom(func(row: Dictionary) -> bool: return row.get("item_id", "") == "potion_hp")
	pack._select(at)
	pack._touched(at)
	assert_eq(int(GameState.pack.items["potion_hp"]), 3, "lit by the page, not by the hand")
	pack._touched(at)
	assert_eq(int(GameState.pack.items["potion_hp"]), 2, "the second click drinks")


## A key waiting for its new one was still waiting on another tab: the next
## key pressed there was swallowed and bound.
func test_a_key_waiting_is_let_go_with_its_tab() -> void:
	_open(OptionsScreen.new())
	var options := _screen as OptionsScreen
	options.listening = "move_down"
	options.turn(1)
	assert_eq(options.listening, "")
