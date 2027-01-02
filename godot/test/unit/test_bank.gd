extends GutTest
## Mirelle's bank: the sums chosen on its page (SumSlider).

var _kept := {}


func before_each() -> void:
	for section: String in ["hero", "pack", "settlement", "progression", "world", "post"]:
		_kept[section] = GameState.get(section)
	GameState.new_game("Robin", "warrior")


func after_each() -> void:
	for section: String in _kept:
		GameState.set(section, _kept[section])


func test_a_press_moves_a_sum_by_a_round_tenth() -> void:
	assert_eq([1, 7, 34, 120, 2000, 2600].map(func(about: int) -> int: return SumSlider.fine(about)), [1, 5, 50, 100, 2000, 2000])
	assert_eq(SumSlider.half(20000), 10000)
	assert_eq(SumSlider.half(1237), 620, "as round as its size asks")
	assert_eq([SumSlider.half(1), SumSlider.half(0)], [1, 0])
	for all: int in [1, 2, 7, 30, 340, 20000, 1234567]:
		for way: int in [-1, 1]:
			var sum := 1 if way > 0 else all
			var presses := 0
			while sum != (all if way > 0 else 1) and presses < 99:
				var to := SumSlider.stepped(sum, way, all)
				assert_gt((to - sum) * way, 0, "%d of %d goes on" % [sum, all])
				sum = to
				presses += 1
			assert_lt(presses, 45, "%d, from one end to the other" % all)
			assert_eq(SumSlider.stepped(sum, way, all), sum, "%d: no further" % all)
	assert_eq(SumSlider.stepped(1237, -1, 1237), 1200, "from all there is to a round sum")
	assert_eq(SumSlider.stepped(2000, -1, 20000), 1000, "and small ones are in the keys' reach")


## The page opens on half the purse to put in and all the pot to take out; left
## and right, or a hand on the line, choose another, E moves it, and it stays.
func test_the_page_moves_the_sum_chosen() -> void:
	GameState.pack.gold = 2000
	var bank := BankScreen.new()
	add_child_autofree(bank)
	assert_eq([bank.rows[0]["sum"], bank.rows[1]["enabled"]], [1000, false])
	_press(bank, &"move_right")
	_press(bank, &"move_left")
	assert_eq(bank.rows[0]["sum"], 800, "the first press only chose the row")
	_press(bank, &"interact")
	assert_eq([GameState.pack.gold, GameState.holdings.banked()], [1200, 800])
	assert_eq([bank.rows[0]["sum"], bank.rows[1]["sum"]], [800, 800], "the last sum stays, and all comes out")
	var out := bank.book.get_node("sum_withdraw") as SumSlider
	assert_true(out.visible)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(out.size.x / 2.0 - Book.PX / 2.0, 20)
	out._gui_input(click)
	assert_eq([bank.selected, bank.rows[1]["sum"]], [1, 400], "a hand on the line chooses the row and the sum")
	_press(bank, &"interact")
	assert_eq([GameState.pack.gold, GameState.holdings.banked()], [1600, 400])


func _press(bank: BankScreen, action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	bank._unhandled_input(event)
