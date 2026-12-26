class_name HomeScreen
extends LedgerScreen
## areas: rooms +town_house*
## The house's fixtures, one screen per `mode` (HouseStorage, Trophies, Nook
## and the pack's Craft in the web game): the storage barrel, the fitted
## workbench (both trades), the trophy shelf and the manor's alchemy nook.

## "storage" | "workbench" | "trophies" | "nook"
var mode := "storage"


func _title() -> String:
	return {
		"storage": "Storage barrel", "workbench": "Workbench", "trophies": "Trophy shelf", "nook": "Alchemy nook",
	}[mode]


func _intro() -> String:
	return {
		"storage": "What the house keeps, safe and weightless.",
		"workbench": "Both trades, at home: forge and brew without walking to town.",
		"trophies": "Shelve a trophy to show it off; take it back down any time.",
		"nook": "Two of a brew distill into one better one.",
	}[mode]


func _view() -> String:
	return mode


## The trophies on the shelf, on the view's.
func _show_view() -> void:
	super()
	if mode != "trophies":
		return
	var places: Array = Book.doc("ledger/ledger")["pieces"]["trophies"]["places"]
	var shown := GameState.household.trophies()
	for index in mini(shown.size(), places.size()):
		var picture := icon_of(shown[index])
		if picture != null:
			var foot := Vector2(marks["view"][0], marks["view"][1]) + Vector2(places[index][0], places[index][1])
			sheet("view").add_child(Book.drawn(picture, foot - Vector2(picture.get_size().x / 2.0, picture.get_size().y).floor()))


func _info() -> String:
	var house := GameState.settlement.house
	match mode:
		"storage":
			var stored: Dictionary = house["storage"]
			return Text.t("Stored:\n") + ("\n".join(stored.keys().map(func(id: String) -> String: return Text.count(int(stored[id]), Catalog.item_name(id)))) if not stored.is_empty() else Text.t("Nothing yet."))
		"trophies":
			var lines: Array[String] = [Text.t("On the shelf:")]
			for id: String in GameState.household.trophies():
				lines.append(Text.t("%s: %s") % [Catalog.item_name(id), Town.trophy_buffs()[id]["label"]])
			if GameState.household.trophies().is_empty():
				lines.append(Text.t("Nothing yet. Trophies come from the toughest foes."))
			return "\n".join(lines)
		"workbench":
			# The chosen recipe's card, as the counter's Craft tab says it
			# (PIX-630: whatever the row, it said only the two trades).
			if not resting and selected < rows.size() and rows[selected].has("recipe"):
				return Layout.hanging(info, ShopScreen.describe_recipe(rows[selected]["recipe"]))
			return Text.t("Smithing %d, Alchemy %d") % [GameState.hero.jobs["smithing"]["level"], GameState.hero.jobs["alchemy"]["level"]]
		"nook":
			# A page beside the list, as every fixture has (PIX-639: the
			# list stood alone, the left half empty): the brews in the pack.
			var lines: Array[String] = [Text.t("In your pack:")]
			for combine: Dictionary in Town.nook_combines():
				for id: String in [combine["from"], combine["to"]]:
					# Counted as everywhere else (PIX-689: « x0 » here, « 2 × » in its message).
					var line := Text.count(int(GameState.pack.items.get(id, 0)), Catalog.item_name(id))
					if line not in lines:
						lines.append(line)
			return "\n".join(lines)
	return ""


func _rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var pack := GameState.pack
	match mode:
		"storage":
			for id: String in pack.items.keys():
				out.append(_row_for(id, Text.t("store"), Text.t("Store %s") % Catalog.item_name(id), "×%d" % pack.items[id], true,
					func() -> String: return "Stored." if GameState.household.store_item(id) else ""))
			for id: String in GameState.settlement.house["storage"].keys():
				out.append(_row_for(id, Text.t("take out"), Text.t("Take %s") % Catalog.item_name(id), "×%d" % GameState.settlement.house["storage"][id], true,
					func() -> String: return "Taken." if GameState.household.take_item(id) else ""))
		"workbench":
			# By trade and level, a twin tagged with what it is made from,
			# and a refusal saying what is missing, as at the counter (PIX-630).
			var entries := Economy.recipes_in_order()
			for entry: Dictionary in entries:
				var recipe_id: String = entry["id"]
				var row := _row_for(
					entry["itemId"], Text.t("craft it"), Text.t("Craft %s") % Catalog.item_name(entry["itemId"]),
					"%s %d" % [Economy.job_name(entry["job"]["id"]), entry["job"]["level"]],
					Economy.can_craft(entry, pack.items, GameState.hero.jobs),
					func() -> String:
						# Not with what a taken delivery needs, unless asked twice (PIX-206).
						var ask := GameState.questing.ask_before_dip("craft:" + recipe_id, entry["needs"])
						if ask != "":
							return ask
						var result := GameState.trade.craft(recipe_id)
						return ShopScreen.made_line(result, entry) if result["made"] else "",
					Economy.craft_refusal(entry, pack.items, GameState.hero.jobs),
				)
				row["recipe"] = entry
				row["tag"] = Economy.twin_tag(entry, entries)
				row["line"] = "%s   %s" % [row["note"], row["tag"]]
				row["note"] = ""
				row["cost"] = {"items": entry["needs"]}
				out.append(row)
		"trophies":
			for id: String in Town.trophy_buffs():
				if id in GameState.household.trophies():
					out.append(_row_for(id, Text.t("take down"), Text.t("Take down %s") % Catalog.item_name(id), "", true,
						func() -> String: return "Back in the pack." if GameState.household.take_trophy(id) else ""))
				elif pack.items.get(id, 0) > 0:
					out.append(_row_for(id, Text.t("display"), Text.t("Display %s") % Catalog.item_name(id), Town.trophy_buffs()[id]["label"], true,
						func() -> String: return "On the shelf." if GameState.household.display_trophy(id) else ""))
		"nook":
			for combine: Dictionary in Town.nook_combines():
				var from: String = combine["from"]
				out.append(_row_for(
					combine["to"], Text.t("distil"), Text.t("%s into %s") % [Text.count(2, Catalog.item_name(from)), Catalog.item_name(combine["to"])],
					Text.t("have %d") % pack.items.get(from, 0), pack.items.get(from, 0) >= 2,
					func() -> String: return GameState.household.combine_potions(from), "It takes two.",
				))
	if out.is_empty():
		out.append(_row_for("", "", "Nothing to do here yet.", "", false, func() -> String: return "", "Nothing to do here yet."))
	return out


## A trophy shelved or taken down hangs on the wall at once (PIX-672), the
## room behind the screen.
func _act() -> void:
	super()
	if mode == "trophies":
		for wall: Node in get_tree().get_nodes_in_group(RoomsLayer.TROPHY_WALL):
			RoomsLayer.hang_trophies(wall as Node2D)


## A row for `item_id`: what E does to it is its `verb`, its card the thing's
## own.
func _row_for(item_id: String, verb: String, label: String, note: String, enabled: bool, action: Callable, why := "Not possible right now.") -> Dictionary:
	var item := Catalog.item(item_id)
	return {
		"icon": icon_of(item_id), "name": item.get("name", label), "kind": String(item.get("category", "misc")), "words": String(item.get("description", "")),
		"label": label, "note": note, "enabled": enabled, "action": action, "why": why, "verb": verb,
	}
