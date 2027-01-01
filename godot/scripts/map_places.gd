class_name MapPlaces
extends RefCounted
## areas: travel
## What stands on the map's page and in which of its cells (MapPainting draws
## it): the waypoints, the lairs, the gates the story keeps shut, the post's
## roads and whom its pieces are for, the hero, who has a word for them, and
## where the goal and the main story lead. Every cell here is the page's: each
## map on it lies at its own offset (MapPainting.at_of).

## How much wider than a marker a framed lair's ring is.
const LAIR_FRAME := 10.0
## The ring round the grudge's lair, the house's rubric red for a grudge; the
## week's legend's, the gilt of an old map.
const GRUDGE := UiStyle.LAMP
const LEGEND := Color("c08a1e")

var painting: MapPainting


func _init(of: MapPainting) -> void:
	painting = of


## The waypoints drawn on this page, each with its cell on the page:
## [{waypoint, cell}].
func waypoints() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for waypoint: Dictionary in Routes.every_waypoint(GameState.settlement):
		if painting.holds(waypoint["mapId"]):
			out.append({"waypoint": waypoint, "cell": Waypoints.cell(waypoint) + painting.at_of(waypoint["mapId"])})
	return out


static func is_open(waypoint: Dictionary) -> bool:
	return Interactables.waypoint_usable(waypoint, GameState.world.discovered, GameState.settlement.settlers)


## Whether a waypoint on this page isn't open yet (the legend's grey).
func shows_closed() -> bool:
	return waypoints().any(func(entry: Dictionary) -> bool: return not is_open(entry["waypoint"]))


## The chosen waypoint's cell on the page.
func destination_cell() -> Vector2i:
	return Waypoints.cell(painting.destination) + painting.at_of(painting.destination["mapId"])


## Where the hero stands on the page (when it's theirs): from a room, at its
## door.
func hero_cell() -> Vector2i:
	var out := Atlas.outside(painting.world.map)
	if not out.is_empty():
		return Vector2i(int(out["x"]), int(out["y"])) + painting.at_of(out["mapId"])
	return painting.world.player_cell + painting.at_of(painting.world.map.id)


## The villagers here with a word for the hero: a quest to offer, or one ready
## to turn in; none with the quest marks off in Options, as over their heads.
static func givers(on: Node2D) -> Array[Npc]:
	var out: Array[Npc] = []
	if not GameState.settings.quest_marks:
		return out
	for villager: Npc in on.get_tree().get_nodes_in_group("npcs"):
		if not villager.away and (Quests.awaits_word(villager.data["id"], GameState.progression.quests, GameState.pack.items, GameState.questing.quest_open) or Tales.mark_for(villager.data["id"], GameState) != ""):
			out.append(villager)
	return out


# --- The lairs and the gates ---------------------------------------------------

## The lairs of the named monsters the board has posted on the page's maps,
## each on the page.
func lairs() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for sheet: Dictionary in painting.on_page():
		for entry in Hunts.living_on(sheet["id"], GameState.questing.board_floors(), GameState.progression.hunted):
			out.append(Hunts.lair(entry) + sheet["at"])
	return out


## The week's legend's lair on the page, or NOWHERE: ringed in gold and named
## in the legend, or it can't be told among the hunts' lairs.
func legend_lair() -> Vector2i:
	return _home_of(GameState.spoils.legend())


## Where the one that keeps the hero's gold lives on the page, or NOWHERE:
## ringed in red and named in the legend.
func grudge_lair() -> Vector2i:
	return _home_of(GameState.spoils.grudge())


## `entry`'s pack's home (Grudge.home) on the page, or NOWHERE.
func _home_of(entry: Dictionary) -> Vector2i:
	var home := Grudge.home(entry)
	for sheet: Dictionary in painting.on_page():
		if home.get("mapId", "") == sheet["id"]:
			return Vector2i(home["x"], home["y"]) + sheet["at"]
	return Bearing.NOWHERE


## The framed lairs, drawn in this order: [{cell, frame (px wider than
## a marker), color}]. The grudge's frame goes round the legend's when
## both keep one pack (a fall to the legend's pack-mate).
func framed_lairs() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var grudge := grudge_lair()
	var legend := legend_lair()
	if grudge != Bearing.NOWHERE:
		out.append({"cell": grudge, "frame": LAIR_FRAME * (2.0 if grudge == legend else 1.0), "color": GRUDGE})
	if legend != Bearing.NOWHERE:
		out.append({"cell": legend, "frame": LAIR_FRAME, "color": LEGEND})
	return out


## The gates the story keeps shut on this page, once the ground they stand on
## has been seen: each marked and named where it stands, [{gate, cell}],
## `cell` its middle.
func shut_gates() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for sheet: Dictionary in painting.on_page():
		var seen: Dictionary = GameState.world.discovered.get(sheet["id"], {})
		for gate: Dictionary in Gates.closed_on(sheet["id"], GameState.progression, GameState.settlement, GameState.world.discovered):
			if Gates.cells_of(gate).any(func(cell: Vector2i) -> bool: return seen.has(cell)):
				out.append({"gate": gate, "cell": Gates.middle(gate) + sheet["at"]})
	return out


## Where Liane's light has stopped tonight (Keepsakes), on the page, or NOWHERE.
func lantern_cell() -> Vector2i:
	var spot := Keepsakes.tonight(GameState)
	for sheet: Dictionary in painting.on_page():
		if spot.get("map", "") == sheet["id"]:
			return Vector2i(spot["cell"]) + sheet["at"]
	return Bearing.NOWHERE


# --- The crown's ---------------------------------------------------------------

## The camps the crown keeps on the page's maps (Realm), each where its
## standard stands.
func camps() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for sheet: Dictionary in painting.on_page():
		for entry: Dictionary in Realm.kept_on(sheet["id"], GameState.settlement):
			out.append(Vector2i(int(entry["post"][0]["x"]), int(entry["post"][0]["y"])) + sheet["at"])
	return out


## Where the crown's company is out on this page (Realm), or NOWHERE.
func company_cell() -> Vector2i:
	var out := Realm.notice(GameState.settlement)
	for sheet: Dictionary in painting.on_page():
		if out.get("mapId", "") == sheet["id"]:
			return Vector2i(out["cell"]) + sheet["at"]
	return Bearing.NOWHERE


## The post roads its camps have made safe, where the Ashenreach is drawn.
func safe_roads() -> Array[String]:
	return Routes.places().filter(func(place: String) -> bool: return painting.holds(Routes.MAP) and Realm.road_safe(place, GameState.settlement))


# --- The post ------------------------------------------------------------------

## The post roads drawn on this page: the routes that have carried anything,
## where the Ashenreach is drawn, by place.
func mapped() -> Array[String]:
	if not painting.holds(Routes.MAP):
		var none: Array[String] = []
		return none
	return Routes.carried(GameState.post)


## Where the satchel's post goes on this page: each piece's addressee where
## they stand now - on the hero's map where the hero sees them, else where they
## live on a map drawn here - or, for one in a room of a place on this page
## (Wenna at the inn), the door into it. Each cell once.
func post_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for npc_id: String in Post.addressees(GameState.post):
		var cell := _person_cell(npc_id)
		if cell != Bearing.NOWHERE and cell not in out:
			out.append(cell)
	return out


func _person_cell(npc_id: String) -> Vector2i:
	if painting.sees_folk():
		for villager: Npc in painting.world.get_tree().get_nodes_in_group("npcs"):
			if not villager.away and String(villager.data.get("id", "")) == npc_id:
				return Vector2i((villager.position / 16.0).floor()) + painting.at_of(painting.world.map.id)
	var at := Evenings.at(Post.spot(npc_id, GameState.progression, GameState.settlement), GameState.progression, GameState.settlement, GameState.world)
	if at.is_empty():
		return Bearing.NOWHERE
	var to := String(at["mapId"])
	if painting.holds(to):
		return Vector2i(int(at["x"]), int(at["y"])) + painting.at_of(to)
	var ids: Array = painting.on_page().map(func(sheet: Dictionary) -> String: return sheet["id"])
	if not ids.any(func(id: String) -> bool: return Catalog.place_name(id) == Catalog.place_name(to)):
		return Bearing.NOWHERE
	var exit := Atlas.way_off(ids, painting.world.map.id if painting.sees_folk() else String(ids[0]), to)
	return exit["cell"] + painting.at_of(exit["map"]) if not exit.is_empty() else Bearing.NOWHERE


## Where the shrine's keeper stands, on the village's page; NOWHERE on the
## others.
func forgetter_cell() -> Vector2i:
	if not painting.holds("town"):
		return Bearing.NOWHERE
	var keeper := Npcs.by_id(Skills.FORGETTER, [])
	return Vector2i(keeper["x"], keeper["y"]) + painting.at_of("town")


# --- Where the hero is headed --------------------------------------------------

## Where the hero is headed on this page: the person the bearing is about where
## they stand now, its spot when it's on this map, or the door here that starts
## the way to its map; NOWHERE when there's none, or with the quest marks
## turned off.
func goal_cell() -> Vector2i:
	return _cell_of(lead("bearing"))


## The one of the page's names (`named`: Atlas.page_labels) that says where the
## hero is headed: the way the goal goes by, else the wild region or the map it
## lies in; {} with none (only the title names it).
func headed(named: Array[Dictionary]) -> Dictionary:
	var goal := goal_cell()
	var over := {}
	for label: Dictionary in named:
		if label["way"]:
			if goal != Bearing.NOWHERE and (label["at"] as Vector2).distance_to(Vector2(goal) + Vector2(0.5, 0.5)) < DOORWAY:
				return label
		elif label.has("within"):
			if goal != Bearing.NOWHERE and (label["within"] as Rect2i).has_point(goal):
				over = label
		elif over.is_empty() and String(label.get("of", "")) == String(lead("bearing").get("map_id", "")):
			over = label
	return over


## Whether the page's title alone says where the hero is headed (`named` as
## `headed` takes it): somewhere on the page, or in a room of its place.
func titled(named: Array[Dictionary]) -> bool:
	var to := Catalog.place_name(lead("bearing").get("map_id", ""))
	return goal_cell() != Bearing.NOWHERE and headed(named).is_empty() and painting.on_page().any(func(sheet: Dictionary) -> bool: return Catalog.place_name(sheet["id"]) == to)


## How far apart (cells) two cells of one door may lie.
const DOORWAY := 3.0


## Where the main story goes next on this page while a side quest or a bounty
## leads, found as the goal is: the hollow gold diamond, so the main goal is
## never lost. NOWHERE while the story leads (the goal is it), and where the
## two meet (the goal's diamond says it).
func story_cell() -> Vector2i:
	var cell := _cell_of(lead("story"))
	return Bearing.NOWHERE if cell == goal_cell() else cell


## The HUD's lead `which` ("bearing", or "story" behind it), or {} where
## there's no saying: no HUD, the quest marks turned off.
func lead(which: String) -> Dictionary:
	var hud: Hud = painting.world.hud if painting.world != null else null
	if hud == null or not GameState.settings.quest_marks:
		return {}
	var leads: Variant = hud.next.get(which)
	return leads if leads is Dictionary else {}


## Where `to_go` points on this page, in its cells: the person it's about
## where they stand now, its spot when it's on a map drawn here, or the
## door on the page where the hero's way to its map leaves it (on
## another page, only one that way crosses); NOWHERE for nowhere.
func _cell_of(to_go: Dictionary) -> Vector2i:
	if to_go.is_empty() or painting.map == null:
		return Bearing.NOWHERE
	if painting.sees_folk() and String(to_go["who"]) != "":
		for villager: Npc in painting.world.get_tree().get_nodes_in_group("npcs"):
			if not villager.away and String(villager.data.get("id", "")) == to_go["who"]:
				return Vector2i((villager.position / 16.0).floor()) + painting.at_of(painting.world.map.id)
	var to := String(to_go["map_id"])
	if painting.holds(to):
		var cell: Vector2i = to_go["cell"]
		return cell + painting.at_of(to) if cell != Bearing.NOWHERE else cell
	var ids: Array = painting.on_page().map(func(sheet: Dictionary) -> String: return sheet["id"])
	# Another page: where the hero's way crosses it, if it does.
	var exit := Atlas.way_off(ids, Atlas.way_in(ids, painting.world.map.id, to), to)
	if exit.is_empty():
		return Bearing.NOWHERE
	return exit["cell"] + painting.at_of(exit["map"])
