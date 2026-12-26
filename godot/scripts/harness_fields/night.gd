extends HarnessFields
## areas: all
## What the report line says of the Night of Ash and the Night of Bells: their
## steps, their fires, their townsfolk's jobs and their dawn.


func field_night() -> String:
	return str(GameState.progression.prologue)


func field_beam() -> String:
	if GameState.progression.prologue == Prologue.DONE:
		return ""
	for villager: Npc in harness.get_tree().get_nodes_in_group("npcs"):
		if (villager.data.get("prologue", {}) as Dictionary).get("pinned", false):
			return "pinned" if villager.beam != null else "gone"
	return ""


func field_bells() -> String:
	if GameState.progression.bells != Bells.NONE:
		return Bells.beat_name(GameState.progression.bells)
	return "done" if Bells.over(GameState.progression) else ""


func field_burning() -> String:
	if GameState.progression.bells != Bells.EMBERS:
		return ""
	return str(Bells.roofs().size() - world.night.doused.size())


func field_dawn() -> String:
	for node in world.get_children():
		var dawn := node as DawnScreen
		if dawn == null:
			continue
		var flames := 0
		for fire: Dictionary in world.view.fires:
			# A flame put out is freed in place: a Variant until it's known live.
			for lit: Variant in fire["nodes"]:
				if is_instance_valid(lit) and (lit as Node).get_meta("fire", "") == "flames":
					flames += 1
		return "%s%s%s" % [dawn.state(), " dock" if world.hud.dock.visible else "", " flames %d" % flames if flames > 0 else ""]
	return ""


func field_fires() -> String:
	if world.view == null:
		return ""
	var houses := 0
	var drawn := {"flames": 0, "smoke": 0, "sparks": 0, "coals": 0}
	for fire: Dictionary in world.view.fires:
		if fire.get("out", false):
			continue
		houses += 1
		for node: Node in fire["nodes"]:
			if is_instance_valid(node) and node.has_meta("fire"):
				drawn[node.get_meta("fire")] += 1
	if houses == 0:
		return ""
	return "houses %d flames %d smoke %d sparks %d coals %d" % [houses, drawn["flames"], drawn["smoke"], drawn["sparks"], drawn["coals"]]


func field_hall() -> String:
	var view: MapView = world.view
	if view == null:
		return ""
	if world.map.id == "town_hall":
		return "cold" if RoomsLayer.untended(view) else "kept"
	for house in view.homes:
		if house["piece"] not in ["hall", "far_hall"] or not view.houses.has(house["rect"]):
			continue
		var stood: Node2D = view.houses[house["rect"]]
		var lit := stood.get_children().filter(func(part: Node) -> bool: return part.has_meta("cell") and (part as CanvasItem).visible).size()
		return "%s panes %d" % ["whole" if (stood.get_child(0) as CanvasItem).self_modulate == Color.WHITE else "scorched", lit]
	return ""


func field_hour() -> String:
	var hud: Hud = world.hud
	if hud.clock_plate == null or not world.get_children().any(func(node: Node) -> bool: return node.get_script() == preload("res://scripts/dawn_screen.gd")):
		return ""
	return "%s %s" % [hud.clock_plate.text, "moon" if hud.clock_plate.night else "sun"]


func field_jobs() -> String:
	if GameState.progression.bells == Bells.NONE:
		return ""
	var kinds: Array[String] = world.night.acted.duplicate()
	kinds.sort()
	return ",".join(kinds) if not kinds.is_empty() else "none"


func field_lit() -> String:
	return str(world.night.lit.size()) if GameState.progression.bells != Bells.NONE else ""


func field_nightline() -> String:
	if GameState.progression.prologue == Prologue.DONE or world.map.id != "town":
		return ""
	var box: Control = world.hud.next.objective_box
	return ("shown" if box.visible and box.get_meta("fading_to", 0.0) > 0.0 else "faded") + (" fight" if world.foes.in_fight() else "")
