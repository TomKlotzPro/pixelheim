extends GutTest
## Combat rules, ported from src/game/combat, hero/{character,mastery,
## skillTree}.ts and the battle engine's victory/defeat. Every number in the
## *_match_the_web tests was printed from the web functions with the same
## scripted dice (Math.random replaced by the sequences below).

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())


## A loaded die: returns the values in order, then 0.5 forever.
func _dice(values: Array) -> Callable:
	var sequence := values.duplicate()
	return func() -> float: return sequence.pop_front() if not sequence.is_empty() else 0.5


## A level-1 warrior with a rusty sword and leather armor, like the reference.
func _warrior() -> Array:
	var hero := HeroState.create("T", "warrior")
	var pack := InventoryState.new()
	var sword := InventoryState.create_gear("rusty_sword")
	var armor := InventoryState.create_gear("leather_armor")
	pack.gear.assign([sword, armor])
	pack.equipped = {"weapon": sword["uid"], "body": armor["uid"]}
	return [hero, pack]


## The web's packs, but for the wolves PIX-143 sets in the forest and marsh
## (the night's own packs, PIX-252, are test_night_packs').
func test_spawn_species() -> void:
	var expected := "ash_1=orc ash_2=orc ash_3=orc ash_4=wyvern forest_1=slime forest_2=goblin forest_3=wolf marsh_1=skeleton marsh_2=ghost marsh_3=wolf deep_1=troll deep_2=troll deep_3=troll deep_4=golem mire_1=ghost mire_2=skeleton mire_3=ghost mire_4=skeleton"
	var got: Array[String] = []
	for map_id in ["overworld", "deepwood", "mirefen"]:
		var map := MapData.load_by_id(map_id)
		for spawn: Dictionary in Bestiary.spawns_on(map_id):
			if Packs.of_the_night(spawn):
				continue
			var cell := Vector2i(spawn["x"], spawn["y"])
			got.append("%s=%s" % [spawn["id"], Bestiary.species_of(spawn, map.region_at(cell))])
	assert_eq(" ".join(got), expected)


func test_elites_match_the_web() -> void:
	var orc := Bestiary.spawn("orc", true)
	assert_eq(orc["name"], "Elite Orc Raider")
	# PIX-186: an elite's health grows 2.25 times for real time (the web's 1.5 made it 63),
	# and PIX-377's scale at its level on top (about 5.08 at level 5 since
	# step 2 eased the taper in, 5.5 before: 95 before either).
	assert_eq([orc["hp"], orc["attack"], orc["defense"], orc["xp"], orc["gold"]], [480, 21, 5, 45, 33])


func test_hero_damage_matches_the_web() -> void:
	var w := _warrior()
	assert_eq(Bestiary.hero_attack_damage(w[0], w[1], Bestiary.spawn("orc"), false, _dice([0.5])), 9)
	# PIX-185: armour takes a share, not a flat cut (the web's was 7).
	assert_eq(Bestiary.hero_attack_damage(w[0], w[1], Bestiary.spawn("orc"), false, _dice([0.0])), 8)
	assert_eq(Bestiary.hero_attack_damage(w[0], w[1], Bestiary.spawn("slime"), false, _dice([0.99])), 15)


func test_an_inspired_crit_matches_the_web() -> void:
	var ranger := HeroState.create("R", "ranger")
	ranger.skill_nodes.append("ranger_trailblazer")
	ranger.path = ["beastmaster"]
	var pack := InventoryState.new()
	var bow := InventoryState.create_gear("hunting_bow")
	pack.gear.assign([bow])
	pack.equipped = {"weapon": bow["uid"]}
	assert_eq(Bestiary.hero_attack_damage(ranger, pack, Bestiary.spawn("wolf"), true, _dice([0.05, 0.5])), 21)
	var passives := HeroRules.passives(ranger, pack)
	assert_eq(passives["carryBonus"], 35, "the path's and the skill's")
	assert_almost_eq(passives["critChance"], 0.0, 0.0001)
	assert_true(passives["poisonResist"])
	assert_false(passives["stunResist"])


## PIX-185: a hit of 14 against DEF 8 loses 10/(14+10) of itself (the web
## cut it flat to 6, and a slime's to 1 whatever the armour).
func test_armor_turns_aside_a_share_of_monster_hits() -> void:
	var w := _warrior()
	assert_eq(HeroRules.total_defense(w[0], w[1]), 8)
	assert_eq(Bestiary.monster_attack_damage(Bestiary.spawn("orc"), w[0], w[1], _dice([0.5])), 8)
	assert_eq(Bestiary.monster_attack_damage(Bestiary.spawn("slime"), w[0], w[1], _dice([0.5])), 2)


## PIX-141: the curve climbs (46, 70, 102...), a level banks 3 stat points
## and heals half, not all.
func test_level_ups_climb_the_curve_and_heal_half() -> void:
	var hero := HeroState.create("L", "warrior")
	hero.xp = 200
	hero.hp = 1
	assert_eq(HeroRules.apply_level_ups(hero), 2)
	assert_eq([hero.level, hero.xp, hero.xp_to_next, hero.stats["maxHp"]], [3, 84, 102, 56])
	assert_eq([hero.stat_points, hero.skill_points], [6, 2])
	assert_eq(hero.hp, 1 + 25 + 28, "half of each new max, not a refill")
	var ranked := HeroState.create("L", "warrior")
	ranked.level = 4
	ranked.xp_to_next = HeroState.xp_to_next_for(4)
	ranked.xp = ranked.xp_to_next
	HeroRules.apply_level_ups(ranked)
	assert_eq([ranked.level, ranked.skill_points], [5, 2], "a new rank pays a bonus point")


func test_drops_match_the_web() -> void:
	var pool: Array = Bestiary.drop_pool(7)["gearIds"]
	var middle: String = pool[floori(0.5 * pool.size())]  # the pool grows with each new piece
	var gear := Bestiary.roll_drop(7, "elite", _dice([0.1, 0.2, 0.5, 0.05, 0.9]))
	assert_eq(gear["kind"], "gear")
	assert_eq([gear["gear"]["itemId"], gear["gear"]["rarity"], gear["gear"]["bonus"]], [middle, "epic", 5])
	assert_eq(Bestiary.roll_drop(1, "normal", _dice([0.1, 0.9, 0.5])), {"kind": "stack", "itemId": "apple"})
	assert_eq(Bestiary.roll_drop(1, "normal", _dice([0.3])), {}, "no drop")


func test_mastery_announces_a_crossed_tier() -> void:
	state.hero.mastery = {"beasts": 9}
	state.roll = _dice([0.99, 0.99])  # no drop, no forage
	var log: Array = state.spoils.defeat_monster(Bestiary.wild(Bestiary.spawn("wolf")), "forest", "forest_2", 1)["lines"]
	assert_eq(log[0], "Mastery: Beast Slayer I. +5% damage against beasts.")
	assert_almost_eq(Bestiary.mastery_bonus(state.hero.mastery, "slime"), 0.05, 0.0001)


## PIX-178: rent fills a till by the day now, not a line on every kill.
func test_a_kill_pays_xp_and_gold_and_clears_the_spawn() -> void:
	state.settlement.properties.assign(["town_shop"])
	state.settlement.bard_song = true
	state.roll = _dice([0.99, 0.99])
	var wolf := Bestiary.wild(Bestiary.spawn("wolf"))
	var slain := []
	state.monster_slain.connect(func(id: String) -> void: slain.append(id))
	var won: Dictionary = state.spoils.defeat_monster(wolf, "forest", "forest_2", 1)
	var log: Array = won["lines"]
	assert_false(log.any(func(line: String) -> bool: return line.begins_with("Rent")), "no rent line per kill")
	# PIX-245: the XP and gold float over the wolf, not in the log.
	assert_eq([won["gains"]["xp"], won["gains"]["gold"]], [7, 9], "a wolf above a new hero pays a little more (PIX-189; a quarter of a kill in the fields, PIX-294)")
	assert_true(log.is_empty(), "nothing to read for a plain kill: %s" % [log])
	assert_eq(state.hero.xp, 7)
	assert_eq(state.pack.gold, 30 + 9)
	assert_eq(state.world.slain, ["forest_2"])
	assert_eq(slain, ["wolf"])
	assert_eq(state.settlement.bard_song, false, "the song fades with the fight")


func test_foraging_and_drops_land_in_the_pack() -> void:
	# drop: chance yes, stack, apple; forage: yes
	state.roll = _dice([0.1, 0.9, 0.5, 0.1])
	var won: Dictionary = state.spoils.defeat_monster(Bestiary.wild(Bestiary.spawn("slime")), "forest", "", 1)
	assert_eq(state.pack.items["apple"], 1)
	assert_eq(state.pack.items["forest_herb"], 1)
	# PIX-245: the drop and the herbs float up from the slime.
	assert_eq(won["gains"]["items"], [
		{"id": "apple", "count": 1, "rarity": "common", "name": "Apple"},
		{"id": "forest_herb", "count": 1, "rarity": "common", "name": "Forest Herb"},
	])
	assert_true(won["lines"].is_empty(), "no forage line: %s" % [won["lines"]])
	assert_eq(state.hero.jobs["foraging"]["xp"], 0, "herbs are learnt with Hessa, not by the handful")


## Tom: too many materials fell, and the pack was soon past what one can carry.
## A pack of three leaves one or two, and fifteen foes of anywhere weigh less than
## a fifth of what a mage carries.
func test_what_falls_leaves_room_in_the_pack() -> void:
	state.new_game("Robin", "mage")
	var carries := Skills.carry_capacity(state.hero, state.pack)
	var materials := Bestiary.region_materials()
	for region_id: String in materials:
		var found := Bestiary.forage_chance(10)
		var heavy := found * int(Catalog.item(materials[region_id])["weight"])
		var mix: Array = Bestiary.region(region_id)["monsters"]
		var all: int = mix.reduce(func(sum: int, one: Dictionary) -> int: return sum + int(one["weight"]), 0)
		for one: Dictionary in mix:
			for carried: Dictionary in Bestiary.drops_of(one["monsterId"]):
				var often := float(carried["chance"]) * int(one["weight"]) / all
				found += often
				heavy += often * int(Catalog.item(carried["itemId"])["weight"])
		assert_lt(found * 3.0, 2.3, "%s: a pack of three" % region_id)
		assert_lt(heavy * 15.0, carries / 5.0, "%s: fifteen foes" % region_id)


## What somebody waits for still falls for sure, until there is enough of it.
func test_a_material_asked_for_falls_for_sure() -> void:
	state.roll = func() -> float: return 0.99
	var wants: Dictionary = Quests.all().filter(func(quest: Dictionary) -> bool: return quest["objective"].get("itemId", "") == "grave_moss")[0]
	state.progression.quests[wants["id"]] = {"progress": 0, "done": false}
	for felled in 5:
		state.spoils.defeat_monster(Bestiary.wild(Bestiary.spawn("ghost")), "mire", "", 1)
	assert_eq(state.pack.items.get("grave_moss", 0), int(wants["objective"]["count"]))


func test_the_manor_garden_ripens_on_the_sixth_win() -> void:
	state.settlement.house["owned"] = true
	state.settlement.house["tier"] = 3
	state.settlement.house["gardenWins"] = 5
	state.roll = _dice([0.99, 0.99])
	var log: Array = state.spoils.defeat_monster(Bestiary.spawn("slime"), "", "", 1)["lines"]
	assert_has(log, "Your garden ripens: 2\u00a0×\u00a0Forest Herb.", "PIX-179: herbs and reeds for the cauldron")
	assert_eq(state.settlement.house["gardenWins"], 0)
	assert_eq(state.settlement.house["gardenHarvests"], 1)


func test_defeat_wakes_the_hero_at_the_inn() -> void:
	state.settlement.town_tier = 1
	state.settlement.bard_song = true
	assert_false(state.upkeep.hurt(5))
	assert_true(state.upkeep.hurt(999))
	assert_eq(state.hero.hp, 0)
	var inn: Dictionary = state.upkeep.wake_at_inn()
	assert_eq([inn["mapId"], inn["x"], inn["y"]], ["town_inn", 3, 3])
	assert_true(RoomArt.placed("town_inn", "bed_plain").has_point(Vector2i(2, 3)), "up beside the bed they lay in")
	assert_eq(HeroArt.abed(state.upkeep.hero_clad()).get_size(), Vector2(HeroArt.CELL * HeroArt.NIGHT.size(), HeroArt.CELL), "in the shirt they sleep in")
	assert_eq(state.hero.hp, state.hero.stats["maxHp"])
	assert_eq(state.settlement.bard_song, false)


## In the Ashes (PIX-146) the inn is rubble: Sela's tent on the square,
## the hero beside it, not on it (PIX-347).
func test_in_the_ashes_the_hero_wakes_by_selas_tent() -> void:
	state.settlement.town_tier = 0
	var inn: Dictionary = state.upkeep.wake_at_inn()
	var beside := Town.ashes_wake()
	assert_eq([inn["mapId"], inn["x"], inn["y"]], ["town", beside["x"], beside["y"]])


## PIX-188: readable danger.
func test_a_foe_shows_its_level_coloured_by_the_gap() -> void:
	assert_eq(Bestiary.level_of(Bestiary.spawn("imp")), 14)
	assert_eq(Bestiary.level_of(Bestiary.spawn("slime", false, 11)), 12, "a lifted slime is its lifted level")
	for level: int in {14: "far", 6: "above", 5: "match", 1: "below"}:
		var gap := Bestiary.gap(level, 5)
		assert_eq(gap, {14: "far", 6: "above", 5: "match", 1: "below"}[level], "level %d met at 5" % level)
		assert_not_null(HudArt.texture("rank_" + gap), "its seal")


func test_the_codex_remembers_each_kind_and_the_level_it_was_met_at() -> void:
	state.roll = _dice([0.99, 0.99, 0.99, 0.99])
	state.spoils.defeat_monster(Bestiary.spawn("slime", false, 11), "", "", 1)
	assert_eq(int(state.progression.met["slime"]), 12)
	assert_false(state.progression.met.has("king_slime"), "one slime doesn't reveal its family")
	var saved := {}
	state.progression.write_into(saved)
	assert_eq(int(saved["met"]["slime"]), 12)


## PIX-205: every class starts with a weapon for its own best stat, and a
## healer's first night says how to fight without a striking skill.
func test_every_class_starts_on_its_best_stat() -> void:
	for role_id: String in ["warrior", "mage", "rogue", "cleric", "ranger", "paladin", "necromancer"]:
		var base: Dictionary = Catalog.role(role_id)["baseStats"]
		var best := "strength"
		for stat: String in ["dexterity", "intelligence"]:
			if int(base[stat]) > int(base[best]):
				best = stat
		var weapon := Catalog.item(GameStateScript.STARTER_WEAPONS.get(role_id, "rusty_sword"))
		assert_eq(weapon.get("scaling", "strength"), best, "%s starts on %s" % [role_id, best])
	var cleric: Node = autofree(GameStateScript.new())
	cleric.new_game("Mira", "cleric")
	assert_true(cleric.questing.first_skill_heals())
	assert_false("your skill)" in Prologue.objective(Prologue.EMBERS, 0, true), "Mend is no weapon")
	assert_true("your skill)" in Prologue.objective(Prologue.EMBERS, 0, false))
