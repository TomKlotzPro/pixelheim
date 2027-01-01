class_name PushScene
extends Screen
## areas: town story
## The great push of Gudrun's tale: everybody's shoulder to the blue house, Bram
## counting, and E on « three », three times or as many as it takes (Geraniums has
## the rules). Out of time still moves it, by half: nobody fails. The world is held
## meanwhile; E moves the words on, Esc leaves it for another time.

## Who comes, where they push, in cells: whoever lives here by now.
const CREW := {
	"villager_bram": Vector2i(85, 35), "smith": Vector2i(85, 36), "osmund": Vector2i(85, 37),
	"auberon": Vector2i(84, 35), "perrine": Vector2i(84, 36), "mayor": Vector2i(84, 37), "kid_pip": Vector2i(84, 38), "kid_nell": Vector2i(84, 39),
}
## Clear of the storeys that lean out over them.
const ASIDE := [-8, 0]
const HERO := Vector2i(85, 38)
## And who looks on, the way they face.
const GUDRUN := Vector2i(91, 40)
const LADY := Vector2i(89, 39)
const VIEW := Vector2(1412, 566)
const NEXT_DOOR_VIEW := Vector2(1520, 566)
## Nobody of the village's is left standing here but them.
const CLEARED := Rect2(1300, 530, 240, 130)
## Between two of Bram's words, in seconds; how long after « three » one may still press.
const BEAT_S := 0.72
const LATEST_S := 0.5
## How they lean on it: waiting, gathering themselves, pushing; in radians.
const RESTS := 0.06
const GATHERS := -0.07
const PUSHES := 0.26
const DARK_S := 0.35
const OVER := -32.0
## The string hangs by the door, clear of whoever pushes; by the corner for whoever
## comes with it alone, clear of the house's name.
const BY_DOOR := -17.0
const BY_CORNER := -62.0

signal ticked

var world: World
## How far straight it is, 0 to 1, and how the last push was (the harness reads them).
var straight := 0.0
var last := ""
var heaves := 0
var _at := 0.0
var _skips := false
## When E was pressed in this push, and how often.
var _pressed: Array[float] = []
var _listens := false
var _crew: Array[Npc] = []
var _gudrun: Npc
var _lady: Npc
var _hero_was := Vector2.ZERO
var _string: PlumbLine
var _dark: ColorRect
var _keys: Control
var _said: Label
var _tilt: Tween
var _done := false
var _was_lean := 1.0


func _open() -> void:
	layer = 4
	_put_hud_aside()
	_was_lean = Geraniums.lean(GameState)
	_dark = ColorRect.new()
	_dark.color = UiStyle.NIGHT
	_dark.color.a = 0.0
	_dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_dark)
	_keys = UiStyle.plated_footer("{key:interact}  push, on three      Esc  later", Vector2(1256, 34))
	add_child(_keys)
	_play()


func _is_scene() -> bool:
	return true


func _eases_in() -> bool:
	return false


func _process(delta: float) -> void:
	_at += delta
	ticked.emit()


func _wait(seconds: float) -> void:
	_skips = false
	var until := _at + seconds
	while _at < until and not _skips:
		await ticked


func _reads_at_once() -> bool:
	return true


func _command(event: InputEvent) -> Callable:
	if event.is_echo() or not (event.is_action_pressed("interact") or event.is_action_pressed("attack") or event.is_action_pressed("ui_accept")):
		return Callable()
	return _press


func _press() -> void:
	if not _listens:
		_skips = true
		return
	_pressed.append(_at)
	_bend(world.player.sprite, PUSHES * 1.2, 0.06)
	Sound.play("step_stone", true, 0.8)


# --- One thing after the other ----------------------------------------------------

func _play() -> void:
	await _shade(1.0)
	_take_places()
	await _shade(0.0)
	var words: Dictionary = Geraniums.data()["push"]
	await _say(_gudrun, words["gudrun"])
	var bram := _one("villager_bram")
	for line: String in words["bram"]:
		await _say(bram, line)
	while straight < Geraniums.ENOUGH:
		await _heave(bram, words)
	# Seen for a long time, with nothing over it.
	_keys.hide()
	Sound.play("reveal_built", false, 1.0, -6.0)
	_string.stir()
	await _wait(1.6)
	for one in _crew:
		_bend(one.sprite, 0.0, 0.2)
		RevealScreen.hop(one, 2, randf() * 0.3)
	_bend(world.player.sprite, 0.0, 0.2)
	world.player.drawing.play("idle")
	var over := _pressed.size() >= Geraniums.TOO_MANY
	var ends: Array = words["over" if over else "straight"]
	if over:
		_lean_to(Geraniums.PAST)
	await _wait(1.8)
	await _say(_gudrun, ends[0])
	if over:
		await _say(bram, ends[1])
	else:
		# Then at the house next door.
		_gudrun.look_to(Vector2i.RIGHT)
		_slide(NEXT_DOOR_VIEW)
		await _wait(1.3)
		_next_door_leans()
		await _wait(1.9)
		await _say(_gudrun, ends[1])
		_slide(VIEW)
	await _say(_lady, words["lady"])
	_done = true
	Tales.keep(Geraniums.ID, "lean", Geraniums.PAST if over else 0.0, GameState)
	await _shade(1.0)
	close()


## « One, two, three », and the house gives by as much as they were together.
func _heave(bram: Npc, words: Dictionary) -> void:
	heaves += 1
	_pressed.clear()
	var three := _at + BEAT_S * 2.0
	for i in 3:
		_say_now(bram, words["count"][i])
		Sound.play("step_wood", false, 0.8 + 0.15 * i, -4.0)
		for one in _crew:
			_bend(one.sprite, GATHERS * (i + 1) / 2.0 if i < 2 else PUSHES, BEAT_S * 0.8 if i < 2 else 0.1)
		if _pressed.is_empty():
			_bend(world.player.sprite, GATHERS * (i + 1) / 2.0, BEAT_S * 0.8)
		_listens = i > 0 or _listens
		await _until(three - BEAT_S * (1 - i) if i < 2 else three + LATEST_S)
	_listens = false
	var near := INF
	for at in _pressed:
		near = at - three if absf(at - three) < absf(near) else near
	last = Geraniums.judged(near)
	straight = Geraniums.after(straight, last)
	_give_way()
	var said: Array = words["says"][last]
	var who := _crew[(heaves * 3) % _crew.size()]
	_listens = straight >= Geraniums.ENOUGH
	await _wait(0.7)
	_listens = false
	for one in _crew:
		_bend(one.sprite, RESTS, 0.3)
	_bend(world.player.sprite, RESTS, 0.3)
	if straight < Geraniums.ENOUGH:
		await _say(who, said[(heaves - 1) % said.size()])


func _until(at: float) -> void:
	while _at < at:
		await ticked


## It creaks over: dust from its foot, petals from its sills, the swallows out of
## the roof.
func _give_way() -> void:
	_lean_to(1.0 - straight)
	_string.stir()
	if is_instance_valid(_said):
		_said.queue_free()
	var good := last == "good"
	# Its timbers, the slower the better.
	Sound.play("door", false, 0.5 if good else 0.7, 2.0 if good else -3.0)
	Sound.play("rumble", true, 1.2 if good else 0.9, 0.0 if good else -5.0)
	Sound.play("cart_tips", true, 0.9, -6.0)
	var foot := Sills.blue(world.view).position
	for x: int in [-46, -20, 8, 30, 48]:
		world.fx.dust(foot + Vector2(x, -2), true)
	if GameState.settings.reduce_motion:
		return
	_shed(foot + Vector2(0, -84))
	if heaves == 1:
		for i in 5:
			_swallow(foot + Vector2(-24 + i * 13, -128), i)


func _lean_to(lean: float) -> void:
	if _tilt != null:
		_tilt.kill()
	_tilt = create_tween()
	var from := Sills.blue(world.view).skew / -Sills.LEANS
	_tilt.tween_method(func(now: float) -> void: Sills.tilt(world.view, now), from, lean, 1.3).set_trans(Tween.TRANS_SINE if GameState.settings.reduce_motion else Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## The green one, which nobody has touched, at its leisure.
func _next_door_leans() -> void:
	Sound.play("door", false, 0.45, -2.0)
	var leans := create_tween()
	leans.tween_method(func(now: float) -> void: Sills.tilt(world.view, now, Sills.NEXT_DOOR), 0.0, Sills.NEXT_LEANS, 1.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _slide(to: Vector2) -> void:
	var camera := world.camera_rig.camera
	if GameState.settings.reduce_motion:
		camera.global_position = to
		return
	create_tween().tween_property(camera, "global_position", to, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _shed(at: Vector2) -> void:
	var petals := CPUParticles2D.new()
	petals.process_mode = Node.PROCESS_MODE_ALWAYS
	petals.position = at
	petals.z_index = 4
	petals.one_shot = true
	petals.amount = 46
	petals.lifetime = 2.2
	petals.explosiveness = 0.85
	petals.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	petals.emission_rect_extents = Vector2(50, 40)
	petals.direction = Vector2(1, -0.6)
	petals.spread = 50.0
	petals.initial_velocity_min = 8.0
	petals.initial_velocity_max = 26.0
	petals.gravity = Vector2(6, 26)
	petals.scale_amount_min = 1.0
	petals.scale_amount_max = 2.0
	petals.color_initial_ramp = _petal_tones()
	world.view.actors.add_child(petals)
	petals.emitting = true
	petals.finished.connect(petals.queue_free)


static func _petal_tones() -> Gradient:
	var tones := Gradient.new()
	tones.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	tones.offsets = [0.0, 0.45, 0.7]
	tones.colors = [Color("d8463f"), Color("f2a7b5"), Color("f7ead9")]
	return tones


func _swallow(from: Vector2, i: int) -> void:
	var bird := Swallow.new()
	bird.process_mode = Node.PROCESS_MODE_ALWAYS
	bird.position = from
	bird.z_index = 6
	world.view.actors.add_child(bird)
	var flies := bird.create_tween()
	flies.tween_property(bird, "position", from + Vector2(-70 + i * 62, -110 - i % 3 * 14), 1.5 + i * 0.12).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	flies.tween_callback(bird.queue_free)


## A swallow off the roof, its wings up and down.
class Swallow extends Node2D:
	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var up := int(GameClock.msec() / 90.0 + get_index()) % 2 == 0
		for row: Array in [[-1, 0, 3, 1], [0, 1, 1, 1]] + ([[-3, -2, 1, 1], [-2, -1, 1, 1], [2, -1, 1, 1], [3, -2, 1, 1]] if up else [[-3, 1, 2, 1], [2, 1, 2, 1]]):
			draw_rect(Rect2(row[0], row[1], row[2], row[3]), Color("2e2036"))


# --- Who stands where --------------------------------------------------------------

func _take_places() -> void:
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if CREW.has(villager.data["id"]) or villager.data["id"] in ["gudrun", Geraniums.LADY] or CLEARED.has_point(villager.position):
			villager.remove_from_group("npcs")
			villager.queue_free()
	for id: String in CREW:
		var one := _stand(Npcs.by_id(id, GameState.settlement.settlers, Town.done_projects(GameState.settlement)), CREW[id], "right", ASIDE)
		if one != null:
			one.hold_out(Vector2i.RIGHT)
			_bend(one.sprite, RESTS, 0.0)
			_crew.append(one)
	_gudrun = _stand(Npcs.by_id("gudrun", GameState.settlement.settlers), GUDRUN, "up")
	_lady = _stand({"id": Geraniums.LADY, "name": "", "sprite": "lady_blue", "lines": []}, LADY, "left")
	_hero_was = world.player.position
	_put_hero(MapView.center(HERO))
	world.player.face(Vector2.RIGHT)
	world.player.drawing.hold_out()
	_bend(world.player.sprite, RESTS, 0.0)
	_string = hang(world, BY_DOOR)
	_string.process_mode = Node.PROCESS_MODE_ALWAYS
	var rig := world.camera_rig
	rig.follows = false
	rig.camera.process_mode = Node.PROCESS_MODE_ALWAYS
	rig.camera.global_position = VIEW


## Gudrun's string on the blue house, so far from its middle.
static func hang(of: World, aside: float) -> PlumbLine:
	var was := of.view.actors.get_node_or_null("plumb_line")
	if was != null:
		was.free()
	var line := PlumbLine.new()
	line.name = "plumb_line"
	var foot := Sills.blue(of.view).position
	line.position = foot + Vector2(aside, 0.3)
	line.up = -93
	of.view.actors.add_child(line)
	return line


func _put_hero(at: Vector2) -> void:
	world.player.position = at
	world.player.reset_physics_interpolation()


func _stand(npc: Dictionary, at: Vector2i, face: String, aside := [0, 0]) -> Npc:
	if npc.is_empty():
		return null
	var one := world.folk.walk_in(npc.merged({"x": at.x, "y": at.y, "wander": false, "face": face, "lean": aside}, true), at)
	one.gather_at = Npc.NOWHERE
	one.rest_face = face
	one.unmarked = true
	one.process_mode = Node.PROCESS_MODE_ALWAYS
	one.set_process(false)
	one.set_physics_process(false)
	one.look_to(Vector2i(Gait.VECTORS[face]))
	return one


func _one(id: String) -> Npc:
	return _crew[maxi(0, _crew.find_custom(func(one: Npc) -> bool: return one.data["id"] == id))]


func _bend(sprite: Node2D, to: float, takes: float) -> void:
	if GameState.settings.reduce_motion:
		return
	if sprite.has_meta("bends"):
		(sprite.get_meta("bends") as Tween).kill()
	var bends := sprite.create_tween()
	bends.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	bends.tween_property(sprite, "skew", to, takes).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	sprite.set_meta("bends", bends)


# --- What is said --------------------------------------------------------------------

func _say_now(who: Npc, words: String) -> void:
	if is_instance_valid(_said):
		_said.queue_free()
	# Those at the wall stand behind one another: what one says is over them all.
	var at := Vector2(who.position.x, _crew[0].position.y) if who in _crew else who.position
	_said = world.fx.over(BanquetScene.in_lines(words), at + Vector2(0, OVER))
	_said.process_mode = Node.PROCESS_MODE_ALWAYS


func _say(who: Npc, words: String) -> void:
	_say_now(who, words)
	await _wait(maxf(1.3, words.length() / 16.0) * (1.5 if GameState.settings.large_text else 1.0))
	if is_instance_valid(_said):
		_said.queue_free()


func _shade(to: float) -> void:
	var fades := create_tween()
	fades.tween_property(_dark, "color:a", to, DARK_S)
	await _until(_at + DARK_S + 0.05)


func close() -> void:
	if _said != null and is_instance_valid(_said):
		_said.queue_free()
	if _tilt != null:
		_tilt.kill()
	if _gudrun != null:
		var sprite := world.player.sprite
		if sprite.has_meta("bends"):
			(sprite.get_meta("bends") as Tween).kill()
		sprite.skew = 0.0
		world.player.drawing.play("idle")
		_put_hero(MapView.center(Vector2i(87, 39)))
		world.player.face(Vector2.UP)
		_string.queue_free()
		world.folk.respawn()
		world.camera_rig.camera.process_mode = Node.PROCESS_MODE_INHERIT
		world.camera_rig.take_back()
	if not _done:
		Sills.tilt(world.view, _was_lean)
	super.close()
	if _done:
		Tales.go_on(Geraniums.ID, GameState)
		Sills.lay(world.view)
		GameState.save_now()
