extends GutTest
## The trees (Tom, 30 December: « avoir un vrai arbre de compétence cohérent
## avec le niveau, la classe, la voie choisie »): a craft every hero of a
## class learns, and a path's own two boughs, which no other path learns; a
## point earned always has something to buy (PIX-233); passives that do
## something in a real-time fight (PIX-190), a dock the hero sets, and a fifth
## rank at 20.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const Whole := preload("res://test/whole_tree.gd")

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())


func _hero(role: String, level: int, nodes: Array = []) -> HeroState:
	var hero := HeroState.create("T", role)
	hero.level = level
	hero.skill_nodes.append_array(nodes)
	return hero


## Every path of every class: [role, path].
func _paths() -> Array:
	var out := []
	for role: String in Bestiary._data()["skillTrees"]:
		for path: String in Whole.paths(role):
			out.append([role, path])
	return out


func test_every_path_has_a_craft_and_two_boughs_of_its_own() -> void:
	assert_eq(_paths().size(), 16, "four schools for a mage, two paths for the others")
	for walked: Array in _paths():
		var own := Skills.grown(walked[0], walked[1])
		assert_eq(own.size(), 18, "%s: three boughs of six" % walked[1])
		var places := {}
		for entry: Dictionary in own:
			places[[int(entry["branch"]), int(entry["tier"])]] = entry
			assert_eq(entry.get("path", ""), "" if int(entry["branch"]) == 1 else walked[1], "%s: the craft in the middle, the path's either side" % entry["id"])
			if entry.has("requires"):
				var above: Dictionary = Catalog.one(own, entry["requires"])
				assert_false(above.is_empty(), "%s follows a skill of the same tree" % entry["id"])
				assert_eq(above["branch"], entry["branch"], entry["id"])
				assert_lte(Skills.tier_level(above), Skills.tier_level(entry), "%s opens no sooner than what it follows" % entry["id"])
			if entry["kind"] == "upgrade":
				assert_eq(Catalog.one(own, Skills.bettered(entry)).get("kind"), "active", "%s betters a skill of the same tree" % entry["id"])
		assert_eq(places.size(), 18, walked[1])


## « Une voie feu, on me propose des sorts de glace »: never again.
func test_no_path_learns_what_another_does() -> void:
	for walked: Array in _paths():
		state.new_game("Robin", walked[0])
		var hero: HeroState = state.hero
		hero.level = 25
		hero.skill_points = 60
		hero.path = [walked[1]]
		_spend_everything(state)
		assert_true(Skills.tree_whole(hero), walked[1])
		for entry: Dictionary in Skills.tree(walked[0]):
			var own: bool = entry.get("path", walked[1]) == walked[1]
			assert_eq(entry["id"] in hero.skill_nodes, own, "%s: %s" % [walked[1], entry["id"]])


## Every path strikes a crowd and mends its hero, before the middle of the
## climb.
func test_every_path_strikes_a_crowd_and_mends() -> void:
	for walked: Array in _paths():
		var hero := _hero(walked[0], 20)
		Whole.learn(hero, walked[1])
		var known := Skills.hero_skills(hero)
		var crowd := known.filter(func(skill: Dictionary) -> bool: return skill.get("area", false) or skill.has("chain") or skill.has("summon"))
		assert_gte(crowd.size(), 2, "%s against several" % walked[1])
		var mends := known.filter(func(skill: Dictionary) -> bool: return skill["kind"] == "heal" or skill.has("drain") or skill.has("mends"))
		assert_gte(mends.size(), 1, "%s mends" % walked[1])


func test_every_skill_has_its_icon() -> void:
	for role: String in Bestiary._data()["skillTrees"]:
		for entry: Dictionary in Skills.tree(role):
			if entry["kind"] == "active":
				assert_not_null(ItemIcons.skill(entry["skill"]["name"]), entry["skill"]["name"])


func test_no_passive_does_nothing() -> void:
	var sources: Array = Bestiary._data()["pathNodes"].map(func(node: Dictionary) -> Dictionary: return node.get("passive", {}))
	for role: String in Bestiary._data()["skillTrees"]:
		for entry: Dictionary in Skills.tree(role):
			if entry.has("passive"):
				sources.append(entry["passive"])
	for effects: Dictionary in sources:
		for key: String in effects:
			assert_true(HeroRules.NO_PASSIVES.has(key), "%s is a passive the game plays" % key)
	var flee := RegEx.create_from_string("\\bflee\\b")
	assert_null(flee.search(JSON.stringify(Bestiary._data()["skillTrees"]).to_lower()), "no node promises a flee")
	assert_null(flee.search(JSON.stringify(Bestiary._data()["pathNodes"]).to_lower()), "no path does")
	assert_false("flee" in Skills.BLURBS["dexterity"])


func test_quick_feet_and_a_dodge_that_sets_up_a_crit() -> void:
	var rogue := _hero("rogue", 17, ["rogue_fleet_foot", "rogue_ghostwalk", "rogue_smoke_and_mirrors", "rogue_nightrunner"])
	rogue.path = ["trickster"]
	var passives := HeroRules.passives(rogue, InventoryState.new())
	assert_almost_eq(float(passives["moveSpeed"]), 0.3, 0.001, "the skills' and the path's")
	assert_almost_eq(float(passives["dodgeCooldown"]), 0.33, 0.001)
	assert_true(passives["dodgeCrit"])
	rogue.path = ["trickster", "phantom_jester", "unseen"]
	passives = HeroRules.passives(rogue, InventoryState.new())
	assert_almost_eq(float(passives["moveSpeed"]), 0.35, 0.001, "the deepest path step adds its own")
	assert_almost_eq(float(passives["dodgeCooldown"]), 0.58, 0.001)
	assert_lte(float(passives["dodgeCooldown"]), HeroRules.MAX_DODGE_CUT, "a dodge only so much sooner")
	# A sure crit: the extra chance the player passes after a priming dodge.
	var pack := InventoryState.new()
	var dull := Bestiary.hero_attack_damage(rogue, pack, Bestiary.spawn("slime"), false, func() -> float: return 0.5, 0.0, 0.0)
	var primed := Bestiary.hero_attack_damage(rogue, pack, Bestiary.spawn("slime"), false, func() -> float: return 0.5, 0.0, 1.0)
	assert_gt(primed, dull)


func test_blessed_heals_and_sharper_skills() -> void:
	var pack := InventoryState.new()
	var cleric := _hero("cleric", 13, ["cleric_mend_2", "cleric_martyr", "cleric_divine_word"])
	cleric.path = ["oracle"]
	var mend: Dictionary = Skills.hero_skills(cleric)[0]
	var plain := Skills.heal_power(cleric, pack, mend)
	var whole := Skills.skill_power(cleric, pack, mend) + int(mend["flat"])
	assert_eq(plain, roundi(whole * 1.1), "the Oracle's own")
	cleric.skill_nodes.append("cleric_blessed_hands")
	assert_eq(Skills.heal_power(cleric, pack, mend), roundi(whole * 1.35))
	var mage := _hero("mage", 13)
	var bolt: Dictionary = Skills.hero_skills(mage)[0]
	var even := func() -> float: return 0.5
	var before := Bestiary.hero_skill_damage(mage, pack, bolt, Bestiary.spawn("slime"), even)
	mage.skill_nodes.append("mage_spellweaver")
	assert_gt(Bestiary.hero_skill_damage(mage, pack, bolt, Bestiary.spawn("slime"), even), before)


func test_the_new_skills_sweep_and_drain() -> void:
	assert_true(Skills.node("warrior", "warrior_cleave")["skill"].get("area", false), "Cleave strikes every foe in reach")
	assert_almost_eq(float(Skills.node("necromancer", "necromancer_drain_life")["skill"]["drain"]), 0.5, 0.001)


func test_the_dock_keeps_its_keys() -> void:
	state.new_game("Robin", "cleric")
	var hero: HeroState = state.hero
	hero.level = 17
	hero.skill_points = 40
	assert_eq(Skills.dock_keys(hero), ["cleric_mend", "", "", "", "", ""], "a new hero's one skill, on key 1")
	var learned := []
	state.skill_learned.connect(func(entry: Dictionary, key: int) -> void: learned.append([entry["id"], key]))
	assert_true(state.training.buy_skill_node("cleric_smite"))
	assert_true(state.training.choose_path("templar"))
	assert_eq(Skills.dock_keys(hero).slice(0, 3), ["cleric_mend", "cleric_smite", "path"], "the signature takes the next free key")
	for node_id in ["cleric_smite_2", "cleric_sanctuary", "cleric_shield_of_faith", "cleric_aegis", "cleric_serenity", "cleric_blessed_arms"]:
		assert_true(state.training.buy_skill_node(node_id), node_id)
	assert_eq(Skills.dock_keys(hero), ["cleric_mend", "cleric_smite", "path", "cleric_sanctuary", "cleric_shield_of_faith", "cleric_blessed_arms"], "and so does each new skill")
	assert_eq(learned.back(), ["cleric_blessed_arms", 6])
	assert_true(state.training.buy_skill_node("cleric_holy_nova"))
	assert_eq(learned.back(), ["cleric_holy_nova", 0], "all six keys taken: it waits off the dock")
	assert_false(Skills.docked(hero).any(func(skill: Dictionary) -> bool: return skill.get("key", "") == "cleric_holy_nova"))
	assert_true(state.training.dock_skill("cleric_holy_nova", 1))
	assert_eq(Skills.dock_keys(hero).slice(0, 2), ["cleric_mend", "cleric_holy_nova"], "Smite makes room")
	assert_true(state.training.dock_skill("cleric_mend", 1))
	assert_eq(Skills.dock_keys(hero).slice(0, 2), ["cleric_holy_nova", "cleric_mend"], "two keys trade places")
	assert_false(state.training.dock_skill("warrior_cleave", 0), "only a skill the hero knows")
	hero.level = 20
	assert_true(state.training.choose_path("dawn_crusader"))
	assert_eq(Skills.dock_keys(hero)[2], "path", "a deeper step keeps the signature's key")
	assert_eq(HeroState.from_dict(hero.to_dict()).skill_dock, hero.skill_dock, "the dock is saved")
	state.world.map_id = "town"
	state.pack.gold = 9999
	assert_true(state.training.forget_skills())
	assert_eq(Skills.dock_keys(hero)[0], "", "a forgotten skill leaves its key empty")
	assert_eq(Skills.docked(hero)[1]["key"], "cleric_mend")


func test_points_find_a_use_past_ten() -> void:
	# The points a level-19 hero has earned, against the nodes there are to buy.
	var hero := HeroState.create("T", "warrior")
	hero.xp = 0
	for level in range(2, 20):
		hero.xp += hero.xp_to_next
		HeroRules.apply_level_ups(hero)
	assert_eq(hero.level, 19)
	var buyable := Skills.grown("warrior", "warlord").size() - 1
	assert_between(hero.skill_points - buyable, 0, 4, "a few to spare, not ten")


func test_twenty_is_the_fifth_rank() -> void:
	var hero := HeroState.create("T", "warrior")
	hero.level = 19
	hero.xp_to_next = HeroState.xp_to_next_for(19)
	hero.xp = hero.xp_to_next
	hero.path = ["juggernaut", "bastion", "unbroken"]
	HeroRules.apply_level_ups(hero)
	assert_eq(hero.skill_points, 2, "a rank's bonus point")
	assert_eq(HeroRules.rank_index(20), 4)
	assert_eq(Ranks.pending_tier(hero), 0, "the path was walked at 15: no step left")


## PIX-207: points with nothing to buy don't nag.
func test_spare_points_wait_without_nagging() -> void:
	var hero := HeroState.create("T", "warrior")
	hero.level = 20
	hero.skill_points = 3
	assert_true(Skills.can_spend(hero), "a whole tree still to learn")
	Whole.learn(hero)
	# PIX-217: a whole tree's points go beyond it, until those ranks are full too.
	assert_true(Skills.can_spend(hero), "a whole tree: the points buy ranks beyond it")
	for track: Dictionary in Skills.beyond_tracks():
		hero.beyond[track["id"]] = int(track["cap"])
	assert_false(Skills.can_spend(hero), "all learned: the points wait quietly")
	assert_true(Town.trophy_stat_delta("lich_crown").has("endurance"), "the Lich Crown's every stat includes END")


## PIX-233: a point earned always has something to buy (Tom, 30 December:
## « des fois t'as plein de points et tu peux rien prendre »). A hero of every
## path climbs from level 1 to 25, walking each step as its rank comes and
## buying all they can - every node open to them, then ranks beyond the whole
## tree - and no level leaves a point over.
func test_every_point_earned_has_something_to_buy() -> void:
	for walked: Array in _paths():
		var role: String = walked[1]
		var game: Node = autofree(GameStateScript.new())
		game.new_game("T", walked[0])
		var hero: HeroState = game.hero
		for level in range(1, 26):
			if level > 1:
				hero.xp = hero.xp_to_next
				game.spoils.grant_levels()
			assert_eq(hero.level, level)
			if Ranks.pending_tier(hero) > 0:
				assert_true(game.training.choose_path(role if level == 5 else String(Ranks.path_choices(hero)[0]["id"])))
			if level in [6, 8, 10, 12]:
				var open := Skills.own(hero).filter(func(entry: Dictionary) -> bool: return Skills.can_buy(hero, entry))
				assert_gte(open.size(), 2, "%s at level %d: a choice" % [role, level])
			_spend_everything(game)
			assert_true(hero.skill_points == 0 or Skills.all_learned(hero), "%s at level %d: %d point(s) and nothing to buy" % [role, level, hero.skill_points])
			if level == 15:
				assert_true(Skills.tree_whole(hero), "%s: the whole tree by 15" % role)
			if level == 16:
				assert_eq(hero.beyond.values().reduce(func(sum: int, rank: int) -> int: return sum + rank, 0), 1, "%s: the ranks beyond take 16's point" % role)


## Every node the hero can buy, bought (parents before children), then
## every rank beyond a whole tree.
func _spend_everything(game: Node) -> void:
	var bought := true
	while bought:
		bought = false
		for entry: Dictionary in Skills.own(game.hero):
			bought = game.training.buy_skill_node(entry["id"]) or bought
		for track: Dictionary in Skills.beyond_tracks():
			bought = game.training.buy_beyond(track["id"]) or bought


## PIX-233: should a point ever wait with nothing to buy (here, points a
## young hero was handed), the level-up line says when the next skills open;
## and at level 5, that they grow on the path still to be chosen.
func test_a_waiting_point_says_what_it_waits_for() -> void:
	state.new_game("Robin", "warrior")
	var hero: HeroState = state.hero
	assert_eq(Skills.next_tier_level(hero), 2)
	assert_eq(Skills.next_skills_note(hero), "", "no point waiting")
	hero.level = 3
	hero.xp_to_next = HeroState.xp_to_next_for(3)
	hero.skill_points = 3
	_spend_everything(state)
	assert_eq(hero.skill_points, 0)
	var line: String = state.spoils.earn_xp(hero.xp_to_next)
	assert_eq(line, "Level up: you are now level 4. +3 stat points and +1 skill point to spend. Next skills at level 5.")
	assert_eq(Skills.next_skills_note(hero), "Next skills at level 5.", "the tree says so too")
	hero.level = 5
	assert_eq(Skills.next_skills_note(hero), "", "the page that asks for the path opens by itself")
	assert_true(state.training.choose_path("warlord"))
	assert_eq(Skills.next_skills_note(hero), "", "and there they are")
	hero.level = 14
	assert_eq(Skills.next_tier_level(hero), 0, "every tier open")
	assert_eq(Skills.next_skills_note(hero), "")


## A save from before the paths had skills of their own (v0.496 to v0.523):
## a fire mage who had learned ice has every point back to spend, keeps the
## path they walk and what they have grown otherwise; one crossing between
## two paths goes on up the last one's own line.
func test_an_older_hero_has_their_points_back() -> void:
	state.new_game("Robin", "mage")
	var hero: HeroState = state.hero
	hero.level = 9
	hero.path = ["pyromancer"]
	hero.skill_nodes.assign(["mage_fireball", "mage_ignite", "mage_frost_nova", "mage_archmage"])
	hero.stats["maxMp"] = int(hero.stats["maxMp"]) + 20
	var most := int(hero.stats["maxMp"])
	hero.skill_points = 1
	assert_true(Skills.settle(hero))
	assert_eq(hero.skill_nodes, ["mage_arcane_bolt"] as Array[String])
	assert_eq(hero.skill_points, Skills.earned(9))
	assert_eq(int(hero.stats["maxMp"]), most - 20, "what a skill gone from the trees grew goes with it")
	assert_eq(hero.path, ["pyromancer"])
	assert_false(Skills.settle(hero), "once")
	state.new_game("Robin", "warrior")
	state.hero.level = 10
	state.hero.path = ["juggernaut", "battlelord"]
	assert_false(Skills.settle(state.hero), "nothing learned to give back")
	assert_eq(state.hero.path, ["warlord", "battlelord"])
