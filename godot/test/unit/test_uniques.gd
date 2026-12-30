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
	assert_eq(state.trade.reforge_gear(cap["uid"]), "", "nothing was rolled on it: nothing to roll again")


func test_the_card_says_who_a_weapon_is_for() -> void:
	assert_eq(Uniques.suits("greymaw_hood"), "Suits anyone.")
	assert_eq(Uniques.suits("supper_sword"), "Suits: Warrior, Paladin.")
	assert_eq(Uniques.suits("quitters_staff"), "Suits: Mage, Cleric, Necromancer.")
	assert_eq(Uniques.suits("thursday_billhook"), "Suits: Rogue, Ranger.")
