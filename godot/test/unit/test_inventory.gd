extends GutTest
## The pack (reducers/inventory.ts EQUIP/UNEQUIP/DROP/DROP_GEAR, USE_ITEM)
## and the row's stat line (economy/itemStats.ts, printed from the web).

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")


func _piece(item_id: String, rarity := "common") -> Dictionary:
	var piece := InventoryState.create_gear(item_id, rarity)
	state.pack.gear.append(piece)
	return piece


func test_gear_goes_on_in_its_slot_and_comes_off() -> void:
	var armor := _piece("leather_armor")
	assert_true(state.upkeep.equip(armor["uid"]))
	assert_eq(state.pack.equipped["body"], armor["uid"])
	assert_false(state.upkeep.equip(armor["uid"]), "already worn")
	var sword := _piece("iron_sword")
	var old_weapon: String = state.pack.equipped["weapon"]
	assert_true(state.upkeep.equip(sword["uid"]))
	assert_eq(state.pack.equipped["weapon"], sword["uid"], "the old blade goes back to the pack")
	assert_false(state.pack.is_equipped(old_weapon))
	assert_true(state.upkeep.unequip("body"))
	assert_false(state.pack.equipped.has("body"))
	assert_false(state.upkeep.unequip("body"), "nothing left to take off")


func test_rings_fill_the_empty_finger_first() -> void:
	var first := _piece("band_of_grit")
	var second := _piece("ring_of_clarity")
	var third := _piece("quickstep_ring")
	state.upkeep.equip(first["uid"])
	state.upkeep.equip(second["uid"])
	assert_eq([state.pack.equipped["ring1"], state.pack.equipped["ring2"]], [first["uid"], second["uid"]])
	state.upkeep.equip(third["uid"])
	assert_eq(state.pack.equipped["ring1"], third["uid"], "both full: the first finger trades")


func test_dropping_never_takes_what_is_worn() -> void:
	var worn: String = state.pack.equipped["weapon"]
	assert_false(state.upkeep.drop_gear(worn))
	var spare := _piece("iron_sword")
	assert_true(state.upkeep.drop_gear(spare["uid"]))
	assert_true(state.pack.gear_by_uid(spare["uid"]).is_empty())
	state.pack.items["wolf_pelt"] = 3
	assert_true(state.upkeep.drop_item("wolf_pelt"))
	assert_eq(state.pack.items["wolf_pelt"], 2)
	assert_true(state.upkeep.drop_item("wolf_pelt", 2))
	assert_false(state.pack.items.has("wolf_pelt"))
	assert_false(state.upkeep.drop_item("wolf_pelt"))


## PIX-348: what can't be dropped says so on the first key, before a drop
## asks to be sure (the worn sword asked, then refused): worn, a quest's,
## and Sela's cap while the Night of Ash waits on it (PIX-344).
func test_what_cant_be_dropped_is_refused_before_asking() -> void:
	var keeps := func(row: Dictionary) -> String: return InventoryScreen.keeps(row, state.pack, state.progression)
	var worn: Dictionary = state.pack.gear_by_uid(state.pack.equipped["weapon"])
	assert_eq(keeps.call({"kind": "gear", "piece": worn, "item_id": worn["itemId"]}), "Take it off before you drop it.")
	var spare := _piece("iron_sword")
	assert_eq(keeps.call({"kind": "gear", "piece": spare, "item_id": "iron_sword"}), "")
	assert_eq(keeps.call({"kind": "stack", "item_id": "chancellors_letter", "count": 1}), "You'd better hold on to that.")
	assert_eq(keeps.call({"kind": "stack", "item_id": "bread", "count": 3}), "")
	var cap := _piece("leather_cap")
	var row := {"kind": "gear", "piece": cap, "item_id": "leather_cap"}
	assert_eq(keeps.call(row), "", "by day, a cap like any other")
	state.progression.prologue = Prologue.CAP
	assert_eq(keeps.call(row), "You'd better hold on to that.", "on the night, Sela's")


func test_potions_heal_up_to_the_cap() -> void:
	state.pack.items["potion_hp"] = 1
	state.hero.hp = int(state.hero.stats["maxHp"]) - 10
	var result: Dictionary = state.upkeep.use_item("potion_hp")
	assert_true(result["used"])
	assert_eq(state.hero.hp, int(state.hero.stats["maxHp"]), "+25 tops out at the max")
	assert_eq(result["text"], "You use Health Potion. Restored 10 HP.")
	assert_false(state.pack.items.has("potion_hp"))
	assert_false(state.upkeep.use_item("potion_hp")["used"], "none left")
	state.pack.items["wolf_pelt"] = 1
	assert_false(state.upkeep.use_item("wolf_pelt")["used"], "pelts aren't for eating")


## PIX-694: the heal key's potion is the smallest that fills what is missing,
## else the largest; a cure, a mana potion and food are not among them.
func test_the_heal_key_picks_the_potion_that_fits() -> void:
	var hero: HeroState = state.hero
	hero.stats["maxHp"] = 200
	state.pack.items = {"antidote": 1, "potion_mp": 2, "bread": 3}
	assert_eq([state.upkeep.best_potion(), state.upkeep.potions_left()], ["", 0])
	state.pack.items.merge({"phoenix_draught": 1, "potion_hp": 2, "greater_potion": 1})
	assert_eq(state.upkeep.potions_left(), 4)
	for wants: Array in [[200, "potion_hp"], [175, "potion_hp"], [174, "greater_potion"], [140, "greater_potion"], [139, "phoenix_draught"], [1, "phoenix_draught"]]:
		hero.hp = wants[0]
		assert_eq(state.upkeep.best_potion(), wants[1], "at %d of 200" % wants[0])
	state.pack.items = {"dragon_tonic": 1, "everflask": 1}
	assert_eq(state.upkeep.best_potion(), "everflask", "the one that fills itself again")


## PIX-472: at full health a potion went for "Restored 0 HP". What would do
## nothing now is kept and says why; what still does anything is used.
func test_what_would_do_nothing_is_kept() -> void:
	var hero: HeroState = state.hero
	hero.hp = int(hero.stats["maxHp"])
	hero.mp = int(hero.stats["maxMp"])
	state.pack.items = {"potion_hp": 1, "bread": 1, "potion_mp": 1, "elixir": 1, "antidote": 1}
	for item_id: String in ["potion_hp", "bread"]:
		var kept: Dictionary = state.upkeep.use_item(item_id)
		assert_false(kept["used"], item_id)
		assert_eq(kept["text"], "You're already at full health.")
	var full := "Your %s is already full." % Skills.resource_label(hero.role_id)
	assert_eq(state.upkeep.use_item("potion_mp")["text"], full, "the full bar by name")
	for item_id: String in ["elixir", "antidote"]:
		var kept: Dictionary = state.upkeep.use_item(item_id)
		assert_false(kept["used"], item_id)
		assert_eq(kept["text"], "You have no need of that right now.")
	assert_eq(state.pack.items, {"potion_hp": 1, "bread": 1, "potion_mp": 1, "elixir": 1, "antidote": 1}, "all still in the pack")
	assert_true(state.upkeep.use_item("antidote", ["poison"])["used"], "a remedy with something to cure")
	hero.mp -= 1
	assert_true(state.upkeep.use_item("elixir")["used"], "a mixed one with either bar short")
	hero.mp -= 1
	assert_false(state.upkeep.use_item("potion_hp")["used"], "mana short is no use to a health potion")
	assert_true(state.upkeep.use_item("potion_mp")["used"])
	hero.hp -= 1
	assert_true(state.upkeep.use_item("potion_hp")["used"])


func test_remedies_name_the_ailment_they_cure() -> void:
	state.pack.items["antidote"] = 1
	assert_eq(state.upkeep.use_item("antidote", ["poison"])["cures"], "poison")
	var ailments := Ailments.new()
	ailments.inflict({"kind": "poison", "chance": 1.0, "turns": 3, "power": 4}, func() -> float: return 0.0)
	assert_true(ailments.cure("poison"))
	assert_eq(ailments.kinds(), [])
	assert_false(ailments.cure("poison"))


func test_rows_print_the_webs_stat_line() -> void:
	var expected := {
		"iron_sword": [2, 120, "DMG 10 (8+2) STR  9 wt  120g"],
		"leather_armor": [0, 45, "ARMOUR 3  10 wt  45g"],
		"band_of_grit": [0, 55, "+1 STR  0 wt  55g"],
		"antidote": [0, 30, "+5 HP  cures poison  1 wt  30g"],
		"potion_hp": [0, 25, "+25 HP  1 wt  25g"],
		"mage_robe": [1, 99, "ARMOUR 7 (6+1)  4 wt  99g"],
		"apprentice_staff": [0, 40, "DMG 7 INT  5 wt  40g"],
	}
	for item_id: String in expected:
		var row: Array = expected[item_id]
		assert_eq(InventoryScreen.stat_line(Catalog.item(item_id), row[0], row[1]), row[2], item_id)


## The pack's listing (PIX-89): a tab's rows in the chosen order.
func test_the_pack_lists_by_kind_value_weight_or_name() -> void:
	state.pack.gear.clear()
	state.pack.equipped.clear()
	_piece("rusty_sword")
	_piece("iron_armor")
	state.pack.items = {"potion_hp": 2, "wolf_pelt": 1, "bread": 3}
	var names := func(rows: Array) -> Array:
		return rows.map(func(row: Dictionary) -> String: return String(row["item_id"]))
	var by_kind: Array = names.call(state.pack.listing("all", "kind"))
	assert_eq(by_kind.slice(0, 2), ["iron_armor", "rusty_sword"], "gear first, by category then name")
	var by_value: Array = state.pack.listing("all", "value")
	for i in by_value.size() - 1:
		assert_true(_value(by_value[i]) >= _value(by_value[i + 1]), "dearest first")
	var by_weight: Array = state.pack.listing("all", "weight")
	for i in by_weight.size() - 1:
		assert_true(int(Catalog.item(by_weight[i]["item_id"])["weight"]) >= int(Catalog.item(by_weight[i + 1]["item_id"])["weight"]), "heaviest first")
	var by_name: Array = names.call(state.pack.listing("all", "name"))
	var labels := by_name.map(func(id: String) -> String: return Catalog.item_name(id))
	var sorted := labels.duplicate()
	sorted.sort()
	assert_eq(labels, sorted)
	assert_eq(names.call(state.pack.listing("potions", "value")), ["potion_hp"], "a tab keeps to its category")


func _value(row: Dictionary) -> int:
	return Economy.gear_value(row["piece"]) if row["kind"] == "gear" else int(Catalog.item(row["item_id"])["value"])



## PIX-543: with Large reading text the pack's list ended through its fifth
## row. Its window is whole rows.
func test_the_large_list_ends_on_a_whole_row() -> void:
	var pitch := InventoryScreen.ROW_HEIGHT + 4
	assert_eq((InventoryScreen.LIST_LARGE + 4) % pitch, 0)
