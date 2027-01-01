extends GutTest
## areas: story town night
## « Ten Past Nine » (tale_lamp.json, features/tale_lamp): who goes by on which
## night, when one may hide, the snuffer's way to the flame, and Tilly after it.

const GameStateScript := preload("res://scripts/state/game_state.gd")
var state: GameStateScript


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.progression.prologue = Prologue.DONE
	state.settlement.town_tier = 4


func _at(hour: float) -> void:
	state.world.steps = 3 * DayNight.DAY_CYCLE_STEPS + hour * 60.0 - DayNight.MORNING_MINUTE


func test_every_sight_walks_open_ground_and_is_gone_in_time() -> void:
	var map := MapData.load_by_id("town")
	for sight: Dictionary in Tales.by_id("lamp")["sights"]:
		var takes := 0.0
		for i in (sight["way"] as Array).size():
			var stop: Array = sight["way"][i]
			assert_true(map.is_walkable(Vector2i(int(stop[0]), int(stop[1]))), "%s on %s" % [sight["id"], stop])
			takes += float(stop[2]) if stop.size() > 2 else 0.0
			if i > 0:
				takes += Vector2(stop[0] - sight["way"][i - 1][0], stop[1] - sight["way"][i - 1][1]).length() * 16.0 / float(sight["pace"])
		assert_lt(takes, 32.0, "%s doesn't linger" % sight["id"])
		for look: String in sight["look"]:
			assert_true(Figures.drawn(look), look)


func test_the_first_night_has_its_own_and_the_next_ones_what_is_left() -> void:
	var all: Array = Tales.by_id("lamp")["sights"]
	var first := LampWatch.tonight(true, 3, []).map(func(sight: Dictionary) -> String: return sight["id"])
	assert_eq(first, all.filter(func(sight: Dictionary) -> bool: return sight.get("first", false)).map(func(sight: Dictionary) -> String: return sight["id"]))
	var seen: Array = first.duplicate()
	for night in 4:
		for sight in LampWatch.tonight(false, 4 + night, seen):
			assert_lt(float(sight["from"]), LampWatch.LENGTH - 10.0)
			if sight["id"] not in seen:
				seen.append(sight["id"])
	assert_eq(seen.size(), all.size(), "a few nights show the whole street")


func test_one_hides_from_dusk_until_it_is_too_late() -> void:
	_at(20.5)
	assert_false(TaleLamp.hides(state), "nothing to hide for yet")
	Tales.go_on("lamp", state, "watch")
	assert_true(TaleLamp.hides(state))
	_at(17.0)
	assert_false(TaleLamp.hides(state))
	_at(21.5)
	assert_false(TaleLamp.hides(state))
	assert_true(TaleLamp.too_late(state))
	state.progression.bells = Bells.LANTERNS
	assert_false(TaleLamp.nightly(state), "never on the Night of Bells")


func test_tilly_is_home_for_supper_once_it_is_told() -> void:
	var folk := Npcs.townsfolk().filter(func(npc: Dictionary) -> bool: return npc["id"] in ["tilly", "perrine"])
	assert_eq(TaleLamp.placed(folk, state), folk, "as ever before")
	while not Tales.told("lamp", state):
		Tales.go_on("lamp", state)
	for npc: Dictionary in TaleLamp.placed(folk, state):
		if npc["id"] == "tilly":
			assert_eq(float(npc["hours"][1]), TaleLamp.HOME_BY)
			assert_true(Figures.drawn(npc["sprite"]), npc["sprite"])
			assert_eq(Faces.of(npc["sprite"]), Faces.of("tilly"), "the same face over the coat")
	assert_eq(float(Npcs.by_id("tilly", [])["hours"][1]), 23.5, "the table itself is left alone")


func test_the_snuffer_comes_down_on_the_flame_and_waits_to_be_seen() -> void:
	var snuffer: Snuffer = autofree(Snuffer.new(Vector2.ZERO, Vector2(0, 130)))
	var looked := [false]
	snuffer.waits = func() -> bool: return not looked[0]
	watch_signals(snuffer)
	for i in 300:
		snuffer.advance(0.05)
	assert_signal_emitted(snuffer, "out")
	assert_signal_not_emitted(snuffer, "gone")
	assert_lt(snuffer.tip().distance_to(snuffer.glass), 4.0, "the bell is on the glass")
	looked[0] = true
	for i in 80:
		if not snuffer.is_queued_for_deletion():
			snuffer.advance(0.05)
	assert_signal_emitted(snuffer, "gone")


## While she waits for a word of it, Tilly is under the lamp, out of whatever door the hero comes.
func test_tilly_waits_under_the_lamp_for_a_word_of_it() -> void:
	var folk := Npcs.townsfolk().filter(func(npc: Dictionary) -> bool: return npc["id"] == "tilly")
	Tales.go_on("lamp", state, "tell")
	_at(18.0)
	assert_eq(TaleLamp.placed(folk, state), folk, "not before it goes out")
	_at(21.5)
	assert_eq(Vector2i(TaleLamp.placed(folk, state)[0]["x"], TaleLamp.placed(folk, state)[0]["y"]), TaleLamp.BESIDE)
