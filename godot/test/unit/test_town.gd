extends GutTest
## Town tiers, deeds, the bank, recruits and the inn, ported from
## src/game/economy/{town,bank}.ts, settlers.ts and their tests. Numbers in the
## *_match_the_web tests were printed from the web functions themselves.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())


# ---- rules -------------------------------------------------------------------

func test_caravans_match_the_web_hash() -> void:
	var expected := {
		"0:500": "W800", "1:500": "W800", "12:500": "L200", "480:500": "L200", "777:500": "L200",
		"4321:500": "W800", "99999:500": "W800", "123456:750": "L300", "2500000:500": "L200",
		"3000001:1234": "L493",
	}
	for key: String in expected:
		var p := key.split(":")
		var outcome := Town.venture_outcome(int(p[1]), int(p[0]))
		assert_eq("%s%d" % ["W" if outcome["won"] else "L", outcome["payout"]], expected[key], key)
	var wins := 0
	for at in 1000:
		if Town.venture_outcome(500, at)["won"]:
			wins += 1
	assert_eq(wins, 715, "same 1000 departures as the web")


## PIX-177: simple interest by whole days, half a percent, capped at a
## tenth of the pot (the web's 2% compounded on every top-up).
func test_savings_earn_by_the_day_and_stop_at_the_cap() -> void:
	var pot := {"principal": 1000, "at": 0}
	var expected := {0: 1000, 1439: 1000, 1440: 1005, 4320: 1015, 28800: 1100, 299999: 1100}
	for steps: int in expected:
		assert_eq(Town.savings_value(pot, steps), expected[steps], "steps %d" % steps)
	assert_eq(Town.savings_accrued(pot, 3000)["at"], 2880, "the clock keeps the part of a day that's running")


func test_topping_up_never_compounds() -> void:
	var state: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	state.new_game("Mirelle's best customer", "rogue")
	state.pack.gold = 100000
	var steps_at := func(steps: float) -> void: state.world.steps = steps
	steps_at.call(0.0)
	assert_true(state.holdings.bank_deposit(10000))
	# A deposit of 100 every day for twenty days: the interest is kept apart.
	for day in range(1, 21):
		steps_at.call(day * 1440.0)
		state.holdings.bank_deposit(100)
	var pot: Dictionary = state.holdings.investments()["savings"]
	assert_eq(pot["principal"], 12000)
	assert_lte(pot["earned"], Town.savings_cap(12000), "never past a tenth of the pot")
	var simple := 0
	for day in range(1, 21):
		simple += floori((10000 + 100 * (day - 1)) * 0.005)
	assert_eq(pot["earned"], simple, "interest on what was put in, never on interest")
	assert_eq(int(pot["at"]), 20 * 1440, "the top-ups never reset the clock")


func test_perks_match_the_web() -> void:
	assert_eq([1, 2, 3, 4].map(Town.rest_cost_for), [10, 10, 5, 5])


## PIX-178: a property's rent fills its till by the day, scaled to the deed
## (paid back in about 25 days), richer from the Village and expanded.
func test_rent_fills_a_till_by_the_day() -> void:
	assert_eq(Town.daily_rent("town_shop", false, 1), 100, "Odo's: 4% of 2500 a day")
	assert_eq(Town.daily_rent("town_shop", false, 2), 110, "a tenth more from the Village")
	assert_eq(Town.daily_rent("town_shop", true, 2), 138, "a quarter more expanded")
	for map_id: String in Town.deeds():
		var payback := float(Town.deeds()[map_id]["cost"]) / Town.daily_rent(map_id, false, 1)
		assert_between(payback, 20.0, 30.0, "%s pays itself back in about 25 days" % map_id)
	state.pack.gold = 10000
	state.world.map_id = "town_shop"
	state.world.steps = 100.0
	assert_true(state.holdings.buy_property("town_shop"))
	state.world.steps = 100.0 + 1440 * 3 + 200
	assert_eq(state.holdings.till("town_shop")["gold"], 300, "three whole days")
	assert_eq(state.holdings.collect_till("town_shop"), 300)
	assert_eq(state.holdings.till("town_shop")["gold"], 0)
	state.world.steps += 1440 * 50
	assert_eq(state.holdings.till("town_shop")["gold"], Town.till_cap("town_shop", false, state.town_tier()), "a till holds ten days at most")
	assert_gt(int(state.holdings.till("town_shop")["earned"]), 300, "the Holdings count all it earned")


## Whoever buys one is told at once what it pays and where the money waits.
func test_every_keeper_says_what_their_business_pays() -> void:
	for map_id: String in Town.deeds():
		var said := String(Town.deeds()[map_id]["sold"]) % Town.daily_rent(map_id, false, 4)
		assert_string_contains(said, " %d gold a day" % Town.daily_rent(map_id, false, 4))
		assert_string_contains(said, "the shop", "%s: and where it is to be had" % map_id)


func test_an_owner_pays_less_and_gets_the_days_pick() -> void:
	state.world.map_id = "town_shop"
	state.pack.gold = 100000
	var bread := Economy.buy_price("bread")
	var before: int = state.trade.price_of("elixir")
	state.holdings.buy_property("town_shop")
	assert_lt(state.trade.price_of("elixir"), before, "a tenth off in your own shop")
	var wares: Array = state.trade.shop_wares("odo")
	var pick := Town.owner_pick("odo", int(state.holdings.steps_now()) / 1440)
	assert_has(wares, pick, "the owner's pick is on the shelf")
	assert_true(state.trade.buy_item(pick))
	assert_eq(Economy.buy_price("bread"), bread, "the catalogue price is unchanged")


## Village projects (PIX-145): an age opens with its requirements, each
## project asks gold and a region's material, and the last raises the age.
func test_a_project_waits_for_its_age_then_for_its_price() -> void:
	state.new_game("Robin", "warrior")
	state.settlement.town_tier = 1
	var blocker := func() -> String:
		return Town.project_blocker("street_lamps", state.progression, state.settlement, state.pack.gold, state.pack.items)
	assert_string_contains(blocker.call(), "Twenty thanks", "its age is not open yet")
	state.progression.hunted.append_array(["tidecaller", "seam_warden"])
	assert_string_contains(blocker.call(), "Twenty thanks", "two keepsakes alone don't make a Village")
	state.settlement.settlers.append("settler_iva")
	state.settlement.settlers.append("saltmere_wenna")
	state.pack.gold = 100
	assert_eq(blocker.call(), "The treasury asks 150 gold.")
	state.pack.gold = 1000
	assert_eq(blocker.call(), "It takes 3\u00a0×\u00a0Marsh Reed.")
	state.pack.items["marsh_reed"] = 3
	assert_eq(blocker.call(), "")
	assert_string_contains(Town.project_blocker("fountain", state.progression, state.settlement, 99999, {"sea_glass": 9}), "Finish the Village")


func test_the_last_project_of_an_age_raises_the_town() -> void:
	state.new_game("Robin", "warrior")
	state.settlement.town_tier = 1
	state.progression.hunted.append_array(["tidecaller", "seam_warden"])
	state.settlement.settlers.append_array(["settler_iva", "saltmere_wenna"])
	state.pack.gold = 5000
	state.pack.items.merge({"marsh_reed": 8, "wolf_pelt": 2})
	assert_eq(state.holdings.fund_project("street_lamps"), "Street lamps: built. Go and see.")
	assert_eq(state.pack.items["marsh_reed"], 5)
	assert_eq(state.town_tier(), 1, "one of three")
	state.holdings.fund_project("market_stalls")
	assert_eq(state.holdings.fund_project("thatch_cottage"), "A thatched cottage: built\u00a0- and Pixelheim is a village now.")
	assert_eq(state.town_tier(), 2)
	assert_eq(state.pack.gold, 5000 - 150 - 250 - 400)
	assert_eq(state.holdings.fund_project("thatch_cottage"), "", "once")
	assert_eq(Town.current_age(state.settlement), 3)


func test_a_save_from_before_projects_keeps_its_town() -> void:
	var town := SettlementState.new()
	town.town_tier = 3
	assert_eq(Town.done_projects(town), Town.projects_through(3))
	assert_eq(Town.current_age(town), 4)
	var written := {}
	town.write_into(written)
	assert_false(written.has("projects"), "none written while there is none")
	town.projects.assign(["street_lamps"])
	town.write_into(written)
	assert_eq(written["projects"], ["street_lamps"])


func test_each_project_changes_the_town_at_once() -> void:
	var base := MapData.load_by_id("town")
	for project_id: String in Town.projects_through(4):
		var map := MapData.load_tiered("town", [project_id], 1)
		assert_ne(map.grid, base.grid, "%s changes the map" % project_id)
	for tier in range(1, 5):
		var map := MapData.load_tiered("town", Town.projects_through(tier), 1)
		assert_eq(map.id, "town")
		for door: Vector2i in base.portals:
			assert_true(map.portals.has(door), "age %d keeps the door at %s" % [tier, door])
		for cell: Vector2i in map.portals:
			assert_true(map.is_walkable(cell), "age %d door %s blocked" % [tier, cell])
	for tier in range(1, 4):
		assert_eq(MapData.load_tiered("town_house", [], tier).id, "town_house")


func test_the_projects_fit_what_the_game_pays() -> void:
	# A hero earns about 900g by floor 5, 4000g by Fafnyr and 9500g by Morvax
	# in one pass (fights, hoards and quests; PIX-145's estimate).
	var budget := {1: 600, 2: 900, 3: 4000, 4: 9500}
	for entry: Dictionary in Town.ages():
		var total := 0
		for candidate: Dictionary in entry["projects"]:
			total += int(candidate["cost"]["gold"])
			for item_id: String in candidate["cost"]["items"]:
				assert_false(Economy.material_sources(item_id).is_empty(), "%s can be had" % item_id)
		assert_lt(total, budget[int(entry["tier"])], "age %d costs %dg" % [entry["tier"], total])


# ---- GameState: hall, deeds, bank -----------------------------------------------

func test_deeds_sell_only_where_you_stand() -> void:
	state.pack.gold = 10000
	assert_false(state.holdings.buy_property("town_shop"), "not standing in Odo's")
	state.world.map_id = "town_shop"
	assert_true(state.holdings.buy_property("town_shop"))
	assert_false(state.holdings.buy_property("town_shop"), "once")
	assert_eq(state.pack.gold, 7500)


func test_deposits_keep_interest_apart_and_withdraw_pays_it() -> void:
	state.pack.gold = 2000
	assert_true(state.holdings.bank_deposit(500))
	state.world.steps = 2880.0  # two days
	assert_true(state.holdings.bank_deposit(500))
	assert_eq(state.holdings.investments()["savings"], {"principal": 1000, "earned": 5, "at": 2880}, "PIX-177: two days on 500, kept apart")
	state.world.steps = 4320.0
	assert_eq(state.holdings.bank_withdraw(), 1010, "and a day on 1000")
	assert_eq(state.pack.gold, 1000 + 1010)
	assert_false(state.holdings.investments().has("savings"))


## A part taken out takes the interest first, then what was put in, the day's
## clock running on; whatever is asked, no coin is lost or made.
func test_a_part_of_the_savings_comes_out_interest_first() -> void:
	state.pack.gold = 2000
	state.holdings.bank_deposit(1000)
	state.world.steps = 1440.0 * 4 + 300
	assert_eq(state.holdings.banked(), 1020, "four days on 1000")
	assert_eq(state.holdings.bank_withdraw(15), 15)
	assert_eq(state.holdings.investments()["savings"], {"principal": 1000, "earned": 5, "at": 5760}, "out of what it earned, the fifth day still running")
	assert_eq(state.holdings.bank_withdraw(105), 105)
	assert_eq(state.holdings.investments()["savings"], {"principal": 900, "earned": 0, "at": 5760}, "the last of that, then what was put in")
	assert_eq(state.holdings.bank_withdraw(0), 0)
	assert_eq(state.pack.gold + state.holdings.banked(), 2020, "nothing lost, nothing made")
	assert_eq(state.holdings.bank_withdraw(5000), 900, "more than there is: all there is")
	assert_eq(state.pack.gold, 2020)
	assert_false(state.holdings.investments().has("savings"), "and the pot is gone")
	assert_eq(state.holdings.bank_withdraw(1), 0)


func test_one_caravan_at_a_time_sealed_at_departure() -> void:
	state.pack.gold = 2000
	state.world.steps = 4321.0
	assert_true(state.holdings.fund_venture())
	assert_false(state.holdings.fund_venture(), "one on the road")
	assert_eq(state.holdings.collect_venture(), {}, "not back yet")
	state.world.steps = 4321.0 + 720
	assert_eq(state.holdings.collect_venture(), {"won": true, "payout": 800})
	assert_eq(state.pack.gold, 2000 - 500 + 800)


func test_expansions_cost_once_on_owned_businesses() -> void:
	state.pack.gold = 5000
	assert_false(state.holdings.expand_property("town_shop"), "not owned")
	state.settlement.properties.append("town_shop")
	assert_false(state.holdings.grown("town_shop"), "bought, and no bigger yet")
	assert_true(state.holdings.expand_property("town_shop"))
	assert_false(state.holdings.expand_property("town_shop"), "once")
	assert_eq(state.pack.gold, 4000)
	assert_true(state.holdings.grown("town_shop"), "its wing stands")
	assert_has(Town.raised(state.settlement), "town_shop")
	assert_does_not_have(Town.done_projects(state.settlement), "town_shop", "and the board knows nothing of it")


## A wing goes up before its owner's eyes once, whether it was paid for a minute
## ago or in a game saved when it was only more rent: nothing says so but the
## ledger of what has been seen.
func test_a_wing_is_seen_going_up_once() -> void:
	state.settlement.properties.append("town_smith")
	state.settlement.investments = {"expansions": ["town_smith", "town_shop"]}
	assert_eq(state.holdings.unseen_wings(), ["town_smith"], "of what is the hero's")
	assert_eq(state.holdings.unseen_wings(true), ["town_smith"], "still to be seen till then")
	assert_eq(state.holdings.unseen_wings(), [], "and never again")



## A business grown opens on its bigger room once that is drawn, and is still
## the same place to whoever asks where the hero is.
func test_a_grown_business_opens_on_its_bigger_room() -> void:
	for map_id: String in Town.deeds():
		var wide := MapData.load_tiered(map_id, [map_id], 1)
		assert_eq(wide.id, map_id)
		assert_eq(wide.variant, "@2" if FileAccess.file_exists("res://assets/maps/%s@2.json" % map_id) else "", map_id)
		assert_eq(MapData.load_tiered(map_id, [], 1).variant, "", "%s, as it was till then" % map_id)


## The bank's page says when the caravan is back by the clock the HUD shows,
## and lists each business under its Expansions heading (PIX-614: "back in
## 720 steps", and the heading stood over nothing).
func test_the_banks_page_reads_by_the_clock_and_lists_what_it_expands() -> void:
	var kept := [GameState.settlement, GameState.pack, GameState.world]
	state.new_game("Robin", "warrior")
	GameState.settlement = state.settlement
	GameState.pack = state.pack
	GameState.world = state.world
	state.pack.gold = 5000
	state.world.steps = 60.0
	state.settlement.properties.assign(["town_alchemist", "town_shop"])
	assert_true(state.holdings.fund_venture())
	assert_true(state.holdings.expand_property("town_alchemist"))
	var bank := BankScreen.new()
	var info := bank._info()
	bank.free()
	GameState.settlement = kept[0]
	GameState.pack = kept[1]
	GameState.world = kept[2]
	assert_string_contains(info, "back by 19:00.", "an hour past six, and twelve on the road")
	assert_false("steps" in info)
	assert_string_contains(info, "Vex's Workshop: expanded")
	assert_string_contains(info, "Odo's Emporium: not yet")


func test_investments_round_trip_in_the_web_shape() -> void:
	state.pack.gold = 2000
	state.holdings.bank_deposit(100)
	state.holdings.fund_venture()
	var saved: Dictionary = state.to_dict()["investments"]
	assert_eq(saved["savings"]["principal"], 100)
	assert_eq(saved["venture"]["stake"], 500)
	assert_eq(saved["expansions"], [])


# ---- GameState: recruits and services (settlers.test.ts) --------------------------

## A recruit's help is a quest (PIX-148): taken on the first word, turned in
## when it's done, and the turn-in moves them to town.
func test_a_recruits_story_is_a_quest_that_brings_them_home() -> void:
	state.settlement.town_tier = 1
	var messages: Array[String] = []
	state.message.connect(func(text: String) -> void: messages.append(text))
	state.questing.finish_dialogue("settler_iva")
	assert_string_starts_with(messages[0], "Quest accepted: Reeds for a Healer (press Q).")
	assert_false(state.holdings.is_settled("settler_iva"))
	state.pack.items["marsh_reed"] = 3
	var moved := [false]
	state.settlers_changed.connect(func() -> void: moved[0] = true)
	state.questing.finish_dialogue("settler_iva")
	assert_string_starts_with(messages[1], "Quest complete: Reeds for a Healer. +20 XP.")
	assert_true(state.holdings.is_settled("settler_iva"))
	assert_false(state.pack.items.has("marsh_reed"), "the reeds were handed over")
	assert_true(moved[0])
	assert_eq(Npcs.by_id("settler_iva", state.settlement.settlers)["mapId"], "town")


func test_the_bards_lute_is_with_a_troll() -> void:
	state.settlement.town_tier = 2
	state.questing.finish_dialogue("settler_loras")
	assert_true(state.progression.quests.has("loras_lute"))
	state.roll = func() -> float: return 0.99
	state.spoils.defeat_monster(Bestiary.spawn("troll"), "deepwood", "", 8)
	state.questing.finish_dialogue("settler_loras")
	assert_true(state.holdings.is_settled("settler_loras"))
	assert_has(Town.settler_perks(state.settlement.settlers), "Loras plays a marching song before a hunt: +12% crit until it ends")


## PIX-177: Mirelle settles in the Village, so the bank opens during the regions.
func test_finer_folk_hold_out_for_a_finer_town() -> void:
	state.settlement.town_tier = 1
	var messages: Array[String] = []
	state.message.connect(func(text: String) -> void: messages.append(text))
	state.questing.finish_dialogue("settler_mirelle")
	assert_string_contains(messages[0], "into a village")
	assert_false(state.progression.quests.has("mirelle_vault"), "no story until there's a village")


func test_settlers_speak_for_the_towns_age() -> void:
	var at := func(tier: int) -> Array:
		return Npcs.on_map("town", tier, ["settler_iva"]).filter(func(npc: Dictionary) -> bool: return npc["id"] == "settler_iva")[0]["lines"]
	assert_eq(at.call(1)[0], "Sit. Breathe. There\u00a0- whole again. My door is always open to the town's patron.")
	assert_string_contains(at.call(3)[0], "fountain")
	assert_string_contains(at.call(4)[0], "city")


func test_iva_heals_her_patron_for_free_at_home_in_town() -> void:
	state.settlement.settlers.append("settler_iva")
	state.hero.hp = 1
	state.world.map_id = "town"
	var healed := [false]
	state.healed.connect(func() -> void: healed[0] = true)
	state.questing.finish_dialogue("settler_iva")
	assert_eq(state.hero.hp, state.hero.stats["maxHp"])
	assert_true(healed[0])


func test_the_bard_plays_a_marching_song() -> void:
	state.settlement.settlers.append("settler_loras")
	state.world.map_id = "town"
	state.questing.finish_dialogue("settler_loras")
	assert_true(state.settlement.bard_song)
	assert_true(state.to_dict()["bardSong"])


func test_closing_any_conversation_is_announced() -> void:
	var closed: Array[String] = []
	state.dialogue_closed.connect(func(id: String) -> void: closed.append(id))
	state.questing.finish_dialogue("elder")
	assert_eq(closed, ["elder"])


# ---- GameState: the inn -----------------------------------------------------------

func test_a_night_at_the_inn_wakes_at_dawn_and_halves_in_a_town() -> void:
	# Whole or hurt, a night is a night (PIX-246): it skips the dark.
	state.world.steps = 0.7 * DayNight.DAY_CYCLE_STEPS
	# No inn stands yet (PIX-595): the night was in Sela's tent, as she
	# offered. Her word on the first night is her talk's (PIX-672), so the
	# night's line is the night alone, the first dream still to come.
	assert_ne(Letters.room_line(state.progression), "", "her word still due")
	assert_eq(state.upkeep.rest_at_inn(), "You wake in Sela's tent, whole again. -10 gold.")
	assert_eq(state.pack.gold, 20)
	assert_eq(state.world.steps, float(DayNight.DAY_CYCLE_STEPS), "the next morning")
	assert_eq(DayNight.clock(state.world.steps), Vector2i(6, 0), "at six")
	state.hero.hp = 1
	state.upkeep.rest_at_inn()
	assert_eq(state.pack.gold, 10)
	assert_eq(state.hero.hp, state.hero.stats["maxHp"])
	state.pack.gold = 20
	state.settlement.town_tier = 3
	state.hero.hp = 1
	assert_string_starts_with(state.upkeep.rest_at_inn(), "You wake at the inn, whole again.", "the inn stands again")
	assert_eq(state.pack.gold, 15)
	state.pack.gold = 0
	state.hero.hp = 1
	assert_eq(state.upkeep.rest_at_inn(), "No coin, no bed: a night costs 5 gold.")


## PIX-543: the hall reads "Needed: <line>", so a line with a colon of its
## own read « Requis : L'espoir revient : rapporter… ».
func test_a_requirement_line_has_no_colon_of_its_own() -> void:
	for age: int in [2, 3, 4]:
		for need: Dictionary in Town.age(age)["requires"]:
			assert_false(String(need["line"]).contains(":"), need["line"])


## PIX-567: Bram said "Have you seen the hilda's forge?": the project's name
## was kept lower-cased with its article cut, and the line put "the" back.
## A project is named as a sentence says it, capitals kept.
func test_a_project_is_named_in_a_sentence_with_its_capitals_and_its_article() -> void:
	state.new_game("Robin", "warrior")
	state.holdings._raise("hildas_forge")
	assert_eq(state.last_deed, {"kind": "project", "of": "hildas_forge", "project": "Hilda's forge"})
	var lines := {}
	for npc: Dictionary in Npcs._data()["npcs"]:
		var line := Npcs.reaction(npc, state.last_deed)
		if line != "":
			lines[line.get_slice("?", 0).get_slice(" three", 0)] = true
	assert_has(lines, "Have you seen Hilda's forge")
	assert_has(lines, "I walked past Hilda's forge")
	var said := {}
	for age: Dictionary in Town.ages():
		for entry: Dictionary in age["projects"]:
			said[entry["id"]] = Town.project_said(entry["id"])
			var word: String = said[entry["id"]]
			assert_true(word.begins_with("the ") or "'s " in word.get_slice(" ", 0) + " ", "%s: an article, or somebody's" % word)
	assert_eq(said["the_inn"], "the inn and the homes")
	assert_eq(said["street_lamps"], "the street lamps")
	assert_eq(said["thatch_cottage"], "the thatched cottage")
	# Built the same way: the hunt's gossip and the bounty's line said
	# "you killed The Drowned Knight", "The bounty on The Drowned Knight".
	var paid: Array[String] = state.spoils.hunted("drowned_knight")
	assert_eq(state.last_deed, {"kind": "hunt", "of": "drowned_knight", "beast": "the Drowned Knight", "with": ""})
	assert_string_contains(paid[0], "The bounty on the Drowned Knight is yours")
	var heard := {}
	for npc: Dictionary in Npcs._data()["npcs"]:
		heard[Npcs.reaction(npc, state.last_deed).get_slice("!", 0).get_slice(".", 0)] = true
	assert_has(heard, "They say you killed the Drowned Knight")
	assert_has(heard, "So the Drowned Knight is gone")
	assert_eq(Npcs.reaction(Npcs._data()["festivalBarker"], state.last_deed), "", "the barker cries his rings, he doesn't gossip")
