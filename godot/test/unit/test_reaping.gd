extends GutTest
## The fields' rules (Reaping): when a swing bites, whose beat it is, the quail's tuft, and what
## grows by the days alone.

const GameStateScript := preload("res://scripts/state/game_state.gd")


func test_a_swing_bites_when_it_is_all_the_way_back() -> void:
	assert_true(Reaping.bites(0.0))
	assert_true(Reaping.bites(1.0 - Reaping.NEAR * 0.9), "a little early")
	assert_true(Reaping.bites(Reaping.NEAR * 0.9), "a little late")
	assert_false(Reaping.bites(0.5), "on the far side")
	assert_false(Reaping.bites(1.0 - Reaping.NEAR * 1.2))


func test_the_beat_follows_whoever_swings() -> void:
	assert_eq(Reaping.beat_after(Reaping.BEAT, 0.0), Reaping.BEAT, "on it, nothing changes")
	assert_lt(Reaping.beat_after(Reaping.BEAT, 0.9), Reaping.BEAT, "early, it quickens")
	assert_gt(Reaping.beat_after(Reaping.BEAT, 0.1), Reaping.BEAT, "late, it slows")
	var beat := Reaping.BEAT
	for i in 40:
		beat = Reaping.beat_after(beat, 0.86)
	assert_eq(beat, Reaping.BEATS.x, "and never past what one can follow")


func test_the_quail_lives_neither_at_the_start_nor_before_the_village() -> void:
	for day in 60:
		assert_between(Reaping.tuft(day), 2, Reaping.ROW - 4)


func test_the_wheat_comes_back_by_itself() -> void:
	var row: Dictionary = Reaping.all()[0]
	assert_eq(Reaping.look(row["id"], {}, 40), "gold", "nobody has cut it")
	var cut := {row["id"]: {"day": 40, "grade": 2, "nest": true}}
	var looks: Array = range(40, 60).map(func(day: int) -> String: return Reaping.look(row["id"], cut, day))
	assert_eq(looks[0], "stooks", "its sheaves stand")
	assert_eq(looks[-1], "gold")
	for i in range(1, looks.size()):
		var order := ["stooks", "bare", "green", "gold"]
		assert_gte(order.find(looks[i]), order.find(looks[i - 1]), "never backwards")


func test_her_tuft_stands_in_the_field_and_under_no_sheaf() -> void:
	for row: Dictionary in Reaping.all():
		for day in range(0, 90, 7):
			var at := Reaping.nest(row, day)
			assert_true(Reaping.area(row).grow(-1).has_point(at))
			assert_false(at in row["stooks"].map(Reaping.cell_of))


func test_superb_is_a_row_well_swung_with_her_roof_on() -> void:
	assert_eq(Reaping.grade(0, true), Afternoons.SUPERB)
	assert_eq(Reaping.grade(0, false), Afternoons.GOOD)
	assert_eq(Reaping.grade(9, false), Afternoons.POOR)


func test_what_was_cut_is_kept_and_an_old_save_has_nothing_cut() -> void:
	var world := WorldState.new()
	var saved := {}
	world.write_into(saved)
	assert_false(saved["world"].has("mown"), "a country nobody reaped says nothing of it")
	assert_eq(WorldState.from_dict(saved).mown, {})
	world.mown = {"brams_wheat": {"day": 12, "grade": 2, "nest": true}}
	world.write_into(saved)
	assert_eq(WorldState.from_dict(saved).mown, world.mown)


func test_perrine_asks_when_it_is_gold_again_and_only_of_who_was_shown() -> void:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.progression.prologue = Prologue.DONE
	state.world.steps = 20.0 * DayNight.DAY_CYCLE_STEPS
	var asked := func() -> Array:
		return Needs.today(state).filter(func(need: Dictionary) -> bool: return need["id"] == "want:brams_wheat")
	assert_eq(asked.call().size(), 0, "Bram hasn't shown them")
	state.mark_seen(Tales.KEY + "farming_1")
	assert_eq(asked.call().size(), 1)
	assert_false(Needs.lead("want:brams_wheat", state).is_empty(), "and can be followed")
	state.world.mown = {"brams_wheat": {"day": 19, "grade": 2, "nest": true}}
	assert_eq(asked.call().size(), 0, "its sheaves are still standing")


func test_brams_three_lessons_make_a_master_of_somebody_who_never_held_a_scythe() -> void:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.progression.prologue = Prologue.DONE
	state.settlement.projects.assign(Town.projects_through(4))
	state.settlement.town_tier = 4
	state.world.steps = 3.0 * DayNight.DAY_CYCLE_STEPS
	for step in [Trades.APPRENTICE, Trades.COMPANION, Trades.MASTER]:
		var id := "farming_%d" % step
		state.world.steps += DayNight.DAY_CYCLE_STEPS
		assert_eq(Tales.lesson("villager_bram", state), id)
		Tales.choose(id, "ask", "yes", state)
		while not Tales.told(id, state):
			Tales.go_on(id, state)
		assert_eq(Trades.step(Reaping.TRADE, state.hero), step)
	Trades.fresh = {}


func test_an_arm_wears_what_the_hero_wears() -> void:
	var bare := {"role": "warrior", "body": "", "skin": "cocoa"}
	var cloaked := bare.merged({"cloth": "blue", "hem": "red", "emblem": "feather"})
	assert_eq(HeroArt.arm(bare).size(), 10)
	assert_eq(HeroArt.arm(cloaked)[2], Color(FigureArt.table("hero/hero.json")["swap"]["cloth"]["blue"][2]))
	assert_ne(HeroArt.arm(bare)[2], HeroArt.arm(cloaked)[2])
	assert_eq(HeroArt.arm(bare)[7], Color(FigureArt.table("hero/hero.json")["swap"]["skin"]["cocoa"][2]))


## A hand a fifth of a second behind her, which lets go when she looks; and one that never does.
func test_whoever_lets_go_when_she_looks_never_hears_her_opinion() -> void:
	for obeys: bool in [true, false]:
		var screen: ShearingScreen = add_child_autofree(ShearingScreen.new())
		var hand := GutInputSender.new(screen)
		var seen := 0
		var kicks := 0
		hand.action_down("interact")
		for tick in 2000:
			simulate(screen, 1, 0.05)
			if screen.doing == ShearingScreen.SHOWN:
				break
			if not obeys:
				if screen.kicks > kicks:
					kicks = screen.kicks
					hand.action_up("interact").action_down("interact")
				continue
			seen = seen + 1 if screen.looks() else 0
			if seen == 4:
				hand.action_up("interact")
			elif seen == 0 and not hand.is_action_pressed("interact"):
				hand.action_down("interact")
		assert_eq(screen.doing, ShearingScreen.SHOWN, "she is shorn all the same")
		assert_eq(screen.kicks == 0, obeys)
		hand.release_all()


## The crown's gardens take her meadow: the objective follows her to the river.
func test_the_arrow_points_at_the_grass_she_is_on() -> void:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	var beat := Catalog.one(Tales.by_id("farming_2")["beats"], "shear")
	for where: String in ["pen", "moved"]:
		if where == "moved":
			state.settlement.projects.append(Royal.GARDENS)
		var pen: Array = Text.doc("fields")["ewe"][where]
		assert_true(Rect2(pen[0], pen[1], pen[2], pen[3]).grow(1.0).has_point(Vector2(Tales.cell(beat, state)) + Vector2(0.5, 0.5)), where)


func test_bram_tells_one_hand_from_another_and_never_says_both() -> void:
	for row: Array in [["farming_1", "mow", "well", "judged"], ["farming_1", "mow", "ill", "roof"], ["farming_2", "shear", "well", "judged"], ["farming_2", "shear", "ill", "pieces"]]:
		var state: GameStateScript = autofree(GameStateScript.new())
		state.new_game("Robin", "warrior")
		Tales.choose(row[0], "ask", "yes", state)
		Tales.choose(row[0], row[1], row[2], state)
		assert_eq(Tales.beat(row[0], state)["id"], row[3])
		Tales.go_on(row[0], state)
		assert_true(Tales.told(row[0], state))
	Trades.fresh = {}
