extends GutTest
## The First Lamp, the last chapter: whatever a save made after the story has
## already done down the Vault counts, nobody is sent back for it, what asked
## whether the story is over answers as it did, and the scene at the gate
## tells what this hero did.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const NOON := 6 * 60.0
const NIGHT := 15.5 * 60.0
const KING := "hollow_king"
const HEIRLOOMS: Array[String] = ["heir_cup", "heir_pick", "heir_banner", "heir_bell"]


## A save made after the credits.
func _told(ending := Homecoming.HOME) -> GameStateScript:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.progression.prologue = Prologue.DONE
	state.progression.story_seen.append_array([Letters.scene_id(), Bells.collar_id(), Story.ending_scene(ending)])
	return state


## The same save, read back from its file.
func _reloaded(state: GameStateScript) -> GameStateScript:
	var back: GameStateScript = autofree(GameStateScript.new())
	back.apply(SaveCodec.parse_json(JSON.stringify(state.to_dict())))
	return back


func _next(state: GameStateScript) -> String:
	return MainQuest.next_step(state.progression, state.settlement).get("id", "")


## Where the next step leads, the gates on the way aside.
func _lead(state: GameStateScript) -> Dictionary:
	return Bearing.of_step(MainQuest.next_step(state.progression, state.settlement), state.progression, state.settlement, {})


func _due(state: GameStateScript, map_id: String, steps := NOON, cell := Vector2i(40, 5)) -> String:
	return FirstLamp.due(map_id, cell, state.progression, steps)


# ---- The chapter's way ---------------------------------------------------------

func test_a_save_made_after_the_story_goes_on_from_what_it_did() -> void:
	var state := _told()
	assert_eq(_next(state), "vault_door")
	assert_eq(MainQuest.card_due(state.progression, state.settlement), 9, "its card")
	state.mark_seen(Vault.FIRST_WORD)
	assert_eq(_next(state), "heirlooms")
	assert_eq(_lead(state)["map_id"], Hunts.named("hollowmother")["mapId"], "down to the first of the kings' keepers")
	var at := GameState.world.map_id
	for place: Array in [["vault_1", "hollowmother"], [Hunts.named(KING)["mapId"], KING]]:
		GameState.world.map_id = place[0]
		assert_eq(Bearing.main(state.progression, state.settlement, {})["map_id"], Hunts.named(place[1])["mapId"], "%s: before the king himself, nobody is sent back up for the families' things" % place[0])
	GameState.world.map_id = at
	state.progression.hunted.append("hollowmother")
	state.post.bag.append("heir_cup")
	assert_eq(_lead(state)["who"], Post.addressee(Post.piece("heir_cup")), "to whom the parcel is for")
	state.post.bag.clear()
	state.progression.hunted.append(KING)
	assert_eq(_next(state), "lamp_home", "the heirlooms never block")
	var waits := _lead(state)
	assert_eq([waits["step"], waits["map_id"], waits["cell"]], ["Take the first lamp from beside the throne", Hunts.named(KING)["mapId"], FirstLamp.BESIDE], "there, till it is taken")
	state.posting.find(FirstLamp.PIECE)
	state.posting.find(FirstLamp.PIECE)
	assert_eq(state.post.bag, [FirstLamp.PIECE] as Array[String], "found once")
	assert_eq(_lead(state)["who"], "frost_aske")
	assert_eq(_lead(state)["step"], "Carry the first lamp home to Aske")
	assert_eq(_next(_reloaded(state)), "lamp_home")
	state.posting.deliver("frost_aske")
	assert_eq(_next(state), "lamp_lit")
	assert_eq(_next(_reloaded(state)), "lamp_lit", "the Post's section read with the story")
	var lead := _lead(state)
	assert_eq([lead["map_id"], lead["cell"]], ["town", Vector2i(40, 4)], "to the gate, not the square")
	state.mark_seen(FirstLamp.SCENE)
	assert_eq(_next(state), "")
	assert_eq(MainQuest.hint(state.progression, state.settlement), "Pixelheim is safe. The mountain is quiet, and the tavern isn't.")


## A save from before the lamp had a thread of its own: it was the heirlooms'
## fifth piece, and came by the box.
func test_an_old_save_with_the_lamp_home_waits_only_for_the_night() -> void:
	var state := _told()
	state.progression.hunted.append(KING)
	state.post.threads["heirlooms"] = 5
	state.post.delivered.append_array(HEIRLOOMS + [FirstLamp.PIECE])
	assert_eq(_next(state), "lamp_lit", "never down the Vault again, nor to its door")
	assert_true(Post.told("heirlooms", state.post) and Post.told(FirstLamp.SCENE, state.post), "both threads tied")
	assert_eq(_due(state, "town", NIGHT), "scene")
	assert_eq(_due(state, "town", NOON), "", "not by day")
	assert_eq(_due(state, "town", NIGHT, Vector2i(40, 26)), "", "nor from the square")
	assert_eq(_due(state, "overworld", NIGHT), "")


## The Vault opens before Morvax has his answer: a hero already at its bottom
## still owes him one, and it all counts after.
func test_the_vault_before_the_answer() -> void:
	var state := _told()
	state.progression.story_seen.erase(Story.ending_scene(Homecoming.HOME))
	state.mark_seen(Vault.FIRST_WORD)
	state.progression.hunted.append(KING)
	state.post.delivered.append(FirstLamp.PIECE)
	assert_eq(_next(state), "morvax_choice")
	assert_true(Homecoming.choice_due(state.progression, state.settlement), "he still asks")
	for map_id: String in FirstLamp.SKY:
		assert_eq(_due(state, map_id, NIGHT), "", "and nothing of the lamp before it")
	state.mark_seen(Story.ending_scene(Homecoming.STAY))
	assert_eq(_next(state), "lamp_lit")


func test_fafnyr_speaks_once_and_brings_what_was_left() -> void:
	var state := _told()
	for map_id: String in FirstLamp.SKY:
		assert_eq(_due(state, map_id), "asks")
	assert_eq(_due(state, "town_inn"), "", "he is out of doors")
	state.mark_seen(FirstLamp.WORDS)
	assert_eq(_due(state, "town"), "")
	state.progression.hunted.append(KING)
	assert_eq(_due(state, Hunts.named(KING)["mapId"]), "found", "beside the throne")
	assert_eq(_due(state, "mountain_road"), "brings", "left there: he has carried it up")
	state.posting.find(FirstLamp.PIECE)
	assert_eq(_due(state, "mountain_road"), "")
	for which: String in ["asks", "brings"]:
		assert_eq(Story.lamp()[which].size(), 3)
		assert_true(Story.lamp()[which].all(func(line: String) -> bool: return line.length() <= 110), "%s: short" % which)


## Everything that asked whether the story is over still does.
func test_the_story_is_over_as_it_was() -> void:
	var state := _told()
	for lit: bool in [false, true]:
		if lit:
			state.mark_seen(FirstLamp.SCENE)
		assert_true(Post.dragon_open(state.progression, state.settlement), "the Dragon Post")
		assert_true(Post.for_hero(Post.thread("bench_post"), state.progression), "Morvax's letters")
		assert_eq(Homecoming.chosen(state.progression), Homecoming.HOME)
		assert_false(Homecoming.choice_due(state.progression, state.settlement), "never asked again")
		assert_eq(MainQuest.continued(state.progression, state.settlement), "", "no \"to be continued\"")
		assert_true(LanternNight.tonight(state.progression, state.settlement, LanternNight.NIGHT), "Lantern Night")
	assert_eq(SaveCodec.card(state.to_dict())["chapter"], MainQuest.chapters().size() + 1, "after the story, on its card")


# ---- The scene -----------------------------------------------------------------

func _played(ending: String, king_settled: bool) -> Array:
	var state := _told(ending)
	if king_settled:
		state.mark_seen("king_settled")
	return Cutscene.scenes()[FirstLamp.SCENE].filter(func(step: Dictionary) -> bool: return Cutscene.plays(step, state.progression, state.settlement))


func test_the_scene_knows_what_this_hero_did() -> void:
	for ending: String in [Homecoming.HOME, Homecoming.STAY]:
		for king_settled: bool in [false, true]:
			var steps := _played(ending, king_settled)
			var said: Array = steps.filter(func(step: Dictionary) -> bool: return step["kind"] == "caption").map(func(step: Dictionary) -> String: return step["text"])
			assert_has(said, "Fafnyr: \"The king said %s\"" % ("yes. You must have asked nicely." if king_settled else "no. You must have asked twice."))
			assert_false(said.has("Fafnyr: \"The king said %s\"" % ("no. You must have asked twice." if king_settled else "yes. You must have asked nicely.")))
			assert_eq(said.filter(func(line: String) -> bool: return "Forty-two" in line).size(), 1, "one more lamp")
			assert_eq(said[-1], "Maren: \"Not this one.\"")
			assert_false(steps.any(func(step: Dictionary) -> bool: return step["kind"] == "credits"), "no credits again")
			var maps: Array = steps.filter(func(step: Dictionary) -> bool: return step["kind"] == "stage").map(func(step: Dictionary) -> String: return step["map"])
			assert_eq(maps, ["town"] if ending == Homecoming.HOME else ["town", "mountain_road", "town"], "Morvax where he was asked to be")
			var last := 0.0
			for step: Dictionary in steps:
				assert_gte(float(step.get("t", last)), last, "%s: in the score's order" % [step])
				last = float(step.get("t", last))


## Staged and scored as the others are (test_story_scores): each cut on a
## phrase of its cue, every line read whole before the next.
func test_the_scene_is_cut_to_its_cue_and_every_line_is_read() -> void:
	var phrases: Dictionary = SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/audio/paid_music.json"))["tracks"]["theme_ending_rest"]["phrases"]
	for ending: String in [Homecoming.HOME, Homecoming.STAY]:
		var steps := _played(ending, false)
		var cuts: Array = steps.filter(func(step: Dictionary) -> bool: return step.has("on"))
		assert_eq(cuts.map(func(step: Dictionary) -> String: return step["on"]), phrases.keys(), "a cut on every phrase")
		for cut: Dictionary in cuts:
			assert_almost_eq(float(cut["t"]), float(phrases[cut["on"]]), 0.05, String(cut["on"]))
		var lines: Array = steps.filter(func(step: Dictionary) -> bool: return step["kind"] == "caption")
		for i in lines.size():
			var hold := float(lines[i]["hold"])
			assert_almost_eq(Cutscene.line_seconds(lines[i]["text"], hold), hold, 0.001, "read whole: %s" % lines[i]["text"])
			if i + 1 < lines.size():
				assert_lte(float(lines[i]["t"]) + hold, float(lines[i + 1]["t"]) + 0.001, "gone before the next: %s" % lines[i]["text"])


## The night is dark for it: the street lamps out before the picture shows,
## the first lamp lit alone, the others back one by one, all of them burning
## by the time Morvax counts.
func test_the_first_lamp_burns_alone_and_then_the_others_come_back() -> void:
	for ending: String in [Homecoming.HOME, Homecoming.STAY]:
		var steps := _played(ending, false)
		var of := func(kind: String) -> Array: return steps.filter(func(step: Dictionary) -> bool: return step["kind"] == kind)
		var lamps: Array = of.call("lamps")
		assert_eq(int(lamps[0]["lit"]), 0)
		assert_lt(steps.find(lamps[0]), steps.find(of.call("fade")[0]), "dark from the first picture")
		var burning := 0
		for step: Dictionary in lamps.slice(1):
			assert_gt(float(step["t"]), float(of.call("show")[0]["t"]) + 5.0, "alone a good while")
			assert_gt(int(step.get("lit", 99)), burning, "one more")
			burning = int(step.get("lit", 99))
		assert_false(lamps[-1].has("lit"), "then all of them")
		var count: Dictionary = of.call("caption").filter(func(step: Dictionary) -> bool: return "Forty-two" in step["text"])[0]
		assert_lt(float(lamps[-1]["t"]), float(count["t"]), "before he says how many")


## Every actor stands on a cell of the town's one can stand on, whatever its
## age once the story is told, clear of the hero's.
func test_everyone_has_a_place_at_the_gate() -> void:
	var towns := range(1, Town.MAX_TIER + 1).map(func(tier: int) -> MapData: return MapData.load_tiered("town", Town.projects_through(tier), 1))
	var taken := {Vector2(FirstLamp.PLACE): "the hero"}
	for step: Dictionary in Cutscene.scenes()[FirstLamp.SCENE]:
		if step["kind"] == "stage" and step.has("t"):
			break
		if step["kind"] != "actor" or not step.has("cell"):
			continue
		var at := Vector2(step["cell"][0], step["cell"][1])
		assert_true(towns.all(func(town: MapData) -> bool: return town.is_walkable(Vector2i(at.round()))), "%s at %s" % [step.get("villager", step.get("name")), at])
		for other: Vector2 in taken:
			assert_gt(at.distance_to(other), 0.9, "%s clear of %s" % [step.get("villager", step.get("name")), taken[other]])
		taken[at] = step.get("villager", step.get("name"))
