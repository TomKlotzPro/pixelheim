extends GutTest
## Gear with a quirk (PIX-621): worn gear adds passives. A set's five pieces
## carry one (gone with four), an epic drop rolls one from the short list,
## each named monster's drop carries its own, and the card says it in a line.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const SET_QUIRKS := {
	"oilskin": "quick_roll", "blackiron": "steadfast", "warden": "first_block", "frostweave": "chill",
	"greenwood": "soft_step", "fenlight": "grave_tithe", "nightjar": "shadowstep", "emberforged": "ember",
	"starweave": "runed", "crownsguard": "beside", "dragonscale": "fire_proof", "dawnwatch": "moonlit",
}

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.world.map_id = "town_shop"


func _wear(item_id: String, rarity := "common") -> Dictionary:
	var piece := InventoryState.create_gear(item_id, rarity, func() -> float: return 0.0)
	state.pack.gear.append(piece)
	state.upkeep.equip(piece["uid"])
	return piece


func _passives() -> Dictionary:
	return HeroRules.passives(state.hero, state.pack)


func test_every_quirk_is_a_line_and_a_passive_the_rules_know() -> void:
	var all: Dictionary = Economy.quirks()["all"]
	for quirk_id: String in all:
		assert_ne(String(all[quirk_id]["line"]), "", quirk_id)
		assert_false(all[quirk_id]["passive"].is_empty(), "%s does something" % quirk_id)
		for key: String in all[quirk_id]["passive"]:
			assert_has(HeroRules.NO_PASSIVES, key, "%s: %s" % [quirk_id, key])
	for quirk_id: String in Economy.quirks()["epic"]:
		assert_has(all, quirk_id)
	# Every quirk the catalogue names is in the table.
	for item_id: String in Catalog._data()["items"]:
		if Catalog.item(item_id).has("quirk"):
			assert_has(all, Catalog.item(item_id)["quirk"], item_id)


func test_a_sets_quirk_is_worn_with_five_pieces_and_gone_with_four() -> void:
	for set_id: String in Catalog._data()["sets"]:
		var quirk: String = Catalog.armour_set(set_id)["bonuses"]["5"].get("quirk", "")
		assert_eq(quirk, SET_QUIRKS.get(set_id, ""), "%s has its quirk" % set_id)
		state.pack.gear.clear()
		state.pack.equipped.clear()
		var pieces: Array = Catalog.armour_set(set_id)["pieces"]
		for item_id: String in pieces.slice(0, 4):
			_wear(item_id)
		assert_does_not_have(state.pack.worn_quirks(), quirk, "%s: four pieces, no quirk" % set_id)
		assert_true(_passives() == HeroRules.passives(state.hero, InventoryState.new()), "%s: four pieces change no passive" % set_id)
		var last := _wear(pieces[4])
		assert_has(state.pack.worn_quirks(), quirk, "%s: five pieces" % set_id)
		assert_true(_passives() != HeroRules.passives(state.hero, InventoryState.new()), "%s: the fifth changes one" % set_id)
		state.upkeep.unequip(Catalog.item(last["itemId"])["slot"])
		assert_does_not_have(state.pack.worn_quirks(), quirk, "%s: taken off, gone" % set_id)


func test_what_each_set_does() -> void:
	var bare := _passives()
	for item_id: String in Catalog.armour_set("oilskin")["pieces"]:
		_wear(item_id)
	assert_almost_eq(float(_passives()["dodgeCooldown"]), float(bare["dodgeCooldown"]) + 0.2, 0.001, "Oilskin: a quicker roll")
	for item_id: String in Catalog.armour_set("blackiron")["pieces"]:
		_wear(item_id)
	assert_true(_passives()["noStagger"], "Blackiron: no stagger")
	assert_false(state.upkeep.wards(100.0), "Blackiron wards nothing")
	for item_id: String in Catalog.armour_set("warden")["pieces"]:
		_wear(item_id)
	assert_true(state.upkeep.wards(200.0), "Warden: a fight's first blow blocked")
	assert_false(state.upkeep.wards(201.0), "its second lands")
	for item_id: String in Catalog.armour_set("frostweave")["pieces"]:
		_wear(item_id)
	assert_eq(_passives()["attackInflict"]["kind"], "stun", "Frostweave: blows that chill a foe still")


func test_whoever_fights_beside_the_crowns_own_hits_a_tenth_harder() -> void:
	var middling := func() -> float: return 0.5
	var before := HeroRules.beside(100.0, 0, state.hero, state.pack, middling)
	for item_id: String in Catalog.armour_set("crownsguard")["pieces"]:
		_wear(item_id)
	assert_eq(before, 100)
	assert_eq(HeroRules.beside(100.0, 0, state.hero, state.pack, middling), 110)


func test_fire_never_takes_on_the_dragons_own_scales() -> void:
	var fire := {"kind": "burn", "chance": 1.0, "turns": 2, "power": 3}
	var surely := func() -> float: return 0.0
	assert_true(Ailments.new().inflict(fire, surely, HeroRules.passives(state.hero, state.pack)))
	for item_id: String in Catalog.armour_set("dragonscale")["pieces"]:
		_wear(item_id)
	assert_false(Ailments.new().inflict(fire, surely, HeroRules.passives(state.hero, state.pack)))


func test_an_epic_rolls_one_quirk_from_the_list() -> void:
	var pool: Array = Economy.quirks()["epic"]
	var seen := {}
	for i in pool.size():
		var value := (i + 0.5) / pool.size()
		var piece := InventoryState.create_gear("iron_sword", "epic", func() -> float: return value)
		assert_has(pool, piece["quirk"])
		seen[piece["quirk"]] = true
	assert_eq(seen.size(), pool.size(), "every quirk of the list can come up")
	assert_has(pool, InventoryState.create_gear("iron_sword", "epic", func() -> float: return 0.9999)["quirk"], "the top of the roll")
	for rarity: String in ["common", "fine"]:
		assert_false(InventoryState.create_gear("iron_sword", rarity, func() -> float: return 0.5).has("quirk"), "%s rolls none" % rarity)
	# A piece whose item or set has its own keeps to that one.
	assert_false(InventoryState.create_gear("greymaw_hood", "epic").has("quirk"))
	assert_false(InventoryState.create_gear("oilskin_hood", "epic").has("quirk"))


func test_a_rolled_quirk_works_once_worn_and_counts_once() -> void:
	var bare := float(_passives()["critChance"])
	var keen: Dictionary = Economy.quirks()["all"]["keen"]["passive"]
	var sword := _wear("iron_sword", "epic")
	sword["quirk"] = "keen"
	assert_almost_eq(float(_passives()["critChance"]), bare + float(keen["critChance"]), 0.0001)
	var armor := _wear("leather_armor", "epic")
	armor["quirk"] = "keen"
	assert_almost_eq(float(_passives()["critChance"]), bare + float(keen["critChance"]), 0.0001, "the same quirk twice counts once")


func test_a_rolled_quirk_is_saved_with_its_piece() -> void:
	var sword := _wear("iron_sword", "epic")
	var saved: Dictionary = SaveCodec.from_file(SaveCodec.to_file(state.to_dict()))
	assert_eq(saved["gear"][-1]["uid"], sword["uid"])
	assert_eq(saved["gear"][-1]["quirk"], sword["quirk"])


func test_each_named_drop_carries_its_quirk() -> void:
	var seen := {}
	for named_id: String in Bestiary._data()["named"]:
		var item := Catalog.item(Bestiary._data()["named"][named_id]["drop"])
		if not item.has("slot"):
			continue
		var quirk := String(item.get("quirk", ""))
		assert_ne(quirk, "", "%s carries a quirk" % item["name"])
		assert_false(seen.has(quirk), "%s: a quirk of its own" % item["name"])
		seen[quirk] = true
	assert_eq(seen.size(), 9)


func test_wolves_stand_before_greymaws_hood() -> void:
	assert_false(_passives()["wolvesStand"])
	_wear("greymaw_hood")
	assert_true(_passives()["wolvesStand"])


func test_the_card_says_the_quirk_in_one_line() -> void:
	assert_eq(InventoryState.quirk_line("greymaw_hood"), Economy.quirks()["all"]["wolf_kin"]["line"])
	assert_eq(InventoryState.quirk_line("oilskin_hood"), Text.t("Whole set: %s") % Economy.quirks()["all"]["quick_roll"]["line"])
	assert_eq(InventoryState.quirk_line("iron_sword"), "", "a plain piece has none")
	assert_eq(InventoryState.quirk_line("iron_sword", {"itemId": "iron_sword", "quirk": "fleet"}), Economy.quirks()["all"]["fleet"]["line"])
	for quirk_id: String in Economy.quirks()["all"]:
		var line := String(Economy.quirks()["all"][quirk_id]["line"])
		assert_false("\n" in line, quirk_id)
		assert_lt(line.length(), 40, "%s: short enough for a card's line" % quirk_id)
