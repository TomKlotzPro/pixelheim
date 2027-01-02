extends GutTest
## areas: town quest
## How an iron at the forge is judged (Forging): its colour, the blows, the water, what is asked for and what is kept.


func _iron(fire: float, wrong: int, water: float) -> Forging:
	var iron := Forging.new([1, 0, 2, 1])
	iron.heat = fire
	iron.take_out()
	iron.heat = 4.0
	for i in wrong:
		assert_eq(iron.strike(2), Forging.AMISS, "she taps in the middle")
	for where: int in iron.blows:
		assert_eq(iron.strike(where), Forging.HIT)
	assert_true(iron.shaped())
	iron.heat = water
	iron.drown()
	return iron


func test_an_iron_is_worth_its_three_gestures() -> void:
	assert_eq(_iron(4.2, 0, 2.0).grade(), Afternoons.SUPERB)
	assert_eq(_iron(4.2, 0, 2.9).grade(), Afternoons.SUPERB, "one thing a little off is forgiven")
	assert_eq(_iron(4.2, 4, 2.0).grade(), Afternoons.GOOD, "half the blows beside it")
	assert_eq(_iron(5.8, 0, 2.0).grade(), Afternoons.GOOD, "burnt, and well struck")
	assert_eq(_iron(5.8, 3, 4.0).grade(), Afternoons.POOR, "burnt, beaten and cracked")


func test_cold_iron_only_rings() -> void:
	var iron := Forging.new([1, 1])
	iron.warm(1.0)
	assert_eq(iron.strike(1), Forging.TOO_COLD)
	assert_eq(iron.done, 0, "nothing moved")
	iron.warm(6.0)
	assert_eq(iron.strike(1), Forging.HIT)
	iron.cool(60.0)
	assert_eq(iron.heat, 0.0)


## Every iron drawn is asked for, has as many pictures as blows, and a line to ask for it with.
func test_the_order_goes_round_and_grows_with_the_village() -> void:
	var words: Dictionary = Hands.job("forge")["orders"]
	for age in range(1, Town.MAX_TIER + 1):
		var asked := {}
		for day in 40:
			assert_ne(Forging.piece_of(day, age), Forging.piece_of(day + 1, age), "another one tomorrow")
			asked[Forging.piece_of(day, age)] = true
		assert_eq(asked.size(), age + 1, "one more at each age")
	for piece in Forging.PIECES:
		var drawn := WorldArt.about("hands_irons", piece)
		assert_eq(int(drawn["frames"]), drawn["blows"].size() + 1, piece)
		assert_eq(drawn["grips"].size(), int(drawn["frames"]), piece)
		assert_true(words.has(piece), piece)


func test_the_best_of_the_week_is_for_sale() -> void:
	var hands := {"forge": 30}
	assert_eq(Forging.best(30, hands), "")
	assert_eq(Forging.kept("hinge", hands), -1)
	Forging.keep("hinge", Afternoons.POOR, 29, hands)
	assert_eq(Forging.best(30, hands), "", "a poor one isn't sold")
	Forging.keep("scythe", Afternoons.SUPERB, 24, hands)
	Forging.keep("horseshoe", Afternoons.GOOD, 30, hands)
	assert_eq(Forging.best(30, hands), "scythe")
	assert_eq(Forging.best(31, hands), "horseshoe", "a week in the window, no more")
	assert_eq(Forging.kept("scythe", hands), Afternoons.SUPERB)
