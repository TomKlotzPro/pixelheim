extends GutTest
## Market day (PIX-619): every seventh day from the Hamlet age, a stall
## more with each age and every one of them standing on the square, each
## keeper with a counter, something sold nowhere else, and a face of their
## own; the mayor's word and the journal's row the day before and the day.

const TownYards := preload("res://test/unit/test_yards.gd")
const GameStateScript := preload("res://scripts/state/game_state.gd")


func test_every_seventh_day_from_the_hamlet_age() -> void:
	assert_false(MarketDay.on_day(0, 6), "not in the Ashes")
	for age in range(1, Town.MAX_TIER + 1):
		var days := range(0, 28).filter(func(day: int) -> bool: return MarketDay.on_day(age, day))
		assert_eq(days, [6, 13, 20, 27], "age %d" % age)


func test_no_market_on_the_storys_nights() -> void:
	var state := _state(1)
	assert_true(MarketDay.open(state.progression, state.settlement, 6))
	state.progression.bells = Bells.NONE + 1
	assert_false(MarketDay.open(state.progression, state.settlement, 6), "the Night of Bells")
	state.progression.bells = Bells.NONE
	state.progression.prologue = Prologue.SCAVENGER
	assert_false(MarketDay.open(state.progression, state.settlement, 6), "the Night of Ash")
	assert_true(MarketDay.notice(state.progression, state.settlement, 6).is_empty())
	assert_eq(MarketDay.mayor_word(state.progression, state.settlement, 5), "", "nor a word of it")


func test_a_stall_more_with_each_age_and_each_one_stands() -> void:
	var before := 0
	for age in range(1, Town.MAX_TIER + 1):
		var town: Dictionary = TownYards._town(age)
		var map: MapData = town["map"]
		var laid: Array = Hamlet.plan(map, town["kept"], Yards.plan(map, town["built"]["pieces"], age, true))["pieces"]
		var stalls := laid.filter(func(piece: Dictionary) -> bool: return piece.get("market", false))
		assert_eq(stalls.size(), MarketDay.stalls(age).size(), "age %d: every stall fits the square" % age)
		assert_gt(stalls.size(), before, "age %d: more than the age before" % age)
		before = stalls.size()
		var market := MarketDay.pieces(age)
		assert_eq(laid.filter(func(piece: Dictionary) -> bool: return market.any(func(entry: Dictionary) -> bool: return entry["cell"] == piece["cell"] and entry.get("art", "") == piece.get("art", "") and entry.get("tile", -1) == piece.get("tile", -1))).size(), market.size(), "age %d: wares and goods too" % age)
		var blocked := {}
		for piece: Dictionary in laid:
			if piece["kind"] == "stand":
				for cell: Vector2i in piece["cells"]:
					blocked[cell] = true
		for keeper: Dictionary in MarketDay.keepers(age) + [MarketDay.barker()]:
			var cell := Vector2i(int(keeper["x"]), int(keeper["y"]))
			assert_true(map.is_walkable(cell) and not blocked.has(cell), "age %d: %s stands on open ground" % [age, keeper["id"]])
		for spot: Vector2i in Town.gathering_spots(map):
			assert_false(blocked.has(spot), "age %d: the square's spot %s is left open" % [age, spot])


func test_no_stall_on_another_day() -> void:
	var plain := Yards.plan(TownYards._town(4)["map"], {}, 4)
	assert_false(plain.any(func(piece: Dictionary) -> bool: return piece.get("market", false)))


func test_every_keeper_has_a_counter_with_something_sold_nowhere_else() -> void:
	var elsewhere := {}
	for shop_id: String in Economy._data()["shops"]:
		if not shop_id.begins_with("market_"):
			for item_id: String in Economy.shop_stock(shop_id, 99, Town.MAX_TIER):
				elsewhere[item_id] = true
	for keeper: Dictionary in MarketDay.keepers(Town.MAX_TIER):
		var stock := Economy.shop_stock(String(keeper["shop"]), 1)
		assert_gt(stock.size(), 2, "%s sells from the first day" % keeper["id"])
		assert_true(stock.any(func(item_id: String) -> bool: return not elsewhere.has(item_id)), "%s: something no shop sells" % keeper["id"])
		for item_id: String in stock:
			assert_lte(Economy.sell_price_at("odo", item_id, Town.MAX_TIER) * 1.1 * 1.1, float(Economy.buy_price(item_id)), "%s can't be sold on for more" % item_id)
		assert_eq(MarketDay.shop_on(Vector2i(int(keeper["x"]), int(keeper["y"])), Town.MAX_TIER), "", "%s stands beside the counter" % keeper["id"])
	for stall: Dictionary in MarketDay.STALLS:
		assert_ne(MarketDay.shop_on(stall["cell"] + Vector2i.RIGHT, Town.MAX_TIER), "")
		assert_eq(MarketDay.shop_on(stall["cell"], int(stall["age"]) - 1), "", "not before its age")
		assert_eq((stall["keeper"] - stall["cell"]).y, 0, "its keeper beside it")


func test_the_visitors_look_like_no_one_in_town() -> void:
	var seen := {}
	for person: Dictionary in Npcs.people():
		if "town" in person["maps"]:
			seen[PunyArt.look_of(PunyArt.villager(person["sprite"]))] = person["id"]
	for keeper: Dictionary in MarketDay.keepers(Town.MAX_TIER):
		assert_true(PunyArt.VILLAGERS.has(keeper["sprite"]), String(keeper["id"]))
		var look := PunyArt.look_of(PunyArt.villager(keeper["sprite"]))
		assert_false(seen.has(look), "%s and %s look alike" % [keeper["id"], seen.get(look, "")])
		seen[look] = keeper["id"]


func test_the_mayor_and_the_journal_say_it_the_day_before_and_the_day() -> void:
	var state := _state(2)
	assert_eq(MarketDay.mayor_word(state.progression, state.settlement, 4), "")
	assert_eq(MarketDay.mayor_word(state.progression, state.settlement, 5), Town.market("eve"))
	assert_eq(MarketDay.mayor_word(state.progression, state.settlement, 6), Town.market("today"))
	var ashes := _state(0)
	assert_eq(MarketDay.mayor_word(ashes.progression, ashes.settlement, 5), "", "no market in the Ashes")
	var rows := func(day: int) -> Array: return Journal.rows(state.progression, state.settlement, {}, {}, false, day).filter(func(row: Dictionary) -> bool: return row["id"] == Journal.MARKET)
	assert_eq(rows.call(4).size(), 0)
	assert_eq(rows.call(5)[0]["title"], "Market day tomorrow")
	assert_eq(rows.call(6)[0]["title"], "Market day")
	assert_false(rows.call(6)[0]["follows"], "nothing to follow")
	assert_eq(rows.call(6)[0]["lead"]["map_id"], "town")


func test_the_barker_cries_now_and_then() -> void:
	assert_ne(MarketDay.cry(0), "")
	assert_eq(MarketDay.cry(1), "")
	assert_ne(MarketDay.cry(MarketDay.CRY_EVERY), MarketDay.cry(0), "a cry after another")
	assert_eq(MarketDay.barker()["sprite"], Npcs.festival_barker()["sprite"], "Jory himself")
	assert_ne(MarketDay.barker()["id"], Npcs.festival_barker()["id"], "and no ring toss")


func _state(age: int) -> GameStateScript:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.settlement.town_tier = age
	state.progression.prologue = Prologue.DONE
	return state
