class_name Trade
extends RefCounted
## areas: trade
## The hero at the counter (PIX-261, out of game_state.gd): which shop they
## stand in and what it sells at what price, buying and selling there,
## Hilda's forge (salvage, reforge, quench, a +1) and crafting at a trade's
## station. It holds only the stall the hero trades at on the burnt square,
## never saved; the rest is GameState's sections, reached through `owner`.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## The numbers the counter sets a piece against what's worn by (PIX-336),
## in the order its card lists them.
const COMPARED := ["damage", "armor", "strength", "intelligence", "dexterity", "defense", "endurance"]
## How many goods lie on the shelves before their page turns.
const SHELVES := 8
## Junk is cheap (PIX-336): a material worth this much or less, never more.
const JUNK_VALUE := 25
## Junk is what's past this many crafts' worth of the most a recipe takes.
const JUNK_KEEP_CRAFTS := 3

## The GameState this works on, never the `GameState` autoload: tests build
## their own (GameStateScript.new()), and a module reaching the autoload
## would change the real game's state from inside one. Signals are its too.
var owner: GameStateScript


## The shop of the stall the hero is trading at on the burnt square (PIX-146),
## while its keeper's building is rubble; "" anywhere else. Not saved.
var stall_shop := ""

## This visit's sales at the counter (PIX-336), to buy back at what they
## fetched: {item_id, count, each}, and the piece itself for gear. Emptied
## as the counter closes; never saved.
var sold_here: Array[Dictionary] = []

## What each piece bought on this visit cost, by its uid: the counter takes it
## back at that. Emptied with `sold_here`; never saved.
var bought_here: Dictionary[String, int] = {}


func _init(state: GameStateScript) -> void:
	owner = state


## The shop the hero stands in (activeShopId); "" outside shops.
func active_shop() -> String:
	return stall_shop if stall_shop != "" else Economy.shop_at(owner.world.map_id)


## Whether the hero can craft a trade here: at its station, at the house's
## workbench, or at its keeper's stall while the station is rubble.
func at_station(job: String) -> bool:
	if Economy.at_job_station(job, owner.world.map_id, owner.settlement.house.get("workbench", false)):
		return true
	return stall_shop != "" and stall_shop == Economy.station_shop(job)


## The shops' stage (PIX-176): the relics won.
func stock_stage() -> int:
	return Economy.stock_stage(Relics.found(owner.progression))


## What an item costs here: an owner pays a tenth less in their own shop.
func price_of(item_id: String) -> int:
	var price := Economy.buy_price(item_id)
	if owned_shop_map(active_shop()) != "":
		price = roundi(price * (1.0 - float(Town.rent_terms("ownerDiscount"))))
	# Vex brews cheaper in a brewery of her own (PIX-206).
	if active_shop() == "alchemist" and owner.holdings.project_built("vexs_brewery"):
		price = roundi(price * (1.0 - Town.project_perk("vexs_brewery", "buy")))
	# What people say of the hero (Pebbles), and whether they've leant on the counter
	# (Leaning), but never below what another counter would give for it.
	var asked := Leaning.price(active_shop(), roundi(price * float(Pebbles.side_row(owner)["price"])), owner)
	return asked if asked >= price else maxi(asked, mini(price, ceili(Economy.buy_price(item_id) * Economy.MOST_PAID * Economy.sell_multiplier(owner.town_tier()) * sale_multiplier("odo"))))


## What a shop sells now, with the owner's pick of the day in a shop you own. What its
## place makes of its own (Wants) ends the first of its shelves: seen as they open,
## and never what a first E buys.
func shop_wares(shop_id: String) -> Array:
	var wares: Array = Economy.shop_stock(shop_id, stock_stage(), owner.town_tier())
	var own := Wants.makes(shop_id, owner)
	var at := clampi(SHELVES - own.size(), 0, wares.size())
	wares = wares.slice(0, at) + own + wares.slice(at)
	if owned_shop_map(shop_id) != "":
		var pick := Town.owner_pick(shop_id, owner.holdings.steps_now() / int(Town.bank("daySteps")))
		if pick != "" and pick not in wares:
			wares.append(pick)
	return wares


## The property a shop is, if the hero owns it ("" otherwise).
func owned_shop_map(shop_id: String) -> String:
	for map_id: String in owner.settlement.properties:
		if Economy.shop_at(map_id) == shop_id:
			return map_id
	return ""


## What a shop pays for what the hero sells, over its listed rate: a gem on
## the trophy shelf, Odo's rebuilt store (PIX-206) and the King's Signet
## worn (PIX-376).
func sale_multiplier(shop_id: String) -> float:
	return trophy_sell_multiplier() * (1.0 + Town.project_perk("odos_store", "sell") if shop_id == "odo" and owner.holdings.project_built("odos_store") else 1.0) * (1.0 + owner.pack.worn_gold_bonus())


## A gem on the trophy shelf sweetens every sale by 10% (trophySellMultiplier).
func trophy_sell_multiplier() -> float:
	return 1.1 if "gem" in owner.settlement.house.get("trophies", []) else 1.0


## Hilda's price for a +1 (PIX-206): a tenth less once her forge stands, a
## tenth less again with Old Pell at her bellows (PIX-255); nothing for her
## first on a piece, with the five's last ingot in her fire (Keepsakes).
func forge_price(instance: Dictionary, smithing: int, masterwork: bool) -> int:
	if not masterwork and Keepsakes.first_temper_free(owner, instance):
		return 0
	var cost := Economy.masterwork_cost(instance["itemId"], instance["bonus"], smithing) if masterwork else Economy.forge_cost_for(instance["itemId"], instance["bonus"], smithing)
	if owner.holdings.project_built("hildas_forge"):
		cost = roundi(cost * (1.0 - Town.project_perk("hildas_forge", "forge") - owner.holdings.settler_share("forge")))
	return cost


## BUY_ITEM: in stock here at this progress, and affordable. Shops sell honest
## common gear; the exciting rolls come from monsters.
func buy_item(item_id: String) -> bool:
	var shop_id := active_shop()
	if shop_id == "" or item_id not in shop_wares(shop_id):
		return false
	var price := price_of(item_id)
	if owner.pack.gold < price or Wants.room(item_id, owner) <= 0:
		return false
	owner.pack.gold -= price
	if Catalog.item(item_id).has("slot"):
		var piece := InventoryState.create_gear(item_id)
		owner.pack.gear.append(piece)
		bought_here[piece["uid"]] = price
	else:
		owner.pack.add_item(item_id)
	owner.pack_changed()
	# Gold spent is kept at once (PIX-302 step 4: buying is a moment).
	owner.save_now()
	return true


## What one of a stack fetches here: the shop's rate, the city's, the
## trophy's and Odo's store's (PIX-206).
func item_usually_pays(item_id: String) -> int:
	var shop_id := active_shop()
	return floori(Economy.sell_price_at(shop_id, item_id, owner.town_tier()) * sale_multiplier(shop_id))


## What the next one fetches: far more where it is missed (Wants), for the first few.
func item_pays(item_id: String) -> int:
	return stack_pays(item_id, 1)


## What `count` of a stack fetch together, the first few at what they are missed for.
func stack_pays(item_id: String, count: int) -> int:
	var usual := item_usually_pays(item_id)
	var few := mini(count, missed_here(item_id))
	return few * maxi(usual, Wants.pays(missed_as(item_id))) + (count - few) * usual


## How many more of `item_id` this counter is short of today.
func missed_here(item_id: String) -> int:
	var row := Wants.wanted(active_shop(), item_id, owner)
	return Wants.left(Wants.of_shop(active_shop())["id"], row["itemId"], owner) if not row.is_empty() else 0


## The thing missed here that `item_id` serves for: itself, or what it stands for.
func missed_as(item_id: String) -> String:
	return Wants.wanted(active_shop(), item_id, owner).get("itemId", item_id)


## What a gear piece fetches here, its rarity priced in; bought on this visit,
## what it cost.
func gear_pays(instance: Dictionary) -> int:
	var shop_id := active_shop()
	return maxi(bought_here.get(instance["uid"], 0), floori(Economy.gear_sell_price_at(shop_id, instance, owner.town_tier()) * sale_multiplier(shop_id)))


## SELL_ITEM: `count` of a stack (one by default; the web sold one at a time),
## at this shop's rate. Returns the gold earned (0 = refused).
func sell_item(item_id: String, count := 1) -> int:
	var shop_id := active_shop()
	var have: int = owner.pack.items.get(item_id, 0)
	# A quest's goods aren't for sale (PIX-184), whatever screen asks.
	if shop_id == "" or have <= 0 or Catalog.item(item_id).get("quest", false):
		return 0
	var sold := mini(count, have)
	# The first few where they are missed, the rest at the usual price: a place each
	# on the buyback shelf, with what else of it went at that price.
	var few := mini(sold, missed_here(item_id))
	var gold := stack_pays(item_id, sold)
	if few > 0:
		var missed := missed_as(item_id)
		_shelve({"item_id": item_id, "count": few, "each": stack_pays(item_id, few) / few, "missed": missed})
		Wants.had(Wants.of_shop(shop_id)["id"], missed, few, owner)
	if sold > few:
		_shelve({"item_id": item_id, "count": sold - few, "each": item_usually_pays(item_id)})
	owner.pack.gold += gold
	owner.pack.remove_item(item_id, sold)
	owner.pack_changed()
	return gold


func _shelve(sale: Dictionary) -> void:
	for entry in sold_here:
		if not entry.has("piece") and entry["item_id"] == sale["item_id"] and entry["each"] == sale["each"]:
			entry["count"] += sale["count"]
			return
	sold_here.append(sale)


## SELL_GEAR: never what the hero is wearing, what there is only one of, nor
## Sela's cap on the Night of Ash (PIX-344). Returns the gold earned (0 = refused).
func sell_gear(uid: String) -> int:
	var shop_id := active_shop()
	var instance := owner.pack.gear_by_uid(uid)
	if shop_id == "" or instance.is_empty() or owner.pack.is_equipped(uid) or Catalog.is_unique(instance["itemId"]) or Prologue.keeps(owner.progression.prologue, instance["itemId"]):
		return 0
	var price := gear_pays(instance)
	owner.pack.gold += price
	owner.pack.gear.erase(instance)
	sold_here.append({"item_id": instance["itemId"], "count": 1, "each": price, "piece": instance})
	owner.pack_changed()
	return price


## Buys back one of this visit's sales (PIX-336), all of it at what it
## fetched, the very piece for gear. false when the gold falls short.
func buy_back(index: int) -> bool:
	if index < 0 or index >= sold_here.size():
		return false
	var entry := sold_here[index]
	var price := int(entry["each"]) * int(entry["count"])
	if owner.pack.gold < price:
		return false
	owner.pack.gold -= price
	if entry.has("piece"):
		owner.pack.gear.append(entry["piece"])
	else:
		owner.pack.add_item(entry["item_id"], int(entry["count"]))
	if entry.has("missed"):
		Wants.had(Wants.of_shop(active_shop())["id"], entry["missed"], -int(entry["count"]), owner)
	sold_here.remove_at(index)
	owner.pack_changed()
	owner.save_now()
	return true


## How many of a stack the counter asks to sell (PIX-336): one at least,
## never more than is carried.
static func stack_amount(asked: int, have: int) -> int:
	return clampi(asked, 1, maxi(1, have))


## How much of a stack is junk (PIX-336): only a cheap material (misc,
## worth JUNK_VALUE or less; never a quest's, never a trophy for the
## shelf), and of that what's past JUNK_KEEP_CRAFTS crafts' worth of the
## most one recipe takes; all of one no recipe takes (an old boot).
static func junk_count(item_id: String, have: int) -> int:
	var item := Catalog.item(item_id)
	if item.get("category", "") != "misc" or item.get("quest", false) or int(item.get("value", 0)) > JUNK_VALUE or Town.trophy_buffs().has(item_id):
		return 0
	var most := 0
	for entry: Dictionary in Economy.recipes():
		most = maxi(most, int(entry["needs"].get(item_id, 0)))
	return maxi(0, have - JUNK_KEEP_CRAFTS * most)


## A piece's numbers as the counter compares them (PIX-336): its damage
## and armour with the forge's and the deep's bonus, and what it adds to
## each stat. {} for nothing.
static func numbers(piece: Dictionary) -> Dictionary:
	if piece.is_empty():
		return {}
	var item := Catalog.item(piece["itemId"])
	var out := {}
	if item.has("damage"):
		out["damage"] = HeroRules.gear_damage(piece)
	if item.has("armor"):
		out["armor"] = HeroRules.gear_armor(piece)
	var adds: Dictionary = item.get("grants", {}).duplicate()
	var extra := InventoryState.shown_affixes(piece)
	for stat: String in extra:
		adds[stat] = int(adds.get(stat, 0)) + int(extra[stat])
	for stat: String in adds:
		out[stat] = int(adds[stat])
	return out


## Each of `piece`'s numbers against `worn`'s, in COMPARED's order: how far
## up (more than zero) or down. Nothing worn is all up.
static func compare(piece: Dictionary, worn: Dictionary) -> Dictionary:
	var mine := numbers(piece)
	var theirs := numbers(worn)
	var out := {}
	for key: String in COMPARED:
		if mine.has(key) or theirs.has(key):
			out[key] = int(mine.get(key, 0)) - int(theirs.get(key, 0))
	return out


## What the hero gains or loses with `piece` on in place of `worn`, as
## `compare` has it but for a weapon's damage: the step of their own Attack,
## with the stat each weapon scales with (a bow said 4 -> 6 to a warrior it
## took from 13 to 11).
func gains(piece: Dictionary, worn: Dictionary) -> Dictionary:
	var steps := compare(piece, worn)
	if steps.has("damage"):
		var tried := InventoryState.new()
		tried.gear.assign(owner.pack.gear + [piece.merged({"uid": "tried"}, true)])
		tried.equipped = owner.pack.equipped.merged({"weapon": "tried"}, true)
		steps["damage"] = HeroRules.attack(owner.hero, tried) - HeroRules.attack(owner.hero, owner.pack)
	return steps


## Worse than `worn`: nothing up and something down. Never worse than nothing.
static func worse(piece: Dictionary, worn: Dictionary) -> bool:
	if worn.is_empty():
		return false
	var steps := compare(piece, worn).values()
	return steps.all(func(step: int) -> bool: return step <= 0) and steps.any(func(step: int) -> bool: return step < 0)


## What wearing `item_id` would take off (PIX-336): what fills its slot,
## and for a ring the first ring once both fingers are full (as equip
## does), nothing while one is free. {} when nothing.
func worn_against(item_id: String) -> Dictionary:
	var slot: String = Catalog.item(item_id).get("slot", "")
	if slot == "ring":
		if not owner.pack.equipped.has("ring1") or not owner.pack.equipped.has("ring2"):
			return {}
		slot = "ring1"
	return owner.pack.gear_by_uid(owner.pack.equipped.get(slot, ""))


## What the pack's list says of a piece at a glance: "better", "worse",
## "mixed" or "same" than what wearing it would take off (`worn_against`,
## told as its card does, `gains`); an empty slot is better. "" for a piece
## worn, or one no slot takes. A weapon that scales with another stat is worse
## when it takes from the Attack (a bow's dexterity is nothing to a mage), and
## never plainly better.
func verdict(piece: Dictionary) -> String:
	var item := Catalog.item(piece["itemId"])
	if item.get("slot", "") == "" or owner.pack.is_equipped(piece["uid"]):
		return ""
	var worn := worn_against(piece["itemId"])
	if worn.is_empty():
		return "better"
	var told := gains(piece, worn)
	if not same_scaling(piece, worn):
		return "worse" if told["damage"] < 0 else "mixed"
	var steps := told.values()
	var up := steps.any(func(step: int) -> bool: return step > 0)
	var down := steps.any(func(step: int) -> bool: return step < 0)
	return "mixed" if up and down else "better" if up else "worse" if down else "same"


## The piece of `item_id` that waits in the pack, better than what's worn in its
## place, {} when there is none.
func waiting(item_id: String) -> Dictionary:
	for piece in owner.pack.gear:
		if piece["itemId"] == item_id and verdict(piece) == "better":
			return piece
	return {}


## The gear in the pack that would serve the hero better than what they wear, a
## piece a place, by uid: counted on the Menu's book until it's worn. What a
## set, a named piece or a quirk gives isn't weighed, so nothing is said
## against one worn.
func better_waiting() -> Array[String]:
	var places: Array[String] = []
	var out: Array[String] = []
	for piece in owner.pack.gear:
		var place := String(Catalog.item(piece["itemId"]).get("slot", ""))
		if place in places or verdict(piece) != "better":
			continue
		var worn := worn_against(piece["itemId"])
		if not worn.is_empty() and (Catalog.item(worn["itemId"]).has("set") or Catalog.is_unique(worn["itemId"]) or InventoryState.quirk_of(worn) != ""):
			continue
		places.append(place)
		out.append(piece["uid"])
	return out


## Whether two pieces' damage grows with the same stat (armour with none).
static func same_scaling(piece: Dictionary, worn: Dictionary) -> bool:
	return Catalog.item(piece["itemId"]).get("scaling", "") == Catalog.item(worn["itemId"]).get("scaling", "")


## A piece the counter calls junk (PIX-336): worse for the hero in every
## way that matters, so selling it loses nothing (PIX-374: a mage's staff
## went, set against a great axe). Not worn, no set's, no quest's, no named
## foe's prize, no unique, nothing gold or the deep went into (forged, reforged,
## quenched, deep-forged); and worse than what's worn in its slot (than
## both rings, for a ring), scaling with the same stat.
func junk_piece(instance: Dictionary) -> bool:
	var item := Catalog.item(instance["itemId"])
	if owner.pack.is_equipped(instance["uid"]) or item.has("set") or item.get("quest", false) or Catalog.is_unique(instance["itemId"]):
		return false
	if instance.get("forged", false) or instance.has("quenched") or int(instance.get("deep", 0)) > 0:
		return false
	if Bestiary.named_foes().values().any(func(foe: Dictionary) -> bool: return foe.get("drop", "") == instance["itemId"]):
		return false
	var slots: Array = ["ring1", "ring2"] if item.get("slot", "") == "ring" else [item.get("slot", "")]
	return slots.all(func(slot: String) -> bool:
		var worn := owner.pack.gear_by_uid(owner.pack.equipped.get(slot, ""))
		return worse(instance, worn) and same_scaling(instance, worn))


## Whether a piece in the pack has nothing left to give the hero: no better
## than what is worn (for a ring, than both), no set's, no quirk of its own.
## Its card says where it is still worth something. Wider than junk, which
## sells without asking.
func spare(piece: Dictionary) -> bool:
	if owner.progression.prologue != Prologue.DONE or Catalog.item(piece["itemId"]).has("set") or InventoryState.quirk_of(piece) != "":
		return false
	return junk_piece(piece) if Catalog.item(piece["itemId"]).get("slot", "") == "ring" else verdict(piece) in ["worse", "same"]


## Everything "Sell all junk" sells here (PIX-336): {items: {id: count},
## gear: [uid], gold}. Never what a taken delivery needs, nor what some place the
## hero heard of is short of (Wants).
func junk() -> Dictionary:
	var out := {"items": {}, "gear": [], "gold": 0}
	for item_id: String in owner.pack.items:
		var count := junk_count(item_id, int(owner.pack.items[item_id]))
		if count > 0 and owner.questing.delivery_dip({item_id: count}).is_empty() and not Wants.asked_for(item_id, owner):
			out["items"][item_id] = count
			out["gold"] += count * item_pays(item_id)
	for instance in owner.pack.gear:
		if junk_piece(instance):
			out["gear"].append(instance["uid"])
			out["gold"] += gear_pays(instance)
	return out


## Sells all the junk (PIX-336), each onto the buyback shelf. The gold earned.
func sell_junk() -> int:
	var lot := junk()
	var gold := 0
	for item_id: String in lot["items"]:
		gold += sell_item(item_id, int(lot["items"][item_id]))
	for uid: String in lot["gear"]:
		gold += sell_gear(uid)
	return gold


## Breaks a piece down at Hilda's (PIX-182): half of what it's made of back,
## a little forge practice. "" when it can't be done here, or there is only one of it.
func salvage_gear(uid: String) -> String:
	var instance := owner.pack.gear_by_uid(uid)
	var shop_id := active_shop()
	if instance.is_empty() or owner.pack.is_equipped(uid) or Catalog.is_unique(instance["itemId"]) or shop_id == "" or not Economy.shop(shop_id).get("forge", false):
		return ""
	var back := Economy.salvage_yield(instance)
	var parts: Array[String] = []
	for item_id: String in back:
		owner.pack.add_item(item_id, int(back[item_id]))
		parts.append(Text.count(int(back[item_id]), Catalog.item_name(item_id)))
	owner.pack.gear.erase(instance)
	Economy.grant_job_xp(owner.hero.jobs, "smithing", int(Economy.forge_rules("salvage")["xp"]))
	owner.pack_changed()
	return Text.t("Hilda breaks it down: %s.") % ", ".join(parts)


## Reforges a piece at Hilda's from Smithing 8 (PIX-182): its rarity rolled
## again, never down, and new affixes. "" when it can't be done.
func reforge_gear(uid: String) -> String:
	var instance := owner.pack.gear_by_uid(uid)
	var shop_id := active_shop()
	var rules: Dictionary = Economy.forge_rules("reforge")
	if instance.is_empty() or Catalog.is_unique(instance["itemId"]) or shop_id == "" or not Economy.shop(shop_id).get("forge", false):
		return ""
	if int(owner.hero.jobs["smithing"]["level"]) < int(rules["smithing"]):
		return ""
	var cost := Economy.reforge_cost(instance)
	if owner.pack.gold < cost:
		return ""
	owner.pack.gold -= cost
	instance["forged"] = true
	var ranks := ["common", "fine", "epic"]
	var rolled := Bestiary._roll_rarity(rules["weights"], owner.roll)
	var rarity: String = rolled if ranks.find(rolled) > ranks.find(instance["rarity"]) else instance["rarity"]
	var fresh := InventoryState.create_gear(instance["itemId"], rarity, owner.roll)
	instance["rarity"] = rarity
	instance.erase("affixes")
	if fresh.has("affixes"):
		instance["affixes"] = fresh["affixes"]
	# Its quirk with them (PIX-621): a piece made epic gains one, an epic's is rolled again.
	instance.erase("quirk")
	if fresh.has("quirk"):
		instance["quirk"] = fresh["quirk"]
	if int(instance.get("deep", 0)) > 0:
		InventoryState.deep_affixes(instance, int(instance["deep"]), owner.roll)
	Economy.grant_job_xp(owner.hero.jobs, "smithing", 10)
	owner.pack_changed()
	return Text.t("Hilda reforges it: %s.") % InventoryState.gear_name(instance)


## Hilda quenches a deep piece (PIX-218): gold and a gem for +1 to its
## strongest stat, kept apart from its affixes so a reforge keeps it.
## Returns the line, "" when it can't.
func quench_gear(uid: String) -> String:
	var instance := owner.pack.gear_by_uid(uid)
	var shop_id := active_shop()
	var rules: Dictionary = Economy.forge_rules("quench")
	if instance.is_empty() or int(instance.get("deep", 0)) <= 0 or shop_id == "" or not Economy.shop(shop_id).get("forge", false):
		return ""
	var cost := Economy.quench_cost(instance)
	var gem := String(rules["gem"])
	if owner.pack.gold < cost or int(owner.household.stock().get(gem, 0)) < 1:
		return ""
	owner.pack.gold -= cost
	owner.household.use_up(gem)
	var stat := Economy.quench_stat(instance)
	var quenched: Dictionary = instance.get("quenched", {})
	quenched[stat] = int(quenched.get(stat, 0)) + 1
	instance["quenched"] = quenched
	Economy.grant_job_xp(owner.hero.jobs, "smithing", int(rules["smithingXp"]))
	owner.pack_changed()
	return Text.t("Hilda quenches it in the deep's black water: +1 %s.") % Text.t(Skills.ABBR[stat])


## UPGRADE_GEAR at the forge: +1 bonus for gold, up to the smithing cap; pays smithing xp.
func upgrade_gear(uid: String) -> bool:
	var shop_id := active_shop()
	var instance := owner.pack.gear_by_uid(uid)
	if shop_id == "" or not Economy.shop(shop_id).get("forge", false) or instance.is_empty():
		return false
	var smithing: int = owner.hero.jobs["smithing"]["level"]
	# Past the cap, masterwork (PIX-180): Smithing 8, a gem a step, a rising price.
	var masterwork: bool = instance["bonus"] >= Economy.forge_cap_for(smithing)
	if masterwork and not Economy.masterwork_open(smithing, instance["bonus"]):
		return false
	var cost := forge_price(instance, smithing, masterwork)
	var gem := String(Economy.forge_rules("masterwork")["gem"])
	if owner.pack.gold < cost or (masterwork and int(owner.household.stock().get(gem, 0)) < 1):
		return false
	owner.pack.gold -= cost
	if masterwork:
		owner.household.use_up(gem)
	instance["bonus"] += 1
	# Gold went into it: never junk (PIX-374).
	instance["forged"] = true
	# A free one is her work alone: no trade learned a hundred daggers at a time.
	if cost > 0:
		Economy.grant_job_xp(owner.hero.jobs, "smithing", 10)
	owner.pack_changed()
	return true


## CRAFT at the trade's station: materials in, the item out. Forged pieces are
## gear instances; skilled alchemists sometimes brew two. Returns {made, count}.
## One of a trade that goes by the hand (Trades) is as good as its gesture was, `grade`
## (Afternoons), or with none "as last time", and never drawn by lot; `picks`, what was
## chosen for it.
func craft(recipe_id: String, grade := Afternoons.MISSED, picks := {}) -> Dictionary:
	var entry := Economy.recipe(recipe_id)
	if entry.is_empty() or not Economy.offered(entry, owner.progression.story_seen) or not Economy.can_craft(entry, owner.household.stock(), owner.hero.jobs):
		return {"made": false, "count": 0}
	var job: String = entry["job"]["id"]
	if not at_station(job):
		return {"made": false, "count": 0}
	var by_hand := Trades.is_open(job)
	# What is known of a cauldron's is made again by threes.
	var batch := Vector2i.ONE
	if by_hand and grade == Afternoons.MISSED:
		grade = Trades.best(job, recipe_id, owner.hero)
		if grade == Afternoons.MISSED:
			return {"made": false, "count": 0}
		if Brewing.is_brew(entry):
			batch = Brewing.batch(entry, owner.household.stock())
	for item_id: String in entry["needs"]:
		owner.household.use_up(item_id, entry["needs"][item_id] * batch.x)
	var count := 1
	if by_hand:
		Trades.keep(job, recipe_id, grade, owner.hero)
	if by_hand and Catalog.item(entry["itemId"]).has("slot"):
		var piece := InventoryState.create_gear(entry["itemId"], Trades.RARITY[grade], func() -> float: return 0.999, Trades.picks(entry) if picks.is_empty() else picks)
		piece["made"] = {"grade": grade}
		owner.pack.gear.append(piece)
	elif by_hand:
		count = batch.y
		if batch == Vector2i.ONE and grade == Afternoons.SUPERB and not entry.get("steep", false) and not entry.has("lesson"):
			count = 2
		owner.pack.add_item(entry["itemId"], count)
	elif Catalog.item(entry["itemId"]).has("slot"):
		# Mastery shows in the work (PIX-182): Fine or Epic the more levels
		# above the recipe, a level more at the home workbench, and at the forge
		# with the last ingot in its fire (Keepsakes).
		var bench := 1 if RoomArt.at_home(owner.world.map_id) and owner.settlement.house.get("workbench", false) else 0
		if job == "smithing" and not RoomArt.at_home(owner.world.map_id) and Keepsakes.is_home(owner, Keepsakes.INGOT):
			bench = 1
		var rarity := Economy.craft_rarity(int(owner.hero.jobs[job]["level"]), int(entry["job"]["level"]), owner.roll, bench)
		if rarity == "common" and job == "smithing" and Economy.forges_fine(owner.hero.jobs["smithing"]["level"]):
			rarity = "fine"
		owner.pack.gear.append(InventoryState.create_gear(entry["itemId"], rarity, owner.roll))
	else:
		# Steeping two potions into one better never doubles (PIX-181).
		if not entry.get("steep", false) and owner.roll.call() < Economy.double_brew_chance(owner.hero.jobs["alchemy"]["level"]):
			count = 2
		owner.pack.add_item(entry["itemId"], count)
	# The trade that made it learns from it (PIX-143: an amulet brewed at
	# the cauldron is alchemy, not smithing).
	var gained := Economy.grant_job_xp(owner.hero.jobs, job, Economy.craft_xp(entry))
	# What the hero has made is remembered, so a crafting quest taken later
	# counts it (PIX-231).
	owner.progression.crafted[entry["itemId"]] = int(owner.progression.crafted.get(entry["itemId"], 0)) + count
	# Accepted crafting quests count what the hero makes (PIX-143), and say
	# so in the log as deliveries do (PIX-231): how far, or ready and to whom.
	var lines: Array[String] = []
	for quest: Dictionary in Quests.all():
		var taken: Dictionary = owner.progression.quests.get(quest["id"], {})
		var objective: Dictionary = quest["objective"]
		if not taken.is_empty() and not taken["done"] and objective["kind"] == "craft" and objective["itemId"] == entry["itemId"]:
			var before := int(taken["progress"])
			taken["progress"] = mini(int(objective["count"]), before + count)
			if int(taken["progress"]) > before:
				lines.append(owner.questing.progress_line(quest, int(taken["progress"])))
	owner.pack_changed()
	if not lines.is_empty():
		owner.noted.emit(lines)
	var level_line := Text.t("%s reached %d!") % [Economy.job_name(job), owner.hero.jobs[job]["level"]] if gained > 0 else ""
	return {"made": true, "count": count, "level_line": level_line}
