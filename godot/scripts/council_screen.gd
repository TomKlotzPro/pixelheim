class_name CouncilScreen
extends LedgerScreen
## areas: town rooms +town_house*
## The council table in the castle's hall, for whoever wears the crown: the
## guard to sign for (Guard), who each is and the post they take.


func _title() -> String:
	return "The council table"


func _intro() -> String:
	return "Sign, and they start today."


func _view() -> String:
	return "hall_4"


func _verb() -> String:
	return "" if resting or rows[selected].get("done", false) else Text.t("sign")


func _info() -> String:
	var serving := Guard.serving(GameState.progression.story_seen)
	var lines: Array[String] = [Text.t("Your guard: %d of %d serving.") % [serving.size(), Town.guard()["hires"].size()]]
	if serving.is_empty():
		lines.append(Text.t("Two suits of armour stand by the throne. There's nobody in them."))
	else:
		lines.append(Text.t("Each morning the captain tells you what the night's round found: %s for each of them, and whatever else was lying about.") % Text.coins(int(Town.guard()["each"])))
	return "\n".join(lines)


func _card(row: Dictionary) -> Dictionary:
	var hire := Guard.one(String(row.get("hire", "")))
	return super(row).merged({"words": hire["words"], "line": hire["post"], "numbers": [], "spare": true}, true) if not hire.is_empty() else super(row)


func _rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for hire: Dictionary in Town.guard()["hires"]:
		var id: String = hire["id"]
		var serves := GameState.has_seen(Guard.key(id))
		var blocker := Guard.blocker(hire, GameState)
		out.append({
			"hire": id, "label": hire["name"], "note": Text.t("SERVING") if serves else "", "done": serves, "cost": {"gold": hire["cost"]},
			"enabled": blocker == "", "why": blocker,
			"action": func() -> String:
				var line := Guard.sign_on(id, GameState)
				if line != "":
					Sound.play("fund")
				return line,
		})
	return out
