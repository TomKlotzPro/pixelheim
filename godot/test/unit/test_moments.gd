extends GutTest
## Big moments (PIX-211): a quest's end and the level it brings go up as two
## messages, read at the subtitle pace, and a fine or epic drop has a colour
## to rise in.

const WorldScript := preload("res://scripts/world.gd")


func after_each() -> void:
	GameState.settings.large_text = false


func test_a_quests_end_and_its_level_are_two_messages() -> void:
	var tags := ["Quest complete", "Level up"]
	var parts := Messages.split_messages("Quest complete: Slimes. +40 XP.\nLevel up: you are now level 3.", tags)
	assert_eq(parts, ["Quest complete: Slimes. +40 XP.", "Level up: you are now level 3."] as Array[String])
	assert_eq(Messages.split_messages("The gate is barred.\nFind the five relics.", tags).size(), 1, "an untagged line stays with its message")


func test_a_tag_is_found_in_french_too() -> void:
	assert_eq(Messages.tag_of("Quête terminée : Les slimes.", ["Quête terminée"]), "Quête terminée")
	assert_eq(Messages.tag_of("Quest complete: Slimes.", ["Quest complete"]), "Quest complete")
	assert_eq(Messages.tag_of("Nothing to say.", ["Quest complete"]), "")


func test_a_line_stays_long_enough_to_read() -> void:
	assert_eq(UiStyle.reading_seconds("Short."), 2.5, "never under 2.5 s")
	assert_almost_eq(UiStyle.reading_seconds("x".repeat(150)), 10.0, 0.001, "fifteen characters a second")
	assert_eq(UiStyle.reading_seconds("x".repeat(400)), 12.0, "never over 12 s")
	GameState.settings.large_text = true
	assert_almost_eq(UiStyle.reading_seconds("x".repeat(150)), 15.0, 0.001, "half again with large text")


## PIX-245: every drop rises now, a common one too, in cream.
func test_fine_and_epic_drops_rise_in_their_colour() -> void:
	for tone: String in ["xp", "gold", "common", "fine", "epic"]:
		assert_true(WorldFx.GAIN_TONES.has(tone), tone)
	assert_ne(WorldFx.GAIN_TONES["fine"], WorldFx.GAIN_TONES["common"])
	assert_ne(WorldFx.GAIN_TONES["epic"], WorldFx.GAIN_TONES["fine"])
	assert_eq(WorldFx.GAIN_TONES["common"], UiStyle.CREAM, "on the dark, as words over the world are")


## One box of words at a time (PIX-343, Tom: « y'a trop d'infos qui pop
## d'un coup »): the log shows a line at a time, the rest in turn; the
## plate goes first, the log's line stepping aside and coming back in full
## once the plate has faded, counted once.
func test_one_box_of_words_at_a_time() -> void:
	var hud: CanvasLayer = add_child_autofree(CanvasLayer.new())
	var messages: Messages = add_child_autofree(Messages.new())
	messages.build_log(hud)
	messages.build_plate(hud)
	var chips := func() -> Array:
		return messages.log_box.get_children().filter(func(chip: Node) -> bool: return not chip.is_queued_for_deletion()).map(
			func(chip: Node) -> String: return (chip.get_child(0) as Label).text)
	messages.log_lines(["A wolf howls.", "Greymaw has seen you."])
	assert_eq(chips.call(), ["A wolf howls."], "one line at a time")
	messages.flash("The gate is barred.")
	assert_eq(chips.call(), [], "the plate's turn: the log's line steps aside")
	messages.message_fade.custom_step(30.0)
	assert_eq(chips.call(), ["A wolf howls."], "back once the plate has gone, in full")
	assert_eq(messages.logged, 1, "counted once")
	# Read by the time the next plate comes: gone, not said again after it.
	(messages.log_box.get_child(-1).get_meta("fade") as Tween).custom_step(UiStyle.reading_seconds("A wolf howls.") / 2.0)
	messages.flash("The gate is still barred.")
	messages.message_fade.custom_step(30.0)
	assert_eq(chips.call(), ["Greymaw has seen you."], "the next line's turn")


## A count overtaken before it was said is dropped, and what can be handed in
## goes before the rest: « Hides: 1/2 » showed with both in the pack.
func test_a_count_overtaken_is_never_said() -> void:
	var hud: CanvasLayer = add_child_autofree(CanvasLayer.new())
	var messages: Messages = add_child_autofree(Messages.new())
	messages.build_log(hud)
	messages.build_plate(hud)
	var quest: Dictionary = Quests.all().filter(func(one: Dictionary) -> bool: return one["objective"]["kind"] == "deliver" and int(one["objective"]["count"]) > 1)[0]
	var count := int(quest["objective"]["count"])
	var had: Dictionary = GameState.progression.quests.duplicate()
	var held := int(GameState.pack.items.get(quest["objective"]["itemId"], 0))
	GameState.progression.quests[quest["id"]] = {"progress": 0, "done": false}
	messages.log_lines(["A wolf howls.", "Beasts."])
	messages.log_lines([GameState.questing.progress_line(quest, 1)], true)
	GameState.pack.items[quest["objective"]["itemId"]] = count
	messages.log_lines([GameState.questing.progress_line(quest, count)], true)
	var waiting := func() -> Array: return messages._log.waiting.map(func(line: Dictionary) -> String: return line["text"])
	assert_eq(waiting.call(), [GameState.questing.progress_line(quest, count), "Beasts."])
	# Spent at the works board it waited behind, they are ready for nobody.
	GameState.pack.items[quest["objective"]["itemId"]] = 0
	messages.update()
	assert_eq(waiting.call(), ["Beasts."], "never « ready » with empty hands")
	GameState.progression.quests.assign(had)
	GameState.pack.items[quest["objective"]["itemId"]] = held


## A refusal is said once, in the last one's place, and goes with its reason.
func test_a_refusal_goes_with_its_reason() -> void:
	var hud: CanvasLayer = add_child_autofree(CanvasLayer.new())
	var hero: Player = autofree(load("res://test/bare_hero.gd").new())
	hero.world = autofree(load("res://test/bare_world.gd").new())
	hero.world.hud = Hud.new()
	hero.world.messages = Messages.new()
	hero.world.add_child(hero.world.messages)
	hero.world.messages.build_log(hud)
	hero.world.messages.build_plate(hud)
	var dry := [true]
	hero.refuse("No mana for Nova.", 0, func() -> bool: return dry[0])
	hero.refuse("No mana for Comet.", 1, func() -> bool: return dry[0])
	assert_eq([hero.world.messages._message_now, hero.world.messages._plate.waiting.size()], ["No mana for Comet.", 0], "the last alone")
	dry[0] = false
	hero.world.messages.update()
	assert_eq(hero.world.messages._message_now, "", "the mana back, nothing left to say")


## The plate is its words' own size from its first frame: a long line after a
## short one was measured at the short one's width, three lines high.
func test_the_plate_fits_its_words_at_once() -> void:
	var hud: CanvasLayer = add_child_autofree(CanvasLayer.new())
	var messages: Messages = add_child_autofree(Messages.new())
	messages.build_log(hud)
	messages.build_plate(hud)
	var tall := []
	for words: String in ["Hurt?", "You wake at the inn, 10 gold lighter. What isn't banked is a fallen hero's to lose."]:
		messages._show_message(words)
		tall.append(messages.message_box.size.y)
		await wait_process_frames(2)
	assert_eq(tall[1], tall[0], "a line each")


## What the plate asks of the world: no fight on, and whether a title card
## is up.
class CalmFoes extends Foes:
	func in_fight(_linger := 0.0) -> bool:
		return false


class FakeCards extends HudCards:
	var card := true

	func card_up() -> bool:
		return card


## Its foes and its HUD stand nowhere in the tree: the bare world frees them
## with itself.
class FellWorld extends "res://test/bare_world.gd":
	func _init() -> void:
		foes = CalmFoes.new()
		hud = Hud.new()
		hud.cards = FakeCards.new(hud)


## PIX-378: the Hollow King's fall ended the fight, and the level's plate
## came up under the Victory card, LEVEL UP rising over the hero and the
## win beside it: four texts at once. What can wait waits out the card too,
## then says the level; said as the boss fell, before its card came up (no
## fight on: felled at a blow), it makes way for the card.
func test_a_level_waits_out_a_victory_card() -> void:
	var world: FellWorld = add_child_autofree(FellWorld.new())
	var hud: CanvasLayer = add_child_autofree(CanvasLayer.new())
	var messages: Messages = add_child_autofree(Messages.new())
	messages.world = world
	messages.build_log(hud)
	messages.build_plate(hud)
	var level := "Level up: you are now level 17. +3 stat points and +1 skill point to spend."
	messages.log_lines([level], true)
	assert_eq(messages._message_now, "", "not under the Victory card")
	world.hud.cards.card = false
	messages.update()
	assert_eq(messages._message_now, level, "said once it has gone")
	messages.clear()
	messages.log_lines([level], true)
	assert_eq(messages._message_now, level, "no card yet: said at once")
	world.hud.cards.card = true
	messages.make_way()
	assert_eq(messages._message_now, "", "the card up: it makes way")
	assert_eq(messages.message_box.modulate.a, 0.0, "its plate gone")
	world.hud.cards.card = false
	messages.update()
	assert_eq(messages._message_now, level, "said in full after the card")


## PIX-444: « No foe in reach for Shadowstep. » held on over the next cast,
## which struck. Words withdrawn leave the plate at once, and never show if
## they still wait; other words stay.
func test_a_refusal_proved_wrong_leaves_the_plate() -> void:
	var world: FellWorld = add_child_autofree(FellWorld.new())
	world.hud.cards.card = false
	var hud: CanvasLayer = add_child_autofree(CanvasLayer.new())
	var messages: Messages = add_child_autofree(Messages.new())
	messages.world = world
	messages.build_log(hud)
	messages.build_plate(hud)
	var refused := "No foe in reach for Shadowstep."
	messages.flash(refused)
	assert_eq(messages._message_now, refused)
	messages.withdraw("The gate is barred.")
	assert_eq(messages._message_now, refused, "other words stay")
	messages.withdraw(refused)
	assert_eq([messages._message_now, messages.message_box.modulate.a], ["", 0.0], "gone at once")
	messages.flash("The gate is barred.")
	messages.flash(refused)
	messages.withdraw(refused)
	messages.message_fade.custom_step(30.0)
	assert_eq(messages._message_now, "", "withdrawn while it waited: never said")


## PIX-656: « Too heavy to carry » stood on over the chest it had refused,
## opened once the pack was lightened (the pack's screen held its time). A
## refusal goes once what refused no longer holds, showing or waiting; a
## word without one stays.
func test_a_refusal_goes_once_it_no_longer_holds() -> void:
	var world: FellWorld = add_child_autofree(FellWorld.new())
	world.hud.cards.card = false
	var hud: CanvasLayer = add_child_autofree(CanvasLayer.new())
	var messages: Messages = add_child_autofree(Messages.new())
	messages.world = world
	messages.build_log(hud)
	messages.build_plate(hud)
	var refused := "Too heavy to carry. Lighten the pack and come back."
	var heavy := [true]
	var holds := func() -> bool: return heavy[0]
	messages.flash(refused, holds)
	messages.update()
	assert_eq(messages._message_now, refused, "said while it holds")
	heavy[0] = false
	messages.update()
	assert_eq([messages._message_now, messages.message_box.modulate.a], ["", 0.0], "lightened: gone at once")
	heavy[0] = true
	messages.flash("The gate is barred.")
	messages.flash(refused, holds)
	heavy[0] = false
	messages.update()
	assert_eq(messages._message_now, "The gate is barred.", "a word without one stays")
	messages.message_fade.custom_step(30.0)
	assert_eq(messages._message_now, "", "gone while it waited: never said")


## The log's lines up, whichever wait.
func _chips(messages: Messages) -> Array:
	return messages.log_box.get_children().filter(func(chip: Node) -> bool: return not chip.is_queued_for_deletion()).map(
		func(chip: Node) -> String: return (chip.get_child(0) as Label).text)


## PIX-608: « A First Brew: ready to hand in to Alchemist Vex. » stepped
## aside for « Quest complete » and came back after it, the brew handed in.
## A quest done takes what the log says of its count with it, no other's.
func test_a_quest_done_takes_its_hand_in_line_with_it() -> void:
	var world: FellWorld = add_child_autofree(FellWorld.new())
	world.hud.cards.card = false
	var hud: CanvasLayer = add_child_autofree(CanvasLayer.new())
	var messages: Messages = add_child_autofree(Messages.new())
	messages.world = world
	messages.build_log(hud)
	messages.build_plate(hud)
	var ready := "A First Brew: ready to hand in to Alchemist Vex."
	messages.log_lines([ready, "Slime Trouble: 2/3."], true)
	assert_eq(_chips(messages), [ready], "said as the brew was made")
	messages.flash("Quest complete: A First Brew. +30 XP, +20 gold.")
	assert_eq(_chips(messages), [], "the plate's turn")
	messages.message_fade.custom_step(30.0)
	assert_eq(_chips(messages), ["Slime Trouble: 2/3."], "handed in: its hint never comes back, another quest's count does")


## PIX-608: a kill's « Mastery: Beasts Slayer I » waited out a fall and
## showed 41 s on, outside the town's wall. What a kill won is said on the
## map it fell on (Foes.on_enemy_died), or not at all.
func test_a_kills_line_is_not_said_on_another_map() -> void:
	var world: FellWorld = add_child_autofree(FellWorld.new())
	world.map = MapData.new()
	world.map.id = "seacave_grotto"
	var hud: CanvasLayer = add_child_autofree(CanvasLayer.new())
	var messages: Messages = add_child_autofree(Messages.new())
	messages.world = world
	messages.build_log(hud)
	messages.build_plate(hud)
	var mastery := "Mastery: Beast Slayer I. +5% damage against beasts."
	messages.log_lines([mastery], true, true)
	assert_eq(_chips(messages), [], "it waits out the card")
	world.hud.cards.card = false
	messages.update()
	assert_eq(_chips(messages), [mastery], "and is said where the beast fell")
	messages.clear()
	world.hud.cards.card = true
	messages.log_lines([mastery], true, true)
	world.map.id = "town"
	world.hud.cards.card = false
	messages.update()
	assert_eq(_chips(messages), [], "the hero gone from there: never said late")
