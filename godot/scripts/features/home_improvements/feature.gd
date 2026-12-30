extends Feature
## areas: rooms trade +town_house*
## The house's improvements in the harness (PIX-628): `--improved` gives the
## hero their house improved so, as if just bought at Odo's, and the report
## says what the house lays (improved=) and what Odo's Home tab says
## (odo=). The rules are Household's and Town's, the corners
## interiors.json's (RoomArt.improved), the counter ShopScreen's Home
## tab; its flows are in tools/flows.d/home_improvements.txt.


## After `--house-tier`: the house, then what is in it.
func flags_after() -> String:
	return "--house-tier"


## `--improved bed:2,hearth:1` (or `all`: every step the house's tier takes,
## or `none`): the house owned and improved so, each just bought - shown as
## the hero walks in, the village's news (the deed `house`, of `improved`,
## the last one named).
func before_first_map(flags: HarnessFlags) -> void:
	if not flags.has("--improved"):
		return
	var house := GameState.settlement.house
	house["owned"] = true
	var asked := flags.value("--improved")
	var steps := Town.improvements_for(int(house.get("tier", 1))) if asked == "all" else {}
	if asked not in ["all", "none"]:
		for pair: String in asked.split(","):
			steps[pair.get_slice(":", 0)] = int(pair.get_slice(":", 1))
	house["improvements"] = steps
	if steps.is_empty():
		return
	house["unseen"] = steps.keys()
	var last: String = steps.keys()[-1]
	GameState.last_deed = {"kind": "house", "of": "improved", "improvement": String(Town.improvement_step(last, int(steps[last]))["name"])}


# --- The report's fields, by name ---------------------------------------------

## In the house: the steps reached, the corners laid (each improvement's
## cells), the canopy, the nook's cauldron, the weapons on the rack, what is
## still to show, and the bonuses (Household.home_buff).
func field_improved(report: HarnessReport) -> String:
	if report.world.map == null or not RoomArt.at_home(report.world.map.id):
		return ""
	var household := GameState.household
	var steps: Array[String] = []
	for id: String in household.improvements():
		steps.append("%s:%d" % [id, household.improved(id)])
	var built: Dictionary = report.world.view.room
	var corners: Dictionary = built.get("corners", {})
	var laid: Array[String] = []
	for id: String in corners:
		laid.append("%s%d" % [id, (corners[id] as Array).size()])
	laid.sort()
	var buffs: Array[String] = []
	for kind: String in ["rested", "regen", "xp", "crit", "gold", "potion"]:
		if household.home_buff(kind) > 0.0:
			var amount := household.home_buff(kind)
			buffs.append(kind + (str(roundi(amount)) if is_equal_approx(amount, roundf(amount)) else String.num(amount, 2)))
	var shows := household.best_weapons(int(built.get("shows", 0)))
	return "%s laid %s%s%s rack %s unseen %d buff %s" % [
		",".join(steps) if not steps.is_empty() else "none", ",".join(laid) if not laid.is_empty() else "none",
		" canopy" if built["pieces"].any(func(piece: Dictionary) -> bool: return piece["name"] in ["bed_canopy", "bed_great"]) else "",
		" nook" if report.world.map.grid.values().has("cauldron") else "",
		",".join(shows) if not shows.is_empty() else "none", household.unseen().size(), ",".join(buffs) if not buffs.is_empty() else "none",
	]


## Odo's counter on its Home tab: the row chosen and what the counter last
## said of it ("Feather Bed: That needs a bigger house first..."), or the
## tab's first rows while none is chosen.
func field_odo(report: HarnessReport) -> String:
	for node in report.world.get_children():
		var counter := node as ShopScreen
		if counter == null or counter.tabs.is_empty() or counter.tabs[counter.tab] != "Home":
			continue
		if counter.resting or counter.rows.is_empty():
			return "rows " + ",".join(counter.rows.slice(0, 3).map(func(row: Dictionary) -> String: return String(row["label"])))
		return "%s: %s" % [counter.rows[counter.selected]["label"], counter.status.text]
	return ""
