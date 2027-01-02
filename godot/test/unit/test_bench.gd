extends GutTest
## areas: trade screen
## The bench a trade works at (BenchScreen), the wall behind it (BenchWall) and the trades' pages of
## the book (TradesScreen).


var _map := GameState.world.map_id


func after_all() -> void:
	GameState.world.map_id = _map
	GameState.new_game("Tester", "warrior", false)


func before_each() -> void:
	GameState.new_game("Robin", "warrior", false)
	GameState.progression.prologue = Prologue.DONE
	GameState.progression.quests.clear()
	GameState.world.map_id = "town_smith"
	GameState.settlement.projects.assign(Town.projects_through(4))


func _bench(level: int) -> BenchScreen:
	GameState.hero.jobs["smithing"]["level"] = level
	var bench := BenchScreen.new()
	add_child_autofree(bench)
	return bench


func test_every_piece_has_a_hook_of_its_own_and_the_arrows_reach_them_all() -> void:
	for level: int in Trades.LEVELS:
		var hooks := _bench(level).hooks
		var places := {}
		for hook in hooks:
			places[hook["at"]] = true
		assert_eq(places.size(), hooks.size(), "level %d: no two on one hook" % level)
		var reached := {0: true}
		var ways := [0]
		while not ways.is_empty():
			var from: int = ways.pop_back()
			for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var next := BenchWall.beside(hooks, from, way)
				if next >= 0 and not reached.has(next):
					reached[next] = true
					ways.append(next)
		assert_eq(reached.size(), hooks.size(), "level %d: every hook is some arrows away" % level)
		assert_true(hooks.any(func(hook: Dictionary) -> bool: return hook["known"]), "level %d: something to make" % level)


func test_every_piece_of_the_smiths_begins_as_an_iron() -> void:
	for entry: Dictionary in Economy.recipes():
		if entry["job"]["id"] == "smithing":
			assert_true(WorldArt.has("hands_irons", Forging.iron_of(entry["itemId"])), entry["itemId"])


func test_a_lessons_piece_is_made_well_or_stays_in_the_fire() -> void:
	assert_eq(_bench(1).wanted(), "", "nobody has asked yet")
	GameState.mark_seen("tale:smithing_1:begun")
	var bench := _bench(1)
	assert_eq(bench.recipe()["itemId"], "ploughshare", "the hand is on what Hilda asked for")
	bench.craft(Afternoons.POOR)
	assert_false(GameState.pack.items.has("ploughshare"), "back in the fire")
	bench.craft(Afternoons.SUPERB)
	assert_eq(GameState.pack.items.get("ploughshare", 0), 1, "one, however good")
	bench._put_down()
	assert_false(bench.can(), "one is all there is to show")


func test_a_piece_is_bound_and_bathed_as_it_was_chosen() -> void:
	GameState.pack.items = {"wolf_pelt": 2, "ember_shard": 2}
	var bench := _bench(3)
	bench.take_down(bench.hooks.find_custom(func(hook: Dictionary) -> bool: return hook["entry"]["itemId"] == "beast_cleaver"))
	bench._choose(BenchScreen.GRIP, "dexterity")
	bench._choose(BenchScreen.BATH, "leech")
	bench.craft(Afternoons.SUPERB)
	var piece: Dictionary = GameState.pack.gear[-1]
	assert_has(piece["affixes"], "dexterity")
	assert_eq(piece["quirk"], "leech")
	assert_not_null(bench.field, "a superb one may have a name")
	bench.field.text = "Old Faithful"
	var key := InputEventKey.new()
	key.keycode = KEY_ENTER
	key.physical_keycode = KEY_ENTER
	key.pressed = true
	get_viewport().push_input(key)
	assert_eq(piece["made"]["name"], "Old Faithful")
	assert_eq(bench.row, BenchScreen.HELD, "shown with its name, and not put on unasked")
	assert_false(GameState.pack.is_equipped(piece["uid"]))


func test_every_grip_and_every_bath_says_what_it_gives() -> void:
	var bench := _bench(3)
	bench.take_down(bench.hooks.find_custom(func(hook: Dictionary) -> bool: return hook["entry"]["itemId"] == "beast_cleaver"))
	for of: int in [BenchScreen.GRIP, BenchScreen.BATH]:
		for one: Dictionary in bench.choices(of):
			bench._choose(of, one["id"])
			assert_string_contains(bench._gives(of), one["name"])


## What is known is made again by threes, and a level gained hangs the wall anew.
func test_the_hand_stays_on_the_brew_just_made() -> void:
	GameState.world.map_id = "town_house"
	GameState.settlement.house = {"owned": true, "storage": {}, "workbench": true}
	GameState.hero.jobs["alchemy"] = {"level": 5, "xp": 0}
	Trades.keep("alchemy", "brew_greater", Afternoons.GOOD, GameState.hero)
	GameState.pack.items = {"forest_herb": 9, "ember_shard": 4}
	var bench := BenchScreen.new()
	bench.trades = BenchScreen.at_home_trades()
	bench.at_home = true
	add_child_autofree(bench)
	bench.take_down(bench.hooks.find_custom(func(hook: Dictionary) -> bool: return hook["entry"]["id"] == "brew_greater"))
	for left: int in [5, 1]:
		bench.work()
		assert_eq(bench.row, BenchScreen.HELD)
		GameState.hero.jobs["alchemy"]["level"] += 1
		bench._put_down()
		assert_eq(bench.recipe()["id"], "brew_greater")
		assert_eq(GameState.pack.items["forest_herb"], left)
	assert_string_contains(bench._why_not(), Economy.where_to_find("forest_herb", GameState.town_tier(), GameState.trade.stock_stage()))


func test_who_learnt_by_xp_is_taught_from_their_own_step() -> void:
	GameState.world.steps = 3 * 1440.0
	GameState.progression.quests["hildas_buckler"] = {"progress": 1, "done": true}
	GameState.progression.quests["hildas_ore"] = {"progress": 3, "done": true}
	assert_eq(Tales.lesson("smith", GameState), "smithing_1")
	Trades.lift("smithing", Trades.APPRENTICE, GameState.hero)
	assert_eq(Tales.lesson("smith", GameState), "smithing_2")


func test_a_seal_just_earned_comes_down_on_its_page() -> void:
	Trades.lift("smithing", Trades.APPRENTICE, GameState.hero)
	Trades.fresh = {"id": "smithing", "step": Trades.APPRENTICE}
	TradesScreen.at = "mining"
	var book := TradesScreen.new()
	add_child_autofree(book)
	assert_eq(TradesScreen.at, "smithing")
	assert_eq(Trades.fresh, {}, "shown once")
	assert_eq(book.rows[book.selected]["name"], Trades.step_name(Trades.APPRENTICE))
	book._leaf(-1)
	assert_eq(TradesScreen.at, "mining")
	assert_eq(book.rows, [], "nobody has taught it: a face in pencil, and nothing to look at")


func test_whoever_waits_for_a_piece_is_on_its_trades_page() -> void:
	GameState.progression.quests["garrick_helm"] = {"progress": 0, "done": false}
	assert_eq(TradesScreen.waiting(Trades.by_id("smithing")).map(func(one: Dictionary) -> String: return one["who"]), ["mines_garrick"])
	assert_eq(TradesScreen.waiting(Trades.by_id("fishing")), [])
