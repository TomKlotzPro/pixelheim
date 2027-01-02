class_name Household
extends RefCounted
## areas: town rooms +town-age* +town_house*
## The hero's house (PIX-261, out of game_state.gd): the deed and its
## upgrades, the storage barrel, the trophy shelf, the improvements Odo sells
## and what they add (PIX-628: a corner of the house redone, in place of the
## furniture once placed piece by piece), the manor's nook, and what E does
## to each fixture. It holds nothing of its own: the house lives in
## GameState's settlement, reached through `owner`.

const GameStateScript := preload("res://scripts/state/game_state.gd")

## The GameState this works on, never the `GameState` autoload: tests build
## their own (GameStateScript.new()), and a module reaching the autoload
## would change the real game's state from inside one. Signals are its too.
var owner: GameStateScript


func _init(state: GameStateScript) -> void:
	owner = state


func owns_house() -> bool:
	return owner.settlement.house.get("owned", false)


## Which of the village's doors is theirs (Town.house_door), or for sale.
func door() -> Vector2i:
	return Town.house_door(Town.house_tier(owns_house(), int(owner.settlement.house.get("tier", 1))))


## The shut door in town: E buys the deed, or names the price (BUY_HOUSE).
func buy_house() -> String:
	if owns_house():
		return ""
	var cost := Town.deed_cost()
	if owner.pack.gold < cost:
		return Text.sum(Text.t("For sale: this house. The deed costs %d gold."), cost)
	owner.pack.gold -= cost
	owner.settlement.house["owned"] = true
	owner.last_deed = {"kind": "house"}
	owner.pack_changed()
	owner.save_now()
	return Text.t("The deed is yours. Welcome home.")


## Why Odo keeps the next deed in his drawer, "" when he sells it: a castle
## takes a whole village to build, and they'd do it for their boss (Standing).
func deed_refusal() -> String:
	var next := Town.next_house_tier(owns_house(), int(owner.settlement.house.get("tier", 1)))
	if Standing.earned(owner.settlement) < int(next.get("standing", 0)):
		return Text.t("A castle takes a whole village to build. They'd do it for the boss of Pixelheim.")
	return ""


## BUY_HOUSE_UPGRADE at Odo's counter: Cottage, then Manor, then Castle. The
## new interior is served the next time the hero walks in, its improvements
## laid in it.
func buy_house_upgrade() -> String:
	var next := Town.next_house_tier(owns_house(), int(owner.settlement.house.get("tier", 1)))
	if next.is_empty() or deed_refusal() != "" or owner.trade.active_shop() != "odo" or owner.pack.gold < int(next["cost"]):
		return ""
	owner.pack.gold -= int(next["cost"])
	owner.settlement.house["tier"] = next["tier"]
	# Seen from the street as they walk out (Stage.play_reveals).
	owner.reveals.append("house:%d" % int(next["tier"]))
	owner.pack_changed()
	return Text.t("The %s deed is signed. Go outside and look!") % String(next["name"])


## The storage barrel (STORE_ITEM / TAKE_ITEM): stacks move between pack and home,
## and gear, a piece at a time (store_gear).
func store_item(item_id: String, count := 1) -> bool:
	var moved := mini(count, owner.pack.items.get(item_id, 0))
	if not owns_house() or moved <= 0:
		return false
	owner.pack.remove_item(item_id, moved)
	var storage: Dictionary = owner.settlement.house["storage"]
	storage[item_id] = storage.get(item_id, 0) + moved
	owner.pack_changed()
	return true


func take_item(item_id: String, count := 1) -> bool:
	var storage: Dictionary = owner.settlement.house["storage"]
	var moved := mini(count, storage.get(item_id, 0))
	if not owns_house() or moved <= 0:
		return false
	if storage[item_id] - moved > 0:
		storage[item_id] -= moved
	else:
		storage.erase(item_id)
	owner.pack.add_item(item_id, moved)
	owner.pack_changed()
	return true


## The gear in the barrel: each piece whole, as the pack held it, its rarity,
## its forge and its quirk with it.
func stored_gear() -> Array:
	return owner.settlement.house.get("gear", [])


## Whether `id` goes under the category `of` ("": any of them).
static func under(of: String, id: String) -> bool:
	return of == "" or Catalog.item(id)["category"] == of


## The pieces of `gear` under the category `of`.
static func gear_under(of: String, gear: Array) -> Array:
	return gear.filter(func(piece: Dictionary) -> bool: return under(of, piece["itemId"]))


## Every piece the hero has at home, in the barrel, on the stands and in the
## jewel case.
func all_gear() -> Array:
	return stands().reduce(func(all: Array, hung: Dictionary) -> Array: return all + hung.values(), stored_gear()) + jewels().values()


## The pieces of the pack that may stay at home: none worn, and nothing a quest
## gave, which weighs nothing and goes with the hero.
func spare_gear() -> Array:
	return owner.pack.gear.filter(func(piece: Dictionary) -> bool:
		return not owner.pack.is_equipped(piece["uid"]) and stays_home(piece))


static func stays_home(piece: Dictionary) -> bool:
	return not Catalog.item(piece["itemId"]).get("quest", false)


## A piece of gear into the barrel, and back out of it.
func store_gear(uid: String) -> bool:
	var piece := owner.pack.gear_by_uid(uid)
	if not owns_house() or piece not in spare_gear():
		return false
	owner.pack.gear.erase(piece)
	owner.settlement.house["gear"] = stored_gear() + [piece]
	owner.pack_changed()
	return true


func take_gear(uid: String) -> bool:
	var piece: Dictionary = Catalog.one(stored_gear(), uid, "uid")
	if not owns_house() or piece.is_empty():
		return false
	owner.settlement.house["gear"] = stored_gear().filter(func(kept: Dictionary) -> bool: return kept["uid"] != uid)
	owner.pack.gear.append(piece)
	owner.pack_changed()
	return true


## Every spare piece into the barrel at once, or those of one category: how many
## went.
func put_gear_away(of := "") -> int:
	return gear_under(of, spare_gear()).filter(func(piece: Dictionary) -> bool: return store_gear(piece["uid"])).size()


## What a stand holds of an outfit: jewels stay on the hero.
const HUNG: Array[String] = ["head", "body", "hands", "feet", "offhand", "weapon"]


## The armour stands, in the order they stand in the house: what hangs on each,
## {slot: piece}, {} on a bare one. It weighs nothing and gives nothing.
func stands() -> Array:
	return owner.settlement.house.get("stands", [])


func on_stand(index: int) -> Dictionary:
	return stands()[index] if index < stands().size() else {}


## What the hero would leave on a stand: all they wear but their jewels, and
## what a quest gave, which never leaves them.
func hangable() -> Dictionary:
	var out := {}
	for slot in HUNG:
		var piece := owner.pack.gear_by_uid(String(owner.pack.equipped.get(slot, "")))
		if not piece.is_empty() and stays_home(piece):
			out[slot] = piece
	return out


## The place `piece` hangs in on a stand, "" for one that never does.
static func hangs_at(piece: Dictionary) -> String:
	var slot := String(Catalog.item(String(piece.get("itemId", ""))).get("slot", ""))
	return slot if slot in HUNG and stays_home(piece) else ""


## One piece of the pack onto stand `index`, off the hero's back if it was on
## it; what hung in its place comes back to the pack.
func hang(index: int, uid: String) -> bool:
	var piece := owner.pack.gear_by_uid(uid)
	var slot := hangs_at(piece)
	if not owns_house() or slot == "":
		return false
	var worn := owner.pack.is_equipped(uid)
	var crown := _crown_back({}, {slot: piece}) if worn else ""
	if worn:
		owner.pack.equipped.erase(slot)
	owner.pack.gear.erase(piece)
	var hung := on_stand(index).duplicate()
	if hung.has(slot):
		owner.pack.gear.append(hung[slot])
	hung[slot] = piece
	_hang(index, hung)
	owner.pack_changed()
	if crown != "":
		owner.upkeep.equip(crown)
	return true


## The piece in the place `slot` of stand `index`, back into the pack.
func unhang(index: int, slot: String) -> bool:
	var hung := on_stand(index).duplicate()
	if not owns_house() or not hung.has(slot):
		return false
	owner.pack.gear.append(hung[slot])
	hung.erase(slot)
	_hang(index, hung)
	owner.pack_changed()
	return true


## All of it onto stand `index`, a bare one.
func hang_outfit(index: int) -> bool:
	return on_stand(index).is_empty() and not hangable().is_empty() and _change(index)


## The outfit on stand `index` onto the hero, theirs onto it.
func swap_outfit(index: int) -> bool:
	return not on_stand(index).is_empty() and _change(index)


## The outfit on stand `index` into the pack.
func take_down(index: int) -> bool:
	var hung := on_stand(index)
	if not owns_house() or hung.is_empty():
		return false
	_hang(index, {})
	owner.pack.gear.append_array(hung.values())
	owner.pack_changed()
	return true


## What hangs there and what the hero wears change places. A quest's piece in
## the way of one coming down goes into the pack.
func _change(index: int) -> bool:
	if not owns_house():
		return false
	var coming := on_stand(index)
	var going := hangable()
	var crown := _crown_back(coming)
	for slot: String in going:
		owner.pack.equipped.erase(slot)
		owner.pack.gear.erase(going[slot])
	_hang(index, going)
	owner.pack.gear.append_array(coming.values())
	owner.pack_changed()
	for slot: String in coming:
		owner.upkeep.equip(coming[slot]["uid"])
	if crown != "":
		owner.upkeep.equip(crown)
	owner.hp_changed.emit(owner.hero.hp, int(owner.hero.stats["maxHp"]))
	return true


## The pack as that change would leave it, for its numbers (StandScreen).
func changed(index: int) -> InventoryState:
	var after := InventoryState.new()
	var coming := on_stand(index)
	after.gear.assign(owner.pack.gear + coming.values())
	after.equipped = owner.pack.equipped.duplicate()
	for slot: String in hangable():
		after.equipped.erase(slot)
	for slot: String in coming:
		after.equipped[slot] = coming[slot]["uid"]
	var crown := _crown_back(coming)
	if crown != "":
		after.equipped["head"] = crown
	return after


## The crown a change puts back on: a helmet `going`, and none `coming`; "" for
## none. It had made way for that helmet, and a king walked home bareheaded.
func _crown_back(coming: Dictionary, going := hangable()) -> String:
	if coming.has("head") or not going.has("head"):
		return ""
	for piece in owner.pack.gear:
		if piece["itemId"] == Town.crowning()["item"]:
			return piece["uid"]
	return ""


func _hang(index: int, outfit: Dictionary) -> void:
	var all := stands().duplicate()
	while all.size() <= index:
		all.append({})
	all[index] = outfit
	owner.settlement.house["stands"] = all


## The jewels lying in their case (Jewels): {item id: piece}, each in its own
## bed. They give nothing there, and can't be sold.
func jewels() -> Dictionary:
	return owner.settlement.house.get("jewels", {})


## One jewel of the pack into its bed, off the hero if they wore it; its twin,
## if one lay there, comes back to the pack.
func lay_jewel(uid: String) -> bool:
	var piece := owner.pack.gear_by_uid(uid)
	if not owns_house() or improved("jewels") == 0 or not Jewels.is_one(piece):
		return false
	for slot: String in owner.pack.equipped.keys():
		if owner.pack.equipped[slot] == uid:
			owner.pack.equipped.erase(slot)
	owner.pack.gear.erase(piece)
	var laid := jewels().duplicate()
	if laid.has(piece["itemId"]):
		owner.pack.gear.append(laid[piece["itemId"]])
	laid[piece["itemId"]] = piece
	owner.settlement.house["jewels"] = laid
	owner.pack_changed()
	return true


## The jewel `id` out of its bed, into the pack.
func take_jewel(id: String) -> bool:
	if not owns_house() or not jewels().has(id):
		return false
	var laid := jewels().duplicate()
	owner.pack.gear.append(laid[id])
	laid.erase(id)
	owner.settlement.house["jewels"] = laid
	owner.pack_changed()
	return true


## The jewel `id` out of its bed and onto the hero. What it takes the place of
## is laid down in turn, unless its twin has the bed.
func wear_jewel(id: String) -> bool:
	if not take_jewel(id):
		return false
	var worn: Array = owner.pack.equipped.values()
	owner.upkeep.equip(owner.pack.gear[-1]["uid"])
	for uid: String in worn:
		if not owner.pack.is_equipped(uid) and not jewels().has(owner.pack.gear_by_uid(uid)["itemId"]):
			lay_jewel(uid)
	return true


## Whether every jewel of the row `row` (Jewels.rows) lies in its bed.
func row_whole(row: Dictionary) -> bool:
	return (row["holds"] as Array).all(func(id: String) -> bool: return jewels().has(id))


## The rows that are whole and were never seen so, and last the case itself:
## what happens in the room then happens once (JewelLight).
func rows_unseen() -> Array:
	var seen: Array = owner.settlement.house.get("jewel_rows", [])
	return (Jewels.rows() + [Jewels.whole()]).filter(func(row: Dictionary) -> bool: return not row["id"] in seen and row_whole(row))


func have_seen_row(id: String) -> void:
	owner.settlement.house["jewel_rows"] = owner.settlement.house.get("jewel_rows", []) + [id]


## What a bench, the pan or the council's table has to work with: what the hero carries, and
## what is put away at home besides (Tom: "when it's all put away one should still craft with it").
func stock() -> Dictionary:
	return with_stores(owner.pack.items, owner.settlement)


static func with_stores(items: Dictionary, town: SettlementState) -> Dictionary:
	var out := items.duplicate()
	var stored: Dictionary = town.house["storage"] if town.house.get("owned", false) else {}
	for id: String in stored:
		out[id] = int(out.get(id, 0)) + int(stored[id])
	return out


## `count` of `item_id` used there: the pack's first, then the house's; what stands in for it
## (Catalog.held) only once neither has any more.
func use_up(item_id: String, count := 1) -> void:
	var left := count
	for id: String in [item_id] + stock().keys().filter(func(other: String) -> bool: return Catalog.item(other).get("standsFor", "") == item_id):
		var carried := mini(left, int(owner.pack.items.get(id, 0)))
		if carried > 0:
			owner.pack.remove_item(id, carried)
			left -= carried
		var kept := mini(left, int(stock().get(id, 0)))
		if kept > 0:
			var stored: Dictionary = owner.settlement.house["storage"]
			stored[id] = int(stored[id]) - kept
			if stored[id] <= 0:
				stored.erase(id)
			left -= kept


## What "Put it all away" takes out of the pack: materials and odd things.
## What one eats or drinks stays with the hero, and so do the lantern that
## lights their way, the trade's goods and what a quest or the story waits
## for. Asked for one category alone, all of that one but those.
func to_put_away(of := "misc") -> Array[String]:
	var out: Array[String] = []
	for item_id: String in owner.pack.items:
		var costs := {item_id: int(owner.pack.items[item_id])}
		if under(of, item_id) and item_id != Lights.HAND_LANTERN and not Wants.is_bulky(item_id) \
			and owner.questing.delivery_dip(costs).is_empty() and owner.questing.story_dip("barrel", costs).is_empty():
			out.append(item_id)
	return out


## All of it into the barrel at once: how many things went.
func put_away(of := "misc") -> int:
	var moved := 0
	for item_id in to_put_away(of):
		var count := int(owner.pack.items[item_id])
		moved += count if store_item(item_id, count) else 0
	return moved


## And back out of it: every stack it keeps, or every piece of gear, or those of
## one category. How many things came.
func take_it_all(of := "") -> int:
	var storage: Dictionary = owner.settlement.house["storage"]
	var moved := 0
	for id: String in storage.keys().filter(func(each: String) -> bool: return under(of, each)):
		var count := int(storage[id])
		moved += count if take_item(id, count) else 0
	return moved


func take_all_gear(of := "") -> int:
	return gear_under(of, stored_gear()).filter(func(piece: Dictionary) -> bool: return take_gear(piece["uid"])).size()


func trophies() -> Array:
	return owner.settlement.house.get("trophies", [])


## DISPLAY_TROPHY: on the shelf for power; its stats join the hero's at once.
func display_trophy(item_id: String) -> bool:
	if not Town.trophy_buffs().has(item_id) or item_id in trophies() or owner.pack.items.get(item_id, 0) <= 0:
		return false
	owner.pack.remove_item(item_id)
	owner.settlement.house["trophies"] = trophies() + [item_id]
	_shift_stats(Town.trophy_stat_delta(item_id), 1)
	owner.pack_changed()
	return true


## TAKE_TROPHY: back in the pack, and its stats leave with it.
func take_trophy(item_id: String) -> bool:
	if item_id not in trophies():
		return false
	owner.settlement.house["trophies"] = trophies().filter(func(id: String) -> bool: return id != item_id)
	owner.pack.add_item(item_id)
	_shift_stats(Town.trophy_stat_delta(item_id), -1)
	owner.pack_changed()
	return true


func _shift_stats(delta: Dictionary, direction: int) -> void:
	for stat: String in delta:
		owner.hero.stats[stat] = int(owner.hero.stats.get(stat, 0)) + direction * int(delta[stat])


## COMBINE_POTIONS at the manor's nook: two of a brew become one better.
func combine_potions(item_id: String) -> String:
	for combine: Dictionary in Town.nook_combines():
		if combine["from"] == item_id and stock().get(item_id, 0) >= 2:
			use_up(item_id, 2)
			owner.pack.add_item(combine["to"])
			owner.pack_changed()
			return Text.t("The nook bubbles: %s became %s.") % [Text.count(2, Catalog.item_name(item_id)), Catalog.item_name(combine["to"])]
	return ""


## The improvements bought (PIX-628): {id: the step reached}.
func improvements() -> Dictionary:
	return owner.settlement.house.get("improvements", {})


## The step improvement `id` has reached, 0 for none.
func improved(id: String) -> int:
	return int(improvements().get(id, 0))


## What Odo sells next of improvement `id`, {} once it is whole.
func next_step(id: String) -> Dictionary:
	return Town.improvement_step(id, improved(id) + 1)


## Why Odo can't sell the next step of `id`, "" when he can: no house, the
## corner whole, or a bigger house needed first. Gold is the counter's to say.
func refusal(id: String) -> String:
	var step := next_step(id)
	if not owns_house():
		return Text.t("You need a house to improve first.")
	if step.is_empty():
		return Text.t("Done: there's nothing more to add there.")
	if int(step["tier"]) > Town.house_tier(true, int(owner.settlement.house.get("tier", 1))):
		return Text.t("That needs a bigger house first: %s. Odo sells that deed too.") % Town.house_tier_name(int(step["tier"]))
	return ""


## Bought at Odo's counter (PIX-628): the next step of `id`, laid in the
## house the next time the hero walks in, where it shows itself once
## (`unseen`). The village hears of it: the deed `house`, of `improved`.
func buy_improvement(id: String) -> String:
	var step := next_step(id)
	if owner.trade.active_shop() != "odo" or refusal(id) != "" or owner.pack.gold < int(step["cost"]):
		return ""
	owner.pack.gold -= int(step["cost"])
	var done := improvements().duplicate()
	done[id] = int(step["step"])
	owner.settlement.house["improvements"] = done
	var unseen_ids := unseen().duplicate()
	if id not in unseen_ids:
		unseen_ids.append(id)
	owner.settlement.house["unseen"] = unseen_ids
	owner.last_deed = {"kind": "house", "of": "improved", "improvement": String(step["name"])}
	owner.pack_changed()
	owner.save_now()
	return Text.t("%s, bought. It's in place the next time you walk in.") % String(step["name"])


## The improvements bought since the hero was last home, shown once as they
## walk into the room each is laid in (Departure._show_new_corners), then
## forgotten (`have_seen`).
func unseen() -> Array:
	return owner.settlement.house.get("unseen", [])


func have_seen(ids: Array) -> void:
	var left := unseen().filter(func(id: String) -> bool: return id not in ids)
	if left.is_empty():
		owner.settlement.house.erase("unseen")
	else:
		owner.settlement.house["unseen"] = left
	owner.mark_dirty()


## What the improvements add to `kind` (PIX-179, PIX-628): each its step's
## whole bonus (Town.improvement_step's `buff`); and the last good meal, house or not.
func home_buff(kind: String) -> float:
	if not owns_house():
		return Cooking.buff(kind, owner)
	var total := 0.0
	for id: String in improvements():
		total += float(Town.improvement_step(id, improved(id)).get("buff", {}).get(kind, 0.0))
	return total + Banquet.buff(kind, owner) + Cooking.buff(kind, owner)


## The weapons the hero owns, best first by damage, each kind once (the
## weapon rack shows them, PIX-628): item ids, `count` at most.
func best_weapons(count: int) -> Array[String]:
	var pieces := (owner.pack.gear + stored_gear()).filter(func(piece: Dictionary) -> bool:
		return String(Catalog.item(String(piece["itemId"])).get("slot", "")) == "weapon")
	pieces.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _hits(a) > _hits(b))
	var out: Array[String] = []
	for piece: Dictionary in pieces:
		var id := String(piece["itemId"])
		if id not in out and out.size() < count:
			out.append(id)
	return out


static func _hits(piece: Dictionary) -> int:
	return int(Catalog.item(String(piece["itemId"])).get("damage", 0)) + int(piece.get("bonus", 0))


## The house's tiles E answers to (house_interact's), which the E cap stands
## over (PIX-689: the trophy shelf had none).
const FIXTURES: Array[String] = ["bed", "barrel", "shelf", "hearth", "counter", "trophy_shelf", "garden", "cauldron"]


## What E does to a home tile (handleHouseInteract): returns {text, panel}.
## Every fixture answers.
func house_interact(_cell: Vector2i, tile: String, until := 0) -> Dictionary:
	if not RoomArt.at_home(owner.world.map_id):
		return {}
	match tile:
		"bed":
			owner.make_whole()
			# Well rested (PIX-179): more XP for the next fights, longer in a better bed.
			var fights := int(Town.rested_terms("fights")) + roundi(home_buff("rested"))
			owner.settlement.house["rested"] = fights
			owner.pack_changed()
			# A night in your own bed (PIX-246), saved as the hero wakes
			# (PIX-302 step 4).
			var night := owner.upkeep.sleep_till(until)
			var meal := _warm_meal() if night else ""
			var stirring := Crowning.lives_in_castle(owner.settlement) and not owner.has_seen(Crowning.CROWNED)
			if stirring:
				owner.mark_seen(Crowning.NIGHT)
			if night:
				Brood.slept(owner.settlement)
			# The first dawn in a house of one's own, somebody has been by before they wake (HomeRolls).
			var rolls := night and until == 0 and int(owner.settlement.house.get("tier", 1)) == 1 and not owner.settlement.house.has("rolls")
			if rolls:
				owner.settlement.house["rolls"] = Gathering.day_of(owner.world.steps)
			owner.save_now(owner.SLEPT)
			var text: String = {
				0: Text.t("You sleep in your own bed till dawn."), 360: Text.t("You sleep in your own bed till noon."),
				720: Text.t("You sleep in your own bed till evening."), 960: Text.t("You sleep in your own bed till nightfall."),
			}[until] + " " + (Text.t("Something smells of warm bread.") if rolls else Text.t("Fully restored, and well rested: +%d%% XP for your next %d fights.") % [
				roundi(float(Town.rested_terms("xp")) * 100), fights])
			if meal != "":
				text += " " + Text.t("A warm %s waits on the hearth, for the road.") % Catalog.item_name(meal)
			if stirring:
				text += " " + Text.t("There are voices outside. A lot of them, for this hour.")
			# The egg is before the hall's fire, and the bed two walls away.
			if Brood.ripe(owner.settlement):
				text += " " + Text.t("Somebody is knocking, in the hall. Somebody small.")
			return {"text": text, "slept": true}
		"barrel":
			return {"panel": "storage"}
		"shelf":
			var cost := Town.workbench_cost()
			if owner.settlement.house.get("workbench", false):
				return {"panel": "workbench"}
			if owner.pack.gold >= cost:
				owner.pack.gold -= cost
				owner.settlement.house["workbench"] = true
				owner.pack_changed()
				return {"text": Text.t("A workbench and a small cauldron, fitted to the shelf. Craft at home, forever.")}
			return {"text": Text.t("A proper workbench would fit this shelf. Tools and parts cost %d gold.") % cost}
		"hearth":
			if owner.world.map_id in RoomArt.WINGS:
				return {"text": [
					Text.t("A hearth to roast an ox in. So far, one egg."),
					Text.t("The pot has been on since this morning. It will be soup when it decides to."),
					Text.t("The joint goes round, the bread comes up. Neither of them needs you."),
				][mini(improved("hearth"), 2)]}
			return {"text": (
				Text.t("The hearth roars beside your workbench. Home industry.") if owner.settlement.house.get("workbench", false)
				else Text.t("The hearth crackles, warm and idle. A workbench would fit by the shelf...")
			)}
		"counter":
			if owner.world.map_id in RoomArt.WINGS:
				# The plate kept from a banquet the hero never came to.
				var kept := Banquet.take_plate(owner)
				return {"text": kept if kept != "" else Text.t("Flour from one end to the other. The dough is resting. Somebody should.")}
			return {"text": Text.t("Your joiner's bench. Every tool on its hook, every job for tomorrow.")}
		"trophy_shelf":
			return {"panel": "trophies"}
		"garden":
			return {"text": Text.t("The garden drinks your victories: %d/%d until the next harvest.") % [
				owner.settlement.house.get("gardenWins", 0), Town.garden_wins_per_yield(),
			]}
		"cauldron":
			return {"panel": "nook"}
	return {}


## A warm meal at dawn (PIX-628): the hearth's kitchen leaves its `meal` in
## the pack of a hero waking at home without one, so a night's sleep is no
## stew to sell; its id, else "".
func _warm_meal() -> String:
	var meal := String(Town.improvement_step("hearth", improved("hearth")).get("meal", ""))
	if meal == "" or int(owner.pack.items.get(meal, 0)) > 0:
		return ""
	owner.pack.add_item(meal)
	owner.pack_changed()
	return meal
