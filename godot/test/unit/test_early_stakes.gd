extends GutTest
## Early stakes and rewards (PIX-206): a fall is no cheaper than a bed and
## wakes nothing, health trickles back at rest, deliveries say how they
## stand and are asked before they're spent, the Hamlet's projects each
## bring a perk, and no two people on a map share a face.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.settlement.town_tier = 1


func test_a_fall_costs_at_least_a_night_at_the_inn() -> void:
	var bed := Town.rest_cost_for(1)
	state.pack.gold = 50
	assert_eq(state.spoils.death_toll(), bed, "a tenth of 50 is less than a bed")
	state.pack.gold = 500
	assert_eq(state.spoils.death_toll(), 50, "a tenth when that's more")
	state.pack.gold = 4
	assert_eq(state.spoils.death_toll(), 4, "no more than the purse")
	state.progression.prologue = Prologue.SCAVENGER
	assert_eq(state.spoils.death_toll(), 0, "the night of the fire is free")


## PIX-687: an inn bed asks its price before it takes it, so the price it
## asks is the price it takes: in the Hamlet, at half in a town, and nothing
## from a purse short of it.
func test_a_bed_takes_the_price_it_asks() -> void:
	for tier: int in [1, 3]:
		state.settlement.town_tier = tier
		var asked: int = state.upkeep.night_cost()
		state.pack.gold = 100
		state.upkeep.rest_at_inn()
		assert_eq(state.pack.gold, 100 - asked, "tier %d" % tier)
	var short: int = state.upkeep.night_cost() - 1
	state.pack.gold = short
	state.upkeep.rest_at_inn()
	assert_eq(state.pack.gold, short, "short of it: nothing taken")


func test_health_trickles_back_at_rest() -> void:
	state.hero.hp = 10
	state.upkeep.regen_resting()
	assert_eq(state.hero.hp, 10 + state.upkeep.rest_mend())
	assert_lt(state.upkeep.rest_mend(), 3, "slowly: a bed or a potion is quicker")
	state.hero.hp = 0
	state.upkeep.regen_resting()
	assert_eq(state.hero.hp, 0, "the fallen don't mend")


func test_a_delivery_says_how_it_stands_as_items_come() -> void:
	state.progression.quests["iva_reeds"] = {"progress": 0, "done": false}
	state.questing.note_deliveries(false)
	var heard: Array = []
	state.noted.connect(func(lines: Array) -> void: heard.append_array(lines))
	state.pack.add_item("marsh_reed", 1)
	state.pack_changed()
	assert_eq(heard.size(), 1)
	assert_string_ends_with(heard[0], ": 1/3.")
	state.pack.add_item("marsh_reed", 2)
	state.pack_changed()
	assert_string_contains(heard[1], "ready to hand in to")
	state.pack_changed()
	assert_eq(heard.size(), 2, "nothing new, nothing said")


func test_spending_what_a_delivery_needs_asks_first() -> void:
	state.progression.quests["iva_reeds"] = {"progress": 0, "done": false}
	state.pack.add_item("marsh_reed", 3)
	assert_false(state.questing.delivery_dip({"marsh_reed": 2}).is_empty(), "it would set the reeds back")
	assert_true(state.questing.delivery_dip({"wolf_pelt": 2}).is_empty(), "other goods are free to spend")
	var asked: String = state.questing.ask_before_dip("project:odos_store", {"marsh_reed": 2})
	assert_string_contains(asked, "again")
	assert_eq(state.questing.ask_before_dip("project:odos_store", {"marsh_reed": 2}), "", "asked twice, it goes ahead")
	state.pack.add_item("marsh_reed", 3)
	assert_true(state.questing.delivery_dip({"marsh_reed": 2}).is_empty(), "with reeds to spare, no question")


## Hilda hands over three reeds for a shield, and the inn wants three. Her
## bench asks nothing for them, the board asks before it takes them, and the
## story still sends the hero to pick the inn's own. Made, they are free.
func test_what_a_giver_hands_over_is_for_the_piece_they_asked() -> void:
	var errand := Quests.by_id("hildas_buckler")
	var gives: Dictionary = errand["gives"]
	state.settlement.town_tier = 0
	state.progression.quests = {"slime_trouble": {"progress": 3, "done": true}, "hildas_buckler": {"progress": 0, "done": false}}
	for item_id: String in gives:
		state.pack.add_item(item_id, gives[item_id])
	var inn := _needs("project:the_inn")
	assert_eq(state.questing.ask_before_dip("craft:craft_reed_buckler", _needs("craft:craft_reed_buckler")), "", "they are for this")
	assert_string_contains(state.questing.ask_before_dip("project:the_inn", inn), Text.t(errand["name"]))
	assert_false(state.questing.delivery_dip(gives).is_empty(), "nor sold for junk")
	assert_eq(_inns_lead()["progress"], "0/%d" % int(inn["marsh_reed"]), "the inn's are still to pick")
	assert_eq(_inns_lead()["gather"], "marsh_reed")
	state.progression.quests["hildas_buckler"]["progress"] = 1
	assert_true(state.questing.delivery_dip(gives).is_empty(), "made: whatever reeds are left are free")
	assert_eq(_inns_lead()["gather"], "", "and the inn's are there")


func _inns_lead() -> Dictionary:
	return Bearing.of_step(MainQuest.step("rebuild"), state.progression, state.settlement, state.pack.items)


## A newcomer paid the inn's reeds and the first brew's waited on a lucky
## drop. Whatever the first day's marsh and forest are spent on, in whatever
## order, the inn and the brew are both still there to do by night: a spend
## that would leave them short asks first, and the newcomer heeds it.
func test_the_first_days_harvest_meets_the_story_in_every_order() -> void:
	var daily: Dictionary = Bestiary.gathering_rules()["daily"]
	var spends := ["project:the_inn", "craft:brew_potion_hp", "project:odos_store", "project:vexs_brewery", "craft:craft_reed_buckler", "craft:brew_potion_mp"]
	for spend: String in spends:
		assert_false(_needs(spend).is_empty(), spend)
	var missed: Array = []
	var walked := 0
	for order: Array in _orders(spends):
		state.pack.items = {"marsh_reed": int(daily["marsh_reed"]), "forest_herb": int(daily["forest_herb"])}
		state.settlement.town_tier = 0
		state.settlement.projects.assign([])
		state.progression.crafted = {}
		state.progression.quests = {"slime_trouble": {"progress": 3, "done": true}, "herbs_for_vex": {"progress": 0, "done": false}}
		# Back at the end to what was asked to wait.
		for spend: String in order + spends:
			var needs := _needs(spend)
			state.questing._dip_asked = ""
			if spend in state.settlement.projects.map(func(id: String) -> String: return "project:" + id) or not needs.keys().all(func(id: String) -> bool: return state.pack.items.get(id, 0) >= needs[id]) or state.questing.ask_before_dip(spend, needs) != "":
				continue
			for item_id: String in needs:
				state.pack.remove_item(item_id, needs[item_id])
			if spend.begins_with("project:"):
				state.settlement.projects.append(spend.get_slice(":", 1))
			elif spend == "craft:brew_potion_hp":
				state.progression.crafted["potion_hp"] = 1
				state.progression.quests["herbs_for_vex"]["progress"] = 1
		walked += 1
		if "the_inn" not in state.settlement.projects or not state.progression.crafted.has("potion_hp"):
			missed.append(order)
	assert_eq(walked, 720)
	assert_eq(missed.size(), 0, "the story left short: %s" % [missed.slice(0, 2)])


## And every day's marsh grows that many (two never side by side).
func test_every_day_grows_the_storys_reeds() -> void:
	var decks := Gathering.decks(MapData.load_by_id("overworld"))
	var asked := int(_needs("project:the_inn")["marsh_reed"]) + int(_needs("craft:brew_potion_hp")["marsh_reed"])
	for day in 60:
		var reeds := Gathering.patches_on(decks, day, "overworld").values().filter(func(patch: Dictionary) -> bool: return String(patch["id"]).begins_with("marsh"))
		assert_gte(reeds.size(), asked, "day %d" % day)


func _needs(spend: String) -> Dictionary:
	var id := spend.get_slice(":", 1)
	return Town.project(id)["cost"]["items"] if spend.begins_with("project:") else Economy.recipe(id).get("needs", {})


func _orders(of: Array) -> Array:
	if of.size() < 2:
		return [of]
	var out: Array = []
	for first: String in of:
		for rest: Array in _orders(of.filter(func(other: String) -> bool: return other != first)):
			out.append([first] + rest)
	return out


func test_each_hamlet_project_brings_a_perk() -> void:
	for entry: Dictionary in Town.age(1)["projects"]:
		assert_true(entry.has("perk"), "%s says what it brings" % entry["id"])
	# In the Ashes, before anything is rebuilt.
	state.settlement.town_tier = 0
	assert_eq(state.trade.sale_multiplier("odo"), 1.0)
	state.settlement.projects.assign(["odos_store", "hildas_forge", "vexs_brewery", "the_inn"])
	assert_almost_eq(state.trade.sale_multiplier("odo"), 1.1, 0.0001, "Odo pays a tenth more")
	assert_eq(state.trade.sale_multiplier("smith"), 1.0, "only Odo")
	var sword := InventoryState.create_gear("rusty_sword")
	var full := Economy.forge_cost_for("rusty_sword", 0, 1)
	assert_eq(state.trade.forge_price(sword, 1, false), roundi(full * 0.9), "Hilda forges a tenth cheaper")


func test_a_night_at_the_rebuilt_inn_leaves_you_rested() -> void:
	state.settlement.town_tier = 0
	state.pack.gold = 100
	state.hero.hp = 1
	state.upkeep.rest_at_inn()
	assert_eq(int(state.settlement.house.get("rested", 0)), 0, "no inn, no rest worth the name")
	state.settlement.projects.assign(["the_inn"])
	state.hero.hp = 1
	state.upkeep.rest_at_inn()
	assert_eq(int(state.settlement.house.get("rested", 0)), int(Town._data()["rested"]["innFights"]))


## Everyone's own look is test_faces' (PIX-405); these two once wore one sheet.
func test_no_two_people_on_a_map_share_a_face() -> void:
	var looks := {}
	for person: Dictionary in Npcs.people():
		looks[person["id"]] = person["look"]
	assert_ne(looks["villager_ana"], looks["settler_iva"], "Ana and Iva, side by side in town")
