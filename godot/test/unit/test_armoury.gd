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


## A piece on the hero.
func _worn(id: String) -> Dictionary:
	var piece := _piece(id)
	state.upkeep.equip(piece["uid"])
	return piece


## The hero in their shirt, with nothing spare.
func _undressed() -> void:
	state.pack.gear.clear()
	state.pack.equipped.clear()
	state.pack_changed()


## What the hero wears, slot by slot, by its name.
func _wears() -> Dictionary:
	var out := {}
	for slot: String in state.pack.equipped:
		var piece: Dictionary = state.pack.gear_by_uid(String(state.pack.equipped[slot]))
		if not piece.is_empty():
			out[slot] = piece["itemId"]
	return out


## An outfit on a stand is out of the pack, off the scales and off the hero's
## numbers, whole, through a save; the jewels stay on.
func test_an_outfit_on_a_stand_weighs_nothing_and_gives_nothing() -> void:
	_undressed()
	_worn("band_of_grit")
	var numbers := func() -> Array: return [state.pack.carried_weight(), HeroRules.attack(state.hero, state.pack), HeroRules.total_armor(state.pack)]
	var bare: Array = numbers.call()
	var axe := _storied()
	state.pack.gear.append(axe)
	state.upkeep.equip(axe["uid"])
	for id: String in ["iron_helm", "iron_armor", "steel_shield"]:
		_worn(id)
	var all := _all()
	var outfit := _wears()
	assert_true(state.household.hang_outfit(0))
	assert_eq(_wears(), {"ring1": "band_of_grit"}, "the jewel alone")
	assert_eq(numbers.call(), bare)
	_reread()
	assert_eq(_all(), all, "none lost, none doubled")
	assert_eq_deep(state.household.on_stand(0)["weapon"], axe)
	assert_true(state.household.swap_outfit(0))
	assert_eq(_wears(), outfit, "back on, in one press")
	assert_eq(state.household.on_stand(0), {}, "and the stand is bare: nothing was worn")
	assert_eq(_all(), all)


## A set for the fire and a set for the road: one press and they have changed
## places, a set's bonus with the set, and once more they are as they were.
func test_two_outfits_change_places_with_their_bonuses() -> void:
	var road: Array = Catalog.armour_set("blackiron")["pieces"]
	var fire: Array = Catalog.armour_set("oilskin")["pieces"]
	for id: String in road:
		_worn(id)
	assert_true(state.household.hang_outfit(1), "any of them, the second first")
	assert_eq(state.household.on_stand(0), {})
	assert_eq(state.pack.set_counts(), {})
	for id: String in fire:
		_worn(id)
	var all := _all()
	var numbers := [HeroRules.total_armor(state.pack), state.pack.granted_stat("dexterity")]
	var after: InventoryState = state.household.changed(1)
	assert_true(state.household.swap_outfit(1))
	assert_eq(state.pack.set_counts(), {"blackiron": 5})
	assert_eq(after.set_counts(), {"blackiron": 5}, "as its page said")
	assert_eq(after.equipped, state.pack.equipped)
	assert_eq(state.household.on_stand(1).values().map(func(piece: Dictionary) -> String: return Catalog.item(piece["itemId"])["set"]), ["oilskin", "oilskin", "oilskin", "oilskin", "oilskin"])
	_reread()
	assert_true(state.household.swap_outfit(1))
	assert_eq(state.pack.set_counts(), {"oilskin": 5})
	assert_eq([HeroRules.total_armor(state.pack), state.pack.granted_stat("dexterity")], numbers)
	assert_eq(_all(), all)
	assert_true(state.household.take_down(1))
	assert_eq(state.household.on_stand(1), {})
	assert_eq(state.pack.set_counts(), {"oilskin": 5}, "in the pack, not worn")
	assert_eq(_all(), all)


## What a quest gave never hangs: it stays on, or goes into the pack when the
## outfit coming down has a piece for its place.
func test_a_quests_piece_never_hangs() -> void:
	_undressed()
	_worn("village_crown")
	assert_false(state.household.hang_outfit(0), "nothing else on: nothing to hang")
	_worn("iron_armor")
	assert_true(state.household.hang_outfit(0))
	assert_eq(_wears(), {"head": "village_crown"})
	assert_true(state.household.swap_outfit(0))
	assert_eq(_wears(), {"head": "village_crown", "body": "iron_armor"})
	_worn("iron_helm")
	assert_true(state.household.hang_outfit(0))
	assert_eq(_wears(), {"head": "village_crown"}, "the helmet hung up, the crown is back on")
	assert_true(state.household.swap_outfit(0))
	assert_eq(_wears()["head"], "iron_helm")
	assert_true(state.pack.gear.any(func(piece: Dictionary) -> bool: return piece["itemId"] == "village_crown"), "the crown is in the pack")
	assert_false(state.household.stands().any(func(hung: Dictionary) -> bool: return hung.has("head") and hung["head"]["itemId"] == "village_crown"))
	var told := HeroRules.total_armor(state.household.changed(0))
	assert_true(state.household.hang_outfit(0))
	assert_eq(_wears(), {"head": "village_crown"}, "and back on again")
	assert_eq(HeroRules.total_armor(state.pack), told, "as the stand's page counted it")


## One piece at a time: a spare one or one off the hero's back onto the stand,
## what hung there back in the pack, and down again, each whole.
func test_a_stand_is_dressed_a_piece_at_a_time() -> void:
	_undressed()
	var house: Household = state.household
	var axe := _storied()
	state.pack.gear.append(axe)
	var helm := _worn("iron_helm")
	var spare := _piece("leather_cap")
	var ring := _piece("band_of_grit")
	var all := _all()
	var weight: int = state.pack.carried_weight()
	assert_true(house.hang(0, axe["uid"]))
	assert_eq(state.pack.carried_weight(), weight - int(Catalog.item("steel_axe")["weight"]), "on a stand it weighs nothing")
	assert_true(house.hang(0, helm["uid"]), "straight off the hero")
	assert_eq(_wears(), {})
	assert_true(house.hang(0, spare["uid"]), "over the one that hung there")
	assert_eq(ArmourStands.worn(house.on_stand(0)), {"weapon": "steel_axe", "head": "leather_cap"})
	assert_eq(state.pack.gear_by_uid(helm["uid"]), helm, "which is in the pack, and not on the hero")
	assert_eq(_wears(), {})
	assert_eq(_all(), all)
	_reread()
	assert_eq(_all(), all, "and after a save")
	assert_eq_deep(house.on_stand(0)["weapon"], axe)
	assert_true(house.unhang(0, "weapon"))
	assert_false(house.unhang(0, "weapon"), "down already")
	assert_eq_deep(state.pack.gear_by_uid(axe["uid"]), axe)
	assert_false(house.hang(0, ring["uid"]), "jewels stay on the hero")
	assert_false(house.hang(0, spare["uid"]), "it hangs there, it is in no pack")
	assert_false(house.hang(0, "nothing"))
	state.settlement.house["owned"] = false
	assert_false(house.hang(0, axe["uid"]), "no house, no stand")
	assert_false(house.unhang(0, "head"))
	assert_eq(_all(), all)


## The crown never hangs, and is back on a head whose helmet went up.
func test_the_crown_comes_back_when_the_helmet_goes_up() -> void:
	_undressed()
	var crown := _worn("village_crown")
	assert_false(state.household.hang(0, crown["uid"]), "a quest's")
	var helm := _worn("iron_helm")
	var spare := _piece("leather_cap")
	assert_true(state.household.hang(0, spare["uid"]))
	assert_eq(_wears(), {"head": "iron_helm"}, "a spare hat hung up changes nothing on the hero")
	assert_true(state.household.hang(0, helm["uid"]))
	assert_eq(_wears(), {"head": "village_crown"})


## Whatever is done, in whatever order, across two stands and the barrel, with
## a save now and then: as many pieces as there were, each once.
func test_no_order_of_things_loses_or_doubles_a_piece() -> void:
	seed(530)
	_undressed()
	for id: String in ["iron_sword", "iron_sword", "steel_axe", "iron_helm", "leather_cap", "iron_armor", "mage_robe", "steel_shield", "village_crown", "band_of_grit"]:
		_piece(id)
	var all := _all()
	var house: Household = state.household
	for step in 600:
		var uid: String = all.pick_random()
		var stand := randi() % 2
		match randi() % 9:
			0, 1: house.hang(stand, uid)
			2: house.unhang(stand, Household.HUNG.pick_random())
			3: house.hang_outfit(stand)
			4: house.swap_outfit(stand)
			5: house.take_down(stand)
			6: state.upkeep.equip(uid)
			7: house.store_gear(uid)
			8: house.take_gear(uid)
		if step % 100 == 0:
			_reread()
		assert_eq(_all(), all, "step %d" % step)
		for slot: String in state.pack.equipped:
			assert_false(state.pack.gear_by_uid(state.pack.equipped[slot]).is_empty(), "step %d: what the hero wears is theirs" % step)
		for outfit: Dictionary in house.stands():
			for slot: String in outfit:
				assert_eq(Household.hangs_at(outfit[slot]), slot, "step %d: each in its place" % step)


func test_a_stand_refuses_what_it_cannot_do() -> void:
	_undressed()
	assert_false(state.household.hang_outfit(0), "nothing worn")
	assert_false(state.household.swap_outfit(0), "nothing hung")
	assert_false(state.household.take_down(0), "nothing hung")
	_worn("iron_helm")
	assert_true(state.household.hang_outfit(0))
	_worn("leather_cap")
	assert_false(state.household.hang_outfit(0), "one outfit a stand")
	state.settlement.house["owned"] = false
	assert_false(state.household.swap_outfit(0), "no house, no stand")
	assert_false(state.household.take_down(0))


## Its page: on a bare stand what one wears goes up, on a dressed one it comes
## down, on the hero or in the pack.
func test_the_stands_page_has_a_line_for_each_thing_it_can_do() -> void:
	GameState.new_game("Tester", "warrior")
	GameState.settlement.house = {"owned": true, "storage": {}}
	for id: String in ["iron_helm", "iron_armor"]:
		var piece := InventoryState.create_gear(id)
		GameState.pack.gear.append(piece)
		GameState.upkeep.equip(piece["uid"])
	var page: HomeScreen = HomeScreen.new()
	page.mode = "stand"
	autofree(page)
	add_child(page)
	var labels := func() -> Array: return page.rows.map(func(row: Dictionary) -> String: return row["label"])
	assert_eq(labels.call(), ["Hang mine here"])
	page._select(0)
	page._act()
	assert_eq(labels.call(), ["Wear it", "Take it down"])
	assert_string_contains(page.info.text, "Iron Helm")
	page._select(0)
	var says: Array = page._card(page.rows[0])["numbers"]
	page._act()
	assert_eq(_worn_in_game("body"), "iron_armor")
	assert_eq(says.map(func(number: Dictionary) -> String: return number["then"]), [str(HeroRules.attack(GameState.hero, GameState.pack)), str(HeroRules.total_defense(GameState.hero, GameState.pack))], "the numbers its card foretold")
	assert_eq(labels.call(), ["Hang mine here"], "nothing was worn, so it is bare again")
	page._select(0)
	page._act()
	page._select(1)
	page._act()
	assert_eq(_worn_in_game("body"), "")
	assert_true(GameState.pack.gear.any(func(piece: Dictionary) -> bool: return piece["itemId"] == "iron_armor"))


func _worn_in_game(slot: String) -> String:
	return String(GameState.pack.gear_by_uid(String(GameState.pack.equipped.get(slot, ""))).get("itemId", ""))


## Every outfit and hat the hero may wear has its drawing on the wood: a new
## one in hero.py wants tools/hand/stands.py run after it.
func test_every_outfit_is_drawn_on_the_wood() -> void:
	var hero := FigureArt.table("hero/hero.json")
	var said := FigureArt.table("hero/stands.json")
	for kind: String in ["body", "head"]:
		for name: String in hero["bodies" if kind == "body" else "heads"]:
			var id := name.trim_prefix(kind + "_")
			if not id.begins_with("plain") and id not in ["night", "bare"]:
				assert_has(said[kind], id, "%s: run tools/hand/stands.py" % name)
	for id: String in ["iron_armor", "mage_robe", "leather_armor"]:
		assert_ne(HeroArt.on_stand({"body": id}), HeroArt.on_stand({"body": "scaled_mail"}), "%s is not the next one's" % id)


## The castle's armoury has its eight places, the bare ones where no stand was
## bought, and the stands in the order they are filled whatever the step.
func test_the_armoury_keeps_a_place_for_each_stand() -> void:
	var grid := MapData.load_by_id("castle_armoury").grid
	var feet := func(step: int, name: String) -> Array:
		var plan := RoomArt.plan("castle_armoury", grid, {"stands": step} if step > 0 else {})
		return plan["pieces"].filter(func(piece: Dictionary) -> bool: return piece["name"] == name).map(func(piece: Dictionary) -> Vector2: return piece["foot"])
	var all: Array = feet.call(4, ArmourStands.PIECE)
	assert_eq(all.size(), 8)
	for step in 5:
		var stands: Array = feet.call(step, ArmourStands.PIECE)
		assert_eq(stands, all.slice(0, stands.size()), "step %d: the first ones" % step)
		assert_eq(stands.size() + feet.call(step, "outfit_place").size(), 8, "step %d: a place each" % step)
