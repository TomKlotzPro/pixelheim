extends GutTest
## The counter's rules (PIX-336): what's junk, how many of a stack go, the
## buyback shelf at the price a sale fetched, the numbers a piece is set
## against what's worn by, and the owner's and the trophy's prices, as
## they were.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.world.map_id = "town_shop"


## A piece put on, as the pack's E does.
func _wear(item_id: String) -> Dictionary:
	var piece := InventoryState.create_gear(item_id)
	state.pack.gear.append(piece)
	state.upkeep.equip(piece["uid"])
	return piece


func _carry(item_id: String) -> Dictionary:
	var piece := InventoryState.create_gear(item_id)
	state.pack.gear.append(piece)
	return piece


# ---- junk ------------------------------------------------------------------------

func test_cheap_materials_past_three_crafts_are_junk() -> void:
	# The most a recipe takes of herbs is 2: six are kept.
	assert_eq(Trade.junk_count("forest_herb", 10), 4)
	assert_eq(Trade.junk_count("forest_herb", 6), 0, "three crafts' worth stays")
	assert_eq(Trade.junk_count("old_boot", 2), 2, "nothing needs an old boot: all of it")
	assert_eq(Trade.junk_count("wolf_pelt", 30), 0, "worth more than junk")
	assert_eq(Trade.junk_count("gem", 9), 0, "a trophy for the shelf")
	assert_eq(Trade.junk_count("letter_wenna", 1), 0, "a quest's")
	assert_eq(Trade.junk_count("potion_hp", 40), 0, "only materials")


func test_gear_worse_than_whats_worn_is_junk() -> void:
	_wear("iron_sword")
	var rusty: Dictionary = state.pack.gear[0]
	assert_false(state.pack.is_equipped(rusty["uid"]), "the starter's sword came off")
	assert_true(state.trade.junk_piece(rusty), "4 damage under 8")
	var fine := _carry("rusty_sword")
	fine["affixes"] = {"strength": 2}
	assert_false(state.trade.junk_piece(fine), "less damage, but a stat up: a choice, not junk")
	assert_false(state.trade.junk_piece(_carry("iron_sword")), "as good is not worse")
	assert_false(state.trade.junk_piece(_carry("leather_cap")), "nothing worn there: better than nothing")
	var worn: Dictionary = HeroRules.weapon(state.pack)
	assert_false(state.trade.junk_piece(worn), "never what's worn")
	_wear("scaled_greaves")
	assert_true(state.trade.junk_piece(_carry("worn_boots")), "armour 1 under 5")
	assert_false(state.trade.junk_piece(_carry("oilskin_boots")), "never a set's piece: it may make a set")


func test_a_ring_is_junk_only_under_both_worn() -> void:
	_wear("garnet_ring")
	var grit := _carry("band_of_grit")
	assert_false(state.trade.junk_piece(grit), "a finger is free")
	_wear("drowned_signet")
	assert_true(state.trade.junk_piece(grit), "under the garnet and the signet both")
	# Both fingers full, a ring goes on the first: the garnet comes off.
	_wear("ring_of_clarity")
	assert_false(state.trade.junk_piece(grit), "+1 STR against the clarity ring's none: not worse than both")


func test_a_weapon_is_junk_only_against_one_that_scales_with_the_same_stat() -> void:
	# PIX-374: a mage's staff went as junk, set against a worn great axe.
	_wear("iron_sword")
	assert_false(state.trade.junk_piece(_carry("apprentice_staff")), "7 damage under 8, but INT against STR: not junk")
	assert_true(state.trade.junk_piece(_carry("rusty_sword")), "a plainly worse sword still is")


func test_a_piece_no_better_than_whats_worn_is_spare() -> void:
	# Its card says where it is worth something: wider than junk.
	_wear("iron_sword")
	var rusty: Dictionary = state.pack.gear[0]
	assert_true(state.trade.spare(rusty), "worse")
	assert_true(state.trade.spare(_carry("iron_sword")), "as good, and worn already")
	assert_false(state.trade.spare(HeroRules.weapon(state.pack)), "never what's worn")
	assert_false(state.trade.spare(_carry("leather_cap")), "nothing worn there: one to put on")
	_wear("scaled_greaves")
	assert_true(state.trade.spare(_carry("worn_boots")))
	assert_false(state.trade.spare(_carry("oilskin_boots")), "a set's piece may make a set")
	var quirky := _carry("rusty_sword")
	quirky["quirk"] = Economy.quirks()["all"].keys()[0]
	assert_false(state.trade.spare(quirky), "a quirk is a reason to keep it")
	state.progression.prologue = Prologue.GATE
	assert_false(state.trade.spare(rusty), "the prologue has no time for shops")


func test_the_frostweave_mages_lot_keeps_her_staff_and_wand() -> void:
	# PIX-374: at Hilda's her Fine Frost Staff +3 and Stormglass Wand went for 1382g.
	state.apply(SaveCodec.parse_any(FileAccess.get_file_as_string("res://test/fixtures/frostweave_mage.json")))
	state.world.map_id = "town_smith"
	assert_eq(state.trade.junk()["gear"], [], "INT pieces against a STR great axe, a deep shield: none of it junk")


func test_nothing_gold_the_deep_or_a_named_foe_put_in_is_junk() -> void:
	var worn := _wear("iron_sword")
	worn["affixes"] = {"endurance": 3}
	var forged := _carry("rusty_sword")
	state.world.map_id = "town_smith"
	state.pack.gold = 1000
	assert_true(state.trade.upgrade_gear(forged["uid"]))
	assert_false(state.trade.junk_piece(forged), "+1 at Hilda's, still under 8: gold went into it")
	var quenched := _carry("rusty_sword")
	quenched["quenched"] = {"endurance": 1}
	assert_false(state.trade.junk_piece(quenched), "quenched")
	var deep := _carry("rusty_sword")
	deep["deep"] = 1
	assert_false(state.trade.junk_piece(deep), "deep-forged")
	var plain := _carry("rusty_sword")
	assert_true(state.trade.junk_piece(plain), "the same sword, nothing put in")
	var helm := _wear("iron_helm")
	helm["affixes"] = {"dexterity": 1}
	assert_false(state.trade.junk_piece(_carry("greymaw_hood")), "the Greymaw's own hood: a prize, under armour 4 and +1 DEX or not")
	assert_true(state.trade.junk_piece(_carry("leather_cap")), "a cap under the helm is")


func test_a_stacks_tag_says_how_many_of_it_go() -> void:
	# PIX-374: "junk" stood on all ten herbs when the lot sells four.
	assert_eq(SellTab.junk_tag(4, 10), "4 junk")
	assert_eq(SellTab.junk_tag(2, 2), "junk", "all of it")
	assert_eq(SellTab.junk_tag(0, 10), "")
	Text.apply("fr")
	assert_eq(SellTab.junk_tag(4, 10), "4 en trop")
	Text.apply("en")


func test_sell_all_junk_sells_the_lot_for_its_sum() -> void:
	state.pack.items = {"forest_herb": 10, "old_boot": 2, "wolf_pelt": 3, "potion_hp": 2}
	_wear("iron_sword")
	var lot: Dictionary = state.trade.junk()
	assert_eq(lot["items"], {"forest_herb": 4, "old_boot": 2})
	assert_eq(lot["gear"].size(), 1, "the rusty sword")
	var sum: int = 4 * state.trade.item_pays("forest_herb") + 2 * state.trade.item_pays("old_boot") + state.trade.gear_pays(state.pack.gear[0])
	assert_eq(lot["gold"], sum)
	state.pack.gold = 0
	assert_eq(state.trade.sell_junk(), sum)
	assert_eq(state.pack.gold, sum)
	assert_eq(state.pack.items, {"forest_herb": 6, "wolf_pelt": 3, "potion_hp": 2}, "the rest stays")
	assert_true(state.trade.junk()["items"].is_empty() and state.trade.junk()["gear"].is_empty(), "no junk left")


# ---- a stack, how many ----------------------------------------------------------

func test_a_stack_sells_as_many_as_asked() -> void:
	assert_eq(Trade.stack_amount(0, 10), 1, "one at least")
	assert_eq(Trade.stack_amount(4, 10), 4)
	assert_eq(Trade.stack_amount(99, 10), 10, "never more than carried")
	assert_eq(Trade.stack_amount(3, 0), 1, "a stack gone asks for one")
	state.pack.items = {"wolf_pelt": 10}
	state.pack.gold = 0
	var each: int = state.trade.item_pays("wolf_pelt")
	assert_eq(state.trade.sell_item("wolf_pelt", Trade.stack_amount(4, 10)), 4 * each)
	assert_eq(state.pack.items["wolf_pelt"], 6)


# ---- buyback -----------------------------------------------------------------------

func test_buyback_pays_what_the_sale_fetched() -> void:
	state.pack.items = {"wolf_pelt": 5}
	state.pack.gold = 0
	var each: int = state.trade.item_pays("wolf_pelt")
	assert_eq(state.trade.sell_item("wolf_pelt", 3), 3 * each)
	assert_eq(state.trade.sold_here.size(), 1)
	assert_eq(state.trade.sold_here[0], {"item_id": "wolf_pelt", "count": 3, "each": each})
	state.trade.sell_item("wolf_pelt", 1)
	assert_eq(state.trade.sold_here.size(), 1, "the same at the same price shelves together")
	assert_eq(state.trade.sold_here[0]["count"], 4)
	# Prices move (a gem on the shelf): the shelf keeps what it fetched.
	state.settlement.house["trophies"] = ["gem"]
	assert_gt(state.trade.item_pays("wolf_pelt"), each)
	assert_eq(state.pack.gold, 4 * each)
	assert_true(state.trade.buy_back(0))
	assert_eq(state.pack.gold, 0, "bought back for exactly what it fetched")
	assert_eq(state.pack.items["wolf_pelt"], 5)
	assert_true(state.trade.sold_here.is_empty())


func test_buyback_returns_the_very_piece_and_needs_the_gold() -> void:
	_wear("iron_sword")
	var rusty: Dictionary = state.pack.gear[0]
	rusty["bonus"] = 2
	state.pack.gold = 0
	var got: int = state.trade.sell_gear(rusty["uid"])
	assert_true(state.pack.gear_by_uid(rusty["uid"]).is_empty())
	state.pack.gold = got - 1
	assert_false(state.trade.buy_back(0), "a coin short")
	assert_false(state.trade.buy_back(3), "nothing on that shelf")
	state.pack.gold = got
	assert_true(state.trade.buy_back(0))
	assert_eq(state.pack.gear_by_uid(rusty["uid"])["bonus"], 2, "the same piece, its +2 kept")
	assert_eq(state.pack.gold, 0)


func test_a_piece_just_bought_goes_back_for_what_it_cost() -> void:
	state.world.map_id = "town_smith"
	state.pack.gold = 1000
	assert_true(state.trade.buy_item("iron_sword"))
	var bought: Dictionary = state.pack.gear[-1]
	assert_gt(state.trade.sell_gear(bought["uid"]), 0)
	assert_eq(state.pack.gold, 1000, "nothing lost")
	assert_lt(state.trade.gear_pays(InventoryState.create_gear("iron_sword")), state.trade.price_of("iron_sword"), "any other at the shop's rate")


## Two players who read with E, E, E bought swords and bows of no use to them.
func test_a_second_or_a_worse_piece_is_asked_about() -> void:
	var kept := [GameState.trade.stall_shop, GameState.pack.gold, GameState.pack.gear.duplicate(), GameState.pack.equipped.duplicate()]
	GameState.trade.stall_shop = Economy.shop_at("town_smith")
	GameState.pack.gold = 1000
	var helm := InventoryState.create_gear("iron_helm")
	var sword := InventoryState.create_gear("iron_sword")
	GameState.pack.gear.assign([InventoryState.create_gear("hunting_bow"), helm, sword])
	GameState.pack.equipped = {"weapon": sword["uid"], "helmet": helm["uid"]}
	var counter: ShopScreen = ShopScreen.new()
	counter.start_tab = "Forge"
	add_child(counter)
	await wait_process_frames(2)
	assert_eq(counter.rows.map(func(row: Dictionary) -> String: return row["icon"]), ["iron_helm", "iron_sword", "hunting_bow"], "what's worn is worked on first")
	counter.switch(0)
	for asked: String in ["rusty_sword", "hunting_bow"]:
		counter._select(counter.rows.find_custom(func(row: Dictionary) -> bool: return row["key"] == "ware:" + asked))
		var gold := GameState.pack.gold
		counter._act()
		assert_eq(GameState.pack.gold, gold, "%s: asked first" % asked)
		assert_string_contains(counter.status.text, "Do it again")
		counter._act()
		assert_lt(GameState.pack.gold, gold, "the same again buys it")
	counter.close()
	await wait_process_frames(2)
	assert_true(GameState.trade.bought_here.is_empty(), "this visit's alone")
	GameState.trade.stall_shop = kept[0]
	GameState.pack.gold = kept[1]
	GameState.pack.gear.assign(kept[2])
	GameState.pack.equipped = kept[3]
	get_tree().paused = false


func test_leaving_the_counter_empties_the_shelf() -> void:
	var kept_stall: String = GameState.trade.stall_shop
	GameState.trade.stall_shop = Economy.shop_at("town_shop")
	var counter: Screen = ShopScreen.new()
	add_child(counter)
	await wait_process_frames(2)
	GameState.trade.sold_here.append({"item_id": "wolf_pelt", "count": 1, "each": 20})
	counter.close()
	await wait_process_frames(2)
	assert_true(GameState.trade.sold_here.is_empty(), "this visit's sales only")
	GameState.trade.stall_shop = kept_stall
	get_tree().paused = false


## PIX-614: a deed's card said the business's name twice, its title and its
## first line (a large line of it with Large reading text).
func test_a_deeds_card_names_the_business_once() -> void:
	var kept := [GameState.trade.stall_shop, GameState.world.map_id]
	GameState.trade.stall_shop = Economy.shop_at("town_alchemist")
	var counter: ShopScreen = ShopScreen.new()
	add_child(counter)
	await wait_process_frames(2)
	# In her shop (after it opens: no world here to hint at deeds).
	GameState.world.map_id = "town_alchemist"
	var deeds := counter.counters["Buy"].rows().filter(func(row: Dictionary) -> bool: return String(row["key"]).begins_with("deed:"))
	assert_eq(deeds.size(), 1, "Vex's deed for sale")
	assert_eq(deeds[0]["label"], "Deed: Vex's Workshop", "the title names it")
	assert_false("Vex's Workshop" in String(deeds[0]["words"]), "and the card no more")
	counter.close()
	await wait_process_frames(2)
	GameState.trade.stall_shop = kept[0]
	GameState.world.map_id = kept[1]
	get_tree().paused = false


## Asked for what the purse can't pay, a keeper said « Not possible right now »:
## a refusal that says nothing, beside the gold missing on the card.
func test_a_keeper_says_the_gold_is_short() -> void:
	var kept := [GameState.trade.stall_shop, GameState.pack.gold]
	GameState.trade.stall_shop = Economy.shop_at("town_shop")
	GameState.pack.gold = 0
	var counter: ShopScreen = ShopScreen.new()
	add_child(counter)
	await wait_process_frames(2)
	counter.selected = 0
	counter._act()
	assert_eq(counter.status.text, "Not enough gold.")
	counter.close()
	await wait_process_frames(2)
	GameState.trade.stall_shop = kept[0]
	GameState.pack.gold = kept[1]
	get_tree().paused = false


# ---- what's worn, compared ---------------------------------------------------------

func test_the_numbers_go_up_and_down_against_whats_worn() -> void:
	var rusty: Dictionary = HeroRules.weapon(state.pack)
	assert_eq(rusty["itemId"], "rusty_sword")
	var iron := InventoryState.create_gear("iron_sword")
	assert_eq(Trade.compare(iron, rusty), {"damage": 4}, "8 against 4: up 4")
	assert_eq(Trade.compare(rusty, iron), {"damage": -4})
	var fine := InventoryState.create_gear("iron_sword")
	fine["bonus"] = 1
	fine["affixes"] = {"dexterity": 2}
	assert_eq(Trade.compare(fine, rusty), {"damage": 5, "dexterity": 2}, "the forge's +1 and an affix count")
	assert_eq(Trade.compare(InventoryState.create_gear("garnet_ring"), InventoryState.create_gear("band_of_grit")), {"strength": 1})
	assert_eq(Trade.compare(InventoryState.create_gear("leather_cap"), {}), {"armor": 2}, "nothing worn: all up")
	assert_true(Trade.worse(rusty, iron))
	assert_false(Trade.worse(iron, rusty))
	assert_false(Trade.worse(rusty, rusty), "the same is not worse")
	assert_false(Trade.worse(rusty, {}), "never worse than nothing")


## Hilda's Hunting Bow told a warrior "Damage 4 -> 6" in green, and worn it
## took their Attack from 13 to 11: the stat a weapon scales with counts.
func test_a_weapon_is_told_by_the_attack_it_makes() -> void:
	GameState.hero.stats["strength"] = 9
	GameState.hero.stats["dexterity"] = 5
	var kept := [GameState.pack.gear.duplicate(), GameState.pack.equipped.duplicate()]
	var sword := InventoryState.create_gear("rusty_sword")
	GameState.pack.gear.assign([sword])
	GameState.pack.equipped = {"weapon": sword["uid"]}
	var ware := {"itemId": "hunting_bow", "rarity": "common", "bonus": 0}
	assert_eq(GoodsPage.changes(ware, sword)[0], {"label": "Attack", "now": "13", "then": "11", "better": false})
	assert_eq(GameState.pack.equipped, {"weapon": sword["uid"]}, "tried on, not worn")
	GameState.pack.gear.append(InventoryState.create_gear("hunting_bow"))
	GameState.upkeep.equip(GameState.pack.gear[1]["uid"])
	assert_eq(HeroRules.attack(GameState.hero, GameState.pack), 11, "as the Stats page says once it is")
	GameState.pack.gear.assign(kept[0])
	GameState.pack.equipped = kept[1]


## The pack's word for a piece at a glance.
func test_the_pack_says_better_worse_or_mixed() -> void:
	_wear("iron_sword")
	assert_eq(state.trade.verdict(HeroRules.weapon(state.pack)), "", "worn: nothing to say")
	assert_eq(state.trade.verdict(_carry("rusty_sword")), "worse")
	assert_eq(state.trade.verdict(_carry("iron_sword")), "same")
	var fine := _carry("iron_sword")
	fine["affixes"] = {"strength": 1}
	assert_eq(state.trade.verdict(fine), "better")
	var trade_off := _carry("rusty_sword")
	trade_off["affixes"] = {"strength": 1}
	assert_eq(state.trade.verdict(trade_off), "mixed", "a stat up, damage down")
	HeroRules.weapon(state.pack)["bonus"] = 1
	fine["affixes"] = {"strength": 2}
	assert_eq(state.trade.verdict(fine), "better", "a point of damage under, and more Attack for its strength")
	var staff := _carry("apprentice_staff")
	staff["bonus"] = 20
	assert_eq(state.trade.verdict(staff), "mixed", "it scales with another stat: no plain upgrade")
	var bow := _carry("hunting_bow")
	bow["affixes"] = {"dexterity": 1}
	assert_eq(state.trade.verdict(bow), "worse", "less Attack, and a point of a stat no use to the hero")
	assert_eq(state.trade.verdict(_carry("leather_cap")), "better", "an empty slot")
	assert_eq(state.trade.verdict({"itemId": "bread", "uid": "x"}), "", "nothing wears it")


func test_a_piece_is_set_against_what_wearing_it_takes_off() -> void:
	assert_eq(state.trade.worn_against("iron_sword"), HeroRules.weapon(state.pack))
	assert_true(state.trade.worn_against("leather_cap").is_empty(), "a bare head")
	var first := _wear("garnet_ring")
	assert_true(state.trade.worn_against("band_of_grit").is_empty(), "a finger is free")
	_wear("ring_of_clarity")
	assert_eq(state.trade.worn_against("band_of_grit"), first, "both full: the first ring comes off, as equip does")


func test_a_piece_bought_and_better_waits_to_be_put_on() -> void:
	assert_true(state.trade.waiting("leather_cap").is_empty(), "none in the pack")
	var cap := _carry("leather_cap")
	assert_eq(state.trade.waiting("leather_cap"), cap, "a bare head: E puts it on")
	state.upkeep.equip(cap["uid"])
	assert_true(state.trade.waiting("leather_cap").is_empty(), "worn, it is for sale again")
	_wear("iron_sword")
	_carry("rusty_sword")
	assert_true(state.trade.waiting("rusty_sword").is_empty(), "worse than what's worn: never asked for")


# ---- prices, unchanged -------------------------------------------------------------

func test_the_owner_still_pays_a_tenth_less() -> void:
	var full: int = state.trade.price_of("bread")
	assert_eq(full, Economy.buy_price("bread"))
	state.pack.gold = 100000
	state.holdings.buy_property("town_shop")
	assert_eq(state.trade.price_of("cheese_wheel"), roundi(Economy.buy_price("cheese_wheel") * 0.9))


func test_the_trophy_still_sweetens_every_sale_by_a_tenth() -> void:
	var base := Economy.sell_price_at("odo", "wolf_pelt", state.town_tier())
	assert_eq(state.trade.item_pays("wolf_pelt"), base)
	var rusty: Dictionary = HeroRules.weapon(state.pack)
	var gear_base := Economy.gear_sell_price_at("odo", rusty, state.town_tier())
	state.settlement.house["trophies"] = ["gem"]
	assert_eq(state.trade.item_pays("wolf_pelt"), floori(base * 1.1))
	assert_eq(state.trade.gear_pays(rusty), floori(gear_base * 1.1))


## PIX-543: the Forge's card said "Temper +1" and not what the +1 made of the
## piece. It says the number after, as the Stats sheet's "With a point:".
func test_the_forge_says_what_a_tempering_makes() -> void:
	var forge := ForgeTab.new(null)
	var sword := {"itemId": "iron_sword", "bonus": 2, "rarity": "common"}
	var after := int(Catalog.item("iron_sword")["damage"]) + 3
	assert_eq(forge.card({"cost": 10}, Catalog.item("iron_sword"), sword)["numbers"], [{"label": "Damage", "now": str(after - 1), "then": str(after), "better": true}])
	assert_eq(forge.card({"cost": 10}, Catalog.item("bread"), {"itemId": "bread", "bonus": 0})["numbers"], [], "nothing for what the forge raises no number of")


## What the Menu's book counts: a find for an empty place, once a place, until
## it's worn; never against a set's piece.
func test_what_would_serve_better_waits_to_be_worn() -> void:
	state.pack.gear.clear()
	state.pack.equipped.clear()
	_wear("iron_sword")
	assert_eq(state.trade.better_waiting(), [] as Array[String])
	_carry("rusty_sword")
	var cap := _carry("leather_cap")
	_carry("leather_cap")
	assert_eq(state.trade.better_waiting(), [cap["uid"]] as Array[String], "one a place, and no worse sword")
	state.upkeep.equip(cap["uid"])
	assert_eq(state.trade.better_waiting(), [] as Array[String], "the second is the same")
