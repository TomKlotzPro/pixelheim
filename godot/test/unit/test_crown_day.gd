extends GutTest
## areas: quest town story rooms
## What the castle has waiting (CrownDay), in the journal's rows and, once
## nothing else is asked, on the Next line.

const GameStateScript := preload("res://scripts/state/game_state.gd")
var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.new_game("Tom", "warrior")
	state.settlement.town_tier = Town.MAX_TIER
	state.settlement.house.merge({"owned": true, "tier": Crowning.CASTLE}, true)
	_at(3, 8)


func after_each() -> void:
	state.free()


func _at(day: int, hour: int) -> void:
	state.world.steps = day * 1440 + hour * 60 - 360


func _steps() -> Array:
	return CrownDay.waiting(state).map(func(one: Dictionary) -> String: return one["step"])


func test_the_road_to_the_crown_is_told() -> void:
	state.settlement.house["tier"] = Crowning.CASTLE - 1
	assert_eq(_steps(), [], "nothing before the castle")
	state.settlement.house["tier"] = Crowning.CASTLE
	assert_eq(_steps(), ["Sleep in your castle tonight"])
	state.mark_seen(Crowning.NIGHT)
	assert_eq(_steps(), ["Go and see who is whispering outside"])


func test_the_crowns_morning_and_the_table_until_all_is_signed() -> void:
	state.mark_seen(Crowning.CROWNED)
	assert_eq(_steps(), ["Mira the Weaver is waiting before the throne.", "Next at the council table: Fenwick, captain (1500 gold)"])
	assert_eq(CrownDay.lead(state)["who"], "settler_mira")
	_at(3, 14)
	assert_eq(CrownDay.lead(state)["title"], "The council table", "nobody has signed at it yet")
	state.pack.gold = 50000
	for hire: Dictionary in Town.guard()["hires"]:
		Guard.sign_on(hire["id"], state)
	assert_eq(CrownDay.lead(state), {}, "the great works can wait")
	_at(4, 14)
	assert_eq(CrownDay.lead(state)["step"], "Captain Fenwick has a report for you")
	assert_eq(CrownDay.lead(state)["map_id"], "town")
	Guard.take(state)
	for work: Dictionary in Town.royal()["works"]:
		Royal.order(work["id"], state)
	assert_eq(_steps(), [], "all signed, all told")


func test_the_journal_has_a_row_and_the_next_line_leads_once_nothing_else_is_asked() -> void:
	state.mark_seen(Crowning.CROWNED)
	var rows := Journal.rows(state.progression, state.settlement, {}, {}, false, 3, CrownDay.waiting(state)).filter(func(row: Dictionary) -> bool: return row["lead"].has("row"))
	assert_eq(rows.map(func(row: Dictionary) -> String: return row["title"]), ["The morning's audience", "The council table"])
	assert_eq(rows[0]["line"], "Mira the Weaver is waiting before the throne\u00a0- Your castle")
	assert_false(rows[0]["follows"])
	var lead := CrownDay.lead(state)
	assert_true(Bearing.active(state.progression, state.settlement, {}, {}, null, lead)["main"], "the story first")
	assert_eq(Bearing.after(state.progression, state.settlement, {}, {}, null, lead), lead)
	for id: String in ["ending_stay", "first_lamp"]:
		state.mark_seen(id)
	assert_eq(Journal.followed(state.progression, state.settlement, {}, lead), "court", "the bow is on its row")


func test_what_it_leads_to_is_there() -> void:
	for piece: String in ["bed_straw", "throne", "table_council"]:
		assert_true(RoomArt.placed("%s@%d" % [RoomArt.HOME, Crowning.CASTLE], piece).has_area(), piece)
