extends GutTest
## The hero's jewel case at home: a bed for every jewel there is, in each of
## its three pieces and on its page; what is laid, worn and taken is never lost
## and never twice, and the save keeps it.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Tester", "warrior")
	state.pack.gear.clear()
	state.pack.equipped.clear()
	state.settlement.house = {"owned": true, "improvements": {"jewels": 1}}


func after_each() -> void:
	GameState.settings.reduce_motion = false
	GameState.new_game("Tester", "warrior")
	GameState.dirty = false


func _piece(id: String) -> Dictionary:
	var piece := InventoryState.create_gear(id)
	state.pack.gear.append(piece)
	return piece


## Every piece the hero has, wherever it is, by its uid.
func _all() -> Array:
	var out: Array = (state.pack.gear + state.household.all_gear()).map(func(piece: Dictionary) -> String: return piece["uid"])
	out.sort()
	return out


func _worn(slot: String) -> String:
	return String(state.pack.gear_by_uid(String(state.pack.equipped.get(slot, ""))).get("itemId", ""))


## A ring or a necklace added to the catalogue needs its bed, its two small
## drawings and a word of where it may be.
func test_every_jewel_there_is_has_its_bed() -> void:
	var all := Jewels.all()
	var there: Array = Catalog._data()["items"].keys().filter(func(id: String) -> bool: return Jewels.is_one({"itemId": id}))
	for id: String in there:
		assert_has(all, id, "%s lies in no row of jewels.json" % id)
		assert_ne(Jewels.hint(id), "", "%s: where it may be" % id)
	assert_eq(all.size(), there.size(), "each of them once")
	for row: Dictionary in Jewels.rows():
		assert_eq(row["holds"].size(), JewelScreen.ACROSS, row["id"])
	for name in JewelCase.PIECES:
		var said := WorldArt.about(JewelCase.FAMILY, name)
		for id in all:
			assert_has(said["beds"], id, "%s: run tools/hand/jewels.py" % name)
			assert_true(WorldArt.has(JewelCase.FAMILY, id + ("_worn" if said.get("worn", false) else "")), "%s: run tools/hand/jewels.py" % id)
	var page: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/ui/book/jewels.json"))
	for id in all:
		assert_has(page["marks"]["places"], id, "run tools/pack_art.py")


## Each house lays one, and only one, whatever step was bought.
func test_every_home_has_a_place_for_it() -> void:
	for tier in [1, 2, 3, 4]:
		var laid := 0
		for id: String in ["town_house"] + RoomArt.WINGS if tier == 4 else ["town_house"]:
			var map := MapData.load_tiered(id, [], tier)
			var step: int = Town.improvements_for(tier)["jewels"]
			var plan := RoomArt.plan(id if tier < 4 else id + ("@4" if id == "town_house" else ""), map.grid, {"jewels": step})
			laid += plan["pieces"].filter(func(piece: Dictionary) -> bool: return piece["name"] in JewelCase.PIECES).size()
		assert_eq(laid, 1, "a house of tier %d" % tier)


func test_a_jewel_is_laid_worn_and_taken_and_never_lost() -> void:
	var garnet := _piece("garnet_ring")
	var moon := _piece("moon_pendant")
	var sword := _piece("iron_sword")
	state.upkeep.equip(garnet["uid"])
	var had := _all()
	assert_true(state.household.lay_jewel(garnet["uid"]), "off the finger and into its bed")
	assert_eq(_worn("ring1"), "")
	assert_true(state.household.lay_jewel(moon["uid"]))
	assert_false(state.household.lay_jewel(sword["uid"]), "no sword has a bed there")
	assert_eq(state.household.jewels().keys(), ["garnet_ring", "moon_pendant"])
	state.apply(SaveCodec.reread(state.to_dict()))
	assert_eq(state.household.jewels()["garnet_ring"]["uid"], garnet["uid"], "the save keeps it")
	assert_eq(_all(), had)
	assert_true(state.household.wear_jewel("moon_pendant"))
	assert_eq(_worn("neck"), "moon_pendant")
	assert_true(state.household.take_jewel("garnet_ring"))
	assert_eq(_worn("ring1"), "", "taken into the pack, on nobody")
	assert_false(state.household.take_jewel("garnet_ring"), "it isn't there twice")
	assert_eq(_all(), had)


## One press to change: what the new one takes the place of is laid down.
func test_the_one_it_replaces_goes_to_its_own_bed() -> void:
	var fang := _piece("fang_necklace")
	state.household.lay_jewel(_piece("moon_pendant")["uid"])
	state.upkeep.equip(fang["uid"])
	var had := _all()
	state.household.wear_jewel("moon_pendant")
	assert_eq(_worn("neck"), "moon_pendant")
	assert_eq(state.household.jewels().keys(), ["fang_necklace"])
	# A twin has that bed: this one waits in the pack.
	var twin := _piece("moon_pendant")
	assert_true(state.household.lay_jewel(twin["uid"]))
	state.household.wear_jewel("fang_necklace")
	assert_eq(_worn("neck"), "fang_necklace")
	assert_eq(state.household.jewels()["moon_pendant"]["uid"], twin["uid"])
	assert_eq(_all().size(), had.size() + 1)
	# Laid in its turn, it sends the twin back to the pack.
	var other: Dictionary = state.pack.gear.filter(func(piece: Dictionary) -> bool: return piece["itemId"] == "moon_pendant")[0]
	state.household.lay_jewel(other["uid"])
	assert_eq(state.household.jewels()["moon_pendant"]["uid"], other["uid"])
	assert_ne(state.pack.gear_by_uid(twin["uid"]), {})


func test_what_lies_there_is_the_heros_wherever_the_game_asks() -> void:
	state.household.lay_jewel(_piece("drowned_signet")["uid"])
	assert_true(Uniques.found("drowned_signet", state), "the bag's page of them still has it")
	assert_eq(state.pack.gear, [] as Array[Dictionary], "and nobody sells it: it isn't in the pack")


func test_without_the_case_nothing_is_laid() -> void:
	var garnet := _piece("garnet_ring")
	state.settlement.house["improvements"] = {}
	assert_false(state.household.lay_jewel(garnet["uid"]))
	assert_eq(state.pack.gear_by_uid(garnet["uid"]), garnet)


## A whole row is seen once (JewelCase), and not again when it is undone and
## made whole again.
func test_a_whole_row_is_seen_once() -> void:
	var row: Dictionary = Jewels.rows()[0]
	for id: String in row["holds"]:
		assert_eq(state.household.rows_unseen(), [])
		state.household.lay_jewel(_piece(id)["uid"])
	assert_eq(state.household.rows_unseen(), [row])
	state.household.have_seen_row(row["id"])
	state.household.take_jewel("garnet_ring")
	state.household.lay_jewel(state.pack.gear[-1]["uid"])
	state.apply(SaveCodec.reread(state.to_dict()))
	assert_eq(state.household.rows_unseen(), [])


# ---- its page ----------------------------------------------------------------

var page: JewelScreen


func _open() -> void:
	GameState.new_game("Tester", "warrior")
	GameState.pack.gear.clear()
	GameState.pack.equipped.clear()
	GameState.settlement.house = {"owned": true, "improvements": {"jewels": 1}}
	GameState.settings.reduce_motion = true


func _shown() -> void:
	var view := SubViewport.new()
	view.size = Vector2i(Touch.DESIGN)
	add_child_autofree(view)
	page = JewelScreen.new()
	view.add_child(page)
	await get_tree().process_frame


func _give(id: String) -> Dictionary:
	var piece := InventoryState.create_gear(id)
	GameState.pack.gear.append(piece)
	return piece


func _press(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	var does := page._command(event)
	if does.is_valid():
		does.call()


func test_e_lays_one_down_and_puts_it_on_again() -> void:
	_open()
	var garnet := _give("garnet_ring")
	GameState.upkeep.equip(garnet["uid"])
	await _shown()
	_press("interact")
	assert_eq(page.spot, "garnet_ring", "the first E only chooses, the one whose bed waits")
	_press("interact")
	assert_eq(GameState.household.jewels().keys(), ["garnet_ring"])
	assert_eq(GameState.pack.equipped, {})
	_press("interact")
	assert_eq(GameState.pack.equipped, {"ring1": garnet["uid"]}, "one press before going out")
	_press("interact")
	_press("drop")
	assert_eq(GameState.household.jewels(), {}, "X: into the pack")
	assert_eq(GameState.pack.equipped, {}, "and on nobody")


func test_the_keys_walk_the_cushions_and_the_pack() -> void:
	_open()
	_give("moon_pendant")
	_give("fang_necklace")
	await _shown()
	var all := Jewels.all()
	_press("interact")
	assert_eq(page.spot, "moon_pendant", "the fifth of its row")
	_press("move_right")
	assert_eq(page.spot, "", "past the row's end, the pack")
	_press("move_right")
	assert_eq(page.spot, all[5], "and round to its first")
	_press("move_left")
	assert_eq(page.spot, "")
	# E over and over in the list lays them all.
	_press("interact")
	_press("interact")
	assert_eq(GameState.household.jewels().size(), 2)
	assert_has(["moon_pendant", "fang_necklace"], page.spot, "the list empty, back at the case")
	_press("move_down")
	assert_has(all, page.spot)
	assert_eq(page._chosen_card().has("name"), false, "one still to find says where it may be, and no more")
