extends GutTest
## One's own cloth: the scarf and the cloak the hero is drawn with in red come in the country's
## cloths, by a change of tones alone, and whoever serves them wears it too (HeroArt, HeroDoll, Realm).


func after_each() -> void:
	GameState.new_game("", "warrior")


func test_the_cloths_are_the_countrys() -> void:
	assert_eq(HeroArt.CLOTHS, Realm.birth()["cloths"].map(func(cloth: Dictionary) -> String: return cloth["id"]))


func test_every_cloth_takes_the_place_of_the_red_and_of_nothing_else() -> void:
	var drawn := HeroArt.texture(Figures.clad("warrior", {})).get_image()
	var reds: Array = FigureArt.table("hero/hero.json")["swap"]["cloth"]["red"].map(func(tone: String) -> Color: return Color(tone))
	for cloth: String in HeroArt.CLOTHS:
		var worn := HeroArt.texture(Figures.clad("warrior", {}, {"cloth": cloth})).get_image()
		var wrong := 0
		for y in HeroArt.CELL:
			for x in 10 * HeroArt.CELL:
				var was := drawn.get_pixel(x, y)
				wrong += int((worn.get_pixel(x, y) != was) != (was in reds and cloth != "red"))
		assert_eq(wrong, 0, cloth)


func test_the_books_figure_is_dyed_and_its_face_is_not() -> void:
	var tail := Book.texture(HeroDoll.DIR + "body/Own-Warrior_wind")
	var face := Book.texture(HeroDoll.DIR + "head/Human-Worker-Red")
	for cloth: String in HeroArt.CLOTHS:
		var worn := Figures.clad("warrior", {}, {"cloth": cloth})
		assert_eq(HeroDoll.own(tail, "body/Own-Warrior_wind", worn) == tail, cloth == "red", cloth)
		assert_eq(HeroDoll.own(face, "head/Human-Worker-Red", worn), face, cloth)


func test_whoever_serves_them_wears_it() -> void:
	GameState.hero.look["cloth"] = "green"
	var folk := FigureArt.table("folk/folk.json")
	assert_eq(Realm.clothed("guard_odd", folk, GameState.settlement), "guard_odd_green")
	assert_eq(Realm.flag(GameState.settlement), "red_letter", "the village's own letter is the village's")
	GameState.progression.story_seen.append(Crowning.CROWNED)
	assert_eq(Realm.flag(GameState.settlement), "green_crown")
	GameState.settlement.realm["country"] = {"name": "postmark", "cloth": "plum", "device": "tower", "day": 1}
	assert_eq([Realm.flag(GameState.settlement), Realm.clothed("guard_odd", folk, GameState.settlement)], ["plum_tower", "guard_odd_plum"], "a country has its own")


func test_their_cloak_goes_over_what_they_wear_and_not_over_leaves_or_feathers() -> void:
	var table := FigureArt.table("hero/hero.json")
	var own := {"cloth": "green", "hem": "plum", "emblem": "tower"}
	assert_false(HeroArt.cloaked(Figures.clad("warrior", {}, {"cloth": "green"})), "not sewn yet")
	for body: String in ["", "traveler_cloak", "oilskin_coat"]:
		var worn := Figures.clad("warrior", {"armor": body} if body != "" else {}, own)
		assert_true(HeroArt.cloaked(worn), body)
		assert_eq(HeroDoll.shapes(worn)["cloak"], "own", body)
	for body: String in table["over_enough"]:
		assert_false(HeroArt.cloaked({"body": body}.merged(own)), body)
