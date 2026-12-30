class_name HeroRules
## areas: rank combat
## What the hero's numbers add up to, ported from src/game/hero/{character,
## skillTree,paths,ranks}.ts: stats with gear, armor, the passives of owned
## skills, the walked path and the quirks worn (PIX-621), level-ups. Pure
## functions over HeroState + InventoryState and the exported skill/path
## tables (combat.json).

const ARMOR_SLOTS := ["body", "offhand", "head", "hands", "feet", "neck", "ring1", "ring2"]
## What every passive can grant. The web's flee chance did nothing in a
## real-time fight; PIX-190 made those nodes move speed, a quicker dodge and
## a sure crit after one ("dodgeCrit"), and the later tiers add a share of
## damage dealt back as health ("lifeSteal"), stronger skills and heals.
## Gear's quirks (PIX-621) feed the same table and add three of their own: a
## blow that doesn't shove the hero ("noStagger"), a fight's first blow
## taken whole ("blocksFirstBlow", the Aegis's rule) and wolves that stand
## and fight a hero they would run from ("wolvesStand").
## The paths' own (30 December): swings ("blowPower"), wards ("wardBonus") and
## the dead or the beasts called up ("summonPower") a share stronger; skills
## that crit ("skillCrit") and follow each other sooner ("castHaste"); a share
## of a blow given back ("thorns") and of the whole health regained a second
## ("regen"); burns and poisons that bite harder ("ailPower"), stuns that hold
## longer ("stunTurns"), chains that leap further ("chainMore"); more damage to
## a foe already ailing ("againstBurn"...); an ailment that passes on as its
## foe falls ("spreads"); and getting up once, at that share of their health
## ("risesOnce", PlayerHealth.rises). The Crown's Own: whoever fights beside
## them a share harder ("besidePower", beside).
const NO_PASSIVES := {
	"defense": 0, "carryBonus": 0, "critChance": 0.0, "killRefundMp": 0,
	"goldBonus": 0.0, "lowHpBonus": 0.0, "stunResist": false, "poisonResist": false, "burnResist": false,
	"attackInflict": null, "moveSpeed": 0.0, "dodgeCooldown": 0.0, "dodgeCrit": false,
	"lifeSteal": 0.0, "skillPower": 0.0, "healBonus": 0.0,
	"noStagger": false, "blocksFirstBlow": false, "wolvesStand": false,
	"blowPower": 0.0, "wardBonus": 0.0, "summonPower": 0.0, "skillCrit": 0.0, "castHaste": 0.0,
	"thorns": 0.0, "regen": 0.0, "ailPower": 0.0, "stunTurns": 0, "chainMore": 0,
	"againstBurn": 0.0, "againstChill": 0.0, "againstPoison": 0.0, "againstStun": 0.0,
	"spreads": "", "risesOnce": 0.0, "besidePower": 0.0,
	# The uniques' own (Uniques), each on one piece in the world.
	"softStep": false, "missesFirstShot": false, "fourthRings": false, "sparesPotion": false,
	"paysTheFerryman": false, "deadKeepOff": false, "knowsChests": false, "freezesBack": false,
	"roadSpeed": 0.0, "sewsUp": false, "foodBonus": 0.0, "bestStat": false,
}
## However many nodes stack them: a hero no more than 40% quicker, a dodge
## no more than 60% sooner.
const MAX_MOVE_SPEED := 0.4
const MAX_DODGE_CUT := 0.6
const MAX_CAST_HASTE := 0.35


## Base stat plus everything worn (effectiveStat).
static func effective_stat(hero: HeroState, pack: InventoryState, stat: String) -> int:
	return int(hero.stats.get(stat, 0)) + pack.granted_stat(stat)


## A gear piece's armor: the item's, plus the forge's and the deep's bonus
## on apparel (gearArmor; PIX-218 keeps the deep's apart).
static func gear_armor(instance: Dictionary) -> int:
	var item := Catalog.item(instance["itemId"])
	return int(item.get("armor", 0)) + (_bonus(instance) if item["category"] == "apparel" else 0)


## A weapon's damage: the item's, plus the forge's and the deep's bonus (gearDamage).
static func gear_damage(instance: Dictionary) -> int:
	var item := Catalog.item(instance["itemId"])
	return int(item.get("damage", 0)) + (_bonus(instance) if item["category"] == "weapons" else 0)


static func _bonus(instance: Dictionary) -> int:
	return int(instance["bonus"]) + int(instance.get("deepBonus", 0))


static func total_armor(pack: InventoryState) -> int:
	# A worn set's own armour bonus (PIX-166) on top of its pieces'.
	var total := int(pack.set_bonus()["armor"])
	for slot: String in ARMOR_SLOTS:
		var instance := pack.gear_by_uid(pack.equipped.get(slot, ""))
		if not instance.is_empty():
			total += gear_armor(instance)
	return total


## Innate defense plus armor plus passives (totalDefense).
static func total_defense(hero: HeroState, pack: InventoryState) -> int:
	return int(hero.stats.get("defense", 0)) + total_armor(pack) + int(passives(hero, pack)["defense"])


## What a swing hits for before the dice: the weapon's stat, worn grants in,
## and the weapon's damage, bare hands 2. The doll, the Stats card and a
## real blow all read it (PIX-632: the card added the bare stat, one under
## the doll's ATK with a ring of strength on).
static func attack(hero: HeroState, pack: InventoryState) -> int:
	var held := weapon(pack)
	return effective_stat(hero, pack, weapon_stat(pack, hero)) + (gear_damage(held) if not held.is_empty() else 2)


## What a blow of `raw` takes from a foe of `defense` when somebody beside the
## hero strikes it: their companion, their animal, whoever they called.
static func beside(raw: float, defense: int, hero: HeroState, pack: InventoryState, roll: Callable) -> int:
	return Bestiary.through_armor(Bestiary.variance(raw * (1.0 + float(passives(hero, pack)["besidePower"])), roll), defense)


static func weapon(pack: InventoryState) -> Dictionary:
	return pack.gear_by_uid(pack.equipped.get("weapon", ""))


## The hero's own way with the weapon in hand (Bestiary.craft, PIX-693).
static func craft(hero: HeroState, pack: InventoryState) -> Dictionary:
	var held := weapon(pack)
	return Bestiary.craft(hero.role_id, "" if held.is_empty() else String(Catalog.item(held["itemId"]).get("sprite", "")))


## The stat the weapon in hand scales with; bare hands hit with strength. The
## sword that came out with its stone takes what `hero` has most of.
static func weapon_stat(pack: InventoryState, hero: HeroState) -> String:
	var held := weapon(pack)
	var asks: String = Catalog.item(held["itemId"]).get("scaling", "strength") if not held.is_empty() else "strength"
	if not passives(hero, pack)["bestStat"]:
		return asks
	var best := "strength"
	for stat: String in ["dexterity", "intelligence"]:
		if effective_stat(hero, pack, stat) > effective_stat(hero, pack, best):
			best = stat
	return best


## The path walked so far; pre-graph saves walk their spec (heroPath).
static func walked(hero: HeroState) -> Array:
	if hero.path is Array and not hero.path.is_empty():
		return hero.path
	return [hero.spec] if hero.spec else []


static func path_node(id: String) -> Dictionary:
	return Catalog.one(Bestiary.path_nodes(), id)


## Owned passive skills plus the deepest path step (getPassives + activeNode),
## the quirks `pack` wears (PIX-621), then what a skill lends them for now.
## Of two bites of one kind the harder is the one that lands, whichever comes
## first; of two kinds the last (a worn one, Frostweave's chill, over the
## tree's).
static func passives(hero: HeroState, pack: InventoryState) -> Dictionary:
	var merged := NO_PASSIVES.duplicate()
	var sources: Array = []
	var path := walked(hero)
	if not path.is_empty():
		sources.append(path_node(path[-1]).get("passive", {}))
	for node: Dictionary in Skills.own(hero):
		if node["kind"] == "passive" and node["id"] in hero.skill_nodes and node.has("passive"):
			sources.append(node["passive"])
	for quirk_id: String in pack.worn_quirks():
		sources.append(Economy.quirks()["all"][quirk_id]["passive"])
	for boon in hero.boons:
		sources.append(boon["passive"])
	for effects: Dictionary in sources:
		for key: String in effects:
			if key == "attackInflict":
				if effects[key] != null and (merged[key] == null or merged[key]["kind"] != effects[key]["kind"] or _bite(effects[key]) > _bite(merged[key])):
					merged[key] = effects[key]
			elif key == "spreads":
				merged[key] = effects[key]
			elif NO_PASSIVES[key] is bool:
				merged[key] = merged[key] or effects[key]
			else:
				merged[key] += effects[key]
	# Ranks beyond a finished tree (PIX-217).
	for track: Dictionary in Skills.beyond_tracks():
		var rank := int(hero.beyond.get(track["id"], 0))
		for key: String in ["skillPower", "lifeSteal"]:
			merged[key] += float(track.get(key, 0.0)) * rank
	merged["moveSpeed"] = minf(merged["moveSpeed"], MAX_MOVE_SPEED)
	merged["dodgeCooldown"] = minf(merged["dodgeCooldown"], MAX_DODGE_CUT)
	merged["castHaste"] = minf(merged["castHaste"], MAX_CAST_HASTE)
	return merged


## The owned passive skill that grants `key`, by its name: what it shows is its
## look's. "" for none.
static func granted_by(hero: HeroState, key: String) -> String:
	for node: Dictionary in Skills.own(hero):
		if node["id"] in hero.skill_nodes and node.get("passive", {}).has(key):
			return node["name"]
	return ""


## What a bite is worth, against another of its kind.
static func _bite(bite: Dictionary) -> float:
	return float(bite["chance"]) * int(bite["turns"]) * maxi(1, int(bite["power"]))


## An ailment as this hero gives it: their burns and poisons harder
## ("ailPower"), their stuns longer ("stunTurns").
static func infliction(given: Variant, passives: Dictionary) -> Variant:
	if not given is Dictionary:
		return given
	if given["kind"] == "stun":
		return given if int(passives["stunTurns"]) == 0 else given.merged({"turns": int(given["turns"]) + int(passives["stunTurns"])}, true)
	if float(passives["ailPower"]) == 0.0:
		return given
	return given.merged({"power": roundi(int(given["power"]) * (1.0 + float(passives["ailPower"])))}, true)


## How much harder this hero strikes a foe ailing so (no skill counts bleeding).
static func against(ailing: Array[String], passives: Dictionary) -> float:
	var harder := 1.0
	for kind in ailing:
		harder += float(passives.get("against" + kind.capitalize(), 0.0))
	return harder


## Five ranks: 1, 5, 10, 15 and 20 (PIX-190 added the last).
static func rank_index(level: int) -> int:
	return mini(4, floori(level / 5.0))


## Applies pending XP; returns levels gained. A level grows HP/MP by role,
## heals half of them (levelUpHeal, PIX-141: a level is a lift, not a free
## refill mid-fight), banks the stat points (statPointsPerLevel) and a skill
## point (two on reaching a new rank).
static func apply_level_ups(hero: HeroState) -> int:
	var growth: Dictionary = Catalog.role(hero.role_id)["growth"]
	var points := Bestiary.stat_points_per_level()
	var gained := 0
	while hero.xp >= hero.xp_to_next:
		hero.xp -= hero.xp_to_next
		hero.level += 1
		hero.xp_to_next = HeroState.xp_to_next_for(hero.level)
		hero.stats["maxHp"] = int(hero.stats["maxHp"]) + int(growth["maxHp"])
		hero.stats["maxMp"] = int(hero.stats["maxMp"]) + int(growth["maxMp"])
		hero.stat_points += points
		hero.skill_points += 1
		if rank_index(hero.level) > rank_index(hero.level - 1):
			hero.skill_points += 1
		var heal := Bestiary.level_up_heal()
		hero.hp = mini(int(hero.stats["maxHp"]), hero.hp + ceili(int(hero.stats["maxHp"]) * heal))
		hero.mp = mini(int(hero.stats["maxMp"]), hero.mp + ceili(int(hero.stats["maxMp"]) * heal))
		gained += 1
	return gained
