extends Feature
## areas: town rooms story night
## « Ten Past Nine » in the world (TaleLamp): the lamp before the red house out at
## ten past nine every night, by the widow's snuffer (Snuffer) for whoever knows,
## and Tilly back up the street to light it, then in to her supper, whose shadows
## stand on two windows; E by the baker's cart, to watch for it (LampWatch); and
## the widow's word on it in her kitchen. Its flows are in tools/flows.d/tale_lamp.txt.

## How many seconds Tilly looks up at the window, the lamp lit, before she goes in.
const LOOKS_S := 3
## The days it was lit again and she went in, and how long she has looked up: a
## feature outlives a game, and the next begins anew (`_world`).
var _world := 0
var _lit := -1
var _in := -1
var _looking := 0
var _snuffer: Snuffer
var _supper: AnimatedSprite2D
var _how := ""


func _init() -> void:
	# The « ? » over the widow, at her stove or at her table.
	Tales.tells[TaleLamp.ID] = func(now: Dictionary, _state: Node) -> Dictionary:
		return {"asks": {"home_red_widow": {"id": "climb"}, "home_red_widow_supper": {"id": "climb"}}} if now["id"] == "climb" else {}


func flags_after() -> String:
	return "--tale"


func every_second(world: World) -> void:
	if _world != world.get_instance_id():
		_world = world.get_instance_id()
		_lit = -1
		_in = -1
	if world.map.id != "town" or _watching(world) != null:
		return
	var lamp := TaleLamp.lamp_of(world.view)
	if lamp.is_empty():
		return
	var minute := DayNight.minute_of(GameState.world.steps)
	var tonight := TaleLamp.nightly(GameState) and minute >= TaleLamp.OUT
	_lay_table(world, tonight and minute < TaleLamp.BEDTIME)
	if not tonight:
		if lamp.get("out", false):
			TaleLamp.put(lamp, DayNight.is_night(GameState.world.steps))
			lamp["out"] = false
		return
	var day := Gathering.day_of(GameState.world.steps)
	if _lit != day:
		_goes_out(world, lamp, minute, day)
	elif _in != day and minute < TaleLamp.BEDTIME:
		_goes_in(world, minute, day)


## Out at its minute, then lit by Tilly once she is there; nobody sees who did
## it before the hero has watched for it.
func _goes_out(world: World, lamp: Dictionary, minute: int, day: int) -> void:
	if is_instance_valid(_snuffer):
		return
	var tilly := _tilly(world)
	if minute >= TaleLamp.LATE or not lamp.get("out", false) and tilly == null:
		_lit = day
		return
	if not lamp.get("out", false):
		if Tales.told(TaleLamp.ID, GameState) and world.camera_rig.in_view(TaleLamp.glass(lamp)):
			_snuffer = Snuffer.new(TaleLamp.house(), TaleLamp.glass(lamp))
			_snuffer.out.connect(func() -> void: TaleLamp.put(lamp, false))
			world.view.props.add_child(_snuffer)
			return
		TaleLamp.put(lamp, false)
	if tilly == null or Npcs.near(TaleLamp.LAMP, {tilly.cell: true}):
		TaleLamp.put(lamp, true)
		lamp["out"] = false
		Sound.play("lamp_lit")
		_lit = day
		_looking = 0
		if tilly != null:
			tilly.rest_face = "up"
			tilly.look_to(Vector2i.UP)
	else:
		tilly.gather_at = TaleLamp.BESIDE


## She looks up; then in by the door, once the tale is told. Until then she waits
## there for a word of it, or goes back to her corner.
func _goes_in(world: World, minute: int, day: int) -> void:
	var tilly := _tilly(world)
	_looking += 1
	if tilly == null or _looking < LOOKS_S:
		return
	if not Tales.told(TaleLamp.ID, GameState):
		if Tales.beat(TaleLamp.ID, GameState).get("id", "") not in ["climb", "tell"]:
			tilly.gather_at = tilly.home
			tilly.rest_face = String(tilly.data["face"])
	elif tilly.cell != TaleLamp.STEP:
		tilly.gather_at = TaleLamp.STEP
	else:
		_in = day
		tilly.data = tilly.data.merged({"hours": [tilly.data["hours"][0], minute / 60.0]}, true)
		tilly.set_away(true)
		Sound.play("door", true, 1.0, -8.0)
		_lay_table(world, true)


static func _tilly(world: World) -> Npc:
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] == "tilly" and not villager.away and not villager.is_queued_for_deletion():
			return villager
	return null


## The two shadows at table, hers on the window next to the widow's.
func _lay_table(world: World, tonight: bool) -> void:
	var day := Gathering.day_of(GameState.world.steps)
	var shown := tonight and Tales.told(TaleLamp.ID, GameState) and (_in == day or _lit == day and _tilly(world) == null)
	if shown and not Tales.kept(TaleLamp.ID, "supper", GameState, false) and world.camera_rig.in_view(TaleLamp.house() + Snuffer.PANE):
		Tales.keep(TaleLamp.ID, "supper", true, GameState)
		world.messages.flash(_words()["supper"])
	if is_instance_valid(_supper):
		_supper.visible = shown
	elif shown:
		_supper = AnimatedSprite2D.new()
		_supper.sprite_frames = WorldArt.frames(Snuffer.FAMILY, "supper", 0.0 if GameState.settings.reduce_motion else 0.8)
		_supper.centered = false
		_supper.offset = -WorldArt.foot(Snuffer.FAMILY, "supper")
		_supper.position = TaleLamp.house() + Snuffer.PANE
		_supper.z_index = 6
		_supper.material = Lights.unshaded()
		world.view.props.add_child(_supper)
		_supper.play()


static func _watching(world: World) -> LampWatch:
	for node in world.get_children():
		if node is LampWatch and not node.is_queued_for_deletion():
			return node
	return null


# --- E ------------------------------------------------------------------------------

## The cart's cell E is at: the one faced or, for whoever stands in its dark, whichever
## way they look, its last.
static func _cart(world: World, cell: Vector2i) -> Vector2i:
	if world.map.id != "town" or TaleLamp.CART.has_point(cell):
		return cell
	var off := (world.player_cell - TaleLamp.DARK).abs()
	return TaleLamp.CART.end - Vector2i.ONE if maxi(off.x, off.y) <= 1 and world.folk.beside().is_empty() else cell


func prompt_at(world: World, cell: Vector2i) -> Variant:
	cell = _cart(world, cell)
	if world.map.id != "town" or not TaleLamp.CART.has_point(cell) or _watching(world) != null or not (TaleLamp.hides(GameState) or TaleLamp.too_late(GameState)):
		return null
	return world.interaction.things.as_drawn(cell)


func interact(world: World, cell: Vector2i) -> bool:
	if world.map.id == "town_tall_red":
		return _hear_the_widow(world)
	cell = _cart(world, cell)
	if world.map.id != "town" or not TaleLamp.CART.has_point(cell):
		return false
	if TaleLamp.hides(GameState) and not TaleLamp.lamp_of(world.view).is_empty():
		_watch(world)
		return true
	if TaleLamp.too_late(GameState):
		world.messages.flash(_words()["late"])
		return true
	return false


static func _words() -> Dictionary:
	return Tales.by_id(TaleLamp.ID)["words"]


func _watch(world: World) -> LampWatch:
	var first := not Tales.told(TaleLamp.ID, GameState)
	var seen: Array = Tales.kept(TaleLamp.ID, "seen", GameState, [])
	var watch := LampWatch.new()
	watch.world = world
	watch.lamp = TaleLamp.lamp_of(world.view)
	watch.sights = LampWatch.tonight(first, Gathering.day_of(GameState.world.steps), seen)
	watch.ended.connect(func(whole: bool) -> void: _watched(world, watch, whole, seen))
	world.add_child(watch)
	return watch


func _watched(world: World, watch: LampWatch, whole: bool, seen: Array) -> void:
	_how = "missed" if watch.missed else "seen" if whole else "left"
	var all := seen + watch.noted.filter(func(id: String) -> bool: return id not in seen)
	if all.size() > seen.size():
		Tales.keep(TaleLamp.ID, "seen", all, GameState)
		if all.size() == (Tales.by_id(TaleLamp.ID)["sights"] as Array).size():
			world.messages.flash(_words()["full"])
	if whole and Tales.beat(TaleLamp.ID, GameState).get("id", "") == "watch":
		Tales.go_on(TaleLamp.ID, GameState)


## The widow, by her stove or at her table, once her window has been seen.
func _hear_the_widow(world: World) -> bool:
	var by := world.folk.beside()
	var beat := Tales.beat(TaleLamp.ID, GameState)
	if beat.get("id", "") != "climb" or by.is_empty() or by["npc"]["id"] not in ["home_red_widow", "home_red_widow_supper"]:
		return false
	world.player.face(Vector2(by["side"]))
	(by["who"] as Npc).look_to(-(by["side"] as Vector2i))
	var box := DialogueBox.new()
	box.npc = {"id": "tale", "name": Text.t("The widow"), "sprite": by["npc"]["sprite"], "lines": beat["lines"]}
	world.interaction.talks.once_heard(Tales.go_on.bind(TaleLamp.ID, GameState))
	world.add_child(box)
	return true


## While they watch, nothing points anywhere; in her kitchen the arrow is at her, not
## at the door one came in by.
func lead(world: World) -> Dictionary:
	if _watching(world) != null:
		return Bearing.at_place(Tales.by_id(TaleLamp.ID)["title"], Text.t("Keep still, and look"), "", Bearing.NOWHERE)
	if world.map == null or world.map.id != "town_tall_red" or Tales.beat(TaleLamp.ID, GameState).get("id", "") != "climb":
		return {}
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if String(villager.data["id"]).begins_with("home_red_widow"):
			return Bearing.at_place(Tales.by_id(TaleLamp.ID)["title"], Tales.beat(TaleLamp.ID, GameState)["text"], world.map.id, villager.cell)
	return {}


# --- The harness ----------------------------------------------------------------------

## `--night-watch seen`: from the dark by the cart to its end, eyes on the lamp;
## `missed`: looking away as it goes; `left`: Esc half-way; a number: to that
## second of it, for a picture.
func step_night_watch(h: Harness) -> void:
	var how := h.flags.value("--night-watch")
	h.world.interaction.interact()
	var watch := _watching(h.world)
	if watch == null:
		_how = "nothing"
		return
	watch.set_process(false)
	var turn := 0
	while is_instance_valid(watch) and not watch.is_queued_for_deletion() and watch.t < 120.0:
		if how.is_valid_float() and watch.t >= float(how):
			_how = how
			break
		if how == "left" and watch.t > 20.0:
			watch.close()
			break
		var away := how == "missed" and watch.t > 40.0 and (watch.snuffer == null or is_instance_valid(watch.snuffer) and watch.snuffer.since < 1.5)
		watch.advance(0.05, Vector2.LEFT if away else Vector2.ZERO)
		if is_instance_valid(watch) and is_instance_valid(watch.snuffer):
			watch.snuffer.set_process(false)
			watch.snuffer.advance(0.05)
		# The camera goes where they lean a frame at a time.
		turn += 1
		if turn % 4 == 0:
			await h.get_tree().process_frame
	await h.get_tree().process_frame


# --- The report's fields, by name ---------------------------------------------------------

## How the watch went and what was seen in it, the lamp, and the two at table.
func field_nightwatch(report: HarnessReport) -> String:
	var world := report.world
	if world.map == null or world.map.id != "town":
		return ""
	var lamp := TaleLamp.lamp_of(world.view)
	if lamp.is_empty():
		return ""
	return "%s; lamp %s; seen %s; %s" % [_how if _how != "" else "none", "lit" if (lamp["flame"] as CanvasItem).visible else "out",
		",".join(Tales.kept(TaleLamp.ID, "seen", GameState, [])), "supper" if is_instance_valid(_supper) and _supper.visible else "no supper"]
