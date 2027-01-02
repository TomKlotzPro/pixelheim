extends GutTest
## The journal as pages of the courier's book, in every language and with
## Large reading text: no line crosses the book's fold, runs off its page or
## stands on another; every letter is read whole; every place of the
## postmarks a key away from the next.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const LANGUAGES := ["en", "fr", "pseudo"]
## Where the left page's words must end and the right page's may begin, before
## and after the fold's shade; the foot of both pages and the right one's edge.
const LEFT_ENDS := 612.0
const RIGHT_BEGINS := 660.0
const FOOT := 640.0
const RIGHT_ENDS := 1236.0

var _lent: Node
var _kept := {}


func before_each() -> void:
	for key: String in ["hero", "pack", "settlement", "progression", "post", "dirty"]:
		_kept[key] = GameState.get(key)
	_kept["discovered"] = GameState.world.discovered.duplicate(true)
	_lent = GameStateScript.new()
	_lent.new_game("Aldegonde", "warrior")
	for key: String in ["hero", "pack", "settlement", "progression", "post"]:
		GameState.set(key, _lent.get(key))
	GameState.settings.reduce_motion = true


func after_each() -> void:
	for key: String in ["hero", "pack", "settlement", "progression", "post", "dirty"]:
		GameState.set(key, _kept[key])
	GameState.world.discovered = _kept["discovered"]
	GameState.settings.reduce_motion = false
	GameState.settings.large_text = false
	Text.apply("en")
	_lent.free()
	get_tree().paused = false


## A hero midway: quests of every group, letters read and to deliver, the
## post carried, delivered and stamped all over.
func _midway(letters: Array) -> void:
	GameState.progression.quests.merge({
		"slime_trouble": {"progress": 2, "done": false}, "cheese_run": {"progress": 0, "done": false},
		"maren_relics": {"progress": 0, "done": false}, "garrick_seam": {"progress": 0, "done": false},
		"sela_rum": {"progress": 0, "done": false}, "pike_wisp": {"progress": 0, "done": false},
		"mabel_watchword": {"progress": 0, "done": false}, "pip_fish": {"progress": 0, "done": true},
	})
	GameState.progression.hunted.append("tidecaller")
	GameState.pack.add_item("cheese_wheel")
	GameState.questing.open_tin()
	for who: String in letters:
		GameState.questing.deliver(who)
	Atlas.walk_all(GameState.world.discovered)
	var ids: Array[String] = []
	for thread: Dictionary in Post.threads():
		for piece: Dictionary in thread["pieces"]:
			ids.append(piece["id"])
	for at in ids.size():
		GameState.post.bag.append(ids[at])
		if at > 3:
			Post.hand_over(GameState.post, ids[at])
			Post.stamp(GameState.post, ids[at], Post.book()[at % Post.book().size()]["place"], at)
	_reigning()
	for id: String in [Bells.dawn_id(), Bells.collar_id(), Story.ending_scene(Homecoming.HOME)]:
		GameState.mark_seen(id)
	for id: String in Pebbles.data()["deeds"]:
		GameState.progression.pebbles[id] = {"day": 2}


## A crown whose realm is whole, its country born: every line the Reign can hold.
func _reigning() -> void:
	GameState.progression.story_seen.append_array([Crowning.CROWNED, "crown:queen", Court.answers().keys()[0]])
	var realm := {"crowned": 110, "court": 111, "freed": {}, "joined": {}, "country": {"name": "highlantern", "cloth": "green", "device": "feather", "day": 1234}}
	for entry: Dictionary in Realm.camps():
		realm["freed"][entry["id"]] = 112
	for entry: Dictionary in Realm.places():
		realm["joined"][entry["id"]] = {"day": 113, "kept": entry["id"] != "saltmere"}
	GameState.settlement.realm = realm


func _open(tab: String) -> JournalScreen:
	var screen := JournalScreen.new()
	screen.tab = tab
	add_child_autofree(screen)
	return screen


## What is wrong with the lines the page shows now.
func _faults(screen: JournalScreen, where: String) -> Array[String]:
	var out: Array[String] = []
	var boxes: Array = []
	for label: Label in screen.book.find_children("*", "Label", true, false):
		if not label.is_visible_in_tree() or label.text == "" or screen.tabs_row.is_ancestor_of(label):
			continue
		var box := label.get_global_rect()
		if is_instance_valid(screen.reader) and screen.reader.is_ancestor_of(label):
			box = screen.reader.get_global_rect()
		var said := "%s: %s %s" % [where, label.text.left(50).replace("\n", " "), box]
		if box.position.x < FOOT and box.end.x > LEFT_ENDS:
			out.append("over the fold, " + said)
		if box.position.x >= FOOT and (box.position.x < RIGHT_BEGINS or box.end.x > RIGHT_ENDS):
			out.append("off the right page, " + said)
		if box.end.y > FOOT:
			out.append("under the page, " + said)
		# The slip is paper pinned over the map.
		if not screen.slip.is_ancestor_of(label):
			var ink := box.grow_individual(-1, -5, -1, -5)
			for other: Array in boxes:
				if ink.intersects(other[0]):
					out.append("on \"%s\", %s" % [other[1], said])
			boxes.append([ink, label.text.left(30).replace("\n", " ")])
	return out


func test_no_line_crosses_the_fold_nor_stands_on_another() -> void:
	_midway(["saltmere_wenna", "mines_pell", "greyhold_ulla", "frost_aske"])
	GameState.progression.quests["letter_morvax"] = {"progress": 1, "done": true}
	var wrong: Array[String] = []
	for language: String in LANGUAGES:
		Text.apply(language)
		for large: bool in [false, true]:
			GameState.settings.large_text = large
			for tab: String in JournalScreen.TABS:
				var screen := _open(tab)
				assert_eq(screen.tab, tab)
				var ribbon := screen.tabs_row.get_child(0) as Control
				assert_gte(ribbon.global_position.x, FOOT, "%s: the ribbons keep to the right page" % language)
				for at in maxi(1, mini(screen.count(), 24)):
					if tab not in ["feats", "reign"]:
						screen.choose(at)
					for leaf in screen.leaves():
						wrong.append_array(_faults(screen, "%s%s %s %d" % [language, " large" if large else "", tab, at]))
						if screen.leaves() > 1:
							screen.turn(1)
				screen.close()
	assert_eq(wrong.size(), 0, "\n".join(wrong.slice(0, 40)))


## Every quest there is on its card: its words clear of E's line and of what
## it pays, and 18 px and up beside its giver's face.
func test_every_quests_card_holds_its_words() -> void:
	for quest: Dictionary in Quests.all():
		GameState.progression.quests[quest["id"]] = {"progress": 0, "done": false}
	var wrong: Array[String] = []
	for language: String in ["en", "fr"]:
		Text.apply(language)
		for large: bool in [false, true]:
			GameState.settings.large_text = large
			var screen := _open("quests")
			for at in screen.quests.rows.size():
				screen.selected = at
				screen.quests.show_chosen()
				wrong.append_array(_faults(screen, "%s%s %s" % [language, " large" if large else "", screen.quests.rows[at]["id"]]))
				if screen.reader.position.x > 800.0:
					assert_gte(screen.quests.detail.get_theme_font_size("font_size"), 18, screen.quests.rows[at]["id"])
			screen.close()
	assert_eq(wrong.size(), 0, "\n".join(wrong.slice(0, 30)))


## Maren's five letters and what came back, whole, whoever reads them.
func test_every_letter_is_read_whole() -> void:
	_midway(["saltmere_wenna", "mines_pell", "greyhold_ulla", "frost_aske"])
	GameState.progression.quests["letter_morvax"] = {"progress": 1, "done": true}
	for language: String in LANGUAGES:
		Text.apply(language)
		for large: bool in [false, true]:
			GameState.settings.large_text = large
			var screen := _open("letters")
			for at in screen.pages.size():
				screen.choose(at)
				var read := ""
				for leaf in screen.leaves():
					read += " ".join(screen.about.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text.replace("\n", " "))) + " "
					if screen.leaves() > 1:
						screen.turn(1)
				var quest: Dictionary = screen.pages[at]["quest"]
				for line: String in Letters.answer(quest):
					assert_true(line.get_slice(" ", line.get_slice_count(" ") - 1) in read, "%s large %s %s: %s" % [language, large, quest["id"], line])
			screen.close()


func test_the_told_story_fits_the_slip() -> void:
	GameState.progression.prologue = Prologue.DONE
	GameState.progression.story_seen.append_array(["bells_collar", Story.ending_scene(Homecoming.HOME), FirstLamp.SCENE])
	for language: String in LANGUAGES:
		Text.apply(language)
		var screen := _open("quests")
		Layout.clear(screen.slip)
		screen.map._write_slip(Text.t("The story is told"), "", MainQuest.hint(GameState.progression, GameState.settlement), "", "", false)
		assert_eq(_faults(screen, language), [] as Array[String])
		screen.close()


## The row of ribbons has no room for one more: a page goes over another's
## (JournalScreen.OVER) before the words touch the ribbons' seams.
func test_every_ribbon_keeps_room_round_its_word() -> void:
	_midway(["saltmere_wenna"])
	for language: String in ["en", "fr"]:
		Text.apply(language)
		for large: bool in [false, true]:
			GameState.settings.large_text = large
			var screen := _open("quests")
			for chip: Control in screen.tabs_row.get_children():
				var word := chip.find_children("*", "Label", true, false)[0] as Label
				assert_gte((chip.size.x - word.size.x) / 2.0, 5.0, "%s%s: %s" % [language, " large" if large else "", word.text])
			screen.close()


func test_every_postmark_is_a_key_away() -> void:
	_midway(["saltmere_wenna"])
	var screen := _open("book")
	for by: int in [1, -1]:
		var seen := {}
		for i in screen.postmarks.places.size():
			screen.choose(screen.postmarks.place_by(by))
			seen[screen.selected] = true
		assert_eq(seen.size(), screen.postmarks.places.size())
