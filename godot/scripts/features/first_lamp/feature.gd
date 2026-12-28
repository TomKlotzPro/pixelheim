extends Feature
## areas: town story travel night +town-age* +mountain_road* +vault*
## The First Lamp, in the world: Fafnyr's words and the lamp taken from beside
## the throne (E), then the night it is hung back on the gate (the rules and the lamp are FirstLamp's);
## `--firstlamp` and the report's gatelamp=, and their flows in
## tools/flows.d/first_lamp.txt.


## How near the throne's lamp E takes it, in cells.
const REACH := 1.45


func layers() -> Dictionary[String, MapLayer]:
	return {"first_lamp": FirstLamp.new()}


## `--firstlamp`: the lamp where the run has it.
func before_first_map(flags: HarnessFlags) -> void:
	match flags.value("--firstlamp"):
		"carried":
			GameState.post.bag.append(FirstLamp.PIECE)
		"home":
			GameState.post.delivered.append(FirstLamp.PIECE)


## The lamp by the throne, null for none.
func _beside(world: World) -> Node2D:
	return world.view.actors.get_node_or_null("first_lamp") as Node2D if world.view != null and world.view.actors != null else null


func prompt_at(world: World, _cell: Vector2i) -> Variant:
	var lamp := _beside(world)
	if lamp == null or lamp.position.distance_to(world.player.global_position) > MapView.TILE * REACH:
		return null
	return Rect2(lamp.position - Vector2(8, 20), Vector2(16, 20))


func interact(world: World, cell: Vector2i) -> bool:
	if prompt_at(world, cell) == null:
		return false
	if FirstLamp.due(world.map.id, cell, GameState.progression, GameState.world.steps) != "found":
		world.messages.log_here(Story.lamp()["held"])
		return true
	var lamp := _beside(world)
	lamp.name = "taken"
	lamp.queue_free()
	GameState.posting.find(FirstLamp.PIECE)
	Sound.play("pickup")
	world.messages.flash(Story.lamp()["found"])
	return true


## The chapter's next beat while the world is free: no fight on, no screen
## up, the chapter's card shown.
func every_second(world: World) -> void:
	var progression := GameState.progression
	if Screen.holds() > 0 or world.foes.in_fight() or world.player.dead or progression.prologue != Prologue.DONE or progression.bells != Bells.NONE \
			or (world.harness and not HarnessFlags.given().has("--firstlamp")) \
			or (world.stage.cards and MainQuest.card_due(progression, GameState.settlement) > 0):
		return
	var due := FirstLamp.due(world.map.id, world.player_cell, progression, GameState.world.steps)
	if due == "scene":
		_light(world)
		return
	if due == "found":
		_beside(world).get_node("glint").show()
	elif due != "":
		if due == "brings":
			GameState.posting.find(FirstLamp.PIECE)
		GameState.mark_seen(FirstLamp.WORDS)
		var box := DialogueBox.new()
		box.npc = {"id": "fafnyr", "name": Story.lamp()["name"], "lines": Story.lamp()[due]}
		box.must_hear = true
		world.add_child(box)


## The night at the gate: the town drawn again with the lamp on its hook, the
## hero on the road before it.
func _light(world: World) -> void:
	if world.has_meta("lighting"):
		return
	world.set_meta("lighting", true)
	await world.hushed_build(true)
	world.remove_meta("lighting")
	# Gone through the gate while the music hushed: another time.
	if world.map.id != "town":
		return
	world.go(world.load_map("town"), FirstLamp.PLACE, Passage.CUT)
	world.player.face(Vector2.UP)
	# Skipped, the scene may not have lit it.
	world.stage.play_story(FirstLamp.SCENE, func() -> void: world.get_tree().call_group(FirstLamp.LIT, "show"))


# --- The report's field ---------------------------------------------------------

func field_gatelamp(report: HarnessReport) -> String:
	for flame: Node2D in report.world.get_tree().get_nodes_in_group(FirstLamp.LIT):
		if not flame.is_queued_for_deletion():
			return "lit" if flame.visible else "cold"
	return ""
