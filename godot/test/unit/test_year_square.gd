extends GutTest
## What the year sets out (YearSquare): every piece stands where it is placed
## at every age, on a feast as on another day, nobody of the village on it; and
## nothing of it is there in a run held to the plain season, in the Ashes, nor
## on the realm's own days.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const TownYards := preload("res://test/unit/test_yards.gd")


func before_each() -> void:
	Seasons.held = ""


func after_each() -> void:
	Seasons.held = Seasons.PLAIN


func _state(age: int) -> GameStateScript:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.settlement.town_tier = age
	state.settlement.projects.assign(Town.projects_through(age))
	state.progression.prologue = Prologue.DONE
	return state


func test_every_piece_stands_and_nobody_stands_on_it() -> void:
	for age in range(1, Town.MAX_TIER + 1):
		var state := _state(age)
		for day: int in [2, 4, 11, 16, 18, 23, 25]:
			var said := "age %d, day %d" % [age, day]
			var pieces := YearSquare.pieces("town", state.progression, state.settlement, day)
			assert_gt(pieces.size(), 0, "%s: something is out" % said)
			var town: Dictionary = TownYards._town(age)
			var laid: Dictionary = Hamlet.plan(town["map"], town["kept"], town["grown"] + pieces)
			var on: Array = laid["pieces"].map(func(piece: Dictionary) -> Variant: return [piece.get("art"), piece["cell"]])
			assert_eq(pieces.filter(func(piece: Dictionary) -> bool: return [piece["art"], piece["cell"]] not in on), [], said + ": every piece laid")
			# But on their seat, or round what stands in the ring.
			for npc: Dictionary in Folk.on("town", state.progression, state.settlement, state.post, false, day):
				if not (npc.has("seat") or npc.has("ring")):
					assert_does_not_have(laid["blocks"], Vector2i(int(npc["x"]), int(npc["y"])), "%s: %s stands clear" % [said, npc["id"]])


func test_a_feast_is_the_fourth_day_and_makes_way() -> void:
	var state := _state(2)
	var feast := func(day: int) -> String: return Almanac.feast(state.progression, state.settlement, day)
	assert_eq([3, 4, 11, 18, 25, 26].map(feast), ["", "spring", "summer", "autumn", "winter", ""])
	assert_eq(Almanac.mayor_word(state.progression, state.settlement, 17), Almanac.data()["seasons"]["autumn"]["feast"]["eve"])
	assert_eq(Almanac.notice(state.progression, state.settlement, 18)["title"], "The harvest supper")
	state.settlement.festival["until"] = 5 * DayNight.DAY_CYCLE_STEPS
	assert_eq(feast.call(4), "", "the festival has the square")
	state.settlement.festival.clear()
	state.settlement.house[FourGifts.EVENING] = 4
	assert_eq(feast.call(4), "", "everybody is at the castle")
	state.settlement.house.erase(FourGifts.EVENING)
	assert_eq(_feast_of(0, 4), "", "not in the Ashes")
	state.progression.bells = Bells.LANTERNS
	assert_eq(feast.call(18), "", "nor on the Night of Bells")
	Seasons.held = Seasons.PLAIN
	assert_eq(YearSquare.pieces("town", _state(2).progression, _state(2).settlement, 4), [] as Array[Dictionary], "a run held plain is the run it was")


func _feast_of(age: int, day: int) -> String:
	var state := _state(age)
	return Almanac.feast(state.progression, state.settlement, day)
