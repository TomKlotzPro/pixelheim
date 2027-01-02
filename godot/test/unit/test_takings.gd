extends GutTest
## Prudence's round of the hero's tills (Takings): offered to whoever owns one, made once
## a morning, to the coin, and nothing of it lost or paid twice.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const SMITH := "town_smith"
const SHOP := "town_shop"
const DAY := DayNight.DAY_CYCLE_STEPS
var state: Node


## A hero of the City at eight in the morning, two businesses theirs, her satchel paid
## for and her first round behind her.
func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.settlement.town_tier = 4
	state.settlement.properties.assign([SMITH, SHOP])
	state.pack.gold = 1000
	_wake(9)
	for map_id: String in [SMITH, SHOP]:
		state.holdings.till(map_id)
	state.settlement.projects.assign(Town.projects_through(4) + [Takings.WORK])
	state.settlement.takings = {"brought": 1}


## Eight in the morning of day `day`.
func _wake(day: int) -> void:
	state.world.steps = day * DAY + 120


func _day_of(map_id: String) -> int:
	return Town.daily_rent(map_id, false, 4)


func test_offered_to_whoever_owns_a_till_in_her_town() -> void:
	state.settlement.projects.assign(Town.projects_through(4))
	assert_true(Town.work_offered(Takings.WORK, state.progression, state.settlement))
	state.settlement.town_tier = 3
	assert_false(Town.work_offered(Takings.WORK, state.progression, state.settlement), "she has not moved in yet")
	state.settlement.town_tier = 4
	state.settlement.properties.clear()
	assert_false(Town.work_offered(Takings.WORK, state.progression, state.settlement), "nothing to go round for")


func test_to_the_coin_and_once_a_morning() -> void:
	assert_eq(Takings.stops(state), [] as Array[String], "no till has anything in it")
	_wake(10)
	assert_eq(Takings.stops(state), [SMITH, SHOP] as Array[String])
	Takings.collect(SMITH, state)
	assert_eq(Takings.stops(state), [SHOP] as Array[String])
	Takings.collect(SHOP, state)
	Takings.made(state)
	var due := _day_of(SMITH) + _day_of(SHOP)
	assert_eq(Takings.bag(state), due, "what a hand in each till would have found")
	assert_eq(state.pack.gold, 1000, "hers to carry until it is theirs")
	assert_eq(Takings.hand_over(state), due)
	assert_eq(Takings.hand_over(state), 0, "once")
	assert_eq(state.pack.gold, 1000 + due)
	assert_false(Takings.due(state), "not another round today")
	assert_eq(state.holdings.collect_till(SMITH), 0, "nor anything left by hand")


## Paid for the day both tills were emptied: she comes all the same, once, to say so.
func test_her_first_round_is_made_whatever_there_is() -> void:
	state.settlement.takings.clear()
	assert_eq(Takings.stops(state), [SMITH, SHOP] as Array[String], "two empty tills")
	assert_eq(Takings.collect(SMITH, state) + Takings.collect(SHOP, state), 0)
	assert_eq(Takings.line(Takings.bag(state), state), String(Town.takings()["nothing"]))
	assert_eq(Takings.hand_over(state), 0)
	assert_eq(state.pack.gold, 1000)
	assert_eq(Takings.stops(state), [] as Array[String], "nothing in them is nowhere to go, from then on")


func test_what_the_hero_took_by_hand_is_not_brought_again() -> void:
	_wake(10)
	var smith: int = state.holdings.collect_till(SMITH)
	Takings.leave(state)
	assert_eq(smith, _day_of(SMITH))
	assert_eq(Takings.take(state), _day_of(SHOP), "the other till alone")
	assert_eq(state.pack.gold, 1000 + _day_of(SMITH) + _day_of(SHOP))


func test_a_week_away_waits_on_the_mat() -> void:
	for day in range(10, 17):
		_wake(day)
		assert_true(Takings.due(state), "day %d" % day)
		Takings.leave(state)
		Takings.leave(state)
	assert_eq(Takings.mat(state), 7 * (_day_of(SMITH) + _day_of(SHOP)))
	assert_eq(Takings.take(state), 7 * (_day_of(SMITH) + _day_of(SHOP)))
	assert_eq(Takings.take(state), 0)


func test_a_round_cut_short_is_finished_or_left() -> void:
	_wake(10)
	Takings.collect(SMITH, state)
	var kept := {}
	state.settlement.write_into(kept)
	state.settlement = SettlementState.from_dict(kept)
	assert_eq(Takings.bag(state), _day_of(SMITH), "in her bag through a door or a save")
	Takings.leave(state)
	assert_eq(Takings.mat(state), _day_of(SMITH) + _day_of(SHOP))


func test_the_caravans_gold_comes_with_it() -> void:
	state.holdings.investments()["venture"] = {"stake": 200, "at": state.holdings.steps_now()}
	_wake(9 + ceili(float(Town.bank("ventureSteps")) / DAY))
	assert_has(Takings.stops(state), Takings.BANK)
	var outcome := Town.venture_outcome(200, int(state.holdings.investments()["venture"]["at"]))
	assert_eq(Takings.collect(Takings.BANK, state), int(outcome["payout"]))
	assert_eq(state.holdings.collect_venture(), {}, "not at Mirelle's any more")
	assert_eq(Takings.collect(Takings.BANK, state), 0)


func test_she_never_says_the_same_two_mornings_running() -> void:
	for found in [false, true]:
		if found:
			state.mark_seen(Npcs.said_id("coin_found"))
		var last := ""
		for brought in 40:
			state.settlement.takings["brought"] = brought
			for gold: int in [330, 329]:
				var said := Takings.line(gold, state)
				assert_string_starts_with(said, str(gold))
				if gold == 330:
					assert_ne(said, last, "morning %d" % brought)
					last = said


func test_a_save_from_before_her_satchel_loads() -> void:
	state.settlement.takings.clear()
	var kept := {}
	state.settlement.write_into(kept)
	assert_false(kept.has("takings"), "nothing to keep before her first round")
	assert_eq(SettlementState.from_dict(kept).takings, {})
