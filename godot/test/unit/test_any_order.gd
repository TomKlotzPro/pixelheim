extends GutTest
## areas: story town
## The hero does as they like and the story waits for them: a Village, a Town, a
## City, a crown, freed camps and a whole country while Fafnyr still sleeps, or
## the whole story told with nothing built but a few roofs. Every sentence of the
## game's data that could be said in those states is read, as far as its own
## conditions let it through (`when`, `until`, the village's age, who has come to
## live there), and none speaks of what hasn't happened: the things and the words
## that speak of them are test/fixtures/words/any_order.json's.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const LIST := "res://test/fixtures/words/any_order.json"
## Keys of a file whose words nobody reads.
const UNSAID := ["about", "art", "sprite", "look", "id", "kind", "mapId"]
## What a recruit says before they come to live in the village.
const ABROAD := ["name", "ask", "askLine", "meetLines", "tierLine", "found"]

static var _list: Dictionary
## Every sentence that speaks of one of the things: {"thing", "at", "said", "gates"}.
static var _spoken: Array[Dictionary] = []


func before_all() -> void:
	_list = JSON.parse_string(FileAccess.get_file_as_string(LIST))
	for part: Dictionary in _list["parts"]:
		part["re"] = RegEx.create_from_string(part["at"])
	for thing: Dictionary in _list["things"]:
		thing["re"] = RegEx.create_from_string(thing["words"])
		thing["where_re"] = RegEx.create_from_string(thing.get("where", ""))
	_spoken.clear()
	for file in DirAccess.get_files_at("res://assets/data"):
		if file.ends_with(".json"):
			_read(Text.doc(file.get_basename()), file.get_basename(), [])


func after_all() -> void:
	_spoken.clear()


## Every sentence under `row`, with what has to hold for it to be said.
func _read(row: Variant, at: String, gates: Array) -> void:
	if row is String:
		_hear(row, at, gates)
	elif row is Array:
		var so_far := gates.duplicate()
		for i in (row as Array).size():
			var entry: Variant = row[i]
			_read(entry, "%s/%s" % [at, entry["id"] if entry is Dictionary and entry.get("id") is String else str(i)], so_far)
			# A thread's pieces come one after the other.
			if at.ends_with("/pieces") and entry is Dictionary and entry.has("when"):
				so_far = so_far + _when(entry["when"])
	elif row is Dictionary:
		var here := gates.duplicate()
		here.append_array(_when(row.get("when", [])))
		for key: String in ["until", "unless"]:
			if row.get(key) is Dictionary and row[key].has("kind"):
				here.append({"until": row[key]})
		# A thread of the Post goes by what its first piece waits for.
		if row.get("pieces") is Array and row["pieces"][0] is Dictionary:
			here.append_array(_when(row["pieces"][0].get("when", [])))
		# A favour asked only after a step of the story, or another favour.
		if row.get("opensAfter") is String and not row.has("orRank"):
			var step := MainQuest.step(row["opensAfter"])
			here.append({"when": step["when"] if not step.is_empty() else {"kind": "questDone", "questId": row["opensAfter"]}})
		if row.has("minTownTier"):
			here.append({"from": int(row["minTownTier"])})
		if row.get("settler") is String:
			here.append({"when": {"kind": "settler", "settlerId": row["settler"]}})
		if row.get("hunted") is String:
			here.append({"when": {"kind": "hunted", "named": row["hunted"]}})
		if row.get("ending") is String:
			here.append({"when": {"kind": "chosen", "ending": row["ending"]}})
		for key: String in row:
			if key not in UNSAID:
				_read(row[key], "%s/%s" % [at, key], here + _keyed(at, key, row))


## A `when`, one or a list of them, those a main quest step could ask.
func _when(when: Variant) -> Array:
	var all: Array = when if when is Array else [when]
	return all.filter(func(one: Variant) -> bool: return one is Dictionary and one.has("kind")).map(func(one: Dictionary) -> Dictionary: return {"when": one})


## What the key itself asks: an age's lines, what is said of a deed, what
## somebody says once they live in the village, what a home has `since`.
func _keyed(at: String, key: String, row: Dictionary) -> Array:
	if at.ends_with("ByTier"):
		var later := row.keys().map(func(tier: String) -> int: return int(tier)).filter(func(tier: int) -> bool: return tier > int(key))
		return [{"from": int(key), "to": later.min() - 1 if not later.is_empty() else Town.MAX_TIER}]
	if at.ends_with("/since"):
		return [{"when": {"kind": "seen", "sceneId": key}}]
	if at.ends_with("/hunted"):
		return [{"when": {"kind": "hunted", "named": key}}]
	if at.ends_with("/ashesLines") or key == "ashesLines":
		return [{"from": 0, "to": 0}]
	if at.ends_with("/deedLines") or at.ends_with("/reactions"):
		match key.get_slice(":", 0):
			"hunt", "with":
				return [{"when": {"kind": "hunted", "named": key.get_slice(":", 1)}}] if ":" in key else []
			"court", "guard", "royal", "freed", "joined", "country":
				return [{"when": {"kind": "seen", "sceneId": "crowned"}}]
	if at.get_slice_count("/") == 3 and at.begins_with("npcs/recruits/") and key not in ABROAD:
		return [{"when": {"kind": "settler", "settlerId": row["id"]}}]
	return []


func _hear(said: String, at: String, gates: Array) -> void:
	if not " " in said:
		return
	var here := gates.duplicate()
	for part: Dictionary in _list["parts"]:
		if (part["re"] as RegEx).search(at) != null:
			if part.get("never", false):
				return
			here.append_array(part.get("needs", []).map(func(one: Dictionary) -> Dictionary: return {"when": one}))
			if part.has("until"):
				here.append({"until": part["until"]})
	for thing: Dictionary in _list["things"]:
		if (thing["where_re"] as RegEx).search(at) != null and (thing["re"] as RegEx).search(said) != null and not thing["fine"].any(func(piece: String) -> bool: return piece in said):
			_spoken.append({"thing": thing, "at": at, "said": said, "gates": here})


## The sentences `state` could hear that speak of what hasn't happened in it.
func _lies(state: GameStateScript) -> Array[String]:
	var out: Array[String] = []
	var holds := func(when: Dictionary) -> bool: return MainQuest.holds(when, state.progression, state.settlement)
	for row in _spoken:
		if holds.call(row["thing"]["needs"]):
			continue
		if row["gates"].all(func(gate: Dictionary) -> bool:
			if gate.has("when"):
				return holds.call(gate["when"])
			if gate.has("until"):
				return not holds.call(gate["until"])
			return state.settlement.town_tier >= int(gate["from"]) and state.settlement.town_tier <= int(gate.get("to", Town.MAX_TIER))):
			out.append("[%s] %s: %s" % [row["thing"]["thing"], row["at"], row["said"]])
	return out


func _state(age: int) -> GameStateScript:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.progression.prologue = Prologue.DONE
	state.settlement.town_tier = age
	state.settlement.projects.assign(Town.projects_through(age))
	state.settlement.settlers.assign(["settler_iva", "settler_loras", "settler_wren", "settler_mirelle"])
	return state


func test_a_village_a_town_and_a_city_before_the_first_letter() -> void:
	for age in range(1, Town.MAX_TIER + 1):
		var state := _state(age)
		for name in range(1, age + 1):
			state.mark_seen(Standing.seen_id(name))
		assert_eq(_lies(state), [] as Array[String], "age %d, and no letter carried" % age)


## The village's own climb to its top, the tin found and left alone.
func test_a_crown_and_a_country_while_the_dragon_sleeps() -> void:
	var state := _state(Town.MAX_TIER)
	state.settlement.house["owned"] = true
	state.settlement.house["tier"] = Crowning.CASTLE
	for seen: String in [Letters.scene_id(), "castle_night", "crowned", "crown:king"]:
		state.mark_seen(seen)
	for guard: Dictionary in Text.doc("town")["guard"]["hires"]:
		state.mark_seen(Guard.key(guard["id"]))
	for camp: Dictionary in Realm.camps():
		state.settlement.realm.get_or_add("freed", {})[camp["id"]] = 1
	for place: Dictionary in Realm.places():
		state.settlement.realm.get_or_add("joined", {})[place["id"]] = {"day": 1, "kept": true}
	state.settlement.realm["country"] = {"name": "highlantern", "cloth": "red", "device": "crown", "day": 2}
	assert_eq(_lies(state), [] as Array[String])


## One of Maren's letters carried before the others, to its keepsake and its
## people home: a name in the village opens every road.
func test_any_of_the_letters_first() -> void:
	for letter: Dictionary in Letters.all():
		for age in range(1, Town.MAX_TIER + 1):
			var state := _state(age)
			state.mark_seen(Letters.scene_id())
			state.progression.quests[letter["id"]] = {"progress": 1, "done": true}
			for relic: Dictionary in Relics.all():
				if relic["itemId"] == letter["keepsake"]:
					state.progression.hunted.append(relic["named"])
			assert_eq(state.progression.hunted.size(), 1)
			state.holdings.come_home(true)
			assert_eq(_lies(state), [] as Array[String], "%s alone, age %d" % [letter["id"], age])


## The other way round: the story alone, to its very end, and nobody has had the
## time to build more than the Hamlet (the fountain is the scale's).
func test_the_whole_story_and_only_a_hamlet() -> void:
	for age in 2:
		var state := _state(age)
		state.settlement.projects.append("fountain")
		state.settlement.settlers.append_array(["saltmere_wenna", "mines_pell", "greyhold_ulla", "greyhold_teo", "frost_aske"])
		for seen: String in [Letters.scene_id(), "maren_tam", "maren_ingot", "maren_oskar", "maren_liane", "maren_confession", "bells_collar", Story.ending_scene("home"), "first_lamp"]:
			state.mark_seen(seen)
		state.progression.hunted.append_array(["tidecaller", "seam_warden", "hollow_captain", "rimefang", "hollow_king"])
		for quest: String in ["slime_trouble", "maren_relics", "letter_wenna", "letter_pell", "letter_hale", "letter_aske", "letter_morvax"]:
			state.progression.quests[quest] = {"progress": 1, "done": true}
		assert_eq(_lies(state), [] as Array[String], "age %d, the dragon on Hilda's chimney" % age)


## A row that hears nothing guards nothing: its words have changed.
func test_every_row_of_the_list_hears_something() -> void:
	for thing: Dictionary in _list["things"]:
		assert_true(_spoken.any(func(row: Dictionary) -> bool: return row["thing"] == thing), thing["thing"])
