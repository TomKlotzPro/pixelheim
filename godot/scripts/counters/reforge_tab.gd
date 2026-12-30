class_name ReforgeTab
extends CounterTab
## areas: trade
## Hilda rolls a piece's rarity and affixes again, for a smith good enough.


func offered() -> bool:
	return Economy.shop(counter.shop_id).get("forge", false) and int(GameState.hero.jobs["smithing"]["level"]) >= int(Economy.forge_rules("reforge")["smithing"])


func verb() -> String:
	return Text.t("reforge")


func look() -> Array[String]:
	return ["apparel", "iron_armor"]


func nothing() -> String:
	return "Bring me steel to work with."


func rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for instance in GameState.pack.gear:
		# Nothing was rolled on one of a kind.
		if Catalog.is_unique(instance["itemId"]):
			continue
		var uid: String = instance["uid"]
		var cost := Economy.reforge_cost(instance)
		out.append({
			"key": uid,
			"label": gear_label(instance), "tag": worn_tag(uid), "icon": instance["itemId"],
			"cost": cost, "verb": verb(), "enabled": GameState.pack.gold >= cost,
			"action": func() -> void:
				var line := GameState.trade.reforge_gear(uid)
				counter.status.text = line if line != "" else "Not enough gold.",
		})
	return out


func makes(row: Dictionary) -> Array[Dictionary]:
	return [{"icon": row["icon"], "label": Catalog.item_name(row["icon"]), "words": "?"}]
