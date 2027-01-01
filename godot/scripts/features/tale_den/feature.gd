extends Feature
## areas: town story quest night rooms
## The Night Guard, Pip and Nell's club (the tale "den", assets/data/tale_den.json):
## its three trials, each a node of its own that lives while it is played (the lava
## course, hide and seek, the goose's green), the watch kept in the den, and hide
## and seek again at dusk for whoever is on the list. The rules are NightGuard's.
## A trial is begun from its start whenever one comes back to it: nothing of one is
## saved. `--den` and the report's den= are beside this script.

static var trials := {"stones": LavaCourse, "seek": HideAndSeek, "feather": GooseGreen, "watch": NightWatch}
## When Nell plays again, in hours, and what of the den E meets on its wall.
const DUSK := {"hours": [17, 21]}

## The trial being played, null for none.
static var trial: Node2D
## Those of the two the town hasn't got today.
static var elsewhere: Array[String] = []


## After `--tale`, which says the beat.
func flags_after() -> String:
	return "--tale"


func layers() -> Dictionary[String, MapLayer]:
	return {"night_guard": NightGuardLayer.new()}


func placed(folk: Array, map_id: String) -> Array:
	if map_id == "town":
		var ids := folk.map(func(who: Dictionary) -> String: return who["id"])
		elsewhere.assign([NightGuard.PIP, NightGuard.NELL].filter(func(id: String) -> bool: return id not in ids))
	return NightGuard.placed(folk, map_id, GameState)


func every_second(world: World) -> void:
	_see_to(world)


func stepped(world: World) -> void:
	_see_to(world)


func _see_to(world: World) -> void:
	if is_instance_valid(trial) and trial.is_inside_tree():
		return
	trial = null
	if world.map.id not in ["town", NightGuard.ROOM] or Screen.holds() > 0:
		return
	_stand(world)
	var beat: String = Tales.due(NightGuard.ID, GameState).get("id", "")
	if trials.has(beat) and not NightGuard.stands(GameState).is_empty() and world.map.id == (NightGuard.ROOM if beat == "watch" else "town"):
		begin(world, trials[beat].new())


static func begin(world: World, played: Node2D) -> void:
	trial = played
	trial.set("world", world)
	trial.name = "den_trial"
	trial.add_to_group("decor")
	world.actors.add_child(trial)


## The two of them where the beat has them, on foot if anybody is looking.
static func _stand(world: World) -> void:
	var where := NightGuard.stands(GameState)
	for id: String in where:
		var spot: Array = where[id]
		var child := Guards.one(world, id)
		if child == null:
			if not spot.is_empty() and spot[0] == world.map.id and (id not in elsewhere or world.map.id == NightGuard.ROOM):
				world.folk.walk_in(NightGuard.there(Npcs.by_id(id, []), spot), spot[1])
			continue
		# Wanted in the village this afternoon (Afternoons): that first.
		if child.data.get("afternoon", false):
			continue
		var seen := world.camera_rig.in_view(child.position, MapView.TILE)
		if spot.is_empty() or spot[0] != world.map.id:
			# Off down the hatch, or hidden.
			child.data = child.data.merged({"wander": false, "hours": [0, 0]}, true)
			child.gather_at = NightGuardLayer.HATCH + Vector2i.DOWN
			if not seen or child.cell == child.gather_at:
				child.set_away(true)
		elif child.home != spot[1] or child.data.get("hours", []) != [0, 24]:
			child.data = NightGuard.there(child.data, spot)
			child.home = spot[1]
			child.rest_face = spot[2]
			if child.away:
				child.set_away(false, spot[1])
			elif not seen or not world.map.is_walkable(spot[1]):
				child.place_at(spot[1])
			child.gather_at = spot[1]


# --- E ----------------------------------------------------------------------------------

func prompt_at(world: World, cell: Vector2i) -> Variant:
	if world.map == null or cell == Things.NOWHERE:
		return null
	if is_instance_valid(trial):
		var met: Variant = trial.call("prompt_at", cell)
		if met != null:
			return met
	if at_hatch(world, cell):
		return Rect2(Vector2(NightGuardLayer.HATCH * MapView.TILE) + Vector2(-5, -2), Vector2(26, 18))
	var drawn := on_wall(world, cell)
	return Rect2(NightGuardLayer.HANGS[drawn] - Vector2(8, 24), Vector2(16, 14)) if drawn != "" else null


func interact(world: World, cell: Vector2i) -> bool:
	if is_instance_valid(trial) and trial.call("interact", cell):
		return true
	if at_hatch(world, cell):
		if NightGuardLayer.open():
			var spawn := Homes.room(NightGuard.ROOM).spawn
			world.departure.use_portal({"kind": "map", "mapId": NightGuard.ROOM, "x": spawn.x, "y": spawn.y})
		else:
			world.messages.flash(Guards.cry("shut"))
		return true
	var drawn := on_wall(world, cell)
	if drawn != "":
		world.messages.flash(Tales.by_id(NightGuard.ID)["drawn"][drawn])
		return true
	return _asked_again(world)


static func at_hatch(world: World, cell: Vector2i) -> bool:
	return world.map.id == "town" and GameState.town_tier() >= 2 and NightGuardLayer.HATCH in [cell, world.player_cell]


## The drawing on the den's wall over the `cell` faced; two hang over each: the
## newest, then the other while one stands there.
static func on_wall(world: World, cell: Vector2i) -> String:
	if world.map.id != NightGuard.ROOM or cell.y != 1:
		return ""
	var near := ""
	var far := 12.0
	for what in NightGuardLayer.hung():
		var at: Vector2 = NightGuardLayer.HANGS[what]
		var off := absf(at.x - world.player.position.x) + (0.0 if at.y > 40 else 0.5)
		if off < far:
			near = what
			far = off
	return near


## Nell at dusk, once one is on the list: hide and seek, once a day.
func _asked_again(world: World) -> bool:
	var beside := world.folk.beside()
	var today := Gathering.day_of(GameState.world.steps)
	if beside.is_empty() or beside["npc"]["id"] != NightGuard.NELL or world.map.id != "town" or not Tales.told(NightGuard.ID, GameState) \
			or not Crowd.about(DUSK, DayNight.minute_of(GameState.world.steps)) or Tales.kept(NightGuard.ID, "played", GameState, -1) == today:
		return false
	world.player.face(Vector2(beside["side"]))
	(beside["who"] as Npc).look_to(-(beside["side"] as Vector2i))
	var box := DialogueBox.new()
	box.npc = (beside["npc"] as Dictionary).merged({"id": "tale", "lines": [Guards.cry("again")]}, true)
	box.choices = [Guards.cry("yes"), Guards.cry("no")]
	box.replies = ["", Guards.cry("fine")]
	box.on_choice = func(index: int) -> void:
		Tales.keep(NightGuard.ID, "played", today, GameState)
		if index == 0:
			begin(world, HideAndSeek.new())
	world.add_child(box)
	return true


# --- The harness --------------------------------------------------------------------------

## `--den` plays the trial under way as somebody good at it would (`well`), or
## `badly` once first, so many seconds at the most; `again`: E beside Nell.
func step_den(h: Harness) -> void:
	const MOST_S := 40.0
	if h.flags.value("--den") == "again":
		h.world.player.position = Guards.one(h.world, NightGuard.NELL).position + Vector2(0, MapView.TILE)
		h.world.player.face(Vector2.UP)
		await h.get_tree().physics_frame
		await h.get_tree().physics_frame
		h.world.interaction.interact()
		return
	_see_to(h.world)
	var since := GameClock.played()
	while is_instance_valid(trial) and trial.is_inside_tree() and not trial.is_queued_for_deletion() and GameClock.played() - since < MOST_S:
		trial.call("played_by", h.flags.value("--den"))
		await h.get_tree().physics_frame


## The trial under way, and what of it is done.
func field_den(report: HarnessReport) -> String:
	if is_instance_valid(trial) and trial.is_inside_tree():
		return String(trial.call("describe"))
	if report.world.map != null and report.world.map.id == NightGuard.ROOM:
		return "drawn:" + ",".join(NightGuard.drawn(GameState))
	return "best:%s" % Tales.kept(NightGuard.ID, "best", GameState) if Tales.kept(NightGuard.ID, "best", GameState) != null else ""
