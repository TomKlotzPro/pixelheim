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

## How long the board stays once a building is paid for on the square, before
## it makes way for it.
const LEAVES_S := 0.9

var _leaving := false


## The first choice falls on the work the story asks for, when it asks for one
## (the goal said "Rebuild Sela's inn", and the first E chose Odo's shop).
func _open() -> void:
	super()
	var asked: Variant = MainQuest.next_step(GameState.progression, GameState.settlement).get("when", {}).get("projectId")
	selected = maxi(0, rows.find_custom(func(row: Dictionary) -> bool: return row.get("project") == asked))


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


func _view() -> String:
	return "hall_%d" % GameState.town_tier()


func _verb() -> String:
	return "" if _finished() else Text.t("fund it")


## Whether the chosen work is done: nothing left to pay, nor to look for.
func _finished() -> bool:
	return not resting and rows[selected].get("done", false)


## Few words, so large ones.
func _words_at() -> String:
	return "says"


## Read at a glance: what stands (the picture shows it), what is next and how
## far along, what that brings and what it still waits for. Then what the hero
## owns and who has come to live here: the page scrolls. What a work is and
## gives stands on its card (PIX-488: seen whole before you pay for it), how
## to get what is waited for in what E answers on it.
func _info() -> String:
	var lines: Array[String] = [String(Town.tier(GameState.town_tier())["blurb"]), ""]
	var building := Town.current_age(GameState.settlement)
	if building == 0:
		lines.append(Text.t("Everything is built. The rest is showing off, and it pays."))
	else:
		var asked: Array = Town.age(building)["projects"]
		var done := Town.done_projects(GameState.settlement)
		lines.append(Text.t("Next age: %s (%d/%d built)") % [Town.tier(building)["name"], asked.filter(func(entry: Dictionary) -> bool: return entry["id"] in done).size(), asked.size()])
		lines.append(Text.t("Once built: %s.") % Town.tier(building)["brings"])
		var blockers := Town.age_blockers(building, GameState.progression, GameState.settlement)
		var waits: Array = Town.age(building)["requires"].filter(func(need: Dictionary) -> bool: return need["line"] in blockers)
		if not waits.is_empty():
			lines.append(Text.t("Still missing: %s.") % Text.listed(waits.map(func(need: Dictionary) -> String: return String(need["short"]) % (int(need["count"]) - Thanks.count(GameState.progression, GameState.settlement)))))
	lines.append_array(_holdings())
	lines.append_array(_townsfolk())
	return "\n".join(lines)


## Where what the chosen row asks grows, while the pack is short of it
## (PIX-560: the board named the reed and nowhere to find it).
func _word_on_choice() -> String:
	if _finished():
		return ""
	var cost: Variant = _chosen_project().get("cost", {})
	# A commission's cost is gold alone.
	return " ".join(Economy.growing_lines((cost as Dictionary).get("items", {}), GameState.pack.items)) if cost is Dictionary else ""


## Who has come to live here, and what each brings (PIX-148).
func _townsfolk() -> Array[String]:
	var out: Array[String] = []
	for perk: String in Town.settler_perks(GameState.settlement.settlers, GameState.progression.quests):
		out.append("- " + Text.t(perk))
	return ["", Text.t("Townsfolk")] + out if not out.is_empty() else out


## Holdings (PIX-178): each property, what it has earned, what waits in
## its till and what a day brings.
func _holdings() -> Array[String]:
	var out: Array[String] = []
	for map_id: String in GameState.settlement.properties:
		var entry := GameState.holdings.till(map_id)
		var expanded: bool = map_id in GameState.holdings.investments()["expansions"]
		out.append(Text.t("- %s: %dg earned, %dg in the till (%dg a day)") % [
			Town.deeds()[map_id]["name"], entry["earned"], entry["gold"], Town.daily_rent(map_id, expanded, GameState.town_tier()),
		])
	return ["", Text.t("Holdings")] + out if not out.is_empty() else out


## The chosen work's stamp, what it is, and what it brings for good
## (PIX-206): an age's project alone has one.
func _card(row: Dictionary) -> Dictionary:
	var chosen := _chosen_project()
	var words := String(chosen["blurb"])
	if chosen.has("perk"):
		words += "\n" + Text.t("Once built: %s.") % chosen["perk"]
	# What its row shows in icons, in words.
	var line := String(row.get("note", ""))
	if line == "":
		line = Town.cost_line(chosen["id"]) if chosen["cost"] is Dictionary else Text.coins(int(chosen["cost"]))
	return super(row).merged({"words": words, "line": line, "numbers": [], "spare": true}, true)


## What is paid for at the board goes up on the square at once (Stage.after_board),
## so the board leaves by itself a breath after: a newcomer's inn stood built
## behind it, and nothing said so until they thought of closing it.
func _act() -> void:
	if _leaving:
		return
	var risen := GameState.reveals.size()
	super()
	if GameState.reveals.size() > risen and GameState.world.map_id == "town":
		_leaving = true
		create_tween().tween_callback(func() -> void:
			hush()
			close()).set_delay(LEAVES_S)


## Meanwhile nothing else is chosen or paid for; Esc still leaves at once.
func _command(event: InputEvent) -> Callable:
	return Callable() if _leaving else super(event)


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
			out.append({"project": work_id, "picture": picture_of(work_id), "label": entry["name"], "note": Text.t("TONIGHT"), "done": true, "enabled": false, "why": Text.t("Funded: it goes up overnight.")})
			continue
		if entry.has("wish") != wishes or work_id in done or GameState.settlement.wishes.has(work_id) or not Town.work_offered(work_id, GameState.progression, GameState.settlement, GameState.post):
			continue
		if entry.has("gate") and Gates.is_open(Gates.by_id(String(entry["gate"])), GameState.progression, GameState.settlement, GameState.world.discovered):
			continue
		var blocker := Town.work_blocker(work_id, GameState.progression, GameState.settlement, GameState.pack.gold, GameState.pack.items, GameState.post)
		out.append({
			"project": work_id, "picture": picture_of(work_id), "label": entry["name"], "cost": entry["cost"],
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
				"project": commission_id, "picture": picture_of(commission_id), "label": entry["name"],
				"note": Text.t("COMMISSIONED") if funded else "", "done": funded, "cost": {"gold": entry["cost"]},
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
			"picture": picture_of(project_id),
			"label": entry["name"],
			"note": Text.t("BUILT") if built else "",
			"done": built,
			"cost": entry["cost"],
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

