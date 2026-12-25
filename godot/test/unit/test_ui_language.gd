extends GutTest
## One UI language (PIX-213): every full screen has its title in one place
## and its keys along the bottom in one order - leaving last, as "Esc
## close" - keys stand on keycaps inside the buttons, the gold is shown one
## way, and the codex fits its page.

## Sequences, not screens: their keys stand top right while a story runs.
## Scenes that play out with keys of their own: the rank-up's fork rides in
## its letterbox (PIX-388).
const SEQUENCES := ["dawn_screen.gd", "reveal_screen.gd", "rankup_screen.gd"]
const FULL_SCREENS := [
	"codex_screen.gd", "create_screen.gd", "inventory_screen.gd", "journal_screen.gd",
	"ledger_screen.gd", "map_screen.gd", "options_screen.gd", "skills_screen.gd", "shop_screen.gd",
]


func _scripts() -> Dictionary:
	var out := {}
	for file: String in DirAccess.get_files_at("res://scripts"):
		if file.ends_with(".gd"):
			out[file] = FileAccess.get_file_as_string("res://scripts/" + file)
	return out


## The footer lines the scripts write: screen_footer's, and _footer()'s.
func _footer_lines() -> Array[String]:
	var lines: Array[String] = []
	var called := RegEx.create_from_string("UiStyle\\.screen_footer\\((?:Text\\.t\\()?\\s*\"([^\"]*)\"")
	var returned := RegEx.create_from_string("func _footer\\(\\) -> String:\\s*return (?:Text\\.t\\()?\"([^\"]*)\"")
	var sources := _scripts()
	for file: String in sources:
		for found in called.search_all(sources[file]) + returned.search_all(sources[file]):
			lines.append(found.get_string(1))
	return lines


func test_screens_use_the_one_footer() -> void:
	var sources := _scripts()
	for file: String in sources:
		if file == "ui_style.gd" or file in SEQUENCES:
			continue
		assert_false(sources[file].contains("UiStyle.footer("), "%s puts its keys where every screen does (screen_footer)" % file)


func test_leaving_comes_last_and_is_called_close() -> void:
	var lines := _footer_lines()
	assert_gt(lines.size(), 10, "the footers were found")
	for line in lines:
		var commands := RegEx.create_from_string(" {4,}").sub(line.strip_edges(), "\t", true).split("\t")
		for index in commands.size():
			if commands[index].contains("Esc"):
				assert_eq(index, commands.size() - 1, "Esc last in: %s" % line)
				assert_true(commands[index].ends_with("  close"), "leaving is 'close' in: %s" % line)


func test_full_screens_set_their_title_in_one_place() -> void:
	var sources := _scripts()
	for file: String in FULL_SCREENS:
		assert_true(sources[file].contains("UiStyle.title(") or sources[file].contains("open_book(") or sources[file].contains("open_goods("), "%s titles with UiStyle.title, or as a page of the book does" % file)


func test_gold_is_shown_one_way() -> void:
	var sources := _scripts()
	for file: String in sources:
		assert_false(sources[file].contains("\"Gold: %d\"") or sources[file].contains("\"Gold %d"), "%s shows the purse, not words" % file)
	var purse := UiStyle.purse(42)
	add_child_autofree(purse)
	assert_eq((purse.get_node("sum") as Label).text, "42")
	UiStyle.purse_set(purse, 7)
	assert_eq((purse.get_node("sum") as Label).text, "7")


func test_a_buttons_key_stands_on_a_keycap() -> void:
	var button := UiStyle.button("Play", func() -> void: pass, "{key:interact}")
	add_child_autofree(button)
	assert_eq(button.text, "", "no key spelled into the words")
	var row := button.get_node("keyed")
	assert_eq((row.get_child(1) as Label).text, "Play")
	assert_eq((row.get_child(0).get_child(0) as Label).text, Controls.shown("{key:interact}"))
	UiStyle.button_keyed(button, "Z", "Sell all 3")
	assert_eq(button.get_children().filter(func(child: Node) -> bool: return child.name == "keyed").size(), 1, "relabelled, not doubled")
	var sources := _scripts()
	for file: String in sources:
		assert_false(sources[file].contains("UiStyle.button(UiStyle.keyed("), "%s puts the key on a cap" % file)


func test_the_codex_bestiary_fits_its_page() -> void:
	var script := preload("res://scripts/codex_screen.gd")
	var kinds: int = Bestiary._data()["monsters"].size()
	assert_gte(script.pages() * script.PAGE_ROWS, kinds, "every kind on some page")
	# A row is 28 px and 6 apart; the page line on top; the card's inside is
	# its inset in (PIX-388).
	assert_lte(float(script.PAGE_ROWS * 34 + 24), script.CARD.size.y - 2 * UiStyle.INSET, "a page fits the card")


## PIX-456: before the first tier the note says what the bonus is, and an
## unmet foe's row says where it lives instead of one sentence down the page.
func test_the_codex_names_the_bonus_and_where_the_unmet_live() -> void:
	var kept := [GameState.hero, GameState.progression]
	var lent: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	lent.new_game("Aldegonde", "ranger")
	GameState.hero = lent.hero
	GameState.progression = lent.progression
	var codex: Node = preload("res://scripts/codex_screen.gd").new()
	add_child_autofree(codex)
	var words := func() -> Array: return codex.body.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	assert_has(words.call(), "10 more for +5% damage against them.")
	codex.tab = 1
	codex._show()
	var first: String = Bestiary.monster_ids()[0]
	assert_has(words.call(), "Roams %s." % ", ".join(Bestiary.where_found(first).slice(0, 2)), "the unmet %s's row" % first)
	codex.close()
	GameState.hero = kept[0]
	GameState.progression = kept[1]
	await wait_process_frames(1)  # the first tab's rows, let go of, freed


## PIX-468: a met foe's row leads with its name, in the player's language;
## an unmet one with no pack to point at (a boss) says "???" and no more
## (PIX-456), in either.
func test_a_bestiary_row_names_the_met_and_keeps_a_boss_unknown() -> void:
	var kept := [GameState.hero, GameState.progression]
	var lent: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	lent.new_game("Aldegonde", "ranger")
	GameState.hero = lent.hero
	GameState.progression = lent.progression
	var ids := Bestiary.monster_ids()
	var met: String = ids[0]
	var secret: String = ids.filter(func(id: String) -> bool: return Bestiary.where_found(id).is_empty())[0]
	lent.progression.met = {met: 1}
	var english: String = Bestiary.monster(met)["name"]
	for lang: String in ["en", "fr"]:
		Text.apply(lang)
		var codex: Node = preload("res://scripts/codex_screen.gd").new()
		add_child_autofree(codex)
		codex.tab = 1
		var rows := {}
		for id: String in [met, secret]:
			codex.page = ids.find(id) / codex.PAGE_ROWS
			codex._show()
			var lines: Array = codex.body.get_children().filter(func(line: Node) -> bool: return line is HBoxContainer and not line.is_queued_for_deletion())
			rows[id] = lines[ids.find(id) % codex.PAGE_ROWS].find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.atr(label.text))
		assert_eq(rows[met][0], codex.tr(english), "%s: the met %s's name" % [lang, met])
		assert_eq(rows[secret], ["???"], "%s: the unmet %s" % [lang, secret])
		if lang == "fr":
			assert_ne(rows[met][0], english, "its name in French")
		codex.close()
		await wait_process_frames(1)
	Text.apply("en")
	GameState.hero = kept[0]
	GameState.progression = kept[1]


## PIX-690: the Skills card's French read « 1,1x FOR en dégâts », a formula
## in English dress. A multiplier reads « ×1,1 » in French, kept to its stat
## by a narrow no-break space, as a number keeps to its unit.
func test_a_skills_multiplier_reads_in_french() -> void:
	var skills: SkillsScreen = autofree(preload("res://scripts/skills_screen.gd").new())
	var entry := {"skill": {"kind": "damage", "multiplier": 1.1, "stat": "strength", "mpCost": 6}}
	assert_string_starts_with(skills._numbers(entry), "1.1x STR damage · 6 ")
	Text.apply("fr")
	var said := skills._numbers(entry)
	Text.apply("en")
	assert_string_starts_with(said, "×1,1 FOR en dégâts · 6 ")


## PIX-690: the Goblin Digger's French tip ran the second page's card to the
## screen's edge, 5 px of margin against 80. Every kind met and its trick
## seen, every page keeps the card's size, in either language, met at its
## own level or far down the Kings' Deep (PIX-692: met at 99, the longer
## numbers ran the orc's French row 49 px past the card, and with its trick
## wrapping round them twelve rows ran the page 49 px tall).
func test_every_bestiary_page_keeps_its_card() -> void:
	var kept := [GameState.hero, GameState.progression]
	var lent: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	lent.new_game("Aldegonde", "ranger")
	GameState.hero = lent.hero
	GameState.progression = lent.progression
	for id: String in Bestiary.monster_ids():
		if Tricks.says(id) != "":
			lent.progression.tricks.append(id)
	for met_at: int in [1, 99]:
		for id: String in Bestiary.monster_ids():
			lent.progression.met[id] = met_at
		for lang: String in ["en", "fr"]:
			Text.apply(lang)
			var codex: CodexScreen = preload("res://scripts/codex_screen.gd").new()
			add_child_autofree(codex)
			codex.tab = 1
			var card: Control = codex.body.get_parent()
			for page in CodexScreen.pages():
				codex.page = page
				codex._show()
				await wait_process_frames(2)
				assert_eq(card.size.round(), CodexScreen.CARD.size, "%s, met at %d: page %d keeps its card (%.2f x %.2f)" % [lang, met_at, page + 1, card.size.x, card.size.y])
			codex.close()
			await wait_process_frames(1)
	Text.apply("en")
	GameState.hero = kept[0]
	GameState.progression = kept[1]


## PIX-672: the Bestiary and the journal wrote « the Frostgate pass, the ice
## cave » where the map writes « The Frostgate Pass », « The Ice Cave »: a
## region, a relic's place or a named foe's lair that names a place on the
## map spells it as the map does, but for its article; and in French too.
func test_a_place_is_spelt_as_the_map_spells_it() -> void:
	Text.apply("en")
	var said: Array[String] = []
	for region_id: String in Bestiary._data()["regions"]:
		said.append(String(Bestiary.region(region_id)["name"]))
	for relic: Dictionary in Relics.all():
		said.append(String(relic["place"]))
	for kind: String in ["named", "escorts"]:
		var lairs: Dictionary = Bestiary._data()[kind]
		for lair: Dictionary in lairs.values():
			said.append(String(lair["where"]))
	var places: Array = Catalog._data()["places"].values()
	var out: Array[String] = []
	for lang: String in ["en", "fr"]:
		Text.apply(lang)
		for place: String in places:
			var spelt := Text.t(place)
			# But for its article.
			var bare := spelt
			for article: String in ["The ", "La ", "Le ", "Les ", "L'"]:
				if spelt.begins_with(article):
					bare = spelt.substr(article.length())
			for line: String in said:
				var words := Text.t(line)
				var at := words.findn(bare)
				var whole := at >= 0 and (at == 0 or words[at - 1] in [" ", "'"]) and (at + bare.length() == words.length() or not words[at + bare.length()].is_valid_identifier())
				if whole and words.substr(at, bare.length()) != bare:
					out.append("%s: « %s » in « %s », the map's « %s »" % [lang, words.substr(at, bare.length()), words, spelt])
	Text.apply("en")
	assert_eq(out, [] as Array[String], "\n".join(out))
