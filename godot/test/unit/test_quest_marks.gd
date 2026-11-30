extends GutTest
## The marks over people (PIX-240): "!" for a quest to give, a gold "?" for
## one to hand in, a grey "?" while one is under way, nothing when there's
## nothing between them and the hero.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const VEX := "alchemist_vex"
const QUEST := "herbs_for_vex"

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")


func _mark(giver: String) -> String:
	return Quests.mark_for(giver, state.progression.quests, state.pack.items, state.questing.quest_open)


func test_a_quest_to_give_is_an_exclamation() -> void:
	assert_eq(_mark(VEX), "offer")


func test_a_quest_under_way_then_ready_then_done() -> void:
	state.questing.resolve_quests(VEX)
	assert_eq(_mark(VEX), "waiting", "taken, nothing brewed yet")
	state.progression.quests[QUEST]["progress"] = 1
	assert_eq(_mark(VEX), "ready", "brewed: hand it in")
	state.questing.resolve_quests(VEX)
	assert_true(state.progression.quests[QUEST]["done"])
	# Her next quest, if the story has reached it.
	var next: Dictionary = Quests.by_id("vex_glass")
	assert_eq(_mark(VEX), "offer" if state.questing.quest_open(next) else "", "her next quest, or nothing yet")


func test_nobody_with_nothing_has_a_mark() -> void:
	assert_eq(_mark("nobody_at_all"), "")


func test_a_quest_the_story_hasnt_reached_has_no_mark() -> void:
	var gated: Array = Quests.all().filter(func(quest: Dictionary) -> bool: return String(quest.get("opensAfter", "")) != "")
	assert_false(gated.is_empty(), "some quests wait for the story")
	for quest: Dictionary in gated:
		if Quests.for_giver(quest["giver"])[0]["id"] != quest["id"] or state.questing.quest_open(quest):
			continue
		assert_eq(_mark(quest["giver"]), "", "%s waits for the story" % quest["id"])


## PIX-561: in a new hero's Ashes Iva asked for three marsh reeds under a "!"
## and gave no quest, only "The town is not ready for me yet.": a recruit who
## named no age waited for the Hamlet, from before the Ashes were an age.
## She gives what she asks for; and one who does wait for an age (Loras,
## the Village) wears no "!" until then, and says what he waits for.
func test_a_recruit_gives_the_quest_she_asks_for_and_one_who_waits_wears_no_mark() -> void:
	assert_eq(state.town_tier(), 0, "a new hero's Ashes")
	assert_eq(_mark("settler_iva"), "offer")
	assert_eq(state.questing.quest_on_offer("settler_iva").get("id", ""), "iva_reeds", "what her talk asks for")
	assert_eq(state.holdings.resolve_settler("settler_iva"), "", "and no word about the town after it")
	state.questing.finish_dialogue("settler_iva")
	assert_true(state.progression.quests.has("iva_reeds"), "taken at the close of her talk")
	assert_eq(_mark("settler_loras"), "", "no ! with nothing to give")
	assert_true(state.questing.quest_on_offer("settler_loras").is_empty())
	assert_string_contains(state.holdings.resolve_settler("settler_loras"), "village", "he says what he waits for")
	state.settlement.town_tier = 2
	assert_eq(_mark("settler_loras"), "offer", "the Village: now he asks")
	assert_eq(state.questing.quest_on_offer("settler_loras").get("id", ""), "loras_lute")


## The data's rule behind it: a recruit who waits for an age says so in a
## line of their own, and one who doesn't has ground to stand on in the Ashes.
func test_a_recruit_who_waits_for_an_age_says_so() -> void:
	var ashes := MapData.load_tiered("town", Town.projects_through(0), 1)
	for recruit: Dictionary in Npcs.recruits():
		if recruit.has("minTownTier"):
			assert_true(recruit.has("tierLine"), "%s waits, and says for what" % recruit["id"])
		elif String(recruit["home"].get("mapId", "town")) == "town":
			assert_true(ashes.is_walkable(Vector2i(int(recruit["home"]["x"]), int(recruit["home"]["y"]))), "%s's home in the Ashes" % recruit["id"])
