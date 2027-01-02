extends GutTest
## The main quest (PIX-144): every step is something the real rules can
## record, the next step follows the hero's real progress, and a hero who
## runs ahead is never sent back for an errand.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")


func _next() -> String:
	return MainQuest.next_step(state.progression, state.settlement).get("id", "")


func test_every_step_names_something_real() -> void:
	var ids := {}
	for step: Dictionary in MainQuest.steps():
		assert_false(ids.has(step["id"]), "%s once" % step["id"])
		ids[step["id"]] = true
		_names_something_real(step)
		assert_ne(step["hint"], "")
		# The old mountain's floors left play (PIX-257) and the old saves
		# that cleared them (PIX-319): no step asks for one, or is met by one.
		assert_false(step["when"].has("or"), "%s is met one way" % step["id"])
	for chapter: Dictionary in MainQuest.chapters():
		assert_false(chapter.has("skipIf"), "%s: every hero plays it" % chapter["title"])


func _names_something_real(step: Dictionary) -> void:
	var when: Dictionary = step["when"]
	match String(when["kind"]):
		"questTaken", "questDone":
			assert_false(Quests.by_id(when["questId"]).is_empty(), "%s: a real quest" % step["id"])
		"bells":
			# A beat of the Night of Bells (PIX-253 step 9), leading home.
			assert_between(int(when["beat"]), Bells.LANTERNS, Bells.DAWN, "%s: a beat of the night" % step["id"])
			assert_eq(step.get("mapId", ""), "town", "%s: on the town map" % step["id"])
		"unbuilt":
			# A step a later part of the story writes: its chapter says so,
			# and it leads somewhere meanwhile.
			var chapter: Dictionary = MainQuest.chapters()[int(step["chapter_number"]) - 1]
			assert_string_contains(String(chapter.get("about", "")), "builds it", "%s: its chapter says what builds it" % step["id"])
			assert_true(step.has("mapId"), "%s leads somewhere meanwhile" % step["id"])
		"chosen":
			# Morvax's choice (PIX-253 step 10): the last step before the
			# credits, its answers each an ending with its scene.
			assert_eq(step["id"], MainQuest.chapters()[7]["steps"][-1]["id"], "%s: the story's last word" % step["id"])
			for choice: Dictionary in Homecoming.choices():
				assert_true(Cutscene.scenes().has(Story.ending_scene(choice["id"])), "%s: %s has its ending" % [step["id"], choice["id"]])
		"project":
			assert_false(Town.project(when["projectId"]).is_empty(), "%s: a real project" % step["id"])
		"settlers":
			assert_gt(int(when["count"]), 0)
		"seen":
			var stories: Array = Story._data()["elderLines"].map(func(entry: Dictionary) -> String: return entry["id"])
			stories.append(Letters.scene_id())
			# A letter's answer read where it waits (PIX-255: Hale's order book).
			stories.append_array(Letters.readings().map(func(entry: Dictionary) -> String: return entry["sceneId"]))
			# Or a scene of the last chapter: the Vault's door, the gate at night;
			# or Rimefang led down to the lake.
			stories.append_array([Vault.FIRST_WORD, FirstLamp.SCENE, SledgeFire.FOLLOWED])
			assert_has(stories, when["sceneId"], "%s: one of Maren's stories, her tin, or a letter's answer" % step["id"])
		"posted":
			for piece_id: String in when["pieces"]:
				assert_false(Post.piece(piece_id).is_empty(), "%s: %s is a piece of the Post" % [step["id"], piece_id])
		"hunted":
			if when["named"] == Depths.boss(Vault.DUNGEON):
				return
			var relic: Array = Relics.all().filter(func(entry: Dictionary) -> bool: return entry["named"] == when["named"])
			assert_eq(relic.size(), 1, "%s: a relic's chapter boss" % step["id"])
			# Since the letters (PIX-253) the relics come in the story's order.
			assert_false(step.get("optional", false), "%s: the relics are the story" % step["id"])
		"relieved":
			assert_false(Garrison.soldiers().is_empty(), "%s: somebody there to tell" % step["id"])
		"delivered":
			assert_true(Letters.is_letter(Quests.by_id(when["questId"])), "%s: one of Maren's letters" % step["id"])
		_:
			fail_test("%s: unknown kind %s" % [step["id"], when["kind"]])


func test_the_story_starts_with_selas_slimes_and_follows_the_real_rules() -> void:
	# Something to do before the second conversation, then Maren's tin.
	assert_eq(_next(), "ask_sela")
	assert_eq(MainQuest.objective(state.progression, state.settlement), "Next: Ask Sela the innkeeper for work")
	state.questing.resolve_quests("innkeeper")
	assert_eq(_next(), "slimes")
	state.roll = func() -> float: return 0.99
	for i in 3:
		state.spoils.defeat_monster(Bestiary.spawn("slime"), "forest", "", 1)
	state.questing.resolve_quests("innkeeper")
	assert_eq(_next(), "tin")
	state.questing.finish_dialogue("elder")
	assert_eq(_next(), "rebuild", "a new hero's town is ashes: a roof on the inn")
	state.settlement.town_tier = 1
	assert_eq(_next(), "first_brew")
	state.progression.quests["herbs_for_vex"] = {"progress": 1, "done": true}
	assert_eq(_next(), "letter_wenna", "Maren asked for the relics with the tin: the first letter")


## Maren's tin dug up first doesn't lose a hero Sela's slimes and their pay.
func test_the_tin_first_still_leads_to_sela() -> void:
	state.questing.finish_dialogue("elder")
	assert_eq(_next(), "ask_sela")
	state.progression.quests["slime_trouble"] = {"progress": 3, "done": true}
	assert_eq(_next(), "rebuild", "never back to the tin")


## A hero with the four keepsakes home is asked for Maren's confession next
## (PIX-253 step 8), never for the letters or the errands behind it.
func test_running_ahead_never_sends_the_hero_back() -> void:
	state.progression.quests[Relics.quest_id()] = {"progress": 4, "done": true}
	assert_eq(_next(), "confession", "the keepsakes home: the brew, the inn and the letters are behind now")
	state.mark_seen("maren_confession")
	assert_eq(_next(), "letter_morvax")
	state.progression.quests["letter_morvax"] = {"progress": 1, "done": true}
	assert_eq(_next(), "run_home", "the letter delivered: the Night of Bells")


func test_a_grown_town_never_skips_the_mountain() -> void:
	state.settlement.town_tier = 4
	assert_eq(_next(), "ask_sela", "the projects are done, the story isn't")
	state.progression.quests[Relics.quest_id()] = {"progress": 4, "done": true}
	assert_eq(_next(), "confession")


## A name in the village opens every road (Gates), so Maren's letters go out in
## any order: the road begun is gone down to its end, then the first letter left
## is next, and the four keepsakes go home to her once there are four.
func test_the_letters_go_out_in_any_order() -> void:
	var done := {"progress": 1, "done": true}
	state.progression.quests["letter_aske"] = done
	assert_eq(_next(), "sums", "Aske's first: on down his road")
	state.progression.story_seen.append_array(["liane_sums", "rimefang_followed"])
	state.progression.hunted.append("rimefang")
	assert_eq(_next(), "letter_wenna", "three still in the satchel, and no errand of a chapter behind")
	state.progression.quests["letter_hale"] = done
	assert_eq(_next(), "order_book")
	state.progression.hunted.append("hollow_captain")
	assert_eq(_next(), "letter_wenna", "back to the first of those left")
	state.progression.hunted.append_array(["tidecaller", "seam_warden"])
	assert_eq(_next(), "gate", "the four of them won: home to Maren")


## The letters' chapters are told in the order they were begun, and no number
## comes before the one under it.
func test_the_letters_chapters_are_numbered_as_they_are_begun() -> void:
	var told := func(number: int) -> int: return MainQuest.told_as(number, state.progression, state.settlement)
	assert_eq([1, 4, 6].map(told), [1, 2, 6], "the first letter carried is chapter 2, whichever it is")
	state.progression.story_seen.append_array(["chapter_1", "chapter_4", "chapter_2"])
	assert_eq([2, 3, 4, 5].map(told), [3, 4, 2, 4], "Hale's, then Wenna's, then the next")
	state.progression.story_seen.assign(["chapter_5"])
	for quest_id: String in ["letter_wenna", "letter_pell", "letter_hale"]:
		state.progression.quests[quest_id] = {"progress": 1, "done": true}
	assert_eq(told.call(5), 5, "three carried before there were any pages")


## Maren's tin left until her house stands again: its step has words for that.
func test_the_tin_left_until_her_house_stands() -> void:
	state.progression.quests["slime_trouble"] = {"progress": 3, "done": true}
	assert_string_contains(MainQuest.next_step(state.progression, state.settlement)["text"], "what's left of her house")
	state.settlement.projects.assign(["the_inn"])
	assert_eq(_next(), "tin")
	assert_string_contains(MainQuest.next_step(state.progression, state.settlement)["text"], "tin box")


## The lamps are asked for while the board has them: not before the village's
## age is open, however far the story is, nor once they stand.
func test_the_lamps_wait_for_the_villages_age() -> void:
	for quest_id: String in ["letter_wenna", "letter_pell"]:
		state.progression.quests[quest_id] = {"progress": 1, "done": true}
	state.progression.hunted.append_array(["tidecaller", "seam_warden"])
	state.progression.story_seen.append_array(["maren_tam", "maren_ingot"])
	state.settlement.settlers.append("coast_wenna")
	assert_eq(_next(), "letter_hale", "the Hamlet isn't built: the board has no lamps")
	state.settlement.projects.assign(Town.projects_through(1))
	state.settlement.town_tier = 1
	state.settlement.thanks["load"] = 20
	assert_eq(_next(), "lamps", "twenty thanks: the Village can have them")
	state.settlement.projects.assign(Town.projects_through(2))
	assert_eq(_next(), "letter_hale", "the age came first")


## Pell's letter handed over with Tam's ladle still in the sea cave (Tom went on
## to chapter 3 without it): the ladle is next, then on from Blackiron.
func test_a_letter_carried_early_leaves_no_cave_behind() -> void:
	for quest_id: String in ["letter_wenna", "letter_pell"]:
		state.progression.quests[quest_id] = {"progress": 1, "done": true}
	assert_eq(_next(), "ladle")
	assert_eq(MainQuest.chapter_at(state.progression, state.settlement), 2)
	state.progression.hunted.append("tidecaller")
	assert_eq(_next(), "ingot")
	assert_eq(MainQuest.chapter_at(state.progression, state.settlement), 3)


## The Night of Bells (PIX-253 step 9): the run home, then its beats one
## after another as the night runs past them, then home: Morvax's choice
## (step 10), and once it's made the story is told.
func test_the_night_of_bells_follows_the_night() -> void:
	state.mark_seen("maren_confession")
	state.progression.quests["letter_morvax"] = {"progress": 1, "done": true}
	var step := MainQuest.next_step(state.progression, state.settlement)
	assert_eq(step["id"], "run_home")
	assert_eq(step["chapter"], "The Night of Bells")
	assert_eq(MainQuest.objective(state.progression, state.settlement), "Next: Run home: the dragon is awake")
	assert_eq(MainQuest.continued(state.progression, state.settlement), "", "the night is written: no card, home begins it")
	var order: Array[String] = []
	for beat in [Bells.LANTERNS, Bells.EMBERS, Bells.HOLD, Bells.DAWN]:
		state.progression.bells = beat
		order.append(_next())
	assert_eq(order, ["lanterns", "embers", "hold", "morvax_choice"] as Array[String])
	state.progression.bells = Bells.NONE
	assert_eq(_next(), "run_home", "the night isn't saved: from the start again")
	state.mark_seen(Bells.collar_id())
	assert_eq(_next(), "morvax_choice", "once the collar is off, for good")
	assert_eq(MainQuest.continued(state.progression, state.settlement), "", "no card: home is written")
	state.mark_seen(Story.ending_scene(Homecoming.STAY))
	assert_eq(_next(), "vault_door", "his choice made, the last chapter's reason to go down the Vault")
	state.mark_seen(FirstLamp.SCENE)
	assert_eq(_next(), "", "the first lamp lit, the story is told")
	assert_eq(MainQuest.objective(state.progression, state.settlement), "")
	assert_eq(MainQuest.hint(state.progression, state.settlement), "Pixelheim is safe. The mountain is quiet, and the tavern isn't.")


func test_the_end_is_quiet() -> void:
	state.mark_seen(Story.ending_scene(Homecoming.HOME))
	state.mark_seen(FirstLamp.SCENE)
	assert_eq(_next(), "")
	assert_eq(MainQuest.objective(state.progression, state.settlement), "", "no line once it's done")
	assert_string_contains(MainQuest.hint(state.progression, state.settlement), "Pixelheim is safe")
