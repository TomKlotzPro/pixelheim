extends GutTest
## Greyhold's garrison (Garrison, GarrisonPosts): the seven of the captain's
## register, that each can be told by his remark, and that no wrong name can
## lock the way.

const GameStateScript := preload("res://scripts/state/game_state.gd")


func _progression(seen := [], hunted := []) -> ProgressionState:
	var out := ProgressionState.new()
	out.story_seen.assign(seen)
	out.hunted.assign(hunted)
	return out


func test_each_of_the_seven_is_told_by_one_thing_of_his_own() -> void:
	var men := Garrison.soldiers()
	assert_eq(men.size(), 7)
	for key: String in ["id", "name", "called", "remark", "says", "present", "other", "of", "left"]:
		var told := {}
		for one: Dictionary in men:
			assert_ne(String(one[key]), "", "%s has no %s" % [one["id"], key])
			told[one[key]] = true
		assert_eq(told.size(), 7, "two of the seven share a %s" % key)
	# No two names easy to confuse: none begins as another does.
	assert_eq(men.reduce(func(first: Dictionary, one: Dictionary) -> Dictionary: return first.merged({String(one["called"])[0]: true}), {}).size(), 7)
	for one: Dictionary in men:
		assert_true(String(one["name"]).ends_with(String(one["called"])))
		assert_true(WorldArt.has(GarrisonPosts.FAMILY, one["id"]) and WorldArt.has(GarrisonPosts.FAMILY, one["id"] + "_left"), "%s is drawn, and his thing" % one["id"])
		assert_eq(int(WorldArt.about(GarrisonPosts.FAMILY, one["id"])["frames"]), GarrisonPosts.BARE + 1)
		assert_true(ResourceLoader.exists("res://assets/ui/book/register/%s.png" % one["id"]))


func test_the_posts_stand_on_open_ground_off_every_way() -> void:
	for map_id: String in ["cellars", "cellars_crypt"]:
		var map := MapData.load_by_id(map_id)
		var kept := {}
		for one: Dictionary in Garrison.soldiers(map_id):
			var cell := Vector2i(int(one["x"]), int(one["y"]))
			assert_true(map.is_walkable(cell), "%s stands on the floor" % one["id"])
			kept[cell] = true
			for spawn: Dictionary in Bestiary.spawns_on(map_id):
				assert_gt(cell.distance_to(Vector2i(int(spawn["x"]), int(spawn["y"]))), 3.9, "%s has room from %s" % [one["id"], spawn["id"]])
		# With the posts kept, every open cell is reached that was.
		var before := _reached(map, {})
		var after := _reached(map, kept)
		assert_eq(after, before - kept.size(), "a post shuts a way on %s" % map_id)


func _reached(map: MapData, kept: Dictionary) -> int:
	var seen := {map.spawn: true}
	var next: Array[Vector2i] = [map.spawn]
	while not next.is_empty():
		var here: Vector2i = next.pop_back()
		for step: Vector2i in BlackIce.WAYS:
			var beside := here + step
			if not seen.has(beside) and map.is_walkable(beside) and not kept.has(beside):
				seen[beside] = true
				next.append(beside)
	return seen.size()


func test_each_told_stays_told_and_the_last_ends_the_watch() -> void:
	var progression := _progression()
	var men := Garrison.soldiers()
	for i in men.size():
		assert_eq(Garrison.count(progression), i)
		assert_false(Garrison.over(progression))
		progression.story_seen.append(Garrison.LEDGER + String(men[i]["id"]))
	assert_true(Garrison.over(progression))


## Sent to his rest, each teaches what felling him would have, once.
func test_a_name_teaches_as_a_fight_does() -> void:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.new_game("Wren", "warrior")
	var id := String(Garrison.soldiers()[0]["id"])
	assert_gt(Garrison.taught(1), 0)
	assert_eq(state.questing.relieve(id), Garrison.taught(1))
	assert_eq(state.questing.relieve(id), 0, "told once")


func test_the_journal_leads_to_whoever_still_stands() -> void:
	var step := MainQuest.step("garrison")
	var lead := Bearing.of_step(step, _progression(), SettlementState.new(), {})
	assert_eq([lead["map_id"], lead["cell"], lead["progress"]], ["cellars", Vector2i(3, 23), "0/7"])
	# The first floor's three told: down to the crypt, not back to an empty post.
	lead = Bearing.of_step(step, _progression(["relieved:dunn", "relieved:cobb", "relieved:hask"]), SettlementState.new(), {})
	assert_eq([lead["map_id"], lead["cell"], lead["progress"]], ["cellars_crypt", Vector2i(5, 5), "3/7"])


func test_a_wrong_name_changes_nothing_and_always_answers() -> void:
	for one: Dictionary in Garrison.soldiers():
		for other: Dictionary in Garrison.soldiers():
			if one != other:
				var said := Garrison.shrug(one["id"], other["id"])
				assert_true(said.begins_with(String(one["other"])) and said.ends_with(String(other["of"])))
	# Whoever is still at his post can be called, whatever was called before:
	# the ledger holds right names alone.
	var progression := _progression(["relieved:dunn"])
	assert_eq(Garrison.count(progression, "cellars"), 1)
	assert_false(Garrison.over(progression, "cellars"))


func test_an_old_save_that_beat_the_captain_finds_the_watch_over() -> void:
	var progression := _progression([], ["hollow_captain"])
	assert_true(Garrison.over(progression) and Garrison.over(progression, "cellars") and Garrison.over(progression, "cellars_crypt"))
	assert_false(Garrison.owes_register(progression, {}))
	# And the story's step with it, or its chapter would never be done.
	assert_true(MainQuest.is_met(MainQuest.step("garrison"), progression, SettlementState.new()))


func test_the_captain_calls_in_vain_and_signs_once_all_are_told() -> void:
	var none := _progression()
	var all := _progression(Garrison.soldiers().map(func(one: Dictionary) -> String: return Garrison.LEDGER + String(one["id"])))
	assert_false(Garrison.unanswered("hollow_captain", none))
	assert_true(Garrison.unanswered("hollow_captain", all))
	assert_false(Garrison.unanswered("greymaw", all), "nobody else's call")
	var said := ["he staggers", "stand down", "my watch is over"]
	assert_eq(Garrison.signed("hollow_captain", said, none), [said[0]] + Garrison.doc()["unwritten"], "nobody has written him a line yet")
	for progression: ProgressionState in [none, all]:
		progression.quests["letter_hale"] = {"progress": 1, "done": true}
	assert_eq(Garrison.signed("hollow_captain", said, none), said)
	assert_eq(Garrison.signed("hollow_captain", said, all), [said[0], Garrison.doc()["signs"], said[1], said[2]])
	assert_eq(said.size(), 3, "his own words are left as they were")


func test_the_keep_has_a_window_and_the_hall_a_light_for_each() -> void:
	assert_eq(GarrisonLayer.windows().size(), Garrison.soldiers().size())
	assert_eq(Garrison.doc()["lights"].size(), Garrison.soldiers().size())


func test_the_register_comes_with_the_order_book() -> void:
	assert_false(Garrison.owes_register(_progression(), {}))
	assert_true(Garrison.owes_register(_progression(["hale_order_book"]), {}))
	assert_false(Garrison.owes_register(_progression(["hale_order_book"]), {"greyhold_register": 1}))
	assert_eq(int(Catalog.item("greyhold_register")["weight"]), 0)


func test_guards_come_from_round_the_corner() -> void:
	var map := MapData.load_by_id("cellars")
	for one: Dictionary in Garrison.soldiers("cellars"):
		var at := MapView.center(Vector2i(int(one["x"]), int(one["y"])))
		var from := GarrisonPosts.round_the_corner(map, at, at + Vector2(0, 20), 2)
		assert_eq(from.size(), 2)
		for cell in from:
			assert_true(map.is_walkable(cell))
			assert_false(Packs.walks_straight(map, Packs.middle(cell), at + Vector2(0, 20)), "%s's guards come from out of sight" % one["id"])


func test_the_hero_backs_off_one_they_would_hide() -> void:
	assert_true(GarrisonPosts._hidden(Vector2(3, 14)), "under him, close: he would go unseen")
	assert_false(GarrisonPosts._hidden(Vector2(3, GarrisonPosts.ROOM)), "far enough under him")
	assert_false(GarrisonPosts._hidden(Vector2(16, 4)), "beside him")
	assert_false(GarrisonPosts._hidden(Vector2(0, -12)), "behind him")
