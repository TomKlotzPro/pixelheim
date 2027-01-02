extends GutTest
## areas: travel save
## What an animal learns in Hortense's meadow (Drill): a share of its level by how
## well it went, never past the hero's, three times a day, kept in the save.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var town: SettlementState
var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	town = state.settlement
	town.pets = {"own": {"dog": {"name": "Biscuit", "coat": "fawn", "xp": 0}, "cat": {"name": "Soot", "coat": "grey", "xp": 0}}, "beside": "dog"}


## One whole exercise of `passes`, `well` of them good.
func _exercise(level: int, well: int, passes: int) -> int:
	var whole := Drill.worth(Pets.level(town, "dog"), level)
	var out := 0
	for i in passes:
		out += Drill.teach(town, "dog", Drill.of_pass(whole, passes, i < well), level)
	return out


func test_a_clean_exercise_is_half_a_level_and_a_whole_one_far_behind_the_hero() -> void:
	var first := HeroState.xp_to_next_for(1)
	assert_almost_eq(_exercise(4, 4, 4), first / 2, 2, "half of its level beside a hero three levels up")
	town.pets["own"]["dog"]["xp"] = 0
	assert_almost_eq(_exercise(12, 4, 4), first, 2, "a whole one, eleven levels behind")
	town.pets["own"]["dog"]["xp"] = 0
	assert_almost_eq(_exercise(12, 2, 4), roundi(first * 2.0 / 3.0), 3, "two thirds of it, half the passes gone wrong")
	town.pets["own"]["dog"]["xp"] = 0
	assert_almost_eq(_exercise(12, 0, 4), roundi(first / 3.0), 3, "a third, every pass gone wrong")
	assert_eq(int(town.pets["own"]["cat"]["xp"]), 0, "the one at home learns nothing of it")


func test_never_past_the_heros_own_level() -> void:
	for level: int in [2, 7, 20]:
		town.pets["own"]["dog"]["xp"] = 0
		for i in 400:
			_exercise(level, 4, 4)
		assert_eq(Pets.level(town, "dog"), level, "however long it is drilled")
		assert_eq(Drill.refuses(town, "dog", level, 1), Drill.KNOWS)
		assert_eq(Drill.worth(level, level), 0)


func test_three_a_day_then_it_has_had_enough_until_morning() -> void:
	for i in Drill.A_DAY:
		assert_eq(Drill.refuses(town, "dog", 9, 5), "", "the %dth of the day" % (i + 1))
		Drill.begin(town, "dog", 5)
	assert_eq(Drill.refuses(town, "dog", 9, 5), Drill.TIRED)
	assert_eq(Drill.refuses(town, "cat", 9, 5), "", "each has its own three")
	assert_eq(Drill.refuses(town, "dog", 9, 6), "", "fresh in the morning")


func test_what_it_did_today_is_kept_in_the_save() -> void:
	Drill.begin(town, "dog", 5)
	Drill.begin(town, "dog", 5)
	var after: Node = autofree(GameStateScript.new())
	after.apply(SaveCodec.normalize(SaveCodec.reread(state.to_dict())))
	assert_eq(Drill.done(after.settlement, "dog", 5), 2)
	assert_eq(Drill.done(after.settlement, "cat", 5), 0, "one that never went has done nothing")


func test_she_speaks_of_it_to_whoever_an_animal_walks_with() -> void:
	var her := Npcs.by_id("hortense", [])
	var met := Npcs.beat_met.bind(state.progression, town, state.post)
	assert_eq(Npcs.once_line(her, state.progression.story_seen, met), {}, "nobody beside them")
	town.pets["with"] = "dog"
	var said := Npcs.once_line(her, state.progression.story_seen, met)
	assert_string_contains(said["line"], "meadow")
	state.mark_seen(Npcs.said_id(said["id"]))
	assert_eq(Npcs.once_line(her, state.progression.story_seen, met), {}, "once")
