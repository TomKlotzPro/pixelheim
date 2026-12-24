extends Feature
## areas: town story travel night quest +town-age* +mountain_road* +frostgate*
## The village remembers, in the world: Fafnyr's traces as the hero comes on
## them, his answer to Maren for the roofs and the wood by her wall, his
## mornings on Hilda's chimney; `remembers` and the report's remembers=, and
## their flows in tools/flows.d/village_remembers.txt. The rules are
## Remembers', the villagers' evenings are Evenings' (Folk stands them), and
## what they say once is npcs.json's `once` (Npcs.once_line).


func layers() -> Dictionary[String, MapLayer]:
	return {"remembers": Remembers.new()}


## A trace or the roofs' scene while the world is free: no fight on, no
## screen up. Harness runs skip them unless `remembers`.
func every_second(world: World) -> void:
	_keep_chimney(world)
	if Screen.holds() > 0 or world.foes.in_fight() or world.player.dead or GameState.progression.prologue != Prologue.DONE \
			or (world.harness and not HarnessFlags.given().has("remembers")):
		return
	if Remembers.roofs_due(world.map.id, world.player_cell, GameState.progression, GameState.world.steps):
		world.stage.play_story(Remembers.SCENE, _lay_wood.bind(world))
		return
	var trace := Remembers.trace_at(world.map.id, world.player_cell, GameState.progression.story_seen, world.folk.beats())
	if trace.is_empty():
		return
	GameState.mark_seen(Remembers.trace_id(trace))
	var box := DialogueBox.new()
	box.npc = {"id": Remembers.trace_id(trace), "name": trace["name"], "lines": trace["lines"]}
	# Said once (as the mountain's shaking is, Stage.mountain_shakes).
	box.must_hear = true
	world.add_child(box)


## The town drawn again round the hero with the wood in it.
func _lay_wood(world: World) -> void:
	if world.is_inside_tree() and world.map.id == "town" and await world.hushed_build():
		world.go(world.load_map("town"), world.player_cell, Passage.REDRAW)


## Fafnyr comes and goes out of sight.
func _keep_chimney(world: World) -> void:
	if world.map.id != "town":
		return
	var up := Remembers.dragon_up(GameState.progression, GameState.settlement, GameState.world.steps)
	var dragon := Remembers.dragon_of(world.view)
	if up != (dragon != null and dragon.visible) and not world.camera_rig.in_view(MapView.center(Homecoming.dragon_cell()), World.TILE * 3):
		Remembers.show_dragon(world.view, up)


func _wood_at(world: World, cell: Vector2i) -> bool:
	return world.map.id == "town" and _wood_drawn(world).has(cell)


static func _wood_drawn(world: World) -> Array:
	return world.view.hamlet["pieces"].filter(func(piece: Dictionary) -> bool: return piece.has("given")).map(func(piece: Dictionary) -> Vector2i: return piece["cell"])


func prompt_at(world: World, cell: Vector2i) -> Variant:
	return Rect2(Vector2(cell * MapView.TILE), Vector2.ONE * MapView.TILE) if _wood_at(world, cell) else null


func interact(world: World, cell: Vector2i) -> bool:
	if not _wood_at(world, cell):
		return false
	world.messages.flash(Text.t("Maren's wood, stacked by Fafnyr. Every log is round. The top one is still warm."))
	return true


# --- The report's fields, by name ---------------------------------------------

func field_remembers(report: HarnessReport) -> String:
	var world := report.world
	var said: PackedStringArray = []
	for id: String in GameState.progression.story_seen:
		if id.begins_with("trace:") or id.begins_with("said:"):
			said.append(id)
	if world.map != null and world.map.id == "town":
		if not _wood_drawn(world).is_empty():
			said.append("wood")
		var dragon := Remembers.dragon_of(world.view)
		if dragon != null and dragon.visible:
			said.append("chimney")
		var lanterns := world.get_tree().get_nodes_in_group(Stage.LANTERN_ROW).filter(func(node: Node) -> bool: return not node.is_queued_for_deletion())
		if not lanterns.is_empty():
			said.append("lanterns%d" % lanterns.size())
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if not villager.away and Evenings.out(villager.data, GameState.progression, GameState.settlement, GameState.world.steps):
			said.append("%s@%d,%d" % [villager.data["id"], villager.cell.x, villager.cell.y])
	return " ".join(said)
