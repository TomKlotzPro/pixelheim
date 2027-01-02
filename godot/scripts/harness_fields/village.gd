extends HarnessFields
## areas: all
## What the report line says of the village and the settlements: their age,
## their houses, their folk and what is laid out on their streets.


func field_colours() -> String:
	if world.map == null or world.view == null:
		return ""
	var laid := Realm.dressing(world.map.id, GameState.settlement).map(func(piece: Dictionary) -> String: return "%s@%d,%d" % [piece["art"], piece["cell"].x, piece["cell"].y])
	return ".".join(world.view.hamlet.get("pieces", []).filter(func(piece: Dictionary) -> bool: return piece.has("art") and piece.has("cell")).map(func(piece: Dictionary) -> String: return "%s@%d,%d" % [piece["art"], piece["cell"].x, piece["cell"].y]).filter(func(piece: String) -> bool: return piece in laid))


## The country, what is said on its tour, and what its ruler is called.
func field_country() -> String:
	var born := Realm.country(GameState.settlement)
	if not flags.has("country") and born.is_empty():
		return ""
	var tours: Array = world.get_children().filter(func(node: Node) -> bool: return node is RevealScreen and not node.is_queued_for_deletion())
	var clock := DayNight.clock(GameState.world.steps)
	return "%s; %s; %s; %02d:%02d" % [
		"%s:%s" % [born["name"], Realm.flag(GameState.settlement)] if not born.is_empty() else "none",
		"over" if tours.is_empty() else "%s%s" % [tours[0].caption.text, " " + tours[0].lit() if tours[0].lit() != "" else ""],
		Standing.called(GameState.progression.story_seen, GameState.settlement), clock.x, clock.y]


func field_crowd() -> String:
	if world.map == null or world.map.id != "town":
		return ""
	var folk: Array[Npc] = []
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if not villager.away and not villager.is_queued_for_deletion():
			folk.append(villager)
	var said: Array[String] = ["%d folk" % folk.size()]
	for i in folk.size():
		var at := folk[i].cell
		if not folk[i].seated() and (not world.map.is_walkable(at) or world.map.covered.has(at)):
			said.append("%s@%d,%d" % [folk[i].data["id"], at.x, at.y])
		for other: Npc in folk.slice(i + 1):
			if Npcs.near(other.cell, {at: true}) and not (folk[i].data.has("ring") and other.data.has("ring")):
				said.append("%s+%s" % [folk[i].data["id"], other.data["id"]])
	said.append("%d marks" % folk.filter(func(villager: Npc) -> bool: return villager.may_mark and villager.mark_rank >= 0).size())
	return " ".join(said)


## What is said on the square, the answer lit under it, what they are called
## and what is on their head.
func field_crowned() -> String:
	if not flags.has("crowning"):
		return ""
	var tours: Array = world.get_children().filter(func(node: Node) -> bool: return node is RevealScreen and not node.is_queued_for_deletion())
	var said := "over"
	if not tours.is_empty():
		said = "%s%s" % [tours[0].caption.text, " " + tours[0].lit() if tours[0].lit() != "" else ""]
	var on := GameState.pack.is_equipped(GameState.pack.gear.filter(func(piece: Dictionary) -> bool: return piece["itemId"] == Town.crowning()["item"]).map(func(piece: Dictionary) -> String: return piece["uid"]).reduce(func(_first: String, last: String) -> String: return last, ""))
	return "%s; %s; %s" % [said, Standing.called(GameState.progression.story_seen, GameState.settlement), "worn" if on else "not yet"]


## What the crown's decisions lean to (Epithet), then what people call it.
func field_epithet() -> String:
	var leaning := Epithet.leans(GameState.progression.story_seen, GameState.settlement.projects)
	if leaning.is_empty():
		return ""
	var name_worn := Epithet.called(GameState)
	return "%s; %s" % [" ".join(leaning.keys().map(func(id: String) -> String: return "%s%d" % [id, leaning[id]])), name_worn if name_worn != "" else "none"]


## On a held place (Hamlet.HELD): who holds it, its houses, the banners
## hung in its holder's colour, its arms out (racks, harness and dummies) and
## its paved cells worn: turncoats:houses5,red3,arms7,worn35.
func field_fort() -> String:
	if world.map == null or world.view == null:
		return ""
	var by := Hamlet.holder(world.map.id, GameState.progression.quests)
	if by == "":
		return ""
	var banners := {}
	var arms := 0
	for piece: Dictionary in world.view.hamlet["pieces"]:
		if piece.has("banner"):
			banners[piece["banner"]] = int(banners.get(piece["banner"], 0)) + 1
		arms += int(String(piece.get("art", "")).get_slice("_", 0) in ["rack", "armour", "dummy"])
	var hung: Array = banners.keys().map(func(colour: String) -> String: return "%s%d" % [colour, banners[colour]])
	return "%s:houses%d,%sarms%d,worn%d" % [by, MapHouses.houses(world.map.grid).size(), "".join(hung.map(func(each: String) -> String: return each + ",")), arms, world.view.worn_paving.size()]


## A dressing's pieces counted by how each stands, in its name's order:
## line1,moored2,stand4.
static func _counted(pieces: Array) -> String:
	var kinds := {}
	for piece: Dictionary in pieces:
		kinds[piece["kind"]] = int(kinds.get(piece["kind"], 0)) + 1
	var names: Array = kinds.keys()
	names.sort()
	return ",".join(names.map(func(kind: String) -> String: return "%s%d" % [kind, kinds[kind]]))


func field_hamlet() -> String:
	if world.view == null or String(world.view.hamlet.get("look", "")) == "":
		return ""
	return "%s:%s" % [world.view.hamlet["look"], _counted(world.view.hamlet["pieces"])]


func field_home() -> String:
	var homecomers: Array = Npcs.recruits().filter(func(recruit: Dictionary) -> bool:
		return recruit.has("comesHome") and GameState.holdings.is_settled(recruit["id"]))
	if homecomers.is_empty():
		return ""
	return ",".join(homecomers.map(func(recruit: Dictionary) -> String: return String(recruit["id"]).get_slice("_", 1)))


func field_homes() -> String:
	if world.map == null or world.view == null or Hamlet.look_of(world.map.id) == "":
		return ""
	var looks := {}
	for home in world.view.homes:
		looks[home["piece"]] = true
	var lamps: int = world.view.hamlet["pieces"].filter(func(piece: Dictionary) -> bool: return piece.get("art", "") == "lamp_post").size()
	lamps += world.view.houses.values().filter(func(house: Node2D) -> bool: return house.has_meta("halo")).size()
	return "%d:looks%d:lamps%d" % [world.view.homes.size(), looks.size(), lamps]


func field_houses() -> String:
	if world.map == null or world.map.id != "town":
		return ""
	return "%d:%d" % [GameState.town_tier(), MapHouses.houses(world.map.grid).size()]


func field_hub() -> String:
	if world.map == null or world.view == null or Hubs.steps(world.map.id).is_empty():
		return ""
	var grown: Array = Hubs.dressing(world.map.id, GameState.post).map(func(entry: Dictionary) -> Vector2i: return entry["cell"])
	var standing: PackedStringArray = []
	for piece: Dictionary in world.view.hamlet["pieces"]:
		if piece["cell"] in grown:
			standing.append(String(piece["art"]))
	var step := Hubs.step(GameState.post, world.map.id)
	return "%s:%d:%s" % [world.map.id, step, "+".join(standing)] if not standing.is_empty() else "%s:%d" % [world.map.id, step]


func field_lived() -> String:
	if world.map == null or world.map.id != "town" or world.view == null:
		return ""
	var sets := {"market": 0, "street": 0, "green": 0}
	for piece: Dictionary in world.view.hamlet["pieces"]:
		if piece.has("set"):
			sets[piece["set"]] += 1
	return "%d:market%d,street%d,green%d,worn%d" % [GameState.town_tier(), sets["market"], sets["street"], sets["green"], world.view.worn_paving.size()]


func field_morvax() -> String:
	var villager: Npc = harness.villager(Homecoming.MORVAX)
	if villager == null:
		return ""
	return "%s%s" % [villager.cell, " bench" if villager.data.get("bench", false) else ""]


## "greyhold_ulla,crowd_pot_grey".
func field_past() -> String:
	return ",".join(world.get_tree().get_nodes_in_group(Folk.PAST).filter(func(figure: Npc) -> bool: return figure.visible).map(func(figure: Npc) -> String: return figure.data["id"]))


func field_realm() -> String:
	var realm := GameState.settlement.realm
	if realm.is_empty():
		return ""
	var gone := ""
	if not Realm.out(GameState.settlement).is_empty():
		gone = "%s.%s" % [Realm.out(GameState.settlement)["camp"], "there" if not Realm.waiting(GameState).is_empty() else ("back" if not Realm.back(GameState).is_empty() else "out")]
	var with := Realm.joined(GameState.settlement).map(func(entry: Dictionary) -> String: return entry["id"] + ("" if realm["joined"][entry["id"]].get("kept", false) else "*"))
	return "%s;%s;%s" % [".".join(realm.get("freed", {}).keys()), gone, ".".join(with)]


func field_rise() -> String:
	if not flags.has("--rise"):
		return ""
	var rise: RebuildRise = harness.rise()
	return rise.phase if rise != null else ("built" if harness._rise_phase != "none" else "none")


func field_standing() -> String:
	if not flags.has("standing"):
		return ""
	var tours: Array = world.get_children().filter(func(node: Node) -> bool: return node is RevealScreen and not node.is_queued_for_deletion())
	if not tours.is_empty():
		return "%d heard by %d: %s" % [Standing.told(GameState.progression.story_seen), tours[0].heard_by(), tours[0].caption.text]
	var leaving := world.get_tree().get_nodes_in_group("npcs").filter(func(villager: Npc) -> bool: return villager.leaving()).size()
	return "%d%s" % [Standing.told(GameState.progression.story_seen), ", %d leaving" % leaving if leaving > 0 else ""]


func field_wings() -> String:
	if world.map == null or world.map.id != "town" or Town.grown(GameState.settlement).is_empty():
		return ""
	return ".".join(world.view.homes.map(func(home: Dictionary) -> String: return home["piece"]).filter(func(piece: String) -> bool: return piece.ends_with(HouseArt.GROWN)))


func field_yards() -> String:
	if world.map == null or world.map.id != "town" or world.view == null or world.view.hamlet["pieces"].is_empty():
		return ""
	return "%d:%s" % [GameState.town_tier(), _counted(world.view.hamlet["pieces"])]
