extends GutTest
## The growing house, ported from src/game/economy/house.ts, its tests and the
## web's house interactions (BUY_HOUSE, storage, workbench, trophies, nook,
## bed), and the improvements Odo sells in place of the furniture (PIX-628).

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())


func _own_house(gold := 0) -> void:
	state.settlement.house["owned"] = true
	state.pack.gold = gold


func test_the_shut_door_sells_the_deed_or_names_the_price() -> void:
	assert_eq(state.household.buy_house(), "For sale: this house. The deed costs 1,500 gold.")
	state.pack.gold = 2000
	assert_eq(state.household.buy_house(), "The deed is yours. Welcome home.")
	assert_true(state.household.owns_house())
	assert_eq(state.pack.gold, 500)
	assert_eq(state.household.buy_house(), "", "once")


func test_odo_sells_the_bigger_deeds_in_order_and_gated_on_gold() -> void:
	assert_eq(Town.next_house_tier(false, 1), {}, "no house, no bigger deed")
	_own_house(20000)
	state.world.map_id = "town_smith"
	assert_eq(state.household.buy_house_upgrade(), "", "only Odo sells deeds")
	state.world.map_id = "town_shop"
	assert_string_contains(state.household.buy_house_upgrade(), "Cottage")
	assert_eq(int(state.settlement.house["tier"]), 2)
	assert_string_contains(state.household.buy_house_upgrade(), "Manor")
	assert_eq(state.pack.gold, 20000 - 5000 - 12000)
	assert_eq(state.reveals, ["house:2", "house:3"], "each seen from the street, walking out")


func test_the_castle_is_for_the_boss_of_pixelheim() -> void:
	_own_house(30000)
	state.world.map_id = "town_shop"
	state.settlement.house["tier"] = 3
	state.settlement.town_tier = 3
	assert_string_contains(state.household.deed_refusal(), "the boss of Pixelheim")
	assert_eq(state.household.buy_house_upgrade(), "", "a town's head of the council isn't its boss")
	state.settlement.town_tier = 4
	assert_eq(state.household.deed_refusal(), "")
	assert_string_contains(state.household.buy_house_upgrade(), "Castle")
	assert_eq([int(state.settlement.house["tier"]), state.pack.gold, state.reveals], [4, 0, ["house:4"]])
	assert_eq(state.household.buy_house_upgrade(), "", "the Castle is the top")


func test_each_tier_has_its_own_interior() -> void:
	var sizes := [1, 2, 3, 4].map(func(tier: int) -> Vector2i: return MapData.load_tiered("town_house", [], tier).size)
	assert_eq(sizes[0], Vector2i(15, 12), "a cottage, small and homely (PIX-402)")
	assert_eq(sizes[1], Vector2i(26, 12))
	assert_eq(sizes[2], Vector2i(30, 12))
	assert_eq(sizes[3], Vector2i(39, 22), "a hall, and one lives in the rooms off it")
	assert_true(MapData.load_tiered("town_house", [], 3).grid.values().has("cauldron"))
	for tier in [1, 2, 3]:
		assert_eq(MapData.load_tiered("town_house", [], tier).grid.values().count("bed"), 1, "one bed, one hero (PIX-628)")
	var castle: Array[MapData] = [MapData.load_tiered("town_house", [], Crowning.CASTLE)]
	castle.append_array(RoomArt.WINGS.map(MapData.load_by_id))
	for fixture: String in ["bed", "barrel", "cauldron"]:
		assert_eq(castle.filter(func(room: MapData) -> bool: return room.grid.values().has(fixture)).size(), 1, "one %s in the whole castle" % fixture)


## "Put it all away" takes materials and odd things, and leaves the hero what
## they drink, eat, light their way with or owe somebody.
func test_put_it_all_away_leaves_what_the_hero_still_needs() -> void:
	_own_house()
	state.pack.items = {"wolf_pelt": 4, "gem": 1, "potion_hp": 3, "bread": 2, "tin_lantern": 1, "letter_hale": 1}
	assert_eq(state.household.to_put_away(), ["wolf_pelt", "gem"])
	assert_eq(state.household.put_away(), 5)
	assert_eq(state.settlement.house["storage"], {"wolf_pelt": 4, "gem": 1})
	assert_eq(state.pack.items, {"potion_hp": 3, "bread": 2, "tin_lantern": 1, "letter_hale": 1})
	assert_eq(state.household.put_away(), 0, "nothing left to put away")


## Asked for one drawer alone (Tom), all of that one goes, in either direction,
## and nothing of the others.
func test_one_category_goes_in_and_comes_back_by_itself() -> void:
	_own_house()
	state.pack.items = {"wolf_pelt": 4, "potion_hp": 3, "bread": 2, "tin_lantern": 1}
	assert_eq(state.household.to_put_away("potions"), ["potion_hp"])
	assert_eq(state.household.put_away("potions"), 3)
	assert_eq(state.household.put_away("food"), 2)
	assert_eq(state.pack.items, {"wolf_pelt": 4, "tin_lantern": 1})
	assert_eq(state.household.take_it_all("food"), 2)
	assert_eq(state.settlement.house["storage"], {"potion_hp": 3})
	assert_eq(state.household.take_it_all(), 3, "and the rest of it at once")
	for id: String in ["iron_sword", "steel_shield"]:
		state.pack.gear.append(InventoryState.create_gear(id, "epic"))
	assert_eq(state.household.put_gear_away("weapons"), 1)
	assert_eq(state.household.put_gear_away("apparel"), 1)
	assert_eq(state.household.take_all_gear("weapons"), 1)
	assert_eq(state.household.stored_gear().map(func(piece: Dictionary) -> String: return piece["itemId"]), ["steel_shield"])


## What a quest asks for stays in the pack until it is handed over.
func test_put_it_all_away_keeps_a_promise() -> void:
	_own_house()
	var asks := Quests.all().filter(func(quest: Dictionary) -> bool:
		var wants: Dictionary = quest["objective"]
		return wants["kind"] == "deliver" and Catalog.item(wants["itemId"])["category"] == "misc")
	assert_gt(asks.size(), 0)
	var wants: Dictionary = asks[0]["objective"]
	state.pack.items = {wants["itemId"]: int(wants["count"])}
	assert_eq(state.household.to_put_away(), [wants["itemId"]], "nobody waits for it")
	state.progression.quests[asks[0]["id"]] = {"progress": 0, "done": false}
	assert_eq(state.household.to_put_away(), [], "promised to %s" % asks[0]["name"])


## What a quest gives has the pack's own tab and weighs nothing (v0.526), so
## what a hero had put in the barrel to walk lighter is back with them.
func test_a_quests_things_weigh_nothing_and_leave_the_barrel() -> void:
	_own_house()
	state.settlement.house["storage"] = {"marens_promise": 1, "wolf_pelt": 2}
	var carried: int = state.pack.carried_weight()
	state.apply(SaveCodec.normalize(SaveCodec.reread(state.to_dict())))
	assert_eq(state.settlement.house["storage"], {"wolf_pelt": 2})
	assert_eq(int(state.pack.items["marens_promise"]), 1)
	assert_eq(state.pack.carried_weight(), carried)
	for id: String in Catalog._data()["items"]:
		var item := Catalog.item(id)
		if item.get("quest", false):
			assert_eq(int(item["weight"]), 0, "%s weighs nothing" % id)
			assert_true(item["category"] in ["quest", "apparel"], "%s is under Quest, or worn" % id)


func test_storage_moves_stacks_between_pack_and_home() -> void:
	assert_false(state.household.store_item("potion_hp"), "no house, no barrel")
	_own_house()
	assert_true(state.household.store_item("potion_hp", 5))
	assert_false(state.pack.items.has("potion_hp"), "only what you carry: both potions")
	assert_eq(state.settlement.house["storage"], {"potion_hp": 2})
	assert_true(state.household.take_item("potion_hp"))
	assert_eq(state.pack.items["potion_hp"], 1)
	assert_eq(state.settlement.house["storage"], {"potion_hp": 1})


## Every bench in the country has the use of what is put away at home (Tom: "I find that
## simpler").
func test_what_is_put_away_serves_every_bench() -> void:
	state.new_game("Robin", "warrior")
	state.world.map_id = "town_alchemist"
	state.roll = func() -> float: return 0.99
	state.pack.items.clear()
	state.pack.add_item("forest_herb")
	state.settlement.house["storage"] = {"forest_herb": 2, "marsh_reed": 1, "wolf_pelt": 2}
	assert_eq(int(state.household.stock()["forest_herb"]), 1, "no house of theirs, no barrel")
	assert_false(state.trade.craft("brew_potion_hp", Afternoons.GOOD).get("made", false))
	_own_house()
	assert_eq(int(state.household.stock()["forest_herb"]), 3)
	assert_true(state.trade.craft("brew_potion_hp", Afternoons.GOOD)["made"], "the reed was at home")
	assert_false(state.pack.items.has("forest_herb"), "the pack's own goes first")
	assert_eq(state.settlement.house["storage"], {"forest_herb": 2, "wolf_pelt": 2}, "then the barrel's")
	state.pack.add_item("wolf_pelt")
	state.household.use_up("wolf_pelt", 2)
	assert_false(state.pack.items.has("wolf_pelt"))
	assert_eq(int(state.settlement.house["storage"]["wolf_pelt"]), 1, "one of each")


func test_trophies_buff_while_displayed_and_give_it_back() -> void:
	_own_house()
	var defense: int = state.hero.stats["defense"]
	var strength: int = state.hero.stats["strength"]
	state.pack.items["lich_crown"] = 1
	assert_true(state.household.display_trophy("lich_crown"))
	assert_eq(state.hero.stats["defense"], defense + 2)
	assert_eq(state.hero.stats["strength"], strength + 2)
	assert_false(state.pack.items.has("lich_crown"))
	assert_false(state.household.display_trophy("lich_crown"), "one of each on the shelf")
	assert_true(state.household.take_trophy("lich_crown"))
	assert_eq(state.hero.stats["defense"], defense)
	assert_eq(state.hero.stats["strength"], strength)
	state.pack.items["bread"] = 1
	assert_false(state.household.display_trophy("bread"), "bread is not a trophy")


func test_the_nook_distills_two_brews_into_a_better_one() -> void:
	state.pack.items = {"potion_hp": 3}
	assert_eq(state.household.combine_potions("potion_hp"), "The nook bubbles: 2\u00a0×\u00a0Health Potion became Greater Health Potion.")
	assert_eq(state.pack.items, {"potion_hp": 1, "greater_potion": 1})
	assert_eq(state.household.combine_potions("potion_hp"), "", "it takes two")


func test_fixtures_answer_to_e() -> void:
	_own_house(1000)
	state.world.map_id = "town_house"
	state.hero.hp = 1
	state.world.steps = 0.8 * DayNight.DAY_CYCLE_STEPS
	state.settlement.house["rolls"] = 0
	var slept: Dictionary = state.household.house_interact(Vector2i.ZERO, "bed")
	assert_string_starts_with(slept["text"], "You sleep in your own bed till dawn. ")
	assert_string_ends_with(slept["text"], "+10% XP for your next 30 fights.")
	assert_true(slept["slept"])
	assert_eq(state.world.steps, float(DayNight.DAY_CYCLE_STEPS), "till the next morning (PIX-246)")
	assert_eq(state.hero.hp, state.hero.stats["maxHp"])
	assert_eq(state.household.house_interact(Vector2i.ZERO, "barrel"), {"panel": "storage"})
	assert_eq(state.household.house_interact(Vector2i.ZERO, "trophy_shelf"), {"panel": "trophies"})
	assert_eq(state.household.house_interact(Vector2i.ZERO, "cauldron"), {"panel": "nook"})
	assert_string_contains(state.household.house_interact(Vector2i.ZERO, "garden")["text"], "0/6")
	# The E cap stands over every tile of the house that answers, and only
	# those (PIX-689: the trophy shelf answered with no cap).
	var tiles := {}
	for tier in [1, 2, 3]:
		for tile: String in MapData.load_tiered("town_house", [], tier).grid.values():
			tiles[tile] = true
	for tile: String in tiles:
		if tile != "bed":
			assert_eq(not state.household.house_interact(Vector2i.ZERO, tile).is_empty(), tile in Household.FIXTURES, tile)
	assert_eq(state.household.house_interact(Vector2i.ZERO, "wall"), {})
	assert_eq(state.household.house_interact(Vector2i.ZERO, "floor"), {}, "the floor is only floor: nothing to place (PIX-628)")


## The bed wakes the hero when they ask it to. Through a night it does what a
## night does; a nap between two meals rests them and brings nothing else.
func test_the_bed_wakes_the_hero_when_they_ask() -> void:
	state.new_game("Robin", "warrior")
	_own_house()
	state.world.map_id = "town_house"
	state.settlement.house["improvements"] = {"hearth": 2}
	state.pack.add_item("everflask_empty")
	state.world.steps = 4.0 * 60.0
	state.hero.hp = 1
	assert_eq(state.household.house_interact(Vector2i.ZERO, "bed", 360)["text"], "You sleep in your own bed till noon. Fully restored, and well rested: +10% XP for your next 30 fights.")
	assert_eq(state.world.steps, 360.0, "the same day's noon")
	assert_eq(state.hero.hp, state.hero.stats["maxHp"])
	assert_false(state.pack.items.has("hunters_stew"), "no breakfast at noon")
	assert_true(state.pack.items.has("everflask_empty"), "and the flask waits for the night")
	assert_string_starts_with(state.household.house_interact(Vector2i.ZERO, "bed", 960)["text"], "You sleep in your own bed till nightfall.")
	assert_eq(state.world.steps, 960.0)
	assert_string_starts_with(state.household.house_interact(Vector2i.ZERO, "bed", 720)["text"], "You sleep in your own bed till evening.")
	assert_eq(state.world.steps, 1440.0 + 720.0, "the night through, and the day after it")
	assert_eq(int(state.pack.items.get("hunters_stew", 0)), 1)
	assert_true(state.pack.items.has("everflask"))


## What went into the barrel in one go comes back in one go: the stacks, and the
## gear on a line of its own.
func test_take_it_all_back_empties_the_barrel() -> void:
	_own_house()
	state.pack.items = {"wolf_pelt": 4, "gem": 1}
	state.household.put_away()
	state.pack.add_item("wolf_pelt", 2)
	assert_eq(state.household.take_it_all(), 5)
	assert_eq(state.pack.items, {"wolf_pelt": 6, "gem": 1})
	assert_eq(state.settlement.house["storage"], {})
	assert_eq(state.household.take_it_all(), 0, "nothing left in it")
	for id: String in ["iron_sword", "leather_cap"]:
		state.pack.gear.append(InventoryState.create_gear(id))
	var away: int = state.household.put_gear_away()
	assert_gt(away, 1)
	assert_eq(state.household.take_all_gear(), away)
	assert_eq(state.household.stored_gear(), [])


func test_the_shelf_sells_then_hosts_the_workbench() -> void:
	_own_house(500)
	state.world.map_id = "town_house"
	assert_string_contains(state.household.house_interact(Vector2i.ZERO, "shelf")["text"], "800 gold")
	state.pack.gold = 900
	assert_string_contains(state.household.house_interact(Vector2i.ZERO, "shelf")["text"], "Craft at home, forever")
	assert_true(state.settlement.house["workbench"])
	assert_eq(state.pack.gold, 100)
	assert_eq(state.household.house_interact(Vector2i.ZERO, "shelf"), {"panel": "workbench"})


func test_the_garden_alternates_bread_and_cheese() -> void:
	assert_eq([0, 1, 2, 3].map(Town.garden_yield), ["forest_herb", "marsh_reed", "forest_herb", "marsh_reed"])


func test_house_records_round_trip_in_the_web_shape() -> void:
	_own_house(20000)
	state.world.map_id = "town_shop"
	state.pack.items.merge({"gem": 1})
	state.household.buy_improvement("study")
	state.household.display_trophy("gem")
	var house: Dictionary = SaveCodec.reread(state.to_dict())["house"]
	assert_eq(house["improvements"], {"study": 1})
	assert_eq(house["unseen"], ["study"])
	assert_eq(house["trophies"], ["gem"])
	assert_false(house.has("furniture"), "no furniture any more (PIX-628)")
	assert_eq(state.trade.trophy_sell_multiplier(), 1.1)


## PIX-628: Odo sells each improvement a step at a time, a step a bigger
## house must hold only once it stands, and the village hears of it.
func test_odo_sells_each_step_in_order_a_bigger_house_first() -> void:
	_own_house(100000)
	state.world.map_id = "town_smith"
	assert_eq(state.household.buy_improvement("bed"), "", "only Odo sells them")
	state.world.map_id = "town_shop"
	assert_eq(state.household.buy_improvement("bed"), "Wooden Bed, bought. It's in place the next time you walk in.")
	assert_eq(state.household.improved("bed"), 1)
	assert_eq(state.pack.gold, 100000 - 250)
	assert_eq(state.last_deed, {"kind": "house", "of": "improved", "improvement": "Wooden Bed"})
	assert_eq(state.household.refusal("bed"), "That needs a bigger house first: Cottage. Odo sells that deed too.")
	assert_eq(state.household.buy_improvement("bed"), "", "the feather bed needs the Cottage")
	assert_eq(state.household.improved("bed"), 1)
	assert_eq(state.pack.gold, 100000 - 250, "nothing paid for a refusal")
	state.household.buy_house_upgrade()
	assert_string_contains(state.household.buy_improvement("bed"), "Feather Bed")
	assert_eq(state.household.next_step("bed")["tier"], 3)
	state.household.buy_house_upgrade()
	assert_string_contains(state.household.buy_improvement("bed"), "Canopy Bed")
	assert_eq(state.household.next_step("bed"), {}, "the bed is whole")
	assert_eq(state.household.refusal("bed"), "Done: there's nothing more to add there.")
	assert_eq(state.household.buy_improvement("bed"), "")
	assert_eq(state.household.unseen(), ["bed"], "shown once, as the hero walks in")
	state.household.have_seen(["bed"])
	assert_eq(state.household.unseen(), [])
	state.pack.gold = 10
	assert_eq(state.household.buy_improvement("study"), "", "gold first")


## Each improvement's steps go up the houses, and Odo's list names, for each,
## what it changes and what it gives (PIX-628).
func test_every_improvement_says_what_it_changes_and_gives() -> void:
	for entry: Dictionary in Town.improvements():
		var tier := 1
		for step: Dictionary in entry["steps"]:
			assert_gte(int(step["tier"]), tier, "%s: a step never needs a smaller house than the one before" % entry["id"])
			tier = int(step["tier"])
			assert_true(String(step["changes"]) != "" and String(step["gives"]) != "" and int(step["cost"]) > 0, "%s: %s" % [entry["id"], step["name"]])
		assert_eq(int(entry["steps"][0]["tier"]), 1, "%s: its first step fits the hut" % entry["id"])
		assert_not_null(ItemIcons.texture("home_" + String(entry["id"])), "%s has its icon at the counter" % entry["id"])
	assert_eq(Town.improvements_for(1), {"bed": 1, "hearth": 1, "study": 1, "rack": 1, "herbs": 1, "strongbox": 1, "barrel": 1, "stands": 1, "jewels": 1})
	assert_eq(Town.improvements_for(3), {"bed": 3, "hearth": 2, "study": 2, "rack": 2, "herbs": 3, "strongbox": 2, "barrel": 1, "stands": 3, "jewels": 2})


## PIX-179, PIX-628: a home worth having, each improvement its step's bonus,
## about the furniture's sizes.
func test_improvements_add_their_steps_bonus() -> void:
	state.new_game("Robin", "warrior")
	state.settlement.house["improvements"] = {"study": 2, "rack": 1, "strongbox": 2}
	assert_eq(state.household.home_buff("xp"), 0.0, "no house, no bonus")
	_own_house()
	assert_almost_eq(state.household.home_buff("xp"), 0.06, 0.0001)
	assert_almost_eq(state.household.home_buff("crit"), 0.02, 0.0001)
	assert_almost_eq(state.household.home_buff("gold"), 0.05, 0.0001)
	assert_almost_eq(state.household.home_buff("potion"), 0.0, 0.0001)
	state.roll = func() -> float: return 0.99
	var before: int = state.pack.gold
	state.spoils.defeat_monster(Bestiary.wild(Bestiary.spawn("wolf")), "forest", "", 1)
	assert_eq(state.pack.gold - before, roundi(int(Bestiary.wild(Bestiary.spawn("wolf"))["gold"]) * 1.05), "the iron coffer: +5% gold")
	state.settlement.house["improvements"] = Town.improvements_for(3)
	for kind: String in ["xp", "crit", "gold", "potion"]:
		assert_lte(state.household.home_buff(kind), 0.15, "%s stays a small help" % kind)


func test_your_own_bed_leaves_you_well_rested() -> void:
	state.new_game("Robin", "warrior")
	_own_house()
	state.world.map_id = "town_house"
	state.household.house_interact(Vector2i.ZERO, "bed")
	assert_eq(state.settlement.house["rested"], 30)
	state.roll = func() -> float: return 0.99
	var plain := Bestiary.xp_for(Bestiary.wild(Bestiary.spawn("wolf")), 1)
	var xp_before: int = state.hero.xp
	state.spoils.defeat_monster(Bestiary.wild(Bestiary.spawn("wolf")), "forest", "", 1)
	assert_eq(state.hero.xp - xp_before, roundi(plain * 1.1), "+10% XP while rested")
	assert_eq(state.settlement.house["rested"], 29, "a fight used")
	state.settlement.house["improvements"] = {"bed": 2}
	state.household.house_interact(Vector2i.ZERO, "bed")
	assert_eq(state.settlement.house["rested"], 40, "the feather bed rests you for ten more")


## The first dawn in the first house Sela has been by: what a sleep gives goes unsaid for
## once, and her bread is on the table that day. A nap isn't it, nor a later house's bed.
func test_the_first_morning_at_home_smells_of_bread() -> void:
	state.new_game("Robin", "warrior")
	_own_house()
	state.world.map_id = "town_house"
	assert_string_contains(state.household.house_interact(Vector2i.ZERO, "bed", 360)["text"], "Fully restored", "a nap")
	assert_eq(state.household.house_interact(Vector2i.ZERO, "bed")["text"], "You sleep in your own bed till dawn. Something smells of warm bread.")
	assert_eq(int(state.settlement.house["rolls"]), Gathering.day_of(state.world.steps))
	assert_eq(int(SaveCodec.reread(state.to_dict())["house"]["rolls"]), Gathering.day_of(state.world.steps), "kept in the save")
	assert_string_contains(state.household.house_interact(Vector2i.ZERO, "bed")["text"], "Fully restored", "once")
	state.settlement.house.erase("rolls")
	state.settlement.house["tier"] = 2
	assert_string_contains(state.household.house_interact(Vector2i.ZERO, "bed")["text"], "Fully restored", "the first house alone")


## The hearth's kitchen: a warm meal at dawn for the road, never a second
## while the first is carried (PIX-628).
func test_the_hearth_kitchen_leaves_a_warm_meal_at_dawn() -> void:
	state.new_game("Robin", "warrior")
	_own_house()
	state.world.map_id = "town_house"
	state.settlement.house["improvements"] = {"hearth": 1}
	state.household.house_interact(Vector2i.ZERO, "bed")
	assert_false(state.pack.items.has("hunters_stew"), "the cooking pot only warms")
	state.settlement.house["improvements"] = {"hearth": 2}
	var woke: String = state.household.house_interact(Vector2i.ZERO, "bed")["text"]
	assert_string_contains(woke, "A warm Hunter's Stew waits on the hearth, for the road.")
	assert_eq(state.pack.items.get("hunters_stew", 0), 1)
	state.household.house_interact(Vector2i.ZERO, "bed")
	assert_eq(state.pack.items.get("hunters_stew", 0), 1, "one in the pack is enough")


## The weapon rack shows the hero's best weapons, best first, each kind once.
func test_the_rack_shows_the_best_weapons() -> void:
	state.pack.gear.assign([
		{"uid": "a", "itemId": "rusty_sword", "bonus": 0}, {"uid": "b", "itemId": "steel_axe", "bonus": 0},
		{"uid": "c", "itemId": "iron_sword", "bonus": 7}, {"uid": "d", "itemId": "steel_axe", "bonus": 1},
		{"uid": "e", "itemId": "leather_cap", "bonus": 0},
	])
	assert_eq(state.household.best_weapons(3), ["iron_sword", "steel_axe", "rusty_sword"])
	assert_eq(state.household.best_weapons(1), ["iron_sword"])


## The journal names what Odo can do for the house next: the cheapest step
## it takes, then the bigger deed once nothing more fits (PIX-628).
func test_the_journal_names_what_odo_sells_next() -> void:
	var home := func() -> Array:
		return Journal.rows(state.progression, state.settlement, {}).filter(func(row: Dictionary) -> bool: return row["id"] == Journal.HOME)
	assert_eq(home.call(), [], "no house, nothing to buy for it")
	_own_house()
	var row: Dictionary = home.call()[0]
	assert_eq(row["title"], "Your house")
	assert_string_contains(row["line"], "Next at Odo's: Cellar Barrels, 150 gold")
	assert_false(row["follows"])
	state.settlement.house["improvements"] = Town.improvements_for(1)
	assert_string_contains(home.call()[0]["line"], "Next at Odo's: a bigger house (Cottage), 5000 gold")
	state.settlement.house["tier"] = 3
	state.settlement.house["improvements"] = Town.improvements_for(3)
	assert_eq(home.call(), [], "a whole manor")


func test_the_manor_garden_grows_for_the_cauldron() -> void:
	assert_eq(Town.garden_yield(0), "forest_herb")
	assert_eq(Town.garden_yield(1), "marsh_reed")
	assert_eq(int(Town._data()["gardenCount"]), 2)


## PIX-672: a trophy shelved never showed. The dresser holds the trophies
## shelved last, each its own icon, from the left, and holds others as one
## goes up or comes down, behind the shelf's screen; the rest of its places are
## bare.
func test_the_trophy_wall_hangs_what_is_shelved() -> void:
	var kept: Array = GameState.settlement.house.get("trophies", [])
	GameState.settlement.house["trophies"] = []
	var map := MapData.load_tiered("town_house", [], 2)
	var view := MapView.new(map, null)
	view.plan(map.spawn)
	var shelves: Array = view.room["pieces"].filter(func(piece: Dictionary) -> bool: return piece["name"] == "shelf_own")
	assert_eq(shelves.size(), 1, "one dresser")
	var cells: Rect2i = shelves[0]["cells"]
	for x in range(cells.position.x, cells.end.x):
		assert_eq(MapData.load_tiered("town_house", [], 2).grid[Vector2i(x, cells.position.y)], "trophy_shelf")
	var root: Node2D = autofree(Node2D.new())
	RoomsLayer._hang(root, shelves[0])
	var wall: Node2D = root.get_children().filter(func(node: Node) -> bool: return node.is_in_group(RoomsLayer.TROPHY_WALL))[0]
	var hung := func() -> Array: return wall.get_children().map(func(piece: Sprite2D) -> Texture2D: return piece.texture)
	assert_eq(hung.call(), [], "nothing shelved: its places bare")
	GameState.settlement.house["trophies"] = ["lich_crown", "last_biscuit"]
	RoomsLayer.hang_trophies(wall)
	assert_eq(hung.call(), ["lich_crown", "last_biscuit"].map(ItemIcons.texture), "the two shelved")
	var at: Array = wall.get_children().map(func(piece: Sprite2D) -> float: return piece.position.x)
	assert_lt(at[0], at[1], "from the left")
	GameState.settlement.house["trophies"] = ["dragon_scale", "lich_crown", "last_biscuit", "gem", "medal_slayer"]
	RoomsLayer.hang_trophies(wall)
	assert_eq(hung.call(), ["lich_crown", "last_biscuit", "gem", "medal_slayer"].map(ItemIcons.texture), "the last four shelved")
	# Tom's emerald leant on the post and floated over its board.
	var places: Array = wall.get_meta(&"places")
	for trophy: String in Town.trophy_buffs():
		assert_not_null(ItemIcons.texture(trophy), "%s has an icon to hang" % trophy)
		RoomsLayer._show(wall, [trophy])
		var shown: Sprite2D = wall.get_child(0)
		var seen := Rect2(shown.texture.get_image().get_used_rect())
		seen.position += shown.position
		assert_eq(seen.end.y, places[0].y, "%s stands on its board" % trophy)
		assert_almost_eq(seen.get_center().x, places[0].x, 0.5, "%s in the middle of its bay" % trophy)
	GameState.settlement.house["trophies"] = kept
