extends GutTest
## areas: town story
## A night at the bakery's ovens (BakeryNight) and what it leaves (BakeryTable):
## nine orders a night, a crust by how long it was left, a score nobody gets
## nothing from, words for whatever came out, and the sisters in one place at once.


func after_each() -> void:
	GameState.settlement.tales = {}
	GameState.progression.story_seen.erase("tale:bakery")


func test_every_night_has_nine_orders_and_the_sisters_last() -> void:
	var first := BakeryNight.orders()
	assert_eq(first[2]["wants"], BakeryNight.GOOSE, "the goose, the first night")
	for night in [0, 3, 4, 50]:
		var orders := BakeryNight.orders(night)
		assert_eq(orders.size(), 9)
		assert_eq(orders[-1]["id"], "sisters")
		var ids := {}
		for order: Dictionary in orders:
			ids[order["id"]] = true
			assert_has(BakeryNight.SHAPES, order["wants"])
		assert_eq(ids.size(), 9, "nobody twice")
	assert_eq(BakeryNight.orders(3), BakeryNight.orders(3), "the same board all night")
	assert_ne(BakeryNight.orders(3), BakeryNight.orders(4))


func test_a_crust_goes_one_way_and_gold_lasts_long_enough_to_see() -> void:
	assert_eq(BakeryNight.crust(0.0), BakeryNight.DOUGH)
	assert_eq(BakeryNight.crust(99.0), BakeryNight.COAL)
	for batch in BakeryNight.BATCHES:
		for oven in BakeryNight.TRAYS:
			var gold: float = (BakeryNight.CRUSTS[BakeryNight.BROWN] - BakeryNight.CRUSTS[BakeryNight.GOLD]) / BakeryNight.heat(oven, batch)
			assert_gt(gold, 2.5, "batch %d, oven %d" % [batch, oven])


func test_the_dough_is_full_once_a_breath() -> void:
	assert_lt(BakeryNight.breath(0.1), BakeryNight.FULL)
	assert_gt(BakeryNight.breath(BakeryNight.BREATH / 2.0), BakeryNight.FULL)


static func _night(crust: int, goose := false) -> Array:
	return BakeryNight.orders().map(func(order: Dictionary) -> Dictionary: return {"order": order["id"], "shape": "goose" if goose else order["wants"], "crust": crust})


func test_the_best_night_and_the_worst_are_both_paid() -> void:
	assert_eq(BakeryNight.score(_night(BakeryNight.GOLD), [true, true, true]), BakeryNight.best())
	assert_gt(BakeryNight.score(_night(BakeryNight.COAL, true), [false, false, false]), 8)


## The second bake of a morning (a hand lent): two batches by the same rules, and its grades.
func test_a_morning_is_the_same_night_shorter() -> void:
	var board := BakeryNight.orders(5, BakeryNight.MORNING)
	assert_eq(board.size(), 6)
	assert_eq(board[-1]["id"], "sisters")
	var baked := func(crust: int, right := true) -> Array:
		return board.map(func(order: Dictionary) -> Dictionary: return {"order": order["id"], "shape": order["wants"] if right else "", "crust": crust})
	assert_eq(BakeryNight.score(baked.call(BakeryNight.GOLD), [true, true]), BakeryNight.best(BakeryNight.MORNING))
	assert_eq(BakeryNight.grade(baked.call(BakeryNight.GOLD), [true, false]), Afternoons.SUPERB)
	assert_eq(BakeryNight.grade(baked.call(BakeryNight.BROWN), [true, true]), Afternoons.GOOD, "well done, very")
	assert_eq(BakeryNight.grade(baked.call(BakeryNight.COAL), [true, true]), Afternoons.POOR)
	assert_eq(BakeryNight.grade(baked.call(BakeryNight.STRAW, false), [false, false]), Afternoons.POOR)


## Whatever came out of the ovens, whoever ordered it has a line for it.
func test_there_is_a_word_for_every_loaf() -> void:
	var said: Dictionary = Tales.by_id("bakery")["said"]
	for order: Dictionary in Tales.by_id("bakery")["orders"]:
		for shape in BakeryNight.SHAPES:
			for crust in BakeryNight.CRUSTS.size():
				for light: bool in [true, false]:
					var key := BakeryNight.verdict({"order": order["id"], "shape": shape, "crust": crust}, light)
					if order["id"] != "sisters":
						assert_has(said[order["who"]], key, "%s of a %s" % [order["who"], shape])
	for who: String in said:
		assert_false(Npcs.by_id(who, []).is_empty(), who)
		for line: String in said[who].values():
			assert_lte(line.length(), 125, line)
	assert_eq(BakeryNight.verdicts(_night(BakeryNight.GOLD), [true, true, false])["osmund"], "heavy")
	assert_eq(BakeryNight.verdicts(_night(BakeryNight.GOLD, true), [true, true, true])["kid_pip"], "gold", "his goose is what he asked for")


## What they think of it is said that day, and not the next.
func test_it_is_said_the_day_it_is_eaten() -> void:
	var day := Gathering.day_of(GameState.world.steps)
	Tales.keep("bakery", "said", {"gudrun": "heavy"}, GameState)
	Tales.keep("bakery", "said_day", day, GameState)
	assert_eq(Tales.word("gudrun", GameState)["lines"], [Tales.by_id("bakery")["said"]["gudrun"]["heavy"]])
	Tales.keep("bakery", "said_day", day - 1, GameState)
	assert_ne(Tales.word("gudrun", GameState).get("lines", []), [Tales.by_id("bakery")["said"]["gudrun"]["heavy"]])


func test_nobody_is_at_the_table_and_at_her_counter() -> void:
	var folk := [{"id": "odette"}, {"id": "perrine"}, {"id": "gudrun"}]
	assert_eq(BakeryTable.placed(folk, "town").size(), 3, "before the tale")
	assert_eq(BakeryTable.placed(folk + [{"id": "market_odette"}], "town").size(), 3, "one Odette on market day")
	GameState.settlement.tales["bakery"] = {"beat": "breakfast", "day": 0, "begun": 0}
	assert_eq(BakeryTable.placed(folk, "town"), [{"id": "gudrun"}], "at their breakfast")
	assert_eq(BakeryTable.placed(folk, "town_bakery").size(), 3)
