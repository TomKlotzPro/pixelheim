extends GutTest
## The year as people live it (Almanac): what is said of each season and when,
## and what grows in it. A run held to the plain season has none of it.


func before_each() -> void:
	Seasons.held = ""


func after_each() -> void:
	Seasons.held = Seasons.PLAIN


func test_the_date_is_said_from_the_first_morning() -> void:
	for want: Array in [[0, "Spring, day 1"], [1, "Spring, day 1"], [7, "Spring, day 7"], [8, "Summer, day 1"], [17, "Autumn, day 3"], [28, "Winter, day 7"], [29, "Spring, day 1"]]:
		assert_eq(Almanac.date(want[0]), want[1])


func test_a_dozen_villagers_have_a_word_for_every_season() -> void:
	var speakers := Npcs.people().map(func(one: Dictionary) -> Dictionary: return Npcs.by_id(one["id"], [one["id"]])).filter(func(npc: Dictionary) -> bool: return npc.get("seasonLines", {}).size() > 0)
	assert_between(speakers.size(), 12, 18, "about fifteen")
	for npc: Dictionary in speakers:
		assert_eq(npc["seasonLines"].keys(), Seasons.NAMES as Array, npc["id"])
		for day in range(1, 29):
			var word := Almanac.word(npc, day, 1)
			assert_between((word["line"] as String).length(), 10, 125, "%s on day %d" % [npc["id"], day])
			assert_eq(Almanac.word(npc, day, 0), {}, "nothing among the ashes")


func test_a_line_is_said_once_and_every_line_is_said() -> void:
	var maren := Npcs.by_id("elder", [])
	var said := {}
	for day in range(1, 29):
		var word := Almanac.word(maren, day, 2)
		said[word["key"]] = word["line"]
	assert_eq(said.size(), 8, "two a season")
	assert_ne(Almanac.word(maren, 29, 2)["key"], Almanac.word(maren, 1, 2)["key"], "and again the next year")


func test_every_thing_one_gathers_has_its_season() -> void:
	var reach := MapData.load_by_id("overworld")
	var decks := Gathering.decks(reach)
	for material: String in Gathering.rules()["daily"]:
		var grows: Dictionary = Almanac.data()["grows"][material]
		assert_has(Seasons.NAMES, grows["plenty"], material)
		assert_has(Seasons.NAMES, grows["lean"], material)
		assert_ne(grows["plenty"], grows["lean"], material)
	var herbs := {}
	for day in range(1, 29):
		var patches := Gathering.patches_on(decks, day, "overworld")
		herbs[day] = patches.values().filter(func(patch: Dictionary) -> bool: return patch["item"] == "forest_herb").size()
		var ids := patches.values().map(func(patch: Dictionary) -> String: return patch["id"])
		for id: String in ids:
			assert_eq(ids.count(id), 1, "%s, day %d" % [id, day])
	assert_eq([herbs[3], herbs[10], herbs[17], herbs[24]], [6, 3, 3, 2], "herbs run wild in spring, and never run out")
	Seasons.held = Seasons.PLAIN
	assert_eq(Almanac.grown("forest_herb", 3, 3), 3, "a held run's day is the one it was")


func test_nothing_said_on_a_run_held_to_the_plain_season() -> void:
	Seasons.held = Seasons.PLAIN
	assert_eq(Almanac.word(Npcs.by_id("elder", []), 3, 2), {})
