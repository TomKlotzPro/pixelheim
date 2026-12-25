class_name Skills
## areas: rank screen
## The skill trees (hero/skillTree.ts) and the stat sheet (hero/statInfo.ts,
## applyStatPoint): what a point buys, which nodes can be learned, and the
## live numbers each stat drives, read through the real combat formulas so
## the sheet can't drift from the fight. Pure; GameState spends the points.

const STATS := ["strength", "intelligence", "dexterity", "defense", "endurance"]
const ABBR := {"strength": "STR", "intelligence": "INT", "dexterity": "DEX", "defense": "DEF", "endurance": "END"}
const BLURBS := {
	"strength": "Melee attack with STR weapons and skills, and how much you can carry.",
	"intelligence": "The power of your skills and heals - and for casters, the size of the mana pool.",
	"dexterity": "Attack with bows, daggers and DEX skills (Aimed Shot, Backstab).",
	"defense": "The share of every hit you turn aside: each point helps, a little less than the last.",
	"endurance": "Grit: a little health for everyone, and for fighters the stamina pool and how fast it refills.",
}


static func tree(role_id: String) -> Array:
	return Bestiary.skill_tree(role_id)


static func node(role_id: String, node_id: String) -> Dictionary:
	for entry: Dictionary in tree(role_id):
		if entry["id"] == node_id:
			return entry
	return {}


## Forgetting (PIX-86): every bought skill, for its point back, at 20 gold a
## skill; the one a hero starts with stays. Since PIX-331 it's the shrine's
## keeper's to do (FORGETTER, by the shrine in Pixelheim: the village's
## quiet), and she forgets the training too: every stat point spent, back,
## for the hero's level in gold a point (a point dearer the further the
## hero has come, so changing one's mind back and forth isn't free). The
## first time of each (FORGOT_SKILLS, FORGOT_TRAINING) is on the shrine.
const FORGET_GOLD_PER_SKILL := 20
const FORGETTER := "shrine_keeper"
const FORGOT_SKILLS := "skills"
const FORGOT_TRAINING := "training"


static func forgettable(hero: HeroState) -> Array[String]:
	var born: String = Catalog.skill_roots(hero.role_id)[0]
	var out: Array[String] = []
	for node_id: String in hero.skill_nodes:
		if node_id != born:
			out.append(node_id)
	return out


## The skill points forgetting gives back: a point a bought skill, and every
## rank bought beyond a whole tree (PIX-217).
static func forgotten_points(hero: HeroState) -> int:
	var ranks := 0
	for rank: Variant in hero.beyond.values():
		ranks += int(rank)
	return forgettable(hero).size() + ranks


static func forget_cost(hero: HeroState) -> int:
	return FORGET_GOLD_PER_SKILL * forgettable(hero).size() if FORGOT_SKILLS in hero.forgot else 0


## The stat points spent, by stat: what a stat holds past the role's start,
## less what the trophies on the house's shelf lend it (Town.trophy_stat_delta).
static func spent_stats(hero: HeroState, trophies: Array) -> Dictionary:
	var base: Dictionary = Catalog.role(hero.role_id)["baseStats"]
	var lent := {}
	for item_id: String in trophies:
		var delta := Town.trophy_stat_delta(item_id)
		for stat: String in delta:
			lent[stat] = int(lent.get(stat, 0)) + int(delta[stat])
	var out := {}
	for stat: String in STATS:
		var spent := int(hero.stats[stat]) - int(base[stat]) - int(lent.get(stat, 0))
		if spent > 0:
			out[stat] = spent
	return out


static func spent_points(spent: Dictionary) -> int:
	var total := 0
	for points: Variant in spent.values():
		total += int(points)
	return total


static func forget_training_cost(hero: HeroState, spent: Dictionary) -> int:
	return spent_points(spent) * hero.level if FORGOT_TRAINING in hero.forgot else 0


## A point to spend, not yet owned, its parent owned (canBuyNode), and the
## level its tier asks (skillTierLevels: 1, 3, 6, 9, 11 and 14, PIX-233).
static func can_buy(hero: HeroState, entry: Dictionary) -> bool:
	if hero.skill_points <= 0 or entry["id"] in hero.skill_nodes or hero.level < tier_level(entry):
		return false
	return not entry.has("requires") or entry["requires"] in hero.skill_nodes


## Whether a skill point has something to buy now (PIX-207): a node of the
## tree, or once it's whole a rank beyond it (PIX-217); with everything
## learned, the points wait without nagging.
static func can_spend(hero: HeroState) -> bool:
	return tree_open(hero) or beyond_open(hero)


## A point to spend and a node of the tree to spend it on.
static func tree_open(hero: HeroState) -> bool:
	return hero.skill_points > 0 and tree(hero.role_id).any(func(entry: Dictionary) -> bool: return can_buy(hero, entry))


## Every node of the hero's tree learned (PIX-217).
static func tree_whole(hero: HeroState) -> bool:
	return tree(hero.role_id).all(func(entry: Dictionary) -> bool: return entry["id"] in hero.skill_nodes)


## Beyond the tree (PIX-217): capped tracks a whole tree's spare points buy.
static func beyond_tracks() -> Array:
	return Bestiary.beyond_tracks()


static func can_buy_beyond(hero: HeroState, track: Dictionary) -> bool:
	return hero.skill_points > 0 and tree_whole(hero) and int(hero.beyond.get(track["id"], 0)) < int(track["cap"])


static func beyond_open(hero: HeroState) -> bool:
	return beyond_tracks().any(func(track: Dictionary) -> bool: return can_buy_beyond(hero, track))


## Everything there is to learn, learned: the tree and every track's cap.
static func all_learned(hero: HeroState) -> bool:
	return tree_whole(hero) and beyond_tracks().all(func(track: Dictionary) -> bool: return int(hero.beyond.get(track["id"], 0)) >= int(track["cap"]))


## The level a node's tier opens at (skillTierLevels). Each tier opens at the
## level a hero's points (one a level, one more a rank) would outrun the
## nodes already open, the latest it can: a point earned always has a node
## to buy until the tree is whole and the ranks beyond take the rest
## (PIX-233; with tiers at 10, 13 and 17 a level-9 hero had a point and
## nothing to spend it on).
static func tier_level(entry: Dictionary) -> int:
	var levels: Array = Bestiary.skill_tier_levels()
	return int(levels[clampi(int(entry.get("tier", 0)), 0, levels.size() - 1)])


## The level the hero's next tier opens at, 0 once every tier is open.
static func next_tier_level(hero: HeroState) -> int:
	var next := 0
	for entry: Dictionary in tree(hero.role_id):
		var opens := tier_level(entry)
		if opens > hero.level and (next == 0 or opens < next):
			next = opens
	return next


## What a point with nothing to buy yet is waiting for (PIX-233): the level
## the next skills open at, "" when a point can be spent or none is waiting.
static func next_skills_note(hero: HeroState) -> String:
	var next := next_tier_level(hero)
	if hero.skill_points <= 0 or can_spend(hero) or next == 0:
		return ""
	return Text.t("Next skills at level %d.") % next


## Casters spend mana, fighters endurance (resourceLabel).
static func resource_label(role_id: String) -> String:
	return Text.t("MP") if Catalog.role(role_id)["resource"] == "mana" else Text.t("EN")


## A stat point, spent (applyStatPoint): INT grows a caster's mana, END
## everyone's health and a fighter's stamina. `points` spends several, and a
## negative count takes them back (forgetting the training, PIX-331: the
## caller keeps HP and MP within the new tops).
static func apply_stat_point(hero: HeroState, stat: String, points := 1) -> void:
	hero.stats[stat] = int(hero.stats[stat]) + points
	var resource: String = Catalog.role(hero.role_id)["resource"]
	if stat == "intelligence" and resource == "mana":
		hero.stats["maxMp"] = int(hero.stats["maxMp"]) + 2 * points
		hero.mp += 2 * points
	if stat == "endurance":
		hero.stats["maxHp"] = int(hero.stats["maxHp"]) + points
		hero.hp += points
		if resource == "endurance":
			hero.stats["maxMp"] = int(hero.stats["maxMp"]) + 2 * points
			hero.mp += 2 * points


static func stamina_regen(hero: HeroState) -> int:
	if Catalog.role(hero.role_id)["resource"] != "endurance":
		return 0
	return 1 + floori(int(hero.stats["endurance"]) / 6.0)


## Owned actives with their owned upgrades applied, then the path's
## signature (getHeroSkills). Each carries its "key" for the dock: its node's
## id, or "path" for the signature (one at a time, whichever step it is).
static func hero_skills(hero: HeroState) -> Array:
	var skills: Array = []
	var nodes := tree(hero.role_id)
	for entry: Dictionary in nodes:
		if entry["kind"] != "active" or entry["id"] not in hero.skill_nodes:
			continue
		var skill: Dictionary = entry["skill"].duplicate()
		for upgrade: Dictionary in nodes:
			if upgrade["kind"] == "upgrade" and upgrade["id"] in hero.skill_nodes and upgrade.get("requires") == entry["id"]:
				skill.merge(upgrade["patch"], true)
		skill["key"] = entry["id"]
		skills.append(priced(hero, skill))
	var path := HeroRules.walked(hero)
	if not path.is_empty():
		var signature: Dictionary = HeroRules.path_node(path[-1])["signature"].duplicate()
		signature["key"] = "path"
		skills.append(priced(hero, signature))
	return skills


## What learning `entry` changes in this hero's own numbers, for the Skills
## page's card: [what, before, after] each, the hero as they are on the side
## they stand on. An active skill changes none: it brings numbers of its own.
static func change(hero: HeroState, pack: InventoryState, entry: Dictionary) -> Array:
	var known: bool = entry["id"] in hero.skill_nodes
	var before := HeroState.from_dict(hero.to_dict())
	var after := HeroState.from_dict(hero.to_dict())
	before.skill_nodes.erase(entry["id"])
	for side: HeroState in [before, after]:
		# An upgrade out of reach still betters its skill.
		if entry.has("requires") and entry["requires"] not in side.skill_nodes:
			side.skill_nodes.append(entry["requires"])
	if not known:
		after.skill_nodes.append(entry["id"])
	var grants: Dictionary = entry.get("grantStats", {})
	for stat: String in grants:
		var other := before if known else after
		other.stats[stat] = int(other.stats[stat]) + int(grants[stat]) * (-1 if known else 1)
	var rows := []
	var row := func(what: String, was: String, now: String) -> void:
		if was != now:
			rows.append([what, was, now])
	if entry["kind"] == "upgrade":
		var was := _known(before, entry["requires"])
		var now := _known(after, entry["requires"])
		if now["kind"] == "heal":
			row.call(Text.t("Heals"), str(heal_power(before, pack, was)), str(heal_power(after, pack, now)))
		else:
			row.call(Text.t("Damage"), str(shown_power(before, pack, was)), str(shown_power(after, pack, now)))
		var mark: Dictionary = now.get("inflicts", {})
		if not mark.is_empty():
			var had: Dictionary = was["inflicts"]
			row.call(Text.t(INFLICTS[mark["kind"]][0]), _share(had["chance"]), _share(mark["chance"]))
			row.call(Text.t(INFLICTS[mark["kind"]][1]), str(int(had["power"])), str(int(mark["power"])))
		row.call(Text.t("Costs"), "%d %s" % [was["mpCost"], resource_label(hero.role_id)], "%d %s" % [now["mpCost"], resource_label(hero.role_id)])
		row.call(Text.t("Costs"), "%d %s" % [was.get("hpCost", 0), Text.t("HP")], "%d %s" % [now.get("hpCost", 0), Text.t("HP")])
	var had := HeroRules.passives(before, pack)
	var has := HeroRules.passives(after, pack)
	row.call(Text.t("Armour"), str(HeroRules.total_defense(before, pack)), str(HeroRules.total_defense(after, pack)))
	row.call(Text.t("Max %s") % Text.t("HP"), str(int(before.stats["maxHp"])), str(int(after.stats["maxHp"])))
	row.call(Text.t("Max %s") % resource_label(hero.role_id), str(int(before.stats["maxMp"])), str(int(after.stats["maxMp"])))
	for passive: String in SHARES:
		row.call(Text.t(SHARES[passive]), _share(had[passive]), _share(has[passive]))
	row.call(Text.t("%s a kill") % resource_label(hero.role_id), str(int(had["killRefundMp"])), str(int(has["killRefundMp"])))
	row.call(Text.t("You carry"), str(carry_capacity(before, pack)), str(carry_capacity(after, pack)))
	var roll := float(Bestiary.dodge_rules()["cooldown"])
	row.call(Text.t("Dodge again in"), _seconds(roll * (1.0 - float(had["dodgeCooldown"]))), _seconds(roll * (1.0 - float(has["dodgeCooldown"]))))
	if has["attackInflict"] != null:
		var bite: Dictionary = has["attackInflict"]
		var bit: Dictionary = had["attackInflict"] if had["attackInflict"] != null else {"chance": 0.0, "power": 0}
		row.call(Text.t("Your blows burn" if bite["kind"] == "burn" else "Your blows poison"), _share(bit["chance"]), _share(bite["chance"]))
	return rows


## The passives said as a share, by what `change` calls them.
const SHARES := {
	"critChance": "Crit chance", "lowHpBonus": "Below 30% HP", "lifeSteal": "Your blows heal",
	"skillPower": "Skill power", "healBonus": "Your heals", "goldBonus": "Gold from kills", "moveSpeed": "Pace",
}
## An ailment's chance and its bite, as `change` calls them.
const INFLICTS := {
	"stun": ["Chance to stun", "Stun"], "poison": ["Chance to poison", "Poison a second"], "burn": ["Chance to burn", "Burn a second"],
}


static func _share(value: float) -> String:
	return "0" if is_zero_approx(value) else Text.percent(roundi(value * 100))


static func _seconds(value: float) -> String:
	return Text.t("%s s") % Text.decimal(value)


static func _known(hero: HeroState, key: String) -> Dictionary:
	for skill: Dictionary in hero_skills(hero):
		if skill["key"] == key:
			return skill
	return {}


## `skill` at the price this hero pays: a heal asks for a share of the whole
## mana pool (`mpShare`) once that is more than its own `mpCost`, or a deep
## pool would mend every blow as it landed.
static func priced(hero: HeroState, skill: Dictionary) -> Dictionary:
	if skill.has("mpShare"):
		skill["mpCost"] = maxi(int(skill["mpCost"]), roundi(float(skill["mpShare"]) * int(hero.stats["maxMp"])))
	return skill


## The dock (PIX-190): six keys, a skill on each the hero chose. A hero who
## never chose has the first six they know, in the tree's order (as before
## the dock could be set); once a seventh is learned the dock is pinned, so
## learning never shuffles the keys under the hero's fingers.
const DOCK_SIZE := 6


## The skill keys on the dock, "" for an empty key.
static func dock_keys(hero: HeroState) -> Array[String]:
	var keys: Array[String] = []
	if hero.skill_dock.is_empty():
		for skill: Dictionary in hero_skills(hero).slice(0, DOCK_SIZE):
			keys.append(skill["key"])
	else:
		keys.assign(hero.skill_dock.slice(0, DOCK_SIZE))
	while keys.size() < DOCK_SIZE:
		keys.append("")
	return keys


## The skill on each key, {} where there's none (or one since forgotten).
static func docked(hero: HeroState) -> Array:
	var known := {}
	for skill: Dictionary in hero_skills(hero):
		known[skill["key"]] = skill
	return dock_keys(hero).map(func(key: String) -> Dictionary: return known.get(key, {}))


## Pins the dock as it stands (before a new skill could reorder the default).
static func pin_dock(hero: HeroState) -> void:
	hero.skill_dock = dock_keys(hero)


## A newly known skill takes the first free key; returns it (1-6), or 0 when
## the dock is full or the skill was already on it.
static func place_on_dock(hero: HeroState, key: String) -> int:
	if not hero_skills(hero).any(func(skill: Dictionary) -> bool: return skill["key"] == key):
		return 0
	pin_dock(hero)
	var known := docked(hero)
	if key in hero.skill_dock and not known[hero.skill_dock.find(key)].is_empty():
		return 0
	for index in DOCK_SIZE:
		if known[index].is_empty():
			hero.skill_dock[index] = key
			return index + 1
	return 0


## Puts a known skill on key `index` (0-5); the skill already there moves to
## where this one was, or off the dock.
static func bind(hero: HeroState, key: String, index: int) -> bool:
	if index < 0 or index >= DOCK_SIZE or not hero_skills(hero).any(func(skill: Dictionary) -> bool: return skill["key"] == key):
		return false
	pin_dock(hero)
	var was := hero.skill_dock.find(key)
	if was >= 0:
		hero.skill_dock[was] = hero.skill_dock[index]
	hero.skill_dock[index] = key
	return true


## Why a skill can't be cast right now, "" when it can: its level, its
## mana or stamina, and the health price some skills take (heroSkill's checks).
static func cast_block(hero: HeroState, skill: Dictionary) -> String:
	if hero.level < int(skill.get("unlockLevel", 1)):
		return Text.t("%s needs level %d.") % [skill["name"], skill["unlockLevel"]]
	if hero.mp < int(skill["mpCost"]):
		return Text.t("Not enough %s for %s.") % [resource_label(hero.role_id), skill["name"]]
	if int(skill.get("hpCost", 0)) > 0 and hero.hp <= int(skill["hpCost"]):
		return Text.t("Too hurt to pay %s's price.") % skill["name"]
	return ""


## Whether the hero can't pay `skill` now, its mana or the health it takes.
static func cant_pay(hero: HeroState, skill: Dictionary) -> bool:
	return hero.mp < int(skill["mpCost"]) or (int(skill.get("hpCost", 0)) > 0 and hero.hp <= int(skill["hpCost"]))


static func skill_power(hero: HeroState, pack: InventoryState, skill: Dictionary) -> int:
	return roundi(HeroRules.effective_stat(hero, pack, skill["stat"]) * float(skill["multiplier"]))


## A strike's power as it goes off, before the foe and the dice: with the
## passives' skill power, ranks beyond the tree too (PIX-651: Stats left
## « Deeper power » out of its number while every blow had it).
static func shown_power(hero: HeroState, pack: InventoryState, skill: Dictionary) -> int:
	return roundi(skill_power(hero, pack, skill) * (1.0 + float(HeroRules.passives(hero, pack)["skillPower"])))


## What a healing skill restores: its power and what it mends in any hands
## (`flat`), with the passives that bless heals (PIX-190).
static func heal_power(hero: HeroState, pack: InventoryState, skill: Dictionary) -> int:
	return roundi((skill_power(hero, pack, skill) + int(skill.get("flat", 0))) * (1.0 + float(HeroRules.passives(hero, pack)["healBonus"])))


static func carry_capacity(hero: HeroState, pack: InventoryState) -> int:
	return 60 + HeroRules.effective_stat(hero, pack, "strength") * 3 + int(HeroRules.passives(hero, pack)["carryBonus"])


## The share of their walk's pace a hero carrying past carry_capacity keeps
## (PIX-679, Tom's call: a modest step slower, not a crawl). A roll keeps
## its own speed.
const OVERLOADED_PACE := 0.78


## The share of their walk's pace the hero's load leaves them: whole up to
## what they can carry, OVERLOADED_PACE past it, whole again once lighter.
static func load_pace(hero: HeroState, pack: InventoryState) -> float:
	return OVERLOADED_PACE if pack.carried_weight() > carry_capacity(hero, pack) else 1.0


## The numbers a stat drives right now (statInfo's readout).
static func readout(stat: String, hero: HeroState, pack: InventoryState) -> String:
	return " · ".join(measures(stat, hero, pack).map(func(measure: Dictionary) -> String: return measure["says"]))


## The same, one number each: how the readout says it ("says") and, for the
## Stats card that lines a point's change up, its name and its value apart
## (a line without a number has neither).
static func measures(stat: String, hero: HeroState, pack: InventoryState) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	# The swing of the weapon this stat drives, as the doll counts it, worn
	# grants in (PIX-632: the bare stat said one under its ATK).
	if stat == HeroRules.weapon_stat(pack):
		var attack := HeroRules.attack(hero, pack)
		out.append({"says": Text.t("ATK %d") % attack, "name": Text.t("attack").capitalize(), "value": str(attack)})
	# The strongest strike of the skills it drives, as it goes off (PIX-651's
	# review: a whole-tree cleric's card read Divine Word's heal, which
	# « Deeper power » never moves, and a paladin's and a warrior's STR
	# skills had no card); what its strongest heal restores only where it
	# drives no strike (a new cleric's Mend): with both, a set's line on the
	# sheet ran its card off the page.
	var strike := -1
	var heal := -1
	for skill: Dictionary in hero_skills(hero):
		if skill.get("stat") == stat:
			if skill.get("kind") == "heal":
				heal = maxi(heal, heal_power(hero, pack, skill))
			else:
				strike = maxi(strike, shown_power(hero, pack, skill))
	if strike >= 0:
		out.append({"says": Text.t("skill power %d") % strike, "name": Text.t("Skill power"), "value": str(strike)})
	elif heal >= 0:
		out.append({"says": Text.t("heals %d") % heal, "name": Text.t("Heals"), "value": str(heal)})
	match stat:
		"strength":
			var most := carry_capacity(hero, pack)
			out.append({"says": Text.t("carry %d") % most, "name": Text.t("Carry"), "value": str(most)})
		"intelligence":
			if Catalog.role(hero.role_id)["resource"] == "mana":
				out.append({"says": Text.t("MP %d") % hero.stats["maxMp"], "name": Text.t("Mana"), "value": str(hero.stats["maxMp"])})
			if out.is_empty():
				out.append({"says": Text.t("powers INT skills")})
		"dexterity":
			if out.is_empty():
				out.append({"says": Text.t("powers bows, daggers and DEX skills")})
		"defense":
			# Measured against a foe of the hero's own level (PIX-185).
			# Under armour's name, as the doll shows it (PIX-629: « DEF 11 »
			# beside the stat's own « DEF 5 » read as one number).
			var defense := HeroRules.total_defense(hero, pack)
			out.append({"says": Text.t("Armour %d") % defense, "name": Text.t("Armour"), "value": str(defense)})
			var aside := roundi(Bestiary.turned_aside(Bestiary.matched_attack(hero.level), defense) * 100)
			out.append({"says": Text.t("turns aside %d%% of a level-%d hit") % [aside, hero.level], "name": Text.t("Of a level-%d hit") % hero.level, "value": Text.percent(aside)})
		"endurance":
			out.append({"says": Text.t("HP %d") % hero.stats["maxHp"], "name": Text.t("Health"), "value": str(hero.stats["maxHp"])})
			if Catalog.role(hero.role_id)["resource"] == "endurance":
				out.append({"says": "%s %d" % [resource_label(hero.role_id), hero.stats["maxMp"]], "name": Text.t("Energy"), "value": str(hero.stats["maxMp"])})
				out.append({"says": Text.t("regen %d/s") % stamina_regen(hero), "name": Text.t("Refill"), "value": Text.t("%d/s") % stamina_regen(hero)})
	return out


## What a stat does, its numbers now, and after one more point (statInfo).
static func info(stat: String, hero: HeroState, pack: InventoryState) -> Dictionary:
	var after := HeroState.from_dict(hero.to_dict())
	apply_stat_point(after, stat)
	return {
		"blurb": Text.t(BLURBS[stat]), "now": readout(stat, hero, pack), "next": readout(stat, after, pack),
		"before": measures(stat, hero, pack), "after": measures(stat, after, pack),
	}
