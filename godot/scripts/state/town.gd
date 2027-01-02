class_name Town
## areas: town +town-age*
## Pixelheim's growth and money that works, ported from src/game/economy/
## {town,bank}.ts and settlers.ts: town tiers and what they require, rent and
## rest perks, the bank's savings and caravans, and what recruits ask. Pure
## functions over assets/data/town.json and npcs.json.

const MAX_TIER := 4
## Mirelle's bank once it has walls (town.json's `bank.house`), and the room behind its
## door: nobody asks for it on the board, she puts it up herself (Holdings.raise_bank).
const BANK := "town_bank"
const TWO_32 := 4294967296


static func _data() -> Dictionary:
	return Text.doc("town")


## A town age by number, 0 (the Ashes, PIX-146) to MAX_TIER (the City).
static func tier(number: int) -> Dictionary:
	return _data()["tiers"][clampi(number, 0, MAX_TIER)]


# ---- village projects (PIX-145) ------------------------------------------------
# Each age past the Hamlet is a handful of projects, each paid in gold and a
# region's material, each changing the town the moment it's funded; the last
# of an age raises the town to that age (and its perks). They replace the
# web's charters, which cost more than the game ever paid and changed a few
# cells of the map.

## The ages, from the Village up: {tier, requires: [{kind, line, ...}], projects}.
static func ages() -> Array:
	return _data()["ages"]


static func age(tier_number: int) -> Dictionary:
	for entry: Dictionary in ages():
		if int(entry["tier"]) == tier_number:
			return entry
	return {}


## A Hamlet project's perk (PIX-206): its share for `key` ("sell", "forge",
## "buy"), 0 when it brings none.
static func project_perk(project_id: String, key: String) -> float:
	return float(project(project_id).get("perkValues", {}).get(key, 0.0))


static func project(project_id: String) -> Dictionary:
	for entry: Dictionary in ages():
		for candidate: Dictionary in entry["projects"]:
			if candidate["id"] == project_id:
				return candidate
	return {}


## The age a project belongs to.
static func age_of(project_id: String) -> int:
	for entry: Dictionary in ages():
		for candidate: Dictionary in entry["projects"]:
			if candidate["id"] == project_id:
				return int(entry["tier"])
	return 0


## The projects done: the save's list, or for a save from before projects
## every project of the ages its town tier had reached.
static func done_projects(settlement: SettlementState) -> Array[String]:
	var out: Array[String] = []
	if not settlement.projects.is_empty():
		out.assign(settlement.projects)
		return out
	for entry: Dictionary in ages():
		if int(entry["tier"]) <= settlement.town_tier:
			for candidate: Dictionary in entry["projects"]:
				out.append(candidate["id"])
	return out


## The businesses that are the hero's and have had their wing built
## (Holdings.expand_property), by their room's map.
static func grown(settlement: SettlementState) -> Array:
	var invested: Dictionary = settlement.investments if settlement.investments != null else {}
	return settlement.properties.filter(func(map_id: String) -> bool: return map_id in invested.get("expansions", []))


## All that has been raised in the village, as its map asks (MapData.load_tiered):
## the projects done, then the businesses grown.
static func raised(settlement: SettlementState) -> Array[String]:
	var out := done_projects(settlement)
	out.append_array(grown(settlement))
	return out


## Every project of the ages up to `tier_number` (a town grown that far).
static func projects_through(tier_number: int) -> Array[String]:
	var out: Array[String] = []
	for entry: Dictionary in ages():
		if int(entry["tier"]) <= tier_number:
			for candidate: Dictionary in entry["projects"]:
				out.append(candidate["id"])
	return out


## The age's requirements still unmet, as their lines: each so many thanks (Thanks).
static func age_blockers(tier_number: int, progression: ProgressionState, settlement: SettlementState) -> Array[String]:
	var out: Array[String] = []
	for need: Dictionary in age(tier_number).get("requires", []):
		# Whatever people thank the hero for: Maren's letters, a load, a road freed.
		if Thanks.count(progression, settlement) < int(need["count"]):
			out.append(need["line"])
	return out


## What the age still asks, in a few words each: "12 more thanks".
static func still_missing(tier_number: int, progression: ProgressionState, settlement: SettlementState) -> Array[String]:
	var out: Array[String] = []
	for need: Dictionary in age(tier_number).get("requires", []):
		var short := int(need["count"]) - Thanks.count(progression, settlement)
		if short > 0:
			out.append(String(need["short"]) % short)
	return out


## How many of the age's projects are built, and how many it has.
static func built_of(tier_number: int, settlement: SettlementState) -> Array[int]:
	var done := done_projects(settlement)
	var asked: Array = age(tier_number).get("projects", [])
	return [asked.filter(func(entry: Dictionary) -> bool: return entry["id"] in done).size(), asked.size()]


## The age the ledger works on: the first not finished, or 0 when all are.
static func current_age(settlement: SettlementState) -> int:
	var done := done_projects(settlement)
	for entry: Dictionary in ages():
		for candidate: Dictionary in entry["projects"]:
			if candidate["id"] not in done:
				return int(entry["tier"])
	return 0


## Why a project can't be funded now, or "".
static func project_blocker(project_id: String, progression: ProgressionState, settlement: SettlementState, gold: int, items: Dictionary) -> String:
	var entry := project(project_id)
	if project_id in done_projects(settlement):
		return Text.t("Already built.")
	var tier_number := age_of(project_id)
	if tier_number != current_age(settlement):
		return Text.t("Finish the %s first.") % tier(current_age(settlement))["name"]
	var blockers := age_blockers(tier_number, progression, settlement)
	if not blockers.is_empty():
		return blockers[0] + "."
	return _short_of(entry["cost"], gold, items)


## What `cost` still wants of the treasury and the pack, "" for nothing.
static func _short_of(cost: Dictionary, gold: int, items: Dictionary) -> String:
	if gold < int(cost["gold"]):
		return Text.t("The treasury asks %d gold.") % cost["gold"]
	for item_id: String in cost["items"]:
		if int(items.get(item_id, 0)) < int(cost["items"][item_id]):
			return Text.t("It takes %s.") % Text.count(int(cost["items"][item_id]), Catalog.item_name(item_id))
	return ""


## Works out on the Reach's roads (PIX-254): on the board beside the age's
## projects once the story offers them, and part of no age; built, each
## opens a gate (Gates: the river bridge north of town), or stands halfway
## along a post road (PIX-322: a waystation, Routes). town.json "works".
static func works() -> Array:
	return _data()["works"]["list"]


static func work(work_id: String) -> Dictionary:
	return Catalog.one(works(), work_id)


## A project of an age, a work or Mirelle's bank: whichever has this id.
static func built(id: String) -> Dictionary:
	if id == BANK:
		return bank("house")
	var found := project(id)
	return found if not found.is_empty() else work(id)


## Whether a work is offered yet: its `needs` (a main quest step) met, and
## a waystation's `route` (PIX-322) having carried enough of the Post's
## post (`post`, the hero's; none: not yet), the work it comes `after`
## built (PIX-324: the Mirefen Pass's lamp, once the Saltmere road's
## waystation stands), and the post house's `stations` (PIX-325) built
## along the roads; or a scene `seen` (Hortense met on the road); or a till of
## the hero's to empty, in a town of the age `tills` (Takings).
static func work_offered(work_id: String, progression: ProgressionState, settlement: SettlementState, post: PostState = null) -> bool:
	var entry := work(work_id)
	# A townsfolk's wish (PIX-642): once the town stands at its age.
	if entry.has("wish"):
		return settlement.town_tier >= int(entry["wish"])
	if entry.has("after") and String(entry["after"]) not in done_projects(settlement):
		return false
	if entry.has("seen") and String(entry["seen"]) not in progression.story_seen:
		return false
	if entry.has("tills"):
		return settlement.town_tier >= int(entry["tills"]) and not settlement.properties.is_empty()
	if entry.has("route"):
		return post != null and Routes.station_offered(post, String(entry["route"]))
	if entry.has("stations"):
		return Routes.built(settlement).size() >= int(entry["stations"])
	var needs := String(entry.get("needs", ""))
	return needs == "" or MainQuest.is_met(MainQuest.step(needs), progression, settlement)


## Why a work can't be funded now, or "".
static func work_blocker(work_id: String, progression: ProgressionState, settlement: SettlementState, gold: int, items: Dictionary, post: PostState = null) -> String:
	var entry := work(work_id)
	if work_id in done_projects(settlement) or settlement.wishes.has(work_id):
		return Text.t("Already built.")
	if not work_offered(work_id, progression, settlement, post):
		return Text.t("Finish the %s first.") % tier(int(entry["wish"]))["name"] if entry.has("wish") else String(entry["line"]) + "."
	return _short_of(entry["cost"], gold, items)


## The townsfolk's wishes standing on `day` (PIX-642): each funded on a day
## before it, as it is built overnight (SettlementState.wishes).
static func wishes_standing(settlement: SettlementState, day: int) -> Array[String]:
	var out: Array[String] = []
	for wish_id: String in settlement.wishes:
		if int(settlement.wishes[wish_id]) < day:
			out.append(wish_id)
	return out


## What the village says once wish `wish_id` stands (PIX-642): the deed its
## morning records (GameState.last_deed), its name mid-sentence for the
## gossip's `{wish}`.
static func wish_news(wish_id: String) -> Dictionary:
	return {"kind": "wish", "of": wish_id, "wish": Text.mid(String(work(wish_id)["said"]))}


## A project's (or a work's) price as one line: "250g, 2 × Wolf Pelt".
static func cost_line(project_id: String) -> String:
	var cost: Dictionary = built(project_id)["cost"]
	var parts: Array[String] = [Text.coins(int(cost["gold"]))]
	for item_id: String in cost["items"]:
		parts.append(Text.count(int(cost["items"][item_id]), Catalog.item_name(item_id)))
	return ", ".join(parts)


## What the town says when a hero comes home from a boss's floor (PIX-147).
static func homecoming(level: int) -> String:
	return String(_data()["homecomings"].get(str(level), ""))


## The heart of the square (PIX-198): where the fountain rises, the town
## gathers at dusk and the ending's tour stands. town.json "square".
static func square() -> Vector2i:
	var at: Dictionary = _data()["square"]
	return Vector2i(int(at["x"]), int(at["y"]))


## The five lanterns of the ending (PIX-157), on the square: town.json "lanterns".
static func lanterns() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for at: Dictionary in _data()["lanterns"]:
		out.append(Vector2i(int(at["x"]), int(at["y"])))
	return out


## The notice board on the square that opens the projects ledger.
static func project_board() -> Vector2i:
	var at: Dictionary = _data()["projectBoard"]
	return Vector2i(int(at["x"]), int(at["y"]))


## The festival day's numbers and places (town.json "festival").
static func festival(key: String) -> Variant:
	return _data()["festival"][key]


## Market day's numbers, words and keepers (town.json "market", PIX-619).
static func market(key: String) -> Variant:
	return _data()["market"][key]


## Where the town stands about at dusk and all a festival day (PIX-159,
## PIX-627): town.json's `gathering`, group by group in the order they fill,
## each spot on open ground with nothing set out on it nor right behind it (a
## head over a table reads as somebody standing in it) and no way out, and
## a cell clear of everyone `standing` there that day (cell -> anything:
## the keepers, the barker, Morvax). Without `standing`, every spot the
## ground leaves open: the cells the town's dressing keeps clear (Yards).
static func gathering_spots(map: MapData, standing := {}) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for group: Array in _gathering():
		for cell: Vector2i in group:
			if map.is_walkable(cell) and not map.covered.has(cell) and not map.covered.has(cell + Vector2i.UP) and not map.portals.has(cell) and not Npcs.near(cell, standing):
				out.append(cell)
	return out


## The way someone on the square's spot `spot` faces (PIX-627): their
## group's middle, along the longer way to it, so each group talks among
## itself; down, to the street, for a cell that is no spot.
static func gathering_face(spot: Vector2i) -> String:
	var to := _to_group(spot)
	if absf(to.x) >= absf(to.y):
		return "right" if to.x > 0.0 else "left" if to.x < 0.0 else "down"
	return "down" if to.y > 0.0 else "up"


## How far off the middle of their cell someone on the square's spot `spot`
## stands, in whole pixels: drawn in toward their group, so nobody stands on a
## grid (Tom, of the square: a chessboard of people), but for whoever has the
## table before them.
const DRAWN_IN := Vector2(4, 2)


static func gathering_lean(spot: Vector2i, map: MapData) -> Vector2:
	var to := _to_group(spot)
	return Vector2.ZERO if map.covered.has(spot + Vector2i(signi(roundi(to.x)), 0)) else (to * DRAWN_IN).round()


## From the square's spot `spot` to its group's middle, in cells; nothing for
## a cell that is no spot.
static func _to_group(spot: Vector2i) -> Vector2:
	for group: Array in _gathering():
		if spot in group:
			return group.reduce(func(sum: Vector2, cell: Vector2i) -> Vector2: return sum + Vector2(cell) / group.size(), Vector2.ZERO) - Vector2(spot)
	return Vector2.ZERO


## town.json's `gathering` groups, as cells.
static func _gathering() -> Array:
	var out := []
	for group: Array in _data()["gathering"]["groups"]:
		out.append(group.map(func(at: Array) -> Vector2i: return Vector2i(int(at[0]), int(at[1]))))
	return out


## The bounty board beside it, where the named monsters are posted (PIX-156).
static func bounty_board() -> Vector2i:
	var at: Dictionary = _data()["bountyBoard"]
	return Vector2i(int(at["x"]), int(at["y"]))


## What Fafnyr left (PIX-146): each Hamlet project not yet built stands as
## ruins - [{rect: Rect2i, door: Vector2i (-1, -1 for a house with none),
## project, home}] - its doors shut. `home` names whose house it was, where
## the story needs to know ("elder": Maren's, where her letters wait,
## PIX-253), else "".
static func ruins(done: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for project_entry: Dictionary in age(1).get("projects", []):
		if project_entry["id"] in done:
			continue
		for ruin: Dictionary in project_entry.get("ruins", []):
			var door: Array = ruin.get("door", [-1, -1])
			out.append({
				"rect": rect_of(ruin["rect"]),
				"door": Vector2i(int(door[0]), int(door[1])),
				"project": project_entry["id"],
				"home": String(ruin.get("home", "")),
			})
	return out


## town.json's [x0, y0, x1, y1] (corners included) as a rect of cells.
static func rect_of(corners: Array) -> Rect2i:
	return Rect2i(int(corners[0]), int(corners[1]), int(corners[2]) - int(corners[0]) + 1, int(corners[3]) - int(corners[1]) + 1)


## A ruin as tiles: ash where the house stood, its burnt frame as a log fence
## (open where the door was). What lies on its floor is in its picture.
static func ruin_tiles(ruin: Dictionary) -> Dictionary:
	var out := {}
	var rect: Rect2i = ruin["rect"]
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var cell := Vector2i(x, y)
			var edge := x == rect.position.x or x == rect.end.x - 1 or y == rect.position.y or y == rect.end.y - 1
			out[cell] = "fence" if edge and cell != ruin["door"] else "ash"
	return out


## Where the keepers stand at their stalls while their roofs are rubble, a
## crate of their wares beside them; and Sela's tent, while the inn is.
static func stall_crates(done: Array) -> Dictionary:
	var out := {}
	for npc: Dictionary in Npcs.townsfolk():
		var stall: Dictionary = npc.get("stall", {})
		if stall.is_empty() or stall["project"] in done or npc["id"] == "innkeeper":
			continue
		# The crate stands on the side away from the square's heart.
		var side := -1 if int(stall["x"]) < square().x else 1
		out[Vector2i(int(stall["x"]) + side, int(stall["y"]))] = "crate"
	return out


## Sela's tent on the square while the inn is rubble (PIX-146), or (-1, -1):
## its west cell, of two (PIX-543).
static func ashes_tent(done: Array) -> Vector2i:
	if "the_inn" in done:
		return Vector2i(-1, -1)
	var tent: Dictionary = _data()["ashesCamp"]["tent"]
	return Vector2i(int(tent["x"]), int(tent["y"]))


## Where a fall wakes while the tent stands (PIX-347): beside it, not on
## it. {x, y, facing}.
static func ashes_wake() -> Dictionary:
	return _data()["ashesCamp"]["wake"]


## The age the town is building given what's built (current_age's rule).
static func building_age(done: Array) -> int:
	for entry: Dictionary in ages():
		for candidate: Dictionary in entry["projects"]:
			if candidate["id"] not in done:
				return int(entry["tier"])
	return 0


## The construction sites (PIX-147): the building age's unbuilt projects that
## have a plot - [{project, rect: Rect2i}] - staked out with a log fence and
## a crate of materials until they're funded.
static func sites(done: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for candidate: Dictionary in age(building_age(done)).get("projects", []):
		if candidate["id"] in done or not candidate.has("site"):
			continue
		out.append({"project": candidate["id"], "rect": rect_of(candidate["site"])})
	return out


static func site_tiles(site: Dictionary) -> Dictionary:
	var out := {}
	var rect: Rect2i = site["rect"]
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			if x == rect.position.x or x == rect.end.x - 1 or y == rect.position.y or y == rect.end.y - 1:
				out[Vector2i(x, y)] = "fence"
	out[rect.get_center()] = "crate"
	return out


## A builder by each site, waiting on the ledger: who they are, and what the
## project still asks (as villagers for Npcs.on_map).
## They say the price in their own words, town.json's "asks" (PIX-590: Joss
## read out the board's column, « 400g, 5 × Marsh Reed »).
static func site_workers(done: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for site: Dictionary in sites(done):
		var entry := project(site["project"])
		var worker: Dictionary = entry["worker"]
		out.append({
			"id": "worker_%s" % entry["id"], "mapId": "town", "name": worker["name"],
			"x": worker["x"], "y": worker["y"], "wander": false,
			"sprite": worker["sprite"],
			"lines": [
				String(entry["blurb"]),
				Text.t("All it wants is %s. The board on the square takes it, and we'll have it up by the time you're back.") % worker["asks"],
			],
		})
	return out


## About how far the tour's camera sees round a stop, in cells, above the
## lines under it.
const SEEN := Vector2i(9, 4)


## Where a project stands on the map, for the camera to show it built: its
## main building, the first of its ruins (the one with the door), else the
## middle of what it sets - or, when none of that is in sight from there,
## the nearest of it. The camera used to take the middle of everything: of
## the inn's six roofs all over town, a bare street with no inn in sight;
## of the lamps, the hall with them at the screen's edge; of the flower
## beds in four corners of town, the bare square (PIX-264).
static func project_center(project_id: String) -> Vector2i:
	var entry := built(project_id)
	if entry.has("house"):
		var stands := rect_of(entry["house"]["rect"])
		return stands.position + (stands.size - Vector2i.ONE) / 2
	var ruins: Array = entry.get("ruins", [])
	if not ruins.is_empty():
		var main := rect_of(ruins[0]["rect"])
		return main.position + (main.size - Vector2i.ONE) / 2
	var cells: Array[Vector2i] = []
	for cell: Array in entry["tiles"]:
		cells.append(Vector2i(int(cell[0]), int(cell[1])))
	if cells.is_empty():
		return square()
	var sum := Vector2i.ZERO
	for cell in cells:
		sum += cell
	var middle := Vector2i((Vector2(sum) / cells.size()).round())
	var nearest := cells[0]
	for cell in cells:
		if Vector2(cell - middle).length() < Vector2(nearest - middle).length():
			nearest = cell
	var off := (nearest - middle).abs()
	return middle if off.x <= SEEN.x and off.y <= SEEN.y else nearest


## The cells a project changes as it's built (PIX-264): its ruins, its plot
## and each cell it sets; of a business, the house its wing makes. The tour
## shows the old town there giving way to it.
static func footprint(project_id: String) -> Array[Rect2i]:
	if deeds().has(project_id):
		return [rect_of(deeds()[project_id]["house"]).merge(wing(project_id))]
	var entry := built(project_id)
	var out: Array[Rect2i] = []
	if entry.has("house"):
		out.append(rect_of(entry["house"]["rect"]))
	for ruin: Dictionary in entry.get("ruins", []):
		out.append(rect_of(ruin["rect"]))
	if entry.has("site"):
		out.append(rect_of(entry["site"]))
	for cell: Array in entry.get("tiles", []):
		var at := Vector2i(int(cell[0]), int(cell[1]))
		if not out.any(func(rect: Rect2i) -> bool: return rect.has_point(at)):
			out.append(Rect2i(at, Vector2i.ONE))
	return out


## What a project brings the town, as the tour says it once it stands
## (PIX-264): the keepers it takes off the square and back under their own
## roof, the perk it lends (the Hamlet's), and for one with neither, what its
## builders promised.
static func brings(project_id: String) -> Array[String]:
	var entry := built(project_id)
	var out: Array[String] = []
	for npc: Dictionary in Npcs.townsfolk():
		if npc.get("stall", {}).get("project", "") == project_id:
			out.append(Text.t("%s is back at work indoors.") % npc["name"])
	if entry.has("perk"):
		# A line of its own here, where the board says it mid-sentence.
		var perk := String(entry["perk"])
		out.append(perk.left(1).to_upper() + perk.substr(1) + ".")
	if out.is_empty():
		out.append(String(entry["blurb"]))
	return out


## The town map's cells a set of finished projects changes: cell -> tile,
## the ruins of what isn't rebuilt yet, the sites of what's planned and the
## houses each finished age raises included.
static func town_patches(done: Array) -> Dictionary:
	var out := land(done)
	for ruin: Dictionary in ruins(done):
		out.merge(ruin_tiles(ruin), true)
	out.merge(stall_crates(done), true)
	for site: Dictionary in sites(done) + plots(done):
		out.merge(site_tiles(site), true)
	for entry: Dictionary in ages():
		for candidate: Dictionary in entry["projects"]:
			if candidate["id"] in done:
				for cell: Array in candidate["tiles"]:
					out[Vector2i(int(cell[0]), int(cell[1]))] = cell[2]
	out.merge(age_houses(done), true)
	for entry: Dictionary in works() + [bank("house")]:
		if entry.has("house") and entry["id"] in done:
			out.merge(house_tiles(entry["house"]), true)
	for map_id: String in deeds():
		if map_id in done:
			var ground := wing(map_id)
			for y in range(ground.position.y, ground.end.y):
				for x in range(ground.position.x, ground.end.x):
					# The street's lamp steps aside for it.
					if out.get(Vector2i(x, y)) == "lamp":
						out[Vector2i(ground.end.x, y)] = "lamp"
					out[Vector2i(x, y)] = deeds()[map_id]["wing"]["roof"]
	return out


## The ground the wing of the business in the room `map_id` takes, once it is
## paid for (`raised`): against its east wall, as deep as the house.
static func wing(map_id: String) -> Rect2i:
	return rect_of(deeds()[map_id]["wing"]["rect"])


## The houses each finished age raises (PIX-382 step 3: the Village looked
## no bigger than the Hamlet, the City no bigger than the Town): new
## households on the lots the town grows into, where it meets the fields,
## as town.json's ages have them: every cell of a `rect` its `roof`, its
## `door` shut, no room behind it, and its `yard` (if any) cleared to grass,
## so the trees of the woods it stands in don't hide its front; a `court`
## (rects) is paved. cell -> tile, for each age every one of whose projects
## is `done`.
static func age_houses(done: Array) -> Dictionary:
	var out := {}
	for entry in _finished(done):
		for house: Dictionary in entry.get("houses", []):
			out.merge(house_tiles(house), true)
	return out


## The ages every one of whose projects is `done`, in order.
static func _finished(done: Array) -> Array:
	return ages().filter(func(entry: Dictionary) -> bool:
		return (entry["projects"] as Array).all(func(candidate: Dictionary) -> bool: return candidate["id"] in done))


## The ground each finished age lays (its `land`: every cell of a `rect` its
## `tile`, a later one over an earlier): the Village opens the east gate, and the
## Town clears the country past it for the avenue, its streets and the
## esplanade before the castle's hill. The map's own cells are that country.
static func land(done: Array) -> Dictionary:
	var out := {}
	for entry in _finished(done):
		for patch: Dictionary in entry.get("land", []):
			var rect := rect_of(patch["rect"])
			for y in range(rect.position.y, rect.end.y):
				for x in range(rect.position.x, rect.end.x):
					out[Vector2i(x, y)] = patch["tile"]
	return out


## The plots of the houses the building age raises that are staked out until it
## is done (`plot`), as `sites` has the projects': the new quarter's.
static func plots(done: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for house: Dictionary in age(building_age(done)).get("houses", []):
		if house.get("plot", false):
			out.append({"rect": rect_of(house["rect"])})
	return out


## One of them as tiles.
static func house_tiles(house: Dictionary) -> Dictionary:
	var out := {}
	var grounds: Array = [[house["yard"], "grass"]] if house.has("yard") else []
	for court: Array in house.get("court", []):
		grounds.append([court, "path"])
	for ground: Array in grounds + [[house["rect"], house["roof"]]]:
		var rect := rect_of(ground[0])
		for y in range(rect.position.y, rect.end.y):
			for x in range(rect.position.x, rect.end.x):
				out[Vector2i(x, y)] = ground[1]
	out[Vector2i(int(house["door"][0]), int(house["door"][1]))] = "door_shut"
	return out


## Village rent: one coin more per property from tier 2 (rentPerProperty).
## A property's rent for a day of the day-wheel (PIX-178): a share of its
## deed, a tenth more from the Village, more again expanded.
static func daily_rent(map_id: String, expanded: bool, current: int) -> int:
	var rules: Dictionary = _data()["rent"]
	var rent := float(deeds()[map_id]["cost"]) * float(rules["dailyShare"])
	if current >= 2:
		rent *= 1.0 + float(rules["villageBoost"])
	if expanded:
		rent *= 1.0 + float(rules["expansionBoost"])
	return roundi(rent)


## The most a till holds before someone empties it.
static func till_cap(map_id: String, expanded: bool, current: int) -> int:
	return daily_rent(map_id, expanded, current) * int(_data()["rent"]["tillDays"])


## The rent's terms: the owner's discount, an expansion's boost...
static func rent_terms(key: String) -> Variant:
	return _data()["rent"][key]


## A rested hero's terms: the fights a night at home lasts, its XP bonus,
## the inn's fights.
static func rested_terms(key: String) -> Variant:
	return _data()["rested"][key]


static func deed_cost() -> int:
	return int(_data()["houseDeedCost"])


static func workbench_cost() -> int:
	return int(_data()["workbenchCost"])


## The wins the garden drinks before a harvest.
static func garden_wins_per_yield() -> int:
	return int(_data()["gardenWinsPerYield"])


## What a harvest grows.
static func garden_count() -> int:
	return int(_data()["gardenCount"])


## The commissions offered once every age is built (PIX-180).
static func commissions() -> Array:
	return _data()["commissions"]["list"]


static func commission(commission_id: String) -> Dictionary:
	return Catalog.one(commissions(), commission_id)


## The day's owner's pick in a shop the hero owns (PIX-178).
static func owner_pick(shop_id: String, day: int) -> String:
	var picks: Array = _data()["rent"]["ownerPicks"].get(shop_id, [])
	return String(picks[day % picks.size()]) if not picks.is_empty() else ""


## Town inns honor their patron: half price from tier 3 (restCostFor).
static func rest_cost_for(current: int) -> int:
	var cost := int(_data()["restCost"])
	return ceili(cost / 2.0) if current >= 3 else cost


## Business deeds: map id -> {name, cost, sold: what its keeper says as it changes
## hands, with what it pays a day}.
static func deeds() -> Dictionary:
	return _data()["properties"]


static func bank(key: String) -> Variant:
	return _data()["bank"][key]


## Mirelle's counting table by the hall (PIX-338): its cells, a cell wide
## and two long, her ledger open at its head.
static func bank_desk() -> Rect2i:
	var at: Dictionary = bank("desk")
	return Rect2i(int(at["x"]), int(at["y"]), 1, 2)


## The day's rate: Mirelle's savings pay more once her arc is done (PIX-157).
static func savings_rate(upgraded := false) -> float:
	return float(arc("mirelleRate")) if upgraded else float(bank("savingsRate"))


## A pot's interest brought up to `steps` (PIX-177): simple interest on what
## was put in, for each whole day since it was last counted, kept apart
## (it never earns interest itself) and never past the pot's cap. Returns
## the pot as it stands now: {principal, earned, at}.
static func savings_accrued(savings: Dictionary, steps: int, upgraded := false) -> Dictionary:
	var principal := int(savings["principal"])
	var at := int(savings["at"])
	var days := maxi(0, floori((steps - at) / float(bank("daySteps"))))
	var earned := mini(savings_cap(principal), int(savings.get("earned", 0)) + floori(principal * savings_rate(upgraded) * days))
	return {"principal": principal, "earned": earned, "at": at + days * int(bank("daySteps"))}


## The most a pot of `principal` can earn.
static func savings_cap(principal: int) -> int:
	return floori(principal * float(bank("savingsCapShare")))


## What a pot is worth to take out now: what went in and what it earned.
static func savings_value(savings: Dictionary, steps: int, upgraded := false) -> int:
	var now := savings_accrued(savings, steps, upgraded)
	return int(now["principal"]) + int(now["earned"])


static func venture_ready(at: int, steps: int) -> bool:
	return steps - at >= int(bank("ventureSteps"))


## The caravan's fate, sealed at departure (ventureOutcome): the web's 32-bit
## hash replayed exactly, including JS's signed XOR and double rounding.
static func venture_outcome(stake: int, at: int) -> Dictionary:
	var h := posmod(at * 2654435761 + stake * 97, TWO_32)
	var mixed := h ^ (h >> 13)
	if mixed >= TWO_32 / 2:
		mixed -= TWO_32  # JS `^` yields a signed 32-bit integer
	h = posmod(int(float(mixed) * 1274126177.0), TWO_32)
	var won := h % 100 < 65
	return {"won": won, "payout": floori(stake * (1.6 if won else 0.4))}


## A project's name inside a sentence (PIX-567), its capitals kept and its
## article right: "Hilda's forge", "the inn and the homes", and `said` where
## the name has none of its own ("the street lamps"). Lower-cased with its
## article cut, Bram's line read "Have you seen the hilda's forge?".
static func project_said(project_id: String) -> String:
	var entry := project(project_id)
	return String(entry.get("said", Text.mid(String(entry["name"]))))


## What still blocks a recruit from taking up their story: "tier" or "".
## Their price is their quest now (PIX-148). One who names no age waits for
## none (PIX-561: it was 1, from before the Ashes were an age of their own,
## so in a new hero's Ashes Iva asked for her reeds and gave no quest).
static func recruit_blocker(recruit: Dictionary, town_tier: int) -> String:
	return "tier" if int(recruit.get("minTownTier", 0)) > town_tier else ""


## The recruits who live in town now, with the perk each brings (PIX-148),
## grown where their arc is done (PIX-157).
static func settler_perks(settlers: Array, quests := {}) -> Array[String]:
	var out: Array[String] = []
	for recruit_entry: Dictionary in Npcs.recruits():
		if recruit_entry["id"] in settlers:
			var grown := perk_upgraded(recruit_entry["id"], quests)
			out.append(String(recruit_entry["perkUp" if grown else "perk"]))
	return out


## A settler's arc (PIX-157): after moving in, two more asks, the last of
## which grows their perk. True once that last one is turned in.
static func perk_upgraded(recruit_id: String, quests: Dictionary) -> bool:
	for quest: Dictionary in Quests.all():
		if quest.get("upgrades", "") == recruit_id:
			return quests.get(quest["id"], {}).get("done", false)
	return false


## The grown perks' numbers (town.json "settlerArcs").
static func arc(key: String) -> Variant:
	return _data()["settlerArcs"][key]


static func recruit(id: String) -> Dictionary:
	return Catalog.one(Npcs.recruits(), id)


# ---- the growing house (house.ts) -----------------------------------------------

## 0 without a deed, else the house level (houseTier).
static func house_tier(owned: bool, tier: int) -> int:
	return maxi(1, tier) if owned else 0


## The next deed Odo can sell; {} without a house or at the Castle.
static func next_house_tier(owned: bool, tier: int) -> Dictionary:
	var current := house_tier(owned, tier)
	if current == 0:
		return {}
	for entry: Dictionary in _data()["houseTiers"]:
		if entry["tier"] == current + 1:
			return entry
	return {}


## A house tier's entry, {} for none.
static func house_size(tier: int) -> Dictionary:
	for entry: Dictionary in _data()["houseTiers"]:
		if int(entry["tier"]) == tier:
			return entry
	return {}


## A house tier's name ("Cottage"), "" for none.
static func house_tier_name(tier: int) -> String:
	return String(house_size(tier).get("name", ""))


## The home improvements Odo sells (PIX-628, town.json homeImprovements):
## {id, name, steps}, each step {name, cost, tier (the house it needs),
## changes, gives, buff ({kind: amount}, the step's whole bonus), meal}.
static func improvements() -> Array:
	return _data()["homeImprovements"]


## Step `step` (1 the first) of improvement `id`, with its `step`; {} past
## the last or for no such improvement.
static func improvement_step(id: String, step: int) -> Dictionary:
	for entry: Dictionary in improvements():
		if entry["id"] == id and step >= 1 and step <= entry["steps"].size():
			var out: Dictionary = entry["steps"][step - 1].duplicate()
			out["step"] = step
			return out
	return {}


## What the hero's house can have next at Odo's (PIX-628, the journal's
## row): the cheapest improvement step the house takes now, else the
## bigger deed (houseTiers' entry); {} without a house or with nothing left.
static func next_for_home(house: Dictionary) -> Dictionary:
	if not house.get("owned", false):
		return {}
	var tier := house_tier(true, int(house.get("tier", 1)))
	var done: Dictionary = house.get("improvements", {})
	var best := {}
	for entry: Dictionary in improvements():
		var step := improvement_step(entry["id"], int(done.get(entry["id"], 0)) + 1)
		if not step.is_empty() and int(step["tier"]) <= tier and (best.is_empty() or int(step["cost"]) < int(best["cost"])):
			best = step
	return best if not best.is_empty() else next_house_tier(true, tier)


## Every improvement as far as a house of `tier` takes it: {id: step}
## (the harness's `--improved all`, the tests' fully improved house).
static func improvements_for(tier: int) -> Dictionary:
	var out := {}
	for entry: Dictionary in improvements():
		for index in entry["steps"].size():
			if int(entry["steps"][index]["tier"]) <= tier:
				out[entry["id"]] = index + 1
	return out


## Stats a trophy lends while it stands on the shelf (trophyStatDelta).
static func trophy_stat_delta(item_id: String) -> Dictionary:
	match item_id:
		"dragon_scale":
			return {"defense": 2}
		"lich_crown":
			return {"strength": 2, "intelligence": 2, "dexterity": 2, "defense": 2, "endurance": 2}
	return {}


## What the village calls the courier, and where it says so (Standing).
static func standings() -> Dictionary:
	return _data()["standings"]


## The crown it gives them (Crowning).
static func crowning() -> Dictionary:
	return _data()["crowning"]


## The dragon's egg brought with it (Brood).
static func egg() -> Dictionary:
	return _data()["egg"]


## Who can be hired to guard the village, and what their rounds find (Guard).
static func guard() -> Dictionary:
	return _data()["guard"]


## The hero's share of the village's purse (Share).
static func share() -> Dictionary:
	return _data()["share"]


## Prudence's round of the hero's tills, and what she says of it (Takings).
static func takings() -> Dictionary:
	return _data()["takings"]


## The great works the crown can order (Royal).
static func royal() -> Dictionary:
	return _data()["royal"]


## How people greet whoever the village has named (Regard).
static func regard() -> Dictionary:
	return _data()["regard"]


## The names they give the crown for what it decides (Epithet).
static func epithets() -> Dictionary:
	return _data()["epithets"]


## Whose quarrels the crown settles, and how (Court).
static func court() -> Dictionary:
	return _data()["court"]


static func trophy_buffs() -> Dictionary:
	return _data()["trophyBuffs"]


static func nook_combines() -> Array:
	return _data()["nookCombines"]


## Herbs and reeds for the cauldron, turn and turn about (PIX-179: the
## manor garden grows what crafting needs; it used to be bread and cheese).
static func garden_yield(harvests: int) -> String:
	var crops: Array = _data()["gardenYields"]
	return String(crops[harvests % crops.size()])


## The door a hero whose house is of `tier` goes home by: the one on their plot,
## and from the castle on the same one, carried up the hill.
static func house_door(tier: int) -> Vector2i:
	return Yards.CASTLE if tier >= Crowning.CASTLE else Yards.HOME
