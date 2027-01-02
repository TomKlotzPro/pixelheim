extends GutTest
## areas: story night
## The evening nobody strikes a blow (Sit): asked of whoever read it all and of
## nobody else, kept in the ledger as it goes, and swept out of it at the end.


func _read(progression: ProgressionState) -> void:
	for letter: Dictionary in Letters.all() + [Letters.fifth_quest()]:
		progression.quests[letter["id"]] = {"progress": 1, "done": true}
	for reading: Dictionary in Letters.readings():
		progression.story_seen.append(String(reading["sceneId"]))
	for trace: Dictionary in Remembers.traces():
		progression.story_seen.append(Remembers.trace_id(trace))


func test_asked_only_of_whoever_has_read_it_all() -> void:
	var progression := ProgressionState.new()
	assert_eq(Sit.left(progression).size(), Sit.all(), "nothing read, all of it is left")
	_read(progression)
	assert_eq(Sit.left(progression), [] as Array[String])
	assert_true(Sit.may(progression))
	for piece: String in progression.story_seen.duplicate():
		progression.story_seen.erase(piece)
		assert_false(Sit.may(progression), "not without %s" % piece)
		assert_eq(Sit.left(progression), [piece] as Array[String])
		progression.story_seen.append(piece)
	progression.quests.erase("letter_morvax")
	assert_eq(Sit.left(progression), ["letter_morvax"] as Array[String])


func test_the_journal_counts_the_roads_and_never_a_letter() -> void:
	var progression := ProgressionState.new()
	_read(progression)
	progression.story_seen.append(Letters.scene_id())
	assert_eq(Sit.on_the_roads(progression), 0, "all read, nothing to count")
	progression.story_seen.erase(Remembers.trace_id(Remembers.traces()[0]))
	assert_eq(Sit.on_the_roads(progression), 1)
	for letter: Dictionary in Letters.all() + [Letters.fifth_quest()]:
		var kept: Dictionary = progression.quests[letter["id"]]
		progression.quests.erase(letter["id"])
		assert_eq(Sit.on_the_roads(progression), 0, "no count while %s is still to come" % letter["id"])
		progression.quests[letter["id"]] = kept


func test_told_to_ring_them_she_rings_them() -> void:
	var progression := ProgressionState.new()
	_read(progression)
	progression.story_seen.append(Sit.RUNG)
	assert_false(Sit.may(progression))


func test_kept_as_it_goes_and_swept_at_the_end() -> void:
	var was := GameState.progression
	GameState.progression = ProgressionState.new()
	_read(GameState.progression)
	for part in Sit.PARTS:
		Sit.begin(GameState, part)
		assert_eq(Sit.part(GameState.progression), part)
		assert_eq(GameState.progression.bells, Bells.SIT)
		var saved := {}
		GameState.progression.write_into(saved)
		assert_false(saved.has("bells"), "the evening is the ledger's, not the night's")
		assert_eq(ProgressionState.from_dict(saved).bells, Bells.SIT, "a save made in it comes back to it")
	GameState.mark_seen(Bells.collar_id())
	Sit.close(GameState)
	assert_false(Sit.on(GameState.progression))
	assert_eq(Finale.way(GameState.progression), Finale.SIT)
	assert_eq(GameState.progression.story_seen.filter(func(id: String) -> bool: return id.begins_with(Sit.MARK)), [] as Array[String])
	GameState.progression = was


func test_a_lamp_at_every_age() -> void:
	var settlers := ["saltmere_wenna", "mines_pell", "greyhold_ulla", "greyhold_teo", "frost_aske"]
	for tier in range(1, Town.MAX_TIER + 1):
		var doors := Sit.doors(settlers, tier)
		assert_between(doors.size(), 6, 7, "six or seven doors at age %d" % tier)
		assert_ne(Sit.holder(settlers, tier), {}, "somebody holds the clapper at age %d" % tier)
		var ids := Sit.folk(settlers, tier).map(func(npc: Dictionary) -> String: return npc["id"])
		for id: String in ids:
			assert_eq(ids.count(id), 1, "%s stands in one place at age %d" % [id, tier])
		var town := MapData.load_tiered("town", Town.projects_through(tier), 1)
		for npc in Sit.folk(settlers, tier):
			assert_true(town.is_walkable(Vector2i(npc["x"], npc["y"])), "%s has room to stand at age %d" % [npc["id"], tier])
	assert_eq(Sit.doc()["rivets"].size(), 5)


func test_each_has_a_place_on_the_square_as_he_comes_home() -> void:
	var settlers := ["saltmere_wenna", "mines_pell", "greyhold_ulla", "greyhold_teo", "frost_aske"]
	for tier in range(1, Town.MAX_TIER + 1):
		var town := MapData.load_tiered("town", Town.projects_through(tier), 1)
		var taken := {}
		for npc in Sit.folk(settlers, tier, false, true):
			var at := Vector2i(npc["x"], npc["y"])
			assert_true(town.is_walkable(at), "%s has room on the square at age %d" % [npc["id"], tier])
			assert_false(taken.has(at), "%s stands alone at age %d" % [npc["id"], tier])
			assert_false(npc.has("hours"), "%s is out whatever the hour" % npc["id"])
			taken[at] = true
		assert_true(Sit.doc()["home"]["down"].has(Sit.holder(settlers, tier)["who"]), "the clapper is put down by name")


func test_the_clock_only_goes_on() -> void:
	for evening: float in [0.0, 700.0, 1100.0, 5000.0]:
		var steps := evening
		for part in Sit.PARTS:
			var next := Sit.hour(part, steps)
			assert_gte(next, steps, "%s begins no sooner than the part before it" % part)
			steps = next
		assert_lt(steps - evening, float(DayNight.DAY_CYCLE_STEPS) * 1.5, "one night, no more")


## The kings' steps behind the forge, and who is at the top of them.
func test_any_day_afterwards_the_top_is_anybodys() -> void:
	var was := GameState.progression
	GameState.progression = ProgressionState.new()
	var told := GameState.progression.story_seen
	var steps := {"map": Ascent.SUMMIT, "barred": Ascent.SUMMIT}
	assert_true(Ways.barred(steps, GameState.progression, SettlementState.new()), "not before his night")
	assert_ne(Ways.barred_line(steps), Relics.barred_line(), "and the steps have their own word for it")
	assert_false(SitAgain.may())
	told.append(Bells.collar_id())
	assert_false(Ways.barred(steps, GameState.progression, SettlementState.new()))
	assert_true(SitAgain.may())
	assert_false(SitAgain.there(GameState.progression), "nobody there until Morvax has his answer")
	told.append("ending_home")
	assert_true(SitAgain.there(GameState.progression))
	told.append(Finale.LEASH)
	assert_false(SitAgain.there(GameState.progression), "held by the tower, he isn't up there")
	GameState.progression.bells = Bells.SIT
	assert_false(SitAgain.may(), "the night itself has the top to itself")
	GameState.progression = was


func test_he_flies_home_over_the_country() -> void:
	var land := Rect2(Vector2.ZERO, Vector2(MapData.load_by_id("overworld").size))
	for at in SitRide.SHORT:
		assert_true(land.has_point(at), "%s is over the country" % at)
