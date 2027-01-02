extends GutTest
## areas: trade save
## The trades (Trades): three steps in place of ten levels, what a save of before keeps
## of them, and a piece as good as the hand that made it.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: GameStateScript
var _was: Dictionary


func before_each() -> void:
	# The table as it will be once every trade goes by the hand.
	_was = {}
	for trade: Dictionary in Trades.all():
		_was[trade["id"]] = trade.get("open", false)
		trade["open"] = true
	state = GameStateScript.new()
	state.new_game("Robin", "warrior", false)


func after_each() -> void:
	for trade: Dictionary in Trades.all():
		trade["open"] = _was[trade["id"]]
	state.free()


func _again() -> GameStateScript:
	var back := GameStateScript.new()
	back.apply(SaveCodec.from_file(SaveCodec.parse_json(SaveCodec.serialize(SaveCodec.to_file(state.to_dict())))))
	return autofree(back)


func _smith() -> void:
	state.world.map_id = "town_smith"
	state.settlement.projects.assign(Town.projects_through(4))
	state.pack.items = {"marsh_reed": 20, "wolf_pelt": 20, "ember_shard": 20, "old_steel": 20, "deep_root": 20, "blackiron_ore": 20, "forest_herb": 20}


func test_every_trade_has_somebody_to_teach_it_and_its_recipes_a_trade() -> void:
	assert_eq(Trades.all().size(), 10)
	for trade: Dictionary in Trades.all():
		assert_true((Npcs.townsfolk() + Npcs.recruits()).any(func(npc: Dictionary) -> bool: return npc["id"] == trade["teacher"]), trade["teacher"])
		for other: String in trade["feeds"] + trade.get("from", []):
			assert_false(Trades.by_id(other).is_empty(), other)
	for entry: Dictionary in Economy.recipes():
		assert_false(Trades.by_id(entry["job"]["id"]).is_empty(), entry["id"])
		for need: String in entry["needs"]:
			if Catalog.item(entry["itemId"]).has("slot") and need != "fresh_fish":
				assert_has(Text.doc("trades")["suits"], need)


func test_a_step_raises_the_level_the_recipes_read_and_nothing_lowers_it() -> void:
	assert_eq(Trades.step("smithing", state.hero), Trades.UNTAUGHT)
	Trades.lift("smithing", Trades.COMPANION, state.hero)
	assert_eq([Trades.step("smithing", state.hero), state.hero.jobs["smithing"]["level"]], [Trades.COMPANION, 6])
	Trades.lift("smithing", Trades.APPRENTICE, state.hero)
	assert_eq(Trades.step("smithing", state.hero), Trades.COMPANION)
	assert_eq(Economy.grant_job_xp(state.hero.jobs, "smithing", 5000), 0, "no XP: a piece, or nothing")


func test_a_save_of_before_keeps_every_recipe_it_could_make() -> void:
	for level in range(1, 11):
		var hero := HeroState.create("Robin", "warrior")
		hero.jobs = {"smithing": {"level": level, "xp": 7}, "alchemy": {"level": 1, "xp": 0}, "foraging": {"level": 4, "xp": 0}}
		Trades.settle(hero)
		assert_gte(int(hero.jobs["smithing"]["level"]), level)
		assert_gte(int(hero.jobs["smithing"]["level"]), Trades.LEVELS[Trades.step("smithing", hero)])
		for other: String in ["joinery", "sewing"]:
			assert_gte(int(hero.jobs[other]["level"]), level, "%s came out of the forge" % other)
		assert_eq(Trades.step("mining", hero), Trades.UNTAUGHT, "nobody has shown them")
		# What the forge used to make and Gudrun makes now, at the level it had.
		for piece: Array in [["emberwood_staff", 4], ["greenwood_buckler", 6], ["deeproot_bow", 7]]:
			assert_true(level < piece[1] or BenchWall.knows(Economy.recipe("craft_" + piece[0]), hero), "%s at %d" % [piece[0], level])
		# What the forge made of leather, and the cauldron of cloth, is Mira's.
		for piece: Array in [["smithing", "craft_oilskin_coat", 3], ["smithing", "craft_nightjar_leathers", 7], ["alchemy", "craft_fenlight_robe", 4], ["alchemy", "craft_starweave_robe", 6]]:
			var tailor := HeroState.create("Robin", "warrior")
			tailor.jobs = {piece[0]: {"level": level, "xp": 0}}
			Trades.settle(tailor)
			assert_true(level < piece[2] or BenchWall.knows(Economy.recipe(piece[1]), tailor), "%s at %d" % [piece[1], level])
		var once := hero.jobs.duplicate(true)
		Trades.settle(hero)
		assert_eq(hero.jobs, once, "settled once and for all")


## The notebook said "Not made yet" of the hauberk they came in.
func test_what_a_save_of_before_made_is_written_down_as_made() -> void:
	state.hero.jobs = {"smithing": {"level": 5, "xp": 3}}
	state.progression.crafted = {"warden_hauberk": 1}
	var back := _again()
	assert_eq(Trades.best("smithing", "craft_warden_hauberk", back.hero), Afternoons.GOOD)
	assert_eq(Trades.best("smithing", "craft_beast_cleaver", back.hero), Afternoons.MISSED)
	back.hero.jobs["smithing"]["best"]["craft_warden_hauberk"] = Afternoons.POOR
	Trades.settle(back.hero, back.progression.crafted)
	assert_eq(Trades.best("smithing", "craft_warden_hauberk", back.hero), Afternoons.POOR, "what the hand did since stands")


func test_a_piece_is_as_good_as_the_hand_and_has_what_was_chosen() -> void:
	_smith()
	Trades.lift("smithing", Trades.MASTER, state.hero)
	assert_false(state.trade.craft("craft_beast_cleaver")["made"], "never made yet: there is no last time")
	assert_eq(int(state.pack.items["wolf_pelt"]), 20, "and nothing is spent")
	var entry := Economy.recipe("craft_beast_cleaver")
	assert_true(state.trade.craft("craft_beast_cleaver", Afternoons.SUPERB, Trades.picks(entry, "strength", "keen"))["made"])
	var piece: Dictionary = state.pack.gear[-1]
	assert_eq([piece["rarity"], piece["made"]["grade"], piece["bonus"]], ["epic", Afternoons.SUPERB, int(Economy.rarity("epic")["weaponBonus"][1])])
	assert_eq(piece["affixes"].keys(), ["strength", "endurance"], "the grip's, then the pelt's")
	if not Catalog.item("beast_cleaver").has("set"):
		assert_eq(piece["quirk"], "keen")
	assert_true(state.trade.craft("craft_beast_cleaver")["made"], "as last time")
	assert_eq(state.pack.gear[-1]["rarity"], "epic")
	state.trade.craft("craft_beast_cleaver", Afternoons.POOR)
	assert_eq(state.pack.gear[-1]["rarity"], "common")
	assert_eq(Trades.best("smithing", "craft_beast_cleaver", state.hero), Afternoons.SUPERB, "a poor day forgets nothing")


func test_what_the_hand_made_and_found_is_in_the_save() -> void:
	_smith()
	Trades.lift("smithing", Trades.APPRENTICE, state.hero)
	state.trade.craft("craft_reed_buckler", Afternoons.GOOD)
	state.pack.gear[-1]["made"]["name"] = "Pas Si Vite"
	assert_true(Trades.find("mining", "fern", state.hero))
	assert_false(Trades.find("mining", "fern", state.hero))
	var back := _again()
	assert_eq(Trades.best("smithing", "craft_reed_buckler", back.hero), Afternoons.GOOD)
	assert_eq(Trades.finds("mining", back.hero), ["fern"])
	assert_eq(InventoryState.gear_name(back.pack.gear[-1]), "Pas Si Vite")


## A save of before knew its bows as well as its swords, but the chair, the wall and the door are still
## to be made, one after the other, and give no seal it has already; the forge asks for nothing again.
func test_an_old_hand_is_still_shown_what_nobody_asked_of_them() -> void:
	state.hero.jobs = {"smithing": {"level": 5, "xp": 3}}
	Trades.settle(state.hero)
	state.settlement.projects.assign(Town.projects_through(4))
	state.settlement.town_tier = 4
	state.progression.prologue = Prologue.DONE
	state.world.steps = 3 * 1440.0
	assert_eq(Trades.step("joinery", state.hero), Trades.COMPANION)
	state.mark_seen("guard:captain")
	assert_eq(Tales.lesson("smith", state), "smithing_3", "the forge's next, and none of those before it")
	for lesson: Array in [["gudrun", "joinery", 1], ["gudrun", "joinery", 2], ["gudrun", "joinery", 3], ["settler_mira", "sewing", 1], ["settler_mira", "sewing", 2], ["settler_mira", "sewing", 3]]:
		var id := "%s_%d" % [lesson[1], lesson[2]]
		state.world.steps += 1440.0
		assert_eq(Tales.lesson(lesson[0], state), id)
		Trades.fresh = {}
		Tales.choose(id, "ask", "yes", state)
		assert_eq(Tales.lesson(lesson[0], state), "", "one at a time")
		var asks := Tales.beat(id, state)
		assert_eq(Tales.lead(id, state)["step"], asks["text"], "to be made, and brought")
		state.pack.items[asks["item"]] = 1
		assert_eq(Tales.lead(id, state)["step"], asks["made"], "made: only to be brought")
		while not Tales.told(id, state):
			Tales.go_on(id, state)
		assert_eq(Trades.fresh, {} if lesson[2] != Trades.MASTER else {"id": lesson[1], "step": Trades.MASTER}, id)
	Trades.fresh = {}


## The steps are tales (Tales) whoever teaches the trade has at any time.
func test_a_lesson_is_offered_beside_the_days_tale_and_ends_in_a_step() -> void:
	Tales.forget()
	Tales.all().assign([
		{"id": "last_bucket", "title": "The Day's", "who": "smith", "order": 1, "beats": [{"id": "ask", "do": "talk", "with": "smith", "lines": ["A tale."]}], "kept": "Told."},
		{"id": "lamp", "title": "The Ploughshare", "who": "smith", "order": 2, "trade": {"id": "smithing", "step": 1}, "kept": "Told.", "beats": [
			{"id": "ask", "do": "talk", "with": "smith", "lines": ["Make one."], "choices": [{"id": "yes", "label": "Yes", "line": "Good.", "to": "back"}, {"id": "later", "label": "Later", "line": "Hm.", "to": ""}]},
			{"id": "back", "do": "talk", "with": "smith", "text": "Show it", "lines": ["It'll do."]}]},
	] as Array[Dictionary])
	state.settlement.town_tier = 1
	state.progression.prologue = Prologue.DONE
	state.world.steps = 3 * 1440.0
	assert_eq(Tales.offered(state), "last_bucket", "a lesson is never the day's tale")
	assert_eq(Tales.word("smith", state)["tale"], "lamp", "but is the first thing its teacher has")
	Tales.choose("lamp", "ask", "later", state)
	assert_eq(Tales.lesson("smith", state), "", "not asked twice of a day")
	state.world.steps = 4 * 1440.0
	assert_eq([Tales.lesson("smith", state), Tales.mark_for("smith", state)], ["lamp", ""], "theirs still, and waved about no more")
	Tales.choose("lamp", "ask", "yes", state)
	watch_signals(state)
	Tales.go_on("lamp", state)
	assert_eq(Trades.step("smithing", state.hero), Trades.APPRENTICE)
	assert_signal_emitted(state, "message")
	Tales.forget()
