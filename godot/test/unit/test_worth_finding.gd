extends GutTest
## Worth finding: the open-air chests' gear is found nowhere else and each
## piece has one villager who knows whose it was, once; the keepers have a
## word on the hero's deeds; and the village speaks of the rain and the night
## only while they are true.

## The maps under the open sky whose chests hold gear.
const OPEN := ["overworld", "deepwood", "mirefen", "saltmere", "blackiron", "greyhold", "frostgate", "mountain_road"]
const KEEPERS := ["shopkeeper", "smith", "alchemist_vex", "innkeeper"]


func _pieces() -> Array[String]:
	var out: Array[String] = []
	for chest: Dictionary in Interactables._data()["chests"]:
		if chest["mapId"] in OPEN and chest.get("loot", {}).get("kind", "") == "gear":
			out.append(String(chest["loot"]["itemId"]))
	return out


func _folk() -> Array:
	return Npcs.townsfolk() + Npcs.recruits()


func _found_nowhere_else(piece: String) -> void:
	# Every shop at its fullest, every quest, drop, patch, catch and region's loot.
	var kinds := Economy.material_sources(piece).map(func(lead: Dictionary) -> String: return lead["kind"])
	assert_eq(kinds, ["chest"], "%s comes from its chest alone" % piece)
	for pool: Dictionary in Bestiary._data()["dropPools"]:
		assert_does_not_have(pool["gearIds"], piece)
	for recipe: Dictionary in Economy._data()["recipes"]:
		assert_ne(recipe["itemId"], piece, "%s is made at no forge" % piece)
	var state: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	state.new_game("Robin", "warrior")
	for kit: Dictionary in state.pack.gear:
		assert_ne(kit["itemId"], piece)


func test_every_open_air_piece_is_found_nowhere_else() -> void:
	var pieces := _pieces()
	assert_eq(pieces.size(), 7)
	for piece in pieces:
		assert_eq(pieces.count(piece), 1, "%s lies in one chest" % piece)
		_found_nowhere_else(piece)


## Underground, the chest only whoever has understood the dungeon's idea gets
## to (the sea cave's tide, the ice cave's black ice, the mine's carts, the
## cellars' roll call) pays as well: with a piece of its own any class is glad
## of, worth more than the chest anyone walks up to.
func test_a_chest_behind_a_dungeons_idea_holds_a_piece_of_its_own() -> void:
	var found: Array[Dictionary] = []
	var easy := 0
	for chest: Dictionary in Interactables._data()["chests"]:
		var item := Catalog.item(String(chest.get("loot", {}).get("itemId", "")))
		if chest["id"] in ["seacave_smugglers", "icecave_frozen", "shafts_brakeman", "cellars_muster"]:
			found.append(item)
			_found_nowhere_else(chest["loot"]["itemId"])
		elif chest["mapId"] in ["seacave", "icecave_lake", "shafts", "cellars"]:
			easy = maxi(easy, int(item.get("value", 0)))
	assert_eq(found.size(), 4)
	for item in found:
		assert_ne(item["slot"], "weapon", "%s: for any class" % item["name"])
		assert_true(item.has("quirk"), "%s does something of its own" % item["name"])
		assert_gt(int(item["value"]), easy, item["name"])


## Nobody walks to the map's edge for a blade they can't swing: the weapons are
## one for each way of fighting, and the rest anyone can wear.
func test_every_class_finds_something() -> void:
	var scalings: Array[String] = []
	for piece in _pieces():
		var item := Catalog.item(piece)
		assert_true(item.has("quirk"), "%s does something of its own" % piece)
		if item["slot"] == "weapon":
			scalings.append(item["scaling"])
	scalings.sort()
	assert_eq(scalings, ["dexterity", "intelligence", "strength"] as Array[String])


func test_every_open_air_piece_has_one_villager_who_knows_it() -> void:
	var pieces := _pieces()
	var known := {}
	for npc: Dictionary in _folk():
		for piece: String in npc.get("knows", {}):
			assert_has(pieces, piece, "%s knows a piece that lies somewhere" % npc["id"])
			assert_false(known.has(piece), "%s: one villager" % piece)
			known[piece] = npc
			assert_lte(String(npc["knows"][piece]).length(), 125)
	assert_eq(known.size(), pieces.size())


func test_a_piece_is_known_once_worn_or_carried_and_a_save_keeps_it() -> void:
	var state: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	state.new_game("Robin", "warrior")
	for npc: Dictionary in _folk():
		for piece: String in npc.get("knows", {}):
			assert_eq(Npcs.known_piece(npc, state.pack.gear, state.progression.story_seen), "", "not in the pack yet")
			state.pack.gear.append(InventoryState.create_gear(piece))
			assert_eq(Npcs.known_piece(npc, state.pack.gear, state.progression.story_seen), piece)
			state.mark_seen(Npcs.known_id(piece))
			var kept := ProgressionState.from_dict(state.to_dict())
			assert_eq(Npcs.known_piece(npc, state.pack.gear, kept.story_seen), "", "said once, a load later too")
	# A settler still knows theirs once home.
	assert_true(Npcs.by_id("greyhold_ulla", ["greyhold_ulla"])["knows"].has("resignation_mail"))


func test_the_keepers_have_their_say_on_deeds() -> void:
	for id: String in KEEPERS:
		var npc := Npcs.by_id(id, [])
		assert_gte((npc["deedLines"] as Dictionary).size(), 6, id)
		assert_ne(Npcs.reaction(npc, {"kind": "hunt", "beast": "Old Greymaw"}), "", id)
		assert_string_contains(Npcs.reaction(npc, {"kind": "project", "of": "town_well", "project": "the well"}), "the well", id)
		assert_ne(Npcs.reaction(npc, {"kind": "project", "of": npc["stall"]["project"], "project": "it"}), Npcs.reaction(npc, {"kind": "project", "of": "town_well", "project": "it"}), "%s: a word of its own for their own roof" % id)


func test_rain_and_night_lines_only_while_theyre_true() -> void:
	var speakers := _folk().filter(func(npc: Dictionary) -> bool: return npc.has("skyLines"))
	assert_between(speakers.size(), 9, 12, "about ten")
	for npc: Dictionary in speakers:
		var own: Dictionary = npc["skyLines"]
		assert_eq(own.keys(), ["rain", "night"], npc["id"])
		assert_lte(String(own["rain"]).length(), 125)
		assert_lte(String(own["night"]).length(), 125)
		assert_eq(Npcs.sky_line(npc, false, false, 3), "", "a dry day")
		assert_eq(Npcs.sky_line(npc, true, false, 3), own["rain"])
		assert_eq(Npcs.sky_line(npc, true, true, 3), own["rain"], "a wet night is wet first")
		var nights := [Npcs.sky_line(npc, false, true, 3), Npcs.sky_line(npc, false, true, 4)]
		nights.sort()
		assert_eq(nights, ["", own["night"]], "%s: every other night" % npc["id"])
	assert_eq(Npcs.sky_line(Npcs.by_id("town_dog", []), true, true, 3), "", "the dog keeps it to himself")
	assert_eq(Npcs.by_id("settler_iva", [])["skyLines"], {}, "Iva's are for her tent in town")


## Over a counter the word is one unwrapped line from x 80 (ShopScreen): it
## stays on the 1280 canvas in both languages, the longest names in it.
func test_a_counters_word_stays_on_the_screen() -> void:
	for lang: String in ["en", "fr"]:
		Text.apply(lang)
		for id: String in ["shopkeeper", "smith", "alchemist_vex"]:
			var npc := Npcs.by_id(id, [])
			for group: String in ["deedLines", "skyLines", "knows"]:
				for key: String in npc.get(group, {}):
					var line: String = String(npc[group][key]).format({
						"beast": Text.t("Grandmother Gulp"), "project": Text.t("Vex's brewery"), "settler": "Mirelle", "name": "Winifred",
						"set": Text.t("Greyhold Warden"), "title": Text.t("Footman"), "improvement": Text.t("Wooden Bed"), "catch": Text.t("Bridge Trout"), "size": Text.t("%d cm") % 54})
					var label: Label = autofree(UiStyle.label(line, 14, UiStyle.DUSK))
					assert_lt(label.get_minimum_size().x, 1160.0, "%s %s: %s" % [lang, id, line])
	Text.apply("en")
