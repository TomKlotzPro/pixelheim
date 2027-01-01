extends Feature
## areas: town quest
## A hand lent, once a day to each who could use one (Hands): something of theirs lies
## ready where they work (HandsThings), E on it asks, and the job is played there
## (HandJob). How it went is said, paid and thanked for.

const NODE := "hand_job"

## The last one's grade and pay, for the report.
var _went := ""


func flags_after() -> String:
	return "--thanks"


func layers() -> Dictionary[String, MapLayer]:
	return {"hands": HandsThings.new(), "forge_made": ForgeMade.new(), "quay_pile": QuayPile.new()}


static func playing(world: World) -> HandJob:
	return world.get_node_or_null(NODE) as HandJob


func needs(state: Node) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row: Dictionary in Hands.jobs():
		if Hands.there(row["id"], state) and not Hands.lent(row["id"], state) and Post.reachable(row["who"], state.progression, state.settlement, state.world.discovered):
			var need := {"id": "hand:" + row["id"], "kind": "hand", "who": row["who"], "says": row["says"], "pays": Hands.pays(row["id"], Afternoons.GOOD, state), "worth": Needs.worth("hand"), "taken": false}
			if row.has("stands"):
				need.merge({"mapId": row["mapId"], "cell": Vector2i(int(row["stands"]["x"]), int(row["stands"]["y"]))})
			out.append(need)
	return out


## Whose thing lies away from where they live stands by it all that day.
func placed(folk: Array, map_id: String) -> Array:
	for row: Dictionary in Hands.jobs():
		if row.has("stands") and row["mapId"] == map_id and Hands.there(row["id"], GameState):
			folk = folk.map(func(npc: Dictionary) -> Dictionary:
				return npc if npc["id"] != row["who"] else npc.merged(row["stands"], true).merged({"wander": false, "evening": {}}, true))
	return folk


func lead(world: World) -> Dictionary:
	var job := playing(world)
	return job.lead() if job != null and not job.over else {}


## The job whose thing lies on `cell` or under the hero's feet, "" for none.
func _at(world: World, cell: Vector2i) -> String:
	for row: Dictionary in Hands.jobs():
		if HandsThings.spot(row["id"], world.map) in [cell, world.player_cell] and Hands.there(row["id"], GameState):
			return row["id"]
	return ""


func prompt_at(world: World, cell: Vector2i) -> Variant:
	var job := playing(world)
	if job != null:
		var target := job.target() if not job.over else Rect2()
		return target if target.has_area() else null
	var id := _at(world, cell)
	return Rect2(Vector2(HandsThings.spot(id, world.map)) * MapView.TILE, Vector2(MapView.TILE, MapView.TILE)) if id != "" else null


func interact(world: World, cell: Vector2i) -> bool:
	var job := playing(world)
	if job != null:
		# Done, and not yet paid: it isn't asked for twice.
		return job.over or job.press()
	var id := _at(world, cell)
	if id == "":
		return false
	var row := Hands.job(id)
	var box := DialogueBox.new()
	if Hands.lent(id, GameState):
		box.npc = _whose(row, row["enough"])
	else:
		var order: String = load(Hands.JOBS % id).order(row)
		box.npc = _whose(row, row["asks"] if not GameState.settlement.hands.has(id) else order if order != "" else row["again"])
		box.choices = [Text.t("Lend a hand"), Text.t("Not now")]
		box.on_choice = func(index: int) -> void:
			if index == 0:
				start.call_deferred(world, id)
	world.add_child(box)
	return true


static func _whose(row: Dictionary, line: String) -> Dictionary:
	return Npcs.by_id(row["who"], []).merged({"id": "hand", "lines": [line]}, true)


func start(world: World, id: String, bot := false) -> HandJob:
	# What another day's left standing makes room.
	var before := world.get_node_or_null(^"hand_done")
	if before != null:
		before.name = "hand_gone"
		before.queue_free()
	var job: HandJob = load(Hands.JOBS % id).new()
	job.name = NODE
	job.world = world
	job.row = Hands.job(id)
	job.from = HandsThings.spot(id, world.map)
	job.bot = bot
	job.ended.connect(_ended.bind(world, job))
	world.messages.flash(job.row["how"])
	world.add_child(job)
	job.go()
	return job


func _ended(grade: int, world: World, job: HandJob) -> void:
	var row := job.row
	await world.get_tree().create_timer(0.2 if grade == Afternoons.MISSED else 1.2, false).timeout
	if not is_instance_valid(world):
		return
	if is_instance_valid(job):
		job.name = "hand_done"
		job.done()
	if grade == Afternoons.MISSED:
		return
	var gold := Hands.lend(row["id"], grade, GameState)
	_went = "%s %s +%d" % [row["id"], ["poor", "good", "superb"][grade], gold]
	Sound.play("quest_done" if grade == Afternoons.SUPERB else "gather")
	while Screen.holds() > 0:
		await world.get_tree().process_frame
	var box := DialogueBox.new()
	box.npc = _whose(row, row["ends"][grade])
	# The purse as it is paid: seen over the hero once the talk is over, unless the
	# world goes with it.
	box.tree_exited.connect(func() -> void:
		if is_instance_valid(world) and world.is_inside_tree():
			world.fx.show_gains({"gold": gold}, world.player.global_position + WorldFx.OVER_HERO, true, true))
	world.add_child(box)


# --- The harness ------------------------------------------------------------------

## `--hand forge:lent`: already lent today; `forge.hinge:superb`, a hinge of today's on the wall.
func before_first_map(flags: HarnessFlags) -> void:
	_went = ""
	var today := Gathering.day_of(GameState.world.steps)
	for said: String in flags.list("--hand"):
		var graded := ["poor", "good", "superb"].find(said.get_slice(":", 1))
		if graded >= 0:
			Forging.keep(said.get_slice(":", 0).get_slice(".", 1), graded, today, GameState.settlement.hands)
		elif said.ends_with(":lent"):
			GameState.settlement.hands[said.get_slice(":", 0)] = today


## `--hand forge:play`: begun at once, for the keys; `:bot`, played by itself to its end,
## `:bot:9` for the nine first seconds.
func step_hand(h: Harness) -> void:
	var said := h.flags.value("--hand")
	if said.get_slice(":", 1) not in ["play", "bot"]:
		return
	await h.get_tree().create_timer(1.2).timeout
	var job := start(h.world, said.get_slice(":", 0), said.get_slice(":", 1) == "bot")
	if job.bot:
		var whole := said.get_slice_count(":") < 3
		var till := GameClock.seconds() + (150.0 if whole else float(said.get_slice(":", 2)))
		while is_instance_valid(job) and not job.over and GameClock.seconds() < till:
			await h.get_tree().physics_frame
		if whole:
			await h.get_tree().create_timer(2.0).timeout


# --- The report's fields, by name ---------------------------------------------

func field_hand(report: HarnessReport) -> String:
	if report.world.map == null:
		return ""
	if playing(report.world) != null:
		return "%s played" % playing(report.world).row["id"]
	if _went != "":
		return _went
	var ready: PackedStringArray = []
	for row: Dictionary in Hands.jobs():
		var at := HandsThings.spot(row["id"], report.world.map)
		if at != HandJob.NOWHERE and Hands.there(row["id"], GameState):
			ready.append("%s %s@%d,%d" % [row["id"], "lent" if Hands.lent(row["id"], GameState) else "waits", at.x, at.y])
	return " ".join(ready)
