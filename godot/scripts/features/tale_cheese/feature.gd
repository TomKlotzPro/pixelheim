extends Feature
## areas: town story quest
## The Cheese That Got Away: the two beats of Bram's tale that its data can't
## play (Tales; assets/data/tale_cheese.json) - the chase through the village
## (CheeseChase) and the evening the cheese is opened (CheeseTasting) - and what
## it leaves (CheeseProps): the Cheese Roll, from the cradle by the shrine, any
## day, and with half the village on the sixth of a season.

## Daylight, in minutes of the day: nobody rolls a cheese in the dark.
const LIGHT := [6 * 60, 20 * 60]
var _seen := 0


func flags_after() -> String:
	return "--tale"


func layers() -> Dictionary[String, MapLayer]:
	return {"tale_cheese": CheeseProps.new()}


## Ana's road begins where the cheese does: she keeps to it a little further on,
## out of reach of the wheel and of the cradle after it.
func placed(folk: Array, map_id: String) -> Array:
	if map_id != "town" or not (Tales.at(CheeseStage.ID, "chase", GameState) or CheeseProps.raced()):
		return folk
	return folk.map(func(who: Dictionary) -> Dictionary: return who.merged({"x": 22}, true) if who["id"] == "villager_ana" and who["x"] == 16 else who)


func every_second(world: World) -> void:
	if world.map.id != "town" or world.view == null or GameState.progression.prologue != Prologue.DONE or GameState.progression.bells != Bells.NONE:
		return
	var stage := CheeseStage.on(world.view)
	if stage == null:
		stage = _laid(world)
	if stage != null:
		stage.world = world
		stage.keep()


## The tale's next scene, laid where nobody is looking: Bram is by the shrine once
## the hero has turned their back on him. Only the evening's table comes all the
## same, after a few seconds, for one who waits for it on the square.
func _laid(world: World) -> CheeseStage:
	var evening := Tales.at(CheeseStage.ID, "open", GameState)
	var seen := world.camera_rig.in_view(CheeseTasting.TABLE if evening else CheeseChase.START, 40.0) \
		or world.get_tree().get_nodes_in_group("npcs").any(func(villager: Npc) -> bool:
			return villager.data["id"] == "villager_bram" and not villager.away and world.camera_rig.in_view(villager.position, 16.0))
	_seen = _seen + 1 if seen else 0
	if seen and (_seen < 4 or not evening and world.player.position.distance_to(CheeseChase.START) > 120.0) \
			or world.player.position.distance_to(CheeseTasting.TABLE) < 24.0:
		return null
	var stage := CheeseStage.lay(world.view)
	if stage is CheeseTasting and seen:
		(stage as CheeseTasting).called(world)
	_seen = 0
	return stage


## The cradle's new wheel, for the race.
static func _rolls(world: World) -> bool:
	return world.map.id == "town" and CheeseProps.raced() and CheeseStage.on(world.view) == null and DayNight.minute_of(GameState.world.steps) in range(LIGHT[0], LIGHT[1]) \
		and world.player.position.distance_to(MapView.center(CheeseProps.CRADLE)) < 30.0


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if world.map.id != "town":
		return null
	var stage := CheeseStage.on(world.view)
	if stage != null and stage.world != null and stage.prompt() != null:
		return stage.prompt()
	if _rolls(world):
		return CheeseProps.over(CheeseProps.CRADLE, "cradle")
	return CheeseProps.over(CheeseProps.SLATE, "slate") if cell == CheeseProps.SLATE and CheeseProps.raced() else null


func interact(world: World, cell: Vector2i) -> bool:
	if world.map.id != "town":
		return false
	var stage := CheeseStage.on(world.view)
	if stage != null and stage.world != null and stage.use():
		return true
	if _rolls(world):
		_race(world)
		return true
	if cell == CheeseProps.SLATE and CheeseProps.raced():
		world.messages.flash(CheeseProps.reads_slate())
		return true
	return false


## The wheel itself, while it runs and till it is stood up.
func lead(world: World) -> Dictionary:
	var chase := CheeseStage.on(world.view) as CheeseChase if world.map.id == "town" else null
	# A race is over at the foot of the slope: nothing left to catch.
	if chase == null or chase.step not in (["rolls"] if chase.race else ["rolls", "ends"]):
		return {}
	var out := Bearing.at_place("", Text.t("Catch that cheese!"), "town", Packs.cell_of(chase.wheel_at()))
	out.merge({"place": ""}, true)
	return out


static func _race(world: World) -> CheeseChase:
	var chase := CheeseChase.new()
	chase.race = true
	chase.world = world
	world.view.actors.add_child(chase)
	chase.heave()
	return chase


# --- The harness ------------------------------------------------------------------

## `--cheese <how well>[@<what it meets>]`: the wheel pushed and run after by one
## who keeps to the streets, so much of the time (1: all of it, and dives at it),
## as far as that, or to its end and past Bram's word.
func step_cheese(h: Harness) -> void:
	var world := h.world
	every_second(world)
	var asked := h.flags.value("--cheese").split("@")
	var chase := CheeseStage.on(world.view) as CheeseChase
	if chase != null:
		chase.heave()
	elif CheeseProps.raced():
		chase = _race(world)
	else:
		push_error("--cheese: no wheel to push here (--tale cheese:chase, or cheese:told)")
		return
	var skill := float(asked[0])
	var until := asked[1] if asked.size() > 1 else ""
	var hero := world.player
	var curve := chase.run.curve
	# How far down the course they are themselves.
	var ran := 0.0
	for frame in 60 * 100:
		await h.get_tree().process_frame
		if not is_instance_valid(chase) or chase.step == "told" or Screen.holds() > 0 or until != "" and until in chase.met or chase.race and chase.ended != "" and ran >= chase.run.far - 40.0:
			break
		while ran < chase.run.far and hero.position.distance_to(curve.sample_baked(ran + 2.0)) < 26.0:
			ran += 2.0
		# On it, they keep to its side.
		var to := curve.sample_baked(minf(ran, chase.run.along + 2.0) if chase.ended == "" else ran) - hero.position
		if chase.ended != "" and ran >= chase.run.far - 8.0:
			to = chase._bram.position + Vector2(-24, 0) - hero.position
			# Over the bridge by its middle.
			if to.x > 48.0 and hero.position.x < 70.0 * 16:
				var middle := 20.5 * 16 - hero.position.y
				to = Vector2(0, middle) if absf(middle) > 5.0 else Vector2(to.x, 0)
		if skill >= 1.0 and chase.step == "rolls" and chase.prompt() != null:
			chase.use()
		hero.scripted_dir = to.normalized() if chase.step in ["rolls", "ends"] and to.length() > 4.0 and fmod(chase.run.seconds + frame / 60.0 * float(chase.ended != ""), 1.0) < skill else Vector2.ZERO
	hero.scripted_dir = Vector2.ZERO


func field_cheese(report: HarnessReport) -> String:
	var stage := CheeseStage.on(report.world.view)
	# The street is cleared once nobody sees it: how it ended is still known.
	var ended := String(Tales.kept(CheeseStage.ID, "ended", GameState, ""))
	return (stage.describe() if stage != null else "told " + ended if ended != "" else "") + (" best %d" % int(Tales.kept(CheeseStage.ID, "best", GameState, 0)) if CheeseProps.raced() else "")
