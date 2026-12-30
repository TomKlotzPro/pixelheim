class_name HomeTab
extends CounterTab
## areas: trade
## Odo's for the hero's own house: the bigger one's deed
## (BUY_HOUSE_UPGRADE), then each improvement's next step, those a bigger
## house must hold saying which, those whole at the end.


func offered() -> bool:
	return counter.shop_id == "odo" and GameState.household.owns_house()


func verb() -> String:
	return Text.t("buy")


func look() -> Array[String]:
	return ["craft", "home_hearth"]


func job() -> String:
	return ""


func bench() -> String:
	return ""


func rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var house := GameState.household
	var gold := GameState.pack.gold
	var bigger := Town.next_house_tier(house.owns_house(), int(GameState.settlement.house.get("tier", 1)))
	if not bigger.is_empty():
		var kept := house.deed_refusal()
		out.append({
			"key": "house",
			"label": Text.t("Deed: %s") % bigger["name"], "icon": "deed", "cost": int(bigger["cost"]),
			"tag": Text.t("for the boss") if kept != "" else "",
			"detail": String(bigger.get("offer", Text.t("A bigger house: its new rooms wait the next time you walk in, your improvements in them."))),
			"verb": Text.t("Sign the deed"), "enabled": kept == "" and gold >= int(bigger["cost"]),
			"why_of": func() -> String: return kept if kept != "" else Text.t("Not enough gold."),
			"action": func() -> void:
				var text := house.buy_house_upgrade()
				counter.status.text = text if text != "" else "Not enough gold.",
		})
	var whole: Array[Dictionary] = []
	for entry: Dictionary in Town.improvements():
		var id: String = entry["id"]
		var step := house.next_step(id)
		if step.is_empty():
			whole.append({
				"key": "home:" + id, "label": String(Town.improvement_step(id, house.improved(id))["name"]),
				"icon": "home_" + id, "price": Text.t("done"), "detail": _describe(entry), "verb": verb(),
				"enabled": false, "why_of": house.refusal.bind(id),
			})
			continue
		var short := house.refusal(id) != ""
		out.append({
			"key": "home:" + id, "label": String(step["name"]), "icon": "home_" + id, "cost": int(step["cost"]),
			"tag": Text.t("%s first") % Town.house_tier_name(int(step["tier"])) if short else "",
			"detail": _describe(entry), "verb": verb(),
			"enabled": not short and gold >= int(step["cost"]),
			"why_of": func() -> String:
				var why := house.refusal(id)
				return why if why != "" else Text.t("Not enough gold."),
			"action": func() -> void:
				var text := house.buy_improvement(id)
				Sound.play("buy" if text != "" else "ui_deny")
				counter.status.text = text if text != "" else "Not enough gold.",
		})
	out.append_array(whole)
	return out


func card(row: Dictionary, item: Dictionary, piece: Dictionary) -> Dictionary:
	var out := super(row, item, piece)
	out["words"].append(row["detail"])
	return out


## An improvement in full: its step and name, the house it needs, what it
## changes in the house and what it gives; once whole, the last step's.
static func _describe(entry: Dictionary) -> String:
	var id: String = entry["id"]
	var step := GameState.household.next_step(id)
	var whole := step.is_empty()
	if whole:
		step = Town.improvement_step(id, GameState.household.improved(id))
	var lines: Array[String] = [
		Text.t("%s, step %d of %d") % [String(entry["name"]), int(step["step"]), entry["steps"].size()],
		Text.t("House: %s or bigger") % Town.house_tier_name(int(step["tier"])),
		Text.t("In the house: %s") % _lowered(String(step["changes"])),
		Text.t("Gives: %s") % _lowered(String(step["gives"])),
	]
	if whole:
		lines.append(Text.t("Done: there's nothing more to add there."))
	return "\n\n".join(lines)


## A sentence carried on after a label's colon: its first letter small.
static func _lowered(sentence: String) -> String:
	return sentence.left(1).to_lower() + sentence.substr(1)
