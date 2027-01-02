extends GutTest
## areas: trade
## Sewing (Tailoring): a chalk line followed in one go, stitches as long as each other whatever that is,
## and one's own cloak, which a country flies as well.

const TICK := 1.0 / 60.0


func after_each() -> void:
	GameState.new_game("", "warrior")


func _every() -> Array:
	return Economy.recipes().filter(func(one: Dictionary) -> bool: return one["job"]["id"] == "sewing").map(func(one: Dictionary) -> String: return one["itemId"]) + [Tailoring.OWN]


## Led to the end by a hand that says which way `steers` (Tailoring -> Vector2).
func _cut(item_id: String, steers: Callable) -> Tailoring:
	var work := Tailoring.new(item_id)
	for i in 4000:
		if work.cut(steers.call(work), TICK) == Tailoring.DONE:
			return work
	fail_test("%s never came to its end" % item_id)
	return work


## As the arrows say it: eight ways, and no better.
static func _by_keys(work: Tailoring) -> Vector2:
	var ahead := mini(work.at + 12, work.chalk.size() - 1)
	var way := (work.chalk[ahead] - work.path[-1]).angle()
	return Vector2.from_angle(roundf(way / (TAU / 8.0)) * (TAU / 8.0))


func _sewn(work: Tailoring, pace: Callable) -> void:
	var next := 0.0
	while work.sew(TICK) != Tailoring.DONE:
		if work.pricks.is_empty() or work.thread - work.pricks[-1] >= next:
			work.prick()
			next = pace.call(work.pricks.size())


func test_the_arrows_are_enough_for_any_piece() -> void:
	for id: String in _every():
		var work := _cut(id, _by_keys)
		assert_gt(work.kept(), 0.85, "%s: %.1f px astray" % [id, work.astray()])


func test_one_arrow_held_down_is_not() -> void:
	for id: String in ["bram_jacket", Tailoring.OWN]:
		assert_lt(_cut(id, func(_work: Tailoring) -> Vector2: return Vector2.RIGHT).kept(), 0.5, id)


func test_a_stop_leaves_its_nick_and_waiting_first_does_not() -> void:
	var work := Tailoring.new("bram_jacket")
	assert_eq(work.cut(Vector2.ZERO, TICK), Tailoring.ON)
	for i in 60:
		work.cut(_by_keys(work), TICK)
	assert_eq([work.cut(Vector2.ZERO, TICK), work.cut(Vector2.ZERO, TICK), work.nicks.size()], [Tailoring.STOPPED, Tailoring.ON, 1])


func test_even_at_any_pace_and_uneven_at_none() -> void:
	for pace: float in [9.0, 16.0, 30.0]:
		var work := Tailoring.new("bram_jacket")
		_sewn(work, func(_i: int) -> float: return pace)
		assert_gt(work.even(), 0.9, str(pace))
	var wild := Tailoring.new("bram_jacket")
	_sewn(wild, func(i: int) -> float: return [8.0, 24.0, 14.0][i % 3])
	assert_lt(wild.even(), 0.4)
	var asleep := Tailoring.new("bram_jacket")
	_sewn(asleep, func(_i: int) -> float: return Tailoring.MOST)
	assert_eq(asleep.even(), 0.0, "waiting for the thread to run out is no pace")


func test_both_hands_make_it_superb() -> void:
	var work := _cut("bram_jacket", _by_keys)
	_sewn(work, func(_i: int) -> float: return 15.0)
	assert_eq(work.grade(), Afternoons.SUPERB)


func test_the_cloak_is_ones_own_and_the_countrys() -> void:
	assert_false(Tailoring.has_cloak(GameState))
	assert_eq(Tailoring.cloak(GameState)["cloth"], "red", "red, for whoever never chose")
	assert_does_not_have(Tailoring.choices("emblem", GameState), "crown")
	Tailoring.fit(GameState, {"cloth": "green", "hem": "plum", "emblem": "feather"})
	assert_true(HeroArt.cloaked(GameState.upkeep.hero_clad()))
	assert_eq(Realm.cloth(GameState.settlement), "green", "whoever serves them")
	GameState.progression.story_seen.append(Crowning.CROWNED)
	assert_has(Tailoring.choices("emblem", GameState), "crown")
	GameState.settlement.realm["country"] = {"name": "postmark", "cloth": "red", "device": "tower", "day": 1}
	Tailoring.fit(GameState, {"cloth": "blue", "hem": "red", "emblem": "letter"})
	assert_eq(Realm.flag(GameState.settlement), "blue_tower", "the letter was the village's")
	Tailoring.fit(GameState, {"cloth": "blue", "hem": "red", "emblem": "flame"})
	assert_eq(Realm.flag(GameState.settlement), "blue_flame")


func test_mira_has_a_word_for_every_choice_and_a_picture() -> void:
	GameState.progression.story_seen.append(Crowning.CROWNED)
	var said: Dictionary = Text.doc("tailoring")["fitting"]
	for row: String in Tailoring.ROWS:
		for what: String in Tailoring.choices(row, GameState):
			assert_ne(said[row].get(what, ""), "", what)
			assert_not_null(WorldArt.texture("sewing", {"cloth": "folded_", "hem": "spool_", "emblem": "emblem_"}[row] + what))
