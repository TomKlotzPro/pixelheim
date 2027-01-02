extends GutTest
## A pan (Pan) and whom a dish is for (Cooking): a good hand loses nothing, E alone makes a dish of it,
## whoever never tosses has nothing left; everybody has a dish that is theirs and a face to show it, out of
## what there is to cook; the stew an old save knew is made in the pan; the last meal does its good, and wears off.

const GameStateScript := preload("res://scripts/state/game_state.gd")
var state: GameStateScript


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior", false)


## [grade, seconds] of a pan of `luck`, tossed at `gold`, the pan drawn by `hand`.
func _cooked(luck: int, gold: float, hand: Callable) -> Array:
	var pan := Pan.new(luck)
	for cut: String in ["leaf", "apple", "cheese"]:
		pan.add(cut)
	pan.hot = true
	for tick in 60 * 60:
		if not pan.in_the_air() and pan.colour() >= gold:
			pan.toss()
		if pan.step(hand.call(pan), 1.0 / 60.0) == Pan.DONE:
			return [pan.grade(), tick / 60.0]
		if pan.lying().is_empty() and not pan.in_the_air():
			break
	return [Afternoons.MISSED, 60.0]


func test_a_good_hand_a_simple_one_and_none() -> void:
	for luck in 20:
		var good := _cooked(luck, 1.0, func(pan: Pan) -> float: return pan.best())
		assert_eq(good[0], Afternoons.SUPERB, "under all of it, %d" % luck)
		assert_between(good[1], 6.0, 30.0, "a minute at the most, %d" % luck)
		assert_gt(_cooked(luck, 1.0, func(_pan: Pan) -> float: return 0.0)[0], Afternoons.MISSED, "E alone makes a dish of it, %d" % luck)
		assert_lt(_cooked(luck, 2.2, func(pan: Pan) -> float: return pan.best())[0], Afternoons.SUPERB, "black is black, %d" % luck)


func _dishes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var stuff: Array = Cooking.data()["stuff"]
	for one: Dictionary in stuff:
		for other: Dictionary in stuff:
			for pinch: Dictionary in Cooking.data()["pinches"]:
				out.append({"things": [one["id"], other["id"], other["id"]], "pinch": pinch["id"], "grade": Afternoons.SUPERB})
	return out


func test_everybody_has_a_dish_that_is_theirs_and_a_face_for_it() -> void:
	var dishes := _dishes()
	for them: Dictionary in Cooking.data()["eaters"]:
		var id: String = them["id"]
		for wanted: int in [Afternoons.SUPERB, Afternoons.GOOD]:
			assert_true(dishes.any(func(dish: Dictionary) -> bool: return Cooking.liked(id, dish) == wanted), "%s: %d" % [id, wanted])
		if not them["no"].is_empty() or them.has("never"):
			assert_true(dishes.any(func(dish: Dictionary) -> bool: return Cooking.liked(id, dish) == Afternoons.POOR), "%s has something against something" % id)
		assert_ne(Catalog.one(Trades.by_id(Cooking.ID)["finds"], id), {}, "%s has a page" % id)
		assert_ne(Npcs.by_id(id, []), {}, id)
		for look: String in ["looks_", "chews_", "loves_", "minds_", "small_"]:
			assert_true(WorldArt.has("tasters", look + them["face"]), look + them["face"])
	for id: String in Cooking.LESSONS["cooking_3"]:
		assert_true(WorldArt.has("tasters", "loves_" + Cooking.data()["seven"][id]["face"]), id)
	assert_eq(Cooking.data()["beasts"].keys().filter(func(kind: String) -> bool: return not Cooking.data()["notes"].has(Cooking.data()["beasts"][kind]["likes"])), [], "a taste there is")


func test_all_that_goes_in_is_something_and_has_its_cut() -> void:
	for row: Dictionary in Cooking.data()["stuff"]:
		assert_ne(Catalog.item(row["id"]), {}, row["id"])
		assert_true(WorldArt.has("pan", "cut_%s_0" % row["cut"]), row["cut"])
		assert_true(Cooking.data()["dishes"].has(row["cut"]), row["cut"])
		for note: String in row["notes"]:
			assert_true(Cooking.data()["notes"].has(note) and Cooking.data()["goods"].has(note), note)


func test_an_old_save_cooks_what_it_brewed() -> void:
	state.hero.jobs.erase(Cooking.ID)
	state.hero.jobs["alchemy"] = {"level": 7, "xp": 0}
	Trades.settle(state.hero)
	assert_gt(Trades.step(Cooking.ID, state.hero), Trades.UNTAUGHT, "the cauldron counts")
	state.pack.items.merge({"bridge_trout": 1, "forest_herb": 2}, true)
	var dish := {"things": ["forest_herb", "bridge_trout", "forest_herb"], "pinch": "none", "grade": Afternoons.SUPERB}
	assert_eq(Cooking.recipe_of(dish).get("itemId", ""), "hunters_stew", "any fish does for a fresh one")
	Cooking.made(dish, state)
	Cooking.keep(Cooking.recipe_of(dish), Afternoons.SUPERB, state)
	assert_eq([state.pack.items.get("forest_herb", 0), state.pack.items.get("bridge_trout", 0), int(state.pack.items["hunters_stew"])], [0, 0, 2])


func test_a_meal_does_its_good_for_a_day_and_is_made_again() -> void:
	state.pack.items.merge({"forest_herb": 6}, true)
	var dish := {"things": ["forest_herb", "forest_herb", "forest_herb"], "pinch": "none", "grade": Afternoons.SUPERB}
	Cooking.made(dish, state)
	assert_eq(Cooking.again(state)["things"], dish["things"], "the bag has enough for another")
	assert_eq(Cooking.buff("speed", state), 0.0)
	Cooking.eat(dish, state)
	assert_gt(Cooking.buff("speed", state), 0.0, "light on foot")
	assert_eq(Cooking.buff("regen", state), 0.0)
	assert_gt(state.holdings.walk_bonus(), 0.0, "house or not")
	state.world.steps += DayNight.DAY_CYCLE_STEPS
	assert_eq(Cooking.buff("speed", state), 0.0, "until the next")
	state.pack.items.clear()
	assert_eq(Cooking.again(state), {})


func test_somebody_heard_of_is_waiting_for_a_plate() -> void:
	Trades.lift(Cooking.ID, Trades.APPRENTICE, state.hero)
	assert_eq(Cooking.hungry(state), {}, "nobody has said anything yet")
	var line: Dictionary = Trades.word("mayor", state)
	assert_ne(line, {}, "the mayor lets it slip")
	(line["heard"] as Callable).call()
	assert_eq(Cooking.hungry(state).get("id", ""), "mayor")
	Trades.find(Cooking.ID, "mayor", state.hero)
	assert_eq(Cooking.hungry(state), {}, "and is fed once")


## The first is made at Sela's fire; one that comes back, two steps from whom it is for, and so the map says.
func test_a_plate_sent_back_is_tried_again_at_her_own_oven() -> void:
	Tales.tells["cooking_1"] = Cooking.second_try
	assert_eq(Cooking.second_try(Tales.beat("cooking_1", state), state), {}, "and her oven is hers while nothing is asked")
	state.settlement.tales["cooking_1"] = {"beat": "cook", "day": 3}
	assert_eq(Tales.beat("cooking_1", state)["at"]["mapId"], "town_inn")
	Tales.keep("cooking_1", "again", true, state)
	var now := Tales.beat("cooking_1", state)
	assert_eq(now["at"]["mapId"], "town")
	assert_eq(now["text"], "Try again, at Perrine's own oven")
	state.settlement.tales["cooking_1"]["beat"] = "carry"
	assert_eq(Tales.beat("cooking_1", state)["text"], "Carry the plate to Perrine, at the bakery")


# A finger taps a thing to choose it and once more to put it in: the row can't move in between.
func test_a_row_stays_still_under_a_finger() -> void:
	for under in 8:
		assert_eq(GestureScreen.row_from(0, under, 12, 8, 0), 0)
	assert_eq(GestureScreen.row_from(0, 8, 12, 8, 0), 1, "past its end is the next along")
	assert_eq(GestureScreen.row_from(0, 7, 12, 8, 1), 1, "the keys see one ahead")
	assert_eq(GestureScreen.row_from(4, 0, 12, 8, 1), 0, "round to the first")
	assert_eq(GestureScreen.row_from(0, 11, 12, 8, 1), 4, "and to the last")
	assert_eq(GestureScreen.row_from(3, 4, 5, 8, 0), 0, "a short row is all there")
