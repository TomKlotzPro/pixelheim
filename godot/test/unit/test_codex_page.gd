extends GutTest
## The bestiary's spread of the courier's book: every kind drawn, housed and
## within an arrow's reach, no words on other words whoever is chosen, and
## what is said of the met, the unmet, the felled and Fafnyr.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var _kept: Array = []
var lent: Node


func before_each() -> void:
	var settings := GameState.settings
	_kept = [GameState.hero, GameState.progression, settings.reduce_motion, settings.large_text]
	settings.reduce_motion = true
	lent = autofree(GameStateScript.new())
	lent.new_game("Aldegonde", "ranger")
	GameState.hero = lent.hero
	GameState.progression = lent.progression


func after_each() -> void:
	GameState.hero = _kept[0]
	GameState.progression = _kept[1]
	GameState.settings.reduce_motion = _kept[2]
	GameState.settings.large_text = _kept[3]
	Text.apply("en")
	get_tree().paused = false
	await wait_process_frames(1)  # The pages turned, let go of.


func _page() -> CodexScreen:
	var page := CodexScreen.new()
	add_child_autofree(page)
	return page


## Every kind met at `level`, its trick seen, and every named one down.
func _meet_all(level: int) -> void:
	for kind: String in Bestiary.monster_ids():
		lent.progression.met[kind] = level
		lent.progression.felled[kind] = 1234
		lent.progression.tricks.append(kind)
	for named in Hunts.all():
		lent.progression.hunted.append(named["id"])
	lent.hero.mastery = {"beasts": 1234, "undead": 26, "greenskins": 11, "fireborn": 9, "constructs": 0, "outlaws": 49}


func _said(on: Node) -> String:
	return "\n".join(on.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text))


## What `label`'s letters cover, a little in from their line's box.
func _ink(label: Label) -> Rect2:
	var out := Rect2()
	for i in label.text.length():
		var letter := label.get_character_bounds(i)
		if letter.has_area():
			out = out.merge(letter) if out.has_area() else letter
	return Rect2(label.get_global_rect().position + out.position, out.size).grow_individual(0, -4, 0, -3)


func test_every_kind_has_its_drawing_its_country_and_its_thread() -> void:
	var marks := Book.marks("codex")
	var page := _page()
	assert_eq(page.places.size(), Bestiary.monster_ids().size(), "a stamp each")
	for region: String in Bestiary.region_ids():
		assert_true(FileAccess.file_exists("%scodex/habitat_%s.png.import" % [Book.DIR, marks["countries"].get(region)]), "%s has a country" % region)
	for kind: String in Bestiary.monster_ids():
		var drawing := Book.texture("beasts/" + kind)
		assert_not_null(drawing, "%s is drawn" % kind)
		assert_ne(page.country_of(kind), "unknown", "%s lives somewhere" % kind)
		if Tricks.says(kind) != "":
			var fitted: Array = marks["told"][kind]["drawing"]
			assert_eq(drawing.get_size(), Vector2(fitted[0], fitted[1]), "%s: its thread is fitted to its drawing (PARTS in codex_art.py)" % kind)


func test_the_arrows_go_from_every_stamp_to_every_other() -> void:
	var page := _page()
	for from in page.places:
		var seen: Array[String] = [from]
		for at in seen:
			for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
				var to := page.toward(at, way)
				if to not in seen:
					seen.append(to)
		assert_eq(seen.size(), page.places.size(), "all the album from %s" % from)


## The keys themselves, held ones too: the way flows.txt's fit-bestiary-walk
## goes, from the slime to Fafnyr.
func test_a_held_arrow_runs_on_over_the_stamps_and_a_click_chooses() -> void:
	_meet_all(1)
	var page := _page()
	for way: String in ["right", "right", "right", "down", "down", "right", "right", "right", "right"]:
		var key := InputEventAction.new()
		key.action = "move_" + way
		key.pressed = true
		page._unhandled_input(key)
	assert_eq(page.selected, "dragon", "where the walk ends")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	var on_the_wolf := page.book.get_children().filter(func(room: Control) -> bool:
		return room.mouse_default_cursor_shape == Control.CURSOR_POINTING_HAND and room.get_rect().has_point(page.places["wolf"] * Book.PX))
	assert_eq(on_the_wolf.size(), 1, "one stamp under the finger")
	assert_gte(minf(on_the_wolf[0].size.x, on_the_wolf[0].size.y), 44.0, "wide enough for it")
	on_the_wolf[0].gui_input.emit(click)
	assert_eq(page.selected, "wolf", "a click chooses")
	assert_true(page.beast.get_meta("chosen"), "what play.py's focus reads")


## Whoever is chosen, at the numbers of the start or far down the Kings'
## Deep, in either language and either size of type.
func test_no_words_stand_on_others() -> void:
	var wrong: Array[String] = []
	var paper := Rect2(39, 30, 1206, 604)
	for level: int in [1, 99]:
		_meet_all(level)
		for language: String in ["en", "fr"]:
			Text.apply(language)
			for large: bool in [false, true]:
				GameState.settings.large_text = large
				var page := _page()
				var still: Dictionary[Label, Rect2] = {}
				for label: Label in page.book.find_children("*", "Label", true, false):
					if not page.beast.is_ancestor_of(label) and not page.lesson.is_ancestor_of(label):
						still[label] = _ink(label)
				for kind in page.places:
					page.choose(kind)
					var boxes := still.duplicate()
					for part: Control in [page.beast, page.lesson]:
						for label: Label in part.find_children("*", "Label", true, false):
							boxes[label] = _ink(label)
					var slip := page.beast.get_node_or_null("note")
					var all := boxes.keys()
					for i in all.size():
						var label: Label = all[i]
						var who := "%s %s%s, %d: « %s »" % [kind, language, " large" if large else "", level, label.text]
						if not paper.encloses(boxes[label]):
							wrong.append("%s off the page %s" % [who, boxes[label]])
						if slip != null and slip.is_ancestor_of(label) and not Rect2(414, 120, 207, 240).encloses(boxes[label]):
							wrong.append("%s off its slip %s" % [who, boxes[label]])
						for j in range(i + 1, all.size()):
							if (boxes[label] as Rect2).intersects(boxes[all[j]]):
								wrong.append("%s on « %s »" % [who, (all[j] as Label).text])
				page.free()
	assert_eq(wrong.size(), 0, "\n".join(wrong.slice(0, 40)))


## PIX-456: before the first tier the card says what the bonus is, and one
## not met says where it lives; a boss keeps its secret (PIX-468).
func test_one_not_met_says_where_it_roams_and_no_more() -> void:
	var page := _page()
	var first: String = Bestiary.monster_ids()[0]
	assert_eq(page.selected, first, "nothing met: the album's first")
	assert_string_contains(_said(page.lesson), "10 more for +5% damage against them.")
	assert_string_contains(_said(page.lesson), "Every kill teaches.")
	assert_string_contains(_said(page.beast).replace("\n", " "), "Roams %s." % ", ".join(Bestiary.where_found(first).slice(0, 2)))
	assert_false(_said(page.beast).contains(Bestiary.monster(first)["name"]), "no name yet")
	var secret: String = Bestiary.monster_ids().filter(func(id: String) -> bool: return Bestiary.where_found(id).is_empty())[0]
	page.choose(secret)
	assert_string_starts_with(_said(page.beast), "???")


func test_one_met_is_named_in_the_players_language_with_its_numbers() -> void:
	lent.progression.met = {"wolf": 9}
	lent.progression.felled = {"wolf": 13}
	for language: String in ["en", "fr"]:
		Text.apply(language)
		var page := _page()
		assert_eq(page.selected, "wolf", "the one met")
		var said := _said(page.beast)
		assert_string_contains(said, {"en": "Wolf", "fr": "Loup"}[language])
		assert_string_contains(said, Text.t("Lv %d") % 9)
		assert_string_contains(said, str(CodexScreen.numbers_of("wolf")["health"]))
		assert_string_contains(said, Text.t("%d slain") % 13)
		assert_string_contains(said, Text.t("It has a trick.\nFind out the hard way."))
		lent.progression.tricks.assign(["wolf"])
		page._show()
		assert_string_contains(_said(page.beast), Tricks.says("wolf"))
		lent.progression.tricks.clear()
		page.free()
	assert_gt(CodexScreen.numbers_of("wolf")["health"], roundi(Bestiary.monster("wolf")["maxHp"] * Bestiary.health_scale(9)), "as strong as where it was met")


func test_one_that_only_goes_by_a_name_has_that_ones_numbers() -> void:
	lent.progression.met = {"frost_drake": 13, "wolf": 5}
	var rimefang := Hunts.fighter("rimefang")
	var shown := CodexScreen.numbers_of("frost_drake")
	assert_eq([shown["level"], shown["health"], shown["damage"], shown["defence"]], [13, rimefang["maxHp"], rimefang["attack"], rimefang["defense"]])
	assert_ne(CodexScreen.numbers_of("wolf")["health"], Hunts.fighter("greymaw")["maxHp"], "wolves roam: a wolf's own")


## A save from before kinds were told apart (PIX-188), or counted, keeps its
## family's word: all its beasts met, and no « 0 slain » of one that fell.
func test_an_older_save_keeps_its_familys_word() -> void:
	lent.hero.mastery = {"beasts": 12}
	var page := _page()
	for kind in page.places:
		page.choose(kind)
		var met := Bestiary.family_of(kind) == "beasts"
		assert_eq(page.stamps.has(kind), met, "%s's stamp" % kind)
		assert_eq(_said(page.beast).contains(Text.t("Health")), met, "%s's numbers" % kind)
		assert_false(_said(page.beast).contains("slain"), "%s's count, never kept" % kind)
	assert_string_contains(_said(page.book), "12/25")


func test_fafnyr_is_freed_never_slain() -> void:
	_meet_all(20)
	for language: String in ["en", "fr"]:
		Text.apply(language)
		var page := _page()
		page.choose("dragon")
		var said := _said(page.beast)
		assert_false(said.contains(Text.t("%d slain") % 1234), "%s: no count" % language)
		assert_string_contains(said, Text.t("\"Freed, not slain. Do write that down.\""))
		page.choose("wolf")
		assert_string_contains(_said(page.beast), Text.t("%d slain") % 1234, "a wolf's is counted")
		page.free()


## What moves ends where Reduce motion has it at once: the drawing on its
## feet, the note down, the thread all out, the courier at his mark, the
## ring closed, the wax up, a stamp newly met flat over its place.
func test_what_moves_comes_to_rest_where_it_would_stand() -> void:
	lent.progression.met = {"wolf": 4}
	lent.progression.tricks.assign(["wolf", "crab"])
	lent.hero.mastery = {"beasts": 37}
	GameState.settings.reduce_motion = false
	var first := _page()
	assert_false(first.stamps["wolf"].visible, "a hero's very first is stuck as they look")
	first.close()
	lent.progression.met["crab"] = 3
	CodexScreen._last["poured"] = {}
	var moving := _page()
	assert_true(moving.stamps["wolf"].visible, "and there from then on")
	assert_eq(moving.selected, "crab", "opens on the one newly met")
	assert_false(moving.stamps["crab"].visible, "its stamp still to be stuck")
	var at_rest := func(page: CodexScreen) -> Array:
		var out := ["note", "drawing", "thread", "runner"].map(func(part: String) -> Rect2: return (page.beast.get_node(part) as Control).get_rect())
		out.append_array([page.beast.get_node("note").modulate.a, page.stamps["crab"].visible, page.stamps["crab"].scale])
		for strip: TextureRect in [page.beast.get_node("runner"), page.ring, page.seals["beasts"]]:
			out.append((strip.texture as AtlasTexture).region)
		return out
	await get_tree().create_timer(1.4).timeout
	var moved: Array = at_rest.call(moving)
	GameState.settings.reduce_motion = true
	assert_eq(moved, at_rest.call(_page()))


func test_a_seal_fills_by_thirds_of_a_tier_and_turns_gold() -> void:
	var frames := [0, 3, 4, 9, 10, 15, 24, 25, 49, 50, 900].map(CodexScreen.poured)
	assert_eq(frames, [0, 0, 1, 2, 3, 4, 5, 6, 8, 9, 9])


func test_a_kill_is_counted_by_its_kind_and_kept_in_the_save() -> void:
	for i in 3:
		lent.spoils.defeat_monster(Bestiary.spawn("wolf"), "", "", 1)
	lent.spoils.defeat_monster(Bestiary.spawn("crab"), "", "", 1)
	assert_eq(lent.progression.felled, {"wolf": 3, "crab": 1})
	assert_eq(lent.hero.mastery["beasts"], 4, "and they add up to their family's")
	lent.spoils.defeat_monster(Bestiary.spawn("dragon"), "", "", 1)
	assert_true(lent.progression.met.has("dragon"), "Fafnyr is met")
	assert_false(lent.progression.felled.has("dragon") or lent.hero.mastery.has("fireborn"), "and freed: no kill, and no slayer made of it")
	var kept: Dictionary = SaveCodec.from_file(SaveCodec.to_file(lent.to_dict()))
	assert_eq(int(ProgressionState.from_dict(kept).felled["wolf"]), 3, "saved")
	kept.erase("felled")
	assert_eq(ProgressionState.from_dict(kept).felled, {}, "an older save starts at none")
