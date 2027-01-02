extends GutTest
## areas: town story rooms +castle_kitchen*
## The day round a banquet (BanquetDay): when the castle's kitchen is at work and
## who is in it, what the village says of it before and the day after, the
## journal's row, and the evening the four gifts are called to while everybody is
## at table.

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
	state.free()


func _at(day: int, hour: float) -> void:
	state.world.steps = day * DayNight.DAY_CYCLE_STEPS + hour * 60 - DayNight.MORNING_MINUTE


func _who(folk: Array) -> Array:
	return folk.map(func(who: Dictionary) -> String: return who["id"])


func test_the_kitchen_works_from_the_signing_to_the_washing_up() -> void:
	assert_eq(BanquetDay.work(state), "", "its everyday self")
	Banquet.order("supper", state)
	assert_eq(BanquetDay.work(state), BanquetDay.COOKING, "as soon as it is signed for")
	assert_eq(BanquetDay.dishes(state), ["pot"])
	_at(10, 14)
	assert_eq(BanquetDay.dishes(state), ["pot", "bread", "cheese"])
	_at(10, 18)
	assert_eq(BanquetDay.dishes(state), Banquet.menu("supper")["dishes"], "all there before the doors open")
	_at(10, 19)
	assert_eq([BanquetDay.work(state), BanquetDay.hands(state)], ["", []], "everybody is at table")
	Banquet.hold(state)
	_at(10, 22)
	assert_eq(BanquetDay.work(state), "")
	for hour: float in [23.0, 26.0, 33.9]:
		_at(10, hour)
		assert_eq(BanquetDay.work(state), BanquetDay.WASHING, "at %s" % hour)
	_at(11, 10)
	assert_eq(BanquetDay.work(state), "", "the last plate is dry")


func test_one_for_tomorrow_is_cooked_tomorrow() -> void:
	_at(10, 18)
	Banquet.order("supper", state)
	assert_eq(BanquetDay.work(state), "")
	_at(11, 7)
	assert_eq(BanquetDay.work(state), BanquetDay.COOKING)


## Whoever has a hand in it is there and nowhere else, on open floor, with a way
## to each of them from the door.
func test_everybody_in_the_kitchen_stands_somewhere() -> void:
	state.mark_seen(Crowning.CROWNED)
	var map := MapData.load_by_id(BanquetDay.KITCHEN)
	var room := RoomArt.plan(BanquetDay.KITCHEN, map.grid)
	for cell: Vector2i in room["blocked"]:
		map.grid[cell] = "wall"
	for entry: Dictionary in Banquet.data()["menus"]:
		for washing: bool in [false, true]:
			state.settlement.banquet = {"last": {"menu": entry["id"], "day": 9}} if washing else {"menu": entry["id"], "day": 10}
			_at(10, 9 if washing else 15)
			var here := BanquetDay.placed([], BanquetDay.KITCHEN, state)
			assert_between(here.size(), 2, 4, "%s, %s" % [entry["id"], BanquetDay.work(state)])
			var cells := here.map(func(who: Dictionary) -> Vector2i: return Vector2i(who["x"], who["y"]))
			for at in here.size():
				assert_eq(cells.count(cells[at]), 1, here[at]["id"])
				assert_false(FourGifts.way(map, map.spawn, cells[at], cells).is_empty(), "%s: no way to %s" % [entry["id"], here[at]["id"]])
			var village := Npcs.on_map("town", Town.MAX_TIER, [])
			var left := _who(BanquetDay.placed(village, "town", state))
			for who: Dictionary in here:
				assert_false(who["who"] in left, "%s in two places" % who["who"])
			assert_eq(left.size(), village.filter(func(npc: Dictionary) -> bool: return not here.any(func(who: Dictionary) -> bool: return who["who"] == npc["id"])).size())


func test_nobody_is_before_the_throne_and_in_the_kitchen() -> void:
	state.mark_seen(Crowning.CROWNED)
	var met := 0
	for day in range(10, 60):
		for entry: Dictionary in Banquet.data()["menus"]:
			state.settlement.banquet = {"menu": entry["id"], "day": day}
			_at(day, 9)
			var court := Court.about(state).map(func(who: Dictionary) -> String: return who["who"])
			met += court.size()
			for who: Dictionary in BanquetDay.hands(state):
				assert_false(who["who"] in court, "%s, day %d" % [who["who"], day])
	assert_gt(met, 0, "the court sits")


func test_whoever_lays_the_hall_is_out_of_the_kitchen_from_five() -> void:
	Banquet.order("supper", state)
	_at(10, 16)
	assert_true("kitchen_perrine" in _who(BanquetDay.hands(state)))
	for entry: Dictionary in Banquet.data()["menus"]:
		state.settlement.banquet["menu"] = entry["id"]
		_at(10, 17)
		var there := BanquetDay.hands(state).map(func(who: Dictionary) -> String: return who["who"])
		assert_true("kid_pip" in there, "somebody tastes")
		assert_false(there.any(func(who: String) -> bool: return who in Banquet.data()["laying"]), entry["id"])


func test_a_few_of_the_village_speak_of_it_and_only_then() -> void:
	assert_eq(BanquetDay.word("elder", state), {}, "nothing to speak of")
	Banquet.order("supper", state)
	var talk: Dictionary = Banquet.data()["talk"]
	assert_eq(BanquetDay.word("elder", state)["line"], talk["before"]["elder"])
	assert_eq(BanquetDay.word("smith", state), {}, "the smith has work to do")
	_at(10, 20)
	Banquet.hold(state)
	assert_eq(BanquetDay.word("elder", state), {}, "they are at table")
	_at(11, 9)
	assert_eq(BanquetDay.word("elder", state)["line"], talk["after"]["elder"])
	_at(12, 9)
	assert_eq(BanquetDay.word("elder", state), {}, "the day after, never longer")
	state.settlement.banquet = {"menu": "supper", "day": 11}
	assert_eq(BanquetDay.word("elder", state)["line"], talk["missed"]["elder"])
	for when: String in talk:
		for id: String in talk[when]:
			assert_ne(Npcs.by_id(id, []), {}, id)


func test_the_journal_leads_to_it_and_to_the_plate() -> void:
	var row: Dictionary = CrownDay.waiting(state).back()
	assert_eq([row["row"], row["step"], row["map_id"], row["due"]], ["banquet", "Sign for a banquet at the council table", RoomArt.WAR_ROOM, false], "until the first")
	Banquet.order("supper", state)
	assert_eq(_who_rows().count("banquet"), 1)
	row = CrownDay.waiting(state)[0]
	assert_eq([row["row"], row["step"], row["map_id"], row["due"]], ["banquet", "Tonight at seven: a banquet in the great hall", RoomArt.HOME, true], "without a crown")
	_at(10, 20)
	assert_eq(CrownDay.waiting(state)[0]["step"], "The great hall is open, and they're waiting for you")
	_at(11, 8)
	row = CrownDay.waiting(state)[0]
	assert_eq([row["row"], row["map_id"]], ["plate", BanquetDay.KITCHEN], "they ate without the hero")
	state.world.map_id = BanquetDay.KITCHEN
	assert_string_contains(state.household.house_interact(Vector2i.ZERO, "counter")["text"], "They kept you a plate")
	assert_false("plate" in _who_rows() or "banquet" in _who_rows(), "taken")


func _who_rows() -> Array:
	return CrownDay.waiting(state).map(func(row: Dictionary) -> String: return row["row"])


func test_the_four_gifts_wait_for_the_end_of_a_banquet() -> void:
	Banquet.order("supper", state)
	_at(10, 19)
	Banquet.hold(state)
	FourGifts.call_everybody(state)
	assert_eq(int(state.settlement.house[FourGifts.EVENING]), 11)
	assert_eq(Banquet.on(state), {}, "tomorrow at seven, and nobody is at two tables")
