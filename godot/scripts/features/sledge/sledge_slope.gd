class_name SledgeSlope
extends Node2D
## areas: dungeon travel +icecave*
## The run down the glass mountain as it is seen (SledgeRun is its numbers):
## the slope under the view, what stands along it, the hero on Aske's sledge
## with their animal behind them, Rimefang coming after, and the snow in the
## air. The hero that walks waits at the top, unseen, and the camera stands
## back (CameraRig.FAR) and goes down with the sledge, a little ahead of it.

const ART := "sledge"
const GROUND := preload("res://shaders/slope.gdshader")
const SHAPES := preload("res://assets/world/land_shapes.png")
## How far down the view the sledge is kept, in the world's pixels from its
## middle, and how much further it looks ahead for each pixel a second.
const AHEAD := 34.0
const LOOKS := 0.16
## How the camera comes along: soon down the slope, slower across it.
const COMES := Vector2(3.2, 7.0)
## What stands on a tile, one of these by the cell; and what is left of it.
const STANDS := {
	"rock": [["nature", "rock_snow_1"], ["nature", "rock_snow_2"], ["nature", "rock_snow_1"], ["nature", "boulder_snow"]],
	"ice_column": [["dungeon_ice", "crystal"]],
	"pine": [["nature", "snow_1"], ["nature", "snow_2"], ["nature", "snow_small_1"], ["nature", "snow_3"], ["nature", "snow_4"], ["nature", "snow_small_2"]],
	"ski_pole": [[ART, "pole"]],
}
## How many rows past the view's edges what stands there is drawn from.
const PAST := Vector2i(2, 6)
## The beast's leap, at its highest.
const LEAPS := 46.0
const RUN_FPS := 12.0
## Leaning how far it is heard, and how often at the most.
const CARVES := 0.55
const CARVES_S := 0.26
## Rimefang over them: its shadow on the sledge, and how often it breathes
## down their necks.
const LOOMING := Vector2(132, 72)
const PANTS_S := 0.42
## It has them: its leap, the tumble, and it standing there; then its line, over
## the snow that covers the picture. And what is said, by how often.
const POUNCE_S := 0.45
const TUMBLE_S := 0.95
const STANDS_S := 0.7
const LINE_S := 2.4
const LINES: Array[String] = [
	"He sits on the sledge. You were using it.",
	"Snow down your neck. He looks sorry. Crystals trip him, you recall.",
	"He waits while you turn it the right way up, then counts to three.",
	"He is getting tired. He would like you to know it was a draw.",
]
## How long the first run says its keys.
const KEYS_S := 7.0

var world: World
var view: MapView
var run: SledgeRun
## Driven by the harness, a tick at a time, and never by the clock.
var driven := false
## Whether the camera is this run's, and it goes on.
var going := false
var _ground: Polygon2D
var _look: ShaderMaterial
var _flat: Node2D
var _snow: SledgeSnow
var _rider: SledgeRider
var _beast: SledgeBeast
var _beast_shade: Sprite2D
## What stands, a row of [foot, family, piece, cell] each, down the slope, and
## the sprites of those in view by their place in it.
var _stands: Array = []
var _shown := {}
var _pool: Array[Sprite2D] = []
var _was := Vector2.ZERO
var _beast_was := Vector2.ZERO
var _camera := Vector2.INF
var _loom: Sprite2D
var _panted := 0.0
var _carved := 0.0
static var _frames := {}


func _init(on: MapView) -> void:
	view = on
	name = "sledge_slope"


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_look = ShaderMaterial.new()
	_look.shader = GROUND
	_look.set_shader_parameter("slope", _mask())
	_look.set_shader_parameter("cells", Vector2(view.data.size))
	_look.set_shader_parameter("land_shapes", SHAPES)
	_ground = Polygon2D.new()
	_ground.polygon = PackedVector2Array([Vector2.ZERO, Vector2(700, 0), Vector2(700, 420), Vector2(0, 420)])
	_ground.material = _look
	add_child(_ground)
	_flat = Node2D.new()
	add_child(_flat)
	_plan()
	_snow = SledgeSnow.new()
	add_child(_snow)


## A texel a cell: red the rock, green the ice, blue the powder, alpha a
## crevasse.
func _mask() -> ImageTexture:
	var size := view.data.size
	var image := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in size.y:
		for x in size.x:
			var tile: String = view.data.grid[Vector2i(x, y)]
			image.set_pixel(x, y, Color(float(tile == "mountain"), float(tile == "ice" or tile == "glaze"), float(tile == "powder"), float(tile == "chasm")))
	return ImageTexture.create_from_image(image)


## Everything that stands, from the top down; the jumps lie flat.
func _plan() -> void:
	for y in view.data.size.y:
		for x in view.data.size.x:
			var cell := Vector2i(x, y)
			var tile: String = view.data.grid[cell]
			if STANDS.has(tile):
				var many: Array = STANDS[tile]
				var one: Array = many[(x * 7 + y * 13 + (y / 5) * 3) % many.size()]
				_stands.append([Vector2(MapView.center(cell).x, (y + 1) * SledgeRun.CELL - 3.0), one[0], one[1], cell])
			elif tile == "ramp" and view.data.grid.get(cell - Vector2i(1, 0)) != "ramp":
				var wide := 1
				while view.data.grid.get(cell + Vector2i(wide, 0)) == "ramp":
					wide += 1
				var lip := WorldArt.sprite(ART, "ramp")
				lip.position = Vector2((x + wide / 2.0) * SledgeRun.CELL, (y + 1) * SledgeRun.CELL)
				_flat.add_child(lip)


# --- Setting off --------------------------------------------------------------

## The hero sits down on it at the top (or wherever they stand, for the
## harness) with `company` behind them (SledgeRun.with), and it goes.
func set_off(in_world: World, company: String) -> void:
	world = in_world
	run = SledgeRun.new(view.data, company)
	var hero := world.player
	if hero.position.distance_to(run.at) > 40.0:
		run.at = hero.position
		run.speed = SledgeRun.CRUISE
		run.stride = run.speed
		run.beast = run.at - Vector2(0, run.gap)
		run._acted = int(run.at.y / SledgeRun.CELL)
		while run.gate + 1 < run.gates.size() and run.at.y > run.gates[run.gate + 1] * SledgeRun.CELL:
			run.gate += 1
	run.met.connect(_met)
	_was = run.at
	_beast_was = run.beast
	aside(world, true)
	_rider = SledgeRider.new()
	view.actors.add_child(_rider)
	if company != "":
		_wake_beast()
	var rig := world.camera_rig
	rig.follows = false
	rig.camera.zoom = rig.far()
	rig.camera.limit_left = -100000
	rig.camera.limit_top = -100000
	rig.camera.limit_right = 100000
	rig.camera.limit_bottom = 100000
	going = true
	_frame(1.0, 0.0)
	if GameState.world.sledge_best == 0.0:
		_say_keys()


## What steers it, on a plate, while the first stretch goes by: the HUD that
## gives hints is down.
func _say_keys() -> void:
	_tell(UiStyle.plated_footer("{key:move_left}/{key:move_right}  steer      {key:move_down}  go faster      {key:move_up}  hold back", Vector2.ZERO), 640.0, KEYS_S)


## `plate` in the middle of the picture at `y` for `seconds`.
func _tell(plate: Control, y: float, seconds: float) -> void:
	var over := CanvasLayer.new()
	over.layer = 4
	add_child(over)
	plate.resized.connect(func() -> void: plate.position = Vector2(roundf(640.0 - plate.size.x / 2.0), y))
	over.add_child(plate)
	var goes := over.create_tween()
	goes.tween_interval(seconds)
	goes.tween_property(plate, "modulate:a", 0.0, 0.5)
	goes.tween_callback(over.queue_free)


func _wake_beast() -> void:
	_beast = SledgeBeast.new()
	_beast_shade = shadow_of(Vector2(66, 24))
	_beast.add_child(_beast_shade)
	_beast.move_child(_beast_shade, 0)
	view.actors.add_child(_beast)
	_loom = shadow_of(LOOMING)
	_loom.position = Vector2(0, -12)
	_loom.z_index = 1
	_loom.modulate.a = 0.0
	_rider.add_child(_loom)


## A soft-edged nothing: the dark a thing in the air leaves on the snow.
static func shadow_of(size: Vector2) -> Sprite2D:
	var out := Sprite2D.new()
	var image := Image.create_empty(int(size.x), int(size.y), false, Image.FORMAT_RGBA8)
	for y in int(size.y):
		for x in int(size.x):
			if ((Vector2(x, y) + Vector2(0.5, 0.5) - size / 2.0) / (size / 2.0)).length() < 1.0:
				image.set_pixel(x, y, Color(0.16, 0.2, 0.42, 0.42))
	out.texture = ImageTexture.create_from_image(image)
	out.set_meta("dressed", true)
	return out


## The hero, who walks, and whoever walks with them out of the picture while
## the sledge has it, or back in it.
static func aside(world: World, away: bool) -> void:
	var hero := world.player
	hero.set_physics_process(not away)
	hero.visible = not away
	hero.drawing.show_shadow(not away)
	for along: Node2D in [world.companion, world.pet]:
		if is_instance_valid(along):
			along.visible = not away
			along.process_mode = Node.PROCESS_MODE_DISABLED if away else Node.PROCESS_MODE_INHERIT
	world.hud.root.visible = not away


## A piece's frame, each cut once.
static func frame_of(piece: String, frame: int, lit := false) -> Texture2D:
	var key := [piece, frame, lit]
	if not _frames.has(key):
		_frames[key] = WorldArt.texture(ART, piece, frame, lit)
	return _frames[key]


# --- Going down ---------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if not going or driven:
		return
	var way := world.player.heading()
	tick(delta, way.x, way.y)


## One tick, steered.
func tick(delta: float, steer: float, push: float) -> void:
	_was = run.at
	_beast_was = run.beast
	run.step(delta, steer, push)
	_snow.tick(delta, run)
	if driven:
		return
	if run.with == "chase":
		SledgeWay.hunted(world)
		_breathes(delta)
	# The runners biting as it carves.
	_carved += delta
	if absf(run.lean) > CARVES and run.height() == 0.0 and _carved > CARVES_S:
		_carved = 0.0
		Sound.play("step_ice" if run.ground(run.at) in ["ice", "glaze"] else "step_snow")


## It is at their backs: its breath comes past them, the oftener the nearer.
func _breathes(delta: float) -> void:
	_panted += delta * (0.6 + run.near())
	if run.near() <= 0.0 or _panted < PANTS_S:
		return
	_panted = 0.0
	_snow.puff(run.beast + Vector2(0, -14), run.at + Vector2(0, -14), run.speed)
	Sound.play("step_snow", false, 0.6, -4.0 + 6.0 * run.near())


func _process(delta: float) -> void:
	if going:
		_frame(1.0 if driven else Engine.get_physics_interpolation_fraction(), delta)


## The picture between two ticks: the sledge, the beast, the ground under the
## view and what stands in it.
func _frame(share: float, delta: float) -> void:
	var at := (_was.lerp(run.at, share) * 2.0).round() / 2.0
	_rider.position = at
	_rider.pose(run.lean, roundf(run.height()), run.seconds)
	if _beast != null:
		_frame_beast((_beast_was.lerp(run.beast, share) * 2.0).round() / 2.0)
	_aim(at, delta)
	var seen := world.camera_rig.view_rect()
	_ground.position = seen.position.floor() - Vector2(8, 8)
	_look.set_shader_parameter("river", Vector2(run.river) * SledgeRun.CELL)
	_look.set_shader_parameter("broken", run.broken if run.broken != INF else -1000.0)
	_strips()
	_stand(seen)
	_snow.frame(seen, share, run)
	if _loom != null:
		_loom.modulate.a = run.near()


func _frame_beast(at: Vector2) -> void:
	_beast.position = at
	var piece := "run"
	var frame := int(run.seconds * RUN_FPS) % 6
	var up := 0.0
	match run.does:
		"leap":
			var flown := inverse_lerp(SledgeRun.TOLD * 0.42, SledgeRun.TOLD, run.into)
			piece = "leap"
			frame = 0 if flown < 0.0 else (1 if flown < 0.55 else 2)
			up = LEAPS * 4.0 * clampf(flown, 0.0, 1.0) * (1.0 - clampf(flown, 0.0, 1.0))
		"landed", "skids":
			piece = "leap"
			frame = 3
		"breath":
			if run.into > SledgeRun.TOLD * 0.55:
				piece = "breath"
				frame = int(run.seconds * 8.0) % 2
	_beast.pose(piece, frame)
	_beast.turn(run.at.x < at.x - 6.0 if absf(run.at.x - at.x) > 6.0 else _beast.turned(), up)
	_beast_shade.scale = Vector2.ONE * clampf(1.0 - up / 140.0, 0.6, 1.0)


## The view: a little ahead of the sledge, the further the faster, and half
## way back to the middle of the slope.
func _aim(at: Vector2, delta: float) -> void:
	var middle := view.data.size.x * SledgeRun.CELL / 2.0
	var ahead := AHEAD + (0.0 if GameState.settings.reduce_motion else (run.speed - SledgeRun.CRUISE) * LOOKS)
	var wanted := Vector2(lerpf(middle, at.x, 0.62), at.y + ahead)
	if _camera == Vector2.INF or absf(_camera.y - wanted.y) > 400.0:
		_camera = wanted
	_camera.x = lerpf(_camera.x, wanted.x, 1.0 - exp(-COMES.x * delta))
	_camera.y = at.y + lerpf(_camera.y - at.y, ahead, 1.0 - exp(-COMES.y * 0.4 * delta)) if delta > 0.0 else _camera.y
	var camera := world.camera_rig.camera
	camera.global_position = (_camera * 2.0).round() / 2.0
	if delta > 0.0:
		world.camera_rig.apply_shake(delta)


## The strips a breath has frozen, and the one it is about to.
func _strips() -> void:
	var boxes: Array[Vector4] = []
	var far: Array[float] = []
	for one in run.strips:
		boxes.append(Vector4(one.position.x, one.position.y, one.size.x, one.size.y))
		far.append(1.0)
	if run.does == "breath" and boxes.size() < 4:
		boxes.append(Vector4(run.strip.position.x, run.strip.position.y, run.strip.size.x, run.strip.size.y))
		far.append(clampf((run.into - SledgeRun.TOLD * 0.55) / (SledgeRun.TOLD * 0.45), 0.0, 1.0))
	while boxes.size() < 4:
		boxes.append(Vector4.ZERO)
		far.append(0.0)
	_look.set_shader_parameter("strips", boxes)
	_look.set_shader_parameter("chilled", far)


## What stands in the view, its sprites used again as it goes by.
func _stand(seen: Rect2) -> void:
	var top := seen.position.y - PAST.x * SledgeRun.CELL
	var low := seen.end.y + PAST.y * SledgeRun.CELL
	for i: int in _shown.keys():
		var foot: Vector2 = _stands[i][0]
		if foot.y < top or foot.y > low:
			var gone: Sprite2D = _shown[i]
			gone.hide()
			_pool.append(gone)
			_shown.erase(i)
	for i in range(_stands.bsearch_custom(top, func(one: Variant, y: Variant) -> bool: return (one[0] as Vector2).y < float(y)), _stands.size()):
		var foot: Vector2 = _stands[i][0]
		if foot.y > low:
			break
		if not _shown.has(i):
			_shown[i] = _sprite()
			_dress(i)


func _sprite() -> Sprite2D:
	if not _pool.is_empty():
		var again: Sprite2D = _pool.pop_back()
		again.show()
		return again
	var out := Sprite2D.new()
	out.centered = false
	out.material = Juice.fighter_material()
	view.actors.add_child(out)
	return out


func _dress(i: int) -> void:
	var sprite: Sprite2D = _shown[i]
	var one: Array = _stands[i]
	sprite.position = one[0]
	if run.gone.has(one[3]):
		sprite.texture = frame_of("stub", i % 3)
		sprite.offset = -WorldArt.foot(ART, "stub")
	else:
		sprite.texture = WorldArt.texture(one[1], one[2])
		sprite.offset = -WorldArt.foot(one[1], one[2])


# --- What it meets ------------------------------------------------------------

func _met(what: String, where: Vector2, how: String) -> void:
	match what:
		"knock":
			_snow.burst(where, 22, 90.0)
			if not driven:
				var hits := "bigbeast_attack" if how == "rimefang" else "hit_blunt"
				Sound.play(hits)
				world.camera_rig.shake(5.0, 0.3)
		"scrape":
			_snow.burst(where, 6, 50.0)
		"broke":
			for i: int in _shown:
				if MapView.center(_stands[i][3]) == where:
					_dress(i)
			_snow.shards(where, 14)
			if run.with == "chase":
				_snow.shards(run.beast, 20)
			if not driven:
				Sound.play("impact_ice")
				world.camera_rig.shake(2.5, 0.15)
		"jump":
			if not driven:
				Sound.play("dodge")
		"land":
			_snow.burst(where, 26, 80.0)
			if not driven:
				Sound.play("step_snow")
				world.camera_rig.shake(2.0, 0.12)
		"gate":
			_light_gate(int(how))
		"mark":
			if not driven:
				var shape := Telegraph.circle(where, 1.0)
				for i in shape.size():
					shape[i] = where + (shape[i] - where) * SledgeRun.LANDS
				Telegraph.mark(world, shape, SledgeRun.TOLD, Callable(), true)
		"strike":
			_snow.burst(where, 34, 130.0)
			if not driven:
				world.camera_rig.shake(4.0, 0.25)
		"breathes":
			if not driven:
				Sound.play("cast_ice")
		"crack":
			if not driven:
				Sound.play("ruin_falls")
		"caught":
			_caught()
		"down":
			if not driven:
				_arrives()


## The foot of the slope: in a run for the pleasure of it, how long it took and
## who was first, while the sledge runs out.
func _arrives() -> void:
	if run.with != "chase":
		var time := SledgeWay.watch(run.seconds)
		var words := time
		if run.with == "race":
			words = (Text.t("%s, and you were first!") if run.won else Text.t("%s, and Rimefang was first!")) % time
		var plate := PanelContainer.new()
		plate.add_theme_stylebox_override("panel", UiStyle.plate(18))
		plate.add_child(UiStyle.strong(words, 24, UiStyle.INK))
		_tell(plate, 150.0, SledgeWay.TOLD_S)
		Sound.play("quest_done" if run.won else "stood_down")
		await get_tree().create_timer(SledgeWay.TOLD_S, false).timeout
	SledgeWay.arrives(world, run)


## The two lamps of a gate lit as Liane's goes by.
func _light_gate(i: int) -> void:
	for one: Array in _stands:
		if one[2] == "pole" and (one[3] as Vector2i).y == run.gates[i]:
			var lamp := Lights.make(one[0] + Vector2(0, -44), 60.0, Lights.LANTERN, 0.5, true)
			add_child(lamp)
	if not driven:
		Sound.play("lamp_lit")


## It has the sledge: over it goes, they and the lantern in the snow, and it
## stands there. Then the snow over the picture and a line, and it clears on
## the last gate passed.
func _caught() -> void:
	if driven:
		run.again()
		return
	going = false
	_loom.modulate.a = 0.0
	run.does = "run"
	var beast_from := run.beast
	var sledge_from := run.at
	var side := 1.0 if run.at.x < view.data.size.x * SledgeRun.CELL / 2.0 else -1.0
	var goes := create_tween()
	goes.tween_method(func(by: float) -> void:
		run.beast = beast_from.lerp(sledge_from + Vector2(0, -6), by)
		run.at = sledge_from + Vector2(0, 30.0 * by)
		_beast.pose("leap", 1 if by < 0.5 else 2)
		_beast.turn(_beast.turned(), 26.0 * 4.0 * by * (1.0 - by))
		_tumbles(0.0), 0.0, 1.0, POUNCE_S)
	goes.tween_callback(func() -> void:
		Sound.play("bigbeast_attack")
		Sound.play("hit_blunt")
		world.camera_rig.shake(5.0, 0.3)
		_snow.burst(run.at, 40, 130.0)
		_beast.turn(side < 0.0)
		_beast.pose("leap", 3)
		sledge_from = run.at)
	goes.tween_method(func(by: float) -> void:
		run.at.y = sledge_from.y + 46.0 * by
		if not run.walled(run.at + Vector2(side, 0)):
			run.at.x = sledge_from.x + side * 40.0 * by
		_tumbles(by), 0.0, 1.0, TUMBLE_S).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	goes.tween_callback(func() -> void:
		_snow.burst(run.at, 30, 80.0)
		Sound.play("step_snow")
		_beast.pose("look", 0))
	goes.tween_method(func(_by: float) -> void: _tumbles(1.0), 0.0, 1.0, STANDS_S)
	await goes.finished
	var veil := SledgeWay.veiled(world, false)
	var plate := PanelContainer.new()
	plate.add_theme_stylebox_override("panel", UiStyle.plate(18))
	plate.add_child(UiStyle.label(Text.t(LINES[mini(run.falls, LINES.size()) - 1]), UiStyle.reading(16), UiStyle.INK))
	_tell(plate, 340.0, LINE_S)
	await get_tree().create_timer(LINE_S, false).timeout
	run.again()
	for i: int in _shown:
		_dress(i)
	_was = run.at
	_beast_was = run.beast
	_camera = Vector2.INF
	_rider.tumble(0.0)
	going = true
	SledgeWay.lift(veil)


## A frame of it, the sledge `by` of the way over.
func _tumbles(by: float) -> void:
	var delta := get_process_delta_time()
	SledgeWay.hunted(world)
	_rider.position = run.at.round()
	_rider.tumble(by)
	_beast.position = run.beast.round()
	_snow.drift(delta)
	if by > 0.0 and by < 1.0:
		_snow.burst(run.at, 2, 70.0)
	_aim(run.at, delta)
	var seen := world.camera_rig.view_rect()
	_ground.position = seen.position.floor() - Vector2(8, 8)
	_stand(seen)
	_snow.frame(seen, 1.0, run)


func describe() -> String:
	return "%d/%d gate %d knocks %d falls %d near %d %s %.1fs%s" % [int(run.at.y), run.ends, run.gate + 1, run.knocks, run.falls, roundi(run.gap), run.with if run.with != "" else "alone", run.seconds, " down" if run.done else ""] if run != null else "waiting"
