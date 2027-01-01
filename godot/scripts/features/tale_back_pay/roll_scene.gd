class_name RollScene
extends Screen
## areas: story travel +greyhold*
## The roll of Greyhold's garrison, fifty years late (BackPay): at dusk, before the stone
## in the yard, Fenwick calls each by what he was called, and his family answers and sets
## a lamp on the step. Somebody is late. Then the eighth envelope. Each winter it is
## called `again`, shorter. The world is held meanwhile; E moves the words on, Esc leaves
## it for another evening.

## Where they wait to be called, in a line as for soup, and where each stands once he has been, in the order
## of the list; the last one comes in by the west gate.
const CALLED := ["hask", "dunn", "cobb", "fitch", "orrin", "tully", "ness"]
const WAITS: Array[Vector2i] = [Vector2i(33, 18), Vector2i(34, 18), Vector2i(35, 18), Vector2i(36, 18), Vector2i(37, 18), Vector2i(38, 17), Vector2i(19, 17)]
const STANDS: Array[Vector2i] = [Vector2i(36, 15), Vector2i(38, 15), Vector2i(37, 16), Vector2i(28, 17), Vector2i(29, 18), Vector2i(33, 17), Vector2i(32, 16)]
const BEFORE := Vector2i(32, 15)
const FENWICK := Vector2i(28, 15)
const HERO := Vector2i(31, 18)
const DOG := Vector2i(34, 17)
const VIEW := Vector2i(33, 16)
## Nobody else is left standing here.
const CLEARED := Rect2(400, 190, 240, 110)
const PACE := 88.0
const RUNS := 190.0
const DARK_S := 0.4
const OVER := -32.0
## Fenwick's words keep to his side of the stone.
const ASIDE := Vector2(-24, 0)
const HELD := Vector2(7, 2)

signal ticked

var world: World
var again := false
## How many have answered, and whether it was all seen (the harness reads them).
var present := 0
var done := false
var _at := 0.0
var _skips := false
var _shut := false
var _people := {}
var _fenwick: Npc
var _dog: Npc
var _stone: Node2D
var _dark: ColorRect
var _said: Label
var _slip: Control


func _open() -> void:
	layer = 4
	_put_hud_aside()
	_dark = ColorRect.new()
	_dark.color = Color(UiStyle.NIGHT, 0.0)
	_dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_dark)
	add_child(UiStyle.plated_footer("{key:interact}  go on      Esc  later", Vector2(1256, 34)))
	_play()


func _is_scene() -> bool:
	return true


func _eases_in() -> bool:
	return false


func _reads_at_once() -> bool:
	return true


func _command(event: InputEvent) -> Callable:
	if event.is_action_pressed("interact") or event.is_action_pressed("attack") or event.is_action_pressed("ui_accept"):
		return _skip
	return Callable()


func _skip() -> void:
	_skips = true


func _process(delta: float) -> void:
	_at += delta
	ticked.emit()


func _wait(seconds: float) -> void:
	_skips = false
	var until := _at + seconds
	while _at < until and not _skips:
		await ticked


# --- One after the other ------------------------------------------------------------

func _play() -> void:
	await _shade(1.0)
	_take_places()
	await _shade(0.0)
	var words: Dictionary = BackPay.data()["roll"]
	var now: Dictionary = words["again"] if again else words
	for line: String in now["opens"]:
		await _say(_fenwick, line)
	for i in CALLED.size():
		await _call(i, words, now)
	_fenwick.look_to(Vector2i.DOWN)
	await _say(_fenwick, now["ends"][0])
	Sound.play("bell_ring", false, 0.8, -6.0)
	for one: Npc in _people.values():
		one.look_to(Vector2i.UP)
	await _say(_fenwick, now["ends"][1])
	await _wait(0.9)
	if not again:
		await _eighth(words)
	done = true
	await _shade(1.0)
	close()


## One called, who comes up, answers, and sets down a lamp.
func _call(i: int, words: Dictionary, now: Dictionary) -> void:
	var letter := BackPay.letter(CALLED[i])
	var who: Npc = _people[CALLED[i]]
	var last := i == CALLED.size() - 1
	_fenwick.look_to(Vector2i.LEFT if last and not again else Vector2i.RIGHT)
	if last:
		await _say(_fenwick, now["late"])
		if not again:
			await _say(_fenwick, words["nobody"])
			for one: Npc in _people.values():
				one.look_to(Vector2i.LEFT)
			world.player.face(Vector2.LEFT)
			world.player.drawing.play("idle")
			await _wait(1.6)
			await _say(_fenwick, words["comes"])
	else:
		await _say(_fenwick, "%s!" % letter["nick"])
	if last and not again:
		# Heard before she is seen.
		_say_now(who, letter["says"])
		await _lead(who, BEFORE, RUNS, true)
	else:
		if _dog != null and CALLED[i] == "tully":
			_lead(_dog, DOG, RUNS)
		await _lead(who, BEFORE, PACE)
	who.look_to(Vector2i.UP)
	present += 1
	_set_down(who, i)
	world.player.face(Vector2.UP)
	world.player.drawing.play("idle")
	await _say(who, now.get("ness", letter["says"]) if last else letter["says"])
	_lead(who, STANDS[i], PACE)
	if last:
		await _wait(0.8)


func _set_down(who: Npc, i: int) -> void:
	var held := who.get_node_or_null("lamp")
	if held != null:
		held.queue_free()
	KeptThings.stand_lamp(_stone, i)
	(_stone.get_child(-1) as Node2D).process_mode = Node.PROCESS_MODE_ALWAYS
	Sound.play("lamp_lit", false, 0.9 + 0.05 * i, -6.0)


## Under the list, one more. The captain's hand, and the ink wet.
func _eighth(words: Dictionary) -> void:
	await _say(_fenwick, words["eighth"][0])
	_fenwick.hold_out(Vector2i.DOWN)
	_slip = Control.new()
	add_child(_slip)
	var envelope := _paper("envelope", Vector2(517, 500))
	EnvelopesScreen.written(envelope, "Fenwick", EnvelopesScreen.NAME, 30)
	Sound.play("pickup", false, 0.8)
	await _say(_fenwick, words["eighth"][1])
	envelope.queue_free()
	var slip := _paper("slip", Vector2(361, 490))
	EnvelopesScreen.written(slip, BackPay.data()["slip"], Rect2(26, 12, 518, 172), 30)
	Sound.play("ui_page", false, 0.9)
	await _wait(6.0)
	_slip.queue_free()
	_slip = null
	_fenwick.look_to(Vector2i.UP)
	await _wait(1.2)
	_fenwick.look_to(Vector2i.DOWN)
	await _say(_fenwick, words["heard"][0])
	await _wait(0.8)


func _paper(piece: String, at_px: Vector2) -> TextureRect:
	var out := TextureRect.new()
	out.texture = WorldArt.texture(KeptThings.FAMILY, piece)
	out.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	out.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	out.size = out.texture.get_size() * Book.PX
	out.position = at_px
	_slip.add_child(out)
	return out


# --- Who stands where -----------------------------------------------------------------

func _take_places() -> void:
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] == "greyhold_fenwick" or String(villager.data["id"]).begins_with("roll_") or CLEARED.has_point(villager.position):
			villager.remove_from_group("npcs")
			villager.queue_free()
	_stone = world.view.actors.get_node("roll_stone")
	for old in _stone.get_children().slice(1):
		old.free()
	var fenwick := Npcs.by_id("greyhold_fenwick", GameState.settlement.settlers)
	_fenwick = _stand(world, fenwick, FENWICK, "down")
	for i in CALLED.size():
		var who := family(world, CALLED[i], WAITS[i] if not again or i < CALLED.size() - 1 else Vector2i(33, 16), "left")
		_held(who)
		_people[CALLED[i]] = who
	_dog = _stand(world, {"id": "roll_dog", "name": "", "sprite": "dog", "lines": []}, Vector2i(37, 16), "left")
	_held(_dog)
	_held(_fenwick)
	world.player.position = MapView.center(HERO)
	world.player.reset_physics_interpolation()
	world.player.face(Vector2.UP)
	world.player.drawing.play("idle")
	var rig := world.camera_rig
	rig.follows = false
	rig.camera.process_mode = Node.PROCESS_MODE_ALWAYS
	rig.camera.global_position = MapView.center(VIEW)


## Whoever answers for `id` in the yard, a lamp in hand: `says` what they say there.
static func family(of: World, id: String, at: Vector2i, face: String) -> Npc:
	var letter := BackPay.letter(id)
	var one := _stand(of, {"id": "roll_" + id, "name": letter["name"], "sprite": letter["sprite"], "lines": [letter["says"]]}, at, face)
	KeptThings.lamp(one, HELD).name = "lamp"
	return one


static func _stand(of: World, npc: Dictionary, at: Vector2i, face: String) -> Npc:
	var known := npc.duplicate()
	for elsewhere: String in ["hours", "evening", "stall", "opens", "shop"]:
		known.erase(elsewhere)
	var one := of.folk.walk_in(known.merged({"x": at.x, "y": at.y, "wander": false, "face": face}, true), at)
	one.gather_at = Npc.NOWHERE
	one.rest_face = face
	one.unmarked = true
	return one


static func _held(who: Npc) -> void:
	EnvelopeTaken.keep_still(who, true)
	who.look_to(Vector2i(Gait.VECTORS[who.rest_face]))


func _lead(who: Npc, to: Vector2i, pace: float, says := false) -> void:
	var line := Curve2D.new()
	line.add_point(who.position)
	for cell in FourGifts.way(world.map, Packs.cell_of(who.position), to, [FENWICK, HERO]).slice(1):
		line.add_point(MapView.center(cell))
	if line.get_baked_length() < 2.0:
		return
	var walk := create_tween()
	walk.tween_method(func(gone: float) -> void:
		who.walked(line.sample_baked(gone))
		if says and is_instance_valid(_said):
			_said.position = (who.position + Vector2(0, OVER) - Vector2(_said.size.x / 2.0, _said.size.y) * CameraRig.LABEL_SCALE).round(),
		0.0, line.get_baked_length(), line.get_baked_length() / pace)
	_skips = false
	while walk.is_valid() and walk.is_running():
		if _skips:
			walk.custom_step(60.0)
		await ticked
	who.gait.halt()
	who.look_to(Vector2i.UP if to == BEFORE else Vector2i((BEFORE - to).sign().x, 0) if absi(BEFORE.x - to.x) > 1 else Vector2i.UP)


# --- What is said ------------------------------------------------------------------------

func _say_now(who: Npc, words: String) -> void:
	if is_instance_valid(_said):
		_said.queue_free()
	_said = world.fx.over(BanquetScene.in_lines(words), who.position + Vector2(0, OVER) + (ASIDE if who == _fenwick else Vector2.ZERO))
	_said.process_mode = Node.PROCESS_MODE_ALWAYS


func _say(who: Npc, words: String) -> void:
	_say_now(who, words)
	await _wait(maxf(1.4, words.length() / 15.0) * (1.5 if GameState.settings.large_text else 1.0))
	if is_instance_valid(_said):
		_said.queue_free()


func _shade(to: float) -> void:
	var fades := create_tween()
	fades.tween_property(_dark, "color:a", to, DARK_S)
	await _wait(DARK_S + 0.05)
	fades.kill()
	_dark.color.a = to


## Everybody gone home, or as they were; told once it was all seen.
func close() -> void:
	if _shut:
		return
	_shut = true
	if is_instance_valid(_said):
		_said.queue_free()
	if _stone != null:
		for one: Npc in _people.values() + [_dog, _fenwick]:
			one.remove_from_group("npcs")
			one.queue_free()
		if not done and not again:
			for lamp in _stone.get_children().slice(1):
				lamp.queue_free()
		world.folk.respawn()
		world.camera_rig.camera.process_mode = Node.PROCESS_MODE_INHERIT
		world.camera_rig.take_back()
	super.close()
	if not done:
		return
	if again:
		Tales.keep(BackPay.ID, "called", Gathering.day_of(GameState.world.steps), GameState)
	elif Tales.at(BackPay.ID, "wall", GameState):
		Tales.go_on(BackPay.ID, GameState)
	KeptThings.lay(world.view)
	GameState.save_now()
