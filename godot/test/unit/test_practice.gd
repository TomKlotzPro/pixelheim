extends GutTest
## areas: town combat
## The ground one practises on (Practice): a few exercises a day, each a share of a level, kept
## with the village; and the row of candles growing by one each time it is lit again (CandleRow).

const GameStateScript := preload("res://scripts/state/game_state.gd")


func _village(tier: int) -> GameStateScript:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.new_game("Robin", "mage")
	state.progression.prologue = Prologue.DONE
	state.settlement.town_tier = tier
	return state


func test_there_from_the_first_age_on() -> void:
	assert_false(Practice.there(_village(0)))
	assert_true(Practice.there(_village(1)))


func test_an_exercise_for_every_weapon_and_words_for_every_exercise() -> void:
	for role: String in Figures.ROLE_ATTACKS:
		assert_has(Practice.rules()["kinds"], Figures.plain(role)["attack"], role)
	for who: Dictionary in Practice.rules()["teachers"]:
		for kind: String in Practice.rules()["kinds"].values():
			assert_eq(who[kind]["ends"].size(), 3, "%s on the %s" % [who["who"], kind])


func test_three_a_day_then_tomorrow() -> void:
	var state := _village(1)
	state.hero.level = 8
	var had: int = state.hero.xp
	assert_eq(Practice.finish(Afternoons.GOOD, state), Practice.xp(Afternoons.GOOD, 8))
	assert_eq(state.hero.xp - had, Practice.xp(Afternoons.GOOD, 8))
	assert_gt(Practice.xp(Afternoons.SUPERB, 8), Practice.xp(Afternoons.POOR, 8))
	for i in int(Practice.rules()["aDay"]) - 1:
		assert_false(Practice.enough(state))
		Practice.finish(Afternoons.POOR, state)
	assert_true(Practice.enough(state))
	state.world.steps += 1440
	assert_false(Practice.enough(state), "rested")


func test_the_row_grows_by_one_till_all_seven_are_lit() -> void:
	var row := CandleRow.new()
	var rows := 1
	while true:
		var shown := row.row()
		assert_eq(shown.size(), rows + 2)
		for which in shown:
			assert_true(row.light(which))
		assert_true(row.whole())
		if not row.grow():
			break
		assert_eq(row.row().slice(0, -1), shown, "the same, and one more")
		rows += 1
	assert_eq(rows, 5)
	assert_eq(row.grade(), Afternoons.SUPERB)
	row = CandleRow.new()
	for i in 6:
		assert_false(row.light(row.order[1]))
	assert_eq(row.grade(), Afternoons.POOR)
	assert_true(row.light(row.order[0]), "a wrong one loses none of the row")


## Nobody's walk crosses it, nothing of the yards' lies on it and no tree grows there, at any age.
func test_the_ground_is_free() -> void:
	var map := MapData.load_by_id("town")
	for cell: Vector2i in PracticeGround.cells():
		assert_true(map.is_walkable(cell) and map.tile_at(cell) not in Hamlet.WAYS, "%s is grass" % cell)
		assert_false(Yards.kept().has(cell), "nobody stands or walks on %s" % cell)


func test_the_straw_men_turn_quicker_and_never_the_same_twice() -> void:
	var turns := StrawTurns.new()
	var last := -1
	var was := INF
	for i in StrawTurns.TURNS:
		var who := turns.next()
		assert_between(who, 0, StrawTurns.MEN - 1)
		assert_ne(who, last)
		last = who
		assert_lt(turns.quick(StrawTurns.TURNED), was)
		was = turns.quick(StrawTurns.TURNED)
		turns.hits += 1
	assert_eq(turns.next(), -1)
	assert_eq(turns.grade(), Afternoons.SUPERB)
	turns.bumps = 3
	assert_eq(turns.grade(), Afternoons.GOOD, "the arm had them three times")
	assert_eq(StrawTurns.new().grade(), Afternoons.POOR)


func test_the_lids_run_quicker_and_the_hen_spoils_a_superb_one() -> void:
	var runs := LidRuns.new()
	var hens := 0
	while runs.next():
		assert_between(runs.where, 0, LidRuns.LINE)
		runs.hits += 1
		hens += int(runs.hen_comes())
	assert_eq([runs.hits, hens], [LidRuns.RUNS, LidRuns.HENS.size()])
	assert_eq(runs.grade(), Afternoons.SUPERB)
	runs.hens = 1
	assert_eq(runs.grade(), Afternoons.GOOD)
