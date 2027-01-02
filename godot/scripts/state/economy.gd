class_name Economy
## areas: trade
## The town economy's rules, ported from src/game/economy/{shop,jobs,recipes,
## rarity}.ts: what each shop stocks, what things cost and fetch, the forge,
## crafting and the trades' levels. Pure functions over the exported data
## (assets/data/economy.json); GameState applies them.


static func _data() -> Dictionary:
	return Text.doc("economy")


static func shop(shop_id: String) -> Dictionary:
	return _data()["shops"].get(shop_id, {})


## The shop whose building this map is (activeShopId); "" anywhere else.
static func shop_at(map_id: String) -> String:
	return _data()["shopMaps"].get(map_id, "")


## A rarity above common: its bonus bounds and affixes.
static func rarity(rarity_id: String) -> Dictionary:
	return _data()["rarities"][rarity_id]


## The affixes: each stat's word, and how many a rarity rolls.
static func affix_table() -> Dictionary:
	return _data()["affixes"]


## The quirks (PIX-621): `epic`, the ids an epic piece rolls from, and
## `all`, each one's line on the card and the passive it adds while worn.
static func quirks() -> Dictionary:
	return _data()["quirks"]


## The deep tiers (PIX-191): their names and the bonus a tier adds.
static func deep_tiers() -> Dictionary:
	return _data()["deepTiers"]


## Where a trade's station stands, {} for a trade without one.
static func job_station(job: String) -> Dictionary:
	return _data()["jobStations"].get(job, {})


## The smith's terms for a work: "reforge", "salvage", "quench" or
## "masterwork".
static func forge_rules(work: String) -> Dictionary:
	return _data()[work]


## The share of the purse a fall costs (PIX-206).
static func death_gold_share() -> float:
	return float(_data()["deathGoldShare"])


## The one that got away's numbers and words (PIX-622, Grudge).
static func grudge_rules() -> Dictionary:
	return _data()["grudge"]


## The bounty board's local legends (PIX-641, Legends).
static func legend_rules() -> Dictionary:
	return _data()["legends"]


## Item ids a shop stocks at a stage (`stock_stage`: the relics won), catalog
## order; then what the town's age has brought (PIX-159): stock the shop
## carries early once Pixelheim has grown, and each age's signature item.
static func shop_stock(shop_id: String, stage: int, town_tier := 0) -> Array[String]:
	var stock: Array[String] = []
	var entries: Dictionary = shop(shop_id).get("stock", {})
	for item_id: String in entries:
		if int(entries[item_id]) <= stage:
			stock.append(item_id)
	var by_age: Dictionary = shop(shop_id).get("ageStock", {})
	for item_id: String in by_age:
		if int(by_age[item_id]) <= town_tier and item_id not in stock:
			stock.append(item_id)
	return stock


## The town shop (its room's map) that has `item_id` from the first day, or "".
static func sold_in(item_id: String) -> String:
	for map_id: String in _data()["shopMaps"]:
		if item_id in shop_stock(_data()["shopMaps"][map_id], 1):
			return map_id
	return ""


## How far along the shops' stock is (PIX-176): the relics won, each a step
## up (economy.json "stockByRelics"; a shop's stock still counts in the old
## mountain's floors).
static func stock_stage(relics: int) -> int:
	var steps: Array = _data()["stockByRelics"]
	return int(steps[clampi(relics, 0, steps.size() - 1)])


## Whether any shop ever sells it, as they all do the trade's goods (Wants).
static func on_sale(item_id: String) -> bool:
	return Catalog.item(item_id).get("trade", false) or _data()["shops"].keys().any(func(id: String) -> bool: return item_id in shop(id).get("stock", []) or age_of(id, item_id) > 0)


## The age that brings an item to a shop, or 0.
static func age_of(shop_id: String, item_id: String) -> int:
	return int(shop(shop_id).get("ageStock", {}).get(item_id, 0))


static func buy_price(item_id: String) -> int:
	return Catalog.item(item_id)["value"]


## City merchants (town tier 4) pay a premium on everything.
static func sell_multiplier(town_tier: int) -> float:
	return 1.2 if town_tier >= 4 else 1.0


## The most any counter pays for what a shop sells, a share of its price.
const MOST_PAID := 0.6


## Scrap sells at half; specialists pay their listed rate (sellPriceAt),
## but never so well for what a shop sells: Odo's lantern, 40 gold, was worth
## 48 to Vex in the City, over and over.
static func sell_price_at(shop_id: String, item_id: String, town_tier := 1) -> int:
	var item := Catalog.item(item_id)
	var rate: float = shop(shop_id)["buyRates"].get(item["category"], 0.5)
	if on_sale(item_id):
		rate = minf(rate, MOST_PAID)
	return maxi(1, floori(item["value"] * rate * sell_multiplier(town_tier)))


## What a gear piece is worth with its rarity priced in (gearValue).
## Each affix adds half again, each deep tier a whole (PIX-191).
static func gear_value(instance: Dictionary) -> int:
	var mult: float = _data()["rarities"][instance["rarity"]]["valueMult"]
	mult *= 1.0 + 0.5 * instance.get("affixes", {}).size()
	mult *= 1.0 + float(_data()["deepTiers"]["valuePerTier"]) * int(instance.get("deep", 0))
	return roundi(Catalog.item(instance["itemId"])["value"] * mult)


static func gear_sell_price_at(shop_id: String, instance: Dictionary, town_tier := 1) -> int:
	var category: String = Catalog.item(instance["itemId"])["category"]
	var rate: float = shop(shop_id)["buyRates"].get(category, 0.5)
	return maxi(1, floori(gear_value(instance) * rate * sell_multiplier(town_tier)))


## Quenching a deep piece (PIX-218): gold by its tier, `growth` times more
## each time it's been quenched, and a gem.
static func quench_cost(instance: Dictionary) -> int:
	var rules: Dictionary = _data()["quench"]
	var times := 0
	for stat: String in instance.get("quenched", {}):
		times += int(instance["quenched"][stat])
	return roundi(float(rules["gold"]) * int(instance.get("deep", 0)) * pow(float(rules["growth"]), times))


## The stat a quench raises: the piece's strongest affix, else what it's for
## (a weapon's scaling stat, an armour piece's defense).
static func quench_stat(instance: Dictionary) -> String:
	var best := ""
	var affixes: Dictionary = instance.get("affixes", {})
	for stat: String in affixes:
		if best == "" or int(affixes[stat]) > int(affixes[best]) or (int(affixes[stat]) == int(affixes[best]) and stat < best):
			best = stat
	if best != "":
		return best
	var item := Catalog.item(instance["itemId"])
	var scales := String(item.get("scaling", "strength")) if item["category"] == "weapons" else "defense"
	# The one that takes any hand is made to last, whoever's it is.
	return "endurance" if scales == "best" else scales


## Each +1 costs more as the piece grows (forgeCost).
static func forge_cost(item_id: String, current_bonus: int) -> int:
	return maxi(20, roundi(buy_price(item_id) * 0.25 * (current_bonus + 1)))


## Smithing shaves 4% per level off Hilda's prices; the 20g floor holds.
static func forge_cost_for(item_id: String, current_bonus: int, smithing: int) -> int:
	return maxi(20, roundi(forge_cost(item_id, current_bonus) * (1 - 0.04 * (smithing - 1))))


## Smithing 5 unlocks the +8 masterwork cap.
static func forge_cap_for(smithing: int) -> int:
	# And Smithing 9 raises it once more (PIX-181: the top levels give something).
	return int(_data()["forgeBonusCap"]) + (1 if smithing >= 5 else 0) + (1 if smithing >= int(_data()["jobUnlocks"]["smithingCapAt"]) else 0)


## Masterwork (PIX-180): from Smithing 8, forging past the cap up to the
## masterwork max, each step `growth` times the last and a gem.
static func masterwork_open(smithing: int, bonus: int) -> bool:
	var rules: Dictionary = _data()["masterwork"]
	return smithing >= int(rules["smithing"]) and bonus < int(rules["max"])


## The most any piece is tempered, masterwork and all.
static func masterwork_max() -> int:
	return int(_data()["masterwork"]["max"])


static func masterwork_cost(item_id: String, bonus: int, smithing: int) -> int:
	var cap := forge_cap_for(smithing)
	var base := forge_cost_for(item_id, maxi(0, cap - 1), smithing)
	return roundi(base * pow(float(_data()["masterwork"]["growth"]), bonus - cap + 1))


## A crafted piece's rarity (PIX-182): the more trade levels above the
## recipe's (`bonus_levels` more at the home workbench), the likelier Fine,
## and past a couple, Epic.
static func craft_rarity(job_level: int, recipe_level: int, roll: Callable, bonus_levels := 0) -> String:
	var rules: Dictionary = _data()["craftRarity"]
	var over := maxi(0, job_level + bonus_levels - recipe_level)
	var epic := float(rules["epicPerLevel"]) * maxi(0, over - int(rules["epicAfter"]))
	var fine := float(rules["finePerLevel"]) * over
	var value: float = roll.call()
	if value < epic:
		return "epic"
	if value < epic + fine:
		return "fine"
	return "common"


## What Hilda gives back for a piece broken down (PIX-182): item -> count.
static func salvage_yield(instance: Dictionary) -> Dictionary:
	var rules: Dictionary = _data()["salvage"]
	for entry: Dictionary in recipes():
		if entry["itemId"] == instance["itemId"]:
			var out := {}
			for item_id: String in entry["needs"]:
				var count := floori(int(entry["needs"][item_id]) * float(rules["share"]))
				if count > 0:
					out[item_id] = count
			if out.is_empty():
				out[entry["needs"].keys()[0]] = 1
			return out
	return {String(rules["fallback"]): int(rules["fallbackCount"].get(instance["rarity"], 1))}


## What Hilda asks to reforge a piece (PIX-182).
static func reforge_cost(instance: Dictionary) -> int:
	return maxi(1, roundi(gear_value(instance) * float(_data()["reforge"]["costShare"])))


## Smithing 10 (PIX-181): every forged piece comes out at least Fine.
static func forges_fine(smithing: int) -> bool:
	return smithing >= int(_data()["jobUnlocks"]["smithingFineAt"])


static func job_xp_to_next(level: int) -> int:
	return 20 + level * 15


## Adds job xp and applies level-ups up to the cap; returns levels gained.
## Mutates `jobs` (the hero's job id -> {level, xp} record).
static func grant_job_xp(jobs: Dictionary, job: String, xp: int) -> int:
	# A trade that goes by the hand learns by pieces, never by doing (Trades).
	if Trades.is_open(job):
		return 0
	var progress: Dictionary = jobs[job]
	var cap := int(_data()["jobLevelCap"])
	if progress["level"] >= cap:
		return 0
	progress["xp"] += xp
	var gained := 0
	while progress["level"] < cap and progress["xp"] >= job_xp_to_next(progress["level"]):
		progress["xp"] -= job_xp_to_next(progress["level"])
		progress["level"] += 1
		gained += 1
	return gained


## What one craft teaches its trade (PIX-181): more the harder the recipe,
## 5 + 5 a level, so a trade keeps up with what it makes.
static func craft_xp(entry: Dictionary) -> int:
	return 5 + 5 * int(entry["job"]["level"])


## The trades by name, for the player's language (PIX-196).
const JOB_NAMES := {"smithing": "Smithing", "alchemy": "Alchemy", "foraging": "Foraging", "fishing": "Fishing"}


static func job_name(job: String) -> String:
	return Text.t(JOB_NAMES[job]) if JOB_NAMES.has(job) else String(Trades.by_id(job)["name"])


## A trade's standing for the Craft tab: "Smithing 2 (15/50 XP)".
static func job_line(jobs: Dictionary, job: String) -> String:
	var progress: Dictionary = jobs[job]
	if int(progress["level"]) >= int(_data()["jobLevelCap"]):
		return Text.t("%s %d (mastered)") % [job_name(job), progress["level"]]
	return Text.t("%s %d (%d/%d XP)") % [job_name(job), progress["level"], progress["xp"], job_xp_to_next(progress["level"])]


## How far into the Reach a place lies (PIX-184), in the order a hero takes
## it, so the nearest lead comes first: the fields, the coast, the road through
## the Ash, the mines, the Deepwood, Greyhold, the Frostgate, then the
## mountain (its road, PIX-253 step 8), the Mirefen, and the Kings' Vault
## under the summit after the story (PIX-257).
const REGION_STAGE := {
	"forest": 1, "marsh": 1, "coast": 2, "seacave": 2, "ash": 3, "mines": 4, "shafts": 4,
	"deepwood": 5, "castle": 6, "cellars": 6, "frost": 7, "icecave": 7, "road": 8, "mire": 12, "vault": 14,
}
const MAP_STAGE := {
	"overworld": 1, "saltmere": 2, "seacave": 2, "blackiron": 4, "shafts": 4, "deepwood": 5,
	"greyhold": 6, "cellars": 6, "frostgate": 7, "icecave": 7, "mountain_road": 8, "mirefen": 12, "vault_1": 14,
}
## At the same stage, the surer lead first.
const KIND_ORDER := ["shop", "forage", "felled", "dug", "chest", "fishing", "quest", "drop", "loot"]

static var _maps := {}


static func map_of(map_id: String) -> MapData:
	if not _maps.has(map_id):
		_maps[map_id] = MapData.load_by_id(map_id)
	return _maps[map_id]


## A place's stage: its region's where it has one, else its map's.
static func place_stage(map_id: String, region_id := "") -> float:
	if REGION_STAGE.has(region_id):
		return float(REGION_STAGE[region_id])
	if map_id.begins_with("town"):
		return 0.0
	# A region dungeon's floors lie where its first does (PIX-255).
	return float(MAP_STAGE.get(Depths.root(map_id), 8))


## The region names of `regions`, nearest first, at most three.
static func _region_names(regions: Array) -> String:
	var sorted := regions.duplicate()
	sorted.sort_custom(func(a: String, b: String) -> bool: return place_stage("", a) < place_stage("", b))
	return ", ".join(sorted.slice(0, 3).map(func(region_id: String) -> String: return Lamps.said(region_id)))


static var _growing := {}
static var _decks := {}


## Where a material is gathered (PIX-560: nothing on the main path said
## where Marsh Reed grows): {"mapId", "region", "cell"} for the nearest
## region whose patches grow it, on the map that holds that region, at the
## growing ground nearest the region's middle; {} for what no patch grows.
## A quest that asks for it points there (Bearing), and the map names it.
static func grows_at(item_id: String) -> Dictionary:
	if _growing.has(item_id):
		return _growing[item_id]
	var out := {}
	var materials := Bestiary.region_materials()
	var ground: Dictionary = Bestiary.gathering_rules()["ground"]
	var homes: Array = materials.keys().filter(func(region_id: String) -> bool: return materials[region_id] == item_id and ground.has(region_id))
	homes.sort_custom(func(a: String, b: String) -> bool: return place_stage("", a) < place_stage("", b))
	var maps: Array = MAP_STAGE.keys().filter(func(map_id: String) -> bool: return not Depths.is_planned(map_id))
	for region_id: String in homes:
		for map_id: String in maps:
			# No map but its own holds a region: look no further than a cell of it.
			if region_id not in map_of(map_id).regions.values():
				continue
			# A map's decks worked out once, whatever is asked for (14 ms each).
			if not _decks.has(map_id):
				_decks[map_id] = Gathering.decks(map_of(map_id))
			var cells: Array = _decks[map_id].get(region_id, [])
			if cells.is_empty():
				continue
			var middle := Vector2.ZERO
			for cell: Vector2i in cells:
				middle += Vector2(cell)
			middle /= cells.size()
			var best: Vector2i = cells[0]
			for cell: Vector2i in cells:
				if Vector2(cell).distance_squared_to(middle) < Vector2(best).distance_squared_to(middle):
					best = cell
			out = {"mapId": map_id, "region": region_id, "cell": best}
			break
		if not out.is_empty():
			break
	_growing[item_id] = out
	return out


## The name of the region grows_at sends the hero to for `item_id`, as the
## map writes it today (Atlas.region_title on its map: the Ash Fields are
## the Greening once a lamp's ring is whole), so the Next line and
## the map say one name; "" for what no patch grows.
static func grown_name(item_id: String) -> String:
	return region_name(grows_at(item_id))


## The name of the region `home` lies in ({mapId, region}), as the map writes
## it today; "" for {}.
static func region_name(home: Dictionary) -> String:
	return "" if home.is_empty() else Atlas.region_title(home["region"], map_of(home["mapId"]))


static func _lead(kind: String, text: String, stage: float) -> Dictionary:
	return {"kind": kind, "text": text, "stage": stage}


## Where a quest's reward is earned: no nearer than its giver, nor than
## what it asks for - Hilda pays her shard for ore from the mines.
static func _quest_stage(quest: Dictionary) -> float:
	var stage := place_stage(Npcs.by_id(quest["giver"], []).get("mapId", ""))
	var objective: Dictionary = quest["objective"]
	match String(objective["kind"]):
		"kill":
			stage = maxf(stage, _monster_stage(objective["monsterId"]))
		"hunt":
			var named := Hunts.named(objective["named"])
			if named.has("mapId"):
				var lair: Dictionary = named.get("lair", {"x": 0, "y": 0})
				stage = maxf(stage, place_stage(named["mapId"], map_of(named["mapId"]).region_at(Vector2i(lair["x"], lair["y"]))))
		"deliver":
			var leads := material_sources(objective["itemId"], 4, 99, false)
			if not leads.is_empty():
				stage = maxf(stage, leads[0]["stage"])
		"relics":
			stage = maxf(stage, float(REGION_STAGE["frost"]))
	return stage


## Where a material comes from (PIX-143; PIX-184 made it whole and true), the
## nearest lead first: [{kind, text, stage}], kind one of shop, forage (a
## region's patches and its fights), chest, fishing, quest (a reward), drop
## (a monster's own) and loot (what a region's kills drop: the old
## mountain's floors, their patches and hoards left play with PIX-257). A
## shop counts only with it on its shelves at `stock_stage` and the town's
## age `town_tier`, and never one nobody is to hear of (`secret`, Rook's back room).
static func material_sources(item_id: String, town_tier := 4, stock_stage := 99, with_quests := true) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var shop_maps := {}
	for map_id: String in _data()["shopMaps"]:
		shop_maps[_data()["shopMaps"][map_id]] = map_id
	for npc: Dictionary in Npcs.townsfolk():
		if npc.has("shop"):
			shop_maps[npc["shop"]] = npc["mapId"]
	for shop_id: String in _data()["shops"]:
		if not shop(shop_id).get("secret", false) and item_id in shop_stock(shop_id, stock_stage, town_tier):
			out.append(_lead("shop", Text.t("sold by %s") % Text.mid(String(shop(shop_id)["keeper"])), place_stage(shop_maps.get(shop_id, ""))))
	# A region's own material grows in its patches and turns up after its fights.
	var materials := Bestiary.region_materials()
	var home: Array = materials.keys().filter(func(region_id: String) -> bool: return materials[region_id] == item_id)
	if not home.is_empty():
		var nearest: float = home.map(func(region_id: String) -> float: return place_stage("", region_id)).min()
		out.append(_lead("forage", Text.t("picked from patches and foraged after fights in %s") % _region_names(home), nearest))
	# A tree of Bertil's marking, a face of rock: but not one a tale keeps for itself.
	for way: String in ["felled", "dug"]:
		var rows: Array = Felling.all() if way == "felled" else Mining.faces()
		var maps := {}
		for row: Dictionary in rows:
			if (Felling.kind(row)["wood"] if way == "felled" else row["gives"]) == item_id and not row.has("piece") and not row.has("tale"):
				var region_id: String = map_of(row["mapId"]).region_at(Vector2i(row["at"][0][0], row["at"][0][1]) if row.has("at") else Felling.cell_of(row))
				var where := Lamps.said(region_id)
				if where == "":
					where = Text.mid(Catalog.place_name(row["mapId"]))
				maps[where] = minf(maps.get(where, 99.0), place_stage(row["mapId"], region_id))
		if not maps.is_empty():
			var near := maps.keys()
			near.sort_custom(func(a: String, b: String) -> bool: return maps[a] < maps[b])
			out.append(_lead(way, (Text.t("felled in %s") if way == "felled" else Text.t("dug in %s")) % ", ".join(near.slice(0, 3)), maps[near[0]]))
	for chest: Dictionary in Interactables._data()["chests"]:
		if chest.get("loot", {}).get("itemId", "") == item_id:
			# A planned floor's find is in its dungeon's region (the Kings'
			# Vault's, PIX-257): its cell is the plan's.
			var region_id: String = map_of(chest["mapId"]).region_at(Vector2i(chest["x"], chest["y"]))
			if Depths.is_planned(chest["mapId"]):
				region_id = String(Depths.dungeon(Depths.floor_of(chest["mapId"])["dungeon"])["region"])
			var where := Lamps.said(region_id)
			if where == "":
				where = Text.mid(Catalog.place_name(chest["mapId"]))
			out.append(_lead("chest", Text.t("in a chest in %s") % where, place_stage(chest["mapId"], region_id)))
	var waters: Array[String] = []
	var water_stage := 99.0
	for spot: Dictionary in Bestiary.fishing_spots():
		var catches: Array = spot.get("catches", Bestiary.fishing_rules()["catches"])
		# A catch that stands for the item counts too (PIX-450: a Smug Pike is a fresh fish).
		if catches.any(func(entry: Array) -> bool: return entry[0] == item_id or Catalog.item(entry[0]).get("standsFor", "") == item_id):
			var place := Text.mid(Catalog.place_name(spot["mapId"]))
			if place not in waters:
				waters.append(place)
			water_stage = minf(water_stage, place_stage(spot["mapId"]))
	if not waters.is_empty():
		out.append(_lead("fishing", Text.t("caught fishing at %s") % ", ".join(waters), water_stage))
	for quest: Dictionary in Quests.all() if with_quests else []:
		if quest["reward"].get("itemId", "") == item_id:
			var giver := Npcs.by_id(quest["giver"], [])
			out.append(_lead("quest", Text.t("%s's reward for %s") % [Text.mid(String(giver.get("name", quest["giver"]))), quest["name"]], _quest_stage(quest)))
	for monster_id: String in Bestiary.monster_ids():
		for carried: Dictionary in Bestiary.drops_of(monster_id):
			if carried["itemId"] != item_id:
				continue
			var places := Bestiary.where_found(monster_id)
			var odds := Text.t("every time") if float(carried["chance"]) >= 1.0 else Text.percent(roundi(float(carried["chance"]) * 100))
			if carried.has("once"):
				# Sure once a hero, then a chance (PIX-180: Fafnyr's scale).
				odds = Text.t("sure the first time, then %d%%") % roundi(float(carried["after"]) * 100)
			out.append(_lead("drop", "%s, %s%s" % [
				Bestiary.monster(monster_id)["name"], odds, " (%s)" % ", ".join(places.slice(0, 3)) if not places.is_empty() else "",
			], _monster_stage(monster_id)))
	# Loot rolls by the foe's level, never past its region's dropFloor
	# (PIX-183).
	var looted: Array = Bestiary.region_ids().filter(func(region_id: String) -> bool: return _region_loots(region_id, item_id))
	if not looted.is_empty():
		var nearest: float = looted.map(func(region_id: String) -> float: return place_stage("", region_id)).min()
		out.append(_lead("loot", Text.t("now and then in loot in %s") % _region_names(looted), nearest))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if not is_equal_approx(a["stage"], b["stage"]):
			return a["stage"] < b["stage"]
		return KIND_ORDER.find(a["kind"]) < KIND_ORDER.find(b["kind"]))
	return out


## Whether a region's foes can drop `item_id` as loot: each foe that lives
## there rolls the pool of its level (lifted as a dungeon's floor lifts it:
## the Kings' Vault's, PIX-257), held to the region's dropFloor.
static func _region_loots(region_id: String, item_id: String) -> bool:
	var found: Array = Bestiary.region(region_id).get("monsters", []).map(func(entry: Dictionary) -> Array: return [entry["monsterId"], 0])
	for spawn: Dictionary in Bestiary.all_spawns():
		if map_of(spawn["mapId"]).region_at(Vector2i(spawn["x"], spawn["y"])) == region_id:
			found.append([Bestiary.species_of(spawn, region_id), Depths.lift(spawn["mapId"])])
	for pair: Array in found:
		var fighter := {"id": pair[0], "level": int(Bestiary.monster(pair[0]).get("level", 1)) + int(pair[1])}
		if item_id in Bestiary.drop_pool(Bestiary.wild_drop_floor(region_id, fighter))["stackIds"]:
			return true
	return false


## The nearest place a monster is met: its packs' regions.
static func _monster_stage(monster_id: String) -> float:
	var nearest := 99.0
	for spawn: Dictionary in Bestiary.all_spawns():
		var region_id: String = map_of(spawn["mapId"]).region_at(Vector2i(spawn["x"], spawn["y"]))
		if Bestiary.species_of(spawn, region_id) == monster_id:
			nearest = minf(nearest, place_stage(spawn["mapId"], region_id))
	return nearest


## Where what a project asks (`asked`: item -> how many) grows, a line for
## each the pack is short of: "Marsh Reed: the Sunken Marsh." (PIX-560: the
## board named the reed and nowhere to find it). The place alone, by the
## map's name for it: the line under the board's card (TownHallScreen).
## A pelt grows nowhere: who sells it.
static func growing_lines(asked: Dictionary, items: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for item_id: String in asked:
		if Catalog.held(items, item_id) >= int(asked[item_id]):
			continue
		var home := grows_at(item_id)
		# (Not where_to_find: it reads every map, and the board would stand still for it.)
		var sellers: Array = _data()["shops"].keys().filter(func(id: String) -> bool: return item_id in shop(id)["stock"])
		var where := ""
		if not home.is_empty():
			where = Lamps.said(home["region"])
		elif not sellers.is_empty():
			where = Text.t("sold by %s") % Text.mid(String(shop(sellers[0])["keeper"]))
		if where != "":
			out.append(Text.t("%s: %s") % [Catalog.item_name(item_id), where] + ".")
	return out


## The materials a recipe still lacks, as "2 × Marsh Reed".
static func missing_names(entry: Dictionary, items: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for need: String in entry["needs"]:
		var short := int(entry["needs"][need]) - Catalog.held(items, need)
		if short > 0:
			out.append(Text.count(short, Catalog.item_name(need)))
	return out


## The best lead for a material, as one line: "Wolf Pelt: Dire Wolf, 50% (...)".
static func where_to_find(item_id: String, town_tier := 4, stock_stage := 99) -> String:
	var sources := material_sources(item_id, town_tier, stock_stage)
	if sources.is_empty():
		return ""
	# The colon as the language writes it (PIX-560: « Roseau des marais: »).
	return Text.t("%s: %s") % [Catalog.item_name(item_id), sources[0]["text"]]


## Alchemy: 6% per level to brew a second one free, capped at 50%.
static func double_brew_chance(alchemy: int) -> float:
	return minf(0.5, 0.06 * (alchemy - 1))


## Crafts happen at the trade's station, or anywhere in the house once its
## workbench is fitted (atJobStation).
static func at_job_station(job: String, map_id: String, home_workbench: bool) -> bool:
	return map_id == _data()["jobStations"][job]["mapId"] or (home_workbench and RoomArt.at_home(map_id))


## The shop whose keeper runs a trade's station (smithing: Hilda's).
static func station_shop(job: String) -> String:
	return shop_at(_data()["jobStations"][job]["mapId"])


## The trade a faced tile works (PIX-234): the forges and anvils in Hilda's
## smithy, the cauldrons in Vex's workshop (each station's "tiles"), so E
## there opens the trade's recipes. "" for any other tile, and for the same
## tile elsewhere: the house's cauldron is its nook, the inn's hearth cooks
## nothing a hero can.
static func station_job(map_id: String, tile: String) -> String:
	for job: String in _data()["jobStations"]:
		var station: Dictionary = _data()["jobStations"][job]
		if station["mapId"] == map_id and tile in station.get("tiles", []):
			return job
	return ""


## Where a trade crafts, as the web says it ("Craft at Hilda's forge - the
## FORGE door in town").
static func station_hint(job: String, done: Variant = null) -> String:
	# In the Ashes the trade works from a stall until its house stands (PIX-204).
	var station: Dictionary = _data()["jobStations"][job]
	if done != null and station.has("project") and station["project"] not in done:
		return station["stallHint"]
	return _data()["jobStations"][job]["hint"]


static func recipes() -> Array:
	return _data()["recipes"]


## Whether a recipe is offered yet: some wait for a moment of the story
## (`when`, one of `seen`: Hilda cuts the crown's own for a crowned head), and a
## `lesson`'s is made once and for all (`until`).
static func offered(entry: Dictionary, seen: Array[String]) -> bool:
	return (not entry.has("when") or entry["when"] in seen) and entry.get("until", "") not in seen


## Every recipe offered by trade, then easiest first, then by name: the hooks
## behind a bench, the notebook's pieces and a counter's rows.
static func recipes_in_order(seen: Array[String]) -> Array:
	var entries := recipes().filter(func(entry: Dictionary) -> bool: return offered(entry, seen))
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["job"]["id"] != b["job"]["id"]:
			return a["job"]["id"] < b["job"]["id"]
		return int(a["job"]["level"]) < int(b["job"]["level"]) or (
			a["job"]["level"] == b["job"]["level"] and Catalog.item_name(a["itemId"]) < Catalog.item_name(b["itemId"])
		)
	)
	return entries


## What a recipe is made from, for its row's one line, when another of
## `entries` makes the same thing (PIX-571: two « Elixir » rows with nothing
## apart): its first making; "" with no twin. Its card has them all.
static func twin_tag(entry: Dictionary, entries: Array) -> String:
	if not entries.any(func(other: Dictionary) -> bool: return other["itemId"] == entry["itemId"] and other["id"] != entry["id"]):
		return ""
	var needs: Array = entry["needs"].keys()
	return Text.t("from %s") % (Catalog.item_name(needs[0]) + (", …" if needs.size() > 1 else ""))


static func recipe(recipe_id: String) -> Dictionary:
	return Catalog.one(recipes(), recipe_id)


## The job level and the full bill of materials (canCraft).
static func can_craft(entry: Dictionary, items: Dictionary, jobs: Dictionary) -> bool:
	if jobs[entry["job"]["id"]]["level"] < entry["job"]["level"]:
		return false
	for item_id: String in entry["needs"]:
		if Catalog.held(items, item_id) < entry["needs"][item_id]:
			return false
	return true


## Why a recipe can't be made, "" when it can (PIX-234: a refused craft
## used to say only "Not possible right now."): away from its station, where
## that is (`done`, the town's finished projects, picks the stall in the
## Ashes); else the trade level it takes and what's still missing, both when
## both are short, so one try tells the whole bill.
static func craft_refusal(entry: Dictionary, items: Dictionary, jobs: Dictionary, at_station := true, done: Variant = null) -> String:
	var job: String = entry["job"]["id"]
	if not at_station:
		return station_hint(job, done) + "."
	var parts: Array[String] = []
	if int(jobs[job]["level"]) < int(entry["job"]["level"]):
		parts.append(Text.t("That takes %s %d.") % [job_name(job), int(entry["job"]["level"])])
	var missing := missing_names(entry, items)
	if not missing.is_empty():
		parts.append(Text.t("Still missing: %s.") % ", ".join(missing))
	return " ".join(parts)
