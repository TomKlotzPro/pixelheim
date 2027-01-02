class_name Bestiary
## areas: combat
## The monsters and what fighting them pays, ported from src/game/combat
## (monsters, encounters, drops, combat formulas) and hero/mastery.ts. Pure
## functions over combat.json; every chance arrives as a `roll` callable
## returning 0..1, called in the web's order, so tests can replay its dice.

static var _doc := {}


static func _data() -> Dictionary:
	if _doc.is_empty():
		_doc = Text.doc("combat")
		# A region dungeon's planned floors keep their packs in their plans
		# (PIX-255): they live here with the others.
		_doc["spawns"].append_array(Depths.planned_spawns())
	return _doc


static func monster(id: String) -> Dictionary:
	return _data()["monsters"].get(id, {})


## Every kind, in the bestiary's order. What other scripts ask of
## combat.json is a func a question from here on (PIX-361), so the table's
## shape stays in this file.
static func monster_ids() -> Array:
	return _data()["monsters"].keys()


static func region_ids() -> Array:
	return _data()["regions"].keys()


## Every pack in the world, the planned floors' too.
static func all_spawns() -> Array:
	return _data()["spawns"]


## A boss's phases and moves, {} for a foe without (only bosses have them).
static func boss_pattern(id: String) -> Dictionary:
	return _data()["bossPatterns"].get(id, {})


static func boss_attack(move: String) -> Dictionary:
	return _data()["bossAttacks"][move]


## A kind's own trick (PIX-489, combat.json's "tricks"), {} for a kind without.
static func trick(monster_id: String) -> Dictionary:
	var found: Variant = _data()["tricks"].get(monster_id)
	return found if found is Dictionary else {}


## An elite family's moves, {} for a family without.
static func elite_moves(family: String) -> Dictionary:
	return _data()["eliteMoves"].get(family, {})


## How long a stun is halved after one takes hold: {elite, boss} (PIX-186).
static func stun_guard() -> Dictionary:
	return _data()["stunGuard"]


## The hero's dodge roll: {speed, seconds, iframes, cooldown}.
static func dodge_rules() -> Dictionary:
	return _data()["dodge"]


## A drink that mends taken in play (PIX-694): the `seconds` it takes, the
## share of their `pace` the hero keeps meanwhile, and the `cooldown` from
## its first swallow to the next one's in a fight.
static func drink_rules() -> Dictionary:
	return _data()["drink"]


## A role's own way with a weapon's kind (its item's sprite, "" for bare
## hands): the last-instant roll every hero has (`timing`), and the rhythm
## that role fights with it, else the weapon's own (WeaponCraft).
static func craft(role_id: String, weapon: String) -> Dictionary:
	var rules: Dictionary = _data()["craft"]
	var rhythm := String((rules["roles"].get(role_id, {}) as Dictionary).get(weapon, rules["weapons"].get(weapon, "")))
	return {"timing": rules["timing"]}.merged(rules["rhythms"].get(rhythm, {}))


## How far every blow reaches (PIX-410): Reach reads it.
static func reach_rules() -> Dictionary:
	return _data()["reach"]


## Family id -> the name its mastery reads.
static func family_names() -> Dictionary:
	return _data()["familyNames"]


## The title a family's mastery tier gives (from 1): "Beast Slayer I",
## one of them (PIX-657: "Beasts Slayer I" put the family's plural before
## it), « Tueur de bêtes I ».
static func slayer(family: String, tier: int) -> String:
	return Text.t("{one} Slayer {tier}").format({
		"one": _data()["familyOne"][family], "many": String(family_names()[family]).to_lower(), "tier": ["I", "II", "III"][tier - 1]})


static func mastery_tiers() -> Array:
	return _data()["masteryTiers"]


## Every rank's path node, all roles.
static func path_nodes() -> Array:
	return _data()["pathNodes"]


static func stat_points_per_level() -> int:
	return int(_data()["statPointsPerLevel"])


## The share of max HP and MP a level-up gives back.
static func level_up_heal() -> float:
	return float(_data()["levelUpHeal"])


static func skill_tree(role_id: String) -> Array:
	return _data()["skillTrees"].get(role_id, [])


static func beyond_tracks() -> Array:
	return _data()["beyondTree"]["tracks"]


## The levels a bough's six tiers open at: the "craft" every hero of a class
## has, and the "path" theirs grows once they walk one.
static func skill_tier_levels() -> Dictionary:
	return _data()["skillTierLevels"]


## The skills no tree holds any more, by id: the stats each had given, to be
## taken back from a hero who had learned one (Skills.take_back).
static func gone_skills() -> Dictionary:
	return _data()["goneSkills"]


## The named foes (PIX-156), by id.
static func named_foes() -> Dictionary:
	return _data()["named"]


static func pack_rules() -> Dictionary:
	return _data()["packs"]


## Region id -> the material its patches grow and its fights leave.
static func region_materials() -> Dictionary:
	return _data()["regionMaterials"]


static func escort(escort_id: String) -> Dictionary:
	return _data()["escorts"][escort_id]


static func gathering_rules() -> Dictionary:
	return _data()["gathering"]


## {regrowSteps, catches}: a spot's catches when it names none.
static func fishing_rules() -> Dictionary:
	return _data()["fishing"]


static func fishing_spots() -> Array:
	return _data().get("fishingSpots", [])


## The loot pool a level rolls from: the deepest whose floor it has reached.
static func drop_pool(level: int) -> Dictionary:
	var pools: Array = _data()["dropPools"]
	var pool: Dictionary = pools[0]
	for entry: Dictionary in pools:
		if int(entry["floor"]) <= level:
			pool = entry
	return pool


static func is_boss(id: String) -> bool:
	return id in _data()["bossIds"]


## A boss, or a named monster (PIX-156): it fights like one - the boss bar,
## its music and its roar - gives up a chase only for good reasons (lost,
## blocked or led out of its ground: PIX-288, never a few steps' walk), and
## falls like one, the world holding its breath (PIX-232).
static func fights_like_boss(fighter: Dictionary) -> bool:
	return is_boss(String(fighter["id"])) or fighter.has("named")


## Monster health over its row's (PIX-377): the rows were sized for the web's
## turns, and in real time a hero at a wild foe's level felled it in a second
## (playtest 4a). HEALTH_SCALE from FULL_HEALTH_LEVEL up, tapering to
## LOW_HEALTH_SCALE at level 1 so the forest and the coast stay fair to a new
## hero; elites and night packs grow on top. Bosses and named foes have
## their own (boss_health_scale).
const HEALTH_SCALE := 6.5
const LOW_HEALTH_SCALE := 1.5
const FULL_HEALTH_LEVEL := 6
## A boss's or a named foe's (PIX-377): BOSS_HEALTH_SCALE at level 5, falling
## to TOP_BOSS_HEALTH_SCALE at 21, as the rows grow fifteenfold from Greymaw
## to the Hollow King while a matched hero's blows grow about twofold: about
## 15-25 s of a matched hero's swings and skills each.
const BOSS_HEALTH_SCALE := 7.5
const TOP_BOSS_HEALTH_SCALE := 2.2
## A boss's or a named foe's blows over its row's (PIX-377 step 2): standing
## still and trading blows cost two or three potions a boss, so the dodge is
## the skill and a potion the backup.
const BOSS_ATTACK_SCALE := 0.8
## The taper from level 1 up eases in (PIX-377 step 2): a level-1 hero lost
## 63% to a level-4 wolf.
const HEALTH_TAPER := 1.5


static func health_scale(level: int) -> float:
	return lerpf(LOW_HEALTH_SCALE, HEALTH_SCALE, pow(clampf((level - 1) / float(FULL_HEALTH_LEVEL - 1), 0.0, 1.0), HEALTH_TAPER))


static func boss_health_scale(level: int) -> float:
	return lerpf(BOSS_HEALTH_SCALE, TOP_BOSS_HEALTH_SCALE, clampf((level - 5) / 16.0, 0.0, 1.0))


## A fighting monster (spawnMonster): elites hit and pay half again, and armor
## up 30%; their health grows by combat.json's eliteHp (PIX-186: sized for
## real time, where a hero swings every 0.45 s), all of it by health_scale.
static func spawn(monster_id: String, elite := false, lift := 0) -> Dictionary:
	var base := monster(monster_id)
	# Lifted above its kind on the mountain, or below it on the Night of
	# Ash (PIX-197: the hounds and embers a first-night hero can take).
	if lift != 0:
		base = lifted(base, lift)
	var mult := 1.5 if elite else 1.0
	var max_hp := roundi(float(base["maxHp"]) * health_scale(int(base.get("level", 1))) * (float(_data()["eliteHp"]) if elite else 1.0))
	var fighter := {
		"id": monster_id,
		"name": Text.t("Elite %s") % base["name"] if elite else String(base["name"]),
		"elite": elite,
		"hp": max_hp,
		"maxHp": max_hp,
		"attack": roundi(base["attack"] * mult),
		"defense": roundi(base["defense"] * (1.3 if elite else 1.0)),
		"xp": roundi(base["xp"] * mult),
		"gold": roundi(base["gold"] * mult),
		"inflicts": base.get("inflicts"),
	}
	if lift != 0:
		fighter["level"] = base["level"]
	return fighter


## A fighter's level: lifted on the mountain, else its kind's (PIX-188).
static func level_of(fighter: Dictionary) -> int:
	return int(fighter.get("level", monster(fighter["id"]).get("level", 1)))


## How a level reads beside the hero's (PIX-188), by the gap: the seal it is
## written on (EnemyDrawing.show_level).
static func gap(level: int, hero_level: int) -> String:
	var over := level - hero_level
	return "far" if over >= 3 else "above" if over >= 1 else "match" if over >= -1 else "below"


## A monster `lift` levels above its kind (PIX-170; a dungeon floor's foes,
## the Kings' Vault's the highest, PIX-257): each stat grows by the ratio of combat.json's floorLift
## curve at the new level to the curve at its own.
## Its poison and burn bite harder by the attack curve's ratio (PIX-186: a
## floor-2 goblin at level 12 no longer poisons for 2).
static func lifted(base: Dictionary, lift: int) -> Dictionary:
	var out := base.duplicate()
	var level := int(base["level"])
	var curves: Dictionary = _data()["floorLift"]["curves"]
	for stat: String in curves:
		out[stat] = roundi(float(base[stat]) * _grown(curves[stat], level, level + lift))
	if base.get("inflicts") is Dictionary:
		var inflicts: Dictionary = base["inflicts"].duplicate()
		inflicts["power"] = roundi(float(inflicts["power"]) * _grown(curves["attack"], level, level + lift))
		out["inflicts"] = inflicts
	out["level"] = level + lift
	return out


## A curve (a + b*L + c*L*L) at `to` over at `from`.
static func _grown(curve: Array, from: int, to: int) -> float:
	var at := func(l: int) -> float: return float(curve[0]) + float(curve[1]) * l + float(curve[2]) * l * l
	return at.call(to) / at.call(from)


## The lift that brings `monster_id` to `level` (none below its own).
static func lift_to(monster_id: String, level: int) -> int:
	return maxi(0, level - int(monster(monster_id).get("level", level)))


static func region(region_id: String) -> Dictionary:
	return _data()["regions"].get(region_id, {})


## Visible spawn points on a map (SPAWNS). A deep floor's (PIX-643) are in
## its plan alone: a floor a day would never end the list.
static func spawns_on(map_id: String) -> Array:
	if Depths.below(map_id) > 0:
		return Depths.plan(map_id)["spawns"]
	return _data()["spawns"].filter(func(spawn: Dictionary) -> bool: return spawn["mapId"] == map_id)


## Who lives at a spawn, fixed per spawn: what you see is what you fight (spawnSpecies).
## A spawn's species: the one its data names (PIX-143: the forest's wolves),
## else what its region and position decide.
static func species_of(spawn: Dictionary, region_id: String) -> String:
	if spawn.has("species"):
		return spawn["species"]
	return species_at(region_id, Vector2i(spawn["x"], spawn["y"]))


## What a monster may drop besides the floor's loot (PIX-143): [{itemId,
## chance}] - a wolf's pelt, an imp's horn, Fafnyr's scale.
static func drops_of(monster_id: String) -> Array:
	return monster(monster_id).get("drops", [])


static var _found := {}
## kind -> the regions where it comes out only after dark, named so (PIX-252).
static var _found_at_night := {}
## kind -> the first spawn whose pack is of it: {id, mapId, x, y, region} (PIX-239).
static var _homes := {}


## Where a monster lives: the regions with a pack of it (a dungeon's floors
## are its region's), then the regions where it comes out only after dark,
## saying so ("the Ash Fields by night", PIX-252): a hint's first few are
## where it is at any hour.
static func where_found(monster_id: String) -> Array[String]:
	_learn_places()
	var out: Array[String] = []
	# Named as read, by the map's name today (PIX-560: the ash healed).
	for region_id: String in _found.get(monster_id, []):
		out.append(_said(region_id))
	for region_id: String in _found_at_night.get(monster_id, []):
		out.append(Text.t("%s by night") % _said(region_id))
	return out


static func _said(region_id: String) -> String:
	var name := Lamps.said(region_id)
	return name if name != "" else region_id


## The first spawn in the wild whose pack is of `monster_id`: {mapId, x, y},
## or {} when none is (the way to a hunting quest, PIX-239). A pack out at
## every hour first (PIX-252), so the way never leads to an empty camp;
## then one out by day, then one of the night. Where that pack lives now, if
## the crown has moved it on (Realm).
static func home_of(monster_id: String) -> Dictionary:
	_learn_places()
	return Realm.housed(_homes.get(monster_id, {}), GameState.settlement)


## The first kind that drops `item_id` and lives somewhere (home_of), or "":
## the way to a pelt somebody asked for.
static func carrier_of(item_id: String) -> String:
	for monster_id: String in monster_ids():
		if not home_of(monster_id).is_empty() and drops_of(monster_id).any(func(drop: Dictionary) -> bool: return drop["itemId"] == item_id):
			return monster_id
	return ""


## Who lives where, learned once from the spawns.
static func _learn_places() -> void:
	if not _found.is_empty():
		return
	var maps := {}
	# kind -> region -> whether a pack of it is out there by day.
	var by_day := {}
	var home_rank := {}
	for spawn: Dictionary in _data()["spawns"]:
		if not maps.has(spawn["mapId"]):
			maps[spawn["mapId"]] = MapData.load_by_id(spawn["mapId"])
		var region_id: String = maps[spawn["mapId"]].region_at(Vector2i(spawn["x"], spawn["y"]))
		var species := species_of(spawn, region_id)
		var seen: Dictionary = by_day.get(species, {})
		seen[region_id] = seen.get(region_id, false) or Packs.is_out(spawn, false)
		by_day[species] = seen
		var rank: int = {"": 0, "day": 1}.get(String(spawn.get("hours", "")), 2)
		if rank < int(home_rank.get(species, 99)):
			home_rank[species] = rank
			_homes[species] = {"id": spawn["id"], "mapId": spawn["mapId"], "x": int(spawn["x"]), "y": int(spawn["y"]), "region": region_id}
	for species: String in by_day:
		var places: Array[String] = []
		var at_night: Array[String] = []
		for region_id: String in by_day[species]:
			if by_day[species][region_id]:
				places.append(region_id)
			else:
				at_night.append(region_id)
		_found[species] = places
		_found_at_night[species] = at_night


## Weighted as the region says (PIX-183: an Ash Fields spawn is twice as
## likely orcs as imps), picked by the cell so it stays put.
static func species_at(region_id: String, cell: Vector2i) -> String:
	var monsters: Array = region(region_id)["monsters"]
	var total := 0
	for entry: Dictionary in monsters:
		total += int(entry.get("weight", 1))
	var pick := absi(hash(cell)) % maxi(1, total)
	for entry: Dictionary in monsters:
		pick -= int(entry.get("weight", 1))
		if pick < 0:
			return entry["monsterId"]
	return monsters[0]["monsterId"]


## The loot pool a wild kill rolls from (PIX-183): its region's, but never
## above the foe's own level - a Mirefen skeleton drops a skeleton's loot,
## its mimic a mimic's.
static func wild_drop_floor(region_id: String, fighter: Dictionary) -> int:
	var cap := int(region(region_id).get("dropFloor", 1))
	var level := int(fighter.get("level", monster(fighter["id"]).get("level", 1)))
	return clampi(level, 1, cap)


## Wild kills pay reduced xp and gold: dungeons stay the main progression
## (XP more so than gold, PIX-141: the wilds are for gathering, not farming).
## The Reach's chapters and their caves pay more XP than the fields (PIX-189):
## a region's "wildXp" over the game's.
static func wild(fighter: Dictionary, region_id := "") -> Dictionary:
	var share := float(region(region_id).get("wildXp", _data()["wildXpMult"]))
	fighter["xp"] = roundi(fighter["xp"] * share)
	fighter["gold"] = roundi(fighter["gold"] * float(_data()["wildRewardMult"]))
	return fighter


## The XP a kill pays a hero of `hero_level` (PIX-141): full against a match,
## 15% less per level the hero stands above the monster, never under a tenth;
## 5% more per level the monster stands above the hero, up to a quarter (PIX-189).
static func xp_for(fighter: Dictionary, hero_level: int) -> int:
	var gap: Dictionary = _data()["xpGap"]
	var monster: Dictionary = _data()["monsters"].get(fighter["id"], {})
	# A named monster (PIX-156) stands at its own level, not its kind's.
	var above := hero_level - int(fighter.get("level", monster.get("level", hero_level)))
	var share := clampf(1.0 - float(gap["falloff"]) * maxi(0, above), float(gap["floor"]), 1.0)
	share += minf(float(gap["aboveBonus"]) * maxi(0, -above), float(gap["aboveCap"]))
	return roundi(int(fighter["xp"]) * share)


## The XP the Bestiary's row shows for a kind (PIX-494): what a kill of it
## as `seen` (the monster's row, lifted to where it was met) pays a hero of
## `hero_level` now - the wild's share where its pack lives (home_of) and
## the gap between their levels, as the "+N XP" over a kill - not the row's
## own figure (a Dire Wolf read "23 xp" and paid a new hero 7). A kind of no
## pack (a boss) pays its row's.
static func xp_shown(monster_id: String, seen: Dictionary, hero_level: int) -> int:
	var fighter := seen.merged({"id": monster_id}, true)
	var home := home_of(monster_id)
	if not home.is_empty():
		fighter = wild(fighter, home["region"])
	return xp_for(fighter, hero_level)


static func variance(base: float, roll: Callable) -> int:
	return maxi(1, roundi(base * (0.85 + roll.call() * 0.3)))


static func family_of(monster_id: String) -> String:
	return _data()["families"].get(monster_id, "")


static func mastery_tier(mastery: Variant, family: String) -> int:
	var kills: int = (mastery if mastery is Dictionary else {}).get(family, 0)
	var tier := 0
	for entry: Dictionary in _data()["masteryTiers"]:
		if kills >= entry["kills"]:
			tier += 1
	return tier


## Damage bonus against a monster's family (masteryBonus).
static func mastery_bonus(mastery: Variant, monster_id: String) -> float:
	var family := family_of(monster_id)
	if family == "":
		return 0.0
	var tier := mastery_tier(mastery, family)
	return float(_data()["masteryTiers"][tier - 1]["bonus"]) if tier > 0 else 0.0


## What gets through armour (PIX-185): a hit loses the share
## weight*armor / (raw + weight*armor) of itself, so every point of armour
## helps, ever less, and none makes anyone immune.
static func through_armor(raw: int, armor: float) -> int:
	var weighted := float(_data()["armor"]["weight"]) * maxf(0.0, armor)
	return maxi(1, roundi(float(raw) * raw / (raw + weighted)))


## The share of a hit `armor` turns aside, 0..1.
static func turned_aside(raw: float, armor: float) -> float:
	var weighted := float(_data()["armor"]["weight"]) * maxf(0.0, armor)
	return weighted / (raw + weighted) if raw + weighted > 0 else 0.0


## How hard a foe of `level` hits: the median attack of every kind (bosses
## aside) brought to that level along the floorLift curve. What the stat
## sheet measures armour against, and the balance test fights.
static func matched_attack(level: int) -> float:
	var attacks: Array[int] = []
	for id: String in _data()["monsters"]:
		if is_boss(id):
			continue
		var base := monster(id)
		attacks.append(int(lifted(base, level - int(base["level"]))["attack"]))
	attacks.sort()
	var middle := attacks.size() / 2
	return attacks[middle] if attacks.size() % 2 == 1 else (attacks[middle - 1] + attacks[middle]) / 2.0


## How much harder a hero strikes this one: near its end, if a passive of
## theirs says so, and by their mastery of its family.
static func harder(hero: HeroState, passives: Dictionary, fighter: Dictionary) -> float:
	var near_end: bool = float(fighter["hp"]) / fighter["maxHp"] < 0.3
	return (1.0 + (float(passives["lowHpBonus"]) if near_end else 0.0)) * (1.0 + mastery_bonus(hero.mastery, fighter["id"]))


## A skill that lands (heroSkillDamage): the skill's power and what the
## hero's passives add to it, through the variance; skills pierce half the
## foe's armour.
static func hero_skill_damage(hero: HeroState, pack: InventoryState, skill: Dictionary, fighter: Dictionary, roll: Callable) -> int:
	var passives := HeroRules.passives(hero, pack)
	var raw := Skills.skill_power(hero, pack, skill) * (1.0 + float(passives["skillPower"])) * harder(hero, passives, fighter)
	return through_armor(variance(raw, roll), int(fighter["defense"]) / 2.0)


## A swing that lands (heroAttackDamage): scaling stat plus weapon, what the
## passives add to it, crits, execution bonus, mastery, through the monster's
## defense.
## `song_crit`: what Loras's song adds when `inspired` (more with his horn, PIX-157).
## `extra_crit`: a crit chance from outside the hero's skills (PIX-179: a banner at home).
static func hero_attack_damage(hero: HeroState, pack: InventoryState, fighter: Dictionary, inspired: bool, roll: Callable, song_crit := 0.12, extra_crit := 0.0) -> int:
	return int(hero_attack(hero, pack, fighter, inspired, roll, song_crit, extra_crit)["damage"])


## The same swing as {damage, crit} (PIX-209), so a crit can look like one.
static func hero_attack(hero: HeroState, pack: InventoryState, fighter: Dictionary, inspired: bool, roll: Callable, song_crit := 0.12, extra_crit := 0.0) -> Dictionary:
	var raw := float(HeroRules.attack(hero, pack))
	var passives := HeroRules.passives(hero, pack)
	var chance: float = passives["critChance"] + (song_crit if inspired else 0.0) + extra_crit
	var crit: bool = chance > 0 and roll.call() < chance
	if crit:
		raw *= 1.5
	raw *= (1.0 + float(passives["blowPower"])) * harder(hero, passives, fighter)
	return {"damage": through_armor(variance(raw, roll), int(fighter["defense"])), "crit": crit}


## A monster's hit on the hero (monsterAttackDamage), through the hero's
## armour; a rallied foe's (PIX-644, TrickBrain's rally) harder by its pack's
## roar.
static func monster_attack_damage(fighter: Dictionary, hero: HeroState, pack: InventoryState, roll: Callable) -> int:
	return through_armor(variance(float(fighter["attack"]) * float(fighter.get("rallied", 1.0)), roll), HeroRules.total_defense(hero, pack))


## A kill's drop, or {} (rollDrop): chance by kind, then gear (gearShare by
## kind: a boss always drops gear, PIX-191) with a rarity roll, or a stack.
## Kills roll dropPools by the foe's level (`floor_level`, never above its
## region's cap); a floor that forges (`forged`: the Kings' Vault's, PIX-257)
## forges its gear that deep (InventoryState.deepen, PIX-191).
## A boss's is one a hero of `role_id` has a use for (Uniques.serves) every other
## time at least: the throw's low half picks among those, its high half among all.
## Returns {kind: "gear"|"stack", ...}.
static func roll_drop(floor_level: int, kind: String, roll: Callable, forged := 0, luck := 0.0, role_id := "") -> Dictionary:
	if roll.call() >= float(_data()["dropChance"][kind]) + luck:
		return {}
	var pool := drop_pool(floor_level)
	if roll.call() < float(_data()["gearShare"][kind]):
		var picks: Array = pool["gearIds"]
		var thrown: float = roll.call()
		if kind == "boss" and role_id != "":
			if thrown < 0.5:
				picks = picks.filter(func(id: String) -> bool: return Uniques.serves(id, role_id))
			thrown = fmod(thrown * 2.0, 1.0)
		var item_id: String = picks[floori(thrown * picks.size())]
		var rarity := _roll_rarity(_data()["rarityWeights"][kind], roll)
		var gear := InventoryState.create_gear(item_id, rarity, roll)
		if forged > 0:
			InventoryState.deepen(gear, forged, roll)
		return {"kind": "gear", "gear": gear}
	return {"kind": "stack", "itemId": _pick(pool["stackIds"], roll)}


## Who stands in a wild pack (PIX-191): the spawn's own kind leads, the rest
## are the region's mix by weight - never more than four levels above the
## leader, so a pack of orcs by the road hides no imp.
static func pack_species(spawn: Dictionary, region_id: String, index: int, cell: Vector2i) -> String:
	var leader := species_of(spawn, region_id)
	# What comes out after dark comes out together (PIX-252): a night pack
	# is all of its kind, no orc among the ash hounds.
	if index == 0 or Packs.of_the_night(spawn):
		return leader
	var other := species_at(region_id, cell + Vector2i(index * 7, index * 13))
	# Never a stronger kind than the leader (PIX-203): a pack of slimes is
	# slimes, a pack of orcs by the road hides no wyvern.
	if int(monster(other)["level"]) > int(monster(leader)["level"]):
		return leader
	return other


static func _pick(list: Array, roll: Callable) -> String:
	return list[floori(roll.call() * list.size())]


static func _roll_rarity(weights: Dictionary, roll: Callable) -> String:
	var value: float = roll.call()
	if value < weights["epic"]:
		return "epic"
	if value < weights["epic"] + weights["fine"]:
		return "fine"
	return "common"


## How often a foe down leaves the region's material: about one for a pack of
## three. It was five, and the ore of one walk down the mine was all a mage can
## carry (Tom).
static func forage_chance(foraging: int) -> float:
	return minf(0.43, 0.25 + 0.02 * (foraging - 1))


## How often a patch picked gives a second one.
static func double_forage_chance(foraging: int) -> float:
	return minf(0.8, 0.35 + 0.04 * (foraging - 1))
