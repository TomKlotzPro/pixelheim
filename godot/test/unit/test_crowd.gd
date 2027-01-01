extends GutTest
## The town's nameless folk (Crowd, assets/data/crowd.json): more of them with
## each age, by the hour and the day, at things that are there; every stall is
## kept by day and under its sheet at night; the dance goes round the fire and
## waits for the hero. test_square keeps them apart and off the ways.


## The crowd of a town whose market's two stalls are up, as the Hamlet builds them.
func _there(map_id: String, age: int, hour: float, market := false, festival := false) -> Array:
	return Crowd.among([], map_id, age, ["market_stalls"], market, festival).filter(func(npc: Dictionary) -> bool: return Crowd.about(npc, roundi(hour * 60.0)))


func test_the_town_fills_with_its_ages_and_empties_with_the_night() -> void:
	assert_eq(_there("town", 0, 12.0), [], "nobody new in the ruins")
	var before := 0
	for age in range(1, Town.MAX_TIER + 1):
		var noon := _there("town", age, 12.0).size()
		assert_gt(noon, before, "age %d: more at noon than the age before" % age)
		before = noon
		assert_lt(_there("town", age, 6.2).size(), noon, "age %d: fewer early" % age)
		assert_eq(_there("town", age, 22.0), [], "age %d: nobody at night" % age)
		assert_gte(_there("town", age, 20.0, false, true).size(), 7, "age %d: the festival after dark" % age)
		assert_between(_there("town_inn", age, 20.5).size(), 3, 7, "age %d: the inn of an evening" % age)
		assert_lte(_there("town_inn", age, 0.2).size(), 1, "age %d: the last of them past midnight" % age)
		assert_eq(_there("town_inn", age, 12.0), [], "age %d: the inn at noon" % age)


func test_the_market_stalls_bring_their_keepers() -> void:
	var kept := func(done: Array) -> Array: return Crowd.among([], "town", 1, done, false, false).filter(func(npc: Dictionary) -> bool: return npc.has("keeps"))
	assert_eq([kept.call([]).size(), kept.call(["market_stalls"]).size()], [0, 2])


## Those who come to look at what a shop's wing has in: one of a day, two of a
## market day, past its posts, on open floor, and nobody before it is built.
func test_a_grown_shop_has_its_customers() -> void:
	for id: String in ["town_shop", "town_smith", "town_alchemist"]:
		var map := MapData.load_tiered(id, [id], 1)
		var blocked: Array = RoomArt.plan(id + map.variant, map.grid)["blocked"]
		for market: bool in [false, true]:
			assert_eq(Crowd.among([], id, 1, [], market, false), [], "%s as it was" % id)
			var come := Crowd.among([], id, 1, [id], market, false)
			assert_between(come.size(), 1, 2 if market else 1, "%s, market %s" % [id, market])
			for npc: Dictionary in come:
				var at := Vector2i(int(npc["x"]), int(npc["y"]))
				assert_true(at.x > 18 and map.is_walkable(at) and not at in blocked, "%s at %s" % [npc["id"], at])


func test_hours_pass_midnight() -> void:
	var late := {"hours": [18, 2]}
	assert_eq([17, 18, 23, 1, 2].map(func(hour: int) -> bool: return Crowd.about(late, hour * 60)), [false, true, true, true, false])


func test_each_is_drawn_and_can_do_what_they_are_there_for() -> void:
	for row: Dictionary in Crowd.rows():
		var said := "%s, %s" % [row["id"], row["mapId"]]
		if row.has("who"):
			assert_true(Npcs.by_id(row["who"], [])["sprite"] != "", said)
			continue
		assert_true(Figures.drawn(row["sprite"]), "%s: drawn" % said)
		assert_false(String(row["line"]).is_empty(), "%s: a word for the hero" % said)
		var frames := Figures.frames(Figures.villager(row["sprite"]))
		assert_true(frames.has_animation("%s_%s" % ["glad" if row["pose"] == "dance" else row["pose"], row["face"]]), "%s: a drawing of %s, %s" % [said, row["pose"], row["face"]])


func test_every_stall_of_the_town_is_kept_by_day_and_sheeted_at_night() -> void:
	for age in range(1, Town.MAX_TIER + 1):
		var stands := Yards.MARKET.filter(func(piece: Dictionary) -> bool: return WorldArt.has("things", String(piece["art"]) + "_shut") and int(piece["age"]) <= age and int(piece.get("until", Town.MAX_TIER)) >= age).map(func(piece: Dictionary) -> String: return piece["art"])
		# And the two of the town's works, in the Hamlet already.
		stands.append_array(["stall_greens", "stall_fish"])
		for market: bool in [false, true]:
			var kept := _there("town", age, 12.0, market).filter(func(npc: Dictionary) -> bool: return npc.has("keeps")).map(func(npc: Dictionary) -> String: return npc["keeps"])
			for art: String in stands:
				# The draper and the baker lend the visitors their pitches.
				if market and art in ["stall_cloth", "stall_bread", "stall_empty"]:
					assert_does_not_have(kept, art, "age %d: %s home on market day" % [age, art])
					continue
				assert_has(kept, art, "age %d%s: %s kept at noon" % [age, ", market day" if market else "", art])
	var still := WorldArt.sprite("things", "stall_fish")
	still.set_meta(Crowd.STALLS, "stall_fish")
	still.add_to_group(Crowd.STALLS)
	add_child_autofree(still)
	var seen := func(_at: Vector2) -> bool: return true
	var unseen := func(_at: Vector2) -> bool: return false
	Crowd.sheet(get_tree(), [], false, seen)
	assert_eq(still.texture, WorldArt.texture("things", "stall_fish_shut"), "drawn at night: under its sheet")
	Crowd.sheet(get_tree(), ["stall_fish"], false, seen)
	assert_eq(still.texture, WorldArt.texture("things", "stall_fish_shut"), "never opened in sight")
	Crowd.sheet(get_tree(), ["stall_fish"], false, unseen)
	assert_eq(still.texture, WorldArt.texture("things", "stall_fish"), "but out of it")


func test_the_dance_goes_round_the_fire_and_waits_for_the_hero() -> void:
	var before := Crowd.danced()
	Crowd.dance(1.0, Crowd.ring_at(0, before))
	assert_eq(Crowd.danced(), before, "the hero in the way")
	Crowd.dance(1.0, Vector2.ZERO)
	assert_gt(Crowd.danced(), before, "and clear of it")
	GameState.settings.reduce_motion = true
	before = Crowd.danced()
	Crowd.dance(1.0, Vector2.ZERO)
	assert_eq(Crowd.danced(), before, "still with Reduce motion")
	GameState.settings.reduce_motion = false
	# Two of the four turn once round themselves, ending on the fire as the rest.
	var turned := range(Crowd.DANCERS).filter(func(n: int) -> bool: return [0.7, 0.75, 0.83, 0.9].map(func(at: float) -> String: return Crowd.ring_face(n, at)).any(func(face: String) -> bool: return face != Crowd.ring_face(n, 0.99)))
	assert_eq(turned.size(), 2, "two turn at a time")
	for beat in 8:
		for n in Crowd.DANCERS:
			assert_gt(absf(Crowd.ring_at(n, beat).x - Crowd.RING.x), 10.0, "none rests right before the fire")
	for beat in 32:
		for n in Crowd.DANCERS:
			assert_gt(Crowd.ring_at(n, beat / 4.0).distance_to(Crowd.ring_at((n + 1) % Crowd.DANCERS, beat / 4.0)), 16.0, "no two on one spot")
