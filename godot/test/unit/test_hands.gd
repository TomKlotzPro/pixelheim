extends GutTest
## areas: town quest
## A hand lent for pay (Hands): once a day to each, paid by how well and by the
## village's age, thanked for, and kept in the save.

const GameStateScript := preload("res://scripts/state/game_state.gd")


func test_every_job_says_and_pays_all_it_must() -> void:
	for row: Dictionary in Hands.jobs():
		assert_false(Npcs.by_id(row["who"], []).is_empty(), "%s: whose" % row["id"])
		assert_eq(row["ends"].size(), 3, row["id"])
		assert_eq(row["pays"].size(), Town.MAX_TIER, row["id"])
		for at_age: Array in row["pays"]:
			assert_true(at_age.size() == 3 and at_age[0] > 0 and at_age[0] < at_age[1] and at_age[1] < at_age[2], "%s: %s, better paid the better it went" % [row["id"], at_age])


## Each job there is has its thing lying on open ground beside where one stands.
func test_every_job_lies_ready_where_one_can_reach_it() -> void:
	for row: Dictionary in Hands.jobs():
		if not ResourceLoader.exists(Hands.JOBS % row["id"]):
			continue
		for age in range(1, Town.MAX_TIER + 1):
			var map := MapData.load_tiered(row["mapId"], Town.projects_through(age), 1)
			var at := HandsThings.spot(row["id"], map.id)
			assert_ne(at, HandJob.NOWHERE, "%s, age %d" % [row["id"], age])
			assert_true([Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP].any(func(by: Vector2i) -> bool: return map.is_walkable(at + by)), "%s, age %d: one stands beside it" % [row["id"], age])


## Followed from the journal, a job leads to its thing, not to whoever it belongs to: Sela,
## spoken to, had not a word of the apron across the room.
func test_a_job_followed_leads_to_its_thing() -> void:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.settlement.projects.assign(["the_inn"])
	state.progression.prologue = Prologue.DONE
	var lead := Needs.lead("hand:inn", state)
	assert_eq([lead["map_id"], lead["cell"]], ["town_inn", HandsThings.spot("inn", "town_inn")])
	assert_true(lead.has("over"), "and the arrow stands over it")


## Bram's meadow is the crown's once it builds there: no sheep to bring in over a hedge.
func test_no_job_on_ground_given_to_something_else() -> void:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.settlement.town_tier = Town.MAX_TIER
	state.progression.prologue = Prologue.DONE
	assert_true(Hands.there("flock", state))
	for work: String in [Royal.GARDENS, Royal.YARD]:
		state.settlement.projects.assign([work])
		assert_false(Hands.there("flock", state), work)
		assert_true(Hands.there("post", state), "Pip's post goes on")


func test_a_hand_is_lent_once_a_day_paid_and_thanked_for() -> void:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.settlement.town_tier = 2
	var had := state.pack.gold
	assert_false(Hands.lent("forge", state))
	watch_signals(state)
	var gold := Hands.lend("forge", Afternoons.SUPERB, state)
	assert_signal_emitted_with_parameters(state, "gold_changed", [state.pack.gold])  # the purse on the screen stayed as it was
	assert_eq(gold, int(Hands.job("forge")["pays"][1][2]), "the Village's price for a superb one")
	assert_eq(state.pack.gold, had + gold)
	assert_eq(state.settlement.thanks, {"hand": 1})
	assert_true(Hands.lent("forge", state))
	assert_false(Hands.lent("inn", state), "another's is another's")
	var back: GameStateScript = autofree(GameStateScript.new())
	back.apply(SaveCodec.from_file(SaveCodec.parse_json(SaveCodec.serialize(SaveCodec.to_file(state.to_dict())))))
	assert_eq(back.settlement.hands, state.settlement.hands)
	state.world.steps += DayNight.DAY_CYCLE_STEPS
	assert_false(Hands.lent("forge", state), "tomorrow there is more")
