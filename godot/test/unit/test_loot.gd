extends GutTest
## Loot that fits the stage (PIX-183): a wild kill rolls the pool of its own
## level (capped by its region's), species follow their region's weights, a
## set's tiers add up, and the later set guards better than the earlier.


func test_no_region_rolls_loot_above_its_foes() -> void:
	for region_id: String in Bestiary._data()["regions"]:
		var cap := int(Bestiary.region(region_id)["dropFloor"])
		for entry: Dictionary in Bestiary.region(region_id)["monsters"]:
			var foe := Bestiary.spawn(entry["monsterId"])
			var level := int(Bestiary.monster(entry["monsterId"])["level"])
			var floor := Bestiary.wild_drop_floor(region_id, foe)
			assert_lte(floor, level, "%s in %s rolls at most its own level" % [entry["monsterId"], region_id])
			assert_lte(floor, cap, "and never above %s's pool" % region_id)
	var skeleton := Bestiary.spawn("skeleton")
	var mimic := Bestiary.spawn("mimic")
	assert_lt(Bestiary.wild_drop_floor("mire", skeleton), Bestiary.wild_drop_floor("mire", mimic), "the Mirefen's skeletons drop less than its mimics")


func test_species_follow_their_regions_weights() -> void:
	var counts := {}
	for x in 40:
		for y in 40:
			var kind := Bestiary.species_at("ash", Vector2i(x, y))
			counts[kind] = int(counts.get(kind, 0)) + 1
	assert_almost_eq(float(counts["orc"]) / 1600.0, 0.667, 0.06, "orcs weigh 4 of 6 in the Ash Fields")
	assert_almost_eq(float(counts["wyvern"]) / 1600.0, 0.333, 0.06)
	assert_false(counts.has("imp"), "PIX-203: no imps in the Ash - they never could spawn there")


func test_the_pack_by_the_hub_is_no_imp_pack() -> void:
	for spawn: Dictionary in Bestiary._data()["spawns"]:
		if spawn["id"] == "ash_1":
			assert_eq(spawn["species"], "orc")


func test_a_sets_tiers_add_up() -> void:
	var line := Catalog.set_line("oilskin", 5)
	assert_string_contains(line, "3 pieces +2 DEX")
	assert_string_contains(line, "5 pieces +5 DEX, +3 armour", "the five-piece bonus counts the three-piece one")


func test_the_later_set_guards_better() -> void:
	var total := func(set_id: String) -> int:
		var sum := 0
		for piece: String in Catalog.armour_set(set_id)["pieces"]:
			sum += int(Catalog.item(piece).get("armor", 0))
		for at: String in Catalog.armour_set(set_id)["bonuses"]:
			sum += int(Catalog.armour_set(set_id)["bonuses"][at].get("armor", 0))
		return sum
	assert_gt(total.call("warden"), total.call("blackiron"), "Greyhold comes after Blackiron")


func test_the_mirefen_maze_holds_no_endgame_blade() -> void:
	for chest: Dictionary in Interactables._data()["chests"]:
		if chest["id"] == "mire_maze":
			assert_ne(chest["loot"]["itemId"], "obsidian_blade")


## PIX-191: a loot curve worth chasing.
func _dice(values: Array) -> Callable:
	var sequence := values.duplicate()
	return func() -> float: return sequence.pop_front() if not sequence.is_empty() else 0.5


func _best(pool: Dictionary, stat := "") -> int:
	var best := 0
	for item_id: String in pool["gearIds"]:
		var item := Catalog.item(item_id)
		if stat == "" or item.get("scaling", "") == stat:
			best = maxi(best, int(item.get("damage", 0)))
	return best


## Each band of loot a step up from the last, the Kings' Vault's the top
## (PIX-257: it took the old mountain's floor pools and the Deep Hunt's gear).
func test_each_band_of_loot_is_a_step() -> void:
	var pools: Array = Bestiary._data()["dropPools"]
	for i in range(1, pools.size()):
		assert_gte(_best(pools[i]), _best(pools[i - 1]), "the band from %d is no step down" % pools[i]["floor"])
	assert_eq(int(pools[-1]["floor"]), int(Bestiary.region("vault")["dropFloor"]), "the top band is the Vault's")
	for stat: String in ["strength", "intelligence", "dexterity"]:
		assert_gt(_best(pools[-1], stat), _best(pools[0], stat), "a %s hero has better to find deeper" % stat)
	assert_has(pools[-1]["stackIds"], "dragon_scale", "Fafnyr's scales lie in the Vault")


func test_a_kill_rolls_the_band_of_its_level() -> void:
	# Drop, gear, pick the first item, common: the band decides.
	var first := Bestiary.roll_drop(1, "normal", _dice([0.0, 0.0, 0.0, 0.0]))
	assert_eq(first["gear"]["itemId"], Bestiary._data()["dropPools"][0]["gearIds"][0])
	var deep := Bestiary.roll_drop(17, "normal", _dice([0.0, 0.0, 0.0, 0.0]))
	assert_eq(deep["gear"]["itemId"], "obsidian_blade", "a level-17 foe rolls the Vault's band")


func test_a_boss_always_drops_gear() -> void:
	for roll in [0.0, 0.5, 0.99]:
		var drop := Bestiary.roll_drop(10, "boss", _dice([roll, roll, roll, roll, roll, roll]))
		assert_eq(drop["kind"], "gear", "whatever the dice (%s)" % roll)


## A mage's boss left great axe after great axe: every other time at least it is
## something the hero's class has a use for, in every band and for every class.
func test_a_boss_leaves_what_the_hero_can_use() -> void:
	for role_id: String in Catalog._data()["roles"]:
		for pool: Dictionary in Bestiary._data()["dropPools"]:
			var theirs := 0
			for i in 100:
				var thrown := func() -> float: return i / 100.0
				if Uniques.serves(Bestiary.roll_drop(int(pool["floor"]), "boss", thrown, 0, 0.0, role_id)["gear"]["itemId"], role_id):
					theirs += 1
			assert_gte(theirs, 50, "%s, the band from %d" % [role_id, pool["floor"]])
	assert_true(Uniques.serves("apprentice_staff", "mage") and Uniques.serves("leather_cap", "mage"))
	assert_false(Uniques.serves("steel_axe", "mage") or Uniques.serves("duelists_ring", "mage"))


func test_fine_and_epic_gear_carry_affixes_that_count() -> void:
	assert_false(InventoryState.create_gear("iron_sword").has("affixes"), "common gear is plain")
	var fine := InventoryState.create_gear("iron_sword", "fine", _dice([0.0, 0.0, 0.0]))
	assert_eq(fine["affixes"].size(), 1)
	var epic := InventoryState.create_gear("iron_sword", "epic", _dice([0.0, 0.1, 0.5, 0.9, 0.5]))
	assert_eq(epic["affixes"].size(), 2)
	assert_string_contains(InventoryState.gear_name(fine), "Fine Iron Sword of ")
	# PIX-543: French read « Cape de voyageur de qualité de célérité », two « de ».
	Text.apply("fr")
	var french := InventoryState.gear_name(fine)
	var french_epic := InventoryState.gear_name(epic)
	Text.apply("en")
	assert_string_starts_with(french, "Superbe épée de fer d", "the adjective first, the item's capital gone to it")
	assert_false(french.contains("de qualité"), french)
	assert_string_contains(french_epic, "Épée de fer épique d")
	var pack := InventoryState.new()
	pack.gear.append(fine)
	pack.equipped["weapon"] = fine["uid"]
	var stat: String = fine["affixes"].keys()[0]
	assert_eq(pack.granted_stat(stat), int(fine["affixes"][stat]), "worn, it grants its affix")
	assert_gt(Economy.gear_value(epic), Economy.gear_value(InventoryState.create_gear("iron_sword", "epic", _dice([0.0]))) - 1)


## « Superbe gants », « Bottes épique »: both adjectives take the plural of a
## French name whose first word has one, over the catalogue's every piece. A
## new piece in the plural adds its word here; one in -x (« Anneaux ») needs
## gear_name to read it first.
func test_a_french_pieces_adjective_agrees_in_number() -> void:
	const PLURAL := ["Gants", "Gantelets", "Mitaines", "Bottes", "Grèves", "Solerets", "Plates", "Cuissardes", "Cuirs"]
	Text.apply("fr")
	var wrong: Array[String] = []
	var pieces := 0
	for item_id: String in Catalog._data()["items"]:
		if Catalog.item(item_id)["category"] not in ["weapons", "apparel"]:
			continue
		pieces += 1
		# One of a kind goes by its bare name.
		if Catalog.is_unique(item_id):
			continue
		var first := Catalog.item_name(item_id).get_slice(" ", 0)
		var s := "s" if first in PLURAL else ""
		var fine := InventoryState.gear_name({"itemId": item_id, "rarity": "fine"})
		var epic := InventoryState.gear_name({"itemId": item_id, "rarity": "epic"})
		if not fine.begins_with("Superbe%s " % s) or not epic.ends_with(" épique%s" % s) or first.ends_with("x"):
			wrong.append("%s / %s" % [fine, epic])
	var gloves := InventoryState.gear_name({"itemId": "wool_gloves", "rarity": "fine"})
	Text.apply("en")
	assert_gt(pieces, 100)
	assert_eq(wrong, [] as Array[String])
	assert_eq(gloves, "Superbes gants de laine")
	assert_eq(InventoryState.gear_name({"itemId": "wool_gloves", "rarity": "fine"}), "Fine Wool Gloves", "English has nothing to agree")


## The Kings' Vault forges its kills' gear deeper floor by floor (PIX-257: the
## Deep Hunt's tiers, re-homed): nowhere else forges.
func test_the_vault_forges_deeper_floor_by_floor() -> void:
	var tiers: Array = range(1, 6).map(func(i: int) -> int: return Depths.forged("vault_%d" % i))
	assert_eq(tiers[0], 1, "the first floor forges")
	for i in range(1, tiers.size()):
		assert_gte(int(tiers[i]), int(tiers[i - 1]), "floor %d no shallower" % (i + 1))
	assert_eq(Depths.forged("vault_5"), 3)
	assert_eq(Depths.forged("seacave_grotto"), 0, "a region's floor forges nothing")
	var drop := Bestiary.roll_drop(15, "elite", _dice([0.0, 0.0, 0.0, 0.0]), Depths.forged("vault_3"))
	var gear: Dictionary = drop["gear"]
	assert_eq(int(gear["deep"]), 2)
	assert_string_starts_with(InventoryState.gear_name(gear), "Abyssal ")
	assert_gte(int(gear["bonus"]), 4, "two tiers of bonus")
	assert_false(gear["affixes"].is_empty())


func test_casters_and_archers_have_late_weapons_too() -> void:
	var best := {}
	for item_id: String in Catalog._data()["items"]:
		var item := Catalog.item(item_id)
		if item.has("damage"):
			var stat := String(item.get("scaling", "strength"))
			best[stat] = maxi(int(best.get(stat, 0)), int(item["damage"]))
	assert_gte(int(best["intelligence"]), 22)
	assert_gte(int(best["dexterity"]), 21)


## Dragonbane, in the glass hall's hoard (PIX-257: from the old floor 9's), is
## no step down from what the Reach's loot drops; the Obsidian Blade is the
## Kings' Vault's alone.
func test_dragonbanes_hoard_is_no_step_down() -> void:
	for pool: Dictionary in Bestiary._data()["dropPools"]:
		if int(pool["floor"]) < int(Bestiary.region("vault")["dropFloor"]):
			assert_lte(_best(pool, "strength"), int(Catalog.item("dragonbane")["damage"]), "the band from %d" % pool["floor"])
			assert_does_not_have(pool["gearIds"], "obsidian_blade", "the band from %d" % pool["floor"])
	var hoard: Array = Interactables._data()["chests"].filter(func(chest: Dictionary) -> bool: return chest["id"] == "glass_hoard")
	assert_eq(hoard[0]["loot"]["itemId"], "dragonbane")


func test_packs_mix_but_never_hide_a_stronger_kind() -> void:
	var mixed := false
	for spawn: Dictionary in Bestiary._data()["spawns"]:
		var map := MapData.load_by_id(spawn["mapId"])
		var region := map.region_at(Vector2i(spawn["x"], spawn["y"]))
		var leader := Bestiary.pack_species(spawn, region, 0, Vector2i(spawn["x"], spawn["y"]))
		assert_eq(leader, Bestiary.species_of(spawn, region), "the spawn's kind leads")
		for i in range(1, 3):
			var kind := Bestiary.pack_species(spawn, region, i, Vector2i(spawn["x"] + i, spawn["y"]))
			assert_lte(int(Bestiary.monster(kind)["level"]), int(Bestiary.monster(leader)["level"]), "%s's pack: never stronger than its leader (PIX-203)" % spawn["id"])
			mixed = mixed or kind != leader
	assert_true(mixed, "some packs mix their region's kinds")


## PIX-203: the first quest's slimes are where it says, all three.
func test_the_first_fields_hold_what_the_first_quest_asks() -> void:
	var forest := MapData.load_by_id("overworld")
	for spawn: Dictionary in Bestiary.spawns_on("overworld"):
		var region_id := forest.region_at(Vector2i(spawn["x"], spawn["y"]))
		if spawn["id"] == "forest_1":
			for i in 3:
				assert_eq(Bestiary.pack_species(spawn, region_id, i, Vector2i(spawn["x"], spawn["y"])), "slime", "forest_1 is slimes")
		if spawn["id"] in ["ash_1", "ash_2", "ash_3"]:
			for i in 3:
				assert_ne(Bestiary.pack_species(spawn, region_id, i, Vector2i(spawn["x"], spawn["y"])), "wyvern", "%s by the road hides no wyvern" % spawn["id"])
	assert_false("floor" in Quests.where(Quests.by_id("slime_trouble")), "no floor: the old mountain's left play (PIX-257)")
