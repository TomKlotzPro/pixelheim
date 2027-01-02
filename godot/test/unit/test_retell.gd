extends GutTest
## The last night told another way (Retell). First of all, whatever is played of it and
## wherever it is left, the hero's own game is as it was, in hand and on the disk, but
## for the picture of a way told to its end; then who hears of it, what each way starts
## from, and what is lent to whoever never had it.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const DIR := "user://test_retell"
## How far into the evening it is left.
const LEFT: Array[String] = ["start", "middle", "end"]


func after_each() -> void:
	Text.apply("en")
	_wipe()


func _wipe() -> void:
	if DirAccess.dir_exists_absolute(DIR):
		for file in DirAccess.get_files_at(DIR):
			DirAccess.remove_absolute("%s/%s" % [DIR, file])
		DirAccess.remove_absolute(DIR)


## A hero past the story, in slot 1 of a throwaway folder: as the alpha saved one, or,
## `grown`, with all that can be had since (a castle, a crown, the five places, a guard, an
## animal, money in the bank).
func _told_hero(grown: bool) -> Node:
	var state: Node = autofree(GameStateScript.new())
	state.slots = SaveSlots.new(DIR)
	state.settings = GameSettings.new(DIR + "/settings.cfg")
	state.slot = 1
	state.apply(SaveCodec.parse_any(FileAccess.get_file_as_string("res://test/fixtures/alpha/king.save")))
	if grown:
		var town: SettlementState = state.settlement
		town.town_tier = Town.MAX_TIER
		town.projects.assign(Town.projects_through(Town.MAX_TIER))
		town.house.merge({"owned": true, "tier": Crowning.CASTLE, "storage": {"bread": 3}, "gear": [InventoryState.create_gear("iron_sword")]}, true)
		for hire: Dictionary in Town.guard()["hires"]:
			state.mark_seen(Guard.key(hire["id"]))
		Crowning.crown(state, "king")
		town.realm["joined"] = {}
		for place: String in ["saltmere", "blackiron", "greyhold", "frostgate", "mirefen"]:
			town.realm["joined"][place] = {"day": 1, "kept": true}
		town.pets = {"own": {"hound": {"name": "Moss", "coat": "", "xp": 12, "given": {"bread": 2}}}, "with": "hound"}
		town.festival = {"until": 400, "age": 4, "won": true}
		town.investments = {"savings": {"gold": 900, "day": 2}, "tills": {"town_shop": {"gold": 40}}, "expansions": ["town_shop"]}
		town.takings = {"day": 2, "bag": 10}
		state.progression.met = {"wolf": 4}
		state.progression.felled = {"wolf": 9}
		state.world.grudges = [{"spawn": "a", "kind": "wolf", "name": "Old Tooth", "gold": 12}]
		state.hero.level = 17
	state.world.map_id = "town"
	state.world.cell = Vector2i(12, 8)
	state.world.steps = 1000.0
	state.save_now()
	return state


## The evening played as the world plays it, by the same calls, as far as `left`; and
## what a hero does on the way: fight, spend, find, get hurt.
func _play(state: Node, way: String, left: String) -> void:
	match way:
		Finale.HOLD:
			state.questing.bells_begin()
			if left != "start":
				state.progression.bells_lit.append(0)
				state.questing.bells_on()
				state.questing.bells_on()
			if left == "end":
				state.questing.bells_dawn()
				state.questing.bells_day()
		Finale.MARCH:
			Ascent.order(state)
			if left != "start":
				state.mark_seen(Ascent.GATE)
				state.questing.deliver(Ascent.MORVAX)
			if left == "end":
				Ascent.won(state)
				state.questing.bells_day()
		Finale.SIT:
			Sit.begin(state, Sit.LAMPS)
			if left != "start":
				state.mark_seen(Sit.GIVEN)
				Sit.begin(state, Sit.SUMMIT)
			if left == "end":
				state.questing.bells_dawn()
				state.questing.bells_day()
				Sit.close(state)
	state.pack.gold += 500
	state.pack.add_item("bread", 4)
	state.hero.hp = 1
	state.hero.xp += 40
	state.play_seconds += 600.0
	state.world.cell = Vector2i(40, 26)
	state.pack_changed()
	state.save_now()


## Everything that holds anything in the sections in hand, written over where it lies:
## what the two games had in common would show.
func _scribble(state: Node) -> void:
	for section: Object in [state.hero, state.pack, state.settlement, state.progression, state.world, state.post]:
		for field in section.get_property_list():
			if field["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
				_spoil(section.get(field["name"]))


func _spoil(value: Variant) -> void:
	if value is Dictionary:
		for key: Variant in value.keys():
			_spoil(value[key])
		value.clear()
	elif value is Array:
		for one: Variant in value:
			_spoil(one)
		value.clear()


func _bytes() -> String:
	return FileAccess.get_file_as_string(DIR + "/slot_1.save")


func _put(text: String) -> void:
	var file := FileAccess.open(DIR + "/slot_1.save", FileAccess.WRITE)
	file.store_string(text)
	file.close()


func test_a_night_told_leaves_the_game_as_it_was() -> void:
	for grown: bool in [false, true]:
		for way in Finale.WAYS:
			for left in LEFT:
				var said := "%s left at its %s%s" % [way, left, ", a hero with everything" if grown else ""]
				var state := _told_hero(grown)
				var before: Dictionary = state.to_dict()
				state.tell(way)
				assert_eq(state.told, way)
				assert_eq(SaveSlots.new(DIR).read(1), SaveCodec.reread(before), said + ": written as it begins")
				var written := _bytes()
				_put("untouched")
				_play(state, way, left)
				assert_eq(state.to_dict(), before, said + ": a save made meanwhile holds the real game")
				assert_eq(SaveCodec.pasted(state.save_code())["state"], SaveCodec.pasted(SaveCodec.encode_code(before))["state"], said + ": and so does a code")
				_scribble(state)
				assert_eq(state.to_dict(), before, said + ": nothing in common with what is played")
				state._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
				state._process(GameStateScript.AUTOSAVE_SECONDS + 1.0)
				assert_eq(_bytes(), "untouched", said + ": and written no more")
				_put(written)
				Retell.close(state, left == "end")
				assert_eq(state.told, "", said)
				var after: Dictionary = state.to_dict()
				if left == "end":
					assert_eq(after["storySeen"].pop_back(), Retell.TOLD + way, said + ": its picture")
				assert_eq(after, before, said + ": back as it was")
				_wipe()
				if is_failing():
					return


## The page closed in the middle of it, or the game killed: the file is the evening by
## the shrine.
func test_a_reload_in_the_middle_wakes_by_the_shrine() -> void:
	for way in Finale.WAYS:
		var state := _told_hero(true)
		var before: Dictionary = state.to_dict()
		state.tell(way)
		_play(state, way, "middle")
		var again: Node = autofree(GameStateScript.new())
		again.slots = SaveSlots.new(DIR)
		again.settings = GameSettings.new(DIR + "/settings.cfg")
		again.boot()
		assert_eq(again.slot, 1)
		assert_eq(again.told, "", "nothing of it is told any more")
		assert_eq(again.to_dict(), before, way)
		assert_eq([again.world.map_id, again.world.cell], ["town", Vector2i(12, 8)], "by the shrine")
		_wipe()


## Written as it begins, the disk full then: it is tried again, and it is the real game
## that is written.
func test_what_couldnt_be_written_as_it_began_still_is() -> void:
	var state := _told_hero(false)
	var before: Dictionary = state.to_dict()
	state.save_failed = true
	state.tell(Finale.HOLD)
	state.save_failed = true
	_play(state, Finale.HOLD, "middle")
	state.mark_dirty()
	state.save_now()
	assert_false(state.save_failed)
	assert_eq(SaveSlots.new(DIR).read(1)["gold"], before["gold"])


## Another hero taken up from the saves, this one deleted, or the title asked for: no night
## is told any more, and nothing of it is written anywhere.
func test_another_hero_ends_it() -> void:
	var state := _told_hero(false)
	var before: Dictionary = state.to_dict()
	assert_true(state.slots.write(2, before.merged({"gold": 5}, true)))
	state.tell(Finale.MARCH)
	_play(state, Finale.MARCH, "middle")
	assert_true(state.play_slot(2))
	assert_eq(state.told, "")
	assert_eq(state.pack.gold, 5)
	assert_eq(SaveSlots.new(DIR).read(1)["gold"], before["gold"], "the first as they were")
	state.tell(Finale.MARCH)
	assert_true(state.clear_slot(2))
	assert_eq(state.told, "", "deleted from the saves in the middle of it")
	assert_true(state.standing_in)
