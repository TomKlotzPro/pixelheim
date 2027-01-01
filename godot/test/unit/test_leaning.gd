extends GutTest
## areas: trade town story
## Leaning on a counter (Leaning): a third off that day, a note or a cousin the next, for
## as long as it isn't put right, and never twice.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: GameStateScript


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.settlement.projects.assign(Town.projects_through(4))


func _days_on(days: int) -> void:
	state.world.steps += float(DayNight.DAY_CYCLE_STEPS) * days


func test_the_prices_come_down_for_the_day() -> void:
	state.trade.stall_shop = "odo"
	var price := state.trade.price_of("iron_sword")
	assert_true(Pebbles.did("lean:shopkeeper", state))
	assert_between(float(state.trade.price_of("iron_sword")) / price, 0.6, 0.7)
	assert_eq(state.trade.price_of("bread"), 3, "everything, he says: bread, 4 gold, too")
	state.trade.stall_shop = "sutler"
	assert_eq(Leaning.price("sutler", 100, state), 100, "nobody leaned on her")
	_days_on(1)
	assert_eq(Leaning.price("odo", 100, state), 100, "up again")


func test_the_day_after_it_is_shut_and_then_there_is_a_cactus() -> void:
	Pebbles.did("lean:shopkeeper", state)
	assert_eq(Leaning.stands("odo", state), "down")
	_days_on(1)
	assert_eq(Leaning.stands("odo", state), "shut")
	var odo := Npcs.by_id("shopkeeper", [])
	assert_eq(Leaning.here("town_shop", "shut", state).keys(), [Vector2i(8, 2)])
	assert_eq(Leaning.placed([odo], "town_shop", state), [], "he's at home with his back")
	_days_on(1)
	assert_eq(Leaning.stands("odo", state), "after")
	assert_eq(Leaning.placed([odo], "town_shop", state), [odo])
	state.pack.gold = 500
	Pebbles.right("lean:shopkeeper", state)
	assert_eq(Leaning.stands("odo", state), "right")


func test_martas_cousin_stands_by_her_until_it_is_put_right() -> void:
	Pebbles.did("lean:saltmere_marta", state)
	assert_eq(Leaning.placed([], "saltmere", state), [])
	_days_on(1)
	var there := Leaning.placed([], "saltmere", state)
	assert_eq(there.size(), 1)
	assert_eq([there[0]["id"], there[0]["x"], there[0]["y"]], [Leaning.COUSIN, 27, 17])
	_days_on(30)
	assert_eq(Leaning.placed([], "saltmere", state).size(), 1, "four breakfasts a day")
	state.pack.gold = 500
	Pebbles.right("lean:saltmere_marta", state)
	assert_eq(Leaning.placed([], "saltmere", state), [])


func test_each_counter_is_a_shop_with_its_keeper_and_its_deed() -> void:
	for row: Dictionary in Leaning.data()["counters"]:
		assert_false(Economy.shop(row["shop"]).is_empty(), row["shop"])
		assert_false(Npcs.by_id(row["who"], []).is_empty(), row["who"])
		assert_lte(String(row["says"]).length(), 125, row["shop"])
		if not row.has("deed"):
			continue
		assert_eq(Pebbles.deed(row["deed"]).get("who", ""), row["who"])
		assert_true(row.has("note") != row.has("cousin"), "one or the other: " + row["shop"])
		assert_true(row.has("after"), row["shop"])
