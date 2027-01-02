extends GutTest
## The game in more than one language (PIX-195): English is the source and
## its own key; the data's words translate as they load, ids never do; a
## format string is translated before it is filled; the catalogue
## (locale/messages.pot) holds what there is to translate.

var fake: Translation


func before_each() -> void:
	fake = Translation.new()
	fake.locale = "xx"
	fake.add_message("Slime Trouble", "Ennuis gluants")
	fake.add_message("Quest accepted: %s. %s", "Quête acceptée : %s. %s")
	fake.add_message("Merchant Odo", "Marchand Odo")
	TranslationServer.add_translation(fake)


func after_each() -> void:
	TranslationServer.remove_translation(fake)
	Text.apply("en")


func _speak_fake() -> void:
	TranslationServer.set_locale("xx")
	Text.forget()


func test_the_datas_words_translate_as_they_load_and_ids_never_do() -> void:
	_speak_fake()
	var quest := Quests.by_id("slime_trouble")
	assert_eq(quest["name"], "Ennuis gluants")
	assert_eq(quest["giver"], "innkeeper", "an id stays an id")
	assert_eq(quest["objective"]["monsterId"], "slime")
	assert_eq(Economy._data()["shops"]["odo"]["keeper"], "Marchand Odo")
	assert_eq(quest["brief"], "Slimes have crept into what's left of Sela's stores. Thin their numbers.", "untranslated words stay English")


func test_a_format_is_translated_before_it_is_filled() -> void:
	_speak_fake()
	assert_eq(Text.t("Quest accepted: %s. %s") % ["Ennuis gluants", "x"], "Quête acceptée : Ennuis gluants. x")
	assert_eq(Text.t(""), "")


func test_english_reads_as_written() -> void:
	Text.apply("en")
	assert_eq(Quests.by_id("slime_trouble")["name"], "Slime Trouble")
	assert_eq(Text.t("Quest accepted: %s. %s"), "Quest accepted: %s. %s")


func test_the_language_follows_the_choice_or_the_system() -> void:
	assert_eq(Text.language_for("fr"), "fr")
	assert_eq(Text.language_for("en"), "en")
	assert_true(Text.LANGUAGES.has(Text.language_for("")), "the system's, or English")
	assert_true(Text.LANGUAGES.has(Text.language_for("klingon")))
	var registered: PackedStringArray = ProjectSettings.get_setting("internationalization/locale/translations")
	for code: String in Text.LANGUAGES:
		if code != "en":
			assert_has(registered, "res://locale/%s.po" % code, "%s's catalogue is loaded" % code)


## The data's words as the source types them: loaded, their dash is held (PIX-484).
func _typed(said: String) -> String:
	return said.replace("\u00a0- ", " - ")


func test_the_catalogue_holds_the_datas_words() -> void:
	var catalogue := {}
	for line in FileAccess.get_file_as_string("res://locale/messages.pot").split("\n"):
		if line.begins_with("msgid \""):
			catalogue[JSON.parse_string(line.substr(6))] = true
	for quest: Dictionary in Quests.all():
		assert_true(catalogue.has(quest["name"]), "the quest %s" % quest["name"])
		assert_true(catalogue.has(_typed(quest["brief"])), "its brief")
	for npc: Dictionary in Npcs._data()["npcs"]:
		for line: String in npc.get("lines", []):
			assert_true(catalogue.has(_typed(line)), "%s's line" % npc["id"])
	assert_true(catalogue.has("Quest accepted: %s."), "a format the game fills")
	assert_true(catalogue.has("close"), "a footer's word")


func test_no_prose_format_skips_the_translation() -> void:
	var template := RegEx.create_from_string("(?<![\\w.])(\"(?:[^\"\\\\\\n]|\\\\.)*%[sdf0-9.+-]*[sdf](?:[^\"\\\\\\n]|\\\\.)*\")\\s*%")
	var wrapped := RegEx.create_from_string("(tr|Text\\.t|tr_n)\\(\\s*$")
	var words := RegEx.create_from_string("[A-Za-z]{2,}")
	var missed: Array[String] = []
	for folder in ["res://scripts", "res://scripts/state"]:
		for file in DirAccess.get_files_at(folder):
			if not file.ends_with(".gd") or file in ["harness.gd", "harness_report.gd", "monkey.gd", "monkey_watch.gd"]:
				continue
			var number := 0
			for line in FileAccess.get_file_as_string(folder + "/" + file).split("\n"):
				number += 1
				if line.strip_edges().begins_with("#") or "print(" in line or "push_" in line:
					continue
				for found in template.search_all(line):
					var inner := found.get_string(1)
					if "res://" in inner or "puny-skills/" in inner or not " " in inner.strip_edges():
						continue
					if words.search(inner) == null:
						continue  # "%s: %s" - no words to translate
					if inner.begins_with("\"window %") or inner.begins_with("\"card %") or inner.begins_with("\"plank %") or inner.begins_with("\"keycap %"):
						continue
					if wrapped.search(line.substr(0, found.get_start())) == null:
						missed.append("%s:%d %s" % [file, number, inner])
	assert_eq(missed, [] as Array[String], "every sentence built from a format goes through Text.t")


## PIX-196: the words the screens glue together - tags, compact gold, the
## pack's order, an ailment's name, a stat - speak the player's language.
func test_tags_and_compact_gold_speak_french() -> void:
	Text.apply("fr")
	assert_eq(Text.coins(55), "55 or")
	assert_eq(InventoryScreen.sort_name("kind"), "type")
	assert_eq(Ailments.label("burn"), "brûlure")
	assert_string_contains(InventoryScreen.stat_line(Catalog.item("iron_sword"), 0), "FOR")
	# The journal's tags (PIX-239: FOLLOWING and READY, where its chapters said DONE and NEXT;
	# the floor select's CLEARED left with the old floors, PIX-257).
	for tag: String in ["SLAIN", "FOLLOWING", "READY", "BUILT", "COMMISSIONED", "Skill", "Upgrade", "Passive"]:
		assert_ne(Text.t(tag), tag, "%s is translated" % tag)
	assert_eq(Text.listed(["la place", "les loyers"]), "la place\u202f; les loyers", "a narrow space before French's semicolon")
	Text.apply("en")
	assert_eq(Text.coins(55), "55g")
	assert_eq(Text.listed(["the square", "the rents"]), "the square; the rents")
	assert_eq(InventoryScreen.sort_name("kind"), "kind")


## PIX-196: French is whole - every string the catalogue holds has its
## translation, with the same placeholders, so a new line can't ship in
## English only.
func test_french_is_complete() -> void:
	var french := {}
	var msgid := ""
	for line in FileAccess.get_file_as_string("res://locale/fr.po").split("\n"):
		if line.begins_with("msgid \""):
			msgid = JSON.parse_string(line.substr(6))
		elif line.begins_with("msgstr \"") and msgid != "":
			french[msgid] = JSON.parse_string(line.substr(7))
			msgid = ""
	var holes: Array[String] = []
	var placeholder := RegEx.create_from_string("%[-+0#]*\\d*(?:\\.\\d+)?[sdfixX%]")
	for line in FileAccess.get_file_as_string("res://locale/messages.pot").split("\n"):
		if not line.begins_with("msgid \""):
			continue
		var english: String = JSON.parse_string(line.substr(6))
		if english == "":
			continue
		var said: String = french.get(english, "")
		var wanted := placeholder.search_all(english).map(func(found: RegExMatch) -> String: return found.get_string())
		var given := placeholder.search_all(said).map(func(found: RegExMatch) -> String: return found.get_string())
		if said == "" or wanted != given:
			holes.append(english.left(60))
	assert_eq(holes, [] as Array[String], "every string has its French, placeholders kept")


## PIX-208: the corners French still missed (the Deep Hunt's name was one; the
## Kings' Vault's is now, PIX-257).
func test_french_reaches_signs_the_vault_and_the_cutscenes() -> void:
	Text.apply("fr")
	var owned: Dictionary = Interactables._data()["signsHouseOwned"]
	for map_id: String in owned:
		for sign_def: Dictionary in owned[map_id]:
			assert_eq(ShopSign.BOARDS.has(sign_def["label"]), sign_def["label"] not in ["HALL", "CASTLE"], "%s keeps its board" % sign_def["label"])
	var french_vault := String(Depths.dungeon("vault")["name"])
	Text.apply("en")
	assert_eq(String(Depths.dungeon("vault")["name"]), "The Kings' Vault")
	assert_ne(String(Depths.dungeon("vault")["name"]), french_vault, "the Kings' Vault's name follows the language")
	Text.apply("fr")
	var titles: Array = []
	for scene: String in Cutscene.scenes():
		for step: Dictionary in Cutscene.scenes()[scene]:
			if step.get("kind", "") == "card":
				titles.append(step["text"])
	assert_false(titles.is_empty())
	assert_false(titles.has("Fafnyr the Ashen"), "the title cards speak French")


## PIX-590: the 2026-12-01 playtest's French. One word for one thing (the
## HUD's « Objectif », Vex's « distillerie »); a name the sentence can't
## give its article stands after a colon; whoever carries letters is the
## « messager », and « courrier » the mail alone (« coursier » is left to the
## changelog's old pages); a verb keeps its pronoun on its line.
func test_french_keeps_one_word_and_no_bare_names() -> void:
	Text.apply("fr")
	assert_eq(Text.t("Next"), "Objectif")
	var catalogue := FileAccess.get_file_as_string("res://locale/fr.po")
	assert_false("Ensuite »" in catalogue or "(Ensuite," in catalogue or "Ensuite : %s" in catalogue, "no note calls the Next line « Ensuite »")
	assert_false("officine" in catalogue, "Vex's is the distillerie on every line")
	assert_eq(Text.t("Expand %s") % Text.t("Odo's Emporium"), "Agrandir : Bazar d'Odo")
	assert_eq(Ailments.seen("burn") % Text.t("Orc Raider"), "Pillard orc\u202f: en feu\u202f!")
	assert_eq([Text.t("Courier"), Text.t("Post")], ["Messager", "Courrier"], "who carries it, and what is carried")
	for entry: String in catalogue.split("\n\n"):
		assert_false(not "assets/data/changelog.json" in entry and "coursier" in entry.to_lower(), entry)
	assert_true("voulez‑vous" in Text.t("A door of your own in Pixelheim. That house stood empty for years. Put a light in the window, would you?"), "a no-break hyphen")


## A French quest's title that opens on La, Le, Les or L' capitalises the
## noun after it (PIX-614: « Le Coffre perdu » beside « Le mot de passe »),
## as the French reader's brief says.
func test_french_titles_capitalise_their_noun() -> void:
	Text.apply("fr")
	var lower: Array[String] = []
	for quest: Dictionary in Quests.all():
		var title := Text.t(String(quest["name"]))
		for article: String in ["La ", "Le ", "Les ", "L'"]:
			var first := title.substr(article.length(), 1)
			if title.begins_with(article) and first != first.to_upper():
				lower.append(title)
	assert_eq(lower, [] as Array[String], "titles with a lower-case noun")


## PIX-655: in French a villager says one of « tu » or « vous » to the hero,
## never both. Bram said « vous » in his deeds' lines and « tu » in the Cheese
## Run and on the Night of Ash; Pip and Nell, children who say « tu », said
## « vous » in theirs. A line in brackets is the story's own voice, and words
## in « » are someone else's. What the town's pool gives a villager to say of
## a deed counts as theirs (its review: Pip's « Vous savez la nouvelle ? »).
func test_each_villager_keeps_one_voice_in_french() -> void:
	Text.apply("fr")
	# Ana's « toi » is to the dog.
	var asides := ["Pas sur la route, toi"]
	# « tu » and its kin (« s'est tu » is « se taire »), turned round too
	# (« As-tu vu »), and a sentence that opens on a « tu » imperative with
	# no pronoun (Bram's « Tiens » said to the hero beside his « vous »).
	var tu := RegEx.create_from_string("(?i)(?<![\\pL'-])(?<!s'est )(tu|te|toi|ton|ta|tes)(?!\\pL)|(?<!\\pL)t'|-(toi|tu)(?!\\pL)|(?<!\\pL)vas-y|(?:^|[.!?…:]\\s+)(tiens|regarde|dis|viens|écoute|attends|prends)(?!\\pL)")
	var vous := RegEx.create_from_string("(?i)(?<!\\pL)(vous|votre|vos)(?!\\pL)")
	var quoted := RegEx.create_from_string("«[^»]*»")
	var mixed: Array[String] = []
	for npc: Dictionary in Npcs.townsfolk() + Npcs.recruits():
		var said: Array[String] = []
		_lines_in(npc, said)
		for quest: Dictionary in Quests.all():
			if quest.get("giver") == npc["id"]:
				said.append_array([String(quest.get("accepted", "")), String(quest.get("completed", ""))])
		for kind: String in Npcs._data()["reactions"]:
			said.append(Npcs.reaction(npc, {"kind": kind}))
		var voices := {}
		for line: String in said:
			line = quoted.sub(line, "", true)
			if line.begins_with("(") or asides.any(func(aside: String) -> bool: return aside in line):
				continue
			if tu.search(line):
				voices["tu"] = line
			if vous.search(line):
				voices["vous"] = line
		if voices.size() > 1:
			mixed.append("%s: %s / %s" % [npc["id"], voices["tu"], voices["vous"]])
	assert_eq(mixed, [] as Array[String], "villagers who say both « tu » and « vous »")


## PIX-684: the builders' shared second line said « on l'aura monté » of
## Dorran's fountain. It names every project on the board (a cottage, the
## fountain, the slate hall...), so it is said with nothing to agree.
func test_the_builders_french_line_agrees_with_every_project() -> void:
	Text.apply("fr")
	# Each age's builders, its sites up once the age before is built.
	var workers := {}
	for tier in range(0, 6):
		for worker: Dictionary in Town.site_workers(Town.projects_through(tier)):
			workers[worker["id"]] = worker
	assert_eq(workers.size(), 4, "Joss, Dorran, Pell and Ilka")
	for worker: Dictionary in workers.values():
		var line := String(worker["lines"][1])
		assert_string_contains(line, "ce sera fait", String(worker["name"]))
		assert_false(line.contains("monté"), String(worker["name"]))
	Text.apply("en")


## PIX-689: a quest's count read « Ennuis gluants: 3/3. », the colon
## unspaced: the count, a kill's and a delivery's, is the catalogue's line.
func test_a_quests_count_reads_in_french() -> void:
	Text.apply("fr")
	var state: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	state.new_game("Robin", "warrior")
	state.progression.quests["slime_trouble"] = {"progress": 0, "done": false}
	var counted := "Ennuis gluants : 1/3."
	assert_eq(state.questing.progress_line(Quests.by_id("slime_trouble"), 1), counted)
	assert_has(state.spoils.defeat_monster(Bestiary.spawn("slime"), "", "", 1)["lines"], counted, "a kill's")
	Text.apply("en")


## « allez voir Le vieux Tomas », « en vente (L'étal de la caravane) »: a name
## said inside a sentence loses its article's capital, in the battle log, the
## Next line and a material's leads, whoever gives the quest or keeps the shop.
func test_a_name_inside_a_french_sentence_loses_its_capital() -> void:
	Text.apply("fr")
	var state: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	state.new_game("Robin", "warrior")
	var said: Array[String] = []
	for quest: Dictionary in Quests.all():
		var objective: Dictionary = quest["objective"]
		if not objective.has("count"):
			continue
		var count := int(objective["count"])
		state.progression.quests[quest["id"]] = {"progress": count, "done": false}
		if objective.has("itemId"):
			state.pack.items[objective["itemId"]] = count
		said.append(state.questing.progress_line(quest, count))
		said.append(String(Bearing.of_quest(quest, state.progression, state.settlement, state.pack.items)["step"]))
	for item_id: String in Catalog._data()["items"]:
		for lead: Dictionary in Economy.material_sources(item_id):
			if lead["kind"] in ["shop", "quest"]:
				said.append(Text.t("%s: %s") % [Catalog.item_name(item_id), lead["text"]])
	var capital := RegEx.create_from_string("(?:voir |: |\\()(?:Le |La |Les |L')")
	assert_eq(said.filter(func(line: String) -> bool: return capital.search(line) != null), [] as Array[String])
	for line: String in ["Les Pierres qui marchent\u202f: c'est prêt, allez voir le vieux Tomas.", "C'est prêt\u202f: allez voir le vieux Tomas."]:
		assert_has(said, line)
	Text.apply("en")


## An ellipsis that opens a sentence holds to its first word, « …Quarante ans »:
## a line could end on it alone.
func test_a_french_opening_ellipsis_holds_to_its_word() -> void:
	var loose := RegEx.create_from_string("^msgstr \".*(?<=\"|[.!?»)] |«\u202f)…[ \u00a0\u202f]")
	var found: Array[String] = []
	for line: String in FileAccess.get_file_as_string("res://locale/fr.po").split("\n"):
		if loose.search(line) != null:
			found.append(line.left(90))
	assert_eq(found, [] as Array[String])


func _lines_in(value: Variant, out: Array[String]) -> void:
	if value is String:
		out.append(value)
	elif value is Array:
		for item: Variant in (value as Array):
			_lines_in(item, out)
	elif value is Dictionary:
		var fields: Dictionary = value
		for key: String in fields:
			if key not in ["id", "name", "sprite", "mapId", "when"]:
				_lines_in(fields[key], out)
