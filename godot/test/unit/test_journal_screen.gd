extends GutTest
## The journal (PIX-239), driven as a player would: what you're on now on the
## slip in the words of the Next line, the threads beside it, and
## choosing which to follow - the arrows and E, the pad's D-pad and A,
## pointing and clicking. Liane's pages and the feats a tab away. Played on
## a throwaway hero lent to GameState, given back after each test.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var screen: Node
var _lent: Node
var _kept := {}


func before_each() -> void:
	Controls.apply({})
	_kept = {
		"hero": GameState.hero, "pack": GameState.pack, "settlement": GameState.settlement,
		"progression": GameState.progression, "dirty": GameState.dirty,
	}
	_lent = GameStateScript.new()
	_lent.new_game("Robin", "warrior")
	GameState.hero = _lent.hero
	GameState.pack = _lent.pack
	GameState.settlement = _lent.settlement
	GameState.progression = _lent.progression
	# The harness's `journal`: the slimes part done, the cheese ready, the
	# rum; Maren's relics and the Black Seam carrying the story.
	GameState.progression.quests.merge({
		"slime_trouble": {"progress": 2, "done": false},
		"cheese_run": {"progress": 0, "done": false},
		"maren_relics": {"progress": 0, "done": false},
		"garrick_seam": {"progress": 0, "done": false},
		"sela_rum": {"progress": 0, "done": false},
	})


## A bounty up: the ladle won posts Old Greymaw's notice (PIX-170).
func _bounty_up() -> void:
	GameState.progression.hunted.append("tidecaller")


func after_each() -> void:
	if is_instance_valid(screen):
		screen.close()
	screen = null
	for key: String in ["hero", "pack", "settlement", "progression"]:
		GameState.set(key, _kept[key])
	GameState.dirty = _kept["dirty"]
	_lent.free()
	Controls.pad = false
	await get_tree().process_frame
	get_tree().paused = false


func _open(tab := "") -> Node:
	screen = JournalScreen.new()
	if tab != "":
		screen.tab = tab
	add_child(screen)
	return screen


func _key(keycode: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.keycode = keycode
	event.pressed = true
	screen._unhandled_input(event)


func _pad(button: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = true
	screen._unhandled_input(event)


func _click(control: Control, at := Vector2.ZERO) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = at
	control.gui_input.emit(event)


## The list's own room, and where row `index` stands in it.
func _list() -> Control:
	return screen.content.get_node("rows")


func _in_list(index: int) -> Vector2:
	var row: Dictionary = screen.list.standing.filter(func(shown: Dictionary) -> bool: return shown["index"] == index)[0]
	return Vector2(60, row["mid"] * Book.PX - _list().position.y)


func _lead() -> Dictionary:
	return Bearing.active(GameState.progression, GameState.settlement, GameState.pack.items)


func _row_of(id: String) -> int:
	return screen.quests.rows.map(func(row: Dictionary) -> String: return row["id"]).find(id)


## The threads a bow is tied on, of the rows that show.
func _marked() -> Array:
	var bows: Array = screen.over.get_children().filter(func(node: Node) -> bool: return node is TextureRect and node.texture == Book.texture("shared/bow"))
	return screen.list.standing.filter(func(row: Dictionary) -> bool:
		return bows.any(func(bow: Control) -> bool: return bow.position.x > 600.0 and absf(bow.get_rect().get_center().y - row["mid"] * Book.PX) < 6.0)
	).map(func(row: Dictionary) -> String: return screen.quests.rows[row["index"]]["id"])


func test_the_top_says_what_the_line_above_the_dock_says() -> void:
	_open()
	var lead := _lead()
	assert_true(lead["main"], "nothing chosen: the main story leads")
	assert_eq(_flat(screen.map.now_step), lead["step"], "the step, word for word")
	assert_string_starts_with(Bearing.line(lead), _flat(screen.map.now_step), "as the Next line begins")
	assert_eq(screen.quests.followed, Journal.STORY)
	assert_eq(_marked(), [Journal.STORY], "the story's row is marked followed")
	assert_eq(screen.selected, 0, "and chosen")


func test_the_keys_choose_and_e_follows() -> void:
	_open()
	var slimes := _row_of("slime_trouble")
	for i in slimes:
		_key(KEY_S)
	assert_eq(screen.selected, slimes)
	for word: String in String(screen.quests.rows[slimes]["detail"]).replace("(", "").replace(")", "").split(" "):
		assert_true(_says(word), "the card says what was asked, by whom and where: %s" % word)
	assert_eq(GameState.progression.tracked, "", "choosing isn't following")
	_key(KEY_E)
	assert_eq(GameState.progression.tracked, "slime_trouble", "E follows it")
	assert_true(GameState.dirty, "and the save will keep it")
	assert_eq(_marked(), ["slime_trouble"], "the mark moves to it")
	assert_eq(_flat(screen.map.now_step), _lead()["step"], "the slip turns to it")
	assert_eq(_lead()["quest_id"], "slime_trouble", "and so does the Next line")
	assert_eq(_flat(screen.map.now_place), _lead()["place"], "with where to go")
	assert_eq(screen.map.now_count.text, "2/3", "and how far along it is")


func test_following_the_story_again_follows_nothing_else() -> void:
	GameState.progression.tracked = "sela_rum"
	_open()
	assert_eq(screen.selected, _row_of("sela_rum"), "the journal opens on the thread followed")
	_key(KEY_W)
	while screen.selected != 0:
		_key(KEY_W)
	_key(KEY_ENTER)
	assert_eq(GameState.progression.tracked, "", "the main story again")
	assert_eq(_marked(), [Journal.STORY])


func test_up_from_the_first_wraps_to_the_last() -> void:
	_bounty_up()
	_open()
	_key(KEY_UP)
	assert_eq(screen.selected, screen.quests.rows.size() - 1)
	assert_eq(screen.quests.rows[screen.selected]["group"], "bounties", "the board's notice comes last")


func test_the_pad_chooses_and_a_follows() -> void:
	_bounty_up()
	_open()
	_pad(JOY_BUTTON_DPAD_UP)
	_pad(JOY_BUTTON_A)
	assert_eq(GameState.progression.tracked, "greymaw", "a bounty followed")
	assert_eq(_lead()["named"], "greymaw")
	assert_string_contains(_flat(screen.map.now_step), Hunts.named("greymaw")["name"])


func test_pointing_chooses_and_a_click_follows() -> void:
	_open()
	var cheese := _row_of("cheese_run")
	screen.choose(cheese)
	screen.choose(cheese - 1)
	var point := InputEventMouseMotion.new()
	point.position = _in_list(cheese)
	_list().gui_input.emit(point)
	assert_eq(screen.selected, cheese, "pointing chooses")
	assert_eq(GameState.progression.tracked, "")
	_click(_list(), _in_list(cheese))
	assert_eq(GameState.progression.tracked, "cheese_run", "a click follows")
	assert_eq(_marked(), ["cheese_run"])


## Under a thumb a press chooses, and a second on the one chosen follows it.
func test_a_tap_chooses_and_a_second_follows() -> void:
	Touch.forced = true
	_open()
	var relics := _row_of("maren_relics")
	_click(_list(), _in_list(relics))
	assert_eq(screen.selected, relics)
	assert_eq(GameState.progression.tracked, "", "one tap reads its card")
	_click(_list(), _in_list(relics))
	assert_eq(GameState.progression.tracked, "maren_relics", "the second follows")
	Touch.forced = false


func test_ready_says_so_on_the_slip_and_on_its_row() -> void:
	GameState.progression.tracked = "cheese_run"
	_open()
	assert_eq(screen.map.now_count.text, Text.t("READY"), "READY on the slip")
	assert_string_starts_with(_flat(screen.map.now_step), "Hand it in to", "and to whom")
	assert_false(screen.map.now_step.text.ends_with("."), "no full stop before the place (PIX-601)")
	var on_list: Array = screen.listed.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	assert_has(on_list, Text.t("READY").to_lower(), "and on its row")
	assert_has(on_list, "25 gold, 10 XP", "with what it pays (PIX-446)")
	assert_true(_says(Quests.pay(Quests.by_id("cheese_run"))), "and in full on its card")


func test_the_tabs_turn_and_hold_the_letters_and_feats() -> void:
	_open()
	_key(KEY_D)
	assert_eq(screen.tab, "people")
	assert_null(screen.map.now_step, "the quests' top is the quests'")
	_key(KEY_D)
	assert_eq(screen.tab, "letters")
	_key(KEY_D)
	assert_eq(screen.tab, "ladder")
	_key(KEY_D)
	assert_eq(screen.tab, "finds")
	_key(KEY_D)
	assert_eq(screen.tab, "feats")
	_key(KEY_D)
	assert_eq(screen.tab, "quests", "round again")
	_click(screen.tabs_row.get_child(5))
	assert_eq(screen.tab, "feats", "a click on a tab opens it")
	_key(KEY_E)
	assert_eq(GameState.progression.tracked, "", "E follows nothing off the quests")


func test_the_old_chapters_open_their_new_pages() -> void:
	_open("story")
	assert_eq(screen.tab, "letters", "Story was Liane's pages, and they're under the letters now")
	screen.close()
	_open("pages")
	assert_eq(screen.tab, "letters", "so are Liane's pages")
	screen.close()
	_open("bounties")
	assert_eq(screen.tab, "quests", "the bounties are threads among the rest")


## The Letters page opens on the letter to deliver now, the others a line
## each, and W/S or a click open another.
func test_the_letters_open_one_at_a_time() -> void:
	GameState.questing.open_tin()
	GameState.questing.deliver("saltmere_wenna")
	GameState.questing.deliver("mines_pell")
	_open("letters")
	assert_eq(screen.pages.size(), 5, "four letters and the fifth, in the satchel's order")
	assert_eq(_opened(), [2], "Hale's, the next to deliver")
	assert_true(_shown(Quests.by_id("letter_hale")["brief"]), "and what to do with it")
	assert_false(_shown(Quests.by_id("letter_wenna")["letter"][0]), "Wenna's is folded")
	_key(KEY_W)
	_key(KEY_W)
	assert_eq(_opened(), [0])
	assert_true(_shown(Quests.by_id("letter_wenna")["letter"][0]), "opened, it reads")
	_key(KEY_W)
	assert_eq(_opened(), [0], "nothing over the first")
	_click(_letter_room(4))
	assert_eq(_opened(), [4], "a click opens the fifth")


## All told, the last letter is the one open.
func test_a_finished_hero_opens_on_the_last_letter() -> void:
	GameState.questing.open_tin()
	for who: String in ["saltmere_wenna", "mines_pell", "greyhold_ulla", "frost_aske"]:
		GameState.questing.deliver(who)
	GameState.progression.quests["letter_morvax"] = {"progress": 1, "done": true}
	_open("letters")
	assert_eq(_opened(), [screen.pages.size() - 1])


## The letter pulled out of the tin, its words on the right page.
func _opened() -> Array:
	return [screen.selected] if not screen.pages.is_empty() else []


func _letter_room(at: int) -> Control:
	return screen.content.get_children().filter(func(node: Node) -> bool: return node is Control and node.mouse_default_cursor_shape == Control.CURSOR_POINTING_HAND)[at]


## A label's words, on one line however they broke.
func _flat(label: Label) -> String:
	return label.text.replace("\n", " ")


## Whether the page says `text`.
func _shown(text: String) -> bool:
	return _says(text)


## Every Label's words on the page shown.
func _words() -> Array:
	return screen.book.find_children("*", "Label", true, false).map(_flat)


func _says(fragment: String) -> bool:
	return _words().any(func(text: String) -> bool: return fragment in text)


## Ten feats at a glance, and W/S turn to the others, with Large reading text
## too: each leaf whole.
func test_the_feats_turn() -> void:
	_open("feats")
	assert_eq(screen.leaves(), 2)
	for deed: Dictionary in Deeds.all().slice(0, 10):
		assert_true(_says(Text.t(deed["name"])), deed["name"])
	_key(KEY_S)
	for deed: Dictionary in Deeds.all().slice(10):
		assert_true(_says(Text.t(deed["name"])), deed["name"])
	screen.close()
	GameState.settings.large_text = true
	_open("feats")
	assert_eq(screen.leaves(), 2)
	assert_false(_says(Text.t(Deeds.all()[-1]["name"])))
	_key(KEY_S)
	assert_true(_says(Text.t(Deeds.all()[-1]["name"])), "the last ones a leaf on")
	_key(KEY_S)
	assert_eq(screen.leaf, 1, "no leaf after the last")
	GameState.settings.large_text = false


# ---- The courier's satchel (PIX-253 step 2) ------------------------------------

func test_the_main_story_is_the_satchel() -> void:
	GameState.questing.open_tin()
	GameState.questing.deliver("saltmere_wenna")
	_open()
	var story: Array = screen.quests.rows.filter(func(row: Dictionary) -> bool: return row["group"] == "story").map(func(row: Dictionary) -> String: return row["id"])
	assert_eq(story.slice(0, 4), [Journal.STORY, "letter_pell", "letter_hale", "letter_aske"], "what's left to deliver")
	assert_true(_says("The courier's satchel"), "named over the letters")
	assert_eq(_marked(), [Journal.STORY])
	screen.choose(_row_of("slime_trouble"))
	assert_true(_says("Maren's letters delivered: 1."), "the one delivered is a line")
	screen.choose(0)
	for i in _row_of("letter_pell"):
		_key(KEY_S)
	_key(KEY_E)
	assert_eq(GameState.progression.tracked, "letter_pell", "one to deliver is")
	assert_eq(_lead()["quest_id"], "letter_pell", "Old Pell's (past the burnt bridge, what mends it first)")


func test_the_letters_tab_owns_up_to_the_chancellors_letter() -> void:
	GameState.pack.add_item("chancellors_letter")
	_open("letters")
	assert_true(_says("Only the Chancellor's letter so far"), "it's in the pack, so the satchel isn't \"nothing\" (PIX-434)")
	assert_false(_says("Nothing in your satchel yet"))


func test_the_letters_tab_reads_a_letter_only_once_it_is_delivered() -> void:
	_open("letters")
	assert_true(_says("Nothing in your satchel yet"), "before the tin")
	assert_true(screen.pages.is_empty(), "nothing to turn")
	screen.close()
	GameState.questing.open_tin()
	GameState.questing.deliver("saltmere_wenna")
	_open("letters")
	assert_true(_says("Maren's letters\u00a0- 1 of 5 delivered"), "the fifth she keeps counted, as it's listed (PIX-614)")
	assert_eq(screen.pages.size(), 5, "four letters and the fifth")
	var wenna: Dictionary = Quests.by_id("letter_wenna")
	_key(KEY_W)
	var read := " ".join(_words())
	for word: String in " ".join(wenna["letter"] + wenna["answer"]).replace("\u00a0- Maren", "").split(" "):
		assert_true(word in read, "Maren's words to Wenna, delivered, and Wenna's answer: %s" % word)
	assert_true(_says(wenna["answered"]))
	_key(KEY_S)
	var pell: Dictionary = Quests.by_id("letter_pell")
	assert_false(_says(pell["letter"][0]), "a sealed letter isn't read")
	assert_false(_says(pell["answer"][0]))
	assert_true(_says("A courier never reads the post."))
	assert_true(_says("Maren keeps this one. It has no address."))


## PIX-689: the courier's book said « Stamped: 0 of 9 » over eight pages, the
## ninth not reached: it counts the rings it draws, a place not reached yet
## one of them, its name kept back.
func test_the_book_counts_the_rings_it_draws() -> void:
	var kept: Dictionary = GameState.world.discovered
	GameState.world.discovered = {}
	# The Post open: Wenna's letter delivered.
	GameState.progression.quests["letter_wenna"] = {"progress": 1, "done": true}
	var listed := Post.pages(GameState.post, {})
	assert_lt(listed.size(), Post.book().size(), "some pages not reached")
	_open("book")
	var stamped := listed.filter(func(place: String) -> bool: return GameState.post.stamps.has(place)).size()
	GameState.world.discovered = kept
	assert_true(_says("%d of %d stamped" % [stamped, Post.book().size()]))
	assert_eq(_words().filter(func(text: String) -> bool: return text == "?").size(), Post.book().size() - listed.size())


func test_q_closes_it() -> void:
	_open()
	_key(KEY_Q)
	assert_true(screen.is_queued_for_deletion(), "its own key closes it")


## PIX-613: with Large reading text the list ran past its window, and the
## Done line under the last group was out of reach of every key: the list
## only scrolled to the chosen row. The last row takes it to its end.
func test_the_last_row_brings_the_done_line_into_view() -> void:
	var large: bool = GameState.settings.large_text
	GameState.settings.large_text = true
	# The playtest's journal: the Watchword ready, the ferry's wisp taken, four done.
	GameState.progression.quests.clear()
	for id: String in ["pip_fish", "ola_mermaid", "brann_goblin", "odile_letters"]:
		GameState.progression.quests[id] = {"progress": 0, "done": true}
	GameState.progression.quests["pike_wisp"] = {"progress": 0, "done": false}
	GameState.progression.quests["mabel_watchword"] = {"progress": int(Quests.by_id("mabel_watchword")["objective"]["count"]), "done": false}
	_open()
	assert_false(_says("Done:"), "the list runs past its window")
	for i in screen.quests.rows.size() - 1 - screen.selected:
		_key(KEY_S)
	assert_eq(screen.selected, screen.quests.rows.size() - 1, "the last row chosen")
	assert_true(_says("Done: 4 quests"), "the Done line in view")
	assert_eq(screen.list.standing[-1]["index"], screen.selected, "and the row chosen")
	GameState.settings.large_text = large


## Every thread comes into view as it's chosen, whole, down the list and up.
func test_every_thread_shows_as_it_is_chosen() -> void:
	_bounty_up()
	GameState.questing.open_tin()
	for large: bool in [false, true]:
		GameState.settings.large_text = large
		_open()
		var foot: float = screen.list.marks["window"][1] + screen.list.marks["window"][3] + 0.5
		for key: Key in [KEY_S, KEY_W]:
			for i in screen.quests.rows.size():
				var at: Array = screen.list.standing.filter(func(row: Dictionary) -> bool: return row["index"] == screen.selected)
				assert_eq(at.size(), 1, "thread %d shows" % screen.selected)
				assert_lte(at[0]["y"] + at[0]["tall"], foot, "whole")
				_key(key)
		screen.close()
	GameState.settings.large_text = false


## PIX-567: one quest done is no "1 quests". PIX-601: a plain list in the
## book's order ("the latest First Catch, The Saltmere Mermaid" named the
## first as the latest), set apart from the last group's rows.
func test_one_quest_done_is_said_as_one() -> void:
	GameState.progression.quests["slime_trouble"]["done"] = true
	_open()
	screen.choose(screen.quests.rows.size() - 1)
	assert_true(_says("Done: 1 quest: Slime Trouble."))
	GameState.progression.quests["cheese_run"]["done"] = true
	screen.close()
	_open()
	screen.choose(screen.quests.rows.size() - 1)
	assert_true(_says("Done: 2 quests: Slime Trouble, The Cheese Run."))


## With every quest of the town's handed in, the empty group says none is
## open now, not "none taken yet" over the Done line (PIX-614).
func test_no_quest_open_is_not_none_taken() -> void:
	for id: String in ["slime_trouble", "cheese_run", "sela_rum"]:
		GameState.progression.quests[id]["done"] = true
	_open()
	screen.choose(screen.quests.rows.size() - 1)
	assert_true(_says("No quests open now."))
	assert_false(_says("No quests taken yet"))
	assert_true(_says("Done: "))


## After the credits the top still says what's open, and that the story's told.
func test_a_finished_hero_reads_what_is_still_open() -> void:
	GameState.progression.quests = {"slime_trouble": {"progress": 0, "done": false}}
	GameState.progression.story_seen.append_array(["bells_collar", Story.ending_scene(Homecoming.HOME), FirstLamp.SCENE])
	_open()
	assert_eq(_flat(screen.map.now_step), _lead()["step"])
	assert_eq(_lead()["quest_id"], "slime_trouble")
	assert_true(_says("The story is told"))
	assert_eq(_marked(), ["slime_trouble"])
