extends GutTest
## areas: town rooms story night
## "One Coin Short" (Duet): whose turn it is as the words go over the avenue, what
## each way of carrying them leads to, all of it through a save; the Thursdays, and
## nobody in two places on one.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: GameStateScript


func before_each() -> void:
	Tales.tells[Duet.ID] = Duet.step
	state = GameStateScript.new()
	state.new_game("Robin", "warrior", false)
	state.progression.prologue = Prologue.DONE
	state.settlement.projects.assign(Town.projects_through(4))
	state.settlement.town_tier = 4
	_at(3, 11)
	Tales.choose(Duet.ID, "ask", "yes", state)


func after_each() -> void:
	state.free()
	Tales.forget()


func _at(day: int, hour: int) -> void:
	state.world.steps = day * 1440 + hour * 60 - 360


func _carry(how: Array) -> void:
	for answer: String in how:
		Duet.take(state)
		Duet.deliver(answer, state)


func test_the_words_go_to_and_fro() -> void:
	var met: Array = []
	for i in 6:
		met.append(Duet.next_one(state))
		assert_eq(Tales.mark_for(met.back(), state), "ready", "the mark is over who gives it")
		assert_false(String(Tales.lead(Duet.ID, state)["step"]).contains("“"))
		Duet.take(state)
		met.append(Duet.next_one(state))
		assert_string_contains(Tales.lead(Duet.ID, state)["step"], Duet.message(state)["said"])
		Duet.deliver("said", state)
	assert_eq(met, ["auberon", "gudrun", "gudrun", "auberon", "auberon", "gudrun", "gudrun", "auberon", "auberon", "gudrun", "gudrun", "auberon"])
	assert_eq(Duet.message(state), {})
	assert_eq(Tales.beat(Duet.ID, state)["id"], "carry", "the street's scene ends it")


func test_a_message_is_crosser_after_one_carried_word_for_word() -> void:
	_carry(["said"])
	var cross := Duet.message(state)
	state.settlement.tales[Duet.ID].erase("kept")
	_carry(["meant"])
	assert_ne(Duet.message(state)["gives"], cross["gives"])
	assert_eq(Duet.message(state)["answers"], cross["answers"])


func test_every_way_of_carrying_them_has_its_end() -> void:
	for n in 729:
		var how: Array = []
		for i in 6:
			how.append(["said", "meant", "made"][n / int(pow(3, i)) % 3])
		state.settlement.tales[Duet.ID]["kept"] = {"answers": how}
		if Duet.ending(state) == "laugh":
			for who: String in Duet.TWO:
				if Duet.untrue(who, state) == "":
					fail_test("%s: nothing to laugh at for %s" % [how, who])
		else:
			assert_gte(how.count("said"), 3)
	assert_eq(Duet.sides(9).size(), Duet.tale()["sides"].size())


func test_it_goes_on_after_a_save() -> void:
	_carry(["said", "made"])
	Duet.take(state)
	state.settlement.tales = JSON.parse_string(JSON.stringify(state.settlement.tales))
	assert_eq(Duet.answers(state), ["said", "made"])
	assert_eq(Duet.next_one(state), "gudrun")


func test_thursdays_come_back_and_nobody_is_in_two_places() -> void:
	Tales.go_on(Duet.ID, state)
	assert_true(Duet.thursday(state), "the first is the day the tale says")
	assert_false(Duet.singing(state), "but not before seven")
	Tales.keep(Duet.ID, "sang", 3, state)
	for day in range(3, 24):
		_at(day, 20)
		if not Duet._free(state):
			continue
		assert_eq(Duet.singing(state), day % 7 == 3, "day %d" % day)
	_at(10, 20)
	var street := Duet.placed([{"id": "gudrun", "wander": true}, {"id": "osmund", "wander": true}, {"id": "mayor"}], "town", state)
	for who: Dictionary in street.slice(0, 2):
		assert_false(Crowd.about(who, 20 * 60), who["id"] + " is off the street")
	assert_eq(Duet.at_home([{"id": "auberon"}, {"id": "home_play_cat"}], "town_playhouse", state).size(), 1)


func test_they_argue_on_other_evenings_once_it_is_told() -> void:
	state.mark_seen("tale:duet")
	Tales.keep(Duet.ID, "sang", 1, state)
	# The fourth day of a season is its feast's (Almanac.FEAST_DAY).
	_at(6, 21)
	assert_true(Duet.arguing(state))
	_at(5, 21)
	assert_false(Duet.arguing(state))
	_at(8, 21)
	assert_false(Duet.arguing(state), "nor of a Thursday")
	_at(6, 21)
	assert_eq(Duet.placed([{"id": "auberon", "evening": {}}], "town_inn", state), [])
