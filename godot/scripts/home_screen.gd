class_name HomeScreen
extends LedgerScreen
## areas: rooms +town_house*
## The house's fixtures, one screen per `mode` (HouseStorage, Trophies, Nook
## and the pack's Craft in the web game): the storage barrel, the fitted
## workbench (both trades), the trophy shelf and the manor's alchemy nook. An
## armour stand has a page of its own (StandScreen).

## "storage" | "workbench" | "trophies" | "nook"
var mode := "storage"


## The barrel's drawers, the pack's own tabs but for what never goes in one.
static func drawers() -> Array:
	return InventoryScreen.TABS.filter(func(one: Array) -> bool: return one[0] not in ["quest", "craft"])


## The category the open drawer holds, "" for the first, which has them all.
func _drawer() -> String:
	return "" if tab == 0 else drawers()[tab][0]


## The barrel's tabs stand where a counter's do, and its heading goes under
## them, clear of the open one's tails.
func _lay() -> void:
	if mode == "storage":
		marks["tabs"] = Book.doc("shop")["marks"]["tabs"]
		marks["head"] = (marks["head"] as Dictionary).merged({"box": [marks["head"]["box"][0], 33, 184, 10], "lines": 1}, true)
	super()


func _refresh() -> void:
	super()
	if mode != "storage":
		return
	var shown: Array[Dictionary] = []
	for one: Array in drawers():
		var of: String = one[0] if one[0] != "all" else ""
		shown.append({
			"word": Text.t(one[1]), "kind": one[0], "count": -1 if of == "" else _in_drawer(of).values().reduce(func(sum: int, things: Array) -> int: return sum + things.size(), 0),
			"icon": art("shared/satchel") if of == "" else ItemIcons.texture(InventoryScreen.TAB_ICONS[of]),
		})
	show_tabs(shown)
	# What one puts a thing away for: the load left on one's back.
	var head := sheet("head")
	Layout.clear(head)
	word(head, marks["head"], "%s %d / %d" % [Text.t("You carry"), GameState.pack.carried_weight(), Skills.carry_capacity(GameState.hero, GameState.pack)], UiStyle.FADED).name = "intro"


## What goes under a drawer, on either side: the stacks in the pack and in the
## barrel (their ids), the gear nobody wears and the gear the barrel keeps.
func _in_drawer(of: String) -> Dictionary:
	var house := GameState.household
	# A quest's things weigh nothing, and are handed over from the pack.
	var goes := func(id: String) -> bool: return Household.under(of, id) and not Catalog.item(id).get("quest", false)
	return {
		"mine": GameState.pack.items.keys().filter(goes), "kept": GameState.settlement.house["storage"].keys().filter(goes),
		"spare": Household.gear_under(of, house.spare_gear()), "hung": Household.gear_under(of, house.stored_gear()),
	}


## Another drawer, on the first thing in it.
func _switch(index: int) -> void:
	if index == tab:
		return
	tab = index
	_kept = ""
	first = 0
	selected = 0
	resting = false
	status.text = ""
	Sound.play("ui_page")
	_refresh()
	draw_choice()


func _title() -> String:
	return {
		"storage": "Storage barrel", "workbench": "Workbench", "trophies": "Trophy shelf", "nook": "Alchemy nook",
	}[mode]


func _intro() -> String:
	return {
		"storage": "",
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
		var picture := ItemIcons.texture(shown[index])
		if picture != null:
			var foot := Vector2(marks["view"][0], marks["view"][1]) + Vector2(places[index][0], places[index][1])
			sheet("view").add_child(Book.drawn(picture, foot - Vector2(picture.get_size().x / 2.0, picture.get_size().y).floor()))


func _info() -> String:
	var house := GameState.settlement.house
	match mode:
		"storage":
			var stored: Dictionary = house["storage"]
			var drawer := _in_drawer(_drawer())
			var kept: Array = (drawer["kept"] as Array).map(func(id: String) -> String: return Text.count(int(stored[id]), Catalog.item_name(id)))
			kept.append_array((drawer["hung"] as Array).map(InventoryState.gear_name))
			return Text.t("What the house keeps, safe and weightless.") + "\n" + ("\n".join(kept) if not kept.is_empty() else Text.t("Nothing yet."))
		"trophies":
			var lines: Array[String] = [Text.t("On the shelf:")]
			for id: String in GameState.household.trophies():
				lines.append(Text.t("%s: %s") % [Catalog.item_name(id), Town.trophy_buffs()[id]["label"]])
			if GameState.household.trophies().is_empty():
				lines.append(Text.t("Nothing yet. Trophies come from the toughest foes."))
			return "\n".join(lines)
		"workbench":
			# The chosen recipe in full; the two trades before one is chosen.
			if not resting and selected < rows.size() and rows[selected].has("recipe"):
				return Layout.hanging(info, _describe_recipe(rows[selected]["recipe"]))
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
			var stored: Dictionary = GameState.settlement.house["storage"]
			var drawer := _in_drawer(_drawer())
			if not drawer["mine"].is_empty() or not drawer["kept"].is_empty():
				out.append(_all_away())
			if not drawer["spare"].is_empty():
				out.append(_all_gear(drawer["spare"].size()))
			if not drawer["kept"].is_empty():
				out.append(_all_back(drawer["kept"]))
			if not drawer["hung"].is_empty():
				out.append(_gear_back(drawer["hung"]))
			for id: String in drawer["mine"]:
				out.append(_barrel_row(id, Text.t("store"), Text.t("Store %s"), int(pack.items[id]), "Stored.", GameState.household.store_item))
			for piece: Dictionary in drawer["spare"]:
				out.append(_gear_row(piece, Text.t("store"), Text.t("Store %s"), "Stored.", GameState.household.store_gear))
			for id: String in drawer["kept"]:
				out.append(_barrel_row(id, Text.t("take out"), Text.t("Take %s"), int(stored[id]), "Taken.", GameState.household.take_item))
			for piece: Dictionary in drawer["hung"]:
				out.append(_gear_row(piece, Text.t("take out"), Text.t("Take %s"), "Taken.", GameState.household.take_gear))
		"workbench":
			# By trade and level, a twin tagged with what it is made from,
			# and a refusal saying what is missing, as at the counter (PIX-630).
			var entries := Economy.recipes_in_order(GameState.progression.story_seen)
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
						return CraftTab.made_line(result, entry) if result["made"] else "",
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
	return out


## Everything the hero needn't carry, into the barrel in one go; under a drawer
## of its own, all there is of that.
func _all_away() -> Dictionary:
	var of := _drawer() if tab > 0 else "misc"
	var going := GameState.household.to_put_away(of)
	var many := going.reduce(func(sum: int, id: String) -> int: return sum + int(GameState.pack.items[id]), 0) as int
	return {
		"icon": art("shared/satchel"), "label": Text.t("Put it all away"), "note": "×%d" % many if many > 0 else "", "verb": Text.t("put away"),
		"words": Text.t("Everything but your potions, your food and what a quest is waiting for.") if tab == 0 else Text.t("Everything under this tab, but what a quest is waiting for."),
		"enabled": many > 0, "why": "Nothing left here that wants putting away.",
		"action": func() -> String: return Text.t("Done: %d more in the barrel.") % GameState.household.put_away(of),
	}


## And the arms and armour nobody is wearing, on a line of their own: what a
## hero wanted for tonight never goes with the pelts.
func _all_gear(many: int) -> Dictionary:
	var of := _drawer()
	return {
		"icon": ItemIcons.texture("leather_armor" if of == "" else InventoryScreen.TAB_ICONS[of]), "label": Text.t("All my spare gear") if of == "" else Text.t("Put it all away"), "note": "×%d" % many, "verb": Text.t("put away"),
		"words": Text.t("Every weapon and piece of armour you aren't wearing. It's all still yours, and none of it is on your back.") if of == "" else Text.t("Everything under this tab that you aren't wearing."),
		"enabled": true, "action": func() -> String: return Text.t("Done: %d more in the barrel.") % GameState.household.put_gear_away(of),
	}


## And the other way: every stack the barrel keeps, in one go, and every piece of
## gear. Their words say what the hero would then have on their back, since past
## what they can carry they walk slower.
func _all_back(kept: Array) -> Dictionary:
	var of := _drawer()
	var stored: Dictionary = GameState.settlement.house["storage"]
	var many := 0
	var heavy := 0
	for id: String in kept:
		many += int(stored[id])
		heavy += int(stored[id]) * int(Catalog.item(id).get("weight", 0))
	return {
		"icon": art("shared/satchel"), "label": Text.t("Take it all back"), "note": "×%d" % many, "verb": Text.t("take out"),
		"words": (Text.t("Everything the barrel keeps but the gear.") if of == "" else Text.t("Everything under this tab.")) + " " + _would_carry(heavy),
		"enabled": true, "action": func() -> String: return Text.t("Done: %d back in the pack.") % GameState.household.take_it_all(of),
	}


func _gear_back(kept: Array) -> Dictionary:
	var of := _drawer()
	var heavy := kept.reduce(func(sum: int, piece: Dictionary) -> int: return sum + int(Catalog.item(piece["itemId"]).get("weight", 0)), 0) as int
	return {
		"icon": ItemIcons.texture("leather_armor" if of == "" else InventoryScreen.TAB_ICONS[of]), "label": Text.t("All the gear in the barrel") if of == "" else Text.t("Take it all back"), "note": "×%d" % kept.size(), "verb": Text.t("take out"),
		"words": (Text.t("Every weapon and piece of armour the barrel keeps.") if of == "" else Text.t("Everything under this tab.")) + " " + _would_carry(heavy),
		"enabled": true, "action": func() -> String: return Text.t("Done: %d back in the pack.") % GameState.household.take_all_gear(of),
	}


func _would_carry(more: int) -> String:
	return Text.t("You would carry %d, and can carry %d.") % [GameState.pack.carried_weight() + more, Skills.carry_capacity(GameState.hero, GameState.pack)]


## One piece of gear on either side of the barrel, as the pack shows it.
func _gear_row(piece: Dictionary, verb: String, label: String, done: String, move: Callable) -> Dictionary:
	var id := String(piece["itemId"])
	var says := InventoryScreen.row_line({"kind": "gear", "item_id": id, "piece": piece})
	var row := _row_for(id, verb, label % InventoryState.gear_name(piece), says, true, func() -> String: return done if move.call(piece["uid"]) else "")
	var quirk := InventoryState.quirk_line(id, piece)
	row.merge({
		"name": InventoryState.gear_name(piece), "rarity": InventoryState.rank(piece), "line": InventoryScreen.ranked(id, says),
		"words": row["words"] if quirk == "" else "%s %s." % [row["words"], quirk],
	}, true)
	return row


## A stack on one side of the barrel or the other: E moves one of it over,
## `all` the whole of it.
func _barrel_row(id: String, verb: String, label: String, count: int, done: String, move: Callable) -> Dictionary:
	var row := _row_for(id, verb, label % Catalog.item_name(id), "×%d" % count, true, func() -> String: return done if move.call(id) else "")
	if count > 1:
		row["all"] = func() -> String: return done if move.call(id, count) else ""
	return row


func _command(event: InputEvent) -> Callable:
	if event.is_action_pressed("drop_all") and _has_all():
		return _do.bind("all")
	if mode == "storage":
		for by: int in [-1, 1]:
			if event.is_action_pressed("move_left" if by < 0 else "move_right"):
				return _switch.bind(wrapi(tab + by, 0, drawers().size()))
	return super(event)


func _has_all() -> bool:
	return not resting and selected < rows.size() and rows[selected].has("all")


func _footer() -> String:
	var keys := super()
	if mode == "storage":
		keys = keys.replace("Esc  close", "{key:move_left}/{key:move_right}  tabs      Esc  close")
	return keys.replace("Esc  close", "Z  all of it      Esc  close") if _has_all() else keys


## A bare shelf is the pack's empty drawer: a row that said so could be chosen,
## and said it again on its card and on the slip.
func _show_choice() -> void:
	super()
	if rows.is_empty():
		show_nothing(Text.t("Nothing to do here yet."))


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
		"icon": ItemIcons.texture(item_id), "name": item.get("name", label), "kind": String(item.get("category", "misc")), "words": String(item.get("description", "")),
		"label": label, "note": note, "enabled": enabled, "action": action, "why": why, "verb": verb,
	}


# ---- a recipe, in words ----------------------------------------------------------------

## What a recipe makes, what it needs against what the pack holds, where a
## missing one comes from, the trade level it takes and the hero's.
static func _describe_recipe(entry: Dictionary) -> String:
	var lines: Array[String] = [_describe(entry["itemId"]), "", Text.t("Needs:")]
	for need: String in entry["needs"]:
		var have := Catalog.held(GameState.pack.items, need)
		# As the pack's Craft tab counts them, the count held to the name.
		lines.append("  %s" % Catalog.item_name(need) + char(0xa0) + "%d/%d" % [have, entry["needs"][need]])
		if have < int(entry["needs"][need]):
			var sources := Economy.material_sources(need, GameState.town_tier(), GameState.trade.stock_stage())
			if not sources.is_empty():
				lines.append("    " + String(sources[0]["text"]))
	var job: String = entry["job"]["id"]
	lines.append(Text.t("%s level %d") % [Economy.job_name(job), entry["job"]["level"]])
	lines.append(Text.t("You: %s") % Economy.job_line(GameState.hero.jobs, job))
	return "\n".join(lines)


## A thing's name, its words and the numbers that matter, a line each.
static func _describe(item_id: String) -> String:
	var item := Catalog.item(item_id)
	var lines: Array[String] = [String(item["name"]), String(item.get("description", ""))]
	if item.has("damage"):
		lines.append(Text.t("Damage %d") % int(item["damage"]))
		# What it hits with: the stat a swing of it adds.
		lines.append(Text.t("Scales with %s") % Text.t(Skills.ABBR.get(String(item.get("scaling", "strength")), "STR")))
	if item.has("armor"):
		lines.append(Text.t("Armour %d") % int(item["armor"]))
	for stat: String in item.get("grants", {}):
		lines.append("+%d %s" % [item["grants"][stat], Text.t(Skills.ABBR.get(stat, stat))])
	# A set piece says its set and what wearing more of it gives.
	if item.has("set"):
		lines.append(Catalog.set_line(item["set"], int(GameState.pack.set_counts().get(item["set"], 0))))
	# A City showpiece's rule of its own.
	if item.has("perk"):
		lines.append(String(item["perk"]))
	# What it changes in play, in a line.
	var quirk := InventoryState.quirk_line(item_id)
	if quirk != "":
		lines.append(quirk)
	if item.has("restoreHp"):
		lines.append(Text.t("Restores %d HP") % GameState.upkeep.hp_restore(item))
	if item.has("restoreMp"):
		# The hero's own bar's name.
		lines.append(Text.t("Restores %d %s") % [item["restoreMp"], Skills.resource_label(GameState.hero.role_id)])
	lines.append(Text.t("Weight %d") % item["weight"])
	return "\n".join(lines)
