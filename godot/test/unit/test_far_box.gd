extends GutTest
## areas: travel
## The far courier's letters (FarBox): one a day, each answered, then a line a day for good.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	autofree(state)


func _day(day: int) -> void:
	state.world.steps = (day + 0.5) * DayNight.DAY_CYCLE_STEPS


func test_a_letter_a_day_each_beginning_with_what_was_answered() -> void:
	var letters: Array = FarBox.doc()["letters"]
	for n in letters.size():
		_day(3 + n)
		assert_true(FarBox.full(state), "day %d brings one" % n)
		var lines: Array = FarBox.letter(state)["lines"]
		if n > 0:
			assert_eq(lines[0], letters[n]["answers"][(n - 1) % 3], "it heard what was written back")
		assert_eq((FarBox.letter(state)["writes"] as Array).size(), 3)
		FarBox.take(n % 3, state)
		assert_false(FarBox.full(state), "and no more that day")
	assert_eq(FarBox.answered(state), letters.size())


func test_the_days_after_bring_a_line_in_turn_and_ask_nothing() -> void:
	Tales.keep(FarBox.ID, "answered", 4, state)
	var after: Array = FarBox.doc()["after"]
	for n in after.size() + 1:
		_day(20 + n)
		assert_eq(FarBox.letter(state), {"lines": [after[n % after.size()]]})
		FarBox.take(0, state)
	assert_eq(FarBox.answered(state), 4)


func test_their_stamps_are_things_of_this_world() -> void:
	for letter: Dictionary in FarBox.doc()["letters"]:
		if letter.has("stamp"):
			assert_false(Catalog.item(letter["stamp"]).is_empty(), letter["stamp"])
