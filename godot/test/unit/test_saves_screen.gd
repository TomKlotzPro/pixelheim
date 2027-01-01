extends GutTest
## The Saves screen (PIX-302 step 3), the first page of each courier's book
## (FirstPage): each hero's card says who they are,
## where, how far into the story, how long played and when last saved;
## Duplicate copies a hero into an empty slot or says there's none; Delete
## asks, keeps the hero aside, and R brings them back until another hero
## takes the slot; Copy and Paste carry a hero as a code, and a code pasted
## over a hero asks first. Runs against a throwaway user:// folder.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const Words := preload("res://test/book_words.gd")
const DIR := "user://test_saves_screen"
## A clock for the "saved ... ago" line: 2026-10-16, noon.
const NOW := 1792152000

var slots: SaveSlots
var _kept: SaveSlots
var _kept_slot := 0
var _screen: Screen


func before_each() -> void:
	_wipe()
	slots = SaveSlots.new(DIR)
	_kept = GameState.slots
	GameState.slots = slots
	# No hero in hand in these slots: nothing here plays one or reloads.
	_kept_slot = GameState.slot
	GameState.slot = GameState.NO_SLOT
	Text.apply("en")


func after_each() -> void:
	if _screen != null and is_instance_valid(_screen):
		_screen.close()
		_screen = null
	GameState.slots = _kept
	GameState.slot = _kept_slot
	Text.apply("en")
	await get_tree().process_frame
	get_tree().paused = false


func after_all() -> void:
	_wipe()


func _wipe() -> void:
	if not DirAccess.dir_exists_absolute(DIR):
		return
	for file in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute("%s/%s" % [DIR, file])
	DirAccess.remove_absolute(DIR)


## A hero's save: `name`, a ranger with `gold`.
func _hero(name: String, gold := 30) -> Dictionary:
	var game: Node = autofree(GameStateScript.new())
	game.new_game(name, "ranger")
	game.pack.gold = gold
	return game.to_dict()


## The screen open over the slots, `index` chosen.
func _open(index := 0) -> Screen:
	_screen = SavesScreen.new()
	add_child(_screen)
	await wait_process_frames(2)
	_screen._select(index)
	return _screen


## A summary as a slot's card gives it.
func _card(chapter: int, play_seconds: int, saved_at := NOW) -> Dictionary:
	return {
		"kind": SaveSlots.HERO, "name": "Bryn", "roleId": "ranger", "level": 13, "mapId": "saltmere",
		"chapter": chapter, "told": chapter, "playSeconds": play_seconds, "savedAt": saved_at,
	}


# ---- The card's lines ---------------------------------------------------------

func test_the_card_says_class_and_level() -> void:
	assert_eq(SlotCard.who(_card(3, 0)), "Ranger, level 13")


func test_the_card_names_the_chapter() -> void:
	assert_eq(SlotCard.chapter(3), "Chapter 3: The Letter to Blackiron")
	assert_eq(SlotCard.chapter(0), "The Night of Ash", "the prologue")
	assert_eq(SlotCard.chapter(1), "Chapter 1: Out of the Ashes")
	assert_eq(SlotCard.chapter(8), "Chapter 8: Coming Home")
	assert_eq(SlotCard.chapter(MainQuest.chapters().size() + 1), "After the story", "the story told")


func test_play_time_reads_in_hours_and_minutes() -> void:
	assert_eq(SlotCard.played(0), "Just begun")
	assert_eq(SlotCard.played(59), "Just begun")
	assert_eq(SlotCard.played(60), "1 min played")
	assert_eq(SlotCard.played(12 * 60 + 30), "12 min played")
	assert_eq(SlotCard.played(4 * 3600 + 12 * 60), "4 h 12 min played")
	assert_eq(SlotCard.played(2 * 3600), "2 h played", "no 0 min")
	assert_eq(SlotCard.played(31 * 3600 + 40 * 60), "31 h played", "the hours alone past ten")


func test_the_last_save_reads_how_long_ago() -> void:
	assert_eq(SlotCard.ago(NOW - 20, NOW), "just now")
	assert_eq(SlotCard.ago(NOW + 3600, NOW), "just now", "a clock set back")
	assert_eq(SlotCard.ago(0, NOW), "just now", "no time written")
	assert_eq(SlotCard.ago(NOW - 5 * 60, NOW), "5 min ago")
	assert_eq(SlotCard.ago(NOW - 3600, NOW), "1 hour ago")
	assert_eq(SlotCard.ago(NOW - 7 * 3600, NOW), "7 hours ago")
	assert_eq(SlotCard.ago(NOW - 86400, NOW), "yesterday")
	assert_eq(SlotCard.ago(NOW - 9 * 86400, NOW), "9 days ago")
	assert_eq(SlotCard.when(_card(3, 4 * 3600 + 12 * 60, NOW - 30), NOW), "4 h 12 min played, just now")


func test_the_card_reads_in_french() -> void:
	Text.apply("fr")
	assert_eq(SlotCard.who(_card(3, 0)), "Rôdeur, niveau 13")
	assert_eq(SlotCard.chapter(0), "La Nuit des Cendres")
	assert_eq(SlotCard.chapter(3), "Chapitre 3 : La Lettre pour Fernoir")
	assert_eq(SlotCard.chapter(MainQuest.chapters().size() + 1), "Après l'histoire")
	assert_eq(SlotCard.when(_card(3, 4 * 3600 + 12 * 60, NOW - 30), NOW), "4 h 12 min de jeu, à l'instant")
	assert_eq(SlotCard.played(5), "Tout juste commencé")


func test_a_saved_heros_card_carries_its_chapter_and_hours() -> void:
	var state := _hero("Bryn")
	state["playSeconds"] = 15120
	slots.write(1, state)
	var summary := slots.summary(1)
	assert_eq(summary["chapter"], 1)
	assert_eq(SlotCard.when(summary, int(Time.get_unix_time_from_system())), "4 h 12 min played, just now")


func test_the_delete_question_names_the_hero_level_and_hours() -> void:
	var summary := _card(3, 31 * 3600)
	assert_eq(SlotCard.asking(summary, false), "Delete Bryn? Ranger, level 13. 31 h played.")
	assert_string_starts_with(SlotCard.asking(summary, true), "Delete Bryn, the hero you're playing?")


# ---- Duplicate --------------------------------------------------------------------

func test_duplicate_copies_the_hero_into_the_first_empty_slot() -> void:
	slots.write(2, _hero("Hrafna", 444))
	var screen := await _open(1)
	screen._duplicate()
	assert_eq(screen.said, "copied")
	assert_string_contains(screen.status.text, "slot 1")
	assert_eq(slots.read(1)["hero"]["name"], "Hrafna")
	assert_eq(slots.read(1)["gold"], 444, "the whole hero")
	assert_eq(slots.read(2)["gold"], 444, "the first stays as it was")
	assert_eq(screen._slots[0]["kind"], SaveSlots.HERO, "the copy's card drawn")
	screen._duplicate()
	assert_eq(slots.read(3)["hero"]["name"], "Hrafna", "then the next one")


func test_duplicate_with_no_empty_slot_says_so_and_writes_nothing() -> void:
	for slot in [1, 2]:
		slots.write(slot, _hero("Hero %d" % slot))
	_put(slots.path_for(3), "{ damaged")
	var screen := await _open(0)
	screen._duplicate()
	assert_eq(screen.said, "full")
	assert_string_contains(screen.status.text, "no empty slot")
	assert_eq(FileAccess.get_file_as_string(slots.path_for(3)), "{ damaged", "never over a save it can't read")
	# Nor from an empty slot or one it can't read: there's no one to copy.
	screen._select(2)
	screen._duplicate()
	assert_eq(screen.said, "")
	assert_string_contains(screen.status.text, "no one to copy")


func test_duplicate_spares_a_slot_where_a_deleted_hero_waits() -> void:
	slots.write(1, _hero("Kept"))
	slots.write(2, _hero("Gone"))
	slots.erase(2)
	var screen := await _open(0)
	screen._duplicate()
	assert_eq(slots.read(3)["hero"]["name"], "Kept")
	assert_eq(slots.deleted(2)["name"], "Gone", "still there to bring back")


# ---- Delete and bring back ----------------------------------------------------------

func test_delete_asks_then_keeps_the_hero_aside_and_r_brings_them_back() -> void:
	var state := _hero("Hrafna", 777)
	state["playSeconds"] = 31 * 3600
	slots.write(2, state)
	var screen := await _open(1)
	screen._delete()
	assert_eq(screen.said, "ask")
	assert_string_contains(screen.status.text, "Delete Hrafna? Ranger, level 1. 31 h played.")
	assert_string_contains(screen.status.text, "Press X again to delete. Esc: keep.")
	assert_eq(slots.summary(2)["kind"], SaveSlots.HERO, "asked, not deleted")
	screen._delete()
	assert_eq(screen.said, "deleted")
	assert_true(slots.is_free(2), "an empty slot: New Game may take it")
	assert_eq(slots.deleted(2)["name"], "Hrafna")
	assert_true(screen.planks["restore"].visible, "the plank to bring them back")
	assert_eq(screen._slots[1]["deleted"]["name"], "Hrafna", "the card says who waits")
	screen._restore()
	assert_eq(screen.said, "back")
	assert_eq(slots.read(2)["gold"], 777, "back as they were")
	assert_eq(slots.deleted(2), {})
	assert_false(screen.planks["restore"].visible)


## Another hero where one deleted still waits, copied or pasted there, would
## end it: asked first, as over a hero.
func test_a_deleted_heros_slot_asks_before_another_takes_it() -> void:
	for slot in [1, 2, 3]:
		slots.write(slot, _hero("Hero %d" % slot, slot))
	slots.erase(2)
	var screen := await _open(0)
	screen._duplicate()
	assert_eq(screen.said, "ask")
	assert_string_contains(screen.status.text, "Hero 2")
	assert_true(screen.planks["duplicate"].visible and screen.planks["keep"].visible, "its two answers")
	screen._keep()
	screen._select(1)
	screen.paste_text(SaveCodec.encode_code(_hero("Brann", 99)))
	assert_eq(screen.said, "ask")
	assert_string_contains(screen.status.text, "Replace Hero 2 in slot 2 with Brann")
	screen._keep()
	# R from another page goes to the one whose card names it.
	screen._select(2)
	screen._restore()
	assert_eq(screen.selected, 1)
	assert_eq(slots.read(2)["hero"]["name"], "Hero 2")
	screen._delete()
	screen._delete()
	screen._select(0)
	screen._duplicate()
	screen._duplicate()
	assert_eq(slots.read(2)["hero"]["name"], "Hero 1", "the second time it is")


## A hero still in the first night has the village burning behind them, as
## their card says, not the calm morning after.
func test_the_first_night_burns_on_its_heros_page() -> void:
	slots.write(1, _hero("Hero 1"))
	var screen := await _open(0)
	var burns := func() -> bool: return screen._own.find_children("*", "TextureRect", true, false).any(func(piece: TextureRect) -> bool:
		var cut := piece.texture as AtlasTexture
		return cut != null and "first/fire" in cut.atlas.resource_path)
	for chapter: int in [0, 1]:
		screen._slots[0]["chapter"] = chapter
		screen._draw_own()
		assert_eq(burns.call(), chapter == 0, SlotCard.chapter(chapter))


## Over the title, deleting the hero last played stays on the page, which says
## how they come back; back on the title, Continue is another's.
func test_the_last_played_hero_deleted_from_the_title() -> void:
	for slot in [1, 2]:
		slots.write(slot, _hero("Hero %d" % slot, slot))
	var kept := {"standing_in": GameState.standing_in, "title_seen": GameState.title_seen, "slot": GameState.slot}
	var mine: Dictionary = GameState.to_dict()
	GameState.slot = 1
	GameState.apply(slots.read(1))
	GameState.standing_in = false
	GameState.title_seen = false
	var title: TitleScreen = preload("res://scripts/title_screen.gd").new()
	add_child(title)
	await wait_process_frames(2)
	assert_string_contains(title.options[0]["label"], "Hero 1")
	title._saves()
	var screen: SavesScreen = title.get_children().filter(func(child: Node) -> bool: return child is SavesScreen)[0]
	screen._delete()
	assert_false("playing" in screen.status.text, "no one is played yet")
	screen._delete()
	assert_eq(screen.said, "deleted")
	assert_eq(slots.deleted(1)["name"], "Hero 1")
	assert_true(screen.planks["restore"].visible)
	screen.close()
	await wait_process_frames(2)
	assert_string_contains(title.options[0]["label"], "Hero 2", "Continue, whoever is left")
	assert_eq(title.options[title.selected]["label"], "Saves", "the choice where it was")
	assert_eq(GameState.slot, 2)
	title.close()
	GameState.apply(mine)
	for name: String in kept:
		GameState.set(name, kept[name])


func test_esc_keeps_the_hero_a_question_is_about() -> void:
	slots.write(1, _hero("Hrafna"))
	var screen := await _open(0)
	# The game's keys, which a key is checked against: Esc is the menu key.
	Controls.apply({})
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.physical_keycode = KEY_ESCAPE
	esc.pressed = true
	assert_false(screen._command(esc).is_valid(), "asked nothing, Esc closes the screen")
	assert_has(_footer_words(screen), "close")
	screen._delete()
	assert_true(screen._command(esc).is_valid(), "Esc answers the question, not the screen")
	# PIX-689: and the footer says so.
	assert_has(_footer_words(screen), "keep")
	assert_does_not_have(_footer_words(screen), "close")
	screen._command(esc).call()
	assert_eq(screen.pending, "")
	assert_has(_footer_words(screen), "close", "answered, Esc closes again")
	screen._delete()
	assert_eq(slots.summary(1)["kind"], SaveSlots.HERO, "asked again, not deleted")
	# The pad's B too.
	var back := InputEventAction.new()
	back.action = &"ui_cancel"
	back.pressed = true
	assert_true(screen._command(back).is_valid())


## The words along the bottom.
func _footer_words(screen: Screen) -> Array:
	return (screen.get("footer") as Node).find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)


func test_a_deleted_hero_is_gone_once_another_takes_the_slot() -> void:
	slots.write(1, _hero("Hrafna"))
	slots.erase(1)
	assert_eq(slots.deleted(1)["name"], "Hrafna")
	slots.write(1, _hero("Robin"))
	assert_false(FileAccess.file_exists(slots.deleted_for(1)))
	slots.erase(1)
	assert_true(slots.restore(1))
	assert_eq(slots.read(1)["hero"]["name"], "Robin", "the last one deleted")
	var screen := await _open(0)
	screen._select(1)
	screen._restore()
	assert_string_contains(screen.status.text, "no deleted hero in slot 2")


# ---- Copy and Paste ---------------------------------------------------------------

func test_copy_and_paste_carry_a_hero_as_a_code() -> void:
	slots.write(1, _hero("Brann", 321))
	var screen := await _open(0)
	screen._copy()
	assert_eq(screen.said, "code")
	assert_string_contains(screen.status.text, "Brann's save code is copied")
	var code := SaveCodec.encode_code(screen._hero())
	assert_true(code.begins_with(SaveCodec.CODE_PREFIX))
	# Pasted into an empty slot: written there at once, no question.
	screen._select(2)
	screen.paste_text(code)
	assert_eq(screen.said, "pasted")
	assert_eq(slots.read(3)["gold"], 321)
	assert_eq(slots.read(3)["hero"]["name"], "Brann")


func test_paste_over_a_hero_asks_first() -> void:
	slots.write(1, _hero("Hrafna", 10))
	var code := SaveCodec.encode_code(_hero("Brann", 99))
	var screen := await _open(0)
	screen.paste_text(code)
	assert_eq(screen.said, "ask")
	assert_string_contains(screen.status.text, "Replace Hrafna in slot 1 with Brann")
	assert_string_contains(screen.status.text, "Press V again to confirm. Esc: keep.")
	assert_eq(slots.read(1)["gold"], 10, "asked, not replaced")
	# PIX-569: with Talk / interact on V, Paste is E's, and the lines say so.
	var bound: Dictionary = GameState.settings.bindings
	GameState.settings.bindings = Controls.rebind({}, "interact", KEY_V)
	Controls.apply(GameState.settings.bindings)
	screen._keep()
	screen.paste_text(code)
	assert_string_contains(screen.status.text, "Press E again to confirm. Esc: keep.")
	screen._keep()
	screen.paste_text("")
	assert_string_contains(screen.status.text, "press C, then press E here")
	GameState.settings.bindings = bound
	Controls.apply(bound)
	# Esc keeps Hrafna; V again after asking anew replaces her.
	screen._keep()
	screen.paste_text(code)
	assert_eq(slots.read(1)["gold"], 10)
	screen.paste_text("")
	assert_eq(slots.read(1)["hero"]["name"], "Brann", "the hero the question named")
	assert_eq(slots.read(1)["gold"], 99)


func test_a_bad_code_says_why_and_writes_nothing() -> void:
	var screen := await _open(0)
	var code := SaveCodec.encode_code(_hero("Brann"))
	screen.paste_text(code.left(code.length() - 6))
	assert_string_contains(screen.status.text, "cut short")
	screen.paste_text("PXH2.not-a-code")
	assert_string_contains(screen.status.text, "cut short")
	screen.paste_text("a shopping list")
	assert_string_contains(screen.status.text, "no save code")
	assert_true(slots.is_free(1))


func test_the_screen_offers_its_planks_and_keys() -> void:
	slots.write(1, _hero("Brann"))
	var screen := await _open(0)
	var words: Array = screen.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	for plank in ["Continue", "duplicate", "delete", "copy", "paste"]:
		assert_has(words, plank)
	for key in [KEY_D, KEY_X, KEY_R, KEY_C, KEY_V]:
		var event := InputEventKey.new()
		event.physical_keycode = key
		event.pressed = true
		assert_true(screen._command(event).is_valid(), OS.get_keycode_string(key))
	# PIX-569: with Talk / interact on R, R continues and Bring back is E's.
	var bound: Dictionary = GameState.settings.bindings
	GameState.settings.bindings = Controls.rebind({}, "interact", KEY_R)
	Controls.apply(GameState.settings.bindings)
	var moved := InputEventKey.new()
	moved.pressed = true
	moved.physical_keycode = KEY_R
	assert_eq(screen._command(moved), Callable(screen, "_continue"))
	moved.physical_keycode = KEY_E
	assert_eq(screen._command(moved), Callable(screen, "_restore"))
	GameState.settings.bindings = bound
	Controls.apply(bound)
	# An empty slot's planks for a hero stand dim; Paste still takes a code.
	screen._select(1)
	assert_true(screen.planks["continue"].disabled)
	assert_true(screen.planks["duplicate"].disabled)
	assert_true(screen.planks["copy"].disabled)
	assert_true(screen.planks["delete"].disabled)
	assert_false(screen.planks["paste"].disabled)


# ---- the page -----------------------------------------------------------------------

## No word on another, off its page or cut, whatever the three hold and
## whatever is asked: heroes, empty, deleted, a save before, damaged, newer,
## older; in both languages, plain and in Large reading text.
func test_every_word_has_its_room_whatever_the_slots_hold() -> void:
	var large: bool = GameState.settings.large_text
	var motion: bool = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = true  # The book lies still from the first frame.
	var out: Array[String] = []
	for folder: String in ["slots", "slots_room", "slots_unread", "slots_backup", "slots_older"]:
		for language: String in ["en", "fr"]:
			Text.apply(language)
			for big: bool in [false, true]:
				GameState.settings.large_text = big
				GameState.slots = SaveSlots.new("res://test/fixtures/" + folder, true)
				var screen := await _open(0)
				for index in 3:
					screen._select(index)
					for press in 3:
						await wait_process_frames(1)
						for line in Words.crowded(screen.book) + Layout.overflows(screen, Vector2(1280, 720)):
							out.append("%s %s %s, slot %d, X %d: %s" % [folder, language, "large" if big else "plain", index + 1, press, line])
						for card: Control in screen.cards + [screen._slip]:
							for label: Label in card.find_children("*", "Label", true, false):
								if label.get_line_count() * label.get_line_height() > ceilf(label.size.y) + 3.0:
									out.append("%s %s %s, slot %d, X %d: %d lines run under: %s" % [folder, language, "large" if big else "plain", index + 1, press, label.get_line_count(), label.text])
						screen._delete()
				screen.close()
				await get_tree().process_frame
	GameState.settings.large_text = large
	GameState.settings.reduce_motion = motion
	assert_eq(out.size(), 0, "\n".join(out.slice(0, 14)))


## A held arrow runs the list; a held X or V asks and no more: a finger left
## on the key loses no hero.
func test_a_held_key_runs_the_list_and_loses_no_one() -> void:
	slots.write(1, _hero("Hrafna"))
	Controls.apply({})
	var screen := await _open(0)
	var press := func(key: Key, echo: bool) -> void:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = true
		event.echo = echo
		var does: Callable = screen._command(event)
		if does.is_valid():
			does.call()
	for step in 4:
		press.call(KEY_DOWN, step > 0)
	assert_eq(screen.selected, 1, "round the three")
	press.call(KEY_UP, true)
	assert_eq(screen.selected, 0)
	for step in 6:
		press.call(KEY_X, step > 0)
	assert_eq(screen.pending, "delete", "asked once")
	assert_eq(slots.summary(1)["kind"], SaveSlots.HERO, "and deleted no one")


## A name brought in by a code may be longer than creation allows: it ends in
## three dots on its page, the whole of it in the save.
func test_a_long_name_keeps_to_its_page() -> void:
	var state := _hero("Brann")
	state["hero"]["name"] = "Wolfram Ironhand of the Blackiron Shafts, last of nine brothers"
	var motion: bool = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = true
	slots.write(1, state)
	var screen := await _open(0)
	for asked: bool in [false, true]:
		if asked:
			screen._delete()
		await wait_process_frames(1)
		assert_eq("\n".join(Layout.overflows(screen, Vector2(1280, 720))), "")
		for label: Label in screen._owner.find_children("*", "Label", true, false):
			assert_lte(label.position.x + label.size.x, 620.0, "on the left page")
		for label: Label in screen.cards[0].find_children("*", "Label", true, false):
			assert_lte(label.position.x + label.size.x, screen.cards[0].size.x, "on its card")
	assert_eq(slots.read(1)["hero"]["name"], state["hero"]["name"])
	GameState.settings.reduce_motion = motion


## A mouse or a finger can do all a key does: every key drawn is a plank of
## 44 px, none under another or under the slip, and what the slip asks is
## answered by the two beside it.
func test_what_a_key_does_a_finger_does() -> void:
	slots.write(1, _hero("Hrafna"))
	for language: String in ["en", "fr"]:
		Text.apply(language)
		var screen := await _open(0)
		for asked: bool in [false, true]:
			if asked:
				screen.planks["delete"].pressed.emit()
				assert_eq(screen.said, "ask")
			var shown: Array = screen.planks.values().filter(func(plank: Button) -> bool: return plank.visible)
			assert_eq(shown.size(), 3 if asked else 5)
			for plank: Button in shown:
				assert_gte(plank.size.x, 44.0)
				assert_gte(plank.size.y, 44.0)
				var others := shown.filter(func(other: Button) -> bool: return other != plank)
				assert_false(others.any(func(other: Button) -> bool: return other.get_global_rect().intersects(plank.get_global_rect())))
				if asked:
					assert_false(screen.status.get_global_rect().intersects(plank.get_global_rect()), "clear of the slip")
		screen.planks["keep"].pressed.emit()
		assert_eq(screen.pending, "", "kept")
		assert_eq(slots.summary(1)["kind"], SaveSlots.HERO)
		screen.close()
	var last := await _open(0)
	last.planks["delete"].pressed.emit()
	last.planks["delete"].pressed.emit()
	assert_eq(slots.deleted(1)["name"], "Hrafna", "asked, then deleted")
	last.planks["restore"].pressed.emit()
	assert_eq(slots.read(1)["hero"]["name"], "Hrafna")


## The same with a real mouse, through the window: a page chosen by a click,
## a hero deleted by two on the same key and brought back, one kept by Esc's.
func test_the_mouse_reaches_all_of_it() -> void:
	for slot: int in [1, 2]:
		slots.write(slot, _hero("Hero %d" % slot))
	var motion: bool = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = true
	var screen := await _open(0)
	screen.layer = 1000  # Over the runner's own panel, which takes the mouse.
	await wait_process_frames(1)
	Words.click(screen.cards[1])
	assert_eq(screen.selected, 1, "a click chooses the page")
	await wait_process_frames(1)
	Words.click(screen.planks["delete"])
	assert_eq(screen.pending, "delete", "asked")
	await wait_process_frames(1)
	Words.click(screen.planks["keep"])
	assert_eq(screen.pending, "", "kept")
	await wait_process_frames(1)
	Words.click(screen.planks["delete"])
	await wait_process_frames(1)
	Words.click(screen.planks["delete"])
	assert_eq(slots.deleted(2)["name"], "Hero 2", "deleted by the second")
	await wait_process_frames(1)
	Words.click(screen.planks["restore"])
	assert_eq(slots.read(2)["hero"]["name"], "Hero 2", "and back")
	await wait_process_frames(1)
	Words.click(screen.planks["duplicate"])
	assert_eq(slots.read(3)["hero"]["name"], "Hero 2", "copied")
	await wait_process_frames(1)
	Words.click(screen.planks["copy"])
	assert_eq(screen.said, "code")
	GameState.settings.reduce_motion = motion


## The bookmark is in the page of the hero last played, and only there.
func test_the_bookmark_is_in_the_last_heros_page() -> void:
	slots.write(1, _hero("Hrafna"))
	slots.write(2, _hero("Brann"))
	var numbers := func(screen: Screen) -> Array: return screen.cards.map(func(card: Control) -> bool:
		return card.find_children("*", "Label", true, false).any(func(label: Label) -> bool: return label.text in ["1", "2", "3"]))
	var screen := await _open(0)
	assert_eq(numbers.call(screen), [true, true, true], "no one in hand: three numbers")
	screen.close()
	var stood: bool = GameState.standing_in
	GameState.slot = 2
	GameState.standing_in = false
	screen = SavesScreen.new()
	add_child(screen)
	_screen = screen
	assert_eq(screen.selected, 1, "opened on them")
	assert_eq(numbers.call(screen), [true, false, true])
	GameState.standing_in = stood


## `text` as a file's whole contents, the folder made first.
func _put(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()
