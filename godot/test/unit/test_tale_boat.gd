extends GutTest
## areas: travel story
## The rules of the boat's tale: whose she is and what of her is there at each beat
## (TaleBoat); the mast that goes round with Hob, over who ducks and into who doesn't
## (MastWalk); and the first lesson, a step at a time (SailLesson).

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: GameStateScript


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior", false)


func test_she_is_theirs_once_told_or_once_she_has_put_them_ashore() -> void:
	assert_false(TaleBoat.lies(state) or TaleBoat.owned(state))
	state.progression.hunted.append("tidecaller")
	assert_true(TaleBoat.lies(state), "there for Brin to speak of")
	assert_false(TaleBoat.owned(state) or TaleBoat.boards(state) or TaleBoat.rigged(state))
	state.mark_seen(Offing.landed_mark("gulls"))
	assert_true(TaleBoat.owned(state) and TaleBoat.boards(state) and TaleBoat.rigged(state), "a boat already sailed is kept")


func test_her_mast_and_her_patch_come_with_the_beats() -> void:
	Tales.choose(TaleBoat.ID, "ask", "yes", state)
	assert_true(TaleBoat.boards(state) and not TaleBoat.rigged(state), "sat in, bare")
	Tales.go_on(TaleBoat.ID, state)
	assert_false(TaleBoat.boards(state))
	Tales.choose(TaleBoat.ID, "sail", "check", state)
	assert_eq(TaleBoat.patch(state), "check")
	assert_false(TaleBoat.rigged(state), "not before the mast is down")
	Tales.go_on(TaleBoat.ID, state)
	assert_true(TaleBoat.rigged(state) and not TaleBoat.boards(state), "and nobody to teach them yet")
	for _beat in 3:
		Tales.go_on(TaleBoat.ID, state)
	assert_true(TaleBoat.owned(state))
	for cloth in TaleBoat.PATCHES.slice(1):
		assert_true(ResourceLoader.exists("res://assets/world/boat/patch_%s.png" % cloth), cloth)


## Down to the jetty, the hero beside him: {bonks, ducked, greeted}.
func _down(hushed: bool, ducking: bool) -> MastWalk:
	var walk := MastWalk.new()
	for x: int in [600, 500]:
		walk.stands(Vector2(x, 250))
	walk.stands(Vector2(384, 252), true)
	for i in walk.folk.size():
		if hushed:
			walk.hush(i)
	for _tick in 4000:
		if walk.step == "there":
			break
		walk.tick(0.05, walk.at() + Vector2(0, 26), ducking)
	assert_eq(walk.step, "there", "he gets there whatever is done")
	return walk


func test_whoever_is_hushed_says_nothing_and_the_mast_stays_where_it_is() -> void:
	var walk := _down(true, false)
	assert_eq([walk.greeted, walk.bonks], [1, 2], "but for the one nobody can hush: there, and back")


func test_it_goes_into_who_stands_and_over_who_ducks() -> void:
	assert_eq(_down(false, false).bonks, 6, "twice a good morning")
	var walk := _down(false, true)
	assert_eq([walk.bonks, walk.ducked], [0, 6])


func test_nobody_takes_rook_for_hob() -> void:
	assert_true(MastScene.rook_carries(), "Hob hasn't come home")
	for who: Dictionary in MastScene._greets():
		assert_false("Hob" in who["call"] or "Dad" in who["answer"] or who["who"] == "saltmere_rook", who["who"])
	for how: String in ["none", "some", "quiet", "all"]:
		assert_eq("%d" in MastScene.words()["rook_told"][how], "%d" in MastScene.words()[how][0], how)


func test_he_waits_for_a_hero_left_behind() -> void:
	var walk := MastWalk.new()
	for _tick in 100:
		walk.tick(0.05, walk.at() + Vector2(400, 0), false)
	assert_eq([walk.step, walk.along], ["waits", 0.0])


func test_the_lesson_takes_each_step_in_its_turn() -> void:
	var lesson := SailLesson.new()
	for _tick in 40:
		lesson.tick(0.05, 0.0, 200.0, true, false)
	assert_eq(lesson.now(), "out", "nothing to run on before the wind, in the bay")
	for _tick in 40:
		lesson.tick(0.05, PI, 150.0, true)
	assert_eq(lesson.now(), "with", "against the wind first teaches nothing")
	for each: Array in [[0.0, 200.0, false, "against"], [PI, 120.0, false, "full"], [0.0, 190.0, true, "round"]]:
		for _tick in 23:
			lesson.tick(0.05, each[0], each[1], each[2])
		assert_eq(lesson.now(), each[3])
	for tick in 80:
		lesson.tick(0.05, tick * 0.1, 100.0, false)
	assert_eq(lesson.now(), "home")


func test_three_times_round_the_bell_is_counted_either_way_about() -> void:
	for way: float in [1.0, -1.0]:
		var race := BellRound.new()
		for tick in 400:
			race.tick(0.1, BellRound.BELL + Vector2.from_angle(way * tick * 0.05) * 60.0)
		assert_eq(race.laps, 3)
	var idle := BellRound.new()
	for tick in 400:
		idle.tick(0.1, BellRound.BELL + Vector2(60.0 * sin(tick * 0.1), 60.0))
	assert_eq(idle.laps, 0, "to and fro beside it is no lap")
