extends Feature
## areas: town story rooms quest +town_hall
## The right hand's desk in the town hall (Desk): E on it, or on either of the two
## who wait there, hears them both and settles it; with nobody there, E is what one
## finds on it. They come in by the door as their morning begins, and go out by it
## once heard. `--desk bucket` has that case waiting; the report's desk=.

## What was found on it last, the first again after the last.
var _found := 0
## The day their waiting was last said in the village.
var _said := -1


func flags_after() -> String:
	return "--share"


func placed(folk: Array, map_id: String) -> Array:
	return Desk.placed(folk, map_id, GameState)


func needs(state: Node) -> Array[Dictionary]:
	var case := Desk.waiting(state)
	if case.is_empty():
		return []
	return [{"id": "quarrel:" + String(case["id"]), "kind": "quarrel", "who": case["who"][0], "says": case["needs"], "pays": 0, "worth": Needs.worth("quarrel"), "taken": false, "mapId": RoomArt.TOWN_HALL, "cell": before()}]


## Where one stands to sit down at it.
static func before() -> Vector2i:
	var desk := RoomArt.in_town_hall(Desk.PIECE)
	return Vector2i(desk.get_center().x, desk.end.y)


func every_second(world: World) -> void:
	if Screen.holds() > 0:
		return
	if world.map.id == "town" and _said != Gathering.day_of(GameState.world.steps) and not world.messages.up():
		var case := Desk.waiting(GameState)
		if not case.is_empty():
			_said = Gathering.day_of(GameState.world.steps)
			world.messages.flash(String(Desk.data()["waits"]) % case["who"].map(func(id: String) -> String: return Npcs.by_id(id, [])["name"]))
	if world.map.id == RoomArt.TOWN_HALL:
		world.folk.receive(Desk.about(GameState), Desk.PREFIX)


## Whether E on `cell` is the desk's: the desk, or either of those before it.
static func _offers(world: World, cell: Vector2i) -> bool:
	if world.map == null or world.map.id != RoomArt.TOWN_HALL or not Standing.may("quarrels", GameState.progression, GameState.settlement):
		return false
	return RoomArt.in_town_hall(Desk.PIECE).has_point(cell) or Desk.about(GameState).any(func(who: Dictionary) -> bool: return Vector2i(int(who["x"]), int(who["y"])) == cell)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if not _offers(world, cell):
		return null
	var desk := RoomArt.in_town_hall(Desk.PIECE)
	return Rect2(desk.position * MapView.TILE, desk.size * MapView.TILE)


func interact(world: World, cell: Vector2i) -> bool:
	if not _offers(world, cell):
		return false
	var case := Desk.waiting(GameState)
	if case.is_empty():
		world.messages.flash(Desk.data()["empty"][_found % Desk.data()["empty"].size()])
		_found += 1
	else:
		_hear(world, case)
	return true


## Both of them, one over the other, and what is decided. Not under their own ids: a
## talk with somebody takes the quest they offer as it closes (Questing).
func _hear(world: World, case: Dictionary) -> void:
	var two: Array = case["who"].map(func(id: String) -> Dictionary:
		var who := Npcs.by_id(id, [])
		return {"name": who["name"], "sprite": who["sprite"]})
	var box := DialogueBox.new()
	box.npc = {"id": "desk", "lines": case["talk"].map(func(said: Array) -> String: return said[1]), "turns": case["talk"].map(func(said: Array) -> Dictionary: return two[int(said[0])])}.merged(two[0])
	box.choices = case["options"].map(func(option: Dictionary) -> String: return option["label"])
	box.replies = case["options"].map(func(option: Dictionary) -> String: return option["line"][1])
	box.on_choice = func(index: int) -> void:
		var option: Dictionary = case["options"][index]
		box.npc["turns"] = [two[int(option["line"][0])]]
		var had := GameState.pack.gold
		Desk.rule(GameState, case["id"], option["id"])
		world.fx.earned(GameState.pack.gold - had, box)
		Sound.play("postmark")
	world.add_child(box)


# --- The harness ------------------------------------------------------------------

## `--desk kite`: those before it heard already, the first way; `:two`, that one
## settled so, its answer out in the village.
func before_first_map(flags: HarnessFlags) -> void:
	_found = 0
	_said = -1
	var asked := flags.value("--desk")
	if asked == "":
		return
	for case: Dictionary in Desk.data()["cases"]:
		var last: bool = case["id"] == asked.get_slice(":", 0)
		if last and ":" not in asked:
			break
		GameState.mark_seen(Desk.key(case["id"], asked.get_slice(":", 1) if last else String(case["options"][0]["id"])))
		if last:
			break


# --- The report's fields, by name ---------------------------------------------

func field_desk(report: HarnessReport) -> String:
	if not Standing.may("quarrels", GameState.progression, GameState.settlement):
		return ""
	var given := Desk.rulings(GameState.progression.story_seen).map(func(ruling: String) -> String: return ruling.trim_prefix("desk:"))
	var here := report.world.get_tree().get_nodes_in_group("npcs").filter(func(villager: Npc) -> bool: return String(villager.data["id"]).begins_with(Desk.PREFIX))
	var laid: Array = report.world.view.hamlet.get("pieces", []).filter(func(piece: Dictionary) -> bool: return String(piece.get("ruling", "")).begins_with("desk:")).map(func(piece: Dictionary) -> String: return piece["art"])
	return "%s; here %d; given %s; laid %s" % [Desk.waiting(GameState).get("id", "nobody"), here.size(), "none" if given.is_empty() else " ".join(given), "nothing" if laid.is_empty() else " ".join(laid)]
