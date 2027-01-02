extends GutTest
## One of a kind (an item with a riddle): each lies in one place and is sold,
## made and rolled nowhere; its name, its numbers and its rank are its own; and
## it never goes with the junk, on the anvil or under the hammer by mistake.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.world.map_id = "town_smith"


func _carry(item_id: String) -> Dictionary:
	var piece := InventoryState.create_gear(item_id)
	state.pack.gear.append(piece)
	return piece


func test_each_is_a_piece_with_a_power_a_story_and_a_riddle() -> void:
	var powers := {}
	for item_id in Uniques.all():
		var item := Catalog.item(item_id)
		assert_true(item.has("slot"), "%s is worn" % item_id)
		assert_ne(InventoryState.quirk_line(item_id), "", "%s does something" % item_id)
		assert_lte(String(item["riddle"]).length(), 90, "%s: a short riddle" % item_id)
		assert_lte(String(item["description"]).length(), 110, "%s: a dry sentence" % item_id)
		powers[item["quirk"]] = powers.get(item["quirk"], 0) + 1
		assert_true(ItemIcons.groups()["items"].has(item_id) and ItemIcons.groups()["large"].has(item_id), "%s is drawn" % item_id)


func test_each_lies_in_one_place_and_is_made_sold_and_rolled_nowhere() -> void:
	for item_id in Uniques.all():
		var kinds := Economy.material_sources(item_id).map(func(lead: Dictionary) -> String: return lead["kind"])
		assert_false(kinds.has("shop") or kinds.has("loot"), "%s: %s" % [item_id, kinds])
		for pool: Dictionary in Bestiary._data()["dropPools"]:
			assert_does_not_have(pool["gearIds"], item_id)
		for recipe: Dictionary in Economy._data()["recipes"]:
			assert_ne(recipe["itemId"], item_id)


func test_its_name_its_rank_and_its_numbers_are_its_own() -> void:
	for item_id in Uniques.all():
		var piece := InventoryState.create_gear(item_id, "epic", func() -> float: return 0.99)
		assert_eq(InventoryState.gear_name(piece), Catalog.item_name(item_id))
		assert_eq(InventoryState.rank(piece), "unique")
		assert_eq(int(piece["bonus"]), 0, "%s: nothing rolled on it" % item_id)
		assert_false(piece.has("affixes") or piece.has("quirk"), item_id)
	assert_eq(InventoryState.rank(InventoryState.create_gear("iron_sword", "epic", func() -> float: return 0.5)), "epic")
	assert_eq(InventoryState.rank({}), "")
	var gains := Gains.none()
	Gains.add_piece(gains, _carry("supper_sword"))
	assert_eq(Gains.rows(gains)[0]["tone"], "unique", "its own colour as it is won")


func test_nothing_happens_to_one_by_mistake() -> void:
	var better := InventoryState.create_gear("wyrm_visor")
	state.pack.gear.append(better)
	state.upkeep.equip(better["uid"])
	var cap := _carry("brakemans_cap")
	assert_false(state.trade.junk_piece(cap), "never junk, whatever is worn")
	state.pack.gold = 5000
	state.hero.jobs["smithing"]["level"] = 9
	state.world.map_id = "town_smith"
	assert_eq(state.trade.reforge_gear(cap["uid"]), "", "nothing was rolled on it: nothing to roll again")
	assert_eq(state.trade.sell_gear(cap["uid"]), 0, "no counter takes the only one there is")
	assert_eq(state.trade.salvage_gear(cap["uid"]), "", "nor Hilda's hammer")
	assert_ne(preload("res://scripts/inventory_screen.gd").keeps({"kind": "gear", "piece": cap}, state.pack, state.progression), "", "the pack says so")
	assert_false(state.upkeep.drop_gear(cap["uid"]), "nor the road")
	assert_eq(state.pack.gear_by_uid(cap["uid"]), cap, "the hero has it still")


func test_the_card_says_who_a_weapon_is_for() -> void:
	assert_eq(Uniques.suits("greymaw_hood"), "Suits anyone.")
	assert_eq(Uniques.suits("supper_sword"), "Suits: Warrior, Paladin.")
	assert_eq(Uniques.suits("quitters_staff"), "Suits: Mage, Cleric, Necromancer.")
	assert_eq(Uniques.suits("thursday_billhook"), "Suits: Rogue, Ranger.")


# ---- what the new ones do --------------------------------------------------------

func _wear(item_id: String) -> void:
	state.upkeep.equip(_carry(item_id)["uid"])


func test_the_refill_ring_keeps_the_days_first_potion() -> void:
	_wear("refill_ring")
	state.pack.items = {"potion_hp": 2}
	state.hero.hp = 1
	assert_string_contains(state.upkeep.use_item("potion_hp")["text"], "full again")
	assert_eq(int(state.pack.items["potion_hp"]), 2, "the first is still there")
	state.hero.hp = 1
	state.upkeep.use_item("potion_hp")
	assert_eq(int(state.pack.items["potion_hp"]), 1, "the second is drunk")
	state.world.steps = DayNight.next_morning(state.world.steps)
	state.hero.hp = 1
	state.upkeep.use_item("potion_hp")
	assert_eq(int(state.pack.items["potion_hp"]), 1, "a new day, a new bottle")


func test_the_ferrymans_coin_pays_once_a_day() -> void:
	_wear("ferrymans_coin")
	assert_false(state.upkeep.hurt(9999))
	assert_eq(state.hero.hp, 1)
	assert_true(state.upkeep.spared)
	assert_true(state.upkeep.hurt(1), "one coin, one crossing")
	assert_false(state.upkeep.spared)


func test_the_hat_lets_a_fights_first_shot_through() -> void:
	_wear("airy_hat")
	assert_false(state.upkeep.wards(100.0), "a bite is not a shot")
	assert_true(state.upkeep.wards(101.0, true))
	assert_false(state.upkeep.wards(102.0, true), "one hole at a time")
	assert_true(state.upkeep.wards(200.0, true), "another fight")


func test_the_thimble_sews_once_a_fight() -> void:
	_wear("miras_thimble")
	state.upkeep.wards(100.0)
	var most := int(state.hero.stats["maxHp"])
	assert_eq(state.upkeep.sews_up(), 0, "nothing to sew")
	state.hero.hp = 2
	assert_eq(state.upkeep.sews_up(), ceili(most / 4.0))
	state.hero.hp = 2
	assert_eq(state.upkeep.sews_up(), 0, "out of thread")
	state.upkeep.wards(200.0)
	assert_gt(state.upkeep.sews_up(), 0, "the next fight")


func test_the_mittens_freeze_one_biter_at_a_time() -> void:
	assert_false(state.upkeep.freezes_back(1.0), "bare hands freeze nobody")
	_wear("snowmans_mittens")
	assert_true(state.upkeep.freezes_back(1.0))
	assert_false(state.upkeep.freezes_back(3.0))
	assert_true(state.upkeep.freezes_back(8.0))


func test_the_spoon_doubles_food_alone() -> void:
	var bread := Catalog.item("bread")
	var potion := Catalog.item("potion_hp")
	var before := [state.upkeep.mends(bread), state.upkeep.mends(potion)]
	_wear("spoon_on_a_string")
	assert_eq(state.upkeep.mends(bread), 2 * int(before[0]))
	assert_eq(state.upkeep.mends(potion), int(before[1]))


func test_the_stone_takes_whatever_its_hand_has_most_of() -> void:
	_wear("pulled_stone")
	for stat: String in ["strength", "dexterity", "intelligence"]:
		state.hero.stats[stat] = 40
		assert_eq(HeroRules.weapon_stat(state.pack, state.hero), stat)
		state.hero.stats[stat] = 1
	assert_eq(Uniques.suits("pulled_stone"), "Suits anyone.")
	_wear("iron_sword")
	state.hero.stats["intelligence"] = 40
	assert_eq(HeroRules.weapon_stat(state.pack, state.hero), "strength", "any other sword knows what it wants")


func test_a_fishers_line_brings_the_compass_up_once() -> void:
	var spot: Dictionary = {}
	for each: Dictionary in Bestiary.fishing_spots():
		if each.has("sunk"):
			spot = each
	var got := func() -> int: return state.pack.gear.filter(func(piece: Dictionary) -> bool: return piece["itemId"] == spot["sunk"]["itemId"]).size()
	state.spoils.fish(spot["id"])
	assert_eq(got.call(), 0, "a fish, the first time")
	state.world.steps = DayNight.next_morning(state.world.steps)
	assert_ne(state.spoils.fish(spot["id"])["message"], "", "and it is said")
	assert_eq(got.call(), 1)
	state.world.steps = DayNight.next_morning(state.world.steps)
	state.spoils.fish(spot["id"])
	assert_eq(got.call(), 1, "one only")


## The journal's Finds (JournalFinds) reads the save: what each comes from is known, and only what was done counts.
func test_each_is_found_by_what_the_save_holds() -> void:
	var state := GameStateScript.new()
	state.new_game("Tom", "mage")
	var kinds := {}
	for item_id in Uniques.all():
		var at := Uniques.from(item_id)
		kinds[at[0]] = int(kinds.get(at[0], 0)) + 1
		assert_false(Uniques.found(item_id, state), "%s: not yet" % item_id)
		match at[0]:
			"chest":
				state.world.opened_chests.append(at[1])
			"foe":
				state.progression.hunted.append(at[1])
			"quest":
				state.progression.quests[at[1]] = {"progress": 0, "done": true}
		assert_true(Uniques.found(item_id, state), "%s: found" % item_id)
	assert_eq(kinds, {"foe": 5, "chest": 20, "quest": 3})
	state.free()
