extends GutTest
## areas: trade save
## The cauldron (Brewing): no recipe is ever shown, so its answers have to lead to every one of them.


func _hero() -> HeroState:
	var hero := HeroState.new()
	hero.jobs = HeroState.fresh_jobs()
	hero.jobs["alchemy"]["level"] = Trades.LEVELS[Trades.MASTER]
	return hero


func _everything() -> Dictionary:
	var out := {}
	for id: String in Text.doc("brewing")["jars"]:
		if not Brewing.jar(id).has("shelf"):
			out[id] = 9
	return out


func _seen() -> Array[String]:
	return ["tale:alchemy_1:begun", "tale:alchemy_2:begun", "tale:alchemy_3:begun"]


func test_a_brew_takes_out_of_the_pack_what_its_pinches_are() -> void:
	var made := {}
	for brew: Dictionary in Brewing.all():
		var entry := Economy.recipe(brew["id"])
		var out_of_pack := {}
		for id: String in brew["of"]:
			if not Brewing.jar(id).has("shelf"):
				out_of_pack[id] = float(out_of_pack.get(id, 0)) + 1.0
		assert_eq(brew["of"].size(), Brewing.PINCHES, brew["id"])
		assert_eq(out_of_pack.keys().map(func(id: String) -> Array: return [id, int(out_of_pack[id])]), entry["needs"].keys().map(func(id: String) -> Array: return [id, int(entry["needs"][id])]), brew["id"])
		var of: Array = brew["of"].duplicate()
		of.sort()
		assert_does_not_have(made, of, "%s is its own" % brew["id"])
		made[of] = true


func test_its_bubbles_lead_from_any_first_pinch_to_something_new() -> void:
	for first: String in Text.doc("brewing")["jars"]:
		var brew := Brewing.new(_hero(), _everything(), _seen())
		brew.add(first)
		while brew.pinches.size() < Brewing.PINCHES and not brew.wants().is_empty():
			brew.add(brew.wants()[0])
		assert_true(brew.on(), first)


func test_three_things_at_random_leave_the_two_that_go_together() -> void:
	var brew := Brewing.new(_hero(), _everything(), _seen())
	for id: String in ["forest_herb", "marsh_reed", "feather"]:
		brew.add(id)
	assert_false(brew.on())
	assert_eq(brew.strangers().size(), 1, "%s" % [brew.pinches])


func test_it_takes_the_right_spoon_over_the_right_flame() -> void:
	for row: Dictionary in Brewing.all():
		var brew := Brewing.new(_hero(), _everything(), _seen())
		for id: String in row["of"]:
			brew.add(id)
		assert_eq(brew.near()["id"], row["id"])
		var way := -1 if row["stir"] == "left" else 1
		assert_eq(brew.stir(-way, 0.1), Brewing.WRONG_WAY)
		brew.flame = "high" if row["flame"] == "low" else "low"
		for i in 200:
			brew.stir(way, 1.0 / 60.0)
		assert_lt(brew.led, 1.0, "over the wrong flame it goes half the way")
		brew.flame = row["flame"]
		var told := range(200).map(func(_i: int) -> int: return brew.stir(way, 1.0 / 60.0))
		assert_has(told, Brewing.DONE, row["id"])


func test_one_past_ones_spoon_is_never_what_it_comes_near_to() -> void:
	var hero := _hero()
	hero.jobs["alchemy"]["level"] = 1
	var brew := Brewing.new(hero, _everything(), [])
	brew.add("dragon_scale")
	assert_eq(brew.near(), {})
	brew.add("forest_herb")
	brew.add("marsh_reed")
	assert_eq(brew.near()["id"], "brew_dragon_tonic")
	assert_false(brew.near()["within"])


func test_a_save_of_before_knows_what_it_could_brew_and_a_new_hero_nothing() -> void:
	var old := HeroState.new()
	old.jobs = {"alchemy": {"level": 4, "xp": 10}}
	Trades.settle(old)
	for brew: Dictionary in Brewing.all():
		assert_eq(Brewing.knows(brew["id"], old), brew.get("before", false) and BenchWall.level_of(Economy.recipe(brew["id"])) <= 4, brew["id"])
	var new := HeroState.new()
	new.jobs = HeroState.fresh_jobs()
	Trades.settle(new)
	assert_false(Brewing.all().any(func(brew: Dictionary) -> bool: return Brewing.knows(brew["id"], new)))


func test_what_is_known_is_made_by_threes() -> void:
	var entry := Economy.recipe("brew_potion_hp")
	assert_eq(Brewing.batch(entry, {"forest_herb": 5, "marsh_reed": 2}), Vector2i(2, 3))
	assert_eq(Brewing.batch(entry, {"forest_herb": 1, "marsh_reed": 2}), Vector2i.ONE)
	assert_eq(Brewing.batch(Economy.recipe("steep_potion_hp"), {"potion_hp": 7}), Vector2i(3, 3))
	assert_eq(Brewing.batch(Economy.recipe("brew_hens_voice"), {}), Vector2i(1, 3))


func test_what_was_drunk_wears_off() -> void:
	var hero := _hero()
	Brewing.drink("beard", hero, 200.0)
	assert_true(Brewing.under("beard", hero, 1000.0))
	assert_false(Brewing.under("beard", hero, 1441.0), "it is back by morning")
