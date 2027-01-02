extends GutTest
## areas: town story rooms
## What each name of the village's gives (Standing.may), in hand at that name and
## not before: the ladder climbed step by step, in the village's own words until
## there is a crown, and nothing lost by whoever was crowned before all this.

const ROYAL := "crown|Majest|throne|castle|[Rr]oyal|reign"


func before_each() -> void:
	GameState.new_game("Robin", "warrior")
	GameState.progression.prologue = Prologue.DONE
	GameState.pack.gold = 50000
	GameState.world.steps = 3 * 1440 + 8 * 60


func after_each() -> void:
	GameState.new_game("Robin", "warrior")


## The hero as the village has them on the day it says the name `step`.
func _called(step: int) -> void:
	var asked: Dictionary = Standing.all()[step]
	GameState.settlement.town_tier = maxi(1, int(asked["town"]))
	GameState.settlement.house = {"owned": int(asked["house"]) > 0, "tier": maxi(1, int(asked["house"])), "storage": {}}
	for told in range(1, step + 1):
		GameState.mark_seen(Standing.seen_id(told))


func _signs(id: String) -> bool:
	return Guard.blocker(Guard.one(id), GameState) == ""


func _sends(id: String) -> bool:
	var entry := Realm.camp(id)
	GameState.mark_seen(Guard.key(entry["lead"]))
	return Realm.blocker(entry, GameState) == ""


func test_each_name_opens_what_it_gives_and_not_before() -> void:
	_called(2)
	assert_eq(CouncilScreen.ribbons(), [], "nothing to sign yet")
	assert_false(Standing.laid(RoomArt.TOWN_HALL, GameState).has("council"))
	_called(3)
	assert_eq(CouncilScreen.ribbons(), [CouncilScreen.GUARD])
	assert_true(Standing.laid(RoomArt.TOWN_HALL, GameState).has("council"), "the great map in the town's hall")
	assert_ne(Guard.sign_on(Guard.CAPTAIN, GameState), "")
	assert_true(_signs("twins") and _signs("nan"))
	assert_false(_signs("john") or _signs("wick"), "three of them, for a start")
	assert_true(_sends("goblins"))
	assert_false(_sends("orcs"), "a great camp wants the company")
	assert_ne(Royal.blocker(Royal.work(Royal.MARKET), GameState), "")
	_called(4)
	assert_eq(CouncilScreen.ribbons(), [CouncilScreen.GUARD, CouncilScreen.WORKS])
	assert_true(_signs("john") and _signs("wick") and _sends("orcs"))
	assert_eq(Royal.blocker(Royal.work(Royal.MARKET), GameState), "")
	GameState.settlement.house["tier"] = Crowning.CASTLE
	assert_eq(CouncilScreen.ribbons().size(), 3, "a hall of one's own to feast in")
	assert_false(Standing.laid(RoomArt.TOWN_HALL, GameState).has("council"), "the map went up the hill")
	GameState.mark_seen(Crowning.CROWNED)
	assert_eq(CouncilScreen.ribbons().size(), 4)


## Crowned before the names gave anything: all of it, and nothing told again.
func test_an_old_crown_keeps_everything() -> void:
	GameState.settlement.town_tier = 4
	GameState.settlement.house = {"owned": true, "tier": Crowning.CASTLE, "storage": {}}
	GameState.mark_seen(Crowning.CROWNED)
	assert_eq(CouncilScreen.ribbons().size(), 4)
	assert_ne(Guard.sign_on(Guard.CAPTAIN, GameState), "")
	assert_true(_signs("john") and _sends("orcs"))
	assert_eq(Guard.post(Guard.one(Guard.CAPTAIN), GameState.settlement), "By the castle's door")
	assert_eq(Realm.flag(GameState.settlement), "red_crown")


## Nobody speaks of a crown to somebody without one: the guard, the company, the
## camps, the works and the journal.
func test_no_crown_is_spoken_of_before_there_is_one() -> void:
	_called(4)
	for hire: Dictionary in Town.guard()["hires"]:
		GameState.mark_seen(Guard.key(hire["id"]))
	GameState.world.steps += 1440
	var said: Array[String] = [Guard.report(GameState)["line"]]
	for hire: Dictionary in Town.guard()["hires"]:
		said.append_array([hire["name"], hire["words"], hire["line"], Guard.post(hire, GameState.settlement)])
		for who: String in hire["who"]:
			var npc := Npcs.by_id(who, [])
			said.append_array(npc["lines"])
			for once: Dictionary in npc.get("once", []):
				said.append(once["line"])
	for entry: Dictionary in Realm.camps():
		said.append_array([entry["land"], entry["words"], entry["sent"], entry["report"]])
		for keeper: Dictionary in entry["keepers"]:
			said.append_array(keeper.get("lines", []) + keeper.get("evening", {}).get("lines", []))
	for work: Dictionary in Town.royal()["works"].map(Royal.told):
		said.append_array([work["name"], work["where"], work["words"], work["line"]])
	for row: Dictionary in CrownDay.waiting(GameState):
		said.append_array([row["title"], row["step"], row["detail"]])
	var battles := Battles.data()
	said.append_array([battles["later"], battles["again"]])
	for camp: Dictionary in battles["camps"].values():
		said.append_array(camp.get("ask", []))
		for shout: String in ["hail", "more", "won"]:
			for line: Array in camp.get(shout, []):
				said.append(line[1])
	var royal := RegEx.create_from_string(ROYAL)
	for line in said:
		assert_null(royal.search(Standing.addressed(line)), line)
	assert_eq(Standing.addressed("Majesté\u202f! Attention à la…"), "Attention à la…", "and in French")
	assert_eq(Standing.addressed("J'ai pas peur, Majesté\u202f!"), "J'ai pas peur\u202f!")
	assert_eq(Realm.flag(GameState.settlement), "red_letter")
	assert_true(WorldArt.has("things", "standard_red_letter"), "the village's own standard")


func test_the_guard_stands_about_the_village_until_there_is_a_castle() -> void:
	_called(3)
	for id: String in ["captain", "twins", "nan"]:
		GameState.mark_seen(Guard.key(id))
	for tier: int in [3, 4]:
		var map := MapData.load_tiered("town", Town.projects_through(tier), tier - 1)
		for hire: Dictionary in Town.guard()["hires"]:
			for id: String in hire["who"]:
				var npc := Npcs.by_id(id, [])
				var at := Vector2i(int(npc["x"]), int(npc["y"]))
				assert_lt(at.x, 76, "%s, this side of the bridge" % id)
				assert_true(map.is_walkable(at), "%s's post at %d" % [id, tier])
	var there := Npcs.on_map("town", 3, [], Town.projects_through(3), true, false, func(when: Dictionary) -> bool: return Npcs.beat_met(when, GameState.progression, GameState.settlement, GameState.post)).map(func(npc: Dictionary) -> String: return npc["id"])
	for id: String in ["greyhold_fenwick", "guard_odd", "guard_even", "guard_nan"]:
		assert_has(there, id)


## What the mayor hands over with each name is drawn, says what it lets one do, and
## hangs in every home whoever bears the name can have.
func test_each_name_comes_with_a_thing_that_hangs_at_home() -> void:
	for step in range(1, Standing.all().size()):
		var name: Dictionary = Standing.all()[step]
		assert_true(WorldArt.has("things", "named_" + name["art"]), name["art"])
		assert_ne(name["lets"], "")
		for tier in range(maxi(1, int(name["house"])), Crowning.CASTLE + 1):
			_called(step)
			GameState.settlement.house["tier"] = tier
			var home: Dictionary = RoomArt.layouts()[RoomArt.HOME if tier == 1 else "%s@%d" % [RoomArt.HOME, tier]]["improved"]
			assert_eq(Standing.laid(RoomArt.HOME, GameState), {"named": step})
			assert_true(home.has("named:%d" % step), "name %d in home %d" % [step, tier])


# ---- the share --------------------------------------------------------------------

func _morning(day: int) -> bool:
	GameState.world.steps = day * DayNight.DAY_CYCLE_STEPS + 30
	return Share.note(GameState)


func test_a_purse_waits_the_morning_after_a_day_somebody_was_thankful() -> void:
	_called(1)
	Thanks.give("load", GameState)
	assert_false(_morning(4) or _morning(5))
	assert_eq(GameState.settlement.share, {}, "nobody's right hand yet")
	_called(2)
	_morning(6)
	assert_eq(Share.waits(GameState), 0, "what was done before is not owed")
	Thanks.give("load", GameState)
	assert_false(Share.note(GameState), "not before the morning")
	assert_true(_morning(7))
	assert_eq(Share.waits(GameState), 10)
	assert_false(_morning(8), "a day nobody was the better for")
	assert_false(_morning(20), "nor the ones slept through")
	assert_eq(Share.waits(GameState), 10, "what lies there waits")
	for day in range(21, 27):
		Thanks.give("load", GameState)
		_morning(day)
	assert_eq(Share.waits(GameState), 30, "three days' worth, no more")
	var gold := GameState.pack.gold
	assert_eq([Share.take(GameState), GameState.pack.gold, Share.waits(GameState)], [30, gold + 30, 0])
	assert_eq(Share.take(GameState), 0)


func test_the_share_grows_with_the_name_and_with_the_places() -> void:
	var worth: Array[int] = []
	for step: int in [1, 2, 3, 4]:
		_called(step)
		worth.append(Share.pays(GameState))
	GameState.mark_seen(Crowning.CROWNED)
	worth.append(Share.pays(GameState))
	assert_eq(worth, [0, 10, 60, 150, 300] as Array[int])
	Realm.join("saltmere", true, GameState)
	assert_gt(Share.pays(GameState), 300)


## Left to the village, a week's buys a thing each time, seen from the next morning, and
## nothing waits on the mat meanwhile.
func test_a_weeks_share_left_to_the_village_buys_something() -> void:
	_called(2)
	_morning(6)
	for id: String in Share.words()["bought"]:
		var day := Gathering.day_of(GameState.world.steps)
		GameState.settlement.share["waits"] = 1
		assert_has(Share.answers(GameState), "leave")
		var gold := GameState.pack.gold
		assert_eq(Share.write("leave", GameState), 0)
		assert_eq([GameState.pack.gold, Share.waits(GameState)], [gold, 0])
		assert_does_not_have(Share.laid(GameState), id, "not overnight yet")
		assert_eq(Share.answers(GameState), ["take"] as Array[String], "once a week")
		Thanks.give("load", GameState)
		assert_false(_morning(day + 1), "it's theirs this week")
		assert_has(Share.laid(GameState), id)
		_morning(day + 7)
	assert_does_not_have(Share.answers(GameState), "leave", "they've run out of ideas")


func test_what_it_buys_has_its_place_at_every_age() -> void:
	for age: int in [2, 3, 4]:
		var map := MapData.load_tiered("town", Town.projects_through(age), 1)
		var kept := Hamlet.kept_on(map)
		kept.merge(Yards.kept())
		var bought: Array[String] = []
		bought.assign(Share.words()["bought"])
		var laid: Array = Hamlet.plan(map, kept, Yards.plan(map, age, false, bought))["pieces"].map(func(piece: Dictionary) -> String: return piece.get("ruling", ""))
		for id in bought:
			assert_has(laid, id, "age %d" % age)


## Asked for twice, they pay, and nothing is built for a week, unless it's put right.
func test_a_share_asked_for_twice_holds_up_the_next_roof() -> void:
	_called(2)
	_morning(6)
	GameState.settlement.share["waits"] = 2
	var gold := GameState.pack.gold
	assert_eq(Share.write("twice", GameState), 40)
	assert_eq(GameState.pack.gold, gold + 40)
	assert_ne(Share.late(GameState), "")
	assert_eq(GameState.holdings.fund_project("street_lamps"), "", "late")
	_morning(12)
	assert_ne(Share.late(GameState), "")
	assert_does_not_have(Share.answers(GameState), "twice")
	_morning(13)
	assert_eq(Share.late(GameState), "")
	GameState.progression.pebbles[Share.TWICE]["day"] = 13
	GameState.pack.gold = 5000
	Pebbles.right(Share.TWICE, GameState)
	assert_eq(Share.late(GameState), "", "the nails are bought")


# ---- the desk ---------------------------------------------------------------------

func _at_desk(day: int, hour: int) -> Dictionary:
	GameState.world.steps = (day * 24 + hour - 6) * 60
	return Desk.waiting(GameState)


func test_two_wait_at_the_desk_some_mornings_never_two_running() -> void:
	_called(1)
	assert_eq(_at_desk(4, 9), {}, "no desk yet")
	assert_false(Standing.laid(RoomArt.TOWN_HALL, GameState).has("desk"))
	_called(2)
	assert_true(Standing.laid(RoomArt.TOWN_HALL, GameState).has("desk"))
	assert_eq(_at_desk(5, 18).get("id", ""), "bucket", "the first, the very day there is a desk")
	var last := -9
	var heard := 0
	for day in range(6, 40):
		if _at_desk(day, 9).is_empty():
			continue
		var case := Desk.waiting(GameState)
		assert_gt(day - last, 1, "day %d" % day)
		last = day
		if day % 4 == 0 and heard > 0:
			continue  # Nobody came to hear them: they are back another morning.
		Desk.rule(GameState, case["id"], case["options"][heard % 2]["id"])
		heard += 1
		assert_eq(_at_desk(day, 10), {}, "one a morning")
	assert_eq(heard, Desk.data()["cases"].size(), "all of them, none lost")
	assert_eq(Thanks.times(GameState.progression, GameState.settlement)["quarrel"], heard)
	var after := preload("res://scripts/state/game_state.gd").new()
	after.apply(SaveCodec.normalize(GameState.to_dict()))
	assert_eq(Desk.rulings(after.progression.story_seen).size(), heard, "kept")
	assert_eq(after.settlement.house.get(Desk.HEARD, -1), GameState.settlement.house[Desk.HEARD])
	after.free()


func test_each_answer_is_seen_in_the_village_and_both_speak_of_it() -> void:
	for ruling in Desk.answers():
		assert_true(Yards.RULINGS.any(func(piece: Dictionary) -> bool: return piece["ruling"] == ruling), "%s is seen" % ruling)
		for id: String in Catalog.one(Desk.data()["cases"], ruling.get_slice(":", 1))["who"]:
			assert_ne(Npcs.reaction(Npcs.by_id(id, []), {"kind": "desk", "of": ruling.trim_prefix("desk:")}), "", "%s on %s" % [id, ruling])


func test_they_stand_before_it_and_the_mayor_hears_nothing() -> void:
	_called(2)
	_at_desk(5, 9)
	var hall := MapData.load_tiered(RoomArt.TOWN_HALL, [], 1)
	var who := Desk.about(GameState)
	assert_eq(who.map(func(one: Dictionary) -> String: return one["who"]), ["villager_ana", "smith"])
	for one: Dictionary in who:
		assert_true(hall.is_walkable(Vector2i(int(one["x"]), int(one["y"]))))
	var folk := Desk.placed(Npcs.on_map(RoomArt.TOWN_HALL, 2, [], []), RoomArt.TOWN_HALL, GameState)
	assert_eq(Catalog.one(folk, "mayor")["lines"], Desk.data()["busy"])
	assert_false(Desk.placed(Npcs.on_map("town", 2, [], []), "town", GameState).any(func(one: Dictionary) -> bool: return one["id"] == "villager_ana"), "she isn't in her garden meanwhile")
