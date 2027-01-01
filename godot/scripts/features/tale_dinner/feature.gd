extends Feature
## areas: town story rooms night field +overworld*
## Snikt comes to dinner (SniktDinner has the rules): his lessons at his rock, the
## walk from the gate, the dinner as the hero comes in, and what stays - his chair
## at the inn with now and then a biscuit on it, the spoons on the wall, a sign by a
## camp. Flows in tools/flows.d/tale_dinner.txt.

const CHAIR := Vector2i(17, 7)
const BISCUIT := "dinner_biscuit"


func layers() -> Dictionary[String, MapLayer]:
	return {"spoon_sign": SpoonSign.new(), "snikt_rock": SniktRock.new()}


func every_second(world: World) -> void:
	if Screen.holds() > 0 or world.map == null or world.has_meta("dinner") or world.player.dead:
		return
	if world.map.id == "town":
		_wait_in_town(world)
	elif world.map.id == SniktDinner.INN:
		if SniktDinner.plays(GameState):
			_dine(world)
		else:
			_biscuit(world)
	elif world.map.id == "blackiron" and not world.foes.in_fight():
		# The lessons begin of themselves as he has said yes.
		if Tales.at(SniktDinner.ID, "lessons", GameState) and SniktDinner.taught(GameState).is_empty() and _him(world) != null and _near(world):
			_teach(world)


static func _him(world: World) -> Npc:
	for node in world.get_tree().get_nodes_in_group("npcs"):
		var one := node as Npc
		if one.data["id"] == SniktDinner.WHO and not one.is_queued_for_deletion() and not one.away:
			return one
	return null


static func _near(world: World) -> bool:
	return _him(world).position.distance_to(world.player.position) < 48.0


static func _teach(world: World) -> void:
	var lesson := DinnerLesson.new()
	lesson.world = world
	world.add_child(lesson)


## He comes to the gate at his hour though the hero was in the village already,
## out of sight; and walks once he has been spoken to.
func _wait_in_town(world: World) -> void:
	var at := SniktDinner.waits(GameState)
	var him := _him(world)
	if at == Npc.NOWHERE:
		if him != null and not world.camera_rig.in_view(him.position, world.TILE):
			him.queue_free()
		return
	if him == null:
		if not world.camera_rig.in_view(MapView.center(at), world.TILE):
			world.folk.stand_one(Npcs.by_id(SniktDinner.WHO, []).merged({"mapId": "town", "x": at.x, "y": at.y, "face": "down", "wander": false}, true))
	elif Tales.at(SniktDinner.ID, "road", GameState) and DinnerWalk.of(world) == null:
		world.add_child(DinnerWalk.new(world, him))


## The table laid and everybody at it, or the room drawn again so; then it begins.
func _dine(world: World) -> void:
	var there := world.get_tree().get_nodes_in_group("npcs").any(func(one: Npc) -> bool: return one.data.has("outside") and not one.is_queued_for_deletion())
	if not there:
		world.set_meta("dinner", true)
		await world.hushed_build(true)
		world.remove_meta("dinner")
		world.go(world.load_map(SniktDinner.INN), SniktDinner.DOORSTEP, Passage.CUT)
		return
	var scene := DinnerScene.new()
	scene.world = world
	world.add_child(scene)


# --- What stays ------------------------------------------------------------------------

static func _week() -> int:
	return SniktDinner.since(GameState) / SniktDinner.EVERY


## One left for the hero between two of his evenings.
static func _has_biscuit() -> bool:
	return Tales.told(SniktDinner.ID, GameState) and not SniktDinner.laid_now(GameState) and SniktDinner.since(GameState) > 0 and int(Tales.kept(SniktDinner.ID, "biscuit", GameState, -1)) != _week()


func _biscuit(world: World) -> void:
	var there := world.view.actors.get_node_or_null(BISCUIT)
	if there == null and _has_biscuit():
		var sprite := WorldArt.sprite(DinnerStage.FAMILY, "biscuit")
		var root := MapLayer.stand_on(world.view, sprite, CHAIR, Vector2(8, 5))
		root.name = BISCUIT
		Relief.dress(root)


static func _chair_here(world: World, cell: Vector2i) -> bool:
	return world.map.id == SniktDinner.INN and cell == CHAIR and Tales.told(SniktDinner.ID, GameState) and not SniktDinner.laid_now(GameState)


static func _sign_here(world: World, cell: Vector2i) -> bool:
	return world.view.has_meta(SpoonSign.META) and world.view.get_meta(SpoonSign.META) == cell


func prompt_at(world: World, cell: Vector2i) -> Variant:
	return Rect2(Vector2(cell * MapView.TILE) - Vector2(4, 16), Vector2(24, 30)) if _chair_here(world, cell) or _sign_here(world, cell) else null


func interact(world: World, cell: Vector2i) -> bool:
	var words: Dictionary = SniktDinner.words()["supper"]
	if _sign_here(world, cell):
		world.messages.flash(words["sign"])
		return true
	if _chair_here(world, cell):
		var biscuit := world.view.actors.get_node_or_null(BISCUIT)
		if biscuit == null or not _has_biscuit():
			world.messages.flash(words["chair"])
			return true
		biscuit.queue_free()
		Tales.keep(SniktDinner.ID, "biscuit", _week(), GameState)
		world.messages.flash(GameState.questing.pay({"xp": 10}, words["biscuit"]))
		Sound.play("item_use")
		return true
	# He has a question, and nothing else to hand over.
	var beside := world.folk.beside()
	if beside.is_empty() or (beside["who"] as Npc).data["id"] != SniktDinner.WHO or world.map.id == "town" or SniktDinner.asks(GameState).is_empty() or Talks.changes_hands(SniktDinner.WHO):
		return false
	_teach(world)
	return true


# --- The report's field ------------------------------------------------------------------

## What he was taught, what waits to be shown, how far his walk is, what the scene
## says, or that it asks, and what is worn and was brought.
func field_dinner(report: HarnessReport) -> String:
	var world := report.world
	var out: PackedStringArray = []
	var taught := SniktDinner.taught(GameState)
	if not taught.is_empty():
		out.append("taught " + ",".join(taught.keys().map(func(id: String) -> String: return "%s:%s" % [id, taught[id]])))
	if Tales.kept(SniktDinner.ID, "new", GameState, "") != "":
		out.append("new " + Tales.kept(SniktDinner.ID, "new", GameState, ""))
	var walk := DinnerWalk.of(world)
	if walk != null:
		out.append("walk %d %s" % [int(100 * walk.gone / walk._length()), walk.said])
	for node in world.get_children():
		if node is DinnerStage:
			out.append("scene " + (node as DinnerStage).now())
	if world.map != null and world.map.id == SniktDinner.INN:
		out.append("seated %d" % world.get_tree().get_nodes_in_group("npcs").filter(func(one: Npc) -> bool: return String(one.data["id"]).begins_with(SniktDinner.GUEST) and one.seated() and one.position == one.place_of(one.home) and not one.is_queued_for_deletion()).size())
		var hats := world.find_children("napkin_hat*", "Node2D", true, false).size()
		if hats > 0:
			out.append("hats %d" % hats)
		for brought in world.view.actors.find_children("bring_*", "Node2D", false, false):
			out.append(String(brought.name))
		if world.view.actors.has_node(BISCUIT):
			out.append("biscuit")
	if world.view != null and world.view.has_meta(SpoonSign.META):
		out.append("sign %s" % world.view.get_meta(SpoonSign.META))
	return "; ".join(out)


## `--manners come_in=knock,talk=joke`: taught so.
func flags_after() -> String:
	return "--tale"


func before_first_map(flags: HarnessFlags) -> void:
	for given in flags.list("--manners"):
		var taught := SniktDinner.taught(GameState).merged({given.get_slice("=", 0): given.get_slice("=", 1)}, true)
		if given.begins_with("new="):
			Tales.keep(SniktDinner.ID, "new", given.get_slice("=", 1), GameState)
		else:
			Tales.keep(SniktDinner.ID, "taught", taught, GameState)
