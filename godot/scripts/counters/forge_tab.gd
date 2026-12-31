class_name ForgeTab
extends CounterTab
## areas: trade
## Hilda tempers a piece, +1 for gold up to what the hero's Smithing takes;
## past that, a masterwork's gem a step.


func offered() -> bool:
	return Economy.shop(counter.shop_id).get("forge", false)


func verb() -> String:
	return Text.t("forge")


func look() -> Array[String]:
	return ["weapons", "war_hammer"]


func nothing() -> String:
	return "Bring me steel to work with."


func rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var trade := GameState.trade
	var smithing: int = GameState.hero.jobs["smithing"]["level"]
	for instance in GameState.pack.gear:
		var uid: String = instance["uid"]
		var past: bool = instance["bonus"] >= Economy.forge_cap_for(smithing)
		var maxed: bool = past and not Economy.masterwork_open(smithing, instance["bonus"])
		var cost := trade.forge_price(instance, smithing, past)
		var row := {
			"key": uid,
			"label": gear_label(instance), "tag": worn_tag(uid), "icon": instance["itemId"], "verb": Text.t("Temper +1"),
			"enabled": not maxed and GameState.pack.gold >= cost,
			"action": func() -> void: _temper(uid),
		}
		if maxed:
			row["price"] = Text.t("max")
			# Why E does nothing.
			var top := int(instance["bonus"]) >= Economy.masterwork_max()
			var said := Text.t("It has had its last temper: +%d is as far as any piece goes.") if top \
					else Text.t("It has had every temper Hilda can give it: +%d. More Smithing takes it further.")
			row["why_of"] = func() -> String: return said % int(instance["bonus"])
		else:
			row["cost"] = cost
			if cost == 0:
				# Her first work on a piece, since the last ingot (Keepsakes).
				row["price"] = Text.t("free")
			row["note"] = Text.t("+ gem") if past else ""
		out.append(row)
	return out


## Her hammer on it: it rings clear over the blue fire.
func _temper(uid: String) -> void:
	var done := GameState.trade.upgrade_gear(uid)
	_after(done, "Hilda tempers it: +1.", "Not enough gold, or it can take no more.")
	if done and Keepsakes.is_home(GameState, Keepsakes.INGOT):
		Sound.play("forge_ring")


## The numbers a tempering raises, each before and after.
func card(row: Dictionary, item: Dictionary, piece: Dictionary) -> Dictionary:
	var out := super(row, item, piece)
	if row.has("cost"):
		for key: String in ["damage", "armor"]:
			if item.has(key):
				var now := int(item[key]) + int(piece["bonus"]) + int(piece.get("deepBonus", 0))
				out["numbers"].append({"label": GoodsPage.number_name(key), "now": str(now), "then": str(now + 1), "better": true})
	return out


func takes(row: Dictionary) -> Array[Dictionary]:
	var out := super(row)
	if row.get("note", "") != "":
		out.append(gem_taken("masterwork"))
	return out


func makes(row: Dictionary) -> Array[Dictionary]:
	if not row.has("cost"):
		return []
	var after := piece_of(row).duplicate()
	after["bonus"] = int(after["bonus"]) + 1
	return [{"icon": after["itemId"], "label": gear_label(after)}]
