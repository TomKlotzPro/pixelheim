extends GutTest
## Local legends on the board (PIX-641): one a week once its ground is
## beaten, waiting until slain, the next dealt at a fall from the week after
## and the seed, its prize paid and only its fall saved.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const WEEK_STEPS := Choices.WEEK * DayNight.DAY_CYCLE_STEPS

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.settlement.town_tier = 1
	state.progression.prologue = Prologue.DONE


func _beat_the_forest() -> void:
	state.progression.quests["maren_relics"] = {"progress": 0, "done": false}


func test_none_until_ground_is_beaten() -> void:
	assert_true(state.spoils.legend().is_empty(), "a new hero's board has none")
	assert_true(state.spoils.slay_legend("", 3).is_empty(), "and any other kill pays nothing of one")
	_beat_the_forest()
	assert_eq(state.spoils.legend()["id"], "old_biscuit", "the first beaten is the first posted")
	assert_eq(state.spoils.legend_at("forest_2")["id"], "old_biscuit", "at its pack's home")
	assert_true(state.spoils.legend_at("forest_1").is_empty(), "and no other")
	state.world.steps += 9 * WEEK_STEPS
	assert_eq(state.spoils.legend()["id"], "old_biscuit", "nothing expires: it waits")


func test_slain_it_pays_and_the_next_goes_up_the_week_after() -> void:
	_beat_the_forest()
	state.world.steps = 3 * WEEK_STEPS + 10
	assert_true(state.spoils.slay_legend("duchess", 5).is_empty(), "only the wanted one pays")
	var won: Dictionary = state.spoils.slay_legend("old_biscuit", 5)
	assert_eq(won["items"][0]["id"], "last_biscuit", "its prize floats up")
	assert_eq(int(state.pack.items.get("last_biscuit", 0)), 1, "a trophy for the shelf")
	assert_has(Town.trophy_buffs(), "last_biscuit", "that the shelf takes")
	assert_eq([state.last_deed["kind"], state.last_deed["of"], state.last_deed["name"]], ["legend", "old_biscuit", "Old Biscuit"], "the village hears of it")
	assert_eq(state.world.legend, {"fell": 3, "slain": "old_biscuit", "next": "duchess"}, "its fall saved, the other beaten dealt next")
	assert_true(state.spoils.legend().is_empty(), "none more this week")
	assert_eq(Legends.just_slain(state.world.legend, 3)["id"], "old_biscuit", "its notice says it fell")
	assert_true(state.spoils.slay_legend("old_biscuit", 5).is_empty(), "paid once")
	state.world.steps += WEEK_STEPS
	assert_eq(state.spoils.legend()["id"], "duchess", "the next goes up the week after")
	assert_true(Legends.just_slain(state.world.legend, 4).is_empty())


func test_a_piece_has_a_quirk_at_its_level() -> void:
	_beat_the_forest()
	state.world.legend = {"fell": 0, "slain": "old_biscuit", "next": "duchess"}
	state.world.steps = WEEK_STEPS
	var gear_before: int = state.pack.gear.size()
	state.spoils.slay_legend("duchess", 8)
	assert_eq(state.pack.gear.size(), gear_before + 1, "a piece")
	var piece: Dictionary = state.pack.gear[-1]
	assert_eq(piece["rarity"], "epic")
	assert_ne(InventoryState.quirk_of(piece), "", "with a quirk")
	assert_has(Bestiary.drop_pool(8)["gearIds"], piece["itemId"], "of its level's drops")


func test_the_next_is_dealt_from_the_week_and_the_seed_never_the_one_slain() -> void:
	_beat_the_forest()
	for named: String in ["tidecaller", "seam_warden", "hollow_captain", "rimefang"]:
		state.progression.hunted.append(named)
	var dealt := {}
	for week in 40:
		var fall := Legends.after_fall("sir_rattles", week, state.progression, state.settlement)
		assert_eq(fall, Legends.after_fall("sir_rattles", week, state.progression, state.settlement), "the same week deals the same")
		assert_ne(fall["next"], "sir_rattles", "never the one just slain")
		assert_true(MainQuest.holds(Legends.by_id(fall["next"])["when"], state.progression, state.settlement), "of beaten ground")
		dealt[fall["next"]] = true
	assert_gte(dealt.size(), 4, "and the weeks deal round them")
	assert_eq(Legends.after_fall("old_biscuit", 0, ProgressionState.new(), state.settlement)["next"], "old_biscuit", "alone, it comes back")


func test_it_stands_at_the_heros_level() -> void:
	var biscuit := Legends.by_id("old_biscuit")
	assert_eq(Legends.kind(biscuit), "goblin", "its pack's own kind")
	assert_eq(Bestiary.level_of(Bestiary.spawn("goblin", true, Legends.lift(biscuit, 9))), 9, "lifted to the hero")
	assert_eq(Legends.lift(biscuit, 1), 0, "never under its kind")


func test_only_its_fall_is_saved() -> void:
	_beat_the_forest()
	assert_false(state.to_dict()["world"].has("legend"), "nothing saved before a first fall")
	state.spoils.slay_legend("old_biscuit", 5)
	var back: Dictionary = SaveCodec.reread(state.to_dict())
	assert_eq(back["world"]["legend"], state.world.legend, "the save keeps it whole")
	var loaded: Node = autofree(GameStateScript.new())
	loaded.apply(SaveCodec.normalize(back))
	assert_eq(loaded.world.legend, state.world.legend, "and a load brings it back")


func test_every_legend_is_whole() -> void:
	var ids := {}
	var names := {}
	for legend: Dictionary in Legends.all():
		var id: String = legend["id"]
		assert_false(ids.has(id) or names.has(legend["name"]), "%s once" % id)
		ids[id] = true
		names[legend["name"]] = true
		var home := Grudge.home(legend)
		assert_false(home.is_empty(), "%s: its pack's home is a spawn" % id)
		assert_true(home.has("species") and Packs.is_out(home, false), "%s: a day pack of its own kind" % id)
		assert_ne(Grudge.where(legend), "", "%s: said where" % id)
		assert_true(MainQuest.holds(legend["when"], state.progression, state.settlement) == false, "%s: posted only once its ground is beaten" % id)
		assert_lte(String(legend["line"]).length(), 90, "%s: a line, not a tale" % id)
		var prize: String = legend["prize"]
		assert_true(prize == Legends.PIECE or (Town.trophy_buffs().has(prize) and Catalog.item(prize).get("category", "") == "misc"), "%s: a piece or a trophy" % id)
	assert_gte(ids.size(), 8, "a legend for most beaten grounds")
	assert_eq(Legends.beaten(state.progression, state.settlement), [], "none for a new hero")
