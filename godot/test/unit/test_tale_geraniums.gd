extends GutTest
## areas: town story
## Gudrun's tale (Geraniums): every geranium has one right house among those with a
## door, the carts give them in turn, a wrong house keeps nobody, pushes add up
## however badly they are timed, and the lady has another one only now and then.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.new_game("Robin", "warrior", false)
	state.settlement.town_tier = Town.MAX_TIER
	state.world.steps = 5 * 1440
	Tales.choose("geraniums", "ask", "yes", state)
	Tales.go_on("geraniums", state, "pots")


func after_each() -> void:
	state.free()


func test_each_has_one_right_house_and_one_that_nearly_fits() -> void:
	var data := Geraniums.data()
	var doors: Array = data["doors"].map(func(door: Dictionary) -> String: return door["id"])
	var homes := []
	for one: Dictionary in data["pots"] + data["later"]:
		assert_has(doors, one["home"], one["id"])
		assert_does_not_have(homes, one["home"], "one each")
		homes.append(one["home"])
		assert_true(WorldArt.has(CarriedPot.FAMILY, one["id"]), one["id"] + " is drawn")
		for near: String in one["near"]:
			assert_has(doors, near)
			assert_ne(near, one["home"])
	assert_eq(data["pots"].size(), 8)
	for door: Dictionary in data["doors"]:
		assert_ne(HouseArt.family_of(door["piece"]), "", door["piece"])
		assert_eq(HouseArt.STANDS["town"].get(Sills.cell_of(door), ""), door["piece"], "its door and its picture")


func test_lines_are_short() -> void:
	var lines := []
	_gather(Geraniums.data().duplicate(true), lines)
	for line: String in lines:
		assert_lte(line.length(), 125, line)


static func _gather(value: Variant, into: Array) -> void:
	if value is String:
		into.append(value)
	elif value is Array or value is Dictionary:
		if value is Dictionary:
			value.erase("about")
		for each: Variant in (value.values() if value is Dictionary else value):
			_gather(each, into)


func test_a_cart_gives_each_in_turn_and_takes_back_whoever_was_in_hand() -> void:
	var seen := []
	for _i in 4:
		seen.append(Geraniums.take("avenue", state))
	seen.sort()
	assert_eq(seen, ["colonel", "ernest", "mathilde", "rosalind"])
	assert_eq(Geraniums.on_cart("avenue", state).size(), 3, "one in the hero's arms")
	Geraniums.take("square", state)
	assert_eq(Geraniums.on_cart("avenue", state).size(), 4, "back on its own cart")


func test_a_wrong_house_says_why_and_the_right_one_keeps_it() -> void:
	assert_eq(Geraniums.take("avenue", state), "colonel")
	var no := Geraniums.offer("counting", state)
	assert_false(no["right"])
	assert_eq(no["line"], Geraniums.pot("colonel")["near"]["counting"])
	assert_eq(Geraniums.offer("inn", state)["line"], Catalog.one(Geraniums.data()["doors"], "inn")["other"])
	assert_eq(Geraniums.hand(state), "colonel")
	assert_true(Geraniums.offer("farm", state)["right"])
	assert_eq(Geraniums.hand(state), "")
	assert_eq(Geraniums.placed(state), ["colonel"])
	assert_does_not_have(Geraniums.on_cart("avenue", state), "colonel")
	assert_eq(Geraniums.offer("farm", state), {}, "nobody in hand")


func test_all_eight_placed_and_through_a_save() -> void:
	for one: Dictionary in Geraniums.data()["pots"]:
		assert_false(Geraniums.all_placed(state))
		Tales.keep("geraniums", "hand", one["id"], state)
		Geraniums.offer(one["home"], state)
	assert_true(Geraniums.all_placed(state))
	Tales.keep("geraniums", "lean", Geraniums.PAST, state)
	var after: GameStateScript = autofree(GameStateScript.new())
	after.apply(SaveCodec.reread(state.to_dict()))
	assert_true(Geraniums.all_placed(after))
	assert_almost_eq(Geraniums.lean(after), Geraniums.PAST, 0.001)


func test_three_good_pushes_or_six_bad_ones() -> void:
	assert_eq(Geraniums.judged(0.1), "good")
	assert_eq(Geraniums.judged(-0.3), "early")
	assert_eq(Geraniums.judged(0.3), "late")
	assert_eq(Geraniums.judged(INF), "none")
	for how: Array in [["good", 3], ["late", 6], ["none", 6]]:
		var straight := 0.0
		var pushes := 0
		while straight < Geraniums.ENOUGH:
			straight = Geraniums.after(straight, how[0])
			pushes += 1
		assert_eq(pushes, how[1], how[0])


func test_another_one_every_few_mornings_once_it_is_told() -> void:
	assert_eq(Geraniums.another(state), "")
	Tales.go_on("geraniums", state, "push")
	Tales.go_on("geraniums", state)
	assert_true(Tales.told("geraniums", state))
	var first := Geraniums.give_another(state)
	assert_eq(first, "felix")
	assert_true(Geraniums.offer("red", state)["right"])
	assert_eq(Geraniums.another(state), "", "not the same morning")
	state.world.steps += Geraniums.EVERY * 1440
	assert_eq(Geraniums.another(state), "greta")


func test_words_over_a_head_leave_no_word_alone_under_them() -> void:
	assert_eq(BanquetScene.in_lines("Elle est plus légère. Je l'entends. Tout le monde au mur\u202f!"), "Elle est plus légère. Je\nl'entends. Tout le monde au mur\u202f!")
	assert_eq(BanquetScene.in_lines("Three!"), "Three!")
