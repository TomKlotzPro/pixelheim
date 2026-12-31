class_name Catalog
## areas: all
## Game data (assets/data/catalog.json, edited by hand): items, their slots
## and weights, armour sets, role base stats, skill-tree roots, place names,
## the town's spawn and the inn's bed. Read-only at runtime.


static func _data() -> Dictionary:
	return Text.doc("catalog")


## The first of `rows`, a table's, whose `by` is `id`; {} for none.
static func one(rows: Array, id: String, by := "id") -> Dictionary:
	for row: Dictionary in rows:
		if row[by] == id:
			return row
	return {}


static func item(item_id: String) -> Dictionary:
	return _data()["items"].get(item_id, {})


## Whether there is one of `item_id` in the world, found once and sold nowhere:
## it has a riddle, its line in the bag's page of them (Uniques).
static func is_unique(item_id: String) -> bool:
	return item(item_id).has("riddle")


static func item_name(item_id: String) -> String:
	return item(item_id).get("name", item_id.capitalize())


## How many of `item_id` `items` holds, counting what stands in for it
## (an item's "standsFor", PIX-450: a Smug Pike is a fresh fish to Pip's
## cat, Ola and Vex's stew pot).
static func held(items: Dictionary, item_id: String) -> int:
	var count := 0
	for id: String in items:
		if id == item_id or item(id).get("standsFor", "") == item_id:
			count += int(items[id])
	return count


static func role(role_id: String) -> Dictionary:
	return _data()["roles"].get(role_id, {})


## A role's tier-0 skills in branch order; index 0 is the free starting skill.
static func skill_roots(role_id: String) -> Array:
	return _data()["skillRoots"].get(role_id, [])


## "The Ashenreach", "Pixelheim"...; interiors take their town's name, and
## a deep floor its dungeon's deep's (PIX-643: "The Kings' Deep").
static func place_name(map_id: String) -> String:
	var deep := Depths.deep_place(map_id)
	return deep if deep != "" else _data()["places"].get(Homes.outside(map_id), map_id.capitalize())


## {mapId, x, y, facing}: where new heroes wake (TOWN_SPAWN in shared.ts).
static func town_spawn() -> Dictionary:
	return _data()["townSpawn"]


## An armour set (PIX-166): {name, pieces: [item ids], bonuses: {"3": {...},
## "5": {...}}}, or {}.
static func armour_set(set_id: String) -> Dictionary:
	return _data().get("sets", {}).get(set_id, {})


## One line saying what a set gives and how much of it is worn, each tier
## with all it adds up to by then (PIX-183: the tiers stack): "Saltmere
## Oilskin (3/5): 3 pieces +2 DEX; 5 pieces +5 DEX, +3 armour".
static func set_line(set_id: String, worn: int) -> String:
	var entry := armour_set(set_id)
	var parts: Array[String] = []
	for at: String in set_tiers(set_id):
		parts.append(Text.t("%s pieces %s") % [at, set_gives(set_id, int(at))])
	return Text.t("%s (%d/%d): %s") % [entry.get("name", set_id), worn, entry.get("pieces", []).size(), Text.listed(parts)]


## How many pieces each of a set's bonuses asks for, the fewest first.
static func set_tiers(set_id: String) -> Array:
	var tiers: Array = armour_set(set_id).get("bonuses", {}).keys()
	tiers.sort_custom(func(a: String, b: String) -> bool: return int(a) < int(b))
	return tiers


## What a set gives with `worn` pieces on, "" with too few: each bonus over
## the ones before it.
static func set_gives(set_id: String, worn: int) -> String:
	var bonuses: Dictionary = armour_set(set_id).get("bonuses", {})
	var grants := {}
	var armor := 0
	for at: String in set_tiers(set_id):
		if int(at) > worn:
			break
		for stat: String in bonuses[at].get("grants", {}):
			grants[stat] = int(grants.get(stat, 0)) + int(bonuses[at]["grants"][stat])
		armor += int(bonuses[at].get("armor", 0))
	var gives: Array[String] = []
	for stat: String in grants:
		gives.append("+%d %s" % [int(grants[stat]), Text.t(stat.substr(0, 3).to_upper())])
	if armor > 0:
		gives.append(Text.t("+%d armour") % armor)
	return ", ".join(gives)
