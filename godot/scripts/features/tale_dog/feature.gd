extends Feature
## areas: town rooms story
## « What the Dog Knows » in the world: E on the dog, the sleeve in hand, and he is
## off after his nose (DogRun); what he digs up, carried home to whoever misses it;
## the last hole, its nine coats and who sleeps in them, there for good; and after
## that the one thing he has to show, every day. Its flows are in
## tools/flows.d/tale_dog.txt.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const ID := "dog"
const FAMILY := "tale_dog"
## How long one of them is in the air from hand to hand, and how high it goes.
const PASS_S := 0.45
const PASS_UP := 14.0
## The day's hole drawn so far, and the map it all stands on (`_world`): a feature
## outlives a game.
var _world := 0
var _drawn: Array[String] = []
var _heap: Sprite2D
var _run: DogRun
var _heel: DogHeel


func _init() -> void:
	Tales.tells[ID] = _step


func flags_after() -> String:
	return "--tale"


## Out of a house he was left before, he is by the door.
func placed(folk: Array, map_id: String) -> Array:
	if map_id != "town" or _stands() != "home":
		return folk
	return folk.map(func(one: Dictionary) -> Dictionary:
		return one.merged({"x": GameState.world.cell.x + 1, "y": GameState.world.cell.y}, true) if one["id"] == "town_dog" else one)


## While they are carried home: to whom next, over whose heads the « ? » is, and how
## many are back.
static func _step(now: Dictionary, state: GameStateScript) -> Dictionary:
	if now["id"] != "home":
		return {}
	var owners: Array = Tales.by_id(ID)["people"]
	var left := owners.filter(func(who: String) -> bool:
		return Catalog.one(Tales.by_id(ID)["things"], who, "owner")["id"] not in Tales.kept(ID, "home", state, []))
	var out := {"asks": {}, "progress": "%d/%d" % [owners.size() - left.size(), owners.size()]}
	for who: String in left:
		out["asks"][who] = {"id": now["id"]}
	return out if left.is_empty() else out.merged({"with": left[0]})


func every_second(world: World) -> void:
	var come := _world != world.view.get_instance_id()
	if come:
		_world = world.view.get_instance_id()
		_drawn.clear()
	if world.map.id != "town" or not Tales.begun(ID, GameState):
		return
	var told := Tales.told(ID, GameState)
	# Filled in again once it is told.
	for i in 0 if told else _up():
		_lay(world, "hole", _cell(_tale()["things"][i]["cell"]))
	if told or _stands() in ["den", "tell"]:
		_make_den(world)
	var dog := _dog(world)
	if dog == null or is_instance_valid(_run):
		return
	if _stands() == "home" and not is_instance_valid(_heel):
		_heel = DogHeel.new()
		_heel.world = world
		_heel.dog = dog
		world.add_child(_heel)
	elif _stands() == "den":
		_wait_at(dog, _den() + Vector2i.LEFT, come)
	elif told:
		var fresh := int(Tales.kept(ID, "shown", GameState, -1)) != _today()
		if fresh:
			_wait_at(dog, _spot() + Vector2i.LEFT, come)
		if not is_instance_valid(_heap):
			_heap = _put(world, "heap" if fresh else "hole", _spot())


func _tale() -> Dictionary:
	return Tales.by_id(ID)


static func _stands() -> String:
	return Tales.beat(ID, GameState).get("id", "")


static func _today() -> int:
	return Gathering.day_of(GameState.world.steps)


## How many he has dug up: all of them once he is past it.
func _up() -> int:
	return int(Tales.kept(ID, "dug", GameState, 0)) if _stands() == "nose" else (_tale()["things"] as Array).size()


static func _cell(pair: Array) -> Vector2i:
	return Vector2i(int(pair[0]), int(pair[1]))


func _den() -> Vector2i:
	return Tales.cell(Catalog.one(_tale()["beats"], "den"))


## Where today's is.
func _spot() -> Vector2i:
	var spots: Array = _tale()["spots"]
	return _cell(spots[_today() % spots.size()])


static func _dog(world: World) -> Npc:
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] == "town_dog" and not villager.away and not villager.is_queued_for_deletion():
			return villager
	return null


## He goes there and stays; he is there already for a hero just `come`, or while nobody sees.
static func _wait_at(dog: Npc, at: Vector2i, come: bool) -> void:
	if dog.gather_at == at:
		return
	dog.gather_at = at
	dog.rest_face = "right"
	if come or not dog.world.camera_rig.in_view(dog.position, 32.0) and not dog.world.camera_rig.in_view(MapView.center(at), 32.0):
		dog.place_at(at)


# --- What lies on the ground --------------------------------------------------------

func _put(world: World, piece: String, at: Vector2i) -> Sprite2D:
	var out := WorldArt.sprite(FAMILY, piece)
	# Drawn from the top of its cell, so whoever stands in it stands on it.
	out.position = Vector2(at * MapView.TILE) + Vector2(8, 1)
	out.offset.y += 12.0
	world.actors.add_child(out)
	return out


func _lay(world: World, piece: String, at: Vector2i) -> void:
	if "%s %s" % [piece, at] not in _drawn:
		_drawn.append("%s %s" % [piece, at])
		_put(world, piece, at)


## The coats, and the one who sleeps in them.
func _make_den(world: World) -> void:
	if "den" in _drawn:
		return
	_drawn.append("den")
	var coats := _put(world, "coats", _den())
	var figure := Pets.sheet("cat", 0, "ginger")
	var kitten := AnimatedSprite2D.new()
	kitten.sprite_frames = Figures.frames(figure)
	kitten.offset = Vector2(0, Figures.lift(figure))
	kitten.position = Vector2(0, 7)
	coats.add_child(kitten)
	kitten.play(Figures.pick(kitten.sprite_frames, "sleep", "down"))
	MapLayer.block(world.view, _den())


# --- E ------------------------------------------------------------------------------

func prompt_at(world: World, cell: Vector2i) -> Variant:
	return world.interaction.things.as_drawn(cell) if world.map.id == "town" and Tales.told(ID, GameState) and cell == _den() else null


func interact(world: World, cell: Vector2i) -> bool:
	if not Tales.begun(ID, GameState):
		return false
	var told := Tales.told(ID, GameState)
	if told and world.map.id == "town" and cell == _den():
		var lines: Array = _tale()["den"]["after"]
		world.messages.flash(lines[_today() % lines.size()])
		return true
	var by := world.folk.beside()
	# His last hole is the tale's to read, though he stands over it.
	if by.is_empty() or Tales.looked_at(world.map.id, cell, GameState) != "":
		return false
	if by["npc"]["id"] == "town_dog":
		if told:
			return _show(world, by["who"])
		if _stands() == "nose" and not is_instance_valid(_run) and not by["who"].unmarked:
			_follow(world, by["who"])
		else:
			_stroke(world, by["who"])
		return true
	return _give_back(world, by)


## The sleeve under his nose, and off he goes.
func _follow(world: World, dog: Npc) -> void:
	dog.unmarked = true
	world.messages.flash(_tale()["words"]["smells"])
	_next_thing(world, dog)


## E on him while he is at it: a hand on his head, as on the hero's own beast.
static func _stroke(world: World, dog: Npc) -> void:
	world.player.face(dog.position - world.player.position)
	world.player.drawing.reach()
	PetLight.heart(dog, Vector2(0, -24))
	Sound.play("skill_docked", true, 1.0, Pet.VOICE_DB)


func _next_thing(world: World, dog: Npc) -> void:
	var thing: Dictionary = _tale()["things"][_up()]
	_run = DogRun.new()
	_run.world = world
	_run.dog = dog
	_run.to = _cell(thing["cell"])
	_run.waits.connect(func() -> void: world.messages.flash(_tale()["words"]["waits"]))
	_run.dug.connect(func() -> void: _dug(world, dog, thing))
	world.add_child(_run)


func _dug(world: World, dog: Npc, thing: Dictionary) -> void:
	Tales.keep(ID, "dug", _up() + 1, GameState)
	_lay(world, "hole", _cell(thing["cell"]))
	_come_up(world, thing["id"], _cell(thing["cell"]))
	world.messages.flash(thing["line"])
	if _up() < (_tale()["things"] as Array).size():
		# He is off again once it has been looked at.
		world.get_tree().create_timer(1.7, false).timeout.connect(func() -> void:
			if is_instance_valid(dog) and _stands() == "nose" and not is_instance_valid(_run):
				_next_thing(world, dog))
		return
	world.messages.flash(_tale()["words"]["all"])
	dog.look_to(DogRun.side(world.player.position - dog.position))
	Tales.go_on(ID, GameState)
	_all_home()


## Up out of the earth, over the hole while it is looked at, and into the hero's bag.
func _come_up(world: World, piece: String, at: Vector2i) -> void:
	Sound.play("pickup", true)
	var thing := _held(world, piece, Vector2(at * MapView.TILE) + Vector2(8, 1))
	var up := thing.create_tween()
	up.tween_property(thing, "position:y", thing.position.y - 22.0, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	up.tween_interval(1.0)
	up.tween_callback(_pass.bind(thing, world.player))


## One of them in the air at `at`, before everybody.
static func _held(world: World, piece: String, at: Vector2) -> Sprite2D:
	var thing := WorldArt.sprite(FAMILY, piece)
	thing.position = at
	thing.offset.y += 12.0
	thing.z_index = 20
	thing.material = Lights.unshaded()
	# It passes from hand to hand while a talk holds the world.
	thing.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	world.actors.add_child(thing)
	return thing


## Over to `who`, in an arc, and gone into their hands.
static func _pass(thing: Sprite2D, who: Node2D) -> void:
	var from := thing.position
	var way := thing.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	way.tween_method(func(share: float) -> void:
		if is_instance_valid(who):
			thing.position = (from.lerp(who.position + Vector2(0, -16), share) - Vector2(0, sin(share * PI) * PASS_UP)).round(), 0.0, 1.0, PASS_S)
	way.tween_callback(thing.queue_free)


## What was dug up of theirs, back in their hands.
func _give_back(world: World, by: Dictionary) -> bool:
	if _stands() not in ["nose", "home"]:
		return false
	var things: Array = _tale()["things"]
	var home: Array = Tales.kept(ID, "home", GameState, [])
	for i in _up():
		if things[i]["owner"] != by["npc"]["id"] or things[i]["id"] in home:
			continue
		world.player.face(Vector2(by["side"]))
		(by["who"] as Npc).look_to(-(by["side"] as Vector2i))
		_pass(_held(world, things[i]["id"], world.player.position + Vector2(0, -16)), by["who"])
		if is_instance_valid(_heel):
			_heel.look_off()
		var box := DialogueBox.new()
		box.npc = {"id": "tale", "name": by["npc"]["name"], "sprite": by["npc"]["sprite"], "lines": [things[i]["said"]]}
		world.interaction.talks.once_heard(func() -> void:
			Tales.keep(ID, "home", Tales.kept(ID, "home", GameState, []) + [things[i]["id"]], GameState)
			_all_home())
		world.add_child(box)
		return true
	return false


func _all_home() -> void:
	if _stands() == "home" and (Tales.kept(ID, "home", GameState, []) as Array).size() == (_tale()["things"] as Array).size():
		Tales.go_on(ID, GameState)
		if is_instance_valid(_heel):
			_heel.leave()


## The day's one thing: there, or nothing more before tomorrow (his own line then).
func _show(world: World, dog: Npc) -> bool:
	if int(Tales.kept(ID, "shown", GameState, -1)) == _today() or dog.cell != _spot() + Vector2i.LEFT:
		return false
	Tales.keep(ID, "shown", _today(), GameState)
	if is_instance_valid(_heap):
		_heap.texture = WorldArt.texture(FAMILY, "hole")
	Sound.play("pickup", true)
	var shows: Array = _tale()["shows"]
	world.messages.flash(shows[_today() % shows.size()])
	# Home on his own feet: let go of where he stood, his next pace was across the village.
	dog.gather_at = Npc.NOWHERE
	dog.head_back()
	return true


# --- The harness ----------------------------------------------------------------------

## `--dog-nose 3`: after him till so many are dug up, the hero on his heels;
## `last`: all but the sixth dug up before.
func step_dog_nose(h: Harness) -> void:
	var world := h.world
	var count := int(h.flags.value("--dog-nose"))
	if h.flags.value("--dog-nose") == "last":
		count = (_tale()["things"] as Array).size()
		Tales.keep(ID, "dug", count - 1, GameState)
	var dog := _dog(world)
	if dog == null:
		return
	world.player.position = dog.position + Vector2(0, 20)
	_follow(world, dog)
	var until := GameClock.seconds() + 170.0
	while _up() < count and GameClock.seconds() < until:
		await h.get_tree().physics_frame
		if is_instance_valid(_run) and is_instance_valid(_run.dog):
			world.player.position = _run.dog.position + Vector2(0, 20)


## What he has dug up, what is home again, and where he is off to.
func field_nose(report: HarnessReport) -> String:
	if report.world.map == null or not Tales.begun(ID, GameState):
		return ""
	return "dug %d; home %s; %s" % [_up(), ",".join(Tales.kept(ID, "home", GameState, [])),
		"running" if is_instance_valid(_run) else "shown" if int(Tales.kept(ID, "shown", GameState, -1)) == _today() else "still"]
