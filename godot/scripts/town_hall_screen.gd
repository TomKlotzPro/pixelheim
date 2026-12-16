class_name TownHallScreen
extends LedgerScreen
## areas: town
## The village's projects (PIX-145), across the mayor's counter or at the
## board on the square: where Pixelheim stands, what the age it is building
## asks, and each of that age's projects to fund - gold and a region's
## material, and the town changes at once. The last project of an age raises
## the town to it, with that age's perks. The townsfolk's small wishes of
## the ages it stands at come last (PIX-642), built overnight: one funded
## stays on the board, marked TONIGHT, until it stands (PIX-657).


## Named for the age the town stands at (PIX-373): it said "Village
## projects" at the City too.
func _title() -> String:
	match GameState.town_tier():
		4:
			return "City commissions"
		3:
			return "Town works"
	return "Village projects"


## With wishes on the board, when they stand too (PIX-657: « changes at
## once » over a wish that goes up tonight).
func _intro() -> String:
	if _works(true).is_empty():
		return "Fund a project and Pixelheim changes at once."
	return "Fund a project and Pixelheim changes at once; a wish goes up overnight."


func _info() -> String:
	# The chosen row's word first (PIX-488: last, a card that ran long hid
	# what a work does before you pay for it, and each row change scrolled
	# back to the top), and only its word, never every commission's
	# (PIX-373: the City's ran 708 px tall, under the keys and off the canvas).
	var chosen := _chosen_project()
	var lines: Array[String] = []
	if not chosen.is_empty():
		lines.append(Text.t("%s: %s") % [chosen["name"], chosen["blurb"]])
		# What it brings for good (PIX-206): an age's project alone has one.
		if chosen.has("perk"):
			lines.append(Text.t("Once built: %s.") % chosen["perk"])
		lines.append("")
	var now := Town.tier(GameState.town_tier())
	lines.append_array([
		Text.t("Pixelheim today: %s (age %d of %d)") % [now["name"], now["tier"], Town.MAX_TIER],
		String(now["blurb"]),
	])
	# A work on the roads (PIX-254) belongs to no age: its word alone (the
	# age's needs beside Saltmere's waystation ran under the status line).
	if not Town.work(String(chosen.get("id", ""))).is_empty():
		return "\n".join(lines)
	var building := Town.current_age(GameState.settlement)
	if building == 0:
		lines.append_array(["", Text.t("Every project is built. Pixelheim stands at its full height."), "",
			Text.t("Commissions: costly works the town would build in your honour, each a lasting edge.")])
		return "\n".join(lines)
	lines.append_array(["", Text.t("Building the %s") % Town.tier(building)["name"]])
	var blockers := Town.age_blockers(building, GameState.progression, GameState.settlement)
	for need: Dictionary in Town.age(building)["requires"]:
		lines.append("%s %s" % [Text.t("Needed:") if need["line"] in blockers else Text.t("Done:"), need["line"]])
	# The perks are written as they read here, mid-sentence (PIX-540: lower-cased
	# whole, the list said "odo pays", "hilda forges").
	lines.append(Text.t("When it's done: %s.") % Text.listed(Town.tier(building)["perks"]))
	return "\n".join(lines)


## Under the card, where what the chosen row asks grows while the pack is
## short of it (PIX-560: the board named the reed and nowhere to find it).
## On the status line: a line more in the card ran the inn's past its box
## in the Ashes, in both languages (PIX-488: the card holds whole).
func _select(index: int) -> void:
	super._select(index)
	var cost: Variant = _chosen_project().get("cost", {})
	# A commission's cost is gold alone.
	status.text = " ".join(Economy.growing_lines((cost as Dictionary).get("items", {}), GameState.pack.items)) if cost is Dictionary else ""


## Who has come to live here, and what each brings (PIX-148), and what
## the hero owns (PIX-178): on the page, under the projects.
func _refresh() -> void:
	super._refresh()
	_holdings()
	var perks := Town.settler_perks(GameState.settlement.settlers, GameState.progression.quests)
	if perks.is_empty():
		return
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 14)
	list.add_child(spacer)
	list.add_child(UiStyle.strong("Townsfolk", 16, UiStyle.LAMP))
	for perk: String in perks:
		var line := UiStyle.label("- " + perk, 14, UiStyle.INK)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.custom_minimum_size = Vector2(LIST.size.x - 20, 0)
		list.add_child(line)


## Holdings (PIX-178): each property, what it has earned, what waits in
## its till and what a day brings.
func _holdings() -> void:
	if GameState.settlement.properties.is_empty():
		return
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 14)
	list.add_child(spacer)
	list.add_child(UiStyle.strong("Holdings", 16, UiStyle.LAMP))
	for map_id: String in GameState.settlement.properties:
		var entry := GameState.holdings.till(map_id)
		var expanded: bool = map_id in GameState.holdings.investments()["expansions"]
		var line := UiStyle.label(Text.t("- %s: %dg earned, %dg in the till (%dg a day)") % [
			Town.deeds()[map_id]["name"], entry["earned"], entry["gold"], Town.daily_rent(map_id, expanded, GameState.town_tier()),
		], 14, UiStyle.INK)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.custom_minimum_size = Vector2(LIST.size.x - 20, 0)
		list.add_child(line)


func _chosen_project() -> Dictionary:
	if rows.is_empty() or resting or selected >= rows.size():
		return {}
	var chosen := String(rows[selected].get("project", ""))
	for found: Dictionary in [Town.project(chosen), Town.work(chosen), Town.commission(chosen)]:
		if not found.is_empty():
			return found
	return {}


func _rows() -> Array[Dictionary]:
	var out := _works(false)
	out.append_array(_age_rows())
	out.append_array(_works(true))
	return out


## The works out on the Reach's roads the story offers and nobody has
## built yet (PIX-254: the river bridge; PIX-322: a waystation once its
## post road has carried enough), first on the board, whatever age the town
## is building; not while their gate stands open anyway (a hero already
## past it, from before the gates). With `wishes`, the townsfolk's small
## wishes of the ages the town stands at (PIX-642) instead, last on it, and
## one funded that stands only from the morning, TONIGHT (PIX-657: it left
## the board for its gold and nothing said it was coming).
func _works(wishes: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var done := Town.done_projects(GameState.settlement)
	var standing := Town.wishes_standing(GameState.settlement, Gathering.day_of(GameState.world.steps))
	for entry: Dictionary in Town.works():
		var work_id: String = entry["id"]
		if wishes and entry.has("wish") and GameState.settlement.wishes.has(work_id) and work_id not in standing:
			out.append({"project": work_id, "label": entry["name"], "note": Text.t("TONIGHT"), "enabled": false, "why": Text.t("Funded: it goes up overnight.")})
			continue
		if entry.has("wish") != wishes or work_id in done or GameState.settlement.wishes.has(work_id) or not Town.work_offered(work_id, GameState.progression, GameState.settlement, GameState.post):
			continue
		if entry.has("gate") and Gates.is_open(Gates.by_id(String(entry["gate"])), GameState.progression, GameState.settlement, GameState.world.discovered):
			continue
		var blocker := Town.work_blocker(work_id, GameState.progression, GameState.settlement, GameState.pack.gold, GameState.pack.items, GameState.post)
		out.append({
			"project": work_id, "label": entry["name"], "note": Town.cost_line(work_id),
			"enabled": blocker == "", "why": blocker,
			"action": func() -> String:
				var line := GameState.holdings.fund_work(work_id)
				if line != "":
					Sound.play("fund")
				return line,
		})
	return out


func _age_rows() -> Array[Dictionary]:
	var building := Town.current_age(GameState.settlement)
	if building == 0:
		# Every age built: the commissions, for a lasting edge (PIX-180).
		var works: Array[Dictionary] = []
		for entry: Dictionary in Town.commissions():
			var commission_id: String = entry["id"]
			var funded: bool = commission_id in GameState.settlement.projects
			works.append({
				"project": commission_id, "label": entry["name"], "note": Text.t("COMMISSIONED") if funded else Text.coins(int(entry["cost"])),
				"enabled": not funded and GameState.pack.gold >= int(entry["cost"]),
				"why": "Already commissioned." if funded else "Not enough gold.",
				"action": func() -> String:
					var line := GameState.holdings.fund_commission(commission_id)
					if line != "":
						Sound.play("fund")
					return line,
			})
		return works
	var done := Town.done_projects(GameState.settlement)
	var out: Array[Dictionary] = []
	for entry: Dictionary in Town.age(building)["projects"]:
		var project_id: String = entry["id"]
		var built: bool = project_id in done
		var blocker := Town.project_blocker(
			project_id, GameState.progression, GameState.settlement, GameState.pack.gold, GameState.pack.items
		)
		out.append({
			"project": project_id,
			"label": entry["name"],
			"note": Text.t("BUILT") if built else Town.cost_line(project_id),
			"enabled": blocker == "",
			"why": blocker,
			"action": func() -> String:
				# Not with what a taken delivery needs, unless asked twice (PIX-206).
				var ask := GameState.questing.ask_before_dip("project:" + project_id, Town.project(project_id)["cost"]["items"])
				if ask != "":
					return ask
				var line := GameState.holdings.fund_project(project_id)
				if line != "":
					Sound.play("fund")
				return line,
		})
	return out

