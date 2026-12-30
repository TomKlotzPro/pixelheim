extends GutTest
## areas: town story
## The name people give the crown (Epithet): two decisions that lean the same
## way give it, a stronger lean changes it and a tie doesn't, it is worn once
## told and kept in the save; and what they say to the hero going by (Regard).

const GameStateScript := preload("res://scripts/state/game_state.gd")
var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.new_game("Tom", "warrior")
	for id: String in ["standing:4", Crowning.CROWNED, "crown:king"]:
		state.mark_seen(id)


func after_each() -> void:
	state.free()


func _leaning() -> Dictionary:
	return Epithet.leans(state.progression.story_seen, state.settlement.projects)


func test_two_decisions_give_it_and_it_is_worn_once_told() -> void:
	var tomas := Npcs.by_id("settler_tomas", [])
	state.mark_seen("court:song:lullaby")
	state.mark_seen("court:nobody:knows")
	state.mark_seen("court:goose:roast")
	assert_eq(_leaning(), {"fair": 1}, "an answer the game no longer knows leans nowhere")
	assert_eq(Epithet.word(tomas, state), {}, "one decision is a mood")
	state.mark_seen("court:eggs:gate")
	assert_eq(Epithet.called(state), "", "nobody has told them yet")
	assert_eq(Epithet.word(Npcs.by_id("town_cat", []), state), {}, "the cat keeps it to herself")
	assert_eq(Epithet.word(Npcs.by_id("mines_brann", []), state), {}, "nor is it news from Blackiron")
	var word := Epithet.word(tomas, state)
	assert_string_contains(word["line"], "the Fair")
	word["heard"].call()
	assert_eq(Epithet.called(state), "the Fair")
	assert_eq(Epithet.word(tomas, state), {}, "said once")
	var after := GameStateScript.new()
	after.apply(SaveCodec.normalize(state.to_dict()))
	assert_eq(Epithet.called(after), "the Fair", "and kept")
	after.free()


func test_a_tie_keeps_the_name_and_a_stronger_lean_changes_it() -> void:
	assert_eq(Epithet.strongest({"stern": 2, "open": 2}, "stern"), "stern")
	assert_eq(Epithet.strongest({"stern": 2, "open": 2}, "open"), "open")
	assert_eq(Epithet.strongest({"stern": 2, "open": 3}, "stern"), "open")
	assert_eq(Epithet.strongest({"stern": 1, "open": 1}, ""), "")
	assert_eq(Epithet.strongest({"stern": 2}, "a_name_long_gone"), "stern")


## French agrees with them by the English being two names; and each name can
## be earned, by enough decisions that can all be taken by one crown.
func test_every_name_can_be_earned_and_every_lean_has_its_name() -> void:
	var most := {}
	for hearing: Dictionary in Town.court()["hearings"]:
		var once := {}
		for option: Dictionary in hearing["options"]:
			for trait_id: String in option.get("leans", []):
				once[trait_id] = 1
		for trait_id: String in once:
			most[trait_id] = int(most.get(trait_id, 0)) + 1
	for one: Dictionary in Town.guard()["hires"] + Town.royal()["works"]:
		for trait_id: String in one.get("leans", []):
			most[trait_id] = int(most.get(trait_id, 0)) + 1
	var names := {}
	for entry: Dictionary in Town.epithets()["names"]:
		names[entry["id"]] = true
		assert_ne(entry["king"], entry["queen"], entry["id"])
		assert_gte(int(most.get(entry["id"], 0)), int(Town.epithets()["from"]), entry["id"])
		for line: String in [entry["line"]] + entry["own"].values():
			assert_eq(line.count("%s"), 1, line)
	assert_eq(most.keys().filter(func(id: String) -> bool: return not names.has(id)), [])


func test_what_they_say_going_by() -> void:
	state.world.steps = 3 * 1440
	assert_true(Regard.due(state.progression.story_seen))
	assert_eq(Regard.words("crowd_nobody", state)[-1], "Majesty.")
	var said := {}
	for day in 3:
		state.world.steps = day * 1440
		said[Regard.words("kid_pip", state)[0]] = true
	assert_has(said, "Your crown's crooked!", "one day in three")
	assert_has(said, "Good morning, Majesty.")
	state.settlement.house[Epithet.WORN] = "goose"
	said.clear()
	for day in 3:
		state.world.steps = day * 1440
		said[Regard.words("kid_pip", state)[0]] = true
	assert_has(said, "Long live the Friend of the Goose!")
	for who: String in Town.regard()["own"]:
		assert_false(Npcs.by_id(who, []).is_empty(), who)
	assert_eq(Town.regard()["ranked"].size(), 4, "a word a rank (Standing)")


## A bow brings everything over the legs down two pixels, and never the feet.
func test_a_bow_is_two_pixels_and_leaves_the_feet() -> void:
	var frames := Figures.frames(Figures.villager("bram"))
	for dir: String in ["down", "up", "left", "right"]:
		var anim := Figures.bow(frames, dir)
		var stood := Ink.used(frames.get_frame_texture(anim, 0))
		var low := Ink.used(frames.get_frame_texture(anim, 2))
		assert_eq(low.position.y, stood.position.y + 2, dir)
		assert_eq(low.end.y, stood.end.y, dir)
	assert_eq(Figures.bow(Figures.frames(Figures.villager("cat")), "down"), "", "the cat bows to nobody")
