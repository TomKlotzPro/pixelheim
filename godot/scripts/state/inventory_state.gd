class_name InventoryState
extends Resource
## areas: trade screen
## Gold and everything carried (web GameState: gold, inventory, gear,
## equipped). Stackables are item id -> count; weapons and apparel are gear
## instances ({uid, itemId, rarity, bonus}) so each piece keeps its rarity roll,
## and since PIX-191 its affixes ({stat: n}) and how deep it was forged (deep);
## `forged` once Hilda forged or reforged it for gold (PIX-374: never junk).

static var _uid_counter := 0

var gold := 0
var items := {}
var gear: Array[Dictionary] = []
## equipped slot (weapon, body, ring1, ...) -> gear uid
var equipped := {}
## What the player put in each quick slot, "" for one that picks by itself
## (Upkeep.quick).
var quick: Array[String] = ["", "", ""]


## Unique within a save: millisecond clock + counter + entropy (gearUid).
static func gear_uid() -> String:
	_uid_counter += 1
	var millis := int(Time.get_unix_time_from_system() * 1000.0)
	return "g%s%d%s" % [String.num_int64(millis, 36), _uid_counter, String.num_int64(randi() % 1679616, 36)]


## A fresh piece (createGear): common pieces carry no bonus; fine and epic
## ones roll theirs from the rarity's range (weapon or armor) with `roll`.
## A unique's numbers are its own (its row's), an epic's of its level: nothing
## is rolled on it.
## `picks`, what the hand that made it chose (Trades.picks): its affixes' `stats` in
## order, its `quirk`.
static func create_gear(item_id: String, rarity := "common", roll: Callable = Callable(), picks := {}) -> Dictionary:
	var bonus := 0
	if Catalog.is_unique(item_id):
		rarity = "common"
	if rarity != "common":
		var def: Dictionary = Economy.rarity(rarity)
		var weapon: bool = Catalog.item(item_id).get("category", "") == "weapons"
		var bounds: Array = def["weaponBonus"] if weapon else def["armorBonus"]
		var value: float = roll.call() if roll.is_valid() else randf()
		bonus = int(bounds[0]) + floori(value * (int(bounds[1]) - int(bounds[0]) + 1))
	var piece := {"uid": gear_uid(), "itemId": item_id, "rarity": rarity, "bonus": bonus}
	# Fine gear carries one affix, epic two (PIX-191): a stat it grants.
	var count: int = {"fine": 1, "epic": 2}.get(rarity, 0)
	var stats: Array = picks.get("stats", [])
	for i in count:
		_add_affix(piece, rarity, roll, stats[i] if i < stats.size() else "")
	# An epic piece rolls a quirk (PIX-621), unless its item or its set
	# brings one: a card says one quirk.
	var item := Catalog.item(item_id)
	if rarity == "epic" and not item.has("quirk") and not item.has("set"):
		var pool: Array = Economy.quirks()["epic"]
		piece["quirk"] = picks["quirk"] if picks.get("quirk", "") in pool else pool[mini(floori((roll.call() if roll.is_valid() else randf()) * pool.size()), pool.size() - 1)]
	return piece


## What a piece's name and stamp are coloured by: "unique" for one of a kind,
## else its rarity; "" for no piece.
static func rank(instance: Dictionary) -> String:
	return "unique" if Catalog.is_unique(String(instance.get("itemId", ""))) else String(instance.get("rarity", ""))


## A piece's own quirk (PIX-621), "" for none: its item's (a named
## monster's drop, the Aegis), else the one it rolled.
static func quirk_of(instance: Dictionary) -> String:
	return String(Catalog.item(instance["itemId"]).get("quirk", instance.get("quirk", "")))


## The card's line for a piece's quirk (PIX-621), "" for none: its own, or
## what wearing its whole set gives ("Whole set: Roll ready 20% sooner").
static func quirk_line(item_id: String, instance := {}) -> String:
	var lines: Dictionary = Economy.quirks()["all"]
	var own := quirk_of(instance if not instance.is_empty() else {"itemId": item_id})
	if own != "":
		return String(lines[own]["line"])
	var bonuses: Dictionary = Catalog.armour_set(String(Catalog.item(item_id).get("set", ""))).get("bonuses", {})
	for at: String in bonuses:
		if bonuses[at].has("quirk"):
			return Text.t("Whole set: %s") % lines[bonuses[at]["quirk"]]["line"]
	return ""


## One more stat on a piece, its amount from the rarity's range.
static func _add_affix(piece: Dictionary, rarity: String, roll: Callable, chosen := "") -> void:
	var table: Dictionary = Economy.affix_table()
	var stats: Array = table["stats"].keys()
	var affixes: Dictionary = piece.get("affixes", {})
	var open := stats.filter(func(stat: String) -> bool: return not affixes.has(stat))
	if open.is_empty():
		return
	var pick := func() -> float: return roll.call() if roll.is_valid() else randf()
	var stat: String = chosen if chosen in open else open[mini(floori(pick.call() * open.size()), open.size() - 1)]
	var bounds: Array = table.get(rarity, table["fine"])
	affixes[stat] = int(bounds[0]) + mini(floori(pick.call() * (int(bounds[1]) - int(bounds[0]) + 1)), int(bounds[1]) - int(bounds[0]))
	piece["affixes"] = affixes


## A piece forged in the deep (PIX-191; the Kings' Vault's floors since
## PIX-257), deeper with each tier: more bonus, a point more on every
## affix, and one more affix. The deep's bonus is kept apart from the forge's (PIX-218: in `bonus` it locked the forge
## and masterwork out).
static func deepen(piece: Dictionary, tier: int, roll: Callable = Callable()) -> Dictionary:
	if tier <= 0:
		return piece
	var deep: Dictionary = Economy.deep_tiers()
	piece["deep"] = tier
	piece["deepBonus"] = int(deep["bonus"]) * tier
	if piece["rarity"] == "common":
		piece["rarity"] = "fine"
	deep_affixes(piece, tier, roll)
	return piece


## The deep's mark on a piece's affixes: one more, and each a point more a
## tier (deepen, and a reforge of a deep piece).
static func deep_affixes(piece: Dictionary, tier: int, roll: Callable = Callable()) -> void:
	_add_affix(piece, "epic", roll)
	var affixes: Dictionary = piece["affixes"]
	for stat: String in affixes:
		affixes[stat] = int(affixes[stat]) + tier


## The tier name a deep-forged piece wears ("Deep-forged", "Abyssal"...),
## in the player's language; past the last name, it counts on (PIX-218:
## "Eldritch II", "Eldritch III").
static func deep_name(tier: int) -> String:
	if tier <= 0:
		return ""
	var names: Array = Economy.deep_tiers()["names"]
	var named := Text.t(String(names[mini(tier, names.size()) - 1]))
	return named if tier <= names.size() else "%s %s" % [named, roman(tier - names.size() + 1)]


## 1-39 in Roman numerals.
static func roman(number: int) -> String:
	var out := ""
	for step: Array in [[10, "X"], [9, "IX"], [5, "V"], [4, "IV"], [1, "I"]]:
		while number >= int(step[0]):
			out += String(step[1])
			number -= int(step[0])
	return out


## "Fine Iron Sword of Might", "Abyssal Starfall Staff of Insight": the
## rarity (or the deep tier), the item, its strongest affix (PIX-191). A
## unique's is its own, the same everywhere.
static func gear_name(instance: Dictionary) -> String:
	var name := Catalog.item_name(instance["itemId"])
	if Catalog.is_unique(instance["itemId"]):
		return name
	# One of the hero's own making may have a name of its own (Trades).
	if instance.get("made", {}).get("name", "") != "":
		return instance["made"]["name"]
	# Named, not positional: French puts a deep tier after the item (PIX-196)
	# and a fine piece's adjective before it, taking its capital ({lower}):
	# « de qualité » before an affix's « de » stacked two (PIX-543). {s} is
	# that adjective's plural, « Superbes gants », « Bottes épiques »: the
	# name's first word says it, but for one « Pavois » and one « Harnois ».
	var lower := name.left(1).to_lower() + name.substr(1)
	var first := lower.get_slice(" ", 0)
	var slots := {"item": name, "lower": lower, "s": "s" if first.ends_with("s") and not first.ends_with("ois") else ""}
	var titled := name
	if int(instance.get("deep", 0)) > 0:
		titled = Text.t("{rarity} {item}").format(slots.merged({"rarity": deep_name(int(instance["deep"]))}))
	elif instance["rarity"] == "fine":
		titled = Text.t("Fine {item}").format(slots)
	elif instance["rarity"] == "epic":
		titled = Text.t("Epic {item}").format(slots)
	var affixes: Dictionary = instance.get("affixes", {})
	if affixes.is_empty():
		return titled
	var best := ""
	for stat: String in affixes:
		if best == "" or int(affixes[stat]) > int(affixes[best]):
			best = stat
	return Text.t("{item} {affix}").format({"item": titled, "affix": Text.t(String(Economy.affix_table()["stats"][best]))})


## What a piece adds to each stat: its affixes and what was quenched into it
## (PIX-218), together.
static func shown_affixes(instance: Dictionary) -> Dictionary:
	var out: Dictionary = instance.get("affixes", {}).duplicate()
	var quenched: Dictionary = instance.get("quenched", {})
	for stat: String in quenched:
		out[stat] = int(out.get(stat, 0)) + int(quenched[stat])
	return out


static func from_dict(data: Dictionary) -> InventoryState:
	var pack := InventoryState.new()
	pack.gold = data["gold"]
	pack.items = data["inventory"].duplicate()
	pack.gear.assign(data["gear"].map(func(g: Dictionary) -> Dictionary: return g.duplicate()))
	pack.equipped = data["equipped"].duplicate()
	pack.quick.assign(data.get("quick", pack.quick))
	pack.quick.resize(3)
	# A deep piece from before PIX-218 carried the deep's bonus in the
	# forge's: it moves out, once, so the forge can work on it again.
	for piece: Dictionary in pack.gear:
		if int(piece.get("deep", 0)) > 0 and not piece.has("deepBonus"):
			piece["deepBonus"] = int(Economy.deep_tiers()["bonus"]) * int(piece["deep"])
			piece["bonus"] = maxi(0, int(piece["bonus"]) - int(piece["deepBonus"]))
	return pack


func write_into(state: Dictionary) -> void:
	state["gold"] = gold
	state["inventory"] = items.duplicate()
	state["gear"] = gear.map(func(g: Dictionary) -> Dictionary: return g.duplicate())
	state["equipped"] = equipped.duplicate()
	if quick != ["", "", ""]:
		state["quick"] = quick.duplicate()


func add_item(item_id: String, count := 1) -> void:
	items[item_id] = items.get(item_id, 0) + count


## Takes up to `count`; an emptied stack disappears (removeItem).
func remove_item(item_id: String, count := 1) -> void:
	var left: int = items.get(item_id, 0) - count
	if left > 0:
		items[item_id] = left
	else:
		items.erase(item_id)


## Takes `count` of `item_id` as a delivery or a recipe does: the item
## itself first, then what stands in for it (Catalog.held, PIX-450).
func spend(item_id: String, count := 1) -> void:
	var left := count
	for id: String in [item_id] + items.keys().filter(func(other: String) -> bool: return Catalog.item(other).get("standsFor", "") == item_id):
		var take := mini(left, int(items.get(id, 0)))
		if take > 0:
			remove_item(id, take)
			left -= take


## The orders the pack can list in (PIX-89): by kind (gear, then stacks, each
## by category and name), dearest first, heaviest first, or by name.
const SORTS := ["kind", "value", "weight", "name"]


## What the pack holds in a category ("all" for everything), in a SORTS
## order: rows {"kind": "gear", "piece", "item_id"} or {"kind": "stack",
## "item_id", "count"}.
func listing(category: String, sort := "kind") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for piece: Dictionary in gear:
		if category == "all" or Catalog.item(piece["itemId"])["category"] == category:
			out.append({"kind": "gear", "piece": piece, "item_id": piece["itemId"]})
	for item_id: String in items:
		if category == "all" or Catalog.item(item_id)["category"] == category:
			out.append({"kind": "stack", "item_id": item_id, "count": items[item_id]})
	var name_of := func(row: Dictionary) -> String:
		return gear_name(row["piece"]) if row["kind"] == "gear" else String(Catalog.item_name(row["item_id"]))
	var key_of := func(row: Dictionary) -> Variant:
		match sort:
			"value":
				return -(Economy.gear_value(row["piece"]) if row["kind"] == "gear" else int(Catalog.item(row["item_id"])["value"]))
			"weight":
				return -int(Catalog.item(row["item_id"]).get("weight", 0))
			"name":
				return 0
		return [0 if row["kind"] == "gear" else 1, String(Catalog.item(row["item_id"])["category"])]
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ka: Variant = key_of.call(a)
		var kb: Variant = key_of.call(b)
		if ka != kb:
			return ka < kb
		return name_of.call(a) < name_of.call(b)
	)
	return out


## What is worn where: slot -> item id (what the hero is drawn in).
func worn_items() -> Dictionary:
	var worn := {}
	for slot: String in equipped:
		var instance := gear_by_uid(equipped[slot])
		if not instance.is_empty():
			worn[slot] = instance["itemId"]
	return worn


func gear_by_uid(uid: String) -> Dictionary:
	return Catalog.one(gear, uid, "uid")


func is_equipped(uid: String) -> bool:
	return uid in equipped.values()


## What worn gear adds to the gold a kill, quest, sale, tip or chest pays
## (PIX-376: the King's Signet's tenth); never a till's, rent or the bank's,
## which would grow on their own.
func worn_gold_bonus() -> float:
	var bonus := 0.0
	for item_id: String in worn_items().values():
		bonus += float(Catalog.item(item_id).get("goldBonus", 0.0))
	return bonus


## Gold earned, the worn bonus on it; what came into the purse.
func earn(amount: int) -> int:
	var paid := roundi(amount * (1.0 + worn_gold_bonus()))
	gold += paid
	return paid


## The quirks worn now (PIX-621), each once however many pieces carry it:
## every worn piece's own, and a set's once enough of it is worn.
func worn_quirks() -> Array[String]:
	var out: Array[String] = []
	for uid: String in equipped.values():
		var instance := gear_by_uid(uid)
		var own := quirk_of(instance) if not instance.is_empty() else ""
		if own != "" and own not in out:
			out.append(own)
	var counts := set_counts()
	for set_id: String in counts:
		var bonuses: Dictionary = Catalog.armour_set(set_id).get("bonuses", {})
		for at: String in bonuses:
			var quirk := String(bonuses[at].get("quirk", ""))
			if quirk != "" and int(counts[set_id]) >= int(at) and quirk not in out:
				out.append(quirk)
	return out


## Stackables plus unequipped gear; what you wear does not weigh you down.
func carried_weight() -> int:
	var worn := equipped.values()
	var total := 0
	for item_id: String in items:
		total += int(Catalog.item(item_id).get("weight", 0)) * int(items[item_id])
	for instance in gear:
		if instance["uid"] not in worn:
			total += int(Catalog.item(instance["itemId"]).get("weight", 0))
	return total


## A stat granted by worn gear (jewelry, mostly).
func granted_stat(stat: String) -> int:
	var total := 0
	for instance in gear:
		if instance["uid"] in equipped.values():
			total += int(Catalog.item(instance["itemId"]).get("grants", {}).get(stat, 0))
			total += int(instance.get("affixes", {}).get(stat, 0))
			# What Hilda quenched into it (PIX-218).
			total += int(instance.get("quenched", {}).get(stat, 0))
	return total + int(set_bonus()["grants"].get(stat, 0))


## Pieces of each armour set worn now (PIX-166): set id -> count.
func set_counts() -> Dictionary:
	var counts := {}
	for instance in gear:
		if instance["uid"] in equipped.values():
			var set_id: String = Catalog.item(instance["itemId"]).get("set", "")
			if set_id != "":
				counts[set_id] = int(counts.get(set_id, 0)) + 1
	return counts


## What the worn sets give together: every bonus a set's count has reached
## ("3", "5" pieces), {grants: {stat: n}, armor: n}.
func set_bonus() -> Dictionary:
	var out := {"grants": {}, "armor": 0}
	var counts := set_counts()
	for set_id: String in counts:
		var bonuses: Dictionary = Catalog.armour_set(set_id).get("bonuses", {})
		for at: String in bonuses:
			if int(counts[set_id]) < int(at):
				continue
			var bonus: Dictionary = bonuses[at]
			out["armor"] += int(bonus.get("armor", 0))
			for stat: String in bonus.get("grants", {}):
				out["grants"][stat] = int(out["grants"].get(stat, 0)) + int(bonus["grants"][stat])
	return out
