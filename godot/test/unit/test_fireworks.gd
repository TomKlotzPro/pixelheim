extends GutTest
## Fireworks over the village (FireworkNight, Firework): no evening like
## another, dark between them, and drawn by a mesh with quads enough.


func test_an_evening_is_its_own_and_ends_in_a_willow() -> void:
	var one := FireworkNight.programme(12, "blue")
	assert_eq(one, FireworkNight.programme(12, "blue"), "the same evening is told the same way")
	assert_ne(one, FireworkNight.programme(13, "blue"))
	assert_eq([one[-1]["kind"], one[-1]["colour"]], ["willow", "gold"])
	for kind: String in Firework.KINDS:
		assert_true(one.any(func(shot: Dictionary) -> bool: return shot["kind"] == kind), kind)


func test_the_flag_has_its_colours_in_it() -> void:
	for cloth: Dictionary in Realm.birth()["cloths"]:
		assert_true(Firework.TONES.has(cloth["id"]), cloth["id"])
		assert_true(FireworkNight.programme(3, cloth["id"]).any(func(shot: Dictionary) -> bool: return shot["colour"] == cloth["id"]), cloth["id"])


func test_they_are_lit_in_their_turn_with_the_dark_between() -> void:
	for day in 30:
		var shots := FireworkNight.programme(day, "green")
		for i in range(1, shots.size()):
			assert_true(shots[i]["at"] > shots[i - 1]["at"], "day %d, the %dth" % [day, i])
		assert_between(FireworkNight.lasts(shots), 45.0, 90.0)


func test_every_kind_has_its_quads() -> void:
	for kind: String in Firework.KINDS:
		assert_true(Firework.KINDS[kind]["sparks"] * Firework.KINDS[kind]["tail"] <= Firework.QUADS, kind)
	assert_almost_eq(Firework.RISES, float(_said("RISES")), 0.001, "as long going up in the shader")


func test_only_after_dark() -> void:
	var at := func(hour: float) -> bool: return FireworkNight.dark((hour * 60.0 - 360.0) + (DayNight.DAY_CYCLE_STEPS if hour < 6.0 else 0))
	assert_eq([12.0, 19.0, 20.5, 23.0, 1.0, 2.5, 5.0].map(at), [false, false, true, true, true, false, false])


## What fireworks.gdshader says a constant is.
static func _said(constant: String) -> String:
	var found := RegEx.create_from_string("const float %s = ([0-9.]+);" % constant).search((preload("res://shaders/fireworks.gdshader") as Shader).code)
	return found.get_string(1)


func test_a_new_festival_keeps_nothing_of_the_last() -> void:
	var state: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	state.new_game("Robin", "warrior")
	state.holdings.start_festival(2)
	state.settlement.festival.merge({"rockets": 50.0, "laid": true})
	state.holdings.start_festival(3)
	assert_eq(state.settlement.festival["rockets"], 50.0, "the same day it is the same one")
	state.world.steps = state.settlement.festival["until"]
	state.holdings.start_festival(4)
	assert_false(state.settlement.festival.has("rockets") or state.settlement.festival.has("laid"))
