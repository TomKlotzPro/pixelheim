extends GutTest
## Herbs by the hand (Herbs): who shows itself and when, the riddles one at a time, and
## what an old save keeps.


func before_each() -> void:
	GameState.new_game("warrior")


func _press_all_but_the_last() -> void:
	for row: Dictionary in Herbs.all():
		if not row.get("last", false):
			Herbs.press(row["id"], GameState)


func test_each_has_its_place_its_manner_and_its_page() -> void:
	var manners := {}
	var finds: Array = Trades.by_id(Herbs.TRADE)["finds"]
	for row: Dictionary in Herbs.all():
		manners[row["manner"]] = true
		assert_false(Catalog.one(finds, row["id"]).is_empty(), row["id"] + " has no page in the notebook")
		assert_true(WorldArt.has("herbarium", row["id"]) and WorldArt.has("herbs", row["id"]), row["id"] + " is drawn twice: growing and pressed")
		assert_true(MapData.load_by_id(row["mapId"]).tile_at(Herbs.cell_of(row)) != "", row["id"] + " grows somewhere")
	assert_eq(manners.size(), Herbs.all().size(), "no two are picked in the same way")
	assert_eq(finds.size(), Herbs.all().size())


func test_up_at_its_hours_past_midnight_too() -> void:
	var lily := Herbs.by_id("eleven_lily")
	for said: Array in [[22, false], [23, true], [24, true], [25, false], [12, false]]:
		assert_eq(Herbs.is_up(lily, (float(said[0]) - 6.0) * 60.0), said[1], "at %d" % said[0])
	assert_true(Herbs.is_up(Herbs.by_id("nettle"), 0.0))


func test_the_last_shows_itself_to_whoever_has_the_nine_others() -> void:
	var last: Dictionary = Herbs.all().filter(func(row: Dictionary) -> bool: return row.get("last", false))[0]
	assert_false(last in Herbs.growing(last["mapId"], GameState.hero))
	_press_all_but_the_last()
	assert_eq(Herbs.growing(last["mapId"], GameState.hero), [last])
	assert_true(Herbs.press(last["id"], GameState))
	assert_eq(Herbs.growing(last["mapId"], GameState.hero), [])
	assert_eq(Herbs.riddle(GameState), {})


func test_one_riddle_a_day_and_another_the_next() -> void:
	var first := Herbs.riddle(GameState)
	assert_eq(Herbs.heard(first["id"], GameState.hero), "")
	Herbs.tell(first["id"], GameState)
	assert_eq(Herbs.heard(first["id"], GameState.hero), first["riddle"])
	assert_eq(Herbs.riddle(GameState), first, "the same again that day")
	GameState.world.steps += DayNight.DAY_CYCLE_STEPS
	assert_ne(Herbs.riddle(GameState), first, "stuck on one, they may look for another")
	Herbs.press(Herbs.riddle(GameState)["id"], GameState)
	assert_false(Herbs.is_pressed(first["id"], GameState.hero))


func test_a_far_country_waits_till_it_is_seen() -> void:
	var told: Array[String] = []
	while not Herbs.riddle(GameState).is_empty():
		told.append(Herbs.riddle(GameState)["mapId"])
		Herbs.press(Herbs.riddle(GameState)["id"], GameState)
	assert_true(told.size() > 0 and told.all(func(map_id: String) -> bool: return map_id in Herbs.NEAR_HOME), str(told))
	GameState.world.discovered["saltmere"] = Rect2i()
	assert_eq(Herbs.riddle(GameState).get("mapId", ""), "saltmere")


func test_the_garden_grows_and_sleeps() -> void:
	assert_eq(range(0, 7).map(func(day: int) -> int: return Herbs.garden_age(0, day, "spring")), [0, 1, 1, 2, 2, 3, 3])
	assert_eq(Herbs.garden_age(0, 30, "winter"), Herbs.ASLEEP)


func test_who_learnt_by_the_number_stands_where_they_stood() -> void:
	GameState.hero.jobs = {"foraging": {"level": 5, "xp": 3}}
	Trades.settle(GameState.hero)
	assert_eq(Trades.step("foraging", GameState.hero), Trades.COMPANION)
	assert_eq(Trades.finds("foraging", GameState.hero), [])


func test_an_order_is_heard_brought_and_followed_by_another_later() -> void:
	GameState.progression.prologue = Prologue.DONE
	for trade: String in HandOrders.KEPT:
		assert_eq(HandOrders.now(trade, GameState), {}, "nobody orders of whoever was taught nothing")
		Trades.lift(trade, Trades.APPRENTICE, GameState.hero)
		var row := HandOrders.now(trade, GameState)
		assert_false(row.is_empty())
		for each: Dictionary in Text.doc(HandOrders.KEPT[trade])["orders"]:
			assert_gt(int(each["pays"]), int(Catalog.item(each["itemId"])["value"]) * int(each["count"]), "%s pays well over the shop" % each["who"])
		assert_eq(HandOrders.bring(trade, GameState), 0, "nothing to bring yet")
		GameState.pack.add_item(row["itemId"], int(row["count"]))
		assert_eq(HandOrders.bring(trade, GameState), int(row["pays"]))
		assert_eq(Catalog.held(GameState.pack.items, row["itemId"]), 0)
		assert_eq(HandOrders.now(trade, GameState), {}, "not every day")
		GameState.world.steps += HandOrders.REST * DayNight.DAY_CYCLE_STEPS
		assert_false(HandOrders.now(trade, GameState).is_empty(), "somebody else, a few days later")
		assert_false(HandOrders.is_heard(trade, GameState))
