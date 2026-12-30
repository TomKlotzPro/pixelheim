extends GutTest
## The hero's gear at home: the barrel that takes it a piece at a time, whole,
## and gives it back so.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.settlement.house["owned"] = true


func after_each() -> void:
	GameState.new_game("Tester", "warrior")
	GameState.dirty = false


## A piece with everything one may carry.
func _storied() -> Dictionary:
	var piece := InventoryState.deepen(InventoryState.create_gear("steel_axe", "epic"), 2)
	return piece.merged({"forged": true, "quenched": {"strength": 2}, "bonus": 4}, true)


func _piece(id: String) -> Dictionary:
	var piece := InventoryState.create_gear(id)
	state.pack.gear.append(piece)
	return piece


## Every piece the hero has, wherever it is, by its uid.
func _all() -> Array:
	var out: Array = (state.pack.gear + state.household.all_gear()).map(func(piece: Dictionary) -> String: return piece["uid"])
	out.sort()
	return out


func _reread() -> void:
	state.apply(SaveCodec.reread(state.to_dict()))


func test_a_piece_comes_back_from_the_barrel_exactly_as_it_went() -> void:
	var piece := _storied()
	var as_it_was := piece.duplicate(true)
	state.pack.gear.append(piece)
	var carried: int = state.pack.carried_weight()
	assert_true(state.household.store_gear(piece["uid"]))
	assert_eq(state.pack.gear_by_uid(piece["uid"]), {}, "out of the pack")
	assert_eq(state.pack.carried_weight(), carried - int(Catalog.item("steel_axe")["weight"]), "at home it weighs nothing")
	_reread()
	assert_eq_deep(state.household.stored_gear(), [as_it_was])
	assert_true(state.household.take_gear(piece["uid"]))
	assert_eq(state.household.stored_gear(), [])
	assert_eq(state.pack.carried_weight(), carried)
	_reread()
	assert_eq_deep(state.pack.gear_by_uid(piece["uid"]), as_it_was)


## In and out, asked twice, with a pack past what the hero can carry, through
## a save: as many pieces as there were, each once.
func test_no_piece_is_ever_doubled_or_lost() -> void:
	var ids: Array = ["iron_sword", "iron_sword", "iron_armor", "steel_shield", "leather_cap"].map(func(id: String) -> String: return _piece(id)["uid"])
	state.pack.items["wolf_pelt"] = 400
	assert_gt(state.pack.carried_weight(), state.upkeep.carry_capacity(), "more than they can carry")
	var all := _all()
	for uid: String in ids:
		assert_true(state.household.store_gear(uid))
		assert_false(state.household.store_gear(uid), "in there already")
		assert_eq(_all(), all)
	_reread()
	assert_eq(_all(), all, "and after a save")
	for uid: String in ids:
		assert_true(state.household.take_gear(uid))
		assert_false(state.household.take_gear(uid), "out already")
		assert_eq(_all(), all)
	_reread()
	assert_eq(_all(), all)
	assert_eq(state.household.stored_gear(), [])


func test_what_is_worn_and_what_a_quest_gave_stay_with_the_hero() -> void:
	var crown := _piece("village_crown")
	var helm := _piece("iron_helm")
	state.upkeep.equip(helm["uid"])
	assert_false(state.household.store_gear(helm["uid"]), "worn")
	assert_false(state.household.store_gear(crown["uid"]), "a quest's")
	var sword := _piece("iron_sword")
	assert_eq(state.household.put_gear_away(), 1, "the spare sword alone")
	assert_eq(state.household.stored_gear(), [sword])
	assert_true(state.pack.is_equipped(helm["uid"]))
	assert_eq(state.household.put_away(), 0, "and nothing else went with it")
	state.settlement.house["owned"] = false
	assert_false(state.household.take_gear(sword["uid"]), "no house, no barrel")


## What waits in the barrel hangs on the rack with the rest.
func test_the_rack_shows_what_is_in_the_barrel_too() -> void:
	state.household.store_gear(_piece("steel_axe")["uid"])
	assert_has(state.household.best_weapons(3), "steel_axe")


## Its page: the arms and armour go by a line of their own, never with the
## pelts, and each piece has its row, in the barrel and out of it.
func test_the_barrels_page_moves_gear_a_piece_at_a_time_or_all_at_once() -> void:
	GameState.new_game("Tester", "warrior")
	GameState.settlement.house = {"owned": true, "storage": {}}
	GameState.pack.items = {"wolf_pelt": 2}
	for id: String in ["iron_sword", "steel_shield"]:
		GameState.pack.gear.append(InventoryState.create_gear(id, "epic"))
	var barrel: HomeScreen = autofree(HomeScreen.new())
	add_child(barrel)
	var row_of := func(label: String) -> int: return barrel.rows.find_custom(func(row: Dictionary) -> bool: return String(row["label"]).begins_with(label))
	barrel._select(row_of.call("Put it all away"))
	barrel._act()
	assert_eq(GameState.household.stored_gear(), [], "the pelts alone")
	assert_eq(GameState.settlement.house["storage"], {"wolf_pelt": 2})
	barrel._select(row_of.call("Store Epic Iron Sword"))
	barrel._act()
	assert_eq(GameState.household.stored_gear().map(func(piece: Dictionary) -> String: return piece["itemId"]), ["iron_sword"])
	assert_string_contains(barrel.info.text, "Epic Iron Sword")
	barrel._select(row_of.call("All my spare gear"))
	barrel._act()
	assert_eq(GameState.household.stored_gear().size(), 2)
	assert_eq(row_of.call("All my spare gear"), -1, "nothing spare, no line for it")
	barrel._select(row_of.call("Take Epic Steel Shield"))
	barrel._act()
	assert_eq(GameState.household.stored_gear().size(), 1)
	assert_eq(GameState.household.spare_gear().size(), 1)
