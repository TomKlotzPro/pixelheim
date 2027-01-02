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
		if GameState.pack.is_equipped(uid) or Catalog.is_unique(instance["itemId"]):
			continue
		var back := Economy.salvage_yield(instance)
		var parts: Array[String] = []
		for item_id: String in back:
			parts.append(Text.count(int(back[item_id]), Catalog.item_name(item_id)))
		out.append({
			"key": uid,
			"label": gear_label(instance), "icon": instance["itemId"], "note": ", ".join(parts), "verb": verb(), "enabled": true,
			"action": _break_down.bind(instance),
		})
	return out


## A piece broken down is gone for good: it asks first, but for junk, and
## leaves nothing chosen, so the next E only chooses (E, E broke two).
func _break_down(instance: Dictionary) -> void:
	var question := Text.t("Break %s down for good? Do it again to go ahead.") % InventoryState.gear_name(instance)
	if counter.status.text != question and not GameState.trade.junk_piece(instance):
		counter.status.text = question
		return
	counter.status.text = GameState.trade.salvage_gear(instance["uid"])
	counter.resting = true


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
