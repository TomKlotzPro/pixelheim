class_name Skills
## areas: rank screen
## The skill trees (hero/skillTree.ts) and the stat sheet (hero/statInfo.ts,
## applyStatPoint): what a point buys, which nodes can be learned, and the
## live numbers each stat drives, read through the real combat formulas so
## the sheet can't drift from the fight. Pure; GameState spends the points.

const STATS := ["strength", "intelligence", "dexterity", "defense", "endurance"]
const ABBR := {"strength": "STR", "intelligence": "INT", "dexterity": "DEX", "defense": "DEF", "endurance": "END", "best": "your best"}
const BLURBS := {
	"strength": "Melee attack with STR weapons and skills, and how much you can carry.",
	"intelligence": "The power of your skills and heals - and for casters, the size of the mana pool.",
	"dexterity": "Attack with bows, daggers and DEX skills (Aimed Shot, Backstab).",
	"defense": "The share of every hit you turn aside: each point helps, a little less than the last.",
	"endurance": "Grit: a little health for everyone, and for fighters the stamina pool and how fast it refills.",
}


## Every skill of a class, its paths' all together. A hero's own are `own`.
static func tree(role_id: String) -> Array:
	return Bestiary.skill_tree(role_id)


static func node(role_id: String, node_id: String) -> Dictionary:
	return Catalog.one(tree(role_id), node_id)


## [role, path] -> its skills, kept until the data is read again.
static var _grown := {}
static var _grown_at := -1


## The skills of a class that grow on `path_id` (a first step's id; "" for a
## hero who walks none yet): the craft, which every hero of the class has and
## whose skills name no path, and that path's own.
static func grown(role_id: String, path_id: String) -> Array:
	if _grown_at != Text.generation:
		_grown = {}
		_grown_at = Text.generation
	var key := role_id + ":" + path_id
	if not _grown.has(key):
		_grown[key] = tree(role_id).filter(func(entry: Dictionary) -> bool: return entry.get("path", path_id) == path_id)
	return _grown[key]


## The skills every hero of a class comes to use, whatever their path, in the
## order they open: the first is the one they begin with.
static func craft(role_id: String) -> Array:
	return grown(role_id, "").filter(func(entry: Dictionary) -> bool: return entry["kind"] == "active")


## The hero's own tree: a fire mage never learns ice.
static func own(hero: HeroState) -> Array:
	return grown(hero.role_id, path_of(hero))


## The path the hero walks, by its first step, "" before they choose one.
static func path_of(hero: HeroState) -> String:
	var walked := HeroRules.walked(hero)
	return "" if walked.is_empty() else String(walked[0])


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


## Every skill but the one they were born with taken out of the hero, and
## every rank beyond the tree, with what they grew; their points are the
## caller's to give back.
static func take_back(hero: HeroState) -> void:
	var born: String = Catalog.skill_roots(hero.role_id)[0]
	for node_id: String in hero.skill_nodes:
		var known := node(hero.role_id, node_id)
		var grew: Dictionary = Bestiary.gone_skills().get(node_id, {}) if known.is_empty() else known.get("grantStats", {})
		for stat: String in ["maxHp", "maxMp"]:
			hero.stats[stat] = int(hero.stats[stat]) - int(grew.get(stat, 0))
		if node_id != born and node_id in hero.skill_dock:
			hero.skill_dock[hero.skill_dock.find(node_id)] = ""
	for track: Dictionary in beyond_tracks():
		hero.stats["maxHp"] = int(hero.stats["maxHp"]) - int(track.get("maxHp", 0)) * int(hero.beyond.get(track["id"], 0))
	hero.beyond = {}
	hero.skill_nodes.assign([born])
	if not hero.skill_dock.is_empty():
		place_on_dock(hero, born)
	hero.hp = mini(hero.hp, int(hero.stats["maxHp"]))
	hero.mp = mini(hero.mp, int(hero.stats["maxMp"]))


## The skill points a hero of `level` has earned: one a level, one more a rank.
static func earned(level: int) -> int:
	return level - 1 + HeroRules.rank_index(level)


## A save from before the paths had skills of their own, set in the trees as
## they grow now: steps taken on two paths become the last one's whole line,
## and a hero who knows a skill that isn't on their tree, or not what it
## follows, has every point back to spend again. True when they do.
static func settle(hero: HeroState) -> bool:
	var walked := HeroRules.walked(hero)
	if not walked.is_empty():
		var last := HeroRules.path_node(walked[-1])
		var line := Bestiary.path_nodes().filter(func(step: Dictionary) -> bool:
			return step["roleId"] == last["roleId"] and step["branch"] == last["branch"] and int(step["tier"]) <= int(last["tier"])
		).map(func(step: Dictionary) -> String: return step["id"])
		if line != walked:
			hero.path = line
			hero.spec = line[0]
	var mine := own(hero)
	var fits := func(node_id: String) -> bool:
		var entry: Dictionary = Catalog.one(mine, node_id)
		return not entry.is_empty() and (not entry.has("requires") or entry["requires"] in hero.skill_nodes)
	if Catalog.skill_roots(hero.role_id)[0] in hero.skill_nodes and hero.skill_nodes.all(fits):
		return false
	take_back(hero)
	hero.skill_points = earned(hero.level)
	return true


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


## A point to spend, on the hero's own tree, not yet owned, its parent owned
## (canBuyNode), and the level its tier asks (skillTierLevels).
static func can_buy(hero: HeroState, entry: Dictionary) -> bool:
	if hero.skill_points <= 0 or entry["id"] in hero.skill_nodes or hero.level < tier_level(entry) or not on_tree(hero, entry):
		return false
	return not entry.has("requires") or entry["requires"] in hero.skill_nodes


## Whether a skill grows on this hero's tree.
static func on_tree(hero: HeroState, entry: Dictionary) -> bool:
	return not entry.has("path") or entry["path"] == path_of(hero)


## Whether a skill point has something to buy now (PIX-207): a node of the
## tree, or once it's whole a rank beyond it (PIX-217); with everything
## learned, the points wait without nagging.
static func can_spend(hero: HeroState) -> bool:
	return tree_open(hero) or beyond_open(hero)


## A point to spend and a node of the tree to spend it on.
static func tree_open(hero: HeroState) -> bool:
	return hero.skill_points > 0 and own(hero).any(func(entry: Dictionary) -> bool: return can_buy(hero, entry))


## Every node of the hero's tree learned (PIX-217), their path's too.
static func tree_whole(hero: HeroState) -> bool:
	return path_of(hero) != "" and own(hero).all(func(entry: Dictionary) -> bool: return entry["id"] in hero.skill_nodes)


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


## The level a node's tier opens at (skillTierLevels): the craft's bough on
## one ladder, a path's two on another, which starts at the level the path
## is chosen. The two together open just ahead of a hero's points (one a
## level, one more a rank): a point earned always has a node to buy, a
## choice of two or more once a path is walked, until the tree is whole at
## 15 and the ranks beyond take the rest (PIX-233).
static func tier_level(entry: Dictionary) -> int:
	var levels: Array = Bestiary.skill_tier_levels()["path" if entry.has("path") else "craft"]
	return int(levels[int(entry["tier"])])


## The level the hero's next tier opens at, 0 once every tier is open. A hero
## with no path yet waits for theirs too.
static func next_tier_level(hero: HeroState) -> int:
	var next := 0
	var first := int(Bestiary.skill_tier_levels()["path"][0])
	if path_of(hero) == "" and hero.level < first:
		next = first
	for entry: Dictionary in own(hero):
		var opens := tier_level(entry)
		if opens > hero.level and (next == 0 or opens < next):
			next = opens
	return next


## What a point with nothing to buy yet is waiting for (PIX-233): the level
## the next skills open at, "" when a point can be spent or none is waiting.
static func next_skills_note(hero: HeroState) -> String:
	if hero.skill_points <= 0 or can_spend(hero):
		return ""
	# The page that asks for their path opens by itself, and has been answered
	# by the time this is read.
	if path_of(hero) == "" and Ranks.pending_tier(hero) == 1:
		return ""
	var next := next_tier_level(hero)
	return "" if next == 0 else Text.t("Next skills at level %d.") % next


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
	var nodes := own(hero)
	for entry: Dictionary in nodes:
		if entry["kind"] != "active" or entry["id"] not in hero.skill_nodes:
			continue
		var skill: Dictionary = entry["skill"].duplicate()
		for upgrade: Dictionary in nodes:
			if upgrade["kind"] == "upgrade" and upgrade["id"] in hero.skill_nodes and bettered(upgrade) == entry["id"]:
				skill.merge(upgrade["patch"], true)
		skill["key"] = entry["id"]
		skills.append(priced(hero, skill))
	var path := HeroRules.walked(hero)
	if not path.is_empty():
		var signature: Dictionary = HeroRules.path_node(path[-1])["signature"].duplicate()
		signature["key"] = "path"
		skills.append(priced(hero, signature))
	return skills


## The skill an upgrade betters: the one it follows, unless it says another
## (`betters`: one of the craft's, from a path's bough).
static func bettered(upgrade: Dictionary) -> String:
	return upgrade.get("betters", upgrade.get("requires", ""))


## What learning `entry` changes in this hero's own numbers, for the Skills
## page's card: [what, before, after] each, the hero as they are on the side
## they stand on. An active skill changes none: it brings numbers of its own.
static func change(hero: HeroState, pack: InventoryState, entry: Dictionary) -> Array:
	var known: bool = entry["id"] in hero.skill_nodes
	var before := HeroState.from_dict(hero.to_dict())
	var after := HeroState.from_dict(hero.to_dict())
	before.skill_nodes.erase(entry["id"])
	for side: HeroState in [before, after]:
		# An upgrade out of reach still betters its skill, and a path not yet
		# walked is walked for the look of it.
		if not on_tree(side, entry):
			side.path = [entry["path"]]
		if entry["kind"] == "upgrade" and bettered(entry) not in side.skill_nodes:
			side.skill_nodes.append(bettered(entry))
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
		var was := _known(before, bettered(entry))
		var now := _known(after, bettered(entry))
		if now["kind"] == "heal":
			row.call(Text.t("Heals"), str(heal_power(before, pack, was)), str(heal_power(after, pack, now)))
		elif now["kind"] == "damage":
			row.call(Text.t("Damage"), str(shown_power(before, pack, was)), str(shown_power(after, pack, now)))
		for part: String in ["field", "summon"]:
			row.call(Text.t("Lasts"), _seconds(float(was.get(part, {}).get("seconds", 0))), _seconds(float(now.get(part, {}).get("seconds", 0))))
		row.call(Text.t("They are"), str(int(was.get("summon", {}).get("count", 0))), str(int(now.get("summon", {}).get("count", 0))))
		var mark: Dictionary = now.get("inflicts", {})
		if not mark.is_empty():
			var had: Dictionary = was["inflicts"]
			row.call(Text.t(INFLICTS[mark["kind"]]), _share(had["chance"]), _share(mark["chance"]))
			row.call(Text.t("Damage a second"), str(int(had["power"])), str(int(mark["power"])))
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
	row.call(Text.t("Dodge every"), _seconds(roll * (1.0 - float(had["dodgeCooldown"]))), _seconds(roll * (1.0 - float(has["dodgeCooldown"]))))
	if has["attackInflict"] != null:
		var bite: Dictionary = has["attackInflict"]
		var bit: Dictionary = had["attackInflict"] if had["attackInflict"] != null else {"chance": 0.0, "power": 0}
		row.call(Text.t(INFLICTS[bite["kind"]]), _share(bit["chance"]), _share(bite["chance"]))
	return rows


## The passives said as a share, by what `change` calls them.
const SHARES := {
	"critChance": "Crit chance", "lowHpBonus": "Below 30% HP", "lifeSteal": "Your blows heal",
	"skillPower": "Skill power", "healBonus": "Your heals", "goldBonus": "Gold from kills", "moveSpeed": "Pace",
	"blowPower": "Your blows", "wardBonus": "Your wards", "summonPower": "Those you call", "skillCrit": "Skills crit", "castHaste": "Skills sooner",
	"thorns": "Given back", "regen": "Health a second", "ailPower": "Burns and poisons", "risesOnce": "You rise with",
	"againstBurn": "On the burning", "againstChill": "On the chilled", "againstPoison": "On the poisoned", "againstStun": "On the stunned",
}
## An ailment's chance, as `change` calls it.
const INFLICTS := {"stun": "Stun chance", "poison": "Poison chance", "burn": "Burn chance", "chill": "Chill chance"}


static func _share(value: float) -> String:
	return "0" if is_zero_approx(value) else Text.percent(roundi(value * 100))


static func _seconds(value: float) -> String:
	return Text.t("%s s") % Text.decimal(value)


static func _known(hero: HeroState, key: String) -> Dictionary:
	return Catalog.one(hero_skills(hero), key, "key")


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
## (`flat`), with the passives that bless heals (PIX-190); a strike that mends
## as well, its `mends` in place of its power.
static func heal_power(hero: HeroState, pack: InventoryState, skill: Dictionary) -> int:
	var power := skill_power(hero, pack, skill) if skill["kind"] == "heal" else roundi(HeroRules.effective_stat(hero, pack, skill["stat"]) * float(skill.get("mends", 0.0)))
	return roundi((power + int(skill.get("flat", 0))) * (1.0 + float(HeroRules.passives(hero, pack)["healBonus"])))


## What a skill's ward takes in the hero's place.
static func ward_power(hero: HeroState, pack: InventoryState, skill: Dictionary) -> int:
	var ward: Dictionary = skill["ward"]
	var power := HeroRules.effective_stat(hero, pack, skill["stat"]) * float(ward["multiplier"]) + int(ward["flat"])
	return roundi(power * (1.0 + float(HeroRules.passives(hero, pack)["wardBonus"])))


## How hard those `skill` calls strike, before each one's own share of it
## (summons.json), and how long they stay: the passive that lends them strength
## lends them as much time.
static func summon_power(hero: HeroState, pack: InventoryState, skill: Dictionary) -> float:
	return HeroRules.effective_stat(hero, pack, skill["stat"]) * float(skill["summon"].get("power", 1.0)) * (1.0 + float(HeroRules.passives(hero, pack)["summonPower"]))


static func summon_seconds(hero: HeroState, pack: InventoryState, skill: Dictionary) -> float:
	return float(skill["summon"]["seconds"]) * (1.0 + float(HeroRules.passives(hero, pack)["summonPower"]))


static func carry_capacity(hero: HeroState, pack: InventoryState) -> int:
	return 60 + HeroRules.effective_stat(hero, pack, "strength") * 3 + int(HeroRules.passives(hero, pack)["carryBonus"]) + Pets.bags(GameState.settlement)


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
	if stat == HeroRules.weapon_stat(pack, hero):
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
			elif skill.get("kind") == "damage":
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
