extends HarnessFields
## areas: all
## What the report line says of the map: its ground, what grows and burns on
## it, its light, its water and its air.


func field_map() -> String:
	return world.map.id


func field_bank() -> String:
	if world.view == null or Streets.areas(world.map.id).is_empty():
		return ""
	return str(Streets.on_water(world.map.grid, world.view.streets).size())


func field_daylight() -> String:
	if world.view == null or not RoomArt.is_room(world.map.id) or world.view.day_glows.is_empty():
		return ""
	return "%d/%d" % [world.view.day_glows.filter(func(pane: Node2D) -> bool: return is_instance_valid(pane) and pane.visible).size(), world.view.day_glows.size()]


func field_decor() -> String:
	if world.view == null or not PunyTerrain.is_outdoor(world.map.grid):
		return ""
	return str(world.view.field.size() + world.view.woods.size())


func field_detail() -> String:
	if world.view == null or not PunyTerrain.is_outdoor(world.map.grid) or not world.view.has_ground_layers():
		return ""
	return str(world.view.detail_layer.get_used_cells().size())


func field_entrance() -> String:
	if world.view == null:
		return ""
	var looks: PackedStringArray = []
	for entrance: Dictionary in world.view.entrances:
		looks.append(entrance["look"])
	for _stair: Vector2i in EntranceArt.frosted_stairs(world.map):
		looks.append("ice_stair")
	return ",".join(looks)


func field_footing() -> String:
	if not flags.has("footing") or world.view == null:
		return ""
	var things := Footing.of(world.actors)
	var said := things.map(func(thing: Dictionary) -> Array:
		var box: Rect2 = thing["box"]
		var foot: Rect2 = thing["foot"]
		var cell := Packs.cell_of(foot.get_center() if foot.has_area() else Vector2(box.get_center().x, thing["y"] - 1.0))
		var hides := Footing.hidden(thing, things)
		return [thing["name"], roundi(thing["y"]), _whole(box), _whole(foot), world.map.tile_at(cell), int(world.map.is_walkable(cell)), roundi(hides[0] * 100.0), hides[1]])
	var doors: Array = world.map.portals.keys().map(func(cell: Vector2i) -> Array: return [cell.x, cell.y])
	return JSON.stringify({"things": said, "doors": doors, "size": [world.map.size.x, world.map.size.y]}).replace(" ", "_")


func _whole(rect: Rect2) -> Array:
	return [roundi(rect.position.x), roundi(rect.position.y), roundi(rect.size.x), roundi(rect.size.y)]


func field_frozen() -> String:
	var view: MapView = world.view
	if view == null or view.frozen == null:
		return ""
	var on := "ground" if view.ground_layer != null and view.ground_layer.material == view.frozen and view.frozen.get_shader_parameter("ice_life") else "floor"
	var mask := GroundPlans.read(view.frozen, "ice") if on == "ground" else (view.frozen.get_shader_parameter("ice_map") as Texture2D).get_image()
	var cells := 0
	for y in mask.get_height():
		for x in mask.get_width():
			if mask.get_pixel(x, y).r > 0.5:
				cells += 1
	return "%s %d lights %d" % [on, cells, view.ice_lights.size()]


func field_lamplight() -> String:
	var view: MapView = world.view
	if view == null:
		return ""
	# A room always says.
	var room := RoomArt.is_room(world.map.id)
	if not room and view.lamps.is_empty() and view.panes.is_empty() and view.flames.is_empty() and view.beams.is_empty():
		return ""
	var lit := view.lamps.filter(func(lamp: Dictionary) -> bool: return is_instance_valid(lamp["flame"]) and lamp["flame"].visible).size()
	var shown := func(nodes: Array) -> int:
		return nodes.filter(func(node: Node) -> bool: return is_instance_valid(node) and (node as CanvasItem).visible).size()
	return "posts %d/%d panes %d flames %d beams %d" % [lit, view.lamps.size(), shown.call(view.panes), shown.call(view.flames), shown.call(view.beams)]


func field_mist() -> String:
	var air: Atmosphere = world.atmosphere
	if air == null or air.mist <= 0.05 or air.mist_cells == 0:
		return ""
	var astray := air.banks_astray()
	return "%.2f over %d%s%s" % [air.mist, air.mist_cells, " still" if air.mist_still else "", " astray %d" % astray if astray > 0 else ""]


func field_patches() -> String:
	if not flags.has("--day"):
		return ""
	var cells: Array = world.view.patches.keys().filter(func(cell: Vector2i) -> bool:
		return Gathering.is_ready(GameState.world, world.view.patches[cell]["id"]))
	cells.sort()
	return ";".join(cells.map(func(cell: Vector2i) -> String: return "%d,%d" % [cell.x, cell.y])) if not cells.is_empty() else "none"


func field_scorch() -> String:
	var view: MapView = world.view
	if view == null or view.kept == null or not view.has_ground_layers():
		return ""
	var counts := {
		"burnt": view.kept.burnt.size(), "snags": view.snags.size(), "cinders": view.ember_layer.get_used_cells().size(),
		"rails": int(view.workings.get("rails", 0)), "standing": int(view.workings.get("standing", 0)),
	}
	if counts.values().all(func(n: int) -> bool: return n == 0):
		return ""
	var parts: PackedStringArray = []
	for kind: String in ["burnt", "snags", "cinders", "rails", "standing"]:
		parts.append("%s%d" % [kind, counts[kind]])
	return ",".join(parts)


func field_season() -> String:
	if not (flags.has("--season") or flags.has("--calendar")):
		return ""
	var day := Gathering.day_of(GameState.world.steps)
	return "%s %.2f" % [Seasons.on(world.map.id, day), Seasons.share(day, fposmod(GameState.world.steps, DayNight.DAY_CYCLE_STEPS))]


func field_shadows() -> String:
	var view: MapView = world.view
	if view == null or not view.layers.has("shadows"):
		return ""
	var group: CanvasItem = view.layers["shadows"]
	var sun := roundi(DayNight.sun(GameState.world.steps).z * 100.0) if group.visible else 0
	return "standing %d houses %d sun %d" % [view.casters.size(), view.house_shadows.size(), sun]


func field_street() -> String:
	var view: MapView = world.view
	if view == null or not view.has_ground_layers():
		return ""
	var cell: Vector2i = world.player_cell
	if view.streets.has(cell):
		return view.streets[cell]
	return "worn" if world.map.tile_at(cell) == RoadShape.ROAD else ""


func field_tone() -> String:
	if world.view == null or not PunyTerrain.is_outdoor(world.map.grid) or world.view.kept == null:
		return ""
	return PunyTerrain.tone_at(world.view.kept.tint_image, world.player_cell)


func field_water() -> String:
	if world.view == null or world.view.kept == null:
		return ""
	return PunyTerrain.water_near(world.view.kept.water_image, world.player_cell, 6)
