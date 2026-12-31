extends GutTest
## areas: story travel field
## A small camp of the realm (Realm, battles.json): the company is at blows there
## from the moment it is sent, whatever the hour; lent a hand or not it is never
## worse off than by itself, and an old save with the company out finds it there.

const DAY := DayNight.DAY_CYCLE_STEPS
const GameStateScript := preload("res://scripts/state/game_state.gd")
var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.new_game("Tom", "warrior")
	state.settlement.projects.assign(["the_inn"])
	state.mark_seen(Crowning.CROWNED)
	for hire: Dictionary in Town.guard()["hires"]:
		state.mark_seen(Guard.key(hire["id"]))
	state.pack.gold = 9000
	state.world.map_id = "town"


func after_each() -> void:
	state.free()


func _camps() -> Array:
	return Realm.camps().filter(func(entry: Dictionary) -> bool: return entry["alone"])


func test_they_are_at_it_at_once_whatever_the_hour_till_midnight() -> void:
	for hour: int in [0, 5, 11, 16, 17]:
		state.world.steps = 3.0 * DAY + 60 * hour
		Realm.send("goblins", state)
		assert_eq(Realm.fighting(state).get("id", ""), "goblins", "there already, %d hours after six" % hour)
		assert_true(Realm.back(state).is_empty() and Realm.waiting(state).is_empty(), "and nowhere else")
		assert_true(Realm.just_left(state), "by the short cut")
		state.world.steps += Realm.FIGHTS - 1
		assert_false(Realm.fighting(state).is_empty(), "time to walk there, even sent late")
		state.world.steps = 4.0 * DAY
		assert_true(Realm.fighting(state).is_empty(), "over by the morning")
		Realm.recall(state)


func test_past_midnight_the_camp_is_free_to_whoever_stands_there_and_told_at_home_in_the_morning() -> void:
	state.world.steps = 3.0 * DAY
	Realm.send("bones", state)
	state.world.steps = 3.0 * DAY + Realm.MIDNIGHT
	assert_true(Realm.fighting(state).is_empty())
	assert_true(Realm.back(state).is_empty(), "nobody comes to the castle at midnight")
	state.world.map_id = "overworld"
	assert_eq(Realm.back(state).get("id", ""), "bones", "told there and then")
	state.world.map_id = "town"
	state.world.steps = 4.0 * DAY
	assert_eq(Realm.back(state).get("id", ""), "bones", "and here in the morning, as ever")


func test_an_old_save_with_the_company_out_finds_it_fighting_or_home() -> void:
	state.world.steps = 5.0 * DAY + 300
	state.settlement.realm["out"] = {"camp": "fen", "since": 5 * DAY + 10}
	assert_eq(Realm.fighting(state).get("id", ""), "fen")
	state.world.steps = 6.0 * DAY + 1
	assert_eq(Realm.back(state).get("id", ""), "fen")


func test_the_great_camps_wait_as_before() -> void:
	state.world.steps = 3.0 * DAY
	Realm.send("orcs", state)
	state.world.steps += Realm.MARCH
	assert_eq(Realm.waiting(state).get("id", ""), "orcs")
	state.world.steps += 3 * DAY
	assert_true(Realm.fighting(state).is_empty() and Realm.back(state).is_empty())
	assert_eq(Realm.waiting(state).get("id", ""), "orcs", "for days if need be")


func test_each_small_camp_has_whoever_leads_it_two_waves_and_a_share_nobody_farms() -> void:
	assert_eq(_camps().size(), 5)
	for camp: Dictionary in _camps():
		var fight := Battles.of(camp["id"])
		var figures: Array = Guard.one(camp["lead"])["who"]
		assert_has(figures, Soldier.SHEETS[fight["captain"]], "%s: led by whoever the map says" % camp["id"])
		var kinds: Array = fight["who"].map(func(each: Array) -> String: return Soldier.SHEETS[each[2]])
		assert_has(kinds, camp["keepers"][0]["sprite"], "%s: whoever keeps it was in it" % camp["id"])
		assert_eq(fight["foes"].size(), 2, camp["id"])
		assert_lte(fight["met"].size(), fight["who"].size() + 1)
		assert_eq(fight["met"].size(), fight["foes"][0].size(), "%s: each of the first wave has its place" % camp["id"])
		assert_lt(int(fight["gold"]), int(camp["cost"]) / 2, "%s: sending costs far more" % camp["id"])
		for id: String in fight["found"]:
			assert_false(Catalog.item(id).is_empty(), id)
		for which: String in ["hail", "more", "won"]:
			for said: Array in fight[which]:
				assert_lt(String(said[1]).length(), 56, "%s: short enough to shout" % said[1])
