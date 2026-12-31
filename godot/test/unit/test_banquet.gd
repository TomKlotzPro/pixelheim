extends GutTest
## areas: town story rooms
## The banquets' rules (Banquet): what can be signed for and when, the evening it
## is held on, what a meal gives and for how long, and the plate kept for whoever
## never came.

const GameStateScript := preload("res://scripts/state/game_state.gd")
var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.new_game("Tom", "warrior")
	state.settlement.town_tier = Town.MAX_TIER
	state.settlement.house = {"owned": true, "storage": {}, "tier": Crowning.CASTLE}
	state.progression.prologue = Prologue.DONE
	state.pack.gold = 9000
	_at(10, 11)


func after_each() -> void:
	Seasons.held = Seasons.PLAIN
	state.free()


func _at(day: int, hour: int) -> void:
	state.world.steps = day * DayNight.DAY_CYCLE_STEPS + hour * 60 - DayNight.MORNING_MINUTE


func _ids() -> Array:
	return Banquet.menus(state).map(func(entry: Dictionary) -> String: return entry["id"])


func test_the_seasons_own_the_villages_and_the_crowns() -> void:
	for season: String in Seasons.NAMES:
		Seasons.held = season
		assert_eq(_ids(), ["supper", season])
	state.mark_seen(Crowning.CROWNED)
	assert_eq(_ids(), ["supper", "winter", "crown"])


func test_a_season_is_its_evenings() -> void:
	Seasons.held = ""
	_at(7, 11)
	assert_true("spring" in _ids())
	_at(7, 18)
	assert_true("summer" in _ids(), "signed for tomorrow, and summer comes in tonight")


func test_signed_for_and_paid_once() -> void:
	assert_eq(Banquet.order("crown", state), "", "nobody wears it yet")
	assert_ne(Banquet.order("supper", state), "")
	assert_eq(state.pack.gold, 9000 - int(Banquet.menu("supper")["cost"]))
	assert_eq(Banquet.coming(state), {"menu": Banquet.menu("supper"), "day": 10})
	assert_eq(Banquet.order("summer", state), "", "one at a time")
	state.settlement.banquet = {}
	state.pack.gold = 10
	assert_eq(Banquet.order("supper", state), "", "nobody cooks for nothing")
	state.pack.gold = 9000
	state.settlement.house["tier"] = 3
	assert_eq(Banquet.order("supper", state), "", "a manor has no hall")


func test_signed_too_late_it_is_tomorrows() -> void:
	for hour: int in [17, 23, 26]:
		_at(10, hour)
		assert_eq(Banquet.evening(state), 11, "at %d" % (hour % 24))


func test_what_else_the_village_is_called_to_goes_first() -> void:
	Banquet.order("supper", state)
	state.settlement.house[FourGifts.EVENING] = 10
	assert_eq(Banquet.coming(state)["day"], 11, "the four gifts")
	Seasons.held = ""
	state.settlement.banquet = {}
	_at(11, 11)
	assert_eq(Almanac.feast(state.progression, state.settlement, 11), "summer")
	assert_eq(Banquet.evening(state), 12, "a feast of the year")
	state.settlement.festival = {"until": 13 * DayNight.DAY_CYCLE_STEPS}
	assert_eq(Banquet.evening(state), 13, "an age's")


func test_its_evening_from_five_to_eleven() -> void:
	Banquet.order("supper", state)
	var menu := Banquet.menu("supper")
	for hour: int in [11, 16]:
		_at(10, hour)
		assert_eq(Banquet.laid(state), {})
	_at(10, 17)
	assert_eq(Banquet.laid(state), menu)
	assert_false(Banquet.due(state))
	_at(10, 19)
	assert_true(Banquet.due(state))
	assert_eq(Banquet.on(state), {}, "it waits for the hero")
	Banquet.hold(state)
	assert_false(Banquet.due(state))
	assert_eq([Banquet.on(state), Banquet.laid(state), Banquet.coming(state), Banquet.held(state)], [menu, menu, {}, 1])
	_at(10, 23)
	assert_eq([Banquet.on(state), Banquet.laid(state), Banquet.plate(state)], [{}, {}, {}])


func test_the_cook_sleeps_three_days() -> void:
	Banquet.order("supper", state)
	_at(10, 20)
	Banquet.hold(state)
	for day: int in [11, 12]:
		_at(day, 11)
		assert_eq(Banquet.order("supper", state), "")
	_at(13, 11)
	assert_ne(Banquet.order("supper", state), "")


func test_a_meals_good_lasts_until_the_next_evening_is_over() -> void:
	var walk := state.holdings.walk_bonus()
	for entry: Dictionary in Banquet.data()["menus"]:
		state.settlement.banquet = {"menu": entry["id"], "day": 10}
		_at(10, 20)
		assert_eq(Banquet.good(state), {})
		Banquet.hold(state)
		_at(11, 22)
		for kind: String in entry["gives"]["buff"]:
			var share: float = entry["gives"]["buff"][kind]
			assert_almost_eq(state.holdings.walk_bonus() - walk if kind == "speed" else state.household.home_buff(kind), share, 0.0001, entry["id"])
			assert_true(share <= 0.2 or kind == "regen", "no more than a good potion's worth")
		_at(11, 23)
		assert_eq(Banquet.good(state), {}, entry["id"])


func test_whoever_never_came_finds_a_plate() -> void:
	Banquet.order("supper", state)
	_at(10, 23)
	assert_eq(Banquet.coming(state), {}, "they ate without the hero")
	assert_eq(Banquet.plate(state), {}, "and are still asleep")
	_at(11, 8)
	assert_eq(Banquet.plate(state), Banquet.menu("supper"))
	assert_ne(Banquet.take_plate(state), "")
	assert_eq(int(state.pack.items[Banquet.menu("supper")["plate"]]), 1)
	assert_eq([Banquet.take_plate(state), Banquet.good(state), Banquet.held(state)], ["", {}, 0], "once, and a plate is no evening")
	assert_eq(Banquet.order("supper", state), "", "the cook was up all the same")


func test_a_plate_nobody_took_is_in_the_pack_before_the_next() -> void:
	Banquet.order("supper", state)
	_at(14, 11)
	assert_ne(Banquet.order("supper", state), "")
	assert_eq(int(state.pack.items[Banquet.menu("supper")["plate"]]), 1)
	assert_eq(Banquet.coming(state)["day"], 14)


func test_a_save_in_every_state_of_it() -> void:
	assert_false(state.to_dict().has("banquet"), "an old save has none")
	Banquet.order("supper", state)
	for hour: int in [12, 18, 20, 34]:
		_at(10, hour)
		assert_eq(_reloaded(func(back: GameStateScript) -> Array: return _all(back)), _all(state))
	_at(10, 20)
	Banquet.hold(state)
	assert_eq(_reloaded(func(back: GameStateScript) -> Array: return _all(back)), _all(state))


func _all(one: GameStateScript) -> Array:
	return [Banquet.coming(one), Banquet.laid(one), Banquet.due(one), Banquet.on(one), Banquet.plate(one), Banquet.good(one), Banquet.held(one)]


func _reloaded(says: Callable) -> Array:
	var back := GameStateScript.new()
	back.apply(SaveCodec.reread(state.to_dict()))
	var out: Array = says.call(back)
	back.free()
	return out


func test_who_comes() -> void:
	state.settlement.settlers.assign(["settler_loras", "mines_pell"])
	var guests := Banquet.guests(state)
	assert_true(guests.size() <= int(Banquet.data()["seats"]))
	assert_eq(guests.slice(0, 3), ["mayor", "innkeeper", "kid_pip"])
	assert_true("mines_pell" in guests and "settler_wren" not in guests, "those who live there")
	assert_true("guard_nan" not in guests and "greyhold_fenwick" not in guests, "and nobody not hired")
	state.mark_seen(Guard.key(Guard.CAPTAIN))
	assert_true("greyhold_fenwick" in Banquet.guests(state))
	state.settlement.realm["out"] = {"camp": Realm.camps()[0]["id"], "since": 0}
	assert_eq("greyhold_fenwick" in Banquet.guests(state), Realm.camps()[0]["lead"] != Guard.CAPTAIN, "out with the company")
	for id: String in Banquet.data()["guests"]:
		assert_false(Npcs.by_id(id, []).is_empty(), id)


func test_each_menu_has_all_the_evening_wants() -> void:
	for entry: Dictionary in Banquet.data()["menus"]:
		assert_between(entry["dishes"].size(), 4, 5, entry["id"])
		assert_eq(Catalog.item(entry["plate"])["category"], "food", entry["id"])
		assert_eq(entry["toast"].size(), 2)
