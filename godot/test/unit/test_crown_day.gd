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
	state.settlement.banquet = {"held": 1, "last": {"menu": "supper", "day": 0}}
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
	assert_eq(_steps(), ["Mira the Weaver is waiting before the throne.", "Next at the council table: Fenwick, captain (600 gold)"])
	assert_eq(CrownDay.lead(state)["who"], "settler_mira")
	_at(3, 14)
	assert_eq(CrownDay.lead(state)["title"], "The council table", "nobody has signed at it yet")
	state.pack.gold = 50000
	for hire: Dictionary in Town.guard()["hires"]:
		Guard.sign_on(hire["id"], state)
	assert_eq(CrownDay.lead(state)["title"], "The great map", "the great works can wait, the company can't")
	_at(4, 14)
	assert_eq(CrownDay.lead(state)["step"], "Captain Fenwick has a report for you")
	assert_eq(CrownDay.lead(state)["map_id"], "town")
	Guard.take(state)
	for work: Dictionary in Town.royal()["works"]:
		Royal.order(work["id"], state)
	assert_eq(_steps(), ["Send the company out: The east road (600 gold)", "Next at the council table: The bridge's spears (2400 gold)"], "the yard stands: there are squads to sign for")
	for hire: Dictionary in Town.guard()["hires"]:
		state.mark_seen(Guard.key(hire["id"]))
	assert_eq(_steps(), ["Send the company out: The east road (600 gold)"], "all signed, all told")


## From the first camp to the country, something to go and do is always told:
## the camp there is gold and a leader for, whom to sign when nobody can lead
## to those left, a promise that can be paid, the night before and the square.
func test_the_realm_is_told_from_the_first_camp_to_the_country() -> void:
	state.mark_seen(Crowning.CROWNED)
	_at(3, 14)
	state.pack.gold = 50000
	Guard.sign_on("captain", state)
	state.pack.gold = 2600
	assert_eq(CrownDay.lead(state)["step"], "Send the company out: The Ash Fields (2500 gold)", "the first the captain leads")
	assert_eq(CrownDay.lead(state)["place"], "Your castle")
	state.pack.gold = 100
	assert_eq(CrownDay.lead(state), {}, "nothing it can pay for")
	assert_has(_steps(), "Send the company out: The Ash Fields (2500 gold)", "still in the journal")
	state.pack.gold = 50000
	Realm.send("orcs", state)
	assert_eq(CrownDay.lead(state), {}, "they are out")
	for id: String in ["orcs", "trolls", "turncoats", "yetis"]:
		Realm.free_camp(id, state)
	assert_eq(CrownDay.lead(state)["step"], "Next at the council table: Odd and Even (1200 gold)", "nobody to lead to those left")
	for entry: Dictionary in Realm.camps():
		Realm.free_camp(entry["id"], state)
	assert_eq(CrownDay.lead(state), {}, "the rest can wait")
	Realm.join("saltmere", false, state)
	assert_eq(CrownDay.lead(state)["step"], "Keep your word to Saltmere (1500 gold)")
	Realm.keep("saltmere", state)
	assert_eq(CrownDay.lead(state), {})
	for entry: Dictionary in Realm.places():
		Realm.join(entry["id"], true, state)
	assert_eq(CrownDay.lead(state)["step"], "Sleep on it: all five have joined you")
	_at(4, 8)
	assert_eq(CrownDay.lead(state)["step"], "Go and see who has come to the square", "before the court and the report")
	assert_eq(CrownDay.lead(state)["map_id"], "town")
	Country.found(state, "goatland", "green", "feather")
	Guard.take(state)
	state.settlement.house[Court.HEARD] = 4
	assert_eq(CrownDay.lead(state), {})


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


func test_a_banquet_paid_for_leads_before_an_errand() -> void:
	var errand: String = Quests.all().filter(func(quest: Dictionary) -> bool: return not Journal.is_main_line(quest))[0]["id"]
	state.progression.quests[errand] = {}
	var banquet := {"row": "banquet", "title": "The feast"}
	assert_eq(Bearing.after(state.progression, state.settlement, {}, {}, null, banquet), banquet)
	assert_ne(Bearing.after(state.progression, state.settlement, {}, {}, null, {"row": "table"}), {"row": "table"}, "the rest of the crown's waits its turn")


func test_what_it_leads_to_is_there() -> void:
	for piece: String in ["bed_straw", "throne", "table_council", "map_realm"]:
		assert_eq(([Bearing.CASTLE] + RoomArt.WINGS).filter(func(room: String) -> bool: return RoomArt.placed(room, piece).has_area()).size(), 1, piece)
	state.progression.story_seen.erase(Crowning.CROWNED)
	var bed := CrownDay.lead(state)
	assert_eq([bed["map_id"], bed["place"]], ["castle_chamber", "Your castle"], "one sleeps in the chamber")
	assert_eq(MapData.load_by_id("castle_chamber").tile_at(bed["cell"] + Vector2i.UP * 2), "bed", "at the foot of the bed")
	GameState.settlement.house = {"owned": true, "tier": Crowning.CASTLE}
	assert_eq(Bearing.way_out(RoomArt.HOME, "castle_chamber"), Vector2i(1, 12), "through the hall's own door")
	assert_eq(Bearing.way_out(RoomArt.HOME, "town"), Vector2i(19, 20))
	GameState.settlement.house = {"owned": true, "tier": 1}
	assert_eq(Bearing.way_out(RoomArt.HOME, "town"), Vector2i(8, 10))


## The captain sits at table: his report by the door waits till eleven.
func test_at_a_feast_the_next_line_is_the_feasts() -> void:
	state.mark_seen(Crowning.CROWNED)
	state.pack.gold = 50000
	Guard.sign_on(Guard.CAPTAIN, state)
	state.settlement.banquet = {"held": 1, "last": {"menu": "supper", "day": 4}}
	_at(4, 20)
	assert_false(Guard.report(state).is_empty(), "he has one")
	assert_eq(CrownDay.lead(state)["row"], "banquet")
	assert_eq(CrownDay.waiting(state).filter(func(one: Dictionary) -> bool: return one["row"] == "report" and one["due"]), [])
