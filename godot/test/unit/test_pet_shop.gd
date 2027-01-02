extends GutTest
## Hortense's shop on the south street: a work on the board once she has been
## met, which goes up before the village's eyes, on ground nobody needs: with
## it built, everything the village has can still be walked to at every age.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const SHOP := "pet_shop"

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.settlement.town_tier = 1


func test_it_is_offered_once_she_has_been_met_and_goes_up_when_paid_for() -> void:
	var cost: Dictionary = Town.work(SHOP)["cost"]
	state.pack.gold = int(cost["gold"])
	for item: String in cost["items"]:
		state.pack.add_item(item, int(cost["items"][item]))
	assert_false(Town.work_offered(SHOP, state.progression, state.settlement, state.post), "nobody has heard of her")
	assert_eq(state.holdings.fund_work(SHOP), "")
	state.mark_seen("hortense_met")
	assert_true(Town.work_offered(SHOP, state.progression, state.settlement, state.post))
	assert_eq(state.holdings.fund_work(SHOP), Town.work(SHOP)["built"])
	assert_has(state.settlement.projects, SHOP)
	assert_has(state.reveals, "project:" + SHOP, "the village watches it go up")
	assert_eq(state.pack.gold, 0)


## The town with the shop at `tier`, and Mirelle's bank, and every cell of it walked to from the gate.
func _town(tier: int) -> Array:
	var works := Town.projects_through(tier) + [SHOP, Town.BANK]
	var map := MapData.load_tiered("town", works, 1)
	MapView.new(map, null).plan(map.spawn)
	var gate := Vector2i(40, 3)
	var seen := {gate: true}
	var queue: Array[Vector2i] = [gate]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + step
			if not seen.has(next) and (map.is_walkable(next) or map.portals.has(next)):
				seen[next] = true
				if not map.portals.has(next):
					queue.append(next)
	return [map, seen, works]


func test_it_crowds_nobody_at_any_age() -> void:
	var house: Array = Town.work(SHOP)["house"]["rect"]
	for tier: int in [1, 2, 3, 4]:
		var found := _town(tier)
		var map: MapData = found[0]
		var seen: Dictionary = found[1]
		assert_false(map.is_walkable(Vector2i(int(house[0]) + 1, int(house[1]) + 1)), "age %d: it stands" % tier)
		assert_true(seen.has(Vector2i(24, 33)), "age %d: her window from the street" % tier)
		assert_true(seen.has(Vector2i(26, 31)), "age %d: the yard by its gate" % tier)
		for cell: Vector2i in map.portals:
			assert_true(seen.has(cell), "age %d: the door at %s" % [tier, cell])
		var folk := Npcs.on_map("town", tier, [], found[2])
		assert_true(folk.any(func(npc: Dictionary) -> bool: return npc["id"] == "hortense"), "age %d: she keeps it" % tier)
		for npc: Dictionary in folk:
			assert_true(seen.has(Vector2i(int(npc["x"]), int(npc["y"]))), "age %d: %s" % [tier, npc["id"]])
		for chest: Dictionary in Interactables._data()["chests"]:
			if chest["mapId"] == "town":
				var cell := Vector2i(int(chest["x"]), int(chest["y"]))
				assert_true([Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].any(func(by: Vector2i) -> bool: return seen.has(cell + by)), "age %d: the chest %s" % [tier, chest["id"]])


## The kinds for sale in her window; the hero's own who stay behind in the
## yard's basket, or on the straw once nothing else lies there.
func test_who_is_seen_there() -> void:
	var town: SettlementState = state.settlement
	assert_eq([ShopPets.in_window(town), ShopPets.in_basket(town)], [["cat", "dog"], []])
	Pets.adopt(town, "dog", "Biscuit", "fawn")
	assert_eq([ShopPets.in_window(town), ShopPets.in_basket(town)], [["cat"], []], "the one beside the hero is not at home")
	Pets.take(town, "")
	assert_eq([ShopPets.in_window(town), ShopPets.in_basket(town)], [["cat"], ["dog"]])
	Pets.adopt(town, "cat", "Pebble", "grey")
	assert_eq([ShopPets.in_window(town), ShopPets.in_basket(town)], [["dog"], []])
	Pets.take(town, "")
	assert_eq([ShopPets.in_window(town), ShopPets.in_basket(town)], [["dog"], ["cat"]])
	town.house = {"owned": true, "tier": Crowning.CASTLE}
	assert_eq([ShopPets.in_window(town), ShopPets.in_basket(town)], [[], []], "at the castle they have a room of their own")


## The keys that move and choose write its name, as every other does, and Enter
## keeps it; so does a pad's E.
func test_the_name_typed_is_the_name_it_has() -> void:
	var before := GameState.settlement.pets
	GameState.settlement.pets = {}
	var page := PetsScreen.new()
	add_child_autofree(page)
	page._ask_coat("dog")
	page._ask_name("russet")
	page._refresh()
	assert_eq(page.called, "Conker", "one is put forward")
	page._select(1)
	page._act()
	for letter: String in ["d", "e", "s", "q", "z"]:
		_press(OS.find_keycode_from_string(letter.to_upper()), letter.unicode_at(0))
	assert_eq(page.field.text, "desqz", "written over the one put forward")
	_press(KEY_ENTER)
	assert_eq([page.called, page.field, page.step], ["desqz", null, PetsScreen.NAME])
	assert_eq(page.rows[page.selected]["label"], "Adopt desqz", "and the next E adopts it")
	page._write()
	page.field.text = "   "
	var pad := InputEventAction.new()
	pad.action = "interact"
	pad.pressed = true
	get_viewport().push_input(pad)
	assert_eq([page.called, page.field], ["desqz", null], "nothing written leaves the one it had")
	page._write()
	_press(KEY_Z, "z".unicode_at(0))
	_press(KEY_ESCAPE)
	assert_eq([page.called, page.field, page.step], ["desqz", null, PetsScreen.NAME], "and so does Esc, pressed once")
	assert_eq(GameState.settlement.pets, {}, "and nobody is adopted yet")
	GameState.settlement.pets = before


func _press(code: Key, letter := 0) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.physical_keycode = code
	key.unicode = letter
	key.pressed = true
	get_viewport().push_input(key)


func test_it_grows_on_its_straw_and_never_over_the_rafters() -> void:
	for kind: Dictionary in Pets.data()["kinds"]:
		var id: String = kind["id"]
		var close := PetsScreen.close_on(id, kind["coats"][0]["id"])
		var tall: Array = range(2, Pets.AGES).map(func(age: int) -> float: return PetsScreen.body_of(id, age, kind["coats"][0]["id"]).get_height() * close)
		assert_between(tall[2], tall[0], PetsScreen.ROOM * Book.PX + close * FigureArt.GROUND, id)
