extends GutTest
## Old Hessa's tale (Hessa): who it sits on, what an answer does, the jar.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: GameStateScript


func before_each() -> void:
	state = autofree(GameStateScript.new())
	Tales.choose(Hessa.ID, "ask", "yes", state)
	Hessa.seek(state)


## The three who carry it, told one after the other, whatever was nodded at between.
func test_it_is_told_off_three_and_settles_on_the_hero() -> void:
	for id: String in ["kid_pip", "innkeeper", "settler_mira"]:
		assert_false(Hessa.on_hero(state))
		assert_eq(Hessa.cross(state).filter(func(who: Dictionary) -> bool: return who.has("carries")).map(func(who: Dictionary) -> String: return who["id"]), [id], "one of three")
		assert_false(Hessa.answer(id, false, state), "a nod doesn't move it")
		assert_false(Hessa.sulks(id, state).is_empty(), "still on %s" % id)
		assert_true(Hessa.answer(id, true, state), "%s is rid of it" % id)
	assert_true(Hessa.on_hero(state))
	assert_eq(Tales.beat(Hessa.ID, state)["id"], "name")


func test_a_grudge_of_ones_own_wants_a_nod() -> void:
	assert_false(Hessa.answer("villager_ana", true, state))
	assert_false(Hessa.sulks("villager_ana", state).is_empty(), "told it isn't hers, she keeps it")
	assert_false(Hessa.answer("villager_ana", false, state))
	assert_true(Hessa.sulks("villager_ana", state).is_empty(), "nodded at, she lets it go")
	assert_eq(Tales.lead(Hessa.ID, state)["who"], "kid_nell", "the arrow on to the next not heard")
	state.settlement.tales = SaveCodec.parse_json(SaveCodec.serialize(state.settlement.tales))
	assert_true(Hessa.sulks("villager_ana", state).is_empty(), "nor is she cross again after a reload")
	Hessa.answer("kid_nell", false, state)
	Hessa.answer("kid_pip", false, state)
	assert_eq(Tales.kept(Hessa.ID, "seek", state), "kid_pip", "heard, and still the only one cross")


## A wrong name costs nothing, and the tale goes to its end.
func test_any_name_leads_to_the_bucket() -> void:
	Tales.go_on(Hessa.ID, state, "name")
	for wrong: String in ["mayor", "maren", "pike"]:
		Tales.choose(Hessa.ID, "name", wrong, state)
		assert_true(Tales.at(Hessa.ID, "name", state), "asked again after %s, the same day" % wrong)
	Tales.choose(Hessa.ID, "name", "tomas", state)
	assert_true(Tales.at(Hessa.ID, "cloth", state))
	assert_true(Hessa.covered(state))
	for beat: String in ["back", "steps"]:
		Tales.go_on(Hessa.ID, state)
		assert_true(Tales.at(Hessa.ID, beat, state))
		assert_false(Hessa.covered(state))
	Tales.go_on(Hessa.ID, state)
	assert_true(Tales.told(Hessa.ID, state))
	assert_false(Hessa.on_hero(state))


func test_the_jar_is_for_a_day_and_for_its_kind() -> void:
	assert_eq(Hessa.last_fall(state), "")
	Hessa.felled("slime", state)
	assert_eq(Hessa.against("slime", state), 1.0, "not put down yet")
	Hessa.put(state)
	assert_almost_eq(state.spoils.damage_scale("slime"), 1.0 + Hessa.LIGHTER, 0.001)
	assert_eq(state.spoils.damage_scale("goblin"), 1.0)
	var again: GameStateScript = autofree(GameStateScript.new())
	again.settlement.tales = SaveCodec.parse_json(SaveCodec.serialize(state.settlement.tales))
	assert_eq(Hessa.put_down(again), "slime", "kept in the save")
	state.world.steps += DayNight.DAY_CYCLE_STEPS
	assert_eq(Hessa.put_down(state), "", "gone by the morning")


func test_tomas_calls_on_her_some_mornings() -> void:
	var morning := 3 * DayNight.DAY_CYCLE_STEPS
	while DayNight.minute_of(morning) != 9 * 60:
		morning += 1
	state.world.steps = morning
	assert_eq(Hessa.visit("settler_tomas", state), {}, "not before he has his bucket")
	state.progression.story_seen.append(Tales.KEY + Hessa.ID)
	var days := 0
	for day in 4:
		state.world.steps = morning + day * DayNight.DAY_CYCLE_STEPS
		days += 0 if Hessa.visit("settler_tomas", state).is_empty() else 1
		assert_eq(Hessa.visit("kid_pip", state), {})
	assert_eq(days, 2, "every other morning")


func test_every_line_is_short_and_everybody_cross_is_somebody() -> void:
	for beat: Dictionary in Tales.by_id(Hessa.ID)["beats"]:
		for who: Dictionary in beat.get("cross", []):
			assert_false(Npcs.by_id(who["id"], []).is_empty(), who["id"])
			for line: String in who["lines"] + [who["told"], who["nodded"]]:
				assert_lte(line.length(), 125, line)
		for line: String in beat.get("lines", []) + beat.get("choices", []).map(func(option: Dictionary) -> String: return option["line"]):
			assert_lte(line.length(), 125, line)
	assert_false("town_cellar" in Homes.fronts(), "no front door")
