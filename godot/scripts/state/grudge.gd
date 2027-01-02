class_name Grudge
## areas: combat quest
## The one that got away (PIX-622): the foe that fells the hero keeps the
## gold the fall costs, and becomes somebody. It gets a name off a list, a
## level or two above its kind, a coin on it, a mark on the map and a notice
## on the bounty board; slain, it pays the gold back and half again, as a
## goblin's snatch does. One grudge at a time: a fall to another foe moves
## it, and the gold the old one holds stays with it until it is slain.
## Pure, over economy.json's "grudge" and a save's WorldState.grudges
## ({spawn, kind, name, gold} each, the last the grudge); Spoils holds and
## settles them, Foes dresses the foe.


static func rules() -> Dictionary:
	return Economy.grudge_rules()


## A name for a new one: off the list by `roll`, one none of `held` has
## while there is one.
static func name_for(held: Array, roll: Callable) -> String:
	var names: Array = rules()["names"]
	var free := names.filter(func(name: String) -> bool:
		return not held.any(func(entry: Dictionary) -> bool: return entry["name"] == name))
	if free.is_empty():
		free = names
	return free[mini(free.size() - 1, int(float(roll.call()) * free.size()))]


## How far above its kind it stands: a level or two, by its name, so the
## same one is the same after a reload and never climbs with a second fall.
## Not at all for one whose `level` is over the hero's already: every fall
## made the next try harder for whoever found it too hard.
static func lift(name: String, level := 0, hero_level := 0) -> int:
	if level > hero_level:
		return 0
	var lifts: Array = rules()["lift"]
	return int(lifts[Npcs.id_hash(name) % lifts.size()])


## What it gives slain for the `gold` it holds: that and half again.
static func paid(gold: int) -> int:
	return ceili(gold * float(rules()["back"]))


## What its notice says of it after its kind, by its name.
static func quip(name: String) -> String:
	var quips: Array = rules()["notices"]
	return quips[Npcs.id_hash(name) % quips.size()]


## Its pack's home now (Realm.housed): combat.json's spawn ({} for one that
## left the data).
static func home(entry: Dictionary) -> Dictionary:
	for spawn: Dictionary in Bestiary.all_spawns():
		if spawn["id"] == entry.get("spawn", ""):
			return Realm.housed(spawn, GameState.settlement)
	return {}


## The region its pack keeps to, by spawn id (a map read once for it).
static var _regions := {}


## Where it keeps, as a sentence says it: "the Whispering Forest".
static func where(entry: Dictionary) -> String:
	var spawn := home(entry)
	if spawn.is_empty():
		return ""
	if not _regions.has(spawn["id"]):
		_regions[spawn["id"]] = MapData.load_by_id(spawn["mapId"]).region_at(Vector2i(spawn["x"], spawn["y"]))
	var said := Lamps.said(_regions[spawn["id"]])
	return Text.mid(said if said != "" else Catalog.place_name(spawn["mapId"]))


## The one of `held` that pack `spawn_id` keeps, {} for none.
static func at(held: Array, spawn_id: String) -> Dictionary:
	return Catalog.one(held, spawn_id, "spawn")


## `held` after a fall to `kind` of pack `spawn_id` that cost `gold`: its
## one holds that much more, new and named if it held none, and is the
## grudge now (the last).
static func after_fall(held: Array, spawn_id: String, kind: String, gold: int, roll: Callable) -> Array:
	var out := held.filter(func(entry: Dictionary) -> bool: return entry["spawn"] != spawn_id)
	var entry := at(held, spawn_id).duplicate()
	if entry.is_empty():
		entry = {"spawn": spawn_id, "kind": kind, "name": name_for(held, roll), "gold": 0}
	entry["gold"] = int(entry["gold"]) + gold
	out.append(entry)
	return out


## The notice's words: "Slime. Has your gold. Very pleased about it."
static func notice(entry: Dictionary) -> String:
	return "%s. %s" % [Bestiary.monster(entry["kind"])["name"], quip(entry["name"])]


## Its name with its kind, for a line that names it before any notice
## does: "Winifred the goblin" (PIX-657: the waking line named a pack's
## goblin the fight never had).
static func called(entry: Dictionary) -> String:
	return Text.t("%s the %s") % [entry["name"], String(Bestiary.monster(entry["kind"])["name"]).to_lower()]
