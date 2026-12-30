class_name CouncilScreen
extends LedgerScreen
## areas: town rooms +town_house*
## The council table in the castle's hall, for whoever wears the crown: the
## promises still owed to the places of the realm (Realm), the guard to sign
## for (Guard), who each is and the post they take, the great works to order
## (Royal), and once there is a country its flag (Country).


func _title() -> String:
	return "The council table"


func _intro() -> String:
	return "Sign, and it starts today."


func _view() -> String:
	return "hall_4"


func _verb() -> String:
	return "" if resting or rows[selected].get("done", false) else String(rows[selected].get("verb", Text.t("sign")))


func _info() -> String:
	var serving := Guard.serving(GameState.progression.story_seen)
	var lines: Array[String] = [Text.t("Your guard: %d of %d serving.") % [serving.size(), Town.guard()["hires"].size()]]
	if serving.is_empty():
		lines.append(Text.t("Two suits of armour stand by the throne. There's nobody in them."))
	else:
		lines.append(Text.t("Each morning the captain tells you what the night's round found: %s for every name signed here, and whatever else was lying about.") % Text.coins(Guard.each(GameState)))
	var works: Array = Town.royal()["works"]
	lines.append(Text.t("Great works: %d of %d done.") % [works.filter(func(work: Dictionary) -> bool: return Royal.stands(work["id"], GameState.settlement)).size(), works.size()])
	return "\n".join(lines)


func _card(row: Dictionary) -> Dictionary:
	var hire := Guard.one(String(row.get("hire", "")))
	if hire.is_empty():
		return super(row)
	return super(row).merged({"words": hire["words"], "line": hire["post"], "face": _face(sprite_of(hire))}, true)


static func sprite_of(hire: Dictionary) -> String:
	var who := Npcs.by_id(String(hire["who"][0]), [])
	return String((who.get("hired", {"as": who})["as"] as Dictionary)["sprite"])


## Their portrait, cut to a stamp's window.
static func _face(sprite: String) -> Texture2D:
	var cut := AtlasTexture.new()
	cut.atlas = Faces.of(sprite)
	cut.region = Rect2(7, 8, 50, 56)
	return cut


## Their head as the village sees it, for their row: the tallest of them is
## 33 pixels, and what is drawn higher is a spear.
static func _head(sprite: String) -> Texture2D:
	var frames := Figures.still(Figures.villager(sprite))
	var whole := frames.get_frame_texture(Figures.pick(frames, "idle", "down"), 0) as AtlasTexture
	var drawn := Rect2(Ink.used(whole))
	var cut := AtlasTexture.new()
	cut.atlas = whole.atlas
	cut.region = Rect2(whole.region.position + Vector2(whole.region.size.x / 2.0 - 8.0, maxf(drawn.end.y - 33.0, drawn.position.y)), Vector2(16, 16))
	return cut


func _rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for place: Dictionary in Realm.joined(GameState.settlement).filter(func(entry: Dictionary) -> bool: return Realm.owed(entry["id"], GameState.settlement)):
		var asked: Dictionary = place["promise"]
		out.append({
			"verb": Text.t("keep it"), "picture": picture_of(asked["piece"]["art"]), "label": Text.t("Your word to %s") % Text.mid(place["name"]),
			"cost": {"gold": asked["cost"]}, "enabled": GameState.pack.gold >= int(asked["cost"]), "why": Text.t("Not enough gold."), "line": asked["where"], "words": asked["words"],
			"action": func() -> String:
				Sound.play("fund")
				# Its row goes with it: the next one waits to be chosen.
				resting = true
				return Realm.keep(place["id"], GameState),
		})
	for hire: Dictionary in Town.guard()["hires"]:
		var id: String = hire["id"]
		var serves := GameState.has_seen(Guard.key(id))
		var blocker := Guard.blocker(hire, GameState)
		out.append({
			"hire": id, "icon": _head(sprite_of(hire)), "label": hire["name"], "note": Text.t("SERVING") if serves else "", "done": serves, "cost": {"gold": hire["cost"]},
			"enabled": blocker == "", "why": blocker,
			"action": func() -> String:
				var line := Guard.sign_on(id, GameState)
				if line != "":
					Sound.play("fund")
				return line,
		})
	for work: Dictionary in Town.royal()["works"]:
		var id: String = work["id"]
		var stands := Royal.stands(id, GameState.settlement)
		var blocker := Royal.blocker(work, GameState)
		out.append({
			"work": id, "picture": picture_of(id), "label": work["name"], "note": Text.t("DONE") if stands else "", "done": stands,
			"cost": {"gold": work["cost"]}, "enabled": blocker == "", "why": blocker, "line": work["where"], "words": work["words"],
			"action": func() -> String:
				var line := Royal.order(id, GameState)
				if line != "":
					Sound.play("fund")
				return line,
		})
	if not Realm.country(GameState.settlement).is_empty():
		var flag: Dictionary = Realm.birth()["row"]
		out.append({"icon": _cloth(), "label": flag["name"], "note": "", "verb": Text.t("change"), "enabled": true, "line": flag["where"], "words": flag["words"], "action": _change_flag})
	return out


## The middle of the flag's cloth, for its row.
static func _cloth() -> Texture2D:
	var whole := WorldArt.texture("things", "standard_crown")
	var cut := AtlasTexture.new()
	cut.atlas = whole.atlas
	cut.region = Rect2(whole.region.position + Vector2(4, 13), Vector2(16, 16))
	return cut


## The table left for the standard beside it, and its two questions.
func _change_flag() -> String:
	var world := get_parent() as World
	close()
	world.stage.change_flag()
	return ""
