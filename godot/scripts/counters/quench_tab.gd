class_name QuenchTab
extends CounterTab
## areas: trade
## Hilda quenches a piece from the deep: gold and a gem for +1 to its
## strongest stat, the Vault's gold sink.


func offered() -> bool:
	return Economy.shop(counter.shop_id).get("forge", false) and GameState.pack.gear.any(_from_the_deep)


static func _from_the_deep(piece: Dictionary) -> bool:
	return int(piece.get("deep", 0)) > 0


func verb() -> String:
	return Text.t("quench")


func look() -> Array[String]:
	return ["potions", "potion_mp"]


func rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var gem := String(Economy.forge_rules("quench")["gem"])
	for instance in GameState.pack.gear.filter(_from_the_deep):
		var uid: String = instance["uid"]
		var cost := Economy.quench_cost(instance)
		out.append({
			"key": uid,
			"label": gear_label(instance), "tag": worn_tag(uid), "icon": instance["itemId"],
			"cost": cost, "note": Text.t("+ gem"), "verb": verb(),
			"enabled": GameState.pack.gold >= cost and int(GameState.pack.items.get(gem, 0)) > 0,
			"action": func() -> void:
				var line := GameState.trade.quench_gear(uid)
				if line != "":
					Sound.play("quench")
				counter.status.text = line if line != "" else Text.t("That takes %dg and a gem.") % cost,
		})
	return out


func card(row: Dictionary, item: Dictionary, piece: Dictionary) -> Dictionary:
	var out := super(row, item, piece)
	out["words"].append(Text.t("Quenching adds +1 %s, for gold and a gem; each time costs half again.") % _stat(piece))
	return out


func takes(row: Dictionary) -> Array[Dictionary]:
	var out := super(row)
	out.append(gem_taken("quench"))
	return out


func makes(row: Dictionary) -> Array[Dictionary]:
	return [{"icon": row["icon"], "label": "+1 " + _stat(piece_of(row))}]


static func _stat(piece: Dictionary) -> String:
	return Text.t(Skills.ABBR[Economy.quench_stat(piece)])
