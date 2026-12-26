class_name SalvageTab
extends CounterTab
## areas: trade
## Hilda breaks a piece down: half of what it's made of back, and no gold.


func offered() -> bool:
	return Economy.shop(counter.shop_id).get("forge", false)


func verb() -> String:
	return Text.t("salvage")


func look() -> Array[String]:
	return ["craft", "old_steel"]


func nothing() -> String:
	return "Nothing to break down. Worn gear stays on your back."


func in_gold() -> bool:
	return false


func rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for instance in GameState.pack.gear:
		var uid: String = instance["uid"]
		if GameState.pack.is_equipped(uid):
			continue
		var back := Economy.salvage_yield(instance)
		var parts: Array[String] = []
		for item_id: String in back:
			parts.append(Text.count(int(back[item_id]), Catalog.item_name(item_id)))
		out.append({
			"key": uid,
			"label": gear_label(instance), "icon": instance["itemId"], "note": ", ".join(parts), "verb": verb(), "enabled": true,
			"action": func() -> void: counter.status.text = GameState.trade.salvage_gear(uid),
		})
	return out


func card(row: Dictionary, item: Dictionary, piece: Dictionary) -> Dictionary:
	var out := super(row, item, piece)
	out["line"] = row["note"]
	return out


func makes(row: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var back := Economy.salvage_yield(piece_of(row))
	for item_id: String in back:
		out.append({"icon": item_id, "label": Catalog.item_name(item_id), "words": "\u00d7%d" % int(back[item_id])})
	return out
