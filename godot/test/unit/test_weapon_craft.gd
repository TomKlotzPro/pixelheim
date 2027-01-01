extends GutTest
## Each weapon's rhythm (chain or draw), the last-instant roll and the
## energy of blows (PIX-693).

const EVERYWHERE := Rect2(-1000, -1000, 2000, 2000)


func _craft(role := "warrior", weapon := "sword") -> WeaponCraft:
	var craft := WeaponCraft.new()
	craft.rules = Bestiary.craft(role, weapon)
	return craft


## Every class with the weapons its own stat drives.
const OWN := {
	"warrior": ["sword", "axe", "hammer", "greatsword", "spear", "mace"], "paladin": ["sword", "axe", "hammer", "greatsword", "spear", "mace"],
	"rogue": ["dagger", "rapier"], "ranger": ["bow", "crossbow"], "mage": ["staff", "wand", "scythe", "rapier"],
	"cleric": ["staff", "wand", "spear", "mace"], "necromancer": ["staff", "wand", "scythe"],
}


func _on(rect: Rect2) -> Callable:
	return func(spot: Vector2) -> bool: return rect.has_point(spot)


func test_three_in_time_end_on_the_finisher_and_start_again() -> void:
	var craft := _craft()
	var now := 10.0
	var heavy := []
	for press in 6:
		var blow := craft.blow(now)
		heavy.append(blow.get("heavy", false))
		now += float(blow["cooldown"])
	assert_eq(heavy, [false, false, true, false, false, true])


func test_a_press_too_late_starts_again() -> void:
	var craft := _craft()
	var within: float = craft.rules["chain"]["within"]
	var first := craft.blow(1.0)
	var in_time := 1.0 + float(first["cooldown"]) + within - 0.01
	craft.blow(in_time)
	assert_eq(craft.step, 2, "in time: the finisher is next")
	var blow := craft.blow(in_time + float(first["cooldown"]) + within + 0.01)
	assert_false(blow.get("heavy", false), "too late: a first blow")
	assert_eq(craft.step, 1)


func test_a_roll_and_a_drop_let_the_chain_go() -> void:
	var craft := _craft()
	craft.blow(1.0)
	craft.blow(1.4)
	craft.drop()
	assert_false(craft.blow(1.8).get("heavy", false), "dropped (a cast, a stun, a fall)")
	craft.blow(2.2)
	craft.rolled(2.3, Vector2.ZERO)
	assert_false(craft.blow(2.6).get("heavy", false), "rolled")


## Whoever swings on without a thought deals about a plain swing's damage a
## second, and no more than an eighth over it, with any weapon.
func test_swinging_on_deals_what_a_plain_swing_does() -> void:
	for rhythm: String in Bestiary._data()["craft"]["rhythms"]:
		var entry: Dictionary = Bestiary._data()["craft"]["rhythms"][rhythm]
		if entry.has("draw"):
			assert_eq(float(entry["draw"]["tap"]["damage"]), 1.0, "a tap is a plain shot")
			continue
		var damage := 0.0
		var seconds := 0.0
		for blow: Dictionary in entry["chain"]["blows"]:
			var spread: Dictionary = blow.get("spread", {})
			# A leaping bolt with nowhere to go strikes the same foe again.
			damage += float(blow["damage"]) * (1.0 + (float(spread["share"]) if spread.get("kind", "") == "leap" else 0.0))
			seconds += float(blow["cooldown"])
		assert_between(damage / seconds * PlayerSwing.ATTACK_COOLDOWN, 0.98, 1.13, rhythm)


func test_a_held_arrow_is_at_its_best_for_a_moment() -> void:
	var craft := _craft("ranger", "bow")
	var draw: Dictionary = craft.rules["draw"]
	assert_eq(craft.blow(5.0), draw["tap"], "until it is let go")
	var full := 5.0 + float(draw["full"])
	assert_eq(craft.released(full - 0.02), draw["tap"], "too soon")
	assert_false(craft.sweet(full - 0.02))
	assert_true(craft.sweet(full + 0.02))
	assert_eq(craft.released(full + 0.02), draw["sure"], "in time")
	assert_eq(craft.released(full + float(draw["within"]) + 0.02), draw["late"], "held too long")
	assert_gt(float(draw["sure"]["damage"]), float(draw["late"]["damage"]))
	assert_gt(float(draw["late"]["damage"]), float(draw["tap"]["damage"]))
	# A sure shot after another beats tapping; holding on past it does not.
	var cycle := float(draw["full"]) + 0.25
	assert_gt(float(draw["sure"]["damage"]) / cycle, 1.0 / PlayerSwing.ATTACK_COOLDOWN)
	assert_lt(float(draw["late"]["damage"]) / (cycle + float(draw["within"])), 1.0 / PlayerSwing.ATTACK_COOLDOWN)


func test_the_daggers_chain_goes_on_through_a_roll_and_no_other_does() -> void:
	for role: String in OWN:
		for weapon: String in OWN[role]:
			var craft := _craft(role, weapon)
			if not craft.rules.has("chain"):
				continue
			craft.blow(1.0)
			craft.blow(1.4)
			craft.rolled(1.5, Vector2.ZERO)
			assert_eq(craft.step, 2 if weapon in ["dagger", "rapier"] else 0, "%s, %s" % [role, weapon])
	var craft := _craft("rogue", "dagger")
	craft.blow(1.0)
	craft.rolled(5.0, Vector2.ZERO)
	assert_eq(craft.step, 0, "long let go: a roll doesn't bring it back")


func test_a_roll_at_the_last_instant_counts_once() -> void:
	var craft := _craft()
	craft.rolled(5.0, Vector2.ZERO)
	assert_true(craft.slips(5.1, Vector2(40, 0), _on(Rect2(-5, -5, 10, 10)), ["a", 1]), "struck where they stood")
	assert_false(craft.slips(5.1, Vector2(40, 0), _on(EVERYWHERE), ["b", 1]), "one a roll")
	craft.rolled(5.12, Vector2.ZERO)
	assert_false(craft.slips(5.13, Vector2.ZERO, _on(EVERYWHERE), ["a", 1]), "one an attack, however many its marks")
	assert_true(craft.slips(5.14, Vector2.ZERO, _on(EVERYWHERE), ["a", 2]), "its next attack is another")


func test_a_roll_too_soon_or_from_nothing_earns_nothing() -> void:
	var craft := _craft()
	assert_false(craft.slips(1.0, Vector2.ZERO, _on(EVERYWHERE)), "no roll")
	craft.rolled(5.0, Vector2.ZERO)
	assert_false(craft.slips(5.1, Vector2(40, 0), _on(Rect2(200, 200, 10, 10))), "a blow that was never coming")
	assert_false(craft.slips(5.0 + float(craft.rules["timing"]["window"]) + 0.01, Vector2.ZERO, _on(EVERYWHERE)), "too soon")


func test_energy_adds_up_and_the_finisher_gives_more() -> void:
	var craft := _craft()
	var blows: Array = craft.rules["chain"]["blows"]
	var whole := 0.0
	var back := 0
	for blow: Dictionary in blows:
		whole += float(blow["energy"])
		back += craft.earned(blow)
	assert_eq(back, floori(whole), "nothing lost to rounding")
	assert_gt(float(blows[2]["energy"]), float(blows[0]["energy"]))
	assert_eq(craft.earned({}), 0, "a plain swing gives none")


## Not free skills: a chain landed whole (three arrows, for a bow) pays for
## less than the cheapest strike of its class.
func test_energy_does_not_make_skills_free() -> void:
	for role: String in OWN:
		var cheapest := INF
		for entry: Dictionary in Skills.tree(role):
			if entry.has("skill") and entry["skill"]["kind"] == "damage":
				cheapest = minf(cheapest, float(entry["skill"]["mpCost"]))
		for weapon: String in OWN[role]:
			var rules := Bestiary.craft(role, weapon)
			var back := float(rules["draw"]["sure"]["energy"]) if rules.has("draw") else 0.0
			for blow: Dictionary in (rules.get("chain", {}) as Dictionary).get("blows", []):
				back += float(blow["energy"])
			assert_gt(back, 0.0, "%s, %s" % [role, weapon])
			assert_lt(back, cheapest, "%s, %s" % [role, weapon])


## Every class times its roll with any weapon, bare hands too, and each has
## a rhythm of its own with its own weapons.
func test_every_class_has_the_roll_and_a_rhythm() -> void:
	var lone := {}
	for role: String in OWN:
		assert_true(Bestiary.craft(role, "").has("timing"), "%s, bare hands" % role)
		assert_false(Bestiary.craft(role, "").has("chain"), "%s, bare hands: a plain swing" % role)
		for weapon: String in Figures.WEAPON_ATTACKS.keys():
			var rules := Bestiary.craft(role, weapon)
			assert_true(rules.has("timing"), "%s, %s" % [role, weapon])
			assert_true(rules.has("chain") != rules.has("draw"), "%s, %s" % [role, weapon])
		lone[Bestiary.craft(role, OWN[role][0])["hint"]] = role
	assert_eq(lone.size(), OWN.size(), "no two classes fight alike")
	var bare := _craft("mage", "")
	assert_eq(bare.blow(1.0), {}, "a plain swing")
	bare.rolled(1.0, Vector2.ZERO)
	assert_true(bare.slips(1.01, Vector2.ZERO, _on(EVERYWHERE)))


## Who else a last bolt reaches: round the foe it struck, in line behind it,
## or on to the next one, else the same foe again.
func test_where_a_last_bolt_goes_on_to() -> void:
	var at: Array[Vector2] = [Vector2(32, 0), Vector2(48, 0), Vector2(32, 20), Vector2(-32, 0)]
	var wide: Array[float] = [5.0, 5.0, 5.0, 5.0]
	assert_eq(Reach.spread(Vector2.ZERO, at, wide, 0, {"kind": "burst", "cells": 1.5}), [1, 2] as Array[int], "round it")
	assert_eq(Reach.spread(Vector2.ZERO, at, wide, 0, {"kind": "pierce", "cells": 5.0}), [1] as Array[int], "behind it")
	assert_eq(Reach.spread(Vector2.ZERO, at, wide, 0, {"kind": "leap", "cells": 3.0}), [1] as Array[int], "the nearest")
	var one: Array[Vector2] = [Vector2(32, 0)]
	assert_eq(Reach.spread(Vector2.ZERO, one, wide, 0, {"kind": "leap", "cells": 3.0}), [0] as Array[int], "alone: struck again")


func test_a_back_or_a_stun_stands_open() -> void:
	var foe: Enemy = autofree(Enemy.new())
	foe.facing = "right"
	assert_true(foe.wounds.open_from(Vector2(-16, 0)), "from behind")
	assert_false(foe.wounds.open_from(Vector2(16, 0)), "to its face")
	foe.ailments.inflict({"kind": "stun", "chance": 1.0, "turns": 1, "power": 0}, func() -> float: return 0.0)
	assert_true(foe.wounds.open_from(Vector2(16, 0)), "stunned")


## The heals (the audit): a paladin's mend with their strength, enough to
## matter; no cleric's Mend makes them whole, and a dearer heal gives more
## for its mana.
func test_the_heals_are_worth_their_price_and_no_more() -> void:
	var state: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	for role: String in ["cleric", "paladin"]:
		state.new_game("Robin", role)
		while state.hero.level < 20:
			state.hero.xp = state.hero.xp_to_next
			HeroRules.apply_level_ups(state.hero)
		Skills.apply_stat_point(state.hero, "intelligence" if role == "cleric" else "strength", state.hero.stat_points)
		for entry: Dictionary in Skills.tree(role):
			state.hero.skill_nodes.append(entry["id"])
		var most := float(state.hero.stats["maxHp"])
		var worth := 0.0
		for skill: Dictionary in Skills.hero_skills(state.hero):
			if skill["kind"] != "heal":
				continue
			var mends := Skills.heal_power(state.hero, state.pack, skill)
			assert_gt(mends / most, 0.15, "%s matters" % skill["name"])
			assert_gt(mends / float(skill["mpCost"]), worth, "%s: more for its mana than the heal before" % skill["name"])
			worth = mends / float(skill["mpCost"])
			if skill["key"] == "cleric_mend":
				assert_lt(mends / most, 0.6, "Mend: far from whole, all points in INT")


## A cleric's path heals pay a share of the pool like the tree's, or a
## path would undercut them (PIX-693).
func test_a_paths_heal_asks_its_share_too() -> void:
	var state: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	state.new_game("Robin", "cleric")
	state.hero.stats["maxMp"] = 200
	var heals := 0
	for node: Dictionary in Bestiary.path_nodes():
		var signature: Dictionary = node["signature"]
		if signature["kind"] == "heal":
			heals += 1
			assert_gte(Skills.priced(state.hero, signature.duplicate())["mpCost"], 30, signature["name"])
	assert_eq(heals, 3)


## Whatever a hero puts their points in, every skill of theirs can be cast
## from the level it opens at: priced out of the smallest pool their class
## can have there, no point in Endurance or INT (Rally once cost 36 of 21).
func test_every_skill_fits_the_smallest_pool_of_its_class() -> void:
	var state: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	const Whole := preload("res://test/whole_tree.gd")
	for role: String in OWN:
		for path: String in Whole.paths(role):
			state.new_game("Robin", role)
			var hero: HeroState = state.hero
			Whole.learn(hero, path)
			var opens := {"path": 5}
			for entry: Dictionary in Skills.own(hero):
				opens[entry["id"]] = Skills.tier_level(entry)
			while true:
				for skill: Dictionary in Skills.hero_skills(hero):
					if hero.level >= int(opens[skill["key"]]):
						hero.mp = int(hero.stats["maxMp"])
						assert_false(Skills.cant_pay(hero, skill), "%s, level %d: %s for %d of %d" % [path, hero.level, skill["name"], skill["mpCost"], hero.mp])
				if hero.level == 20:
					break
				hero.xp = hero.xp_to_next
				HeroRules.apply_level_ups(hero)


func test_energy_stops_at_the_cap() -> void:
	var state: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	state.new_game("Robin", "warrior")
	var most := int(state.hero.stats["maxMp"])
	state.hero.mp = most - 1
	state.upkeep.gain_energy(5)
	assert_eq(state.hero.mp, most)


## The Hollow King (PIX-693): all he does is told, he opens up after each
## move, and his hall and his guards are on his own floor.
func test_the_hollow_king_marks_every_blow_and_holds_his_hall() -> void:
	var king := Hunts.named("hollow_king")
	assert_false(king["bites"])
	for move: Dictionary in [king["move"], king["act"]["move"]] + king["also"]:
		assert_gte(float(move["tell"]), 0.6, "%s is told" % move["move"])
		assert_gt(float(move["spent"]), 0.5, "%s leaves him open" % move["move"])
	assert_true(Hunts.hall(king).has_point(MapView.center(Vector2i(46, 9))), "his throne")
	assert_false(Hunts.hall(king).has_point(MapView.center(Vector2i(2, 9))), "never the stair")
	assert_true(Bestiary.spawns_on("vault_5").any(func(spawn: Dictionary) -> bool: return spawn["id"] == king["guards"]), "his guards")


## A strike that brings mana back is how a fighter of light lasts: dry after
## three casts, the paladin had nothing more to do.
func test_the_fighters_of_light_earn_their_next_skill_in_a_few_blows() -> void:
	for role: String in ["paladin", "cleric"]:
		for weapon: String in ["mace"] + (["sword", "hammer"] if role == "paladin" else ["staff", "wand"]):
			var blows: Array = Bestiary.craft(role, weapon)["chain"]["blows"]
			var back := 0.0
			var takes := 0.0
			for blow: Dictionary in blows:
				back += float(blow["energy"])
				takes += float(blow["cooldown"])
			assert_gt(back / takes, 3.0, "%s, %s" % [role, weapon])
	var oracle := Bestiary.path_nodes().filter(func(step: Dictionary) -> bool: return step["id"] == "oracle")
	assert_true(oracle[0]["signature"].has("ward"), "of use at full health too")
