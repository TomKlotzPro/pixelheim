extends GutTest
## Nothing bought or taken by accident (PIX-486): the E that ends a talk,
## pressed again or held, does nothing for a moment, at a counter or in the
## world; and a talk left with Esc takes no quest.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const QUEST := "herbs_for_vex"
const VEX := "alchemist_vex"


## A counter: E buys.
class Counter:
	extends Screen
	var bought := 0

	func _command(event: InputEvent) -> Callable:
		if event.is_action_pressed("interact"):
			return func() -> void: bought += 1
		return Callable()


func after_each() -> void:
	Screen._quiet_until = 0
	get_tree().paused = false


func _press(action: StringName) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	return event


## A villager at the hero's right hand, whoever asks.
class BesideFolk extends Folk:
	var who := Npc.new()

	func beside() -> Dictionary:
		return {"npc": who.data, "side": Vector2i.RIGHT, "who": who}


## PIX-690: facing the projects board, Pip at the hero's side, the E cap
## stood over Pip while E opened the board: the cap gave the folk beside the
## first word, E the faced board. The cap stands over what E takes first, as
## E takes it (Interaction.interact): the faced board, then the folk.
func test_the_cap_stands_over_what_e_takes_first() -> void:
	var kept: ProgressionState = GameState.progression
	GameState.progression = ProgressionState.new()
	GameState.progression.prologue = Prologue.DONE
	# The bounty board has something on it: bare, it leaves E to the folk.
	GameState.progression.hunted.append("greymaw")
	var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
	world.map = MapData.new()
	world.map.id = "town"
	world.view = MapView.new(world.map, null)
	world.fx = WorldFx.new()
	world.night = Night.new()
	var folk := BesideFolk.new()
	world.folk = folk
	world.player = preload("res://test/bare_hero.gd").new()
	world.player_cell = Town.project_board() + Vector2i.DOWN
	world.player.facing = Vector2.UP
	# The world's own, as a feature's cap asks it (fishing's).
	var interaction := Interaction.new()
	world.interaction = interaction
	interaction.world = world
	interaction.prompt.build_prompt()
	interaction.prompt.update_prompt()
	assert_true(interaction.prompt.prompt_label.visible, "a cap over the board")
	assert_null(interaction.prompt.capped, "not over the villager beside")
	world.player.facing = Vector2.DOWN
	interaction.prompt.update_prompt()
	assert_eq(interaction.prompt.capped, folk.who, "facing away from it, over the villager")
	# Behind a board, in its own cell, it hides the hero: E is the board's
	# whichever way they face (the hint said E, and nothing came).
	for board: Vector2i in [Town.project_board(), Town.bounty_board()]:
		world.player_cell = board
		for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			world.player.facing = way
			interaction.prompt.update_prompt()
			assert_eq([interaction.facing_cell(), interaction.prompt.capped], [board, null], "behind %s, facing %s" % [board, way])
	folk.who.free()
	GameState.progression = kept


## « les coffre j'ai du me mettre derrière pour l'ouvrir »: a chest is taken
## from any side, whichever way the hero faces, with the cap over it; not from
## two cells off, nor round the corner of two walls.
func test_what_the_hand_takes_is_taken_from_any_side() -> void:
	var world: World = autofree(preload("res://test/bare_world.gd").new())
	world.map = MapData.new()
	world.map.id = "overworld"
	world.map.size = Vector2i(9, 9)
	for x in 9:
		for y in 9:
			world.map.grid[Vector2i(x, y)] = "grass"
	world.view = MapView.new(world.map, null)
	world.view.patches[Vector2i(4, 4)] = {"id": "test_patch", "item": "herb"}
	world.night = autofree(Night.new())
	world.player = autofree(preload("res://test/bare_hero.gd").new())
	var interaction: Interaction = autofree(Interaction.new())
	world.interaction = interaction
	interaction.world = world
	for y in range(3, 6):
		for x in range(3, 6):
			var from := Vector2i(x, y)
			world.player_cell = from
			world.player.position = MapView.center(from)
			assert_eq(interaction.things.at_hand(), Vector2i(4, 4), "from %s" % from)
	world.player_cell = Vector2i(6, 4)
	world.player.position = MapView.center(world.player_cell)
	assert_eq(interaction.things.at_hand(), Things.NOWHERE, "two cells off")
	world.player_cell = Vector2i(5, 5)
	world.player.position = MapView.center(world.player_cell)
	for wall: Vector2i in [Vector2i(4, 5), Vector2i(5, 4)]:
		world.map.grid[wall] = "wall"
	assert_eq(interaction.things.at_hand(), Things.NOWHERE, "round the corner of two walls")


## What the plate was asked to say.
class SaidMessages extends Messages:
	var said: Array[String] = []

	func flash(text: String, _holds := Callable()) -> void:
		said.append(text)


## PIX-692: E took the house door, a signpost, a gate or a lantern ahead of
## the villager beside, and the cap stood over the villager. E and the cap
## read one list (Things.rows): each of E's targets ahead of the folk,
## faced with a villager at the hero's side, is what E takes and wears the
## cap over its own column, the villager none; E said its line, not theirs.
## On the Night of Ash what waits for morning (a row's `later`) wears no
## cap, and the villager beside none either: E there only says it can wait.
func test_the_cap_and_e_take_the_same_target() -> void:
	var kept: ProgressionState = GameState.progression
	GameState.progression = ProgressionState.new()
	# A bare bounty board leaves E to the folk.
	GameState.progression.hunted.append("greymaw")
	var signs: Dictionary = GameState.post.signs.duplicate()
	GameState.post.signs["gate"] = "Bram"
	var targets: Array[Dictionary] = [
		{"kind": &"lantern", "map": "town", "at": Bells.lanterns()[0], "says": true},
		{"kind": &"house_door", "map": "town", "at": GameState.household.door(), "says": true},
		{"kind": &"project_board", "map": "town", "at": Town.project_board()},
		{"kind": &"bounty_board", "map": "town", "at": Town.bounty_board()},
		{"kind": &"note", "map": "wreck", "at": Vector2i(5, 5), "note": "The hull.", "says": true},
		{"kind": &"fixture", "map": "town_house", "at": Vector2i(5, 5), "over": "barrel"},
		{"kind": &"inn_bed", "map": "town_inn", "at": Vector2i(5, 5), "over": "bed"},
		{"kind": &"station", "map": "town_inn", "at": Vector2i(5, 5), "over": "hearth", "says": true},
		{"kind": &"signpost", "map": Routes.MAP, "at": Routes.cell_of(Routes.fork("gate")["at"]), "says": true},
		{"kind": &"gate", "map": "overworld", "at": Gates.cells_of(Gates.by_id("cliff"))[0], "gate": "cliff", "says": true},
		{"kind": &"patch", "map": "overworld", "at": Vector2i(5, 5), "patch": true},
	]
	var rows := (autofree(Things.new()) as Things).rows
	for night: bool in [false, true]:
		GameState.progression.prologue = 3 if night else Prologue.DONE
		GameState.progression.bells = Bells.NONE if night else Bells.LANTERNS
		for target in targets:
			if night and not rows[target["kind"]].has("later"):
				continue
			var at: Vector2i = target["at"]
			var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
			world.map = MapData.new()
			world.map.id = target["map"]
			world.view = MapView.new(world.map, null)
			if target.has("note"):
				world.map.notes[at] = target["note"]
			if target.has("over"):
				world.view.room["over"] = {at: target["over"]}
			if target.has("gate"):
				world.view.gates.append(Gates.by_id(target["gate"]))
			if target.has("patch"):
				world.view.patches[at] = {"id": "test_patch", "item": "herb"}
			world.fx = WorldFx.new()
			world.night = Night.new()
			world.night.world = world
			var messages := SaidMessages.new()
			world.messages = messages
			var folk := BesideFolk.new()
			world.folk = folk
			world.player = preload("res://test/bare_hero.gd").new()
			world.player_cell = at + Vector2i.DOWN
			world.player.facing = Vector2.UP
			var interaction := Interaction.new()
			world.interaction = interaction
			interaction.world = world
			interaction.prompt.build_prompt()
			var what := "%s%s" % [target["kind"], " on the Night of Ash" if night else ""]
			assert_eq(interaction.things.takes(at), target["kind"], "%s: what E takes" % what)
			interaction.prompt.update_prompt()
			assert_null(interaction.prompt.capped, "%s: no cap over the villager beside" % what)
			if night:
				assert_false(interaction.prompt.prompt_label.visible, "%s: no cap over it" % what)
			else:
				assert_true(interaction.prompt.prompt_label.visible, "%s: a cap" % what)
				var middle: float = (at.x + 0.5) * MapView.TILE
				assert_almost_eq(interaction.prompt.prompt_label.position.x + interaction.prompt.prompt_label.size.x / 2.0, middle, 1.0, "%s: over its column" % what)
			if night or target.has("says"):
				interaction.interact()
				assert_eq(messages.said.size(), 1, "%s: E said its line" % what)
				if night:
					assert_eq(messages.said[0], Prologue.later_line(), "%s: it can wait for morning" % what)
				assert_false(world.get_children().any(func(node: Node) -> bool: return node is DialogueBox), "%s: no talk with the villager" % what)
			folk.who.free()
	GameState.post.signs = signs
	GameState.progression = kept


func _counter() -> Counter:
	var screen := Counter.new()
	add_child_autofree(screen)
	return screen


func _talk() -> Node:
	var box := DialogueBox.new()
	box.npc = {"id": "nobody", "name": "Nobody", "lines": ["One.", "Two."]}
	add_child_autofree(box)
	return box


func _past_the_moment() -> void:
	for tick in roundi(Screen.SETTLE * Engine.physics_ticks_per_second) + 1:
		await get_tree().physics_frame


# ---- the E that ends a talk ------------------------------------------------------

func test_e_pressed_on_after_a_talk_does_not_buy() -> void:
	var box := _talk()
	box._unhandled_input(_press(&"interact"))
	box._unhandled_input(_press(&"interact"))
	assert_true(box.is_queued_for_deletion(), "the pages turn at once, and the last E ends it")
	assert_true(Screen.hushed(_press(&"interact")), "the world's E opens no counter yet")
	var counter := _counter()
	for press in 5:
		counter._unhandled_input(_press(&"interact"))
	assert_eq(counter.bought, 0, "E pressed over and over buys nothing")
	await _past_the_moment()
	counter._unhandled_input(_press(&"interact"))
	assert_eq(counter.bought, 1, "a press after a pause is meant")


func test_a_fresh_e_just_after_the_talks_end_does_not_buy() -> void:
	_talk().close()
	var counter := _counter()
	counter._unhandled_input(_press(&"interact"))
	assert_eq(counter.bought, 0, "a press, not an echo, inside the moment")


# ---- E at a reading pace ---------------------------------------------------------

func test_the_counter_opens_with_no_row_chosen() -> void:
	var kept_stall: String = GameState.trade.stall_shop
	var kept_gold: int = GameState.pack.gold
	var kept_items: Dictionary = GameState.pack.items.duplicate()
	GameState.trade.stall_shop = Economy.shop_at("town_shop")
	GameState.pack.gold = 30
	var counter: Screen = ShopScreen.new()
	add_child_autofree(counter)
	assert_true(counter.resting)
	assert_ne(counter.about.text, "", "its card says to choose, not a blank page")
	# Every press past the moment: a reader's pace, one E a second.
	counter._unhandled_input(_press(&"interact"))
	assert_false(counter.resting, "the first E chooses the first row")
	assert_eq(counter.selected, 0)
	assert_eq(GameState.pack.gold, 30, "and buys nothing")
	counter._unhandled_input(_press(&"interact"))
	assert_lt(GameState.pack.gold, 30, "E on a row chosen buys")
	GameState.trade.stall_shop = kept_stall
	GameState.pack.gold = kept_gold
	GameState.pack.items = kept_items


func test_up_or_down_first_chooses_the_first_row() -> void:
	var kept_stall: String = GameState.trade.stall_shop
	GameState.trade.stall_shop = Economy.shop_at("town_shop")
	var counter: Screen = ShopScreen.new()
	add_child_autofree(counter)
	counter._unhandled_input(_press(&"move_down"))
	assert_false(counter.resting)
	assert_eq(counter.selected, 0, "chosen, not passed over")
	counter._unhandled_input(_press(&"move_down"))
	assert_eq(counter.selected, 4, "the good under it, a board down")
	GameState.trade.stall_shop = kept_stall


func test_a_ledger_opens_with_no_row_chosen() -> void:
	var kept: int = GameState.pack.gold
	GameState.pack.gold = 100
	var bank: Screen = BankScreen.new()
	add_child_autofree(bank)
	bank._unhandled_input(_press(&"interact"))
	assert_eq(GameState.pack.gold, 100, "the first E only chooses")
	assert_false(bank.resting)
	GameState.pack.gold = kept


## PIX-601: the empty bounty board's footer offered "W S choose" and
## "E where" over "No notices yet"; with no row there is only Esc.
func test_an_empty_ledger_offers_only_esc() -> void:
	var empty: LedgerScreen = LedgerScreen.new()
	add_child_autofree(empty)
	assert_true(empty.rows.is_empty())
	assert_eq(empty._footer(), "Esc  close")
	var bank: LedgerScreen = BankScreen.new()
	add_child_autofree(bank)
	assert_false(bank.rows.is_empty())
	assert_string_contains(bank._footer(), "choose", "a list to choose from says so")


## PIX-614: a cost the hero can pay stood in red, the colour of "Short by".
func test_a_payable_cost_is_in_ink() -> void:
	var kept := GameState.pack.gold
	GameState.pack.gold = 20000
	var bank: LedgerScreen = BankScreen.new()
	add_child_autofree(bank)
	var costs := bank.sheet("list").find_children("*", "Label", true, false).filter(func(label: Label) -> bool: return label.text == Text.thousands(int(Town.bank("ventureCost"))))
	assert_false(costs.is_empty(), "the bank's costs")
	for cost: Label in costs:
		assert_eq(cost.get_theme_color("font_color"), UiStyle.INK, "%s in ink" % cost.text)
	GameState.pack.gold = kept


func test_morvaxs_question_waits_for_an_arrow() -> void:
	var ask: Screen = ThroneScreen.new()
	add_child_autofree(ask)
	assert_eq(ask.info.text, String(Homecoming.data()["waiting"]), "no answer's outcome said before one is chosen")
	ask._unhandled_input(_press(&"interact"))
	ask._unhandled_input(_press(&"interact"))
	assert_true(ask.resting, "E chooses no answer")
	assert_false(ask.is_queued_for_deletion(), "and gives none")
	ask._unhandled_input(_press(&"move_down"))
	assert_string_contains(ask.info.text, String(Homecoming.choices()[0]["detail"]))
	ask._unhandled_input(_press(&"interact"))
	assert_true(ask.is_queued_for_deletion(), "E on an answer chosen gives it")


func test_the_stats_and_the_board_open_on_a_row() -> void:
	var board := BountyScreen.new()
	add_child_autofree(board)
	assert_false(board.resting, "no talk's E opens it, and its card speaks of its row")
	var stats := StatsScreen.new()
	add_child_autofree(stats)
	assert_eq(stats.named.text, "Strength", "no talk's E opens it, and its card speaks of the weapon's stat")


func test_esc_and_the_arrows_are_never_held_back() -> void:
	Screen.hush()
	assert_false(Screen.hushed(_press(&"ui_cancel")))
	assert_false(Screen.hushed(_press(&"move_down")))
	var counter := _counter()
	counter._unhandled_input(_press(&"ui_cancel"))
	assert_true(counter.is_queued_for_deletion(), "Esc closes it at once")


# ---- a talk left with Esc --------------------------------------------------------

func test_a_talk_left_on_its_first_line_takes_no_quest() -> void:
	var state: Node = autofree(GameStateScript.new())
	var said: Array[String] = []
	state.message.connect(func(text: String) -> void: said.append(text))
	state.questing.finish_dialogue(VEX, false)
	assert_false(state.progression.quests.has(QUEST), "left with Esc: not taken")
	assert_eq(said, [] as Array[String], "and nothing said of it")
	assert_true(Quests.awaits_word(VEX, state.progression.quests, state.pack.items, state.questing.quest_open), "she still asks")
	state.questing.finish_dialogue(VEX)
	assert_eq(state.progression.quests[QUEST], {"progress": 0, "done": false}, "heard to the end: taken")


func test_a_talk_left_still_hands_in_what_is_ready() -> void:
	var state: Node = autofree(GameStateScript.new())
	state.questing.finish_dialogue(VEX)
	state.progression.quests[QUEST]["progress"] = 1
	state.questing.finish_dialogue(VEX, false)
	assert_true(state.progression.quests[QUEST]["done"], "the hero came to hand it in")


func test_the_box_says_whether_it_was_heard_out() -> void:
	var quests: Dictionary = GameState.progression.quests
	var before := quests.duplicate(true)
	var box := DialogueBox.new()
	box.npc = {"id": VEX, "name": "Alchemist Vex", "lines": ["One.", "Two.", "Three."]}
	add_child_autofree(box)
	box._unhandled_input(_press(&"ui_cancel"))
	assert_true(box.is_queued_for_deletion(), "Esc leaves on line 1 of 3")
	assert_eq(quests, before, "and takes nothing")


func test_marens_tin_left_with_esc_stays_shut() -> void:
	var state: Node = autofree(GameStateScript.new())
	state.progression.prologue = Prologue.DONE
	assert_true(Letters.tin_waits(state.progression), "the tin waits")
	var said: Array[String] = []
	state.message.connect(func(text: String) -> void: said.append(text))
	state.questing.finish_dialogue("elder", false)
	assert_true(Letters.tin_waits(state.progression), "left with Esc: still shut")
	assert_eq(state.progression.quests, {}, "no letter, no ask taken")
	assert_eq(said, [] as Array[String])
	state.questing.finish_dialogue("elder")
	assert_false(Letters.tin_waits(state.progression), "heard to the end: opened")
	assert_false(state.progression.quests.is_empty())


func test_marens_confession_left_with_esc_stays_untold() -> void:
	var state: Node = autofree(GameStateScript.new())
	state.progression.prologue = Prologue.DONE
	state.mark_seen(Letters.scene_id())
	state.progression.quests[Relics.quest_id()] = {"progress": 4, "done": true}
	assert_true(Letters.fifth_due(state.progression, state.settlement), "her confession is due")
	state.questing.finish_dialogue("elder", false)
	assert_true(Letters.fifth_due(state.progression, state.settlement), "left with Esc: still to tell")
	assert_false(state.progression.quests.has(Letters.fifth_quest()["id"]), "and the fifth letter not given")


# ---- a click on the talk's own window (PIX-504) ----------------------------------

## A left click as the player's lands, through the viewport, at `at`.
func _click(at: Vector2) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = at
	event.global_position = at
	get_viewport().push_input(event, true)


func test_a_click_on_the_talks_own_window_turns_the_page() -> void:
	var box := DialogueBox.new()
	box.npc = {"id": "nobody", "name": "Nobody", "lines": ["One.", "Two.", "Three."]}
	add_child_autofree(box)
	await get_tree().process_frame
	_click(box.panel.get_global_rect().get_center())
	assert_eq(box.page, 1, "on the window, as beside it")
	_click(Vector2(4, 4))
	assert_eq(box.page, 2, "and beside it still")


func test_a_click_beside_a_question_answers_nothing() -> void:
	var picked := []
	var box := DialogueBox.new()
	box.npc = {"id": "nobody", "name": "Nobody", "lines": ["Well?"]}
	box.choices = ["Yes", "No"]
	box.on_choice = func(index: int) -> void: picked.append(index)
	add_child_autofree(box)
	await get_tree().process_frame
	_click(box.panel.get_global_rect().get_center())
	assert_eq(picked, [], "only a click on an answer gives it")
	assert_false(box.is_queued_for_deletion(), "and the question waits")


## E on a question did nothing at all until an arrow had lit an answer: it shows them now,
## and still gives none.
func test_e_on_a_question_shows_its_answers() -> void:
	var picked := []
	var box := DialogueBox.new()
	box.npc = {"id": "nobody", "name": "Nobody", "lines": ["Well?"]}
	box.choices = ["Yes", "No"]
	box.on_choice = func(index: int) -> void: picked.append(index)
	add_child_autofree(box)
	box._unhandled_input(_press(&"interact"))
	assert_true(box._hop != null and box._hop.is_running(), "they hop")
	box._unhandled_input(_press(&"interact"))
	assert_eq([picked, box.choice_focus], [[], -1], "and wait, however often it comes")


## PIX-614: a question's footer said only "Esc not yet".
func test_a_questions_footer_names_the_keys_that_answer() -> void:
	var box := DialogueBox.new()
	box.npc = {"id": "nobody", "name": "Nobody", "lines": ["Well?"]}
	box.choices = ["Yes", "No"]
	add_child_autofree(box)
	var words := PackedStringArray()
	PlayBridge.words(box.hints, words)
	for word: String in ["choose", "not yet"]:
		assert_has(words, word)
	assert_does_not_have(words, "answer", "E gives none while no answer is lit")
	box._choose(1)
	words.clear()
	PlayBridge.words(box.hints, words)
	for word: String in ["choose", "answer", "not yet"]:
		assert_has(words, word)


## PIX-600: the reply to an answer (Bertil's "Right. Beams can come from
## somewhere else...") stood only in the Quest complete plate, the box shut.
func test_an_answers_reply_is_the_talks_last_line() -> void:
	var picked := []
	var closed := []
	var box := DialogueBox.new()
	box.npc = {"id": "nobody", "name": "Nobody", "lines": ["Well?"]}
	box.choices = ["Yes", "No"]
	box.replies = ["Good.", "A pity."]
	box.on_choice = func(index: int) -> void: picked.append(index)
	add_child_autofree(box)
	await get_tree().process_frame
	var heard := func(who: String) -> void: closed.append(who)
	GameState.dialogue_closed.connect(heard)
	box._pick(1)
	assert_eq([picked, closed], [[1], []], "answered, and the talk goes on")
	assert_eq([box.text.text, box.choices, box.answers.get_child_count()], ["A pity.", [], 0], "their reply, the answers gone")
	assert_false(box.is_queued_for_deletion())
	box._advance()
	assert_eq(closed, ["nobody"], "E closes it as any talk")
	assert_true(box.is_queued_for_deletion())
	GameState.dialogue_closed.disconnect(heard)


## PIX-504: Maren's story of a relic, left on its first line (Esc, a step
## away), was marked told and never offered again.
func test_marens_relic_story_left_early_is_told_again() -> void:
	var kept: ProgressionState = GameState.progression
	GameState.progression = ProgressionState.new()
	GameState.progression.prologue = Prologue.DONE
	GameState.progression.story_seen.assign([Letters.scene_id()])
	GameState.progression.hunted.assign(["tidecaller"])
	var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
	var interaction: Interaction = autofree(Interaction.new())
	interaction.world = world
	var maren := {"id": "elder", "name": "Maren", "lines": ["Hm."]}
	interaction.talks.talk(maren)
	var box: Node = world.get_child(-1)
	assert_eq(box.npc["lines"], Story.elder_story([], ["tidecaller"])["lines"], "Tam's ladle")
	box._unhandled_input(_press(&"ui_cancel"))
	assert_false(GameState.has_seen("maren_tam"), "left on its first line: not told")
	interaction.talks.talk(maren)
	box = world.get_child(-1)
	assert_eq(box.npc["lines"].size(), 3, "so she tells it again")
	for line in 3:
		box._unhandled_input(_press(&"interact"))
	assert_true(GameState.has_seen("maren_tam"), "heard out: told, once")
	GameState.progression = kept


## PIX-665: Esc on Barker Jory's first line, or a step away, opened the ring
## toss anyway, and the mayor's talk his ledger: what a talk leads to opens
## only once it is heard to its end, as its quest is taken (PIX-486).
func test_a_talk_left_early_opens_nothing() -> void:
	var kept: ProgressionState = GameState.progression
	GameState.progression = ProgressionState.new()
	GameState.progression.prologue = Prologue.DONE
	var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
	var interaction: Interaction = autofree(Interaction.new())
	interaction.world = world
	var opened := func() -> Array:
		return world.get_children().filter(func(node: Node) -> bool: return (node is RingTossScreen or node is TownHallScreen) and not node.is_queued_for_deletion())
	for npc: Dictionary in [Npcs.festival_barker(), Npcs.by_id("mayor", [])]:
		for left: StringName in [&"ui_cancel", &"move_down"]:
			interaction.talks.talk(npc)
			var box: DialogueBox = world.get_child(-1)
			assert_gt(box.npc["lines"].size(), 1, "%s says more than a line" % npc["id"])
			box._unhandled_input(_press(left))
			assert_true(box.is_queued_for_deletion(), "%s on the first line leaves %s" % [left, npc["id"]])
			assert_eq(opened.call(), [], "and opens nothing")
		interaction.talks.talk(npc)
		var heard: DialogueBox = world.get_child(-1)
		for line: String in heard.npc["lines"]:
			heard._unhandled_input(_press(&"interact"))
		var screens: Array = opened.call()
		assert_eq(screens.size(), 1, "%s heard out opens his screen" % npc["id"])
		for screen: Screen in screens:
			screen.close()
		# Gone from the top, so the next talk takes the keys.
		await get_tree().process_frame
	GameState.progression = kept


## PIX-671: Esc on Maren's first line on the Night of Ash opened the dawn, the
## letter never handed over, and on Sela's it gave the cap: a survivor's talk
## moves the night on only heard out; left early, the step waits.
func test_the_nights_talks_left_early_leave_the_night_where_it_was() -> void:
	var tellers := {Prologue.BRAM: "villager_bram", Prologue.SELA: "innkeeper", Prologue.MAREN: "elder"}
	for step: int in tellers:
		var who: String = tellers[step]
		var state: Node = autofree(GameStateScript.new())
		state.progression.prologue = step
		state.pack.add_item("chancellors_letter")
		var held := func() -> Array: return [state.progression.prologue, state.pack.gear.size(), int(state.pack.items.get("chancellors_letter", 0))]
		var before: Array = held.call()
		var dawns := []
		state.prologue_dawn.connect(func() -> void: dawns.append(who))
		state.questing.finish_dialogue(who, false)
		assert_eq([held.call(), dawns], [before, []], "%s left early: nothing moves, no cap, no dawn" % who)
		state.questing.finish_dialogue(who)
		assert_ne([held.call(), dawns], [before, []], "%s heard out: the night moves on" % who)


## PIX-671: a letter's answer left on its first line handed the letter over
## (Morvax's shook the mountain): it is theirs only once heard out.
func test_a_letter_left_early_stays_in_the_satchel() -> void:
	var state: Node = autofree(GameStateScript.new())
	state.progression.prologue = Prologue.DONE
	var letter: Dictionary = Letters.all()[0]
	var item := String(letter["objective"]["itemId"])
	var to := String(letter["objective"]["to"])
	state.progression.quests[letter["id"]] = {"progress": 0, "done": false}
	state.pack.add_item(item)
	assert_eq(state.questing.letter_for(to), letter, "%s is owed it" % to)
	state.questing.finish_dialogue(to, false)
	assert_eq([state.progression.quests[letter["id"]]["done"], int(state.pack.items.get(item, 0))], [false, 1], "left early: still carried")
	state.questing.finish_dialogue(to)
	assert_eq([state.progression.quests[letter["id"]]["done"], int(state.pack.items.get(item, 0))], [true, 0], "heard out: delivered")


## PIX-671: an answer's page read where it was written (Hale's order book),
## left on its first line, was kept as read, a main quest step skipped.
func test_a_page_left_early_is_read_again() -> void:
	var kept: ProgressionState = GameState.progression
	GameState.progression = ProgressionState.new()
	GameState.progression.prologue = Prologue.DONE
	var reading: Dictionary = Letters.readings().filter(func(entry: Dictionary) -> bool: return entry.has("quest"))[0]
	GameState.progression.quests[reading["quest"]["id"]] = {"progress": 1, "done": true}
	var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
	var interaction: Interaction = autofree(Interaction.new())
	interaction.world = world
	interaction.things.read(reading)
	var box: DialogueBox = world.get_child(-1)
	assert_gt(box.npc["lines"].size(), 1, "a page of more than a line")
	box._unhandled_input(_press(&"ui_cancel"))
	assert_false(GameState.has_seen(reading["sceneId"]), "left on its first line: not read")
	interaction.things.read(reading)
	box = world.get_child(-1)
	for line: String in box.npc["lines"]:
		box._unhandled_input(_press(&"interact"))
	assert_true(GameState.has_seen(reading["sceneId"]), "read to its end: kept")
	GameState.progression = kept


## PIX-671: a talk nobody can tell again (a foe standing down, the quake
## after Morvax's letter) can't be left: Esc and a step do nothing, the
## footer names E alone, and only E through it closes it, heard out.
func test_a_talk_that_must_be_heard_cannot_be_left() -> void:
	var closed := []
	var heard := func(who: String) -> void: closed.append([who, GameState.questing.heard_out])
	GameState.dialogue_closed.connect(heard)
	var box := DialogueBox.new()
	box.npc = {"id": "nobody", "name": "Nobody", "lines": ["One.", "Two."]}
	box.must_hear = true
	add_child_autofree(box)
	var words := PackedStringArray()
	PlayBridge.words(box.hints, words)
	assert_has(words, "next")
	assert_does_not_have(words, "leave", "no Esc named")
	for left: StringName in [&"ui_cancel", &"menu", &"move_down", &"move_left"]:
		box._unhandled_input(_press(left))
	assert_false(box.is_queued_for_deletion(), "still open")
	assert_eq([box.page, closed], [0, []], "on its first line")
	box._unhandled_input(_press(&"interact"))
	box._unhandled_input(_press(&"interact"))
	assert_true(box.is_queued_for_deletion(), "E through it closes it")
	assert_eq(closed, [["nobody", true]], "heard out")
	GameState.dialogue_closed.disconnect(heard)


## PIX-676: on a talk's last line the footer says « E close » alone, and Esc
## or a step there left it unheard, a quest asked there not taken: all of it
## read, leaving there is hearing it out, as E is; on a line before, it is
## still leaving early.
func test_esc_or_a_step_on_the_last_line_is_heard_out() -> void:
	var closed := []
	var heard := func(_who: String) -> void: closed.append(GameState.questing.heard_out)
	GameState.dialogue_closed.connect(heard)
	for left: StringName in [&"ui_cancel", &"menu", &"move_down", &"move_left"]:
		for lines: Array in [["One.", "Two."], ["One."]]:
			for turned in lines.size():
				closed.clear()
				var box := DialogueBox.new()
				box.npc = {"id": "nobody", "name": "Nobody", "lines": lines}
				add_child_autofree(box)
				for line in turned:
					box._unhandled_input(_press(&"interact"))
				box._unhandled_input(_press(left))
				assert_true(box.is_queued_for_deletion(), "%s on line %d of %d leaves" % [left, turned + 1, lines.size()])
				assert_eq(closed, [turned == lines.size() - 1], "%s on line %d of %d: heard out only on the last" % [left, turned + 1, lines.size()])
	GameState.dialogue_closed.disconnect(heard)


## PIX-676: what a talk leads to opens from its last line left with Esc or a
## step as from E (Barker Jory's ring toss, the mayor's ledger).
func test_a_talk_left_on_its_last_line_leads_on() -> void:
	var kept: ProgressionState = GameState.progression
	GameState.progression = ProgressionState.new()
	GameState.progression.prologue = Prologue.DONE
	var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
	var interaction: Interaction = autofree(Interaction.new())
	interaction.world = world
	var opened := func() -> Array:
		return world.get_children().filter(func(node: Node) -> bool: return (node is RingTossScreen or node is TownHallScreen) and not node.is_queued_for_deletion())
	for npc: Dictionary in [Npcs.festival_barker(), Npcs.by_id("mayor", [])]:
		for left: StringName in [&"ui_cancel", &"move_down"]:
			interaction.talks.talk(npc)
			var box: DialogueBox = world.get_child(-1)
			for line in box.npc["lines"].size() - 1:
				box._unhandled_input(_press(&"interact"))
			box._unhandled_input(_press(left))
			var screens: Array = opened.call()
			assert_eq(screens.size(), 1, "%s on %s's last line opens his screen" % [left, npc["id"]])
			for screen: Screen in screens:
				screen.close()
			await get_tree().process_frame
	GameState.progression = kept


## PIX-571: a hand-in talk says the giver's thanks, so the plate at its close
## doesn't; but the talk that hands Maren the four relics is Liane's story,
## and her thanks were then said nowhere. They end the story; left before
## them (Esc), the plate has them. Once, either way.
func test_marens_thanks_for_the_relics_are_said_after_her_story() -> void:
	var kept := [GameState.hero, GameState.pack, GameState.progression]
	var thanks: String = Quests.by_id("maren_relics")["completed"]
	for heard: bool in [true, false]:
		var lent: Node = autofree(GameStateScript.new())
		lent.new_game("Robin", "warrior")
		GameState.hero = lent.hero
		GameState.pack = lent.pack
		GameState.progression = lent.progression
		GameState.progression.prologue = Prologue.DONE
		GameState.progression.story_seen.assign([Letters.scene_id()])
		GameState.progression.hunted.assign(["rimefang"])
		GameState.progression.quests["maren_relics"] = {"progress": 0, "done": false}
		for relic: Dictionary in Relics.all():
			GameState.pack.add_item(relic["itemId"])
		var said: Array[String] = []
		var hear := func(text: String) -> void: said.append(text)
		GameState.message.connect(hear)
		var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
		var interaction: Interaction = autofree(Interaction.new())
		interaction.world = world
		interaction.talks.talk({"id": "elder", "name": "Maren", "lines": ["Hm."]})
		var box: Node = world.get_child(-1)
		assert_eq(box.npc["lines"], Array(Story.elder_story([], ["rimefang"])["lines"]) + [thanks], "Liane's story, then her thanks")
		if heard:
			for line: String in box.npc["lines"]:
				box._unhandled_input(_press(&"interact"))
		else:
			box._unhandled_input(_press(&"ui_cancel"))
		GameState.message.disconnect(hear)
		assert_true(GameState.progression.quests["maren_relics"]["done"], "the relics are handed in")
		assert_eq("\n".join(said).contains(thanks), not heard, "heard %s: her thanks on the plate only when the talk didn't reach them" % heard)
	GameState.hero = kept[0]
	GameState.pack = kept[1]
	GameState.progression = kept[2]


## PIX-571: thanks read in the talk aren't said again on the plate, even when
## the hero leaves on that one line with Esc (`take` false).
func test_thanks_read_in_the_talk_are_not_repeated_on_the_plate() -> void:
	var state: Node = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.progression.quests["slime_trouble"] = {"progress": 3, "done": true}  # Bram asks after the slimes
	state.pack.items.erase("cheese_wheel")
	state.questing.resolve_quests("villager_bram")
	state.pack.add_item("cheese_wheel")
	state.questing.thanked = "cheese_run"
	assert_eq(state.questing.resolve_quests("villager_bram", false), "Quest complete: The Cheese Run. +25 gold, +10 XP.")


## A boss stands before its hoard: the chest's cap hung over the boss all
## through the fight. It waits until no foe has the boss's bar.
func test_a_hoards_cap_waits_out_the_boss() -> void:
	var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
	world.map = MapData.new()
	world.map.id = "seacave_grotto"
	world.view = MapView.new(world.map, null)
	world.hud = Hud.new()
	world.hud.boss_bar = add_child_autofree(preload("res://scripts/boss_bar.gd").new())
	var interaction := Interaction.new()
	world.interaction = interaction
	interaction.world = world
	assert_true(interaction.things.cap_over(&"chest", Vector2i(5, 5)).has_area(), "a cap over a chest")
	world.hud.boss_bar.modulate.a = 1.0
	assert_false(interaction.things.cap_over(&"chest", Vector2i(5, 5)).has_area(), "none while a boss has the bar")
	assert_true(interaction.things.cap_over(&"gate", Vector2i(5, 5)).has_area(), "what a fight is won with keeps its own")


## Sela's rum, found before she spoke of it, was thanked and paid for in one
## word: she says what it is first.
func test_a_thing_found_unasked_is_asked_for_before_its_thanks() -> void:
	var kept: ProgressionState = GameState.progression
	var items: Dictionary = GameState.pack.items.duplicate()
	GameState.progression = ProgressionState.new()
	GameState.progression.prologue = Prologue.DONE
	GameState.progression.quests = {"slime_trouble": {"progress": 3, "done": true}, "maren_relics": {"progress": 0, "done": false}}
	GameState.pack.items["smugglers_rum"] = 1
	var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
	world.map = MapData.new()
	var interaction: Interaction = autofree(Interaction.new())
	interaction.world = world
	var rum := Quests.by_id("sela_rum")
	for taken: bool in [false, true]:
		if taken:
			GameState.progression.quests["sela_rum"] = {"progress": 0, "done": false}
		interaction.talks.talk(Npcs.by_id("innkeeper", []))
		var box: DialogueBox = world.get_child(-1)
		assert_eq(box.npc["lines"], [rum["completed"]] if taken else [rum["accepted"], rum["completed"]])
		box.free()
	GameState.progression = kept
	GameState.pack.items.assign(items)
