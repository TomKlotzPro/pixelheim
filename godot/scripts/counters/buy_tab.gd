class_name BuyTab
extends CounterTab
## areas: trade
## What the keeper sells, on the shelves: this visit's sales first, at what
## they fetched, then the shop's goods, then the business itself.


func verb() -> String:
	return Text.t("buy")


func look() -> Array[String]:
	return ["food", "gold_pile"]


func rows() -> Array[Dictionary]:
	var out := _sold_here()
	out.append_array(_goods())
	# After the goods, so the counter opens on something to buy, not a deed
	# few can pay yet.
	out.append_array(_deed())
	return out


func _sold_here() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var trade := GameState.trade
	for index in trade.sold_here.size():
		var entry: Dictionary = trade.sold_here[index]
		var piece: Dictionary = entry.get("piece", {})
		var name: String = gear_label(piece) if not piece.is_empty() else Catalog.item_name(entry["item_id"])
		var cost := int(entry["each"]) * int(entry["count"])
		out.append({
			"key": "sold:" + str(piece.get("uid", entry["item_id"])) + ":" + str(int(entry["each"])),
			"label": name, "count": int(entry["count"]), "cost": cost, "icon": entry["item_id"], "item_id": entry["item_id"],
			"piece": piece, "tag": Text.t("sold"), "verb": Text.t("Buy back"), "enabled": GameState.pack.gold >= cost,
			"action": func() -> void: _after(trade.buy_back(index), Text.t("Bought back %s.") % name, "Not enough gold."),
		})
	return out


func _goods() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var trade := GameState.trade
	var shop_id := counter.shop_id
	var picked_here := trade.owned_shop_map(shop_id) != ""
	var stock: Array = Economy.shop_stock(shop_id, trade.stock_stage(), GameState.town_tier())
	for item_id: Variant in trade.shop_wares(shop_id):
		var price := trade.price_of(item_id)
		# What only Pixelheim sells, since the age that brought it.
		var signature: bool = Catalog.item(item_id).get("signature", false)
		var words := String(Catalog.item(item_id).get("description", ""))
		if signature:
			# Whole sentences, so each language can say the place its own way.
			var since: String = Text.t("\nThe shop's own, since Pixelheim became a %s.") if shop_id == "odo" else (
				Text.t("\nThe forge's own, since Pixelheim became a %s.") if shop_id == "smith" else Text.t("\nThe workshop's own, since Pixelheim became a %s."))
			words += since % String(Town.tier(Economy.age_of(shop_id, item_id))["name"]).to_lower()
		var bought := trade.waiting(item_id)
		if not bought.is_empty():
			out.append(_put_on(bought, words))
			continue
		out.append({
			"key": "ware:" + str(item_id),
			"label": Catalog.item_name(item_id), "cost": price, "icon": item_id, "item_id": item_id,
			# What the card measures and draws: the piece as the shop sells it.
			"piece": {"itemId": item_id, "rarity": "common", "bonus": 0} if Catalog.item(item_id).has("slot") else {},
			"tag": "Pixelheim's own" if signature else ("Owner's pick" if picked_here and item_id not in stock else ""),
			"words": words, "verb": verb(), "enabled": GameState.pack.gold >= price and Wants.room(item_id, GameState) > 0,
			"action": _buy.bind(item_id),
			"why_of": func() -> String: return Text.t("No more of those will fit: %d is a load.") % Wants.fits(GameState) if Wants.room(item_id, GameState) <= 0 else "",
		})
	return out


## Bought; a second of the same gear, or a piece worse than what's worn, only
## when E is pressed again (two swords went to a mage who was reading).
func _buy(item_id: String) -> void:
	var question := ""
	if Catalog.item(item_id).has("slot"):
		if (GameState.pack.gear + GameState.household.all_gear()).any(func(kept: Dictionary) -> bool: return kept["itemId"] == item_id):
			question = Text.t("You have one of those already. Do it again to buy another.")
		elif GameState.trade.verdict({"itemId": item_id, "uid": "", "rarity": "common", "bonus": 0}) == "worse":
			question = Text.t("What you wear serves you better. Do it again to buy this one anyway.")
	if question != "" and counter.status.text != question:
		counter.status.text = question
		Sound.play("ui_deny")
		return
	_after(GameState.trade.buy_item(item_id), Text.t("Bought %s.") % Catalog.item_name(item_id), "Not enough gold.")


## A good whose twin waits in the pack, better than what's worn: E puts it on
## before it buys another. A newcomer's first hat was paid for and never worn.
func _put_on(bought: Dictionary, words: String) -> Dictionary:
	return {
		"key": "ware:" + String(bought["itemId"]),
		"label": gear_label(bought), "price": Text.t("yours"), "icon": bought["itemId"], "item_id": bought["itemId"],
		"piece": bought, "words": words, "verb": Text.t("put it on"), "enabled": true,
		"action": func() -> void:
			GameState.upkeep.equip(bought["uid"])
			counter.status.text = Text.t("You put on %s.") % InventoryState.gear_name(bought)
			Sound.play("equip"),
	}


## The business's deed (BUY_PROPERTY): what it pays a day, and that the till here
## keeps it. Nobody had told a hero who had just paid for one when its gold would come.
func _deed() -> Array[Dictionary]:
	var map_id := GameState.world.map_id
	var deed: Dictionary = Town.deeds().get(map_id, {})
	if deed.is_empty():
		return []
	var owned := map_id in GameState.settlement.properties
	var daily := Town.daily_rent(map_id, owned and map_id in GameState.holdings.investments()["expansions"], GameState.town_tier())
	var row := {
		"key": "deed:" + map_id,
		"label": Text.t("Deed: %s") % deed["name"], "icon": "deed",
		# The card's title names the business already.
		"words": (Text.t("Own this business: %d gold a day, kept in its till until you open the shop. And you pay a tenth less here.") if not owned
			else Text.t("It's yours: %d gold a day, and Prudence brings it every morning. You pay a tenth less here.") if Takings.on(GameState)
			else Text.t("It's yours: %d gold a day, kept in its till until you open the shop. You pay a tenth less here.")) % daily,
		"verb": "" if owned else Text.t("Buy the deed"), "enabled": not owned and GameState.pack.gold >= int(deed["cost"]),
		"action": func() -> void: _after(GameState.holdings.buy_property(map_id), String(deed["sold"]) % daily, "Not enough gold."),
	}
	if owned:
		row["price"] = Text.t("owned")
	else:
		row["cost"] = int(deed["cost"])
	return [row]


func piece_of(row: Dictionary) -> Dictionary:
	return row.get("piece", {})


## Its tag, and a piece's numbers against what's worn in its place.
func card(row: Dictionary, item: Dictionary, piece: Dictionary) -> Dictionary:
	var line := Text.t(String(row.get("tag", "")))
	var numbers: Array[Dictionary] = []
	if piece.is_empty():
		line = joined(line, InventoryScreen.stat_line(item, 0))
		if Wants.is_bulky(row.get("item_id", "")):
			var room := Wants.room(row["item_id"], GameState)
			line = Text.t("You can carry %d more") % room if room > 0 else Text.t("That's all of these you can carry")
	else:
		var worn := GameState.trade.worn_against(row["item_id"])
		line = joined(line, worn_line(worn))
		var held := GameState.pack.gear.filter(func(kept: Dictionary) -> bool: return kept["itemId"] == row["item_id"] and kept["uid"] != worn.get("uid", "")).size()
		if held > 0:
			line = joined(line, Text.t("In your pack: %d") % held)
		numbers = GoodsPage.changes(piece, worn, true)
	return {"line": line, "numbers": numbers, "words": PackedStringArray([String(row.get("words", item.get("description", "")))])}
