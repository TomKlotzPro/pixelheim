class_name HomeScreen
extends LedgerScreen
## areas: rooms +town_house*
## The house's fixtures, one screen per `mode` (HouseStorage, Trophies, Nook
## and the pack's Craft in the web game): the storage barrel, the fitted
## workbench (both trades), the trophy shelf, the manor's alchemy nook and an
## armour stand with an outfit on it.

## "storage" | "workbench" | "trophies" | "nook" | "stand"
var mode := "storage"
## Which armour stand, the first 0.
var stand := 0


func _title() -> String:
	return {
		"storage": "Storage barrel", "workbench": "Workbench", "trophies": "Trophy shelf", "nook": "Alchemy nook", "stand": "Armour stand",
	}[mode]


func _intro() -> String:
	return {
		"storage": "What the house keeps, safe and weightless.",
		"workbench": "Both trades, at home: forge and brew without walking to town.",
		"trophies": "Shelve a trophy to show it off; take it back down any time.",
		"nook": "Two of a brew distill into one better one.",
		"stand": "An outfit kept ready, weightless till you wear it.",
	}[mode]


func _view() -> String:
	return mode


## The trophies on the shelf, on the view's; the stand in its outfit and the
## hero in theirs, face to face with us.
func _show_view() -> void:
	super()
	if mode == "stand":
		_show_outfits()
	if mode != "trophies":
		return
	var places: Array = Book.doc("ledger/ledger")["pieces"]["trophies"]["places"]
	var shown := GameState.household.trophies()
	for index in mini(shown.size(), places.size()):
		var picture := ItemIcons.texture(shown[index])
		if picture != null:
			var foot := Vector2(marks["view"][0], marks["view"][1]) + Vector2(places[index][0], places[index][1])
			sheet("view").add_child(Book.drawn(picture, foot - Vector2(picture.get_size().x / 2.0, picture.get_size().y).floor()))


func _show_outfits() -> void:
	var feet: Array = Book.doc("ledger/ledger")["pieces"]["stand"]["places"]
	var corner := Vector2(marks["view"][0], marks["view"][1])
	var wood := corner + Vector2(feet[0][0], feet[0][1]) - WorldArt.foot("furniture", ArmourStands.PIECE)
	sheet("view").add_child(Book.drawn(WorldArt.texture("furniture", ArmourStands.PIECE), wood))
	var hung := ArmourStands.worn(GameState.household.on_stand(stand))
	if not hung.is_empty():
		sheet("view").add_child(Book.drawn(HeroArt.on_stand(hung), wood + ArmourStands.corner()))
	var hero := HeroArt.texture(GameState.upkeep.hero_clad())
	sheet("view").add_child(Book.drawn(Ink.part(hero, Rect2(0, 0, HeroArt.CELL, HeroArt.CELL)), corner + Vector2(feet[1][0], feet[1][1]) - Vector2(HeroArt.CELL / 2.0, HeroArt.STANDS_AT)))


func _info() -> String:
	var house := GameState.settlement.house
	match mode:
		"stand":
			var hung := GameState.household.on_stand(stand).values().map(InventoryState.gear_name)
			return Text.t("On the stand:") + "\n" + ("\n".join(hung) if not hung.is_empty() else Text.t("Nothing. It doesn't seem to mind."))
		"storage":
			var stored: Dictionary = house["storage"]
			var kept := stored.keys().map(func(id: String) -> String: return Text.count(int(stored[id]), Catalog.item_name(id)))
			kept.append_array(GameState.household.stored_gear().map(InventoryState.gear_name))
			return Text.t("Stored:\n") + ("\n".join(kept) if not kept.is_empty() else Text.t("Nothing yet."))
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
			var spare := GameState.household.spare_gear()
			if not pack.items.is_empty() or not stored.is_empty():
				out.append(_all_away())
			if not spare.is_empty():
				out.append(_all_gear(spare.size()))
			for id: String in pack.items:
				# A quest's things weigh nothing, and are handed over from the pack.
				if not Catalog.item(id).get("quest", false):
					out.append(_barrel_row(id, Text.t("store"), Text.t("Store %s"), int(pack.items[id]), "Stored.", GameState.household.store_item))
			for piece: Dictionary in spare:
				out.append(_gear_row(piece, Text.t("store"), Text.t("Store %s"), "Stored.", GameState.household.store_gear))
			for id: String in stored:
				out.append(_barrel_row(id, Text.t("take out"), Text.t("Take %s"), int(stored[id]), "Taken.", GameState.household.take_item))
			for piece: Dictionary in GameState.household.stored_gear():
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
		"stand":
			var house := GameState.household
			var hung := house.on_stand(stand)
			var mine := house.hangable()
			if hung.is_empty():
				out.append(_outfit_row(mine, Text.t("Hang mine here"), Text.t("hang it up"),
					Text.t("All you're wearing but your jewels. What a quest gave you stays on you."),
					func() -> String: return Text.t("Hung up. It suits the wood.") if house.hang_outfit(stand) else "", mine.is_empty()))
			else:
				out.append(_outfit_row(hung, Text.t("Wear it"), Text.t("wear it"),
					Text.t("The whole of it at once, and what you have on hangs here in its place.") if not mine.is_empty() else Text.t("The whole of it at once."),
					func() -> String: return Text.t("Changed, from head to foot.") if house.swap_outfit(stand) else ""))
				out.append(_outfit_row(hung, Text.t("Take it down"), Text.t("take down"),
					Text.t("All of it into your pack, and the stand is bare."),
					func() -> String: return Text.t("In your pack, all of it.") if house.take_down(stand) else ""))
		"nook":
			for combine: Dictionary in Town.nook_combines():
				var from: String = combine["from"]
				out.append(_row_for(
					combine["to"], Text.t("distil"), Text.t("%s into %s") % [Text.count(2, Catalog.item_name(from)), Catalog.item_name(combine["to"])],
					Text.t("have %d") % pack.items.get(from, 0), pack.items.get(from, 0) >= 2,
					func() -> String: return GameState.household.combine_potions(from), "It takes two.",
				))
	return out


## Everything the hero needn't carry, into the barrel in one go.
func _all_away() -> Dictionary:
	var going := GameState.household.to_put_away()
	var many := going.reduce(func(sum: int, id: String) -> int: return sum + int(GameState.pack.items[id]), 0) as int
	return {
		"icon": art("shared/satchel"), "label": Text.t("Put it all away"), "note": "×%d" % many if many > 0 else "", "verb": Text.t("put away"),
		"words": Text.t("Everything but your potions, your food and what a quest is waiting for."),
		"enabled": many > 0, "why": "Nothing left here that wants putting away.",
		"action": func() -> String: return Text.t("Done: %d more in the barrel.") % GameState.household.put_away(),
	}


## And the arms and armour nobody is wearing, on a line of their own: what a
## hero wanted for tonight never goes with the pelts.
func _all_gear(many: int) -> Dictionary:
	return {
		"icon": ItemIcons.texture("leather_armor"), "label": Text.t("All my spare gear"), "note": "×%d" % many, "verb": Text.t("put away"),
		"words": Text.t("Every weapon and piece of armour you aren't wearing. It's all still yours, and none of it is on your back."),
		"enabled": true, "action": func() -> String: return Text.t("Done: %d more in the barrel.") % GameState.household.put_gear_away(),
	}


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


## What the stand's page can do with a whole `outfit`, in the picture of its
## largest piece; what it would change, on the card (_card).
func _outfit_row(outfit: Dictionary, label: String, verb: String, words: String, action: Callable, nothing := false) -> Dictionary:
	var shown: Dictionary = outfit.get("body", {} if outfit.is_empty() else outfit.values()[0])
	return {
		"icon": ItemIcons.texture(String(shown.get("itemId", "leather_armor"))), "label": label, "name": label, "verb": verb, "words": words,
		"enabled": not nothing, "why": "You're down to your shirt. There's nothing to hang.", "action": action,
	}


func _card(row: Dictionary) -> Dictionary:
	var says := super(row)
	if mode == "stand" and row["enabled"] and row["verb"] != Text.t("take down"):
		var hero := GameState.hero
		var after := GameState.household.changed(stand)
		says["numbers"] = [
			_number(Text.t("attack").capitalize(), HeroRules.attack(hero, GameState.pack), HeroRules.attack(hero, after)),
			_number(Text.t("Armour"), HeroRules.total_defense(hero, GameState.pack), HeroRules.total_defense(hero, after)),
		]
	return says


static func _number(label: String, now: int, then: int) -> Dictionary:
	return {"label": label, "now": str(now)}.merged({} if then == now else {"then": str(then), "better": then > now})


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
	return super(event)


func _has_all() -> bool:
	return not resting and selected < rows.size() and rows[selected].has("all")


func _footer() -> String:
	var keys := super()
	return keys.replace("Esc  close", "Z  all of it      Esc  close") if _has_all() else keys


## A bare shelf is the pack's empty drawer: a row that said so could be chosen,
## and said it again on its card and on the slip.
func _show_choice() -> void:
	super()
	if rows.is_empty():
		show_nothing(Text.t("Nothing to do here yet."))


## A trophy shelved or taken down hangs on the wall at once (PIX-672), an
## outfit on its stand, the room behind the screen.
func _act() -> void:
	super()
	if mode == "trophies":
		for wall: Node in get_tree().get_nodes_in_group(RoomsLayer.TROPHY_WALL):
			RoomsLayer.hang_trophies(wall as Node2D)
	var world := get_parent() as World
	if mode == "stand" and world != null:
		ArmourStands.dress(world.view)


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
