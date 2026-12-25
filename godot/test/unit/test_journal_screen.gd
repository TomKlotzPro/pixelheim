extends GutTest
## The journal (PIX-239), driven as a player would: what you're on now at the
## top in the words of the Next line, the threads below it, and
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


func _click(control: Control) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	control.gui_input.emit(event)


func _lead() -> Dictionary:
	return Bearing.active(GameState.progression, GameState.settlement, GameState.pack.items)


func _row_of(id: String) -> int:
	return screen.rows.map(func(row: Dictionary) -> String: return row["id"]).find(id)


## Which rows wear FOLLOWING.
func _marked() -> Array:
	var out := []
	for at in screen.cards.size():
		if screen.cards[at]["tag"].visible:
			out.append(screen.rows[at]["id"])
	return out


func test_the_top_says_what_the_line_above_the_dock_says() -> void:
	_open()
	var lead := _lead()
	assert_true(lead["main"], "nothing chosen: the main story leads")
	assert_eq(screen.now_step.text, lead["step"], "the step, word for word")
	assert_string_starts_with(Bearing.line(lead), screen.now_step.text, "as the Next line begins")
	assert_eq(screen.followed, Journal.STORY)
	assert_eq(_marked(), [Journal.STORY], "the story's row is marked followed")
	assert_eq(screen.selected, 0, "and chosen")


func test_the_keys_choose_and_e_follows() -> void:
	_open()
	var slimes := _row_of("slime_trouble")
	for i in slimes:
		_key(KEY_S)
	assert_eq(screen.selected, slimes)
	assert_eq(screen.detail.text, screen.rows[slimes]["detail"], "the strip under the list says what was asked")
	assert_eq(GameState.progression.tracked, "", "choosing isn't following")
	_key(KEY_E)
	assert_eq(GameState.progression.tracked, "slime_trouble", "E follows it")
	assert_true(GameState.dirty, "and the save will keep it")
	assert_eq(_marked(), ["slime_trouble"], "the mark moves to it")
	assert_eq(screen.now_step.text, _lead()["step"], "the top turns to it")
	assert_eq(_lead()["quest_id"], "slime_trouble", "and so does the Next line")
	assert_eq(screen.now_place.text, _lead()["place"], "with where to go")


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
	assert_eq(screen.selected, screen.rows.size() - 1)
	assert_eq(screen.rows[screen.selected]["group"], "bounties", "the board's notice comes last")


func test_the_pad_chooses_and_a_follows() -> void:
	_bounty_up()
	_open()
	_pad(JOY_BUTTON_DPAD_UP)
	_pad(JOY_BUTTON_A)
	assert_eq(GameState.progression.tracked, "greymaw", "a bounty followed")
	assert_eq(_lead()["named"], "greymaw")
	assert_string_contains(screen.now_step.text, Hunts.named("greymaw")["name"])


func test_pointing_chooses_and_a_click_follows() -> void:
	_open()
	var cheese := _row_of("cheese_run")
	var card: Control = screen.cards[cheese]["card"]
	card.mouse_entered.emit()
	assert_eq(screen.selected, cheese, "pointing chooses")
	assert_eq(GameState.progression.tracked, "")
	_click(card)
	assert_eq(GameState.progression.tracked, "cheese_run", "a click follows")
	assert_eq(_marked(), ["cheese_run"])


func test_ready_says_so_at_the_top_and_on_its_row() -> void:
	GameState.progression.tracked = "cheese_run"
	_open()
	var labels: Array = screen.now_box.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	assert_true(Text.t("READY") in labels, "READY at the top")
	assert_string_starts_with(screen.now_step.text, "Hand it in to", "and to whom")
	assert_false(screen.now_step.text.ends_with("."), "no full stop before the place (PIX-601)")
	var row: Control = screen.cards[_row_of("cheese_run")]["card"]
	var on_row: Array = row.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	assert_true(Text.t("READY") in on_row, "and on its row")
	assert_true(Quests.pay(Quests.by_id("cheese_run")) in on_row, "with what it pays (PIX-446)")


## PIX-446: the top is one line that cuts what runs past it; the story told,
## "The story is told" and its last hint fit it whole, in English and French.
func test_a_told_story_fits_the_top_line() -> void:
	_open()
	await get_tree().process_frame
	var room: float = screen.now_box.size.x - screen.now_box.get_theme_constant("separation")
	for lang: String in ["en", "fr"]:
		Text.apply(lang)
		var told: Label = autofree(UiStyle.strong("The story is told", 18, UiStyle.LAMP))
		var hint: Label = autofree(UiStyle.label(String(MainQuest._doc()["done"]), 18, UiStyle.INK))
		assert_false(Layout.shortened(hint, room - Layout.words_width(told)), "%s: %s" % [lang, hint.tr(hint.text)])
	Text.apply("en")


func test_the_tabs_turn_and_hold_the_letters_and_feats() -> void:
	_open()
	_key(KEY_D)
	assert_eq(screen.tab, "letters")
	assert_null(screen.now_step, "the quests' top is the quests'")
	_key(KEY_D)
	assert_eq(screen.tab, "feats")
	_key(KEY_D)
	assert_eq(screen.tab, "quests", "round again")
	_click(screen.tabs_row.get_child(2))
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
	_click(screen.pages[4])
	assert_eq(_opened(), [4], "a click opens the fifth")


## All told, the last letter is the one open.
func test_a_finished_hero_opens_on_the_last_letter() -> void:
	GameState.questing.open_tin()
	for who: String in ["saltmere_wenna", "mines_pell", "greyhold_ulla", "frost_aske"]:
		GameState.questing.deliver(who)
	GameState.progression.quests["letter_morvax"] = {"progress": 1, "done": true}
	_open("letters")
	assert_eq(_opened(), [screen.pages.size() - 1])


## Maren wrote them: she looks over the page's edge on her letters, and on no
## other page.
func test_maren_looks_over_her_letters() -> void:
	_open("letters")
	assert_false(screen.writer.visible, "an empty satchel")
	GameState.questing.open_tin()
	_open("letters")
	assert_true(screen.writer.visible)
	assert_eq(screen.writer.texture, Faces.of("maren"))
	assert_lt(screen.writer.position.y, JournalScreen.AT.y, "over the page's edge")
	assert_lt(screen.writer.get_index(), screen.content.get_index(), "and behind the page")
	screen._switch(1)
	assert_false(screen.writer.visible, "gone from the next page")


func _opened() -> Array:
	return range(screen.pages.size()).filter(func(at: int) -> bool: return screen.pages[at].get_meta("letter").visible)


## Whether a Label on the page that isn't folded away says `text`.
func _shown(text: String) -> bool:
	return screen.content.find_children("*", "Label", true, false).any(func(label: Label) -> bool: return label.is_visible_in_tree() and text in label.text)


## Every turn of the Feats brings a whole entry to the top, the last one
## too (PIX-614: the last turn stopped on "Brings home: ..." of half an
## entry), and the turns stop once the last entry shows (PIX-639: PIX-614's
## room let the last entry alone reach the top, half the sheet empty under
## it, and this test asked for that). Its bar says the list goes on.
func test_the_feats_turn_onto_whole_entries() -> void:
	_open("feats")
	await wait_process_frames(3)
	var list: Control = screen.pages[-1].get_parent()
	assert_gt(list.size.y, screen.scroll.size.y, "the feats run over the page")
	assert_true(screen.scroll.get_v_scroll_bar().visible, "a bar beside a list that runs over")
	for turn in range(screen.pages.size() + 2):
		_key(KEY_S)
		await wait_process_frames(1)
		assert_eq(screen.scroll.scroll_vertical, int(screen.pages[screen.from].position.y), "turn %d starts on entry %d's top" % [turn, screen.from])
	var last: Control = screen.pages[-1]
	var shown_to: float = screen.scroll.scroll_vertical + screen.scroll.size.y
	assert_gte(shown_to, last.position.y + last.size.y, "the last turn shows the last entry whole")
	var before: Control = screen.pages[screen.from - 1]
	assert_lt(shown_to - (last.position.y + last.size.y), before.size.y, "with less than an entry's room under it")
	assert_lt(screen.from, screen.pages.size() - 1, "so the last entry is never alone at the top")


## Every Label's words on the page shown.
func _words() -> Array:
	return screen.content.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)


func _says(fragment: String) -> bool:
	return _words().any(func(text: String) -> bool: return fragment in text)


# ---- The courier's satchel (PIX-253 step 2) ------------------------------------

func test_the_main_story_is_the_satchel() -> void:
	GameState.questing.open_tin()
	GameState.questing.deliver("saltmere_wenna")
	_open()
	var story: Array = screen.rows.filter(func(row: Dictionary) -> bool: return row["group"] == "story").map(func(row: Dictionary) -> String: return row["id"])
	assert_eq(story.slice(0, 4), [Journal.STORY, "letter_pell", "letter_hale", "letter_aske"], "what's left to deliver")
	assert_true(_says("The courier's satchel"), "named over the letters")
	assert_true(_says("Maren's letters delivered: 1."), "the one delivered is a line")
	assert_eq(_marked(), [Journal.STORY])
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
	for line: String in wenna["letter"]:
		assert_true(_says(line), "Maren's words to Wenna, delivered: %s" % line)
	assert_true(_says(wenna["answered"]))
	for line: String in wenna["answer"]:
		assert_true(_says(line), "and Wenna's answer: %s" % line)
	var pell: Dictionary = Quests.by_id("letter_pell")
	assert_false(_says(pell["letter"][0]), "a sealed letter isn't read")
	assert_false(_says(pell["answer"][0]))
	assert_true(_says("A courier never reads the post."))
	assert_true(_says("Maren keeps this one. It has no address."))


## PIX-689: the courier's book said « Stamped: 0 of 9 » over eight pages,
## the ninth not reached: it counts the pages it lists.
func test_the_book_counts_the_pages_it_lists() -> void:
	var kept: Dictionary = GameState.world.discovered
	GameState.world.discovered = {}
	# The Post open: Wenna's letter delivered.
	GameState.progression.quests["letter_wenna"] = {"progress": 1, "done": true}
	var listed := Post.pages(GameState.post, {})
	assert_lt(listed.size(), Post.book().size(), "some pages not reached")
	_open("book")
	await wait_process_frames(1)
	var said: Array = screen.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text).filter(func(text: String) -> bool: return text.contains("Stamped:"))
	GameState.world.discovered = kept
	assert_eq(said.size(), 1)
	var stamped := listed.filter(func(place: String) -> bool: return GameState.post.stamps.has(place)).size()
	assert_string_ends_with(String(said[0]), "Stamped: %d of %d." % [stamped, listed.size()])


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
	await wait_process_frames(3)
	var scroll: ScrollContainer = screen.scroll
	var done: Label = screen.find_children("*", "Label", true, false).filter(func(label: Label) -> bool: return label.text.begins_with("Done:"))[0]
	assert_gt(scroll.get_v_scroll_bar().max_value, scroll.size.y, "the list runs past its window")
	for i in screen.rows.size() - 1 - screen.selected:
		_key(KEY_S)
	await wait_process_frames(3)
	assert_eq(screen.selected, screen.rows.size() - 1, "the last row chosen")
	var window := scroll.get_global_rect()
	assert_true(window.encloses(done.get_global_rect()), "the Done line in view: %s in %s" % [done.get_global_rect(), window])
	assert_true(window.encloses(screen.cards[screen.selected]["card"].get_global_rect()), "and the row chosen")
	GameState.settings.large_text = large


## PIX-657: the list's window ended through the Bounties' last row, its
## frame and the feet of its words under the foot: Layout.lined measured a
## label's lines alone. It ends on the foot of the last row or note wholly
## in it, at every row chosen.
func test_the_list_ends_on_a_whole_row() -> void:
	var large: bool = GameState.settings.large_text
	GameState.settings.large_text = true
	_bounty_up()
	_open()
	await wait_process_frames(3)
	var scroll: ScrollContainer = screen.scroll
	assert_gt(scroll.get_v_scroll_bar().max_value, (scroll.get_parent() as Control).size.y, "the list runs past its room")
	for i in screen.rows.size():
		var foot := scroll.scroll_vertical + scroll.size.y
		var ends := scroll.get_child(0).get_children().any(func(row: Control) -> bool: return absf(row.get_rect().end.y - foot) < 0.5)
		assert_true(ends, "row %d chosen: the foot at %s ends a row" % [screen.selected, foot])
		_key(KEY_S)
		await wait_process_frames(3)
	GameState.settings.large_text = large


## PIX-567: one quest done is no "1 quests". PIX-601: a plain list in the
## book's order ("the latest First Catch, The Saltmere Mermaid" named the
## first as the latest), set apart from the last group's rows.
func test_one_quest_done_is_said_as_one() -> void:
	GameState.progression.quests["slime_trouble"]["done"] = true
	_open()
	var words: Array = screen.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	assert_has(words, "Done: 1 quest: Slime Trouble.")
	GameState.progression.quests["cheese_run"]["done"] = true
	screen.queue_free()
	_open()
	words = screen.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	assert_has(words, "Done: 2 quests: Slime Trouble, The Cheese Run.")
	var done: Label = screen.find_children("*", "Label", true, false).filter(func(label: Label) -> bool: return label.text.begins_with("Done:"))[0]
	var row := done as Control
	while not row.get_parent() is VBoxContainer:
		row = row.get_parent()
	var before := row.get_parent().get_child(row.get_index() - 1) as Control
	assert_false(before is Label or before is Container, "a gap above it, not the last group's row or note")


## With every quest of the town's handed in, the empty group says none is
## open now, not "none taken yet" over the Done line (PIX-614).
func test_no_quest_open_is_not_none_taken() -> void:
	for id: String in ["slime_trouble", "cheese_run", "sela_rum"]:
		GameState.progression.quests[id]["done"] = true
	_open()
	assert_true(_says("No quests open now."))
	assert_false(_says("No quests taken yet"))
	assert_true(_says("Done: "))


## After the credits the top still says what's open, and that the story's told.
func test_a_finished_hero_reads_what_is_still_open() -> void:
	GameState.progression.quests = {"slime_trouble": {"progress": 0, "done": false}}
	GameState.progression.story_seen.append_array(["bells_collar", Story.ending_scene(Homecoming.HOME), FirstLamp.SCENE])
	_open()
	assert_eq(screen.now_step.text, _lead()["step"])
	assert_eq(_lead()["quest_id"], "slime_trouble")
	assert_true(_says("The story is told"))
	assert_eq(_marked(), ["slime_trouble"])
