extends GutTest
## areas: travel story quest
## The letters of the Isle of Lost Letters (LostLetters): a bag a day of them, each
## known by whom it is for, never named before; the tale told once all are delivered
## and the last one read, through a save; the thanks in the post box, one a morning;
## and the waves that bring them in (Tideline).

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.new_game("Robin", "warrior", false)
	state.settlement.town_tier = 4
	state.progression.prologue = Prologue.DONE
	for map_id: String in ["town", "saltmere", "overworld", "greyhold"]:
		state.world.discovered[map_id] = {Vector2i(1, 1): true}
	_at(3)


func after_each() -> void:
	state.free()
	Tales.forget()


func _at(day: int) -> void:
	state.world.steps = day * 1440 + 300


func test_every_letter_has_somebody_a_front_and_an_answer() -> void:
	var whose := LostLetters.letters().map(func(each: Dictionary) -> String: return each["for"])
	assert_gte(whose.size(), 12)
	for letter: Dictionary in LostLetters.letters():
		assert_eq(whose.count(letter["for"]), 1, "one for " + letter["for"])
		var who := Npcs.by_id(letter["for"], [])
		assert_false(who.is_empty(), letter["for"])
		var front: String = letter["address"]
		for word: String in String(who.get("name", "")).split(" "):
			assert_false(word.length() > 3 and word != "Smith" and word != "Merchant" and word in front, "the front never names them: " + front)
		for line: String in [letter["thanks"]] + letter["said"] + letter.get("before", []):
			assert_lte(line.length(), 125, line)
	for asked: Dictionary in LostLetters.doc()["weighs"]:
		assert_true(LostLetters.doc()["wrong"].has(asked["basket"]), asked["clue"])
		assert_lte(String(asked["clue"]).length(), 125, asked["clue"])
	for lines: Array in LostLetters.doc()["says"].values():
		for line: String in lines:
			assert_lte(line.length(), 125, line)


func test_a_bag_a_day_until_all_are_home_and_hers_is_the_last_word() -> void:
	assert_eq(LostLetters.stands(state), "new")
	Tales.go_on(LostLetters.TALE, state)
	var day := 3
	var bags := 0
	while LostLetters.stands(state) != "yours" and bags < 20:
		_at(day)
		assert_eq(LostLetters.stands(state), "tide")
		var bag := LostLetters.give(state)
		bags += 1
		assert_eq(LostLetters.stands(state), "carry")
		assert_eq(LostLetters.carried_for("nobody", state), {})
		for letter: Dictionary in bag:
			var says := Tales.lead(LostLetters.TALE, state)
			assert_string_contains(says["step"] + says["hint"], letter["address"])
			assert_ne(says["hint"], "", "something more than the objective again")
			assert_false(says["step"] in says["hint"], "the one under way isn't said twice")
			LostLetters.deliver(LostLetters.carried_for(letter["for"], state), state)
		if LostLetters.stands(state) != "yours":
			assert_eq(LostLetters.stands(state), "tomorrow")
		state = _again(state)
		day += 1
	assert_eq(LostLetters.delivered(state).size(), LostLetters.letters().size())
	assert_lte(bags, 6)
	Tales.go_on(LostLetters.TALE, state)
	assert_eq(LostLetters.stands(state), "told")


func _again(was: GameStateScript) -> GameStateScript:
	var now := GameStateScript.new()
	now.apply(SaveCodec.reread(was.to_dict()))
	was.free()
	return now


func test_those_not_met_are_waited_for() -> void:
	Tales.go_on(LostLetters.TALE, state)
	state.world.discovered.erase("greyhold")
	Tales.keep(LostLetters.TALE, "done", LostLetters.letters().map(func(each: Dictionary) -> String: return each["id"]).filter(func(id: String) -> bool: return id != "gate"), state)
	assert_eq(LostLetters.stands(state), "nobody")
	state.world.discovered["greyhold"] = {Vector2i(1, 1): true}
	assert_eq(LostLetters.next_bag(state).size(), 1)


func test_the_first_bag_is_one_letter_even_for_who_never_went_to_saltmere() -> void:
	state.world.discovered.erase("saltmere")
	Tales.go_on(LostLetters.TALE, state)
	assert_eq(LostLetters.give(state).size(), 1)


func test_thanks_come_one_a_morning_and_not_the_same_day() -> void:
	assert_eq(LostLetters.thanks(state), "")
	Tales.go_on(LostLetters.TALE, state)
	for letter: Dictionary in LostLetters.give(state):
		LostLetters.deliver(letter, state)
	assert_eq(LostLetters.thanks(state), "")
	_at(4)
	assert_string_contains(LostLetters.thanks(state), "Ola")
	assert_eq(LostLetters.thanks(state), "")
	_at(5)
	assert_eq(LostLetters.thanks(state), "")


func test_a_wave_puts_down_what_it_brings_where_it_reached() -> void:
	for n in 40:
		var brought := Tideline.brings(n)
		assert_between(brought.size(), 2, 3)
		for one: Dictionary in brought:
			assert_between(float(one["up"]), 6.0, Tideline.edge(n, Tideline.UP, one["x"]), "wave %d" % n)
		assert_eq(Tideline.edge(n, Tideline.PERIOD - 0.01, 1560.0), 0.0, "gone before the next")
	# Each letter stays long enough to run from the office door to it and back.
	assert_gt(Tideline.PERIOD, 4.0)
