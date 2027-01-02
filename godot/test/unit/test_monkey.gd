extends GutTest
## What the monkey's eyes take for wrong (MonkeyWatch), and what they leave alone.

var _hand: Monkey
var _watch: MonkeyWatch


func before_each() -> void:
	GameState.new_game()
	_hand = autofree(Monkey.new(7, 1.0, HarnessFlags.new(PackedStringArray(["--monkey", "7:1"]))))
	_watch = _hand.watch


func after_each() -> void:
	OS.remove_logger(_watch.ear)


func test_a_number_under_nought_is_told_once_and_a_place_at_sea_is_not() -> void:
	_watch.numbers({"gold": 3, "boat": {"x": -4}, "packs": [{"qty": -1}, {"qty": -2}]}, "")
	assert_eq(_watch.found.keys(), ["under nought :: .packs[].qty"])
	_watch.numbers({"at": NAN, "hp": INF}, "")
	assert_has(_watch.found, "not a number :: .at")
	assert_has(_watch.found, "not a number :: .hp")


func test_a_new_game_says_the_same_once_loaded_and_saved_again() -> void:
	_watch.save_and_load()
	assert_eq(_watch.found, {})


func test_an_error_is_heard_and_told_by_where_it_comes_from() -> void:
	_watch.ear._log_error("f", "res://scripts/some.gd", 12, "x == null", "", false, Logger.ERROR_TYPE_SCRIPT, [] as Array[ScriptBacktrace])
	_watch.ear._log_error("f", "res://scripts/some.gd", 3, "careful", "", false, Logger.ERROR_TYPE_WARNING, [] as Array[ScriptBacktrace])
	assert_eq(_watch.ear.taken().map(func(said: Array) -> String: return said[0]), ["x == null (some.gd:12 f)"])


## The seed alone says what is pressed: the same keys from the same dice, and the less tried the likelier.
func test_a_seed_presses_the_same_keys() -> void:
	var other: Monkey = autofree(Monkey.new(7, 1.0, HarnessFlags.new()))
	OS.remove_logger(other.watch.ear)
	var mine: Array[String] = []
	var theirs: Array[String] = []
	for _press in 40:
		mine.append(_hand._least("a page", Monkey.ON_A_SCREEN))
		theirs.append(other._least("a page", Monkey.ON_A_SCREEN))
	assert_eq(mine, theirs)
	assert_gt(mine.filter(func(key: String) -> bool: return mine.count(key) == 1).size(), 5)
