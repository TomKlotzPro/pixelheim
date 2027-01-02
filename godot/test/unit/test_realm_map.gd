extends GutTest
## areas: town rooms travel
## The great map in the castle's hall: a mark on its picture for every camp of
## the realm, clear of the others; the company sent from its row and called
## home from it at the second asking; what the journal says meanwhile; and the
## news of a small camp cut in two lines that lose nothing.

const Plugin := preload("res://scripts/features/realm_map/feature.gd")


func before_each() -> void:
	GameState.new_game("Tom", "warrior")
	GameState.mark_seen(Crowning.CROWNED)
	GameState.pack.gold = 9000
	GameState.world.steps = 3 * 1440 + 480
	for name: String in ["captain", "nan"]:
		GameState.mark_seen(Guard.key(name))


func after_each() -> void:
	GameState.new_game("Tom", "warrior")


func _page() -> RealmScreen:
	var page := RealmScreen.new()
	add_child_autofree(page)
	return page


func _choose(page: RealmScreen, id: String) -> void:
	page._select(page.rows.map(func(row: Dictionary) -> String: return row["camp"]).find(id))


func test_every_camp_has_its_mark_on_the_picture() -> void:
	var piece: Dictionary = Book.doc("ledger/ledger")["pieces"]["realm"]
	var stand: Array[Vector2] = []
	for entry: Dictionary in Realm.camps():
		var at := Vector2(piece["camps"][entry["id"]][0], piece["camps"][entry["id"]][1])
		assert_true(Rect2(8, 14, float(piece["size"][0]) - 16, float(piece["size"][1]) - 18).has_point(at), entry["id"])
		assert_true(stand.all(func(other: Vector2) -> bool: return absf(other.x - at.x) >= 13 or absf(other.y - at.y) >= 13), "%s on another's" % entry["id"])
		assert_true(RealmScreen.FACES.has(entry["foe"]), entry["foe"])
		stand.append(at)


func test_sent_from_its_row_and_called_home_when_asked_twice() -> void:
	var page := _page()
	assert_true(GameState.has_seen(RealmScreen.READ))
	assert_eq(page._verb(), "", "nothing chosen yet")
	_choose(page, "bones")
	page._act()
	assert_eq(Realm.out(GameState.settlement).get("camp", ""), "bones")
	assert_string_contains(page._info(), "Lend them a hand", "off, and that the hero may join them")
	assert_false("Lend them" in page._card(page.rows[page.selected])["words"], "said once")
	_choose(page, "orcs")
	assert_false(page.rows[page.selected]["enabled"], "one camp at a time")
	_choose(page, "bones")
	page._act()
	assert_false(Realm.out(GameState.settlement).is_empty(), "asked first")
	page._act()
	assert_true(Realm.out(GameState.settlement).is_empty(), "home")


func test_e_pressed_on_and_on_only_sends_them() -> void:
	var page := _page()
	_choose(page, "bones")
	Screen._quiet_until = 0
	var press := InputEventAction.new()
	press.action = "interact"
	press.pressed = true
	for times in 4:
		page._unhandled_input(press)
	assert_eq(Realm.out(GameState.settlement).get("camp", ""), "bones", "sent, and not called home again")


func test_the_journal_says_where_the_company_is() -> void:
	var says := func() -> Array: return Journal.rows(GameState.progression, GameState.settlement, {}).filter(func(row: Dictionary) -> bool: return row["id"] == Journal.COMPANY)
	assert_eq(says.call(), [])
	Realm.send("bones", GameState)
	assert_eq(says.call().size(), 1)
	assert_false(says.call()[0]["follows"])
	assert_eq(Realm.notice(GameState.settlement)["cell"], Battles.captains_cell("bones"), "to whoever leads them, in the thick of it")
	Realm.recall(GameState)
	Realm.send("orcs", GameState)
	assert_eq(Realm.notice(GameState.settlement)["cell"], Battles.captains_cell("orcs"), "to the captain, not past him to the camp")


func test_the_goal_leads_to_the_company_unless_a_quest_is_followed() -> void:
	# Every gate on the way open, as they are to whoever wears a crown.
	GameState.mark_seen(Letters.confession_id())
	var lead := func() -> Dictionary: return Bearing.active(GameState.progression, GameState.settlement, {})
	Realm.send("bones", GameState)
	assert_eq([lead.call()["map_id"], lead.call()["cell"]], ["overworld", Battles.captains_cell("bones")], "there is a hand to lend")
	Realm.recall(GameState)
	Realm.send("orcs", GameState)
	assert_eq([lead.call()["map_id"], lead.call()["cell"]], ["overworld", Battles.captains_cell("orcs")])
	assert_eq(Journal.followed(GameState.progression, GameState.settlement, {}), Journal.COMPANY, "the bow is on its row")
	GameState.progression.quests["slime_trouble"] = {"progress": 0, "done": false}
	GameState.progression.tracked = "slime_trouble"
	assert_eq(lead.call()["quest_id"], "slime_trouble", "what the hero follows first")


func test_the_news_reads_on_two_lines() -> void:
	for entry: Dictionary in Realm.camps():
		var words: String = "%s: \"%s\"" % [Guard.one(entry["lead"])["name"], entry["report"]]
		var cut := HudCards.in_two(words)
		assert_eq(cut.replace("\n", " "), words)
		assert_eq(cut.count("\n"), 1, words)
	assert_eq(HudCards.in_two("Gone."), "Gone.")
