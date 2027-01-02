extends GutTest
## The courier's satchel (PIX-253 step 2, v2 §5 "Main quests stand out"):
## the journal's main story is Maren's letters by their address, to deliver
## or delivered and answered; a letter carried hangs the gold talk mark over
## its recipient (PIX-289); the arrow at the view's edge is gold only while
## it leads the main story; the map keeps the main story's next place as a
## hollow gold diamond while something else leads; and each chapter opens on
## a page of the courier's book, shown once, kept in the story ledger.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const RECIPIENTS := {
	"letter_wenna": "saltmere_wenna", "letter_pell": "mines_pell", "letter_hale": "greyhold_ulla", "letter_aske": "frost_aske",
}

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")


func _rows() -> Array[Dictionary]:
	return Journal.rows(state.progression, state.settlement, state.pack.items)


func _row(id: String) -> Dictionary:
	for row: Dictionary in _rows():
		if row["id"] == id:
			return row
	return {}


func _lead() -> Dictionary:
	return Bearing.active(state.progression, state.settlement, state.pack.items)


func _mark(npc_id: String) -> String:
	return Quests.mark_for(npc_id, state.progression.quests, state.pack.items, state.questing.quest_open)


func _story_mark(npc_id: String) -> bool:
	return Quests.mark_tells_story(npc_id, state.progression.quests, state.pack.items, state.questing.quest_open)


# ---- The satchel's rows -----------------------------------------------------------

func test_before_the_tin_the_satchel_is_empty() -> void:
	assert_eq(Letters.satchel(state.progression), [])
	assert_false(_rows().any(func(row: Dictionary) -> bool: return row["letter"]), "no letter rows")


func test_the_letters_are_rows_by_their_address_to_deliver() -> void:
	state.questing.finish_dialogue("elder")
	var story := _rows().filter(func(row: Dictionary) -> bool: return row["group"] == "story")
	assert_eq(story.map(func(row: Dictionary) -> String: return row["id"]).slice(0, 5),
		[Journal.STORY, "letter_wenna", "letter_pell", "letter_hale", "letter_aske"], "the chapter, then the satchel in the story's order")
	assert_eq(story[5]["id"], Relics.quest_id(), "then what else carries the story")
	var wenna := _row("letter_wenna")
	assert_eq(wenna["title"], "Letter to Old Wenna, Saltmere")
	assert_eq([wenna["follows"], wenna["letter"]], [true, true])
	assert_eq(wenna["line"], Quests.by_id("letter_wenna")["brief"], "where it goes, the envelope's step: its title names the place")
	assert_eq(wenna["detail"], Catalog.item("letter_wenna")["description"], "the envelope, under the list")
	assert_string_contains(wenna["detail"], "A courier never reads the post")
	for quest_id: String in RECIPIENTS:
		var lead: Dictionary = _row(quest_id)["lead"]
		assert_ne(String(Quests.by_id(quest_id)["addressed"]), "")
		if lead.has("gate"):
			# Past a gate still shut (PIX-254): to what opens it, the gate's
			# words over the envelope; the row keeps its own (PIX-614).
			var said := Gates.line(Gates.by_id(lead["gate"]), state.progression, state.settlement)
			assert_true(String(_row(quest_id)["detail"]).begins_with(said), "%s waits on a gate" % quest_id)
			assert_eq(_row(quest_id)["line"], Quests.by_id(quest_id)["brief"], "%s says its own step" % quest_id)
			continue
		assert_eq(lead["who"], RECIPIENTS[quest_id], "%s leads to its recipient" % quest_id)
		# One form for all four (PIX-639: two had their region after a dash).
		assert_eq(_row(quest_id)["line"], Quests.by_id(quest_id)["brief"], "%s's line is its envelope's step" % quest_id)
	assert_false(_row("letter_wenna")["lead"].has("gate"), "the cliff road is clear once the letters are out")
	assert_eq(_row("letter_pell")["lead"].get("gate", ""), "bridge", "Pell's letter waits on the burnt bridge")
	# Every way open (a hero who has walked the whole Reach): each to its recipient.
	var everywhere := {}
	Atlas.walk_all(everywhere)
	for quest_id: String in RECIPIENTS:
		var row: Dictionary = Journal.rows(state.progression, state.settlement, state.pack.items, everywhere).filter(
			func(each: Dictionary) -> bool: return each["id"] == quest_id)[0]
		assert_eq(row["lead"]["who"], RECIPIENTS[quest_id], "%s leads to its recipient" % quest_id)


## The threads are what's left to do: a letter delivered leaves them for the
## journal's Letters page.
func test_a_delivered_letter_leaves_the_threads() -> void:
	state.questing.finish_dialogue("elder")
	state.questing.finish_dialogue("saltmere_wenna")
	assert_eq(_row("letter_wenna"), {}, "delivered")
	assert_ne(_row("letter_pell"), {}, "the next still there")
	assert_true(Letters.satchel(state.progression)[0]["delivered"], "kept in the satchel to read")
	assert_false(Journal.follow(state.progression, "letter_wenna"), "a delivered letter isn't followed")
	assert_eq(state.progression.tracked, "")


func test_a_letter_whose_keepsake_came_home_is_answered_too() -> void:
	state.progression.hunted.append("tidecaller")
	state.questing.finish_dialogue("elder")
	assert_false(state.progression.quests.has("letter_wenna"), "never given")
	assert_eq(_row("letter_wenna"), {}, "but answered, the ladle home")
	assert_eq(Letters.satchel(state.progression).size(), 4)


# ---- The gold mark ------------------------------------------------------------------

func test_a_recipient_wears_the_gold_mark_only_while_their_letter_is_carried() -> void:
	assert_ne(_mark("saltmere_wenna"), "letter", "no letter yet: her own errand's mark, if any")
	state.questing.finish_dialogue("elder")
	for npc_id: String in RECIPIENTS.values():
		assert_eq(_mark(npc_id), "letter", "%s: Maren's letter is in the satchel" % npc_id)
	assert_ne(_mark("elder"), "letter", "not the one who wrote them")
	state.pack.remove_item("letter_pell")
	assert_ne(_mark("mines_pell"), "letter", "no letter in the pack: his canary's mark")
	state.questing.finish_dialogue("saltmere_wenna")
	assert_ne(_mark("saltmere_wenna"), "letter", "delivered: nothing more of the story with her")
	assert_eq(Npc.mark_tone("letter", false), "gold", "gold")
	assert_eq(Npc.mark_tone("offer", false), "plain", "and a side quest's in parchment")
	assert_eq(Npc.mark_tone("waiting", true), "waiting", "faded while it's under way, the story's too")


## PIX-289: the main story's talk mark is the gold bubble (it was a gold
## "!" ringed in gold): a letter's recipient, Maren with her relics to ask
## for, a relic's hunt; a side quest's is parchment.
func test_the_main_storys_mark_is_gold() -> void:
	assert_eq(_mark("elder"), "offer", "a new hero: Maren has her relics to ask for")
	assert_true(_story_mark("elder"), "the main story")
	state.progression.quests["slime_trouble"] = {"progress": 3, "done": true}
	assert_eq(_mark("villager_bram"), "offer")
	assert_false(_story_mark("villager_bram"), "Bram's cheese is a side quest")
	state.questing.finish_dialogue("elder")
	for npc_id: String in RECIPIENTS.values():
		assert_true(_story_mark(npc_id), "%s: a letter of the story carried to them" % npc_id)
	state.progression.quests["wenna_smugglers"] = {"progress": 0, "done": true}
	state.progression.quests["letter_wenna"] = {"progress": 1, "done": true}
	state.pack.remove_item("letter_wenna")
	assert_eq(_mark("saltmere_wenna"), "offer", "her own errands, the letter delivered")
	assert_true(_story_mark("saltmere_wenna"), "the Tidecaller's hunt carries the story (Tam's ladle)")
	var gold: Sprite2D = autofree(Npc.mark_sprite("letter", false))
	var plain: Sprite2D = autofree(Npc.mark_sprite("offer", false))
	assert_eq(gold.texture, Marks.talk("!", "gold"))
	assert_eq(plain.texture, Marks.talk("!", "plain"))
	assert_ne(gold.texture, plain.texture, "told apart")
	var frames := Figures.frames(Figures.villager("villager"))
	assert_eq(Npc.mark_spot(gold.texture.get_size(), frames, "idle_down", Vector2(0, -3), Vector2.ONE), Npc.mark_spot(plain.texture.get_size(), frames, "idle_down", Vector2(0, -3), Vector2.ONE), "and stand alike")


# ---- The gold arrow -----------------------------------------------------------------

func test_the_arrow_is_gold_only_while_it_leads_the_main_story() -> void:
	state.questing.finish_dialogue("elder")
	state.progression.quests["cheese_run"] = {"progress": 0, "done": false}
	var arrow: Control = autofree(HudArrow.new())
	arrow.main = Bearing.tells_story(_lead())
	assert_eq(arrow.ink(), UiStyle.GOLD, "the story leads")
	Journal.follow(state.progression, "cheese_run")
	arrow.main = Bearing.tells_story(_lead())
	assert_eq(arrow.ink(), UiStyle.CREAM, "a side quest followed")
	# The ladle won posts Greymaw's notice (PIX-170).
	state.progression.hunted.append("tidecaller")
	Journal.follow(state.progression, "greymaw")
	assert_false(Bearing.tells_story(_lead()), "and a bounty")
	Journal.follow(state.progression, "letter_pell")
	assert_false(_lead()["main"], "a letter followed on its own row")
	arrow.main = Bearing.tells_story(_lead())
	assert_eq(arrow.ink(), UiStyle.GOLD, "is the main story still: gold")
	Journal.follow(state.progression, Journal.STORY)
	arrow.main = Bearing.tells_story(_lead())
	assert_eq(arrow.ink(), UiStyle.GOLD, "the story again")
	assert_false(Bearing.tells_story({}), "nowhere to head for")


## « Relics found (0/4) », without an arrow, was all one got for going back to the story by its last row.
func test_the_relics_followed_lead_where_the_story_goes_next() -> void:
	state.questing.finish_dialogue("elder")
	state.progression.quests[Relics.quest_id()] = {"progress": 0, "done": false}
	var story := _lead()
	assert_true(Journal.follow(state.progression, Relics.quest_id()))
	var lead := _lead()
	for what: String in ["step", "place", "map_id", "cell", "who"]:
		assert_eq(lead[what], story[what], what)
	assert_eq(Journal.followed(state.progression, state.settlement, state.pack.items), Relics.quest_id(), "and keep the bow")
	assert_true(Bearing.tells_story(lead))
	assert_eq(Bearing.behind(lead, state.progression, state.settlement, state.pack.items), {}, "the one place, marked once")


# ---- The hollow diamond -------------------------------------------------------------

func test_the_main_story_waits_behind_a_side_quest() -> void:
	state.questing.finish_dialogue("elder")
	state.progression.quests["cheese_run"] = {"progress": 0, "done": false}
	assert_eq(Bearing.behind(_lead(), state.progression, state.settlement, state.pack.items), {}, "the story leads: nothing behind it")
	Journal.follow(state.progression, "cheese_run")
	var behind := Bearing.behind(_lead(), state.progression, state.settlement, state.pack.items)
	assert_true(behind["main"], "behind the cheese, the story")
	assert_eq(behind, Bearing.main(state.progression, state.settlement, state.pack.items))
	assert_eq(behind["who"], "innkeeper", "its next step: Sela's work")
	# The ladle won posts Greymaw's notice (PIX-170).
	state.progression.hunted.append("tidecaller")
	Journal.follow(state.progression, "greymaw")
	behind = Bearing.behind(_lead(), state.progression, state.settlement, state.pack.items)
	assert_true(behind["main"], "and behind a bounty, the story")
	assert_eq(behind, Bearing.main(state.progression, state.settlement, state.pack.items))


func test_the_map_keeps_the_main_story_as_a_hollow_diamond() -> void:
	var world: World = autofree(preload("res://test/bare_world.gd").new())
	world.hud = Hud.new()
	var painting = autofree(MapPainting.new())
	painting.world = world
	painting.map = MapData.load_by_id("town")
	painting.home = false
	# The hero in the village: their way off the page starts here.
	world.map = painting.map
	var lead := {"who": "", "map_id": "town", "cell": Vector2i(10, 10), "main": false}
	world.hud.next.bearing = lead
	assert_eq(painting.places.goal_cell(), Vector2i(10, 10))
	assert_eq(painting.places.story_cell(), Bearing.NOWHERE, "the story leads itself, or nothing's behind")
	world.hud.next.story = {"who": "", "map_id": "town", "cell": Vector2i(30, 20), "main": true}
	assert_eq(painting.places.story_cell(), Vector2i(30, 20), "the main story's place, kept")
	world.hud.next.story = {"who": "", "map_id": "overworld", "cell": Vector2i(16, 61), "main": true}
	assert_eq(painting.places.story_cell(), Bearing.way_out("town", "overworld"), "on another map: the door that starts the way")
	world.hud.next.story = {"who": "", "map_id": "town", "cell": Vector2i(10, 10), "main": true}
	assert_eq(painting.places.story_cell(), Bearing.NOWHERE, "where the two meet, the goal's diamond says it")
	world.hud.next.story = {"who": "", "map_id": "town", "cell": Vector2i(30, 20), "main": true}
	var marks := GameState.settings.quest_marks
	GameState.settings.quest_marks = false
	assert_eq(painting.places.story_cell(), Bearing.NOWHERE, "the quest marks turned off")
	GameState.settings.quest_marks = marks


func test_the_hollow_diamond_is_a_gold_band_round_a_hole() -> void:
	var shown := Transform2D()
	var filled := Waypoints.diamond_bands(8.0, false, shown)
	assert_eq(filled, [[11.0, 8.0, false], [8.0, 0.0, true]], "the goal's: a dark rim, gold to the middle")
	var hollow := Waypoints.diamond_bands(8.0, true, shown)
	assert_eq(hollow.map(func(band: Array) -> bool: return band[2]), [false, true, false], "dark, gold, dark")
	assert_eq(hollow[0], filled[0], "the same rim")
	assert_gt(float(hollow[-1][1]), 0.0, "and the page shows through the middle")
	# Twice the size on the screen: whole screen pixels still.
	for band: Array in Waypoints.diamond_bands(8.0, true, Transform2D().scaled(Vector2(1.5, 1.5))):
		assert_eq(band[0] * 1.5, roundf(band[0] * 1.5))


# ---- Chapter cards ------------------------------------------------------------------

func test_each_chapter_card_is_due_once() -> void:
	state.progression.prologue = Prologue.MAREN
	assert_eq(MainQuest.card_due(state.progression, state.settlement), 0, "not on the Night of Ash")
	state.progression.prologue = Prologue.DONE
	assert_eq(MainQuest.card_due(state.progression, state.settlement), 1, "the day begins: chapter one")
	state.mark_seen(MainQuest.card_id(1))
	assert_eq(MainQuest.card_due(state.progression, state.settlement), 0, "shown once")
	state.questing.finish_dialogue("elder")
	state.settlement.town_tier = 1
	state.progression.quests["slime_trouble"] = {"progress": 3, "done": true}
	state.progression.quests["herbs_for_vex"] = {"progress": 1, "done": true}
	assert_eq(MainQuest.card_due(state.progression, state.settlement), 2, "the letter to Saltmere")
	assert_eq(MainQuest.title_of(2), "The Letter to Saltmere")
	state.mark_seen(MainQuest.card_id(2))
	assert_eq(MainQuest.card_due(state.progression, state.settlement), 0)
	state.questing.finish_dialogue("saltmere_wenna")
	assert_eq(MainQuest.card_due(state.progression, state.settlement), 0, "still chapter two: the ladle")
	state.spoils.defeat_monster(Hunts.fighter("tidecaller"), "seacave", "", 10)
	assert_eq(MainQuest.card_due(state.progression, state.settlement), 0, "still chapter two: Maren sees it")
	state.mark_seen("maren_tam")
	assert_eq(MainQuest.card_due(state.progression, state.settlement), 3)
	assert_has(state.progression.story_seen, "chapter_2", "kept in the story ledger")


func test_a_hero_who_ran_ahead_sees_only_the_chapter_they_are_in() -> void:
	for named: String in ["tidecaller", "seam_warden", "hollow_captain"]:
		state.progression.hunted.append(named)
	state.mark_seen("maren_oskar")
	assert_eq(MainQuest.card_due(state.progression, state.settlement), 5, "the Frostgate's, not the three before it")
	state.mark_seen(Story.ending_scene(Homecoming.HOME))
	assert_eq(MainQuest.card_due(state.progression, state.settlement), 9, "the first lamp's, after the credits")
	state.mark_seen(FirstLamp.SCENE)
	assert_eq(MainQuest.card_due(state.progression, state.settlement), 0, "a story told has no card left")


func _card(number: int, still: bool) -> ChapterScreen:
	var kept: bool = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = still
	var card := ChapterScreen.new()
	card.number = number
	add_child(card)
	await wait_process_frames(1)
	GameState.settings.reduce_motion = kept
	return card


func _close(card: ChapterScreen) -> void:
	if is_instance_valid(card) and not card.is_queued_for_deletion():
		card.close()
	await wait_process_frames(1)
	get_tree().paused = false


func test_a_chapter_card_says_its_number_and_title_and_its_book_rises() -> void:
	GameState.progression.story_seen.assign(["chapter_1", "chapter_2"])
	var card := await _card(3, false)
	GameState.progression.story_seen.clear()
	assert_eq(card._number.text, "Chapter 3")
	assert_eq(card._title.text, "The Letter\nto Blackiron")
	assert_eq(card._title.get_theme_font("font"), UiStyle.title_font(), "in a title card's type, as the dawn's card (PIX-534)")
	assert_eq(card.rose, BookPage.RISES, "coming in, the book rises onto the desk")
	assert_true(get_tree().paused, "the world holds still meanwhile")
	var press := InputEventKey.new()
	press.physical_keycode = KEY_E
	press.keycode = KEY_E
	press.pressed = true
	card._unhandled_input(press)
	assert_true(card.is_queued_for_deletion(), "E lets it go sooner")
	await _close(card)


func test_a_click_anywhere_lets_a_chapter_card_go() -> void:
	var card := await _card(3, false)
	for piece: Control in card.find_children("*", "Control", true, false):
		assert_true(piece == card.ground or piece.mouse_filter == Control.MOUSE_FILTER_IGNORE, "%s lets it through" % card.get_path_to(piece))
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	card.ground.gui_input.emit(click)
	assert_true(card.is_queued_for_deletion())
	await _close(card)


func test_with_reduce_motion_a_chapter_card_stands_there_at_once() -> void:
	var card := await _card(5, true)
	assert_eq(card.rose, 0.0, "nothing slides")
	for piece: CanvasItem in [card.book, card._plate, card._title, card._mark]:
		assert_eq(piece.modulate.a, 1.0)
	assert_null(card._plate.material, "nor paints in")
	assert_eq(card._line.visible_ratio, 1.0, "nor is written")
	await _close(card)


## The honest page (PIX-253 step 8) keeps its own words: no line of a road
## not written yet, nor its postmark, over the plate of the last one told.
func test_to_be_continued_stands_over_the_last_chapters_plate() -> void:
	var card := ChapterScreen.new()
	card.number = 8
	card.continued = true
	add_child(card)
	assert_eq(card._number.text, "To be continued")
	assert_eq(card._title.text, "Coming\nHome")
	assert_eq(card._line.text, "")
	assert_null(card._mark)
	assert_eq(card._plate.texture, ChapterScreen.plate_of(7))
	await _close(card)


## Every chapter of the main story has its plate, and its line (under sixty
## letters) in both languages, all of it on the page and clear of the
## postmark, at both sizes of reading text.
func test_every_chapter_has_its_plate_and_its_line_in_both_languages() -> void:
	var large: bool = GameState.settings.large_text
	var english: Array[String] = []
	for lang: String in ["en", "fr"]:
		Text.apply(lang)
		for number in range(1, MainQuest.chapters().size() + 1):
			var name := "%d, %s" % [number, lang]
			var line := MainQuest.line_of(number)
			assert_between(line.length(), 10, 59, name)
			if lang == "en":
				english.append(line)
			else:
				assert_ne(line, english[number - 1], "%s: said in French" % name)
			assert_not_null(ChapterScreen.plate_of(number), "%s: its plate" % name)
			for big: bool in [false, true]:
				GameState.settings.large_text = big
				var card := await _card(number, true)
				var room := Book.box(Book.marks("chapter")["words"])
				var words := card._number.get_parent() as Control
				assert_true(room.encloses(words.get_rect()), "%s: the words keep to their room" % name)
				assert_eq(words.size, room.size, name)
				assert_eq(card._title.get_theme_font_size("font_size"), UiStyle.TITLE, "%s: at the title's own size" % name)
				var mark := card._mark.get_rect()
				for label: Label in [card._number, card._title]:
					var px := label.get_theme_font_size("font_size")
					var ends := label.global_position.x + Book.widest(label.text.split("\n"), px, true)
					# The waves' end: the ring is the right two thirds.
					assert_true(ends < mark.position.x or label.global_position.y > mark.end.y or ends < mark.end.x - 31 * Book.PX, "%s: clear of the postmark" % name)
				await _close(card)
	GameState.settings.large_text = large
	Text.apply("en")


# ---- The save -----------------------------------------------------------------------

func test_the_satchel_and_the_cards_come_back_with_the_save() -> void:
	state.questing.finish_dialogue("elder")
	state.questing.finish_dialogue("saltmere_wenna")
	state.mark_seen(MainQuest.card_id(1))
	state.progression.quests["cheese_run"] = {"progress": 0, "done": false}
	Journal.follow(state.progression, "cheese_run")
	var after: Dictionary = state.to_dict()
	assert_has(after["storySeen"], "chapter_1", "a card shown is a story moment seen")
	var reloaded: Node = autofree(GameStateScript.new())
	reloaded.apply(SaveCodec.reread(after))
	assert_eq(MainQuest.card_due(reloaded.progression, reloaded.settlement), MainQuest.card_due(state.progression, state.settlement), "and it comes back the same")
	assert_eq(Letters.satchel(reloaded.progression).map(func(carried: Dictionary) -> bool: return carried["delivered"]), [true, false, false, false])
