class_name DanceScreen
extends Screen
## areas: town story
## Ulla's dance, danced (DanceSteps, tale_dance.json's `dance`): the world is held,
## chalk shows where the feet go next, a ring closes as the beat comes, and the
## direction keys step on it, E turns about, a click steps that way. A step missed
## costs nothing but dignity: the figure goes on. Three parts: a lesson, the feast
## (Ulla's walk to Fenwick, then the square joining in), and the dance led again.
## Left with Esc nothing has happened: it is there to begin again.

## The middle between the two who face each other, before the fountain (map
## pixels); each starts NEAR it, a step is STEP.
const AXIS := Vector2(650, 456)
const NEAR := 11.0
const STEP := 16.0
const STEP_S := 0.22
## How long an about turn takes, and its four looks.
const TURN_S := 0.42
const ROUND := ["right", "down", "left", "up"]
const PACE := 70.0
## Words: so many letters a second, never less nor longer.
const LETTERS := 19.0
const WORDS_S := Vector2(1.5, 5.0)
const OVER := Vector2(0, -36)
## The beats before a figure, while its chalk is laid: this many, and on to the next strong one.
const COUNT_IN := 3.0
## Those who join stand in rows behind, beside and before the three, so far apart,
## wherever the square has room for them and their steps, the nearest places first;
## whoever is right of the middle dances the other way round.
const ROWS := [0, 36, 72, -46, -82, -118]
const APART := 26.0
const ACROSS := 6
const MOST := 24
const BUCKET := Rect2(-9, -16, 18, 18)
## Who leaves a counter to come and dance, after the second figure, and the inn's
## door, which Sela comes out by.
const FROM_WORK := ["innkeeper", "smith", "shopkeeper", "mayor", "elder", "alchemist_vex"]
const INN_DOOR := Vector2(648, 326)
const WIDE := 330.0
## The way she takes across the square, from the middle: nobody stands in it.
const LANE := Rect2(-70, -90, 184, 152)
## And for two alone, round the middle.
const ROOM := Rect2(-72, -48, 144, 100)
## For two alone the camera comes this much closer.
const CLOSER := 5.0 / 3.0
## Her lantern from the wall, put down out of their steps.
const LAMP := Vector2(14, 47)
const LAMP_REACH := 104.0
## And before the whole square, little ones along the fountain's rim, two more
## lit after each figure (Tilly lit the square for that dance, she says): the
## floor is the warmer for everybody who comes. They burn till one leaves the map.
const RIM: Array[Vector2] = [Vector2(-7, -65), Vector2(3, -65), Vector2(-17, -68), Vector2(13, -68), Vector2(-27, -75), Vector2(23, -75)]
## The fountain's foot: what stands on its rim is drawn over it from there.
const RIM_FOOT := -42.0
const RIM_REACH := 168.0
const GLOW := Color("ffcf7a")

## One frame of this screen: what its script waits on, so that nothing of it
## outlives it.
signal frame

var world: World
## "lesson_1".. or "feast" (the tale's beats), or "again" with its `variant`.
var part := ""
var variant := {}
## A run that dances by itself: "well" or "badly" (`--dance`), "" for the hands'.
static var bot := ""
## What the report says: where it is, and the steps of it so far.
var doing := ""
var worths: Array = []
var joined := 0

var _beats := 0.0
var _delta := 0.0
var _skip := false
var _over := false
## Everybody dancing: {npc (null for the hero), home, side (1: as the hero, -1:
## mirrored), cell, from, to, t, turn}.
var _dancers: Array[Dictionary] = []
var _hero := {}
var _people: Array[Npc] = []
var _brought: Array[Npc] = []
var _ringers: Array[Npc] = []
var _set_down: Array[Vector2] = []
var _left: Array[Node] = []
var _pool: PointLight2D
var _burning := 0
var _chalk: Node2D
var _ring: Sprite2D
var _call: Label
var _keys: Control
## The figure on: its moves, the beat its first step is on, beats a step, and the
## step the hero is at, and those led by the tune.
var _figure := ""
var _from := 0.0
var _pace := 2.0
var _at := 0
var _led := 0
var _marks: Array = []


func _is_scene() -> bool:
	return true


func _open() -> void:
	layer = 4
	_put_hud_aside()
	_say_keys(Text.t("{key:interact}  next      Esc  leave"))
	world.camera_rig.follows = false
	world.camera_rig.camera.process_mode = Node.PROCESS_MODE_ALWAYS
	world.lights.process_mode = Node.PROCESS_MODE_ALWAYS
	_chalk = Node2D.new()
	_chalk.material = Lights.unshaded()
	world.view.ground.add_child(_chalk)
	_ring = Sprite2D.new()
	_ring.material = Lights.unshaded()
	_ring.hide()
	# Over the hero, who stands in front of a step away from us.
	_ring.z_index = 5
	world.view.ground.add_child(_ring)
	_left.append_array([_chalk, _ring])
	for node in get_tree().get_nodes_in_group("npcs"):
		var villager := node as Npc
		if RevealScreen.comes(villager) and not villager.data.has("lies_in") and villager.position.distance_to(AXIS) < 420.0:
			_take(villager)
	Sound.play_track(DanceSteps.TRACK)
	if part == "feast":
		_feast()
	elif part == "again":
		_again()
	else:
		_lesson()


## `villager` moved by hand from now on, as a tour's are.
func _take(villager: Npc) -> void:
	villager.process_mode = Node.PROCESS_MODE_ALWAYS
	if villager.data.has("ring"):
		# The ring has its own dance, and goes on with it.
		_ringers.append(villager)
		return
	villager.set_process(false)
	villager.set_physics_process(false)
	villager.sync_to_physics = false
	villager.unmarked = true
	villager.fete = part != "lesson_1"
	_people.append(villager)


func _who(id: String) -> Npc:
	var found := _people.filter(func(one: Npc) -> bool: return one.data["id"] == id)
	return found[0] if not found.is_empty() else null


## Whoever must be there, out of wherever they are (Fenwick, with Greyhold's
## water): gone again with the screen.
func _call_in(id: String, at: Vector2) -> Npc:
	var there := _who(id)
	for node in get_tree().get_nodes_in_group("npcs"):
		# On their way here, still.
		if there == null and (node as Npc).data["id"] == id and not node.is_queued_for_deletion() and not (node as Npc).away:
			there = node
			_take(there)
	if there == null:
		there = preload("res://scripts/npc.gd").new()
		there.world = world
		there.data = TaleDanceFeature.person(id).merged({"mapId": world.map.id, "x": Packs.cell_of(at).x, "y": Packs.cell_of(at).y, "wander": false}, true)
		there.sync_to_physics = false
		there.add_to_group("decor")
		world.actors.add_child(there)
		_brought.append(there)
		_take(there)
	_stand(there, at)
	return there


## Without his yoke and his buckets, as he is at home.
func _unburden(fenwick: Npc) -> void:
	if fenwick.data["sprite"] == "fenwick":
		fenwick.sprite.sprite_frames = Figures.frames(Figures.villager("home_fenwick"))


## Out of her way, and then a good look.
func _part(one: Npc, by: Array, look: Vector2i) -> void:
	await _walk(one, by, 0.7)
	one.look_to(look)


func _lamp(at: Vector2, up := 0.0) -> Sprite2D:
	var lamp := Sprite2D.new()
	lamp.texture = WorldArt.texture("garrison", "lamp_lit")
	lamp.material = Lights.unshaded()
	lamp.centered = false
	lamp.offset = Vector2(-4, -12 + up)
	lamp.position = at
	world.actors.add_child(lamp)
	return lamp


func _set_lamp() -> void:
	var lamp := _lamp(AXIS + LAMP)
	lamp.add_child(Lights.make(Vector2(0, -6), LAMP_REACH, Lights.LAMP, Lights.LAMP_ENERGY, true))
	_left.append(lamp)


## Two more along the rim, and the one pool they all make a little warmer.
func _light_up() -> void:
	if _pool == null:
		_pool = Lights.make(AXIS + Vector2(0, -24), RIM_REACH, Lights.LAMP, 0.0, true)
		_pool.add_to_group("decor")
		world.actors.add_child(_pool)
	for i in range(_burning, mini(_burning + 2, RIM.size())):
		_lamp(AXIS + Vector2(RIM[i].x, RIM_FOOT), RIM[i].y - RIM_FOOT).add_to_group("decor")
		_burning += 1
	_pool.set_meta("energy", Lights.LAMP_ENERGY * 1.4 * _burning / RIM.size())
	Sound.play("lamp_lit", false, 1.0 + 0.05 * _burning, -8.0)


func _stand(villager: Npc, at: Vector2) -> void:
	villager.position = at
	villager.reset_physics_interpolation()


# --- The three parts -------------------------------------------------------------

func _lesson() -> void:
	var lesson: Dictionary = DanceSteps.words()["lessons"][part]
	var ulla := _call_in(TaleDanceFeature.ULLA, AXIS + Vector2(NEAR, 0))
	var loras := _call_in(TaleDanceFeature.LORAS, AXIS + Vector2(-82, -32))
	_look_at(AXIS + Vector2(0, -14), world.camera_rig.near(CLOSER))
	_dance_with(ulla)
	_set_lamp()
	loras.look_to(Vector2i.RIGHT)
	var aside := 0
	for one: Npc in _people:
		if one not in [ulla, loras] and ROOM.has_point(one.position - AXIS):
			var to := AXIS + Vector2(64, 14 + 22 * aside)
			_part(one, [Vector2(to.x, one.position.y), to], Vector2i.LEFT)
			aside += 1
	for line: Array in lesson["opens"]:
		await _say(ulla if line[0] == "u" else loras, line[1])
	var said := {"well": 0, "badly": 0}
	for i: int in lesson["figures"].size():
		await _dance(lesson["figures"][i], lesson["pace"])
		if i < lesson["figures"].size() - 1:
			var how := "well" if DanceSteps.share(_marks) > 0.6 else "badly"
			await _say(ulla, lesson[how][said[how] % lesson[how].size()])
			said[how] += 1
	for line: Array in lesson["ends"]:
		await _say(ulla if line[0] == "u" else loras, line[1])
	Tales.go_on(TaleDanceFeature.ID, GameState)
	close()


## The feast: across the whole square to the one who carries the water.
func _feast() -> void:
	var words: Dictionary = DanceSteps.words()
	var scene: Dictionary = words["scene"]
	var ulla := _call_in(TaleDanceFeature.ULLA, AXIS + Vector2(60, -34))
	var fenwick := _call_in(TaleDanceFeature.FENWICK, AXIS + Vector2(-42, 32))
	var loras := _call_in(TaleDanceFeature.LORAS, AXIS + Vector2(-56, -52))
	loras.look_to(Vector2i.RIGHT)
	_hero_to(AXIS + Vector2(44, -16), Vector2.LEFT)
	ulla.look_to(Vector2i.LEFT)
	# His yoke shows from the front.
	fenwick.look_to(Vector2i.DOWN)
	_look_at(AXIS + Vector2(40, -10), _near())
	var in_the_way: Array = []
	for one: Npc in _people:
		if one in [ulla, fenwick, loras]:
			continue
		if LANE.has_point(one.position - AXIS):
			in_the_way.append(one)
		else:
			one.look_to(Vector2i((ulla.position - one.position).sign()))
	# Into a row at the front, each to the nearest of its places.
	in_the_way.sort_custom(func(a: Npc, b: Npc) -> bool: return a.position.x < b.position.x)
	for i in in_the_way.size():
		_part(in_the_way[i], [AXIS + Vector2(22 * (i % 4) - 30, LANE.end.y + 16 * floori(i / 4.0))], Vector2i.UP)
	await _say(ulla, scene["ready"])
	_look_at(AXIS + Vector2(-20, -10), _near(), 3.0)
	# Straight as a rule, a step to the beat.
	await _walk(ulla, [AXIS + Vector2(40, 4), fenwick.position + Vector2(34, 0)])
	ulla.look_to(Vector2i.LEFT)
	await _wait(0.8)
	await _say(ulla, scene["put_down"])
	await _say(fenwick, scene["order"])
	await _wait(0.9)
	await _say(ulla, scene["no"])
	_unburden(fenwick)
	fenwick.look_to(Vector2i.RIGHT)
	for side: int in [-14, 12]:
		var bucket := Sprite2D.new()
		bucket.texture = WorldArt.texture("things", "bucket")
		bucket.centered = false
		bucket.offset = -WorldArt.foot("things", "bucket")
		bucket.position = fenwick.position + Vector2(side, 12)
		world.actors.add_child(bucket)
		_left.append(bucket)
		_set_down.append(bucket.position)
	Sound.play("bucket_fill", false, 1.0, -4.0)
	await _say(fenwick, scene["takes"])
	_walk(ulla, [AXIS + Vector2(NEAR, 0)])
	_hero_to(AXIS + Vector2(-NEAR - 26, 0), Vector2.RIGHT)
	await _walk(fenwick, [AXIS + Vector2(-NEAR, 0)])
	_look_at(AXIS, _near())
	_add(ulla, AXIS + Vector2(NEAR, 0), -1)
	_add(fenwick, AXIS + Vector2(-NEAR, 0), 1)
	_hero = _add(null, AXIS + Vector2(-NEAR - 26, 0), 1)
	await _with_the_square(words["feast"], 2.0, [ulla, fenwick, loras])
	_cheer()
	await _wait(3.0)
	_look_at(AXIS + Vector2(0, -14), world.camera_rig.near(CLOSER))
	await _say(ulla, scene["water"])
	await _say(fenwick, scene["thirsty"])
	await _wait(0.5)
	await _say(ulla, scene["never"])
	Tales.go_on(TaleDanceFeature.ID, GameState)
	close()


## Led again at a later feast, for the pleasure of it, a hat going round.
func _again() -> void:
	var words := DanceSteps.words()
	var partner := _call_in(variant["with"], AXIS + Vector2(NEAR, 0))
	var loras := _call_in(TaleDanceFeature.LORAS, AXIS + Vector2(-56, -52))
	loras.look_to(Vector2i.RIGHT)
	_look_at(AXIS, _near())
	_dance_with(partner)
	if variant["with"] == TaleDanceFeature.FENWICK:
		_unburden(partner)
	await _with_the_square(variant["figures"], variant["pace"], [partner, loras])
	_cheer()
	await _wait(2.6)
	var steps := worths.size()
	var good := worths.filter(func(one: int) -> bool: return one > 0).size()
	var praise: Array = words["praise"]
	var line: String = String(words["best"]) % [good, steps, worths.count(2), praise[2 if good == steps else 1 if good > steps * 0.7 else 0]]
	var gold := TaleDanceFeature.hat(good, steps)
	if gold > 0:
		GameState.pack.gold += gold
		GameState.pack_changed()
		line += " " + String(words["coin"]) % gold
	Tales.keep(TaleDanceFeature.ID, "led", Gathering.day_of(GameState.world.steps), GameState)
	close()
	world.messages.flash(line)


## The figures one after the other, more of the square in after each: the better
## it goes the more of them, and for the last everybody, out of pity if need be.
func _with_the_square(figures: Array, pace: float, busy: Array) -> void:
	var scene: Dictionary = DanceSteps.words()["scene"]
	var waiting: Array = _people.filter(func(one: Npc) -> bool: return one not in busy)
	var places := _places()
	for i in figures.size():
		await _dance(figures[i], pace)
		var how := DanceSteps.share(_marks)
		if _burning < RIM.size():
			_light_up()
		if i == figures.size() - 1 or waiting.is_empty() or places.is_empty():
			continue
		if i == 1 or i == figures.size() - 2:
			for id: String in FROM_WORK:
				if _who(id) == null and not Npcs.by_id(id, GameState.settlement.settlers).is_empty():
					var side := 1 if _brought.size() % 2 == 0 else -1
					waiting.append(_call_in(id, INN_DOOR if id == "innkeeper" else AXIS + Vector2(WIDE * side, 20)))
		var more := mini(waiting.size() if i == figures.size() - 2 else DanceSteps.joining(how), places.size())
		var first: Npc = waiting[0]
		for n in mini(more, waiting.size()):
			var place: Array = places.pop_front()
			waiting.sort_custom(func(a: Npc, b: Npc) -> bool: return a.position.distance_squared_to(place[0]) < b.position.distance_squared_to(place[0]))
			var comes: Npc = waiting.pop_front()
			if n == 0:
				first = comes
			joined += 1
			_join(comes, place[0], place[1])
		if i > 0:
			_look_at(AXIS + Vector2(0, -24), _near(), 2.0)
		await _say(first, scene["well" if how > 0.6 else "badly"][i % 2])
		while _people.any(func(one: Npc) -> bool: return one.has_meta("joins")):
			await frame


func _places() -> Array:
	# Whoever stands about isn't in the way: they are who comes.
	var standing := _people.filter(func(one: Npc) -> bool: return one.visible)
	for one: Npc in standing:
		one.hide()
	world.player.hide()
	var open := OpenGround.new(world.view, AXIS)
	for one: Npc in standing:
		one.show()
	for bucket in _set_down:
		open.take(bucket, BUCKET)
	if not _ringers.is_empty():
		open.take(Crowd.RING, Rect2(-Crowd.RING_WIDE, Crowd.RING_WIDE * 2.0))
	world.player.show()
	var out: Array = []
	for row: int in ROWS:
		for n in range(-ACROSS, ACROSS):
			var x := (n + 0.5) * APART
			var at := AXIS + Vector2(x, row)
			# Nor to the right, where the stalls' roofs would hide them.
			if row == 0 and absf(x) < 2.0 * APART or row > 0 and x > 2.0 * APART or not open.is_open(at):
				continue
			if [at + Vector2(signf(x) * STEP, 0), at - Vector2(0, STEP)].all(func(to: Vector2) -> bool: return world.map.is_walkable(Packs.cell_of(to))):
				out.append([at, 1 if x < 0.0 else -1])
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[0].distance_squared_to(AXIS) < b[0].distance_squared_to(AXIS))
	return out.slice(0, MOST)


func _join(one: Npc, at: Vector2, side: int) -> void:
	one.set_meta("joins", true)
	await _walk(one, [at], 1.6)
	one.remove_meta("joins")
	_add(one, at, side)


# --- A figure ----------------------------------------------------------------------

func _dance_with(partner: Npc) -> void:
	_stand(partner, AXIS + Vector2(NEAR, 0))
	_add(partner, AXIS + Vector2(NEAR, 0), -1)
	_hero_to(AXIS + Vector2(-NEAR, 0), Vector2.RIGHT)
	_hero = _add(null, AXIS + Vector2(-NEAR, 0), 1)


func _add(npc: Npc, home: Vector2, side: int) -> Dictionary:
	var dancer := {"npc": npc, "home": home, "side": side, "cell": Vector2i.ZERO, "from": home, "to": home, "t": 1.0, "turn": 1.0}
	_dancers.append(dancer)
	_rest(dancer)
	return dancer


## `figure` laid in chalk, counted in, and danced to its last step.
func _dance(figure: String, pace: float) -> void:
	_marks = []
	_pace = pace
	_at = 0
	_led = 0
	_from = snappedf(_beats + COUNT_IN + 0.99, 2.0)
	_figure = figure
	_say_keys(Text.t("Step on the chalk as the ring closes") + ("      {key:interact}  " + Text.t("about turn") if "t" in figure else "") + "      Esc  " + Text.t("leave"))
	_lay()
	while _at < figure.length() or _led < figure.length() or _beats < _from + (figure.length() - 1) * pace + 1.0:
		await frame
	worths.append_array(_marks)
	_figure = ""
	_lay()
	if _call != null:
		_call.queue_free()
		_call = null
	_say_keys(Text.t("{key:interact}  next      Esc  leave"))


## Where step `index` lands, seen from the hero's start.
func _spot(index: int) -> Vector2:
	return (_hero["home"] as Vector2) + Vector2(DanceSteps.cells(_figure)[index]) * STEP + Vector2(0, Npc.FIGURE_FOOT - 1)


## The chalk of what is still to come: the next step bright, those after it
## fainter, one drawing a place however often it is come back to.
func _lay() -> void:
	for print_ in _chalk.get_children():
		print_.queue_free()
	_ring.visible = _at < _figure.length()
	var taken := {}
	for i in range(_at, _figure.length()):
		var at := _spot(i)
		if taken.has(at):
			continue
		taken[at] = true
		var print_ := Sprite2D.new()
		print_.use_parent_material = true
		print_.texture = WorldArt.texture("tale_dance", _figure[i])
		print_.position = at
		print_.modulate.a = [1.0, 0.7, 0.5][mini(i - _at, 2)]
		_chalk.add_child(print_)
	if _ring.visible:
		_ring.position = _spot(_at)


## Seconds from now to step `index`'s beat, under 0 once it is gone.
func _until(index: int) -> float:
	return (_from + index * _pace - _beats) * DanceSteps.BEAT


func _process(delta: float) -> void:
	if _over:
		return
	_delta = delta
	_beats += delta / DanceSteps.BEAT
	if world.harness == null:
		_beats = DanceSteps.follow(_beats, Sound.track_seconds(DanceSteps.TRACK), delta)
	if _figure != "":
		_keep_time()
	for dancer in _dancers:
		_move(dancer, delta)
	frame.emit()


func _keep_time() -> void:
	# The others are led by the tune.
	while _led < _figure.length() and _until(_led) <= 0.0:
		for dancer in _dancers:
			if dancer["npc"] != null:
				_go(dancer, _figure[_led])
		if joined == 0:
			_shout(_figure[_led])
		Sound.play("step_stone", true, 1.0, -6.0)
		_led += 1
	if _at < _figure.length():
		if bot == "well" and _until(_at) <= 0.0:
			_press(_figure[_at])
		elif bot == "badly" and _until(_at) <= 0.0 and _at % 2 == 0:
			_press("u" if _figure[_at] != "u" else "l")
		elif _until(_at) < -DanceSteps.window(_pace):
			_mark(0)
	if _at < _figure.length():
		var near := clampf(_until(_at) / (_pace * DanceSteps.BEAT), 0.0, 1.0)
		_ring.texture = WorldArt.texture("tale_dance", "ring", roundi(near * 6.0))
		_ring.modulate.a = lerpf(1.0, 0.35, near)


## The hero's own step, `move`, now: too early for anything it is nothing.
func _press(move: String) -> void:
	if _figure == "" or _at >= _figure.length() or _until(_at) > DanceSteps.window(_pace):
		return
	_mark(DanceSteps.worth(_until(_at), _pace) if move == _figure[_at] else 0, move)


## Step `_at` is done, worth `worth`: lit if it was in time; else the hero gets
## there all the same, by way of somebody's foot, and the whole square with them.
func _mark(worth: int, move := "") -> void:
	_marks.append(worth)
	_go(_hero, _figure[_at])
	if worth > 0:
		_light(_spot(_at), worth)
	else:
		for dancer in _dancers:
			if dancer["npc"] != null:
				dancer["trips"] = 1.0
		_hero["trips"] = 1.0
		world.fx.dust(_hero["to"] + Vector2(0, 6), true)
		if move != "":
			Sound.play("cheese_thud", true, 1.2, -8.0)
	_at += 1
	_lay()


func _light(at: Vector2, worth: int) -> void:
	var glow := Sprite2D.new()
	glow.texture = Lights.glow_texture(20, GLOW, 0.7 if worth == 2 else 0.4, 6)
	glow.scale = Vector2(1.0, 0.7)
	glow.material = Lights.glow()
	glow.position = at
	world.view.ground.add_child(glow)
	_left.append(glow)
	var fades := glow.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fades.tween_property(glow, "modulate:a", 0.0, 0.7)
	fades.tween_callback(glow.queue_free)


## What she calls for a step: Ulla's in the lessons, and softer each evening.
func _shout(move: String) -> void:
	if _call != null:
		_call.queue_free()
	var calls: Dictionary = DanceSteps.words()["calls"]
	_call = world.fx.over(calls.get(part, calls["lesson_3" if part == "feast" else "lesson_2"])[move], AXIS + Vector2(NEAR + 16, -44))


# --- Everybody's feet -----------------------------------------------------------------

func _go(dancer: Dictionary, move: String) -> void:
	if move == "t":
		dancer["turn"] = 0.0
		return
	dancer["cell"] += DanceSteps.MOVES[move]
	dancer["from"] = (dancer["from"] as Vector2).lerp(dancer["to"], dancer["t"])
	dancer["to"] = (dancer["home"] as Vector2) + Vector2(dancer["cell"].x * dancer["side"], dancer["cell"].y) * STEP
	dancer["t"] = 0.0


func _move(dancer: Dictionary, delta: float) -> void:
	var still := GameState.settings.reduce_motion
	if dancer.get("trips", 0.0) > 0.0:
		dancer["trips"] -= delta * 3.0
	if dancer["turn"] < 1.0:
		dancer["turn"] = 1.0 if still else minf(1.0, dancer["turn"] + delta / TURN_S)
		var look: String = ROUND[posmod((0 if dancer["side"] == 1 else 2) + int(dancer["turn"] * 4.0) * dancer["side"], 4)]
		_face(dancer, look)
		return
	if dancer["t"] >= 1.0:
		return
	dancer["t"] = 1.0 if still else minf(1.0, dancer["t"] + delta / STEP_S)
	var t: float = dancer["t"]
	var at := (dancer["from"] as Vector2).lerp(dancer["to"], smoothstep(0.0, 1.0, t)) - Vector2(0, sin(t * PI) * 2.0)
	# A wrong foot: a lurch to the side and back.
	at.x += sin(t * TAU) * 4.0 * maxf(0.0, dancer.get("trips", 0.0))
	_place(dancer, at)
	if t >= 1.0:
		_rest(dancer)


func _place(dancer: Dictionary, at: Vector2) -> void:
	if dancer["npc"] != null:
		(dancer["npc"] as Npc).walked(at)
	else:
		_hero_at(at)


func _hero_at(at: Vector2) -> void:
	var by := at - world.player.position
	world.player.position = at
	world.player.reset_physics_interpolation()
	if by.length() > 0.01:
		world.player.gait.walk(Gait.dir_of(by), by.length(), _delta)


## On the spot, looking at whoever is opposite.
func _rest(dancer: Dictionary) -> void:
	_face(dancer, "right" if dancer["side"] == 1 else "left")


func _face(dancer: Dictionary, look: String) -> void:
	var way: Vector2i = {"left": Vector2i.LEFT, "right": Vector2i.RIGHT, "up": Vector2i.UP, "down": Vector2i.DOWN}[look]
	if dancer["npc"] != null:
		(dancer["npc"] as Npc).gait.halt()
		(dancer["npc"] as Npc).look_to(way)
	else:
		_hero_faces(way)


func _hero_faces(way: Vector2) -> void:
	world.player.gait.halt()
	world.player.face(way)
	world.player.drawing.play("idle")


func _hero_to(at: Vector2, way: Vector2) -> void:
	world.player.position = at
	world.player.reset_physics_interpolation()
	_hero_faces(way)


## Everybody for joy, the whole square of them seen, and a basket of petals over them.
func _cheer() -> void:
	Sound.play("ring_prize", false)
	_look_at(AXIS + Vector2(0, -24), world.camera_rig.far(), 1.2)
	if GameState.settings.reduce_motion:
		return
	for dancer in _dancers:
		if dancer["npc"] != null:
			RevealScreen.hop(dancer["npc"], 3, randf() * 0.4)
	for side: int in [-60, 0, 60]:
		var burst := Stage.confetti_over(Rect2(AXIS + Vector2(side - 24, -40), Vector2(48, 10)))
		burst.process_mode = Node.PROCESS_MODE_ALWAYS
		burst.z_index = 7
		world.actors.add_child(burst)
		burst.emitting = true
		_left.append(burst)


# --- Small things ------------------------------------------------------------------

func _wait(seconds: float) -> void:
	_skip = false
	var left := TourScene.seconds(seconds)
	while left > 0.0 and not _skip:
		await frame
		left -= _delta
	_skip = false


func _say(who: Npc, line: String) -> void:
	doing = line
	_skip = false
	var label := world.fx.over(BanquetScene.in_lines(line), who.position + OVER)
	label.process_mode = Node.PROCESS_MODE_ALWAYS
	_left.append(label)
	var left := clampf(line.length() / LETTERS + 0.6, WORDS_S.x, WORDS_S.y) * (1.5 if GameState.settings.large_text else 1.0)
	while left > 0.0 and not _skip:
		await frame
		left -= _delta
	_skip = false
	label.queue_free()


## `who` on foot by `points`, one after the other.
func _walk(who: Npc, points: Array, hurry := 1.0) -> void:
	for to: Vector2 in points:
		while who.position.distance_to(to) > 0.5:
			if GameState.settings.reduce_motion:
				_stand(who, to)
				break
			who.walked(who.position.move_toward(to, PACE * hurry * _delta))
			await frame
	who.gait.halt()


func _near() -> Vector2:
	return world.camera_rig.near()


func _look_at(at: Vector2, zoom: Vector2, takes := 1.0) -> void:
	var camera := world.camera_rig.camera
	var moves := create_tween().set_parallel()
	moves.tween_property(camera, "global_position", at, TourScene.seconds(takes)).set_trans(Tween.TRANS_SINE)
	moves.tween_property(camera, "zoom", zoom, TourScene.seconds(takes)).set_trans(Tween.TRANS_SINE)


func _say_keys(text: String) -> void:
	if _keys != null:
		_keys.queue_free()
	_keys = UiStyle.plated_footer(text, Vector2(1256, 34))
	add_child(_keys)


func _command(event: InputEvent) -> Callable:
	var click := event as InputEventMouseButton
	if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		if _figure == "":
			return _next
		var off := get_viewport().canvas_transform.affine_inverse() * click.position - world.player.position
		var turns := _at < _figure.length() and _figure[_at] == "t"
		return _press.bind("t" if turns else {"left": "l", "right": "r", "up": "u", "down": "d"}[Gait.dir_of(off)])
	for step: Array in [["move_left", "l"], ["move_right", "r"], ["move_up", "u"], ["move_down", "d"]]:
		if event.is_action_pressed(step[0]):
			return _press.bind(step[1])
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or event.is_action_pressed("attack"):
		return _next if _figure == "" else _press.bind("t")
	return Callable()


## E in the middle of a figure turns about, even right after a talk.
func _reads_at_once() -> bool:
	return true


func _next() -> void:
	_skip = true


## Where it is, for the report: "lesson_2: 7 of 8 (3 joined)".
func now() -> String:
	return "%s: %d of %d, %d joined" % [part, worths.filter(func(one: int) -> bool: return one > 0).size(), worths.size(), joined]


func close() -> void:
	if _over:
		return
	_over = true
	TaleDanceFeature.last = now()
	if _call != null:
		_call.queue_free()
	for thing in _left:
		if is_instance_valid(thing):
			thing.queue_free()
	for villager in _brought:
		var gone := villager.create_tween()
		gone.tween_property(villager, "modulate:a", 0.0, TourScene.seconds(0.4))
		gone.tween_callback(villager.queue_free)
	for villager in _ringers:
		villager.process_mode = Node.PROCESS_MODE_INHERIT
	for villager in _people:
		if villager in _brought:
			continue
		villager.process_mode = Node.PROCESS_MODE_INHERIT
		villager.fete = false
		villager.unmarked = false
		villager.gait.halt()
		if Vector2(villager.cell - Packs.cell_of(world.player.position)).length() < 2.0:
			# The hero has ended up in their place.
			villager.place_at(Packs.cell_of(villager.position))
			villager.gather_at = villager.cell
			villager.set_process(true)
			villager.set_physics_process(true)
		elif villager.position.distance_to(MapView.center(villager.cell)) > MapView.TILE:
			# Back to where they were, on foot.
			villager.head_back()
		elif villager.data.has("line"):
			villager._stay_put()
		else:
			villager.place_at(villager.cell)
			villager.set_process(true)
			villager.set_physics_process(true)
		villager.force_update_transform()
		villager.sync_to_physics = true
	if Tales.told(TaleDanceFeature.ID, GameState) and part == "feast":
		TaleDanceFeature.leave_chalk(world.view)
	_hero_faces(world.player.facing)
	world.player.force_update_transform()
	world.camera_rig.camera.process_mode = Node.PROCESS_MODE_INHERIT
	world.lights.process_mode = Node.PROCESS_MODE_INHERIT
	var camera := world.camera_rig.camera
	var seen := camera.global_position
	var stood := camera.zoom
	world.camera_rig.cut()
	if not GameState.settings.reduce_motion:
		camera.global_position = seen
		camera.zoom = stood
	world.camera_rig.take_back()
	super.close()
