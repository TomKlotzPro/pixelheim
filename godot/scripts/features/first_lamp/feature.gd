extends Feature
## areas: town story travel night +town-age* +mountain_road* +vault*
## The First Lamp, in the world: Fafnyr's words and the lamp found, then the
## night it is hung back on the gate (the rules and the lamp are FirstLamp's);
## `--firstlamp` and the report's gatelamp=, and their flows in
## tools/flows.d/first_lamp.txt.


func layers() -> Dictionary[String, MapLayer]:
	return {"first_lamp": FirstLamp.new()}


## `--firstlamp`: the lamp where the run has it.
func before_first_map(flags: HarnessFlags) -> void:
	match flags.value("--firstlamp"):
		"carried":
			GameState.post.bag.append(FirstLamp.PIECE)
		"home":
			GameState.post.delivered.append(FirstLamp.PIECE)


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
	if due in ["found", "brings"]:
		GameState.posting.find(FirstLamp.PIECE)
	if due == "found":
		world.messages.flash(Story.lamp()["found"])
	elif due != "":
		GameState.mark_seen(FirstLamp.WORDS)
		var box := DialogueBox.new()
		box.npc = {"id": FirstLamp.WORDS, "name": Story.lamp()["name"], "sprite": "fafnyr", "lines": Story.lamp()[due]}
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
	world.player.facing = Vector2.UP
	# Skipped, the scene may not have lit it.
	world.stage.play_story(FirstLamp.SCENE, func() -> void: world.get_tree().call_group(FirstLamp.LIT, "show"))


# --- The report's field ---------------------------------------------------------

func field_gatelamp(report: HarnessReport) -> String:
	for flame: Node2D in report.world.get_tree().get_nodes_in_group(FirstLamp.LIT):
		if not flame.is_queued_for_deletion():
			return "lit" if flame.visible else "cold"
	return ""
