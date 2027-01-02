extends Feature
## areas: travel story quest
## « Return to Sender » in the world (TaleBoat): the boat sat in, which drifts out and
## comes home; the mast through the town (MastScene); Old Pike on the jetty at dawn and
## the first sail with him (PikeAboard). Its flows are in tools/flows.d/tale_boat.txt.

const PIKE_AT := Vector2(504, 490)
## And of an evening, among the nets, out of the boat's own reach.
const SITS_AT := Vector2(504, 440)
var _pike: BoatFolk


func flags_after() -> String:
	return "--tale"


func every_second(world: World) -> void:
	_listen(world)
	if world.map.id == "mirefen":
		_pike_away(world)
	if world.map.id != Offing.BAY or GameState.progression.prologue != Prologue.DONE or GameState.progression.bells != Bells.NONE:
		return
	_see_the_mast(world)
	var waits := TaleBoat.pike_is_down(GameState) and _aboard() == null
	var at := SITS_AT if TaleBoat.owned(GameState) else PIKE_AT
	# Never where the hero stands.
	if waits and not is_instance_valid(_pike) and world.player.position.distance_to(at) > 15.0:
		_pike = BoatFolk.stands(world.actors, "pike", at, "right").waits()
	elif not waits and is_instance_valid(_pike) and (_aboard() != null or not world.camera_rig.in_view(_pike.position, 24.0)):
		_pike.queue_free()


func _see_the_mast(world: World) -> void:
	var scene := MastScene.on(world.view)
	if scene == null:
		if Tales.at(TaleBoat.ID, "mast", GameState):
			scene = MastScene.new()
			scene.world = world
			world.view.actors.add_child(scene)
	elif scene.step == "done" and scene.unseen() or scene.step == "asks" and not Tales.at(TaleBoat.ID, "mast", GameState):
		scene.clear()
	else:
		scene.keep()


static func _pike_away(world: World) -> void:
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] == TaleBoat.PIKE and villager.away != TaleBoat.pike_is_down(GameState) and not world.camera_rig.in_view(villager.position, 24.0):
			villager.set_away(not villager.away)


# --- E ------------------------------------------------------------------------------

func _by_pike(world: World) -> bool:
	return is_instance_valid(_pike) and BoatFolk.waits_by(world.player)


## Beside her, and she isn't to be got into: her stern to read.
static func _by_her() -> bool:
	return is_instance_valid(Boat.here) and Boat.here.in_reach() and not TaleBoat.boards(GameState)


func prompt_at(world: World, _cell: Vector2i) -> Variant:
	if world.map.id != Offing.BAY:
		return null
	var scene := MastScene.on(world.view)
	if scene != null and scene.prompt() != null:
		return scene.prompt()
	if _by_pike(world):
		return _pike.drawn()
	return Boat.here.figure() if _by_her() else null


func interact(world: World, _cell: Vector2i) -> bool:
	if world.map.id != Offing.BAY:
		return false
	var scene := MastScene.on(world.view)
	if scene != null and scene.use():
		return true
	if _by_pike(world):
		if Tales.at(TaleBoat.ID, "lesson", GameState):
			_talk(world, TaleBoat.PIKE, MastScene.words()["pike"], _cast_off.bind(world))
		elif Tales.told(TaleBoat.ID, GameState):
			_ask_round(world)
		else:
			_talk(world, TaleBoat.PIKE, MastScene.words()["after_sail"].slice(1))
		return true
	if _by_her():
		var says := "his_hours" if Tales.beat(TaleBoat.ID, GameState).get("id", "") == "lesson" else "stern" if TaleBoat.rigged(GameState) or Tales.begun(TaleBoat.ID, GameState) else "mast_gone"
		world.messages.flash(MastScene.words()[says])
		return true
	return false


## E at sea with him aboard: nowhere but at the jetty, and he says so.
func out_at_sea(_world: World) -> bool:
	var aboard := _aboard()
	if aboard != null:
		aboard.refuses()
	return aboard != null


## Of an evening: three times round the bell with him, or a while beside him.
func _ask_round(world: World) -> void:
	var asked: Dictionary = MastScene.words()["evening"]
	var box := _talk(world, TaleBoat.PIKE, asked["lines"])
	box.on_choice = func(index: int) -> void:
		if index == 0:
			world.interaction.talks.once_heard(_cast_off.bind(world))


func _talk(world: World, who: String, lines: Array, heard := Callable()) -> DialogueBox:
	var box := DialogueBox.new()
	var evening: Dictionary = MastScene.words()["evening"]
	if lines == evening["lines"]:
		box.choices = evening["choices"].map(func(option: Dictionary) -> String: return option["label"])
		box.replies = evening["choices"].map(func(option: Dictionary) -> String: return option["line"])
	box.npc = Npcs.by_id(who, []).merged({"id": "tale", "lines": lines}, true)
	if heard.is_valid():
		world.interaction.talks.once_heard(heard)
	world.add_child(box)
	return box


## The hero at the tiller and Pike in the bow.
func _cast_off(world: World) -> void:
	if not is_instance_valid(Boat.here) or not TaleBoat.boards(GameState):
		return
	# From wherever on the jetty he was spoken to.
	world.player.position = MapView.center(Offing.JETTY)
	Boat.here.board()
	if Boat.here.phase != Boat.BOARDS:
		return
	_pike.queue_free()
	var aboard := PikeAboard.new()
	aboard.boat = Boat.here
	if Tales.told(TaleBoat.ID, GameState):
		aboard.race = BellRound.new()
	Boat.here.add_child(aboard)


static func _aboard() -> PikeAboard:
	if is_instance_valid(Boat.here):
		for child in Boat.here.get_children():
			if child is PikeAboard and not child.is_queued_for_deletion():
				return child
	return null


func stepped(world: World) -> void:
	_listen(world)


## The boat's own word that the hero is out of her, heard once a boat.
func _listen(world: World) -> void:
	if is_instance_valid(Boat.here) and not Boat.here.came_ashore.is_connected(_ashore):
		Boat.here.came_ashore.connect(_ashore.bind(world))
		Boat.here.left_at_sea.connect(_rows_home.bind(world))


## The hero gone from her at sea (the map's travel): he brings her back, and says when he
## may be found again. Tom thought the tale broken, with him gone and nobody let into her.
func _rows_home(world: World) -> void:
	if _aboard() != null:
		world.messages.flash(MastScene.words()["rows_home" if Tales.told(TaleBoat.ID, GameState) else "rows_home_early"])


func _ashore(world: World) -> void:
	if Tales.at(TaleBoat.ID, "sit", GameState):
		Tales.go_on(TaleBoat.ID, GameState)
		GameState.save_now()
		_talk(world, "saltmere_brin", MastScene.words()["back"])
		return
	var aboard := _aboard()
	if aboard == null:
		return
	aboard.queue_free()
	if aboard.race != null:
		_talk(world, TaleBoat.PIKE, [_counted(aboard)])
	elif aboard.lesson.now() == "home":
		_pike = BoatFolk.stands(world.actors, "pike", PIKE_AT, "right").waits()
		Tales.go_on(TaleBoat.ID, GameState)
		GameState.save_now()
		_talk(world, TaleBoat.PIKE, MastScene.words()["after_sail"])
	else:
		_talk(world, TaleBoat.PIKE, [MastScene.words()["early"]])


## What he has counted, the best of it kept, and the fare he pays for that.
static func _counted(aboard: PikeAboard) -> String:
	var said: Dictionary = MastScene.words()["raced"]
	if not aboard.homeward():
		return said["left"]
	var strokes := ceili(aboard.race.seconds)
	var best := int(Tales.kept(TaleBoat.ID, "strokes", GameState, 0))
	if best > 0 and strokes >= best:
		return said["not"] % [strokes, best]
	Tales.keep(TaleBoat.ID, "strokes", strokes, GameState)
	GameState.questing.pay({"gold": 1}, "")
	return said["best" if best > 0 else "first"] % strokes


func lead(world: World) -> Dictionary:
	if world.map == null:
		return {}
	var aboard := _aboard()
	if aboard != null:
		var to: Array = [Offing.BAY, Offing.JETTY] if aboard.homeward() else [Offing.MAP, SailLesson.OUT] if aboard.race == null and aboard.lesson.now() == "out" else ["", Bearing.NOWHERE]
		return Bearing.at_place(Tales.by_id(TaleBoat.ID)["title"], aboard.asks(), to[0], to[1])
	var scene := MastScene.on(world.view) if world.map.id == Offing.BAY else null
	return scene.lead() if scene != null else {}


# --- The harness ----------------------------------------------------------------------

## `--mast hush`: the mast through the town, everybody asked in time; `greet`: nobody;
## `duck`: nobody, and the hero beside him, ducking; a number: as `greet`, to that
## second of it, for a picture.
func step_mast(h: Harness) -> void:
	var world := h.world
	every_second(world)
	var how := h.flags.value("--mast")
	var scene := MastScene.on(world.view)
	if scene == null:
		push_error("--mast: no mast here (--tale boat:mast)")
		return
	scene.step = "goes"
	scene.set_process(false)
	var t := 0.0
	while scene.step == "goes" and t < 120.0 and not (how.is_valid_float() and t >= float(how)):
		if how == "hush":
			for i in scene.walk.folk.size():
				scene.hush(i)
		world.player.position = scene.walk.at() + Vector2(0, 26)
		world.player.dodging = how == "duck"
		scene.advance(0.05)
		t += 0.05
		if int(t * 20.0) % 4 == 0:
			await h.get_tree().process_frame
	world.player.dodging = false
	scene._behind.queue_redraw()
	scene._before.queue_redraw()
	if how.is_valid_float():
		return
	while scene.step != "done":
		await h.get_tree().process_frame


## `--lesson`: aboard with Old Pike, each thing done as he asks it, and home; the tale
## told, of an evening, three times round the bell.
func step_lesson(h: Harness) -> void:
	var world := h.world
	Boat.keep(world)
	every_second(world)
	_listen(world)
	_cast_off(world)
	var aboard := _aboard()
	if aboard == null:
		push_error("--lesson: nobody to take out (--tale boat:lesson, before eleven)")
		return
	var until := h.flags.value("--lesson")
	for tick in 60 * 60:
		await h.get_tree().physics_frame
		if not is_instance_valid(aboard) or aboard.is_queued_for_deletion() or aboard.lesson.now() == until:
			break
		if Boat.here.phase != Boat.SAILS:
			continue
		var at := Boat.here.position
		Boat.here.full_asked = aboard.lesson.now() == "full"
		match "home" if aboard.homeward() else "bell" if aboard.race != null else aboard.lesson.now():
			"bell":
				# Flatter than a round: the shore is near behind the bell.
				var off := (PikeAboard.in_bay(Boat.here) - BellRound.BELL) * Vector2(1.0, 1.6)
				world.player.scripted_dir = ((off.orthogonal().normalized() - off.normalized() * clampf((off.length() - 64.0) / 30.0, -1.0, 1.0)) / Vector2(1.0, 1.6)).normalized()
			"out":
				world.player.scripted_dir = Vector2.DOWN
			"with":
				world.player.scripted_dir = Vector2.RIGHT
			"against", "full":
				# By the south, where there is room: right about, a machine's last decimal chose the side.
				world.player.scripted_dir = Vector2(-1.0, 0.25).normalized()
			"round":
				world.player.scripted_dir = Vector2.from_angle(Boat.here.heading + 1.2)
			"home":
				var to := Packs.middle(Offing.MOORED + ReachPlane.origin(Offing.BAY) - ReachPlane.origin(world.map.id)) - at
				world.player.scripted_dir = to.normalized() if to.length() > 50.0 else Vector2.ZERO
				if to.length() <= 50.0 and world.player.scripted_dir == Vector2.ZERO:
					Boat.here.land()
	world.player.scripted_dir = Vector2.ZERO


# --- The report's fields, by name ---------------------------------------------------------

## The mast's walk and the lesson, where either is on.
func field_mast(report: HarnessReport) -> String:
	var scene := MastScene.on(report.world.view)
	if scene != null:
		return "mast %s: %d mornings, %d bonks, %d ducked" % [scene.step, scene.walk.greeted, scene.walk.bonks, scene.walk.ducked]
	var aboard := _aboard()
	return "lesson %s" % aboard.lesson.now() if aboard != null else ""
