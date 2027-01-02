extends Feature
## areas: travel night story town
## The Puffin Stacks (Offing's `gulls`): what stands there (GullRockLayer), the puffins
## by day (PuffinColony), the night of the young ones (PufflingHunt) and the morning
## after it (PufflingDawn), on Pufflings' rules; Signe, who keeps count; and what comes
## home of it: one at the boat's prow (ProwPuffin), a slate in the village.

const SLATE_READ := "(%s, and %d of yours among them.)"


func _init() -> void:
	Tales.tells[Pufflings.TALE] = Pufflings.lead


func flags_after() -> String:
	return "--tale"


func layers() -> Dictionary[String, MapLayer]:
	return {"isle_gulls": GullRockLayer.new()}


func every_second(world: World) -> void:
	_perch()
	var colony := GullRockLayer.colony(world.view)
	if colony == null:
		return
	colony.world = world
	colony.keep()
	var out := Pufflings.out(GameState)
	if is_instance_valid(PufflingHunt.here) and (not out or PufflingHunt.here.night != Pufflings.tonight(GameState)):
		PufflingHunt.here.queue_free()
		PufflingHunt.here = null
	if out and not is_instance_valid(PufflingHunt.here):
		var hunt := PufflingHunt.new()
		hunt.world = world
		world.view.actors.add_child(hunt)


## He stands at her prow on his days, and isn't there on the others.
static func _perch() -> void:
	if not is_instance_valid(Boat.here):
		return
	var him := Boat.here.get_node_or_null("prow_puffin")
	if Pufflings.rides(GameState) and him == null:
		var puffin := ProwPuffin.new()
		puffin.name = "prow_puffin"
		puffin.boat = Boat.here
		Boat.here.add_child(puffin)
	elif him != null and not Pufflings.rides(GameState):
		him.queue_free()


static func _here(world: World) -> bool:
	return world.map.id == Offing.MAP and not world.player.aloft and Offing.box(GullRockLayer.ISLE).has_point(world.player_cell)


## Whether the stone is one to wait on: there is somebody in the box.
static func _waits(cell: Vector2i) -> bool:
	return not Pufflings.boxed(GameState).is_empty() and absi(cell.x - GullRockLayer.at(GullRockLayer.JUMP).x) <= 1 and cell.y in [GullRockLayer.at(GullRockLayer.JUMP).y, GullRockLayer.at(GullRockLayer.JUMP).y + 1]


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if world.map.id == "town" and cell == GullRockLayer.home_slate(world.view):
		return Rect2(Vector2(cell * MapView.TILE) + Vector2(-16, -22), Vector2(48, 38))
	if not _here(world):
		return null
	if _waits(cell):
		return Rect2(Vector2(GullRockLayer.at(GullRockLayer.JUMP) * MapView.TILE) - Vector2(12, 0), Vector2(40, 14))
	if is_instance_valid(PufflingHunt.here) and not PufflingHunt.here.at_hand(cell).is_empty():
		return Rect2(Vector2(cell * MapView.TILE) - Vector2(4, 8), Vector2(24, 24))
	if not world.folk.beside().is_empty():
		return null
	var colony := GullRockLayer.colony(world.view)
	var puffin := colony.beside() if colony != null and colony.world != null else null
	return colony.figure(puffin) if puffin != null else null


func interact(world: World, cell: Vector2i) -> bool:
	if world.map.id == "town" and cell == GullRockLayer.home_slate(world.view):
		world.messages.flash(Text.t(SLATE_READ) % [str(Pufflings.count(GameState)), Pufflings.back(GameState)])
		return true
	if not _here(world):
		return false
	if _waits(cell):
		_wait(world)
		return true
	if is_instance_valid(PufflingHunt.here) and PufflingHunt.here.take(cell):
		return true
	var beside := world.folk.beside()
	if not beside.is_empty():
		return beside["npc"]["id"] == Pufflings.WHO and Tales.begun(Pufflings.TALE, GameState) and _signe(world, beside)
	var colony := GullRockLayer.colony(world.view)
	var puffin := colony.beside() if colony != null and colony.world != null else null
	if puffin != null:
		colony.bow(puffin)
	return puffin != null


## Her words for where things stand; by day, supper, and the dark after it.
func _signe(world: World, beside: Dictionary) -> bool:
	var says: Dictionary = Text.doc("tale_isle_gulls")["says"]
	var npc: Dictionary = beside["npc"]
	if Tales.at(Pufflings.TALE, "count", GameState):
		return false
	world.player.face(Vector2(beside["side"]))
	if Pufflings.out(GameState):
		var many := Pufflings.boxed(GameState).size()
		_say(world, npc, says["first"] if many == 0 else says["full"] if many == Pufflings.BOX else [(says["some"][0] as String) % many])
	elif DayNight.is_night(GameState.world.steps):
		_say(world, npc, says["gone"])
	else:
		var lines: Array = says["supper"] if not Tales.told(Pufflings.TALE, GameState) else [(says["day"][0] as String) % (Pufflings.count(GameState) - 10000), says["day"][1]]
		_say(world, npc, lines, [says["stay"], says["no"]], [says["served"], says["fine"]], func(index: int) -> void:
			if index == 0:
				_till(world, Pufflings.after_supper(GameState.world.steps)))
	return true


## `lines` said by `npc`, with an answer to give where there are `choices`; `then` takes
## it once the talk is over. Under an id of its own: a talk takes its owner's quests.
static func _say(world: World, npc: Dictionary, lines: Array, choices: Array = [], replies: Array = [], then := Callable()) -> void:
	var box := DialogueBox.new()
	box.npc = npc.merged({"id": "tale", "lines": lines}, true)
	if not choices.is_empty():
		box.choices = choices
		box.replies = replies
		box.on_choice = func(index: int) -> void:
			GameState.dialogue_closed.connect(func(_who: String) -> void: then.call_deferred(index), CONNECT_ONE_SHOT)
	world.add_child(box)


## The hours gone by to `steps`, the isle drawn again round the hero.
static func _till(world: World, steps: float) -> void:
	if await world.hushed_build():
		GameState.world.steps = steps
		await world.go(world.load_map(world.map.id), world.player_cell, Passage.REDRAW)
		GameState.save_now()


## The flat stone: on to the morning with a full box; with fewer, asked first.
func _wait(world: World) -> void:
	var many := Pufflings.boxed(GameState).size()
	if many == Pufflings.BOX:
		_dawn(world)
		return
	var says: Dictionary = Text.doc("tale_isle_gulls")["says"]
	_say(world, {"id": "tale", "name": ""}, [(says["ready"] as String) % many], [says["sun"], says["others"]], ["", ""], func(index: int) -> void:
		if index == 0:
			_dawn(world))


static func _dawn(world: World) -> void:
	# What was said before it is last night's, as with a sleep (Crossing.sleep_through).
	world.messages.clear()
	var dawn := PufflingDawn.new()
	dawn.world = world
	dawn.on_done = func(stays: bool) -> void:
		await _till(world, DayNight.next_morning(GameState.world.steps) + 15.0)
		if stays:
			world.messages.log_here(Text.t("He follows you down to the boat. He has chosen the prow."))
	world.add_child(dawn)


# --- The harness ----------------------------------------------------------------

## `--gulls nights:2` (so many nights flown, days ago), `mate` (one stayed), `some:4`
## caught, `lamps` lit, `dawn` the morning begun, `throw:3` so many gone off the cliff.
func before_first_map(flags: HarnessFlags) -> void:
	for spec: String in flags.list("--gulls"):
		if spec == "mate":
			Tales.keep(Pufflings.TALE, "mate", Pufflings.tonight(GameState), GameState)
		elif spec.begins_with("nights:"):
			Tales.keep(Pufflings.TALE, "nights", range(int(spec.get_slice(":", 1))).map(func(i: int) -> Array: return [Pufflings.tonight(GameState) - 20 - i, 9]), GameState)


func step_gulls(h: Harness) -> void:
	every_second(h.world)
	for spec: String in h.flags.list("--gulls"):
		var many := int(spec.get_slice(":", 1)) if ":" in spec else 0
		match spec.get_slice(":", 0):
			"some":
				PufflingHunt.here.catch_some(many)
			"lamps":
				for cell in PufflingHunt.LAMPS:
					PufflingHunt.here.light(cell)
			"dawn":
				_dawn(h.world)
			"supper":
				await _till(h.world, Pufflings.after_supper(GameState.world.steps))
				every_second(h.world)
			"throw":
				var dawn: PufflingDawn = h.world.get_children().filter(func(child: Node) -> bool: return child is PufflingDawn)[0]
				while dawn.flown.size() < many:
					dawn.throw()
					await h.get_tree().process_frame


## Where the night stands: out.5 (still to find):box.3:flown.9:back.2:mate:queue.4:cliff.1.
func field_gulls(report: HarnessReport) -> String:
	var colony := GullRockLayer.colony(report.world.view)
	if colony == null and not Tales.begun(Pufflings.TALE, GameState) and Pufflings.flown(GameState) == 0:
		return ""
	var out := PufflingHunt.here.young.size() if is_instance_valid(PufflingHunt.here) else 0
	var cliff := report.world.get_children().filter(func(child: Node) -> bool: return child is PufflingDawn)
	return "out.%d:box.%d:flown.%d:back.%d%s%s%s%s" % [out, Pufflings.boxed(GameState).size(), Pufflings.flown(GameState), Pufflings.back(GameState),
			":mate" if Pufflings.mate(GameState) >= 0 else "", ":queue.%d" % colony.place if colony != null and colony.place >= 0 else "", ":cliff.%d" % cliff[0].flown.size() if not cliff.is_empty() else "",
			":crate" if is_instance_valid(PufflingHunt.here) and PufflingHunt.here.carries() else ""]
