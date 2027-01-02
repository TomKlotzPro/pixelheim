extends GutTest
## areas: story town
## The old kings' collar once it is off him (Finale): in the hero's hands, then thrown
## away or kept on him, and taken off any evening after; what goes by his freedom goes
## without him meanwhile, and a game whose night was over before is never asked.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const MORNING := 60.0
const NIGHT := 15.5 * 60.0

var state: GameStateScript


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.progression.prologue = Prologue.DONE
	state.settlement.town_tier = 3
	state.settlement.projects.assign(Town.projects_through(3))


## The night over, as all three ways end it.
func _over() -> void:
	state.questing.bells_dawn()
	state.questing.bells_day()


func test_the_morning_puts_it_in_the_heros_hands_whichever_the_way() -> void:
	assert_false(Finale.in_hand(state.progression))
	_over()
	assert_true(Finale.in_hand(state.progression))
	assert_true(Finale.is_free(state.progression), "nobody has put anything back on him")
	state.mark_seen(Finale.THROWN)
	assert_false(Finale.in_hand(state.progression), "asked once")
	assert_true(Finale.is_free(state.progression))


func test_kept_then_taken_off() -> void:
	_over()
	state.mark_seen(Finale.LEASH)
	assert_false(Finale.in_hand(state.progression))
	assert_true(Finale.leashed(state.progression))
	assert_false(Finale.is_free(state.progression))
	state.mark_seen(Finale.OFF)
	assert_false(Finale.leashed(state.progression))
	assert_true(Finale.is_free(state.progression))
	assert_false(Finale.in_hand(state.progression), "and nobody asks again")


func test_what_goes_by_his_freedom_goes_without_him() -> void:
	_over()
	state.mark_seen(Story.ending_scene(Homecoming.HOME))
	var there := func() -> Dictionary: return {
		"chimney": Remembers.dragon_up(state.progression, state.settlement, MORNING),
		"roofs": Remembers.roofs_due("town", Yards.MAREN, state.progression, MORNING),
		"post": Post.dragon_open(state.progression, state.settlement),
		"lamp": FirstLamp.due("town", Town.square(), state.progression, MORNING) == "asks",
		"egg": Homecoming.dragon_done(state.progression),
	}
	assert_does_not_have(there.call().values(), false, str(there.call()))
	var thanks := Thanks.count(state.progression, state.settlement, state.post)
	state.mark_seen(Finale.LEASH)
	assert_does_not_have(there.call().values(), true, str(there.call()))
	assert_eq(Thanks.count(state.progression, state.settlement, state.post), thanks, "the night is thanked for all the same: no age closes on a hero for it")
	state.mark_seen(Finale.OFF)
	assert_does_not_have(there.call().values(), false, "all of it again")


## With nobody to light it, the first lamp stays cold, and the story says so.
func test_the_last_chapter_waits_for_him_by_the_gate() -> void:
	_over()
	state.mark_seen(Story.ending_scene(Homecoming.STAY))
	state.mark_seen(Vault.FIRST_WORD)
	state.progression.hunted.append("hollow_king")
	state.post.delivered.append(FirstLamp.PIECE)
	var step := MainQuest.next_step(state.progression, state.settlement, false)
	assert_eq(step["id"], "lamp_lit")
	assert_eq(FirstLamp.due("town", FirstLamp.GATE, state.progression, NIGHT), "scene")
	state.mark_seen(Finale.LEASH)
	assert_eq(FirstLamp.due("town", FirstLamp.GATE, state.progression, NIGHT), "")
	assert_ne(MainQuest.next_step(state.progression, state.settlement, false)["text"], step["text"])


func test_an_old_save_is_never_asked_and_he_is_free() -> void:
	for file in DirAccess.get_files_at("res://test/fixtures/alpha"):
		var old: GameStateScript = autofree(GameStateScript.new())
		old.apply(SaveCodec.parse_any(FileAccess.get_file_as_string("res://test/fixtures/alpha/" + file)))
		assert_false(Finale.in_hand(old.progression), file)
		assert_eq(Finale.is_free(old.progression), Bells.over(old.progression), file)


## While he lies there each has one thing to say, whoever the story waits on has theirs
## still, and nobody anywhere has news of him that is no longer so.
func test_the_village_goes_quiet() -> void:
	var folk: Array = Npcs.townsfolk() + [{"id": "crowd_kid", "lines": ["Catch!", "You're it!"]}]
	var near := Leash.hushed(folk, true, ["kid_pip"])
	assert_eq(near.size(), folk.size() - 1, "nobody plays near him")
	for npc: Dictionary in near:
		if npc["id"] == "kid_pip":
			assert_eq(npc, Npcs.by_id("kid_pip", []))
		else:
			assert_false(npc.has("linesWhen"), npc["id"])
			assert_eq(Array(npc.get("lines", ["one"])).size(), 1, npc["id"])
	assert_eq(Leash.hushed(folk, false).size(), folk.size(), "off the square, only the news of him goes")


func test_the_hens_keep_to_the_other_side() -> void:
	var town := MapData.load_by_id("town")
	var hens := FarmAnimals.plan_herd(town, 3, {}, [], true).filter(func(one: Dictionary) -> bool: return one["kind"] in ["hen", "chick"])
	assert_gt(hens.size(), 3)
	for hen: Dictionary in hens:
		assert_true(FarmAnimals.MARENS_YARD.has_point(hen["cell"]), str(hen["cell"]))
