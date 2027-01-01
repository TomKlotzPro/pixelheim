extends Feature
## areas: rooms town
## What E reads in the homes of the folk (Homes): a line for each thing its row
## names in `reads`, and the way in where there is no door to walk through
## (`enter`: a hut, a lighthouse's foot). Its flows are in tools/flows.d/homes.txt.


## A home the hero has been in counts for the feat (Deeds' "homes").
func every_second(world: World) -> void:
	var been := Homes.BEEN % world.map.id
	if Homes.has(world.map.id) and not GameState.has_seen(been):
		GameState.mark_seen(been)
		GameState.questing.note_deeds()


func prompt_at(world: World, cell: Vector2i) -> Variant:
	var cells := _at(world, cell)
	return Rect2(cells.position * MapView.TILE, cells.size * MapView.TILE) if cells.has_area() else null


func interact(world: World, cell: Vector2i) -> bool:
	if not _at(world, cell).has_area():
		return false
	var home := Homes.entered_by(world.view, cell)
	if home != "":
		var spawn := Homes.room(home).spawn
		world.departure.use_portal({"kind": "map", "mapId": home, "x": spawn.x, "y": spawn.y})
		return true
	world.messages.flash(_says(world.map.id, _read(world, cell)["name"]))
	return true


## What `piece` of the home `map_id` says: another line once the story has been by (`readsSince`).
static func _says(map_id: String, piece: String) -> String:
	var since: Dictionary = Homes.of(map_id).get("readsSince", {}).get(piece, {})
	return since["line"] if GameState.has_seen(since.get("sceneId", "")) else Homes.of(map_id)["reads"][piece]


## The cells of what E meets facing `cell`: a way in, a thing to read; no area for nothing.
static func _at(world: World, cell: Vector2i) -> Rect2i:
	var home := Homes.entered_by(world.view, cell)
	var piece := {} if home != "" else _read(world, cell)
	return Homes.doorway(home) if home != "" else Rect2i() if piece.is_empty() else Homes.met(piece)


static func _read(world: World, cell: Vector2i) -> Dictionary:
	var reads: Dictionary = Homes.of(world.map.id).get("reads", {})
	for piece: Dictionary in world.view.room.get("pieces", []) if not reads.is_empty() else []:
		if reads.has(piece["name"]) and Homes.met(piece).has_point(cell):
			return piece
	return {}


# --- The report's fields, by name ---------------------------------------------

func field_household(report: HarnessReport) -> String:
	if report.world.map == null or not Homes.has(report.world.map.id):
		return ""
	var about := report.world.get_tree().get_nodes_in_group("npcs").filter(func(villager: Npc) -> bool: return not villager.away).map(func(villager: Npc) -> String:
		return String(villager.data["id"]) + (":abed" if villager.data.has("lies_in") else ""))
	about.sort()
	return ",".join(about)
