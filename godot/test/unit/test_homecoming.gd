extends GutTest
## Coming Home (PIX-253 step 10, chapter 8): once the collar is off Morvax
## waits by the fountain with one question, and the courier's answer is the
## story's last word. "Come home." and he sits on the bench by the fountain,
## arguing with Maren a different way each day; "Stay with them." and he is
## up at his forge but for festival days. Both endings tour Hilda's forge
## (Fafnyr on her roof) and Maren. The City is the age after the Night of
## Bells.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## Morvax's forge, where step 8 put him.
const FORGE := Vector2i(8, 4)

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")


func _next(hero: Node = null) -> String:
	var who: Node = hero if hero != null else state
	return MainQuest.next_step(who.progression, who.settlement).get("id", "")


func _reloaded(hero: Node = null) -> Node:
	var who: Node = hero if hero != null else state
	var back: Node = autofree(GameStateScript.new())
	back.apply(SaveCodec.reread(who.to_dict()))
	return back


## A hero home from the forge (as test_bells has them): the tin found, the
## keepsakes home with their families, Maren heard out, the fifth letter in
## Morvax's hands, a Village building its Town.
func _home_from_the_forge() -> void:
	state.mark_seen(Letters.scene_id())
	state.progression.quests[Relics.quest_id()] = {"progress": 4, "done": true}
	for relic: Dictionary in Relics.all():
		state.progression.hunted.append(relic["named"])
	state.holdings.come_home(true)
	state.mark_seen(Letters.confession_id())
	state.progression.quests[Letters.fifth_quest()["id"]] = {"progress": 1, "done": true}
	state.settlement.town_tier = 2
	state.settlement.projects.assign(Town.projects_through(2))


## The morning after the Night of Bells: Fafnyr freed, the day begun.
func _after_the_night() -> void:
	_home_from_the_forge()
	state.questing.bells_dawn()
	state.questing.bells_day()


## Who stands on `map_id` now, Morvax where the story has him.
func _folk(map_id: String, festival := false, day := 0) -> Array[Dictionary]:
	var folk := Npcs.on_map(map_id, state.settlement.town_tier, state.settlement.settlers, Town.done_projects(state.settlement), Relics.gate_open(state.progression), Letters.tin_waits(state.progression))
	return Homecoming.placed(folk, map_id, state.progression, state.settlement, festival, day)


func _morvax_on(map_id: String, festival := false, day := 0) -> Dictionary:
	for npc in _folk(map_id, festival, day):
		if npc["id"] == Homecoming.MORVAX:
			return npc
	return {}


# ---- The question -------------------------------------------------------------

func test_after_the_collar_morvax_waits_by_the_fountain_with_his_question() -> void:
	_after_the_night()
	assert_eq(_next(), "morvax_choice")
	assert_true(Homecoming.choice_due(state.progression, state.settlement))
	assert_eq(Homecoming.chosen(state.progression), "", "not answered yet")
	var morvax := _morvax_on("town")
	assert_eq([int(morvax.get("x", -1)), int(morvax.get("y", -1))], [Homecoming.bench().x, Homecoming.bench().y], "by the fountain")
	assert_false(morvax.get("bench", true), "standing, not on a bench of his own yet")
	assert_eq(morvax["lines"], Homecoming.data()["ask"], "his question")
	assert_string_ends_with(String(morvax["lines"][-1]), "Do they want me back?")
	assert_true(_morvax_on("morvax_forge").is_empty(), "he came down for the collar: not up at his forge too")
	var lead := Bearing.active(state.progression, state.settlement, state.pack.items)
	assert_eq([lead["map_id"], lead["cell"], lead["who"]], ["town", Homecoming.bench(), Homecoming.MORVAX], "the arrow leads to him")
	assert_true(Bearing.tells_story(lead), "in gold")
	assert_eq(MainQuest.card_due(state.progression, state.settlement), 8, "Coming Home's card")
	assert_eq(MainQuest.continued(state.progression, state.settlement), "", "no honest card: the story is written")
	var back := _reloaded()
	assert_true(Homecoming.choice_due(back.progression, back.settlement), "a save keeps him waiting")


## The courier's answer: the two endings, both open, under the chapter's name.
func test_the_choice_is_the_couriers_last_word() -> void:
	var screen = autofree(preload("res://scripts/throne_screen.gd").new())
	var rows: Array[Dictionary] = screen._rows()
	assert_eq(rows.map(func(row: Dictionary) -> String: return row["label"]), ["Come home.", "Stay with them."])
	assert_true(rows.all(func(row: Dictionary) -> bool: return row["enabled"]), "both always open")
	assert_eq(screen._title(), "Coming Home")
	assert_eq(Homecoming.choices().map(func(entry: Dictionary) -> String: return entry["id"]), [Homecoming.HOME, Homecoming.STAY])
	assert_eq(MainQuest.chapters()[7]["steps"][-1]["id"], "morvax_choice", "the last step before the credits")


# ---- Come home ----------------------------------------------------------------

func test_come_home_and_he_sits_on_his_bench_by_the_fountain() -> void:
	_after_the_night()
	var fifth := Letters.fifth_quest()
	assert_eq(Homecoming.answered(fifth, state.progression), fifth["answered"], "the satchel: he stayed on his mountain, so far")
	state.mark_seen(Story.ending_scene(Homecoming.HOME))
	assert_eq(Homecoming.answered(fifth, state.progression), "Morvax read it twice, and came home.", "and now how it came out")
	var wenna := Quests.by_id("letter_wenna")
	assert_eq(Homecoming.answered(wenna, state.progression), wenna["answered"], "the other letters as they were")
	assert_eq(Homecoming.chosen(state.progression), Homecoming.HOME)
	assert_eq(_next(), "vault_door", "his choice made: only the first lamp is left")
	assert_false(Homecoming.choice_due(state.progression, state.settlement))
	var morvax := _morvax_on("town")
	assert_eq([int(morvax["x"]), int(morvax["y"]), morvax["bench"]], [Homecoming.bench().x, Homecoming.bench().y, true], "on his bench")
	assert_true(_morvax_on("morvax_forge").is_empty(), "his forge stands empty")
	# Their argument: a pair a day, his side and hers, in turn.
	var pairs: Array = Homecoming.data()["argument"]
	assert_gt(pairs.size(), 2)
	for day in pairs.size():
		assert_eq(_morvax_on("town", false, day)["lines"][0], pairs[day][0], "day %d: his side" % day)
		assert_eq(Homecoming.maren_word(state.progression, day), pairs[day][1], "day %d: hers" % day)
	assert_ne(_morvax_on("town", false, 0)["lines"][0], _morvax_on("town", false, 1)["lines"][0], "a new one each day")
	assert_eq(Homecoming.argument(pairs.size()), Homecoming.argument(0), "then round again")
	var back := _reloaded()
	assert_eq(Homecoming.chosen(back.progression), Homecoming.HOME, "the story ledger keeps it")


# ---- Stay with them -----------------------------------------------------------

func test_stay_with_them_and_he_comes_down_on_festival_days() -> void:
	_after_the_night()
	state.mark_seen(Story.ending_scene(Homecoming.STAY))
	assert_eq(Homecoming.chosen(state.progression), Homecoming.STAY)
	assert_eq(_next(), "vault_door")
	var up := _morvax_on("morvax_forge")
	assert_eq([int(up["x"]), int(up["y"])], [FORGE.x, FORGE.y], "back up at his forge")
	assert_eq(up["lines"], Homecoming.data()["peace"], "at peace")
	assert_true(_morvax_on("town").is_empty(), "not in town on an ordinary day")
	var down := _morvax_on("town", true)
	assert_eq([int(down["x"]), int(down["y"]), down["bench"]], [Homecoming.bench().x, Homecoming.bench().y, true], "on his bench on a festival day")
	assert_eq(down["lines"], Homecoming.data()["festival"])
	assert_true(_morvax_on("morvax_forge", true).is_empty(), "and not up there that day")
	assert_eq(Homecoming.maren_word(state.progression, 0), Homecoming.data()["marenStay"])


# ---- The endings' tour --------------------------------------------------------

func test_the_endings_stop_at_hildas_forge_and_at_maren() -> void:
	_after_the_night()
	var forge := Homecoming.forge_words()
	assert_string_contains(forge["line"], "Fafnyr warms his belly on Hilda's new forge")
	assert_eq(forge["detail"], "Hilda pays him a cheese wheel a day. Bram calls it the cheese's finest hour.")
	var ruin: Array = Town.project("hildas_forge")["ruins"][0]["rect"]
	var roof := Rect2i(int(ruin[0]), int(ruin[1]), int(ruin[2]) - int(ruin[0]) + 1, int(ruin[3]) - int(ruin[1]) + 1)
	assert_true(roof.has_point(Homecoming.dragon_cell()), "Fafnyr lies on Hilda's forge")
	assert_string_contains(Homecoming.maren_line(), "You're one of ours now.")
	assert_string_contains(Homecoming.reply(Homecoming.HOME), "stew")
	assert_string_contains(Homecoming.reply(Homecoming.STAY), "the three")
	for choice: String in [Homecoming.HOME, Homecoming.STAY]:
		state.mark_seen(Story.ending_scene(choice))
		var sat: Dictionary = Homecoming.placed([], "town", state.progression, state.settlement, choice == Homecoming.STAY, 0)[0]
		assert_eq([Vector2i(int(sat["x"]), int(sat["y"])), sat["bench"]], [Homecoming.bench(), true], "%s: on his bench for his last words" % choice)
		state.progression.story_seen.erase(Story.ending_scene(choice))


# ---- The City -----------------------------------------------------------------

func _city_blocked(hero: Node = null) -> bool:
	var who: Node = hero if hero != null else state
	var line: String = Town.age(4)["requires"][0]["line"]
	return line in Town.age_blockers(4, who.progression, who.settlement)


func test_the_city_is_the_age_after_the_night_of_bells() -> void:
	assert_eq(Town.age(4)["requires"].map(func(need: Dictionary) -> String: return need["kind"]), ["thanks"])
	_home_from_the_forge()
	assert_true(_city_blocked(), "not before the night")
	# The fountain the Town's last project: the scale finishes it, and the
	# City stands open on the board.
	state.settlement.projects.assign(Town.projects_through(2) + ["slate_hall", "moss_cottage"])
	state.questing.bells_dawn()
	state.questing.bells_day()
	assert_false(_city_blocked(), "the dragon freed")
	assert_eq(state.settlement.town_tier, 3)
	assert_has(state.reveals, "opens:4", "the tour ends at the board: a City now")
	assert_eq(Town.project_blocker("grand_avenue", state.progression, state.settlement, 99999, {"ember_shard": 99}), "")


# ---- His face -----------------------------------------------------------------

## Morvax has a face of his own beside Maren (PIX-405: they wore one old man).
func test_morvax_has_a_face_of_his_own_beside_maren() -> void:
	var morvax: Dictionary = Npcs.by_id(Homecoming.MORVAX, [])
	var maren: Dictionary = Npcs.by_id("elder", [])
	assert_ne(Figures.look_of(Figures.villager(morvax["sprite"])), Figures.look_of(Figures.villager(maren["sprite"])))


# ---- After the credits ----------------------------------------------------------

func _next_line() -> String:
	return Bearing.line(Bearing.active(state.progression, state.settlement, state.pack.items, {}, state.post))


## The Next line once the story is told, its first lamp lit: one open thing
## at a time, and nothing before there is one.
func test_the_next_line_after_the_credits() -> void:
	state.mark_seen(Story.ending_scene(Homecoming.HOME))
	state.mark_seen(FirstLamp.SCENE)
	assert_eq(MainQuest.next_step(state.progression, state.settlement), {})
	assert_false(Vault.door_open(state.progression, state.settlement))
	assert_eq(_next_line(), "", "nothing open: nothing said")
	_after_the_night()
	state.mark_seen(Story.ending_scene(Homecoming.HOME))
	state.progression.quests["slime_trouble"] = {"progress": 0, "done": false}
	state.progression.quests["loras_lute"] = {"progress": 99, "done": false}
	assert_eq(Bearing.active(state.progression, state.settlement, state.pack.items)["quest_id"], "loras_lute", "one ready to hand in first")
	state.progression.quests["loras_lute"]["done"] = true
	assert_string_starts_with(_next_line(), "Slimes flattened")
	state.progression.quests["slime_trouble"]["done"] = true
	state.progression.hunted.append_array(["tidecaller", "seam_warden", "hollow_captain", "rimefang"])
	var wanted := Hunts.notices(Bearing.board_floors(state.progression, state.settlement), state.progression.hunted)
	assert_string_contains(_next_line(), Text.mid(wanted[0]["name"]), "a notice on the board")
	for notice in wanted:
		state.progression.hunted.append(notice["id"])
	state.post.bag.append(String(Post.threads()[0]["pieces"][0]["id"]))
	assert_string_starts_with(_next_line(), "To deliver: ", "a piece of the Post")
	state.post.bag.clear()
	assert_eq(_next_line(), "Slay the Hollow King in its lair\u00a0- The Kings' Vault, floor 5 of 5")
	state.progression.hunted.append("hollow_king")
	assert_eq(_next_line(), "Go as deep as you dare under the Hollow King's throne\u00a0- The Kings' Deep")
	var lead := Bearing.active(state.progression, state.settlement, state.pack.items)
	assert_false(Bearing.tells_story(lead), "the arrow isn't the story's gold")
	assert_eq(Bearing.behind(lead, state.progression, state.settlement, state.pack.items), {})


## Every step of every chapter is one act: no "then", no second verb.
func test_the_next_line_names_one_act_in_every_chapter() -> void:
	for step: Dictionary in MainQuest.steps():
		for text: String in [step["text"], step.get("textFires", "")]:
			for joined: String in [" then ", " and deliver", " and douse", ". "]:
				assert_false(joined in text, "%s: %s" % [step["id"], text])
		assert_ne(String(step["text"]), "", step["id"])
