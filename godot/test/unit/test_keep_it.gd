extends GutTest
## areas: town story quest
## « Keep your money » (KeepIt): to somebody with less than the hero, once each, one a
## day; what was paid is theirs again, and a quest's gold stays with its giver.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: GameStateScript


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.progression.prologue = Prologue.DONE


func test_only_to_who_has_less_than_the_hero() -> void:
	state.pack.gold = 60
	assert_eq(KeepIt.offered("villager_bram", 30, state), "", "forty of his own, and he paid thirty")
	state.pack.gold = 100
	assert_eq(KeepIt.offered("villager_bram", 30, state), "keep:villager_bram")
	assert_eq(KeepIt.offered("villager_bram", 0, state), "", "nothing was paid")
	state.pack.gold = 100000
	for rich: String in ["mayor", "shopkeeper", "settler_mirelle", "market_tove"]:
		assert_eq(KeepIt.offered(rich, 30, state), "", rich)


func test_once_each_and_one_a_day() -> void:
	state.pack.gold = 500
	Pebbles.did("keep:villager_bram", state)
	assert_eq(KeepIt.offered("villager_ana", 30, state), "", "one a day")
	state.world.steps += float(DayNight.DAY_CYCLE_STEPS)
	assert_eq(KeepIt.offered("villager_ana", 30, state), "keep:villager_ana")
	assert_eq(KeepIt.offered("villager_bram", 30, state), "", "he has said no and yes already")


func test_a_quests_gold_stays_with_its_giver() -> void:
	state.progression.quests["pell_canary"] = {"progress": 0, "done": false}
	state.pack.add_item("canary")
	var gold := state.pack.gold
	state.questing.left = "pell_canary"
	var said := state.questing.resolve_quests("mines_pell")
	assert_true(state.progression.quests["pell_canary"]["done"])
	assert_eq(state.pack.gold, gold)
	assert_false(said.contains("gold"), said)
	assert_eq(int(state.pack.items.get("canary", 0)), 0, "and the canary is home")


## Each of them pays the hero somewhere: a load, a hand, a quest.
func test_everybody_it_is_offered_by_pays_for_something() -> void:
	for id: String in Pebbles.data()["deeds"]:
		if not id.begins_with(KeepIt.KEY):
			continue
		var row := Pebbles.deed(id)
		var who: String = row["who"]
		assert_eq(id, KeepIt.KEY + who)
		assert_gt(int(row["purse"]), 0)
		assert_lte(String(row["no"]).length(), 125, id)
		assert_true(Loads.all().any(func(load: Dictionary) -> bool: return load["to"] == who)
				or Hands.jobs().any(func(job: Dictionary) -> bool: return job["who"] == who)
				or Quests.for_giver(who).any(func(quest: Dictionary) -> bool: return int(quest.get("reward", {}).get("gold", 0)) > 0), id)
