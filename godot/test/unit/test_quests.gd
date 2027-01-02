extends GutTest
## Quests (src/game/quests.ts + resolveQuests in reducers/world.ts + the
## bounty tick in battleEngine's onMonsterDefeated): accept on a giver's
## first word, count kills, take deliveries from the pack, pay on turn-in.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	# No drops, no foraging: only the quests move.
	state.roll = func() -> float: return 0.99


func after_each() -> void:
	Text.apply("en")


## PIX-567: the giver's progress line lower-cased the whole objective, so a
## named foe and a place lost their capitals ("seam warden out of the mine",
## « heaumes de fernoir forgés »). The label stands as written, after the
## colon, the count last.
func test_a_progress_line_keeps_the_objectives_capitals() -> void:
	var done := {"progress": 0, "done": true}
	state.progression.quests = {"garrick_crew": done, "garrick_seam": {"progress": 0, "done": false}}
	assert_eq(state.questing.resolve_quests("mines_garrick"), "The Black Seam: Seam Warden out of the mine, 0/1.")
	state.progression.quests = {"garrick_crew": done, "garrick_seam": done, "garrick_helm": {"progress": 0, "done": false}}
	assert_string_ends_with(state.questing.resolve_quests("mines_garrick"), "Blackiron helms forged, 0/1.")
	Text.apply("fr")
	assert_string_ends_with(state.questing.resolve_quests("mines_garrick"), "Heaumes de Fernoir forgés, 0/1.")


## A kill's battle log: a bounty's count is a line to read (PIX-245 left it there).
func _slay(monster_id: String) -> Array[String]:
	return state.spoils.defeat_monster(Bestiary.spawn(monster_id), "", "", 1)["lines"]


func test_a_givers_first_word_accepts_their_quest() -> void:
	assert_eq(
		state.questing.resolve_quests("innkeeper"),
		"Quest accepted: Slime Trouble (press Q). Pays 60 gold, 20 XP.",
		"PIX-194: the task; PIX-446: what it pays, and the journal's key while its hint is unseen; PIX-471: not its story"
	)
	assert_eq(state.progression.quests["slime_trouble"], {"progress": 0, "done": false})
	assert_eq(state.questing.resolve_quests("innkeeper"), "Slime Trouble: Slimes flattened, 0/3.")
	assert_eq(state.questing.resolve_quests("shopkeeper"), "", "no quest to give")


## PIX-446: what a quest pays, one short line, before it's taken.
func test_a_quest_says_what_it_pays() -> void:
	assert_eq(Quests.pay(Quests.by_id("slime_trouble")), "Pays 60 gold, 20 XP")
	assert_eq(Quests.pay(Quests.by_id("herbs_for_vex")), "Pays 70 gold, 25 XP, %s" % Catalog.item_name("greater_potion"), "an item too")
	assert_eq(Quests.pay(Quests.by_id("letter_wenna")), "Pays 15 gold, 60 XP", "a letter carries the story, and the hero, on")
	assert_eq(Quests.pay(Quests.by_id("letter_morvax")), "Pays 35 gold", "no XP, none said")
	assert_eq(Quests.pay(Quests.by_id("maren_relics")), "Pays 300 XP", "no gold, none said")
	assert_eq(Quests.pay(Quests.by_id("rook_captain")), "Pays as you choose", "a choice pays the option chosen (PIX-192)")
	for quest: Dictionary in Quests.all():
		assert_ne(Quests.pay(quest), "", "%s pays something" % quest["id"])


func test_bounties_count_matching_kills_up_to_the_goal() -> void:
	assert_false(_slay("slime").has("Slime Trouble: 1/3."), "not yet accepted")
	state.questing.resolve_quests("innkeeper")
	assert_has(_slay("slime"), "Slime Trouble: 1/3.")
	assert_false(_slay("goblin").has("Slime Trouble: 2/3."), "only slimes count")
	_slay("slime")
	assert_has(_slay("slime"), "Slime Trouble: 3/3.")
	assert_eq(state.progression.quests["slime_trouble"]["progress"], 3)
	_slay("slime")
	assert_eq(state.progression.quests["slime_trouble"]["progress"], 3, "never past the goal")


## A hero who met Sela's slimes on the way to her was sent back to an empty field.
func test_foes_that_still_lie_beaten_count_when_they_are_asked_for() -> void:
	for i in 3:
		state.spoils.defeat_monster(Bestiary.spawn("slime"), "", "forest_1" if i == 2 else "", 1)
	state.world.steps += 500
	state.questing.resolve_quests("innkeeper")
	assert_eq(state.progression.quests["slime_trouble"]["progress"], 0, "the pack is home again: there are three to beat")
	state.progression.quests.erase("slime_trouble")
	state.world.steps -= 1
	state.questing.resolve_quests("innkeeper")
	assert_eq(state.progression.quests["slime_trouble"]["progress"], 3, "nobody is left there to beat")
	assert_string_contains(state.questing.resolve_quests("innkeeper"), "Quest complete: Slime Trouble", "and she pays")


func test_turning_in_pays_and_closes_the_quest() -> void:
	state.questing.resolve_quests("innkeeper")
	for i in 3:
		_slay("slime")
	var gold: int = state.pack.gold
	var xp: int = state.hero.xp
	# PIX-571: the giver says their thanks in the hand-in talk, not their
	# idle lines, and the plate after it (`thanked`) is the quest's name and
	# its pay.
	state.questing.thanked = "slime_trouble"
	assert_eq(state.questing.quest_to_hand_in("innkeeper")["completed"], "The stores thank you. So does my nose. Here\u00a0- you've earned it.")
	assert_eq(
		state.questing.resolve_quests("innkeeper"),
		"Quest complete: Slime Trouble. +60 gold, +20 XP.",
		"the reward, said (PIX-294: three slimes and the reward no longer make a level)"
	)
	assert_true(state.questing.quest_to_hand_in("innkeeper").is_empty(), "handed in: the next talk is their own lines")
	assert_eq(state.pack.gold, gold + 60)
	assert_eq(state.hero.xp, xp + 20, "xp paid")
	assert_true(state.progression.quests["slime_trouble"]["done"])
	assert_eq(state.questing.resolve_quests("innkeeper"), "", "a kept promise stays kept")
	assert_false(_slay("slime").has("Slime Trouble: 4/3."))


func test_deliveries_count_the_pack_and_leave_it_on_turn_in() -> void:
	state.pack.items.erase("cheese_wheel")  # the starting kit packs one
	state.progression.quests["slime_trouble"] = {"progress": 3, "done": true}  # Bram asks after Sela's slimes
	state.questing.resolve_quests("villager_bram")
	assert_eq(state.questing.resolve_quests("villager_bram"), "The Cheese Run: Cheese wheels delivered, 0/1.")
	state.pack.add_item("cheese_wheel", 2)
	assert_true(Quests.is_ready(Quests.by_id("cheese_run"), state.progression.quests, state.pack.items))
	# No talk said the thanks: they are on the plate.
	assert_string_starts_with(state.questing.resolve_quests("villager_bram"), "Quest complete: The Cheese Run. +25 gold, +10 XP. \u201c")
	assert_eq(state.pack.items.get("cheese_wheel", 0), 1, "one wheel handed over")


## PIX-471: « +25 or » parted from its number at a line's end in large text.
## The done plate's pay has Quests.pay's no-break space; the floats keep theirs.
func test_a_quest_done_keeps_a_french_number_with_its_unit() -> void:
	Text.apply("fr")
	state.progression.quests["slime_trouble"] = {"progress": 3, "done": true}
	state.questing.resolve_quests("villager_bram")
	var said: String = state.questing.resolve_quests("villager_bram")
	Text.apply("en")
	assert_string_contains(said, "+25\u202for, +10\u202fXP")


func test_some_quests_pay_an_item_too() -> void:
	state.questing.resolve_quests("alchemist_vex")
	state.progression.quests["herbs_for_vex"]["progress"] = 1
	var potions: int = state.pack.items.get("greater_potion", 0)
	state.questing.resolve_quests("alchemist_vex")
	assert_eq(state.pack.items.get("greater_potion", 0), potions + 1)


func test_closing_a_conversation_resolves_quests() -> void:
	var said: Array[String] = []
	state.message.connect(func(text: String) -> void: said.append(text))
	# Her tin found already (PIX-253: a first word with her opens it).
	state.mark_seen(Letters.scene_id())
	state.questing.finish_dialogue("elder")
	# Since the gate was barred (PIX-170) Maren's first ask is the relics.
	assert_eq(said.size(), 1)
	assert_string_contains(said[0], "Quest accepted: Relics of the Five (press Q).")


func test_vex_talks_before_his_counter_only_while_his_quest_waits() -> void:
	var waits := func() -> bool:
		return Quests.awaits_word("alchemist_vex", state.progression.quests, state.pack.items, state.questing.quest_open)
	assert_true(waits.call(), "untaken: he offers it")
	state.questing.finish_dialogue("alchemist_vex")
	assert_eq(state.progression.quests["herbs_for_vex"], {"progress": 0, "done": false})
	assert_false(waits.call(), "under way: the counter")
	# A first brew at the cauldron (PIX-143) makes it ready.
	state.world.map_id = "town_alchemist"
	state.pack.items.merge({"forest_herb": 1, "marsh_reed": 1})
	state.roll = func() -> float: return 0.99
	state.trade.craft("brew_potion_hp", Afternoons.GOOD)
	assert_true(waits.call(), "potion brewed: he takes word of it")
	state.questing.finish_dialogue("alchemist_vex")
	assert_true(state.progression.quests["herbs_for_vex"]["done"])
	assert_eq(state.pack.items.get("greater_potion", 0), 1)
	assert_false(waits.call(), "done: the counter")
	assert_false(Quests.awaits_word("shopkeeper", state.progression.quests, state.pack.items), "Odo gives no quest")


## Vex and Hilda hand over the reeds their errands take: one walk to the marsh
## is the inn's, not three. Made before it was asked, nothing is given.
func test_a_giver_hands_over_what_their_errand_takes() -> void:
	state.pack.items.erase("marsh_reed")
	state.questing.resolve_quests("alchemist_vex")
	assert_eq(int(state.pack.items.get("marsh_reed", 0)), 1)
	state.questing.resolve_quests("alchemist_vex")
	assert_eq(int(state.pack.items.get("marsh_reed", 0)), 1, "once")
	state.progression.quests.erase("herbs_for_vex")
	state.progression.crafted["potion_hp"] = 1
	state.questing.resolve_quests("alchemist_vex")
	assert_eq(int(state.pack.items.get("marsh_reed", 0)), 1, "already brewed")
