class_name CollarFeature
extends Feature
## areas: story night town +town-age*
## The old kings' collar once it is off Fafnyr (Leash), in the world: the morning's
## question on the square (CollarMorning), him on his chain by the old tower and the
## village about it (CollarLayer, Leash.hushed), and the evening it comes off
## (CollarEvening). `--collar` and the report's collar=, its flows in
## tools/flows.d/collar.txt.

const STAGE := "collar"

## The day the hero left the question for another morning.
var _not_yet := -1
var _setting := false


func flags_after() -> String:
	return "--sit"


## `--collar hand`: the night over and the collar in the hero's hands; `kept`: on him.
func before_first_map(flags: HarnessFlags) -> void:
	var state := flags.value("--collar")
	if state == "":
		return
	for id: String in [Bells.dawn_id(), Bells.collar_id(), Finale.HAND] + ([Finale.LEASH] if state == "kept" else []):
		GameState.mark_seen(id)


func layers() -> Dictionary[String, MapLayer]:
	return {STAGE: CollarLayer.new()}


static func stage(world: World) -> SitStage:
	var on := SitFeature.stage(world)
	return on if on is CollarMorning or on is CollarEvening else null


## The question once the world is free: no fight, no screen, nothing left to show of the
## night, and never of a night that is only told (Retell). A harness run meets it only
## when it asks.
func every_second(world: World) -> void:
	if _setting or GameState.told != "" or Screen.holds() > 0 or world.foes.in_fight() or world.player.dead or stage(world) != null \
			or (world.harness and not HarnessFlags.given().has("--collar")) or not (world.harness or GameState.reveals.is_empty()) \
			or not Leash.due(world.map.id, GameState.progression, GameState.world.steps) or _not_yet == Gathering.day_of(GameState.world.steps):
		return
	_setting = true
	_not_yet = Gathering.day_of(GameState.world.steps)
	await world.hushed_build(true)
	await world.go(world.load_map(Leash.TOWN), Town.square() + Vector2i(0, 4), Passage.CUT)
	_setting = false
	_stand(world, CollarMorning.new())


static func _stand(world: World, made: SitStage) -> void:
	made.name = STAGE
	made.world = world
	made.add_to_group("decor")
	world.view.actors.add_child(made)


## Fafnyr with nothing on him, stood `at` on the map. SummitBeast hands its chains over a
## call late, and SitBeast drops them at once: in a tween's own turn they would be gone
## before they are handed over, so he is made in a frame's.
static func loose(world: World, at: Vector2) -> SitBeast:
	await world.get_tree().process_frame
	var beast := SitBeast.new()
	beast.tied = false
	beast.position = at
	world.view.actors.add_child(beast)
	return beast


## Either part over: the village drawn again as it is now and, the collar `kept`, a look
## at where he lies.
static func over(world: World, kept: bool) -> void:
	stage(world).hold_hero(false)
	GameState.save_now()
	await world.hushed_build(true)
	await world.go(world.load_map(Leash.TOWN), world.player_cell, Passage.CUT if kept else Passage.REDRAW)
	if kept:
		# The scene's stage goes with the old map, a frame later, and gives the HUD back.
		await world.get_tree().process_frame
		var tour := preload("res://scripts/reveal_screen.gd").new()
		tour.world = world
		tour.stops = [{"at": CollarLayer.FEET + Vector2(0, -36), "low": true}.merged(Leash.words()["morning"]["lies"])]
		world.add_child(tour)


func placed(folk: Array, map_id: String) -> Array:
	if not Finale.leashed(GameState.progression):
		return folk
	return Leash.hushed(folk, Catalog.place_name(map_id) == Catalog.place_name(Leash.TOWN), [Homecoming.MORVAX] if Homecoming.choice_due(GameState.progression, GameState.settlement) else [])


static func _by_him(world: World, cell: Vector2i) -> bool:
	return world.map.id == Leash.TOWN and Leash.BED.has_point(cell) and CollarLayer.dragon_of(world.view) != null and stage(world) == null


func prompt_at(world: World, cell: Vector2i) -> Variant:
	return Rect2(CollarLayer.FEET + Vector2(-44, -72), Vector2(88, 72)) if _by_him(world, cell) else null


func interact(world: World, cell: Vector2i) -> bool:
	if not _by_him(world, cell):
		return false
	if not Leash.may_come_off(GameState.world.steps):
		world.messages.flash(Leash.by_day(Gathering.day_of(GameState.world.steps)))
		return true
	var him := CollarLayer.dragon_of(world.view)
	# The question holds the world, and he turns his head all the same.
	him.process_mode = Node.PROCESS_MODE_ALWAYS
	_turns(him)
	var said: Dictionary = Leash.words()["evening"]
	var box := DialogueBox.new()
	box.npc = {"id": STAGE, "name": said["name"], "lines": said["lines"]}
	box.choices = said["choices"]
	box.replies = ["", said["not_yet"]]
	var off := [false]
	box.on_choice = func(index: int) -> void: off[0] = index == 0
	box.tree_exited.connect(func() -> void:
		if not world.is_inside_tree() or not is_instance_valid(him):
			return
		him.process_mode = Node.PROCESS_MODE_INHERIT
		if off[0]:
			_stand(world, CollarEvening.new())
		else:
			await him.plays_out("turns_back")
			him.rests("looks_far"), CONNECT_ONE_SHOT)
	world.add_child(box)
	return true


static func _turns(him: CollarDragon) -> void:
	if him.play == "sleeps":
		await him.plays_out("wakes", 0.1)
	await him.plays_out("turns", 0.1)
	him.rests("waits")


# --- The report's fields, by name ---------------------------------------------

func field_collar(report: HarnessReport) -> String:
	var progression := GameState.progression
	var state := "leashed" if Finale.leashed(progression) else "off" if Finale.OFF in progression.story_seen else "thrown" if Finale.THROWN in progression.story_seen \
		else "hand" if Finale.in_hand(progression) else ""
	var on := stage(report.world)
	var him := CollarLayer.dragon_of(report.world.view)
	var quiet := state == "leashed" and report.world.soundscape.hushed
	return " ".join([state] + ([on.says()] if on != null else []) + ([him.play] if him != null else []) + (["talk:stops"] if quiet else []))
