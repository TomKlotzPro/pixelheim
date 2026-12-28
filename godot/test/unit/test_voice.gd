extends GutTest
## One voice for what the game tells the player (PIX-194): guidance names keys
## by action (so a rebound key is never wrong), never shouts in capitals,
## writes an objective as a sentence without a full stop, and spells gold
## out in its messages.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## A key written into text instead of {key:action}.
const HARD_KEY := "\\((E|Space|J|I|Q|M|K|C|B|L|Tab|Shift|Enter) to |\\bPress (E|Space|J|I|Q|M|K|C|B|L|Tab|Shift|Enter)\\b|\\b(E|J|I|Q|M|K) (reads|takes|opens|to [a-z]+)\\b"
## Capitals that may stand: numerals, the stats' and pools' abbreviations.
const CAPS_OK := ["XP", "HP", "MP", "EN", "STR", "INT", "DEX", "DEF", "END", "II", "III", "IV"]


func _guidance() -> Array[String]:
	var out: Array[String] = []
	var progression: Dictionary = Quests._data()
	for chapter: Dictionary in progression["mainQuest"]["chapters"]:
		for step: Dictionary in chapter.get("steps", []):
			out.append(String(step["text"]))
	for step: Dictionary in progression["prologue"]["steps"]:
		out.append(String(step["text"]))
	out.append(String(progression["prologue"]["pouch"]))
	for quest: Dictionary in Quests.all():
		out.append_array([String(quest["name"]), String(quest["brief"])])
		# A letter (PIX-253) has its recipient's answer instead of an ask
		# and a thanks.
		for line: String in quest.get("answer", [quest.get("accepted", ""), quest.get("completed", "")]):
			out.append(line)
	var letters: Dictionary = progression["letters"]
	out.append_array(letters["tin"] + letters["late"] + [letters["taken"], letters["takenSome"], letters["answered"], letters["room"]])
	var hints: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/hints.json"))
	for id: String in hints:
		for line: String in hints[id].values():
			out.append(line)
	return out


func _objectives() -> Array[String]:
	var out: Array[String] = []
	var progression: Dictionary = Quests._data()
	for chapter: Dictionary in progression["mainQuest"]["chapters"]:
		for step: Dictionary in chapter.get("steps", []):
			out.append(String(step["text"]))
	for step: Dictionary in progression["prologue"]["steps"]:
		out.append(String(step["text"]))
	return out


func test_the_model_reads_every_line() -> void:
	assert_gt(_guidance().size(), 200)
	assert_gt(_objectives().size(), 20)


## The English is British (armour, honour, a traveller's cloak); ids and keys
## keep the spelling they were born with.
func test_the_english_is_spelt_the_british_way() -> void:
	var american := RegEx.create_from_string("(?i)\\b(armor|honor|colors?\\b|colored|favorite|rumor|neighbor|travel(er|ing|ed)\\b|defense|offense|jewelry|cozy|smolder|centered|\\w+ization)")
	for line: String in FileAccess.get_file_as_string("res://locale/messages.pot").split("\n"):
		if line.begins_with("msgid"):
			assert_null(american.search(line), line)


func test_no_line_names_a_key_the_player_may_have_moved() -> void:
	var hard := RegEx.create_from_string(HARD_KEY)
	for line in _guidance():
		assert_null(hard.search(line), "names a key outright: %s" % line)
	var token := RegEx.create_from_string("\\{key:([a-z_]+)\\}")
	for line in _guidance():
		for found in token.search_all(line):
			assert_true(Controls.BINDABLE.has(found.get_string(1)), "a key for an action that exists: %s" % line)


## PIX-432: « I ouvre votre sac. » A key is called what it's called: a
## sentence presses it, never stands it up as its subject.
func test_no_clause_opens_on_a_key() -> void:
	# After ( or a dash a gloss may follow, "({key:dodge} to roll)", or the
	# word that says it is one, "({key:journal} key)".
	var opens := RegEx.create_from_string("(?:^|[.!?:;)] )\\{key:[a-z_0-9]+\\} \\p{L}|(?:\\(| - )\\{key:[a-z_0-9]+\\} (?!to |for |pour |key\\))\\p{L}")
	for path: String in ["res://locale/messages.pot", "res://locale/fr.po"]:
		for line: String in FileAccess.get_file_as_string(path).split("\n"):
			if line.begins_with("msgid ") or line.begins_with("msgstr "):
				assert_null(opens.search(line.get_slice("\"", 1)), "a key as the subject: %s" % line)


## PIX-432: the step's line is centred and never wraps, so in a phone's large
## type a long one is cut at both edges. Only the steps that name a key: the
## rest are as they were.
func test_a_step_naming_a_key_fits_in_large_type() -> void:
	var font := UiStyle.body_font()
	var room := 1280.0 - 24.0 - font.get_string_size(Text.t("Next"), HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.BIG).x - 8.0
	var locale := TranslationServer.get_locale()
	var steps: Array = []
	for step: Dictionary in Quests._data()["prologue"]["steps"]:
		steps.append_array([step["text"], step.get("textHeal", step["text"])])
	for lang: String in ["en", "fr"]:
		TranslationServer.set_locale(lang)
		for step: String in steps:
			if "{key:" in step:
				var said := Controls.say(Text.t(step))
				assert_lte(font.get_string_size(said, HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.BIG).x, room, said)
	TranslationServer.set_locale(locale)


func test_a_key_token_reads_the_binding() -> void:
	assert_eq(Controls.say("Press {key:dodge} to roll", {}), "Press Shift to roll")
	assert_eq(Controls.say("{key:interact} to help", {"interact": KEY_F}), "F to help")
	assert_eq(Controls.say("No keys here", {}), "No keys here")


func test_nothing_shouts() -> void:
	var caps := RegEx.create_from_string("\\b[A-Z]{2,}\\b")
	for line in _guidance():
		for found in caps.search_all(line):
			assert_true(found.get_string() in CAPS_OK, "shouts %s: %s" % [found.get_string(), line])


func test_an_objective_is_a_sentence_without_a_full_stop() -> void:
	for line in _objectives():
		assert_eq(line[0], line[0].to_upper(), "starts with a capital: %s" % line)
		assert_false(line.ends_with("."), "no full stop: %s" % line)
		assert_false(" - " in line, "a colon, not a dash, joins its parts: %s" % line)


func test_messages_spell_gold_out() -> void:
	var source := FileAccess.get_file_as_string("res://scripts/state/game_state.gd")
	for pattern in ["+%dg", "%dg)", "%dg.", "LEVEL UP", ".to_upper()"]:
		assert_false(pattern in source, "game_state.gd's messages: %s" % pattern)


func test_a_quest_line_leads_with_its_tag() -> void:
	var state: Node = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior", false)
	var accepted: String = state.questing.resolve_quests("innkeeper")
	assert_string_starts_with(accepted, "Quest accepted: ")
	var tag := accepted.get_slice(":", 0)
	assert_true(tag in Messages.MESSAGE_TAGS, "the world sets it in gold")


## PIX-672: what a giver says last before their ask, or before the mayor's
## or the elder's word on what comes next, is never the ask again: Iva
## asked for « three marsh reeds » twice, the mayor in the ashes named the
## board on the square twice. Four words in a row in common is a line said
## again.
func test_a_giver_never_says_their_ask_twice() -> void:
	var lasts := {}
	for npc: Dictionary in Npcs.townsfolk() + Npcs.recruits():
		var said: Array[String] = []
		for key: String in ["lines", "meetLines", "ashesLines", "townLines"]:
			var lines: Array = npc.get(key, [])
			if not lines.is_empty():
				said.append(String(lines[-1]))
		for key: String in ["linesByTier", "townLinesByTier"]:
			var tiers: Dictionary = npc.get(key, {})
			for lines: Array in tiers.values():
				said.append(String(lines[-1]))
		lasts[npc["id"]] = said
	var asks: Array[Array] = []
	for quest: Dictionary in Quests.all():
		if quest.has("accepted"):
			asks.append([String(quest["giver"]), String(quest["accepted"])])
	for chapter: Dictionary in Quests._data()["mainQuest"]["chapters"]:
		for step: Dictionary in chapter.get("steps", []):
			asks.append(["mayor", String(step.get("hint", ""))])
			asks.append(["elder", String(step.get("elderHint", step.get("hint", "")))])
	for ask: Array in asks:
		var said: Array = lasts.get(ask[0], [])
		for line: String in said:
			assert_eq(_said_again(line, ask[1]), "", "%s: « %s » then « %s »" % [ask[0], line, ask[1]])


## The first four words in a row `line` and `then` share, or "".
func _said_again(line: String, then: String) -> String:
	var words := RegEx.create_from_string("[a-z']+")
	var first: Array = words.search_all(line.to_lower()).map(func(found: RegExMatch) -> String: return found.get_string())
	var next: Array = words.search_all(then.to_lower()).map(func(found: RegExMatch) -> String: return found.get_string())
	var runs := {}
	for at in next.size() - 3:
		runs[" ".join(next.slice(at, at + 4))] = true
	for at in first.size() - 3:
		var run := " ".join(first.slice(at, at + 4))
		if runs.has(run):
			return run
	return ""
