extends HarnessFields
## areas: all
## What the report line says of a dungeon's floors: how they are dressed,
## their stairs, doors and ways out, and who guards them.


func field_dressed() -> String:
	if world.view == null or String(world.view.dressing.get("look", "")) == "":
		return ""
	var counts: Dictionary = world.view.dressing["counts"]
	var kinds: Array = counts.keys()
	kinds.sort()
	var parts: PackedStringArray = []
	for kind: String in kinds:
		parts.append("%s%d" % [kind, counts[kind]])
	var look := String(world.view.dressing["look"])
	return look if parts.is_empty() else "%s:%s" % [look, ",".join(parts)]


func field_floor() -> String:
	if Depths.number(world.map.id) <= 0:
		return ""
	var entry := Depths.floor_of(world.map.id)
	if entry.has("depth"):
		return "deep %d" % entry["depth"]
	return "%d/%d" % [int(entry["number"]), Depths.count(entry["dungeon"])]


func field_guards() -> String:
	var lower := Depths.lower_of(world.map.id)
	if lower.is_empty():
		return ""
	var landing := Vector2i(int(lower["under"]["arrive"]["x"]), int(lower["under"]["arrive"]["y"]))
	var near := 0
	for mob: Node in world.get_tree().get_nodes_in_group("mobs"):
		var foe := mob as Enemy
		var off := Packs.cell_of(foe.global_position) - landing
		if not foe.dying and maxi(absi(off.x), absi(off.y)) < int(Packs.rules()["safeTiles"]):
			near += 1
	return str(near) if near > 0 else "none"


func field_lower() -> String:
	var entry := Depths.floor_of(world.map.id)
	if entry.has("depth"):
		var spawns: Array = Depths.plan(world.map.id)["spawns"]
		var kinds := spawns.map(func(spawn: Dictionary) -> String: return spawn["species"])
		return "%d tier %d %s %s %s" % [entry["depth"], entry["forged"], entry["plan"]["setPiece"], DungeonFloor.entrance_of(int(entry["plan"]["seed"])), ",".join(kinds)]
	var lower := Depths.lower_of(world.map.id)
	if lower.is_empty():
		return ""
	var under := Vector2i(int(lower["under"]["x"]), int(lower["under"]["y"]))
	return String(world.map.portals[under]["mapId"]) if world.map.portals.has(under) else "shut"


func field_pool() -> String:
	if not flags.has("--walk") or world.view == null or String(world.view.dressing.get("look", "")) != "sea":
		return ""
	return "wet" if (world.view.dressing["water"] as Dictionary).has(world.player_cell) else "dry"


func field_shortcut() -> String:
	if Depths.number(world.map.id) <= 0:
		return ""
	var door := Depths.shortcut_on(world.map.id)
	if door.is_empty():
		return ""
	return "open" if world.map.portals.has(door["cell"]) else "shut"


func field_stair() -> String:
	return world.delve.stair()


func field_torches() -> String:
	if world.view == null or world.map.style != "cave":
		return ""
	var torches: Array[Vector2i] = world.view.wall_torches
	var loose := torches.filter(func(cell: Vector2i) -> bool: return not DungeonLook.on_face(world.map.grid, cell)).size()
	return str(torches.size()) + (" %d loose" % loose if loose > 0 else "")


func field_wayout() -> String:
	if Depths.shortcut_on(world.map.id).is_empty():
		return ""
	var cells: PackedStringArray = []
	for cell: Vector2i in Depths.exits(world.map):
		cells.append(str(cell))
	return ";".join(cells) if not cells.is_empty() else "none"
