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
## `grown`, with all that can be had since: a castle, a crown, the five places, a guard, an
## animal; a boat left out at sea, isles found, glass blown; the trades' steps, a piece with
## a name, trees felled and planted; the bank's savings and its walls, orders on their way.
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
		town.investments = {"savings": {"principal": 900, "earned": 12, "at": 400}, "tills": {"town_shop": {"gold": 40, "earned": 60, "at": 500}}, "expansions": ["town_shop"]}
		town.projects.append(Town.BANK)
		town.takings = {"day": 2, "bag": 110, "mat": 286, "brought": 4}
		town.share = {"day": 2, "thanks": 30, "waits": 2}
		town.wants = {"day": 2, "heard:saltmere:trade_cheese": 1, "had:saltmere:trade_cheese": 2, "thanked:saltmere": 2}
		town.practice = {"day": 2, "times": 2}
		town.banquet = {"menu": "supper", "day": 3, "held": 2, "last": {"menu": "spring", "day": 1}}
		town.boat = {"x": 89, "y": 18, "way": 4}
		town.turtle = {"x": 49, "y": 86, "way": 6, "day": 2, "sx": 37, "sy": 26, "itches": 3, "free": true}
		town.glass = {"made": 2, "kept": [{"c": 1, "r": 12, "l": 30, "d": 0, "b": 14}], "at": {"mast": {"c": 0, "r": 20, "l": 34, "d": 10, "b": 2}}, "read": 3}
		town.tales = {"isle_letters": {"beat": "round", "day": 2, "begun": 1, "answers": {"ask": "yes"}, "kept": {"seen": 2}}}
		for trade: Dictionary in Trades.all():
			state.hero.jobs[trade["id"]] = {"level": 7, "xp": 0, "best": {"iron_sword": 3}, "finds": ["fern"], "faces": {"blackiron": 2, "day": 2}, "grip": "strength", "bath": "quick"}
		var named := InventoryState.create_gear("iron_sword", "fine")
		named["made"] = {"grade": 3, "name": "The Long Way Round"}
		state.pack.gear.append(named)
		state.pack.equipped["weapon"] = named["uid"]
		state.world.timber = {"deep_islet": {"way": "n", "at": 300, "grade": 2, "planted": 1, "over": "n"}, "north_oak": {"way": "e", "at": 900, "grade": 1}}
		for isle: String in Offing.ISLES:
			state.mark_seen(Offing.landed_mark(isle))
		state.world.discovered[Offing.MAP] = {Vector2i.ZERO: true, Vector2i(90, 20): true}
		state.progression.met = {"wolf": 4}
		state.progression.felled = {"wolf": 9}
		state.post.loads = {"today": {"": 3}, "out": {"cake": {"hurt": 1, "since": 3}}}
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
	state.hero.jobs.get_or_add("mining", {"level": 1, "xp": 0})["level"] = 9
	state.world.timber["deep_islet"] = {"way": "s", "at": 1, "grade": 0}
	state.settlement.investments = {}
	state.settlement.boat = {"x": 1, "y": 1, "way": 0}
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


## A save's text, whenever it was written.
func _whenever(text: String) -> String:
	return RegEx.create_from_string('"savedAt":\\d+').sub(text, '"savedAt":0')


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
				state.dirty = true
				state.save_now()
				var picture := ',"%s"' % (Retell.TOLD + way)
				assert_eq(_bytes().count(picture), 1 if left == "end" else 0, said + ": its picture")
				assert_eq(_whenever(_bytes().replace(picture, "")), _whenever(written), said + ": the file, letter for letter")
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


## A hero from before the night, and one whose night is over by `way`.
func _state_at(minute: int, way := "") -> Node:
	var state: Node = autofree(GameStateScript.new())
	state.apply(SaveCodec.parse_any(FileAccess.get_file_as_string("res://test/fixtures/alpha/king.save")))
	state.progression = ProgressionState.new()
	state.progression.prologue = Prologue.DONE
	state.settlement.realm = {}
	state.world.steps = Ascent.at_minute(minute, 0.0)
	if way != "":
		for id: String in [Finale.WAY + way, Bells.dawn_id(), Bells.collar_id(), Story.ending_scene(Homecoming.HOME)]:
			state.mark_seen(id)
	return state


func test_only_who_has_finished_hears_of_it_and_of_an_evening() -> void:
	assert_false(Retell.may(_state_at(20 * 60)), "a story still going")
	var state := _state_at(20 * 60, Finale.HOLD)
	assert_true(Retell.may(state), "its first evening")
	for minute: int in [9 * 60, 14 * 60, 23 * 60 + 30]:
		state.world.steps = Ascent.at_minute(minute, 0.0)
		assert_false(Retell.may(state), "at %d:%02d" % [minute / 60, minute % 60])
	state.world.steps = Ascent.at_minute(18 * 60, 0.0)
	assert_true(Retell.may(state), "at dusk")
	var old: Node = autofree(GameStateScript.new())
	old.apply(SaveCodec.parse_any(FileAccess.get_file_as_string("res://test/fixtures/alpha/king.save")))
	old.world.steps = Ascent.at_minute(20 * 60, old.world.steps)
	assert_true(Retell.may(old), "a save from before the three ways")
	old.mark_seen(Finale.LEASH)
	assert_false(Retell.may(old), "with him on a chain")
	old.mark_seen(Finale.OFF)
	assert_true(Retell.may(old), "once it is off him")
	assert_eq(Retell.left(old.progression), Retell.ASKED, "who has none of them behind them")


func test_she_asks_for_what_wasnt_lived_then_for_any_of_them() -> void:
	var state := _state_at(20 * 60, Finale.SIT)
	assert_eq(Retell.left(state.progression), [Finale.MARCH, Finale.HOLD] as Array[String])
	assert_true(Retell.has(Finale.SIT, state.progression), "the lived one has its picture")
	assert_false(Retell.has(Finale.HOLD, state.progression))
	state.mark_seen(Retell.TOLD + Finale.MARCH)
	assert_eq(Retell.left(state.progression), [Finale.HOLD] as Array[String])
	assert_true(Retell.has(Finale.MARCH, state.progression))
	state.mark_seen(Retell.TOLD + Finale.HOLD)
	assert_eq(Retell.left(state.progression), Retell.ASKED, "all told: any of them again")


## Each way opens whatever the hero never had, with one word of Maren's for it.
func test_what_a_way_wants_is_lent() -> void:
	for way in Finale.WAYS:
		var state := _state_at(20 * 60, Finale.HOLD if way != Finale.HOLD else Finale.SIT)
		state.post.loads = {"out": {"cake": {"hurt": 0, "since": 1}}}
		var said: String = Retell.of(way)[Retell.word(way, state)]
		assert_ne(said, Retell.of(way)["sets"], way + ": she says what is lent")
		state.tell(way)
		assert_eq(Retell.word(way, state), "sets", way + ": nothing is wanting any more")
		assert_eq(Loads.on_back(state.post), "", way + ": nobody goes to it with a cake on their back")
		assert_eq(MainQuest.card_due(state.progression, state.settlement), 0, way + ": and no chapter's card opens over it")
		assert_false(Bells.over(state.progression), way + ": that night is still to come")
		if way == Finale.MARCH:
			assert_true(Ascent.may_order(state), "the order can be given")
		if way == Finale.SIT:
			assert_true(Sit.left(state.progression).is_empty(), "everyone can be asked")
		Retell.close(state)
		assert_ne(Retell.word(way, state), "sets", way + ": and lent for that night alone")


func test_every_way_has_all_its_words() -> void:
	for lang: String in ["en", "fr"]:
		Text.apply(lang)
		for way in Finale.WAYS:
			var row := Retell.of(way)
			for key: String in ["asks", "tells", "sets", "maren", "name", "picture"]:
				assert_ne(String(row[key]), "", "%s %s" % [way, key])
			assert_gt(row["says"].size(), 0)
			for said: Dictionary in row["says"]:
				assert_false(Npcs.by_id(said["who"], []).is_empty(), said["who"])
