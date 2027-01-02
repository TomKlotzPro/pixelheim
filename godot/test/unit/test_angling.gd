extends GutTest
## The great fish on the line (Angling): each can be brought in by whoever gives as it runs and winds as
## it tires, in about half a minute; whoever winds and winds loses it; and each has its water, its hour,
## its pictures and something in the bag it is fond of.

const LINE := "res://scripts/features/trade_fishing/line_screen.gd"


## [how it ended, seconds, seconds of a pale line] of `id` played by `hand` (Angling) -> [winds, lean].
func _played(id: String, seed_of: int, hand: Callable) -> Array:
	var line := Angling.new(Angling.by_id(id), seed_of)
	for tick in 60 * 180:
		var does: Array = hand.call(line)
		var came := line.step(does[0], does[1], 1.0 / 60.0)
		if came in [Angling.BROKE, Angling.LANDED]:
			return [came, tick / 60.0, line.pale_for]
	return [Angling.NOTHING, 180.0, line.pale_for]


func test_a_hand_that_gives_and_takes_brings_each_in() -> void:
	var good := func(line: Angling) -> Array:
		return [line.doing in [Angling.RESTS, Angling.SPENT] and line.told <= 0.1, -0.8 * line.way if line.doing == Angling.RUNS else 0.0]
	var simple := func(line: Angling) -> Array:
		return [line.doing in [Angling.RESTS, Angling.SPENT], 0.0]
	for fish: Dictionary in Angling.all():
		var took: Array[float] = []
		for from in 12:
			var won := _played(fish["id"], from, good)
			assert_eq(won[0], Angling.LANDED, "%s comes in, %d" % [fish["id"], from])
			took.append(won[1])
			assert_eq(_played(fish["id"], from, simple)[0], Angling.LANDED, "%s comes in by E alone, %d" % [fish["id"], from])
		assert_between(took.min(), 12.0, 75.0, fish["id"])
		assert_between(took.max(), 12.0, 75.0, fish["id"])


func test_whoever_only_winds_loses_it() -> void:
	for fish: Dictionary in Angling.all():
		if fish["pull"] >= 0.8:
			for from in 12:
				assert_eq(_played(fish["id"], from, func(_line: Angling) -> Array: return [true, 0.0])[0], Angling.BROKE, "%s, %d" % [fish["id"], from])


func test_each_has_its_water_its_pictures_and_its_taste() -> void:
	var looks: Dictionary = load(LINE).get_script_constant_map()["LOOKS"]
	for fish: Dictionary in Angling.all():
		for day in 20:
			var cell := Vector2i((Angling.home(fish, day) + Vector2(0.5, 0.5)).floor())
			assert_has(PunyTerrain.WATERS, MapData.tile_by_id(fish["map"], cell), "%s is in the water on day %d, %s" % [fish["id"], day, cell])
		assert_true(ResourceLoader.exists("res://assets/world/great_water_%s.png" % fish["id"]), fish["id"])
		for piece: String in ["held_", "leap_", "slate_"]:
			assert_true(WorldArt.has("great_fish", piece + fish["id"]), piece + fish["id"])
		assert_true(looks.has(fish["id"]), fish["id"])
		for item: String in fish["fond"]:
			assert_ne(Catalog.item(item), {}, "%s is fond of %s" % [fish["id"], item])
		for word: String in ["name", "sign", "no", "gone", "held"]:
			assert_ne(String(fish.get(word, "")), "", "%s %s" % [fish["id"], word])


const GameStateScript := preload("res://scripts/state/game_state.gd")


## One fish wanted at a time, by somebody one can walk to, and never the same again the same days.
func test_whoever_stands_by_has_brought_something_for_it() -> void:
	assert_eq(LineScreen.baits({}, "bread"), ["bread"] as Array[String], "an empty bag is no reason to go home")
	assert_eq(LineScreen.baits({"apple": 1, "bread": 2}, "bread"), ["bread", "apple"] as Array[String], "theirs comes first, and once")
	for tale: String in ["fishing_1", "fishing_3"]:
		var words: Dictionary = Text.doc("great_fish")["by"][tale]
		assert_string_contains(words["box"].to_lower(), "bread", "they say what they brought")
		assert_eq(Angling.by_id(Angling.LESSONS[tale])["fond"][0], "bread", "and it's what it likes best")


func test_somebody_would_like_a_fish_and_pays_for_it_once() -> void:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior", false)
	state.settlement.town_tier = 4
	assert_eq(Angling.order(state), {}, "nobody asks a hero with no rod")
	Trades.lift(Angling.ID, Trades.APPRENTICE, state.hero)
	var who := {}
	for day in 30:
		state.world.steps = day * DayNight.DAY_CYCLE_STEPS
		var row := Angling.order(state)
		if row.is_empty():
			continue
		who[row["who"]] = true
		state.pack.add_item(row["item"])
		var gold: int = state.pack.gold
		var paid := Angling.bring(row, state)
		assert_gt(paid, int(Catalog.item(row["item"])["value"]), "over the shop's price")
		assert_eq([state.pack.gold, int(state.pack.items.get(row["item"], 0))], [gold + paid, 0])
		assert_eq(Angling.order(state), {}, "one is enough")
		assert_eq(Thanks.last(state)[0]["who"], row["who"])
	assert_gt(who.size(), 3, "not always the same one")
	for row: Dictionary in Text.doc("great_fish")["orders"]:
		assert_ne(Catalog.item(row["item"]), {}, row["item"])
		assert_ne(Npcs.by_id(row["who"], []), {}, row["who"])
