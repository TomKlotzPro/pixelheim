extends GutTest
## Local legends on the board (PIX-641): one a week once its ground is
## beaten, waiting until slain, the next dealt at a fall from the week after
## and the seed, its prize paid and only its fall saved.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const WEEK_STEPS := Choices.WEEK * DayNight.DAY_CYCLE_STEPS

var state: Node
## GameState's own, while a test lends it this one's (the board reads it).
var _kept := []


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.settlement.town_tier = 1
	state.progression.prologue = Prologue.DONE


func after_each() -> void:
	if not _kept.is_empty():
		GameState.world = _kept[0]
		GameState.progression = _kept[1]
		GameState.settlement = _kept[2]
		_kept = []


## The forest is beaten once Old Greymaw falls.
func _beat_the_forest() -> void:
	state.progression.hunted.append("greymaw")


func test_none_until_ground_is_beaten() -> void:
	assert_true(state.spoils.legend().is_empty(), "a new hero's board has none")
	assert_true(state.spoils.slay_legend("", 3).is_empty(), "and any other kill pays nothing of one")
	state.progression.quests["maren_relics"] = {"progress": 0, "done": false}
	assert_true(state.spoils.legend().is_empty(), "Maren's relics asked for: the forest isn't beaten yet")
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


## The first goes up for the ground beaten first: one listed before it but
## beaten after never swaps in, and it waits until slain.
func test_the_first_is_of_the_ground_beaten_first_and_stays() -> void:
	state.progression.hunted.append("tidecaller")
	assert_eq(state.spoils.legend()["id"], "sir_rattles", "the coast beaten first: its first legend")
	_beat_the_forest()
	assert_eq(state.spoils.legend()["id"], "sir_rattles", "the forest beaten after, listed before: it waits its turn")
	state.world.steps = 2 * WEEK_STEPS
	assert_eq(state.spoils.legend()["id"], "sir_rattles", "weeks on, still up")
	state.spoils.slay_legend("sir_rattles", 5)
	state.world.steps += WEEK_STEPS
	assert_true(state.spoils.legend()["id"] in ["old_biscuit", "duchess", "big_clacky"], "then any other beaten")


## A trophy the hero already has (dealt again: the forest alone deals Old
## Biscuit and Duchess in turn) pays a piece with a quirk instead, wherever
## the first is kept, and the notice says so.
func test_a_trophy_won_already_pays_a_piece() -> void:
	_beat_the_forest()
	var biscuit := Legends.by_id("old_biscuit")
	assert_eq(state.spoils.legend_prize(biscuit), "last_biscuit", "the first time, its trophy")
	state.pack.add_item("last_biscuit")
	assert_eq(state.spoils.legend_prize(biscuit), Legends.PIECE, "in the pack")
	state.settlement.house["owned"] = true
	state.household.store_item("last_biscuit")
	assert_eq(state.spoils.legend_prize(biscuit), Legends.PIECE, "in the barrel")
	state.household.take_item("last_biscuit")
	assert_true(state.household.display_trophy("last_biscuit"), "on the shelf")
	assert_eq(state.spoils.legend_prize(biscuit), Legends.PIECE, "on the shelf")
	assert_eq(state.spoils.legend_prize(Legends.by_id("duchess")), Legends.PIECE, "a piece is a piece")
	var gear_before: int = state.pack.gear.size()
	var won: Dictionary = state.spoils.slay_legend("old_biscuit", 6)
	assert_eq(state.pack.gear.size(), gear_before + 1, "slain again: a piece")
	assert_eq(int(state.pack.items.get("last_biscuit", 0)), 0, "and no second trophy")
	assert_eq(won["items"].map(func(item: Dictionary) -> String: return item["rarity"]), ["epic"], "what floats up is the piece")
	assert_eq(Legends.prize_line(Legends.PIECE), "an epic piece of gear with a quirk")


## Slain, its row goes under the wanted notices, heading the slain, for the
## rest of its week (the board's own order: the wanted first, then the slain).
func test_a_slain_legend_heads_the_slain_on_the_board() -> void:
	_kept = [GameState.world, GameState.progression, GameState.settlement]
	GameState.world = state.world
	GameState.progression = state.progression
	GameState.settlement = state.settlement
	_beat_the_forest()
	state.progression.hunted.append_array(["tidecaller", "seam_warden"])
	var board: BountyScreen = autofree(BountyScreen.new())
	var labels := func() -> Array: return board._rows().map(func(row: Dictionary) -> String: return "%s:%s" % [row["label"], row["enabled"]])
	assert_eq(labels.call(), ["Old Biscuit:true", "The Drowned Knight:true", "Old Greymaw:false"], "wanted, it leads the wanted")
	for row: Dictionary in board._rows():
		assert_not_null(board._beast(row), "%s: drawn on its poster" % row["label"])
	state.world.legend = Legends.after_fall("old_biscuit", 0, state.progression, state.settlement)
	assert_eq(labels.call(), ["The Drowned Knight:true", "Old Biscuit:false", "Old Greymaw:false"], "slain, it heads the slain")
	assert_eq(board._rows()[1]["note"], "LEGEND SLAIN", "a legend's own word")
	# Its « where », as a hunt's (PIX-639): M opens next on its lair's page.
	state.world.legend = {}
	var asked := MapScreen.asked
	(board._rows()[0]["action"] as Callable).call()
	assert_eq(MapScreen.asked.get("page", ""), Atlas.page_of("overworld"), "where: the map opens on its lair's page")
	MapScreen.asked = asked


## PIX-657: the journal's Bounties named the hunts alone: the board's
## grudge and legend come first under it.
func test_the_journal_names_the_boards_grudge_and_legend_first() -> void:
	_kept = [GameState.world, GameState.progression, GameState.settlement]
	GameState.world = state.world
	GameState.progression = state.progression
	GameState.settlement = state.settlement
	assert_eq(JournalQuests._board_firsts(), "", "none: nothing said")
	_beat_the_forest()
	state.spoils.hold_grudge("forest_1", "slime", 20)
	assert_eq(JournalQuests._board_firsts(), "On the bounty board: %s, who has your gold; Old Biscuit, this week's legend." % state.spoils.grudge()["name"])


## PIX-657: the notice promised « a trophy for your shelf », and the card in
## the pack said only what the thing was.
func test_a_trophys_card_says_it_goes_on_the_shelf() -> void:
	var pack: InventoryScreen = autofree(InventoryScreen.new())
	assert_string_ends_with(pack._about({"kind": "item", "item_id": "last_biscuit"}), "Sela's pie. A trophy for the shelf at home. A legend, displayed with pride.")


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
		assert_eq(legend["when"]["kind"], "hunted", "%s: its ground beaten as its keeper falls, so the first dealt keeps to the order they fell" % id)
		assert_false(Hunts.named(String(legend["when"]["named"])).is_empty(), "%s: by a named monster or boss" % id)
		assert_lte(String(legend["line"]).length(), 90, "%s: a line, not a tale" % id)
		var prize: String = legend["prize"]
		assert_true(prize == Legends.PIECE or (Town.trophy_buffs().has(prize) and Catalog.item(prize).get("category", "") == "misc"), "%s: a piece or a trophy" % id)
	assert_gte(ids.size(), 8, "a legend for most beaten grounds")
	assert_eq(Legends.beaten(state.progression, state.settlement), [], "none for a new hero")


## The week's legend wears its lair's gold round its figure (PIX-678: it
## looked like any elite of its kind), an elite of its pack none; the shader
## shows it in that gold at any hour, undoing the world's tone.
func test_the_legend_wears_its_lairs_gold() -> void:
	var fighter := Bestiary.spawn("goblin", true, 5)
	fighter.merge({"name": "Duchess", "legend": "duchess"})
	var legend := Enemy.new()
	legend.fighter = fighter
	var mate := Enemy.new()
	mate.fighter = Bestiary.spawn("goblin", true, 5)
	for foe: Enemy in [legend, mate]:
		add_child_autofree(foe)
		foe.set_physics_process(false)
	var gold: Color = (legend.sprite.material as ShaderMaterial).get_shader_parameter("outline")
	assert_eq(gold, UiStyle.GOLD, "the gold its lair is framed in on the map")
	var none: Color = (mate.sprite.material as ShaderMaterial).get_shader_parameter("outline")
	assert_eq(none.a, 0.0, "an elite of its pack has none")
	Juice.flash(legend.sprite)
	assert_eq((legend.sprite.material as ShaderMaterial).get_shader_parameter("outline"), gold, "a blow's flash leaves it")
	assert_string_contains(Juice.FIGHTER_SHADER.code, "world_tone", "the night's tone undone")
	assert_true(ProjectSettings.has_setting("shader_globals/world_tone"), "the LightRig's tone is a global")
