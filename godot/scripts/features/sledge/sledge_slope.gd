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
## The seat, over the snow, and where the animal sits behind the hero.
const SEAT := 9.0
const PERCH := Vector2(11, -13)
const LANTERN_AT := Vector2(-15, -14)
## The beast's leap, at its highest.
const LEAPS := 46.0
const RUN_FPS := 12.0
const BAR := Vector2(26, 3)
const BAR_S := 2.2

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
var _rider: Node2D
var _seat: Node2D
var _shade: Sprite2D
var _back: Sprite2D
var _front: Sprite2D
var _halves: Array[Sprite2D] = []
var _beast: Node2D
var _beast_body: Sprite2D
var _beast_lit: Sprite2D
var _beast_shade: Sprite2D
var _lamp: PointLight2D
## What stands, a row of [foot, family, piece, cell] each, down the slope, and
## the sprites of those in view by their place in it.
var _stands: Array = []
var _shown := {}
var _pool: Array[Sprite2D] = []
var _was := Vector2.ZERO
var _beast_was := Vector2.ZERO
var _camera := Vector2.INF
var _bar_left := 0.0
var _hint_left := 0.0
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
	run.life = maxf(0.5, float(GameState.hero.hp) / float(GameState.hero.stats["maxHp"]))
	var hero := world.player
	if hero.position.distance_to(run.at) > 40.0:
		run.at = hero.position
		run.speed = SledgeRun.CRUISE
		run.beast = run.at - Vector2(0, SledgeRun.BEHIND)
		run._acted = int(run.at.y / SledgeRun.CELL)
		while run.gate + 1 < run.gates.size() and run.at.y > run.gates[run.gate + 1] * SledgeRun.CELL:
			run.gate += 1
	run.met.connect(_met)
	_was = run.at
	_beast_was = run.beast
	hero.set_physics_process(false)
	hero.hide()
	hero.drawing.show_shadow(false)
	for along: Node2D in [world.companion, world.pet]:
		if is_instance_valid(along):
			along.hide()
			along.process_mode = Node.PROCESS_MODE_DISABLED
	world.hud.root.hide()
	_board()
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


## The sledge with everyone on it.
func _board() -> void:
	_rider = Node2D.new()
	_shade = _shadow(Vector2(30, 11))
	_rider.add_child(_shade)
	_seat = Node2D.new()
	_rider.add_child(_seat)
	_back = _part("sledge_back")
	_seat.add_child(_back)
	_take_pet()
	var ground := int(FigureArt.table(FigureArt.RIG)["ground"])
	for half: Vector2i in [Vector2i(0, ThroneSeat.HIPS), Vector2i(ThroneSeat.HIPS + ThroneSeat.THIGHS, HeroArt.CELL)]:
		var part := Sprite2D.new()
		part.region_enabled = true
		part.region_rect = Rect2(FigureArt.drawn("idle", 0) * HeroArt.CELL, half.x, HeroArt.CELL, half.y - half.x)
		part.centered = false
		part.texture = HeroArt.texture(GameState.upkeep.hero_clad())
		part.set_meta("at", Vector2(-HeroArt.CELL / 2.0, half.x - ground - SEAT + (ThroneSeat.THIGHS if half.x == 0 else 0) + 8.0))
		part.material = Npc.rim_material()
		_seat.add_child(part)
		_halves.append(part)
	_front = _part("sledge_front")
	_seat.add_child(_front)
	var lantern := WorldArt.sprite("things", "lianes_lantern") if WorldArt.has("things", "lianes_lantern") else Sprite2D.new()
	lantern.position = LANTERN_AT
	_seat.add_child(lantern)
	_lamp = Lights.make(LANTERN_AT, 120.0, Lights.LANTERN, 0.5, true)
	_seat.add_child(_lamp)
	view.actors.add_child(_rider)


## Their animal behind them, its ears in the wind.
func _take_pet() -> void:
	var id := Pets.beside(GameState.settlement)
	if id == "":
		return
	var art := Pets.sheet(id, Pets.age(GameState.settlement, id), Pets.kept(GameState.settlement, id)["coat"])
	var pet := AnimatedSprite2D.new()
	pet.sprite_frames = Figures.frames(art)
	pet.material = Juice.fighter_material()
	pet.position = PERCH + Vector2(0, Figures.lift(art))
	pet.play(Figures.pick(pet.sprite_frames, "sit", "down"))
	_seat.add_child(pet)


func _wake_beast() -> void:
	_beast = Node2D.new()
	_beast_shade = _shadow(Vector2(66, 24))
	_beast.add_child(_beast_shade)
	_beast_body = Sprite2D.new()
	_beast_body.centered = false
	_beast_body.offset = -WorldArt.foot(ART, "rimefang_run")
	_beast_body.material = Juice.fighter_material()
	_beast.add_child(_beast_body)
	_beast_lit = Sprite2D.new()
	_beast_lit.centered = false
	_beast_lit.offset = _beast_body.offset
	_beast_lit.material = Lights.unshaded()
	_beast.add_child(_beast_lit)
	view.actors.add_child(_beast)


func _part(piece: String) -> Sprite2D:
	var out := Sprite2D.new()
	out.centered = false
	out.offset = -WorldArt.foot(ART, piece)
	out.set_meta("piece", piece)
	return out


static func _shadow(size: Vector2) -> Sprite2D:
	var out := Sprite2D.new()
	var image := Image.create_empty(int(size.x), int(size.y), false, Image.FORMAT_RGBA8)
	for y in int(size.y):
		for x in int(size.x):
			if ((Vector2(x, y) + Vector2(0.5, 0.5) - size / 2.0) / (size / 2.0)).length() < 1.0:
				image.set_pixel(x, y, Color(0.16, 0.2, 0.42, 0.42))
	out.texture = ImageTexture.create_from_image(image)
	out.set_meta("dressed", true)
	return out


## A piece's frame, each cut once.
static func frame_of(piece: String, frame: int, lit := false) -> Texture2D:
	var key := [piece, frame, lit]
	if not _frames.has(key):
		_frames[key] = WorldArt.texture(ART, piece, frame, lit)
	return _frames[key]


# --- Going down ---------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if not going or driven or run.done:
		return
	var way := world.player.heading()
	tick(delta, way.x, way.y)


## One tick, steered.
func tick(delta: float, steer: float, push: float) -> void:
	_was = run.at
	_beast_was = run.beast
	run.step(delta, steer, push)
	_snow.tick(delta, run)


func _process(delta: float) -> void:
	if going:
		_frame(1.0 if driven else Engine.get_physics_interpolation_fraction(), delta)


## The picture between two ticks: the sledge, the beast, the ground under the
## view and what stands in it.
func _frame(share: float, delta: float) -> void:
	var at := (_was.lerp(run.at, share) * 2.0).round() / 2.0
	_rider.position = at
	var up := roundf(run.height())
	_seat.position.y = -up
	_shade.scale = Vector2.ONE * clampf(1.0 - up / 90.0, 0.6, 1.0)
	var turn := clampi(roundi(run.lean * 3.4), -3, 3)
	for part: Sprite2D in [_back, _front]:
		part.texture = frame_of(String(part.get_meta("piece")), turn + 3)
	for i in _halves.size():
		_halves[i].position = (_halves[i].get_meta("at") as Vector2) + Vector2(turn * (2 - i), absf(turn) * 0.5 + (1.0 if fmod(run.seconds * 9.0, 2.0) < 1.0 and up == 0.0 else 0.0)).round()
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
	_show_life(at, delta)


func _frame_beast(at: Vector2) -> void:
	_beast.position = at
	var piece := "rimefang_run"
	var frame := int(run.seconds * RUN_FPS) % 6
	var up := 0.0
	match run.does:
		"leap":
			var flown := inverse_lerp(SledgeRun.TOLD * 0.42, SledgeRun.TOLD, run.into)
			piece = "rimefang_leap"
			frame = 0 if flown < 0.0 else (1 if flown < 0.55 else 2)
			up = LEAPS * 4.0 * clampf(flown, 0.0, 1.0) * (1.0 - clampf(flown, 0.0, 1.0))
		"landed":
			piece = "rimefang_leap"
			frame = 3
		"breath":
			if run.into > SledgeRun.TOLD * 0.55:
				piece = "rimefang_breath"
				frame = int(run.seconds * 8.0) % 2
	_beast_body.texture = frame_of(piece, frame)
	_beast_lit.texture = frame_of(piece, frame, true)
	var flips := run.at.x < at.x - 6.0 if absf(run.at.x - at.x) > 6.0 else _beast_body.flip_h
	_beast_body.flip_h = flips
	_beast_lit.flip_h = flips
	_beast_body.position.y = -roundf(up)
	_beast_lit.position.y = -roundf(up)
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


## The hero's life over them for a moment, each time it changes: nothing else
## of the HUD is up.
func _show_life(at: Vector2, delta: float) -> void:
	_bar_left = maxf(0.0, _bar_left - delta)
	_snow.life = [at + Vector2(0, -44.0 - run.height()), run.life] if _bar_left > 0.0 else []


# --- What it meets ------------------------------------------------------------

func _met(what: String, where: Vector2, how: String) -> void:
	match what:
		"knock":
			_hurt()
			_snow.burst(where, 22, 90.0)
			if not driven:
				Sound.play("bigbeast_attack" if how == "rimefang" else "hit_blunt")
				world.camera_rig.shake(5.0, 0.3)
		"scrape":
			_snow.burst(where, 6, 50.0)
		"broke":
			for i: int in _shown:
				if MapView.center(_stands[i][3]) == where:
					_dress(i)
			_snow.shards(where, 14)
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
		"lost":
			_up_again()


func _hurt() -> void:
	_bar_left = BAR_S
	GameState.hero.hp = maxi(1, roundi(run.life * float(GameState.hero.stats["maxHp"])))
	GameState.hp_changed.emit(GameState.hero.hp, int(GameState.hero.stats["maxHp"]))


## The two lamps of a gate lit as Liane's goes by.
func _light_gate(i: int) -> void:
	for one: Array in _stands:
		if one[2] == "pole" and (one[3] as Vector2i).y == run.gates[i]:
			var lamp := Lights.make(one[0] + Vector2(0, -44), 60.0, Lights.LANTERN, 0.5, true)
			add_child(lamp)
	if not driven:
		Sound.play("lamp_lit")


## Out of life: the snow comes over the picture, and it clears on the last
## gate passed.
func _up_again() -> void:
	if driven:
		run.again()
		return
	going = false
	var over := CanvasLayer.new()
	over.layer = 3
	add_child(over)
	var white := ColorRect.new()
	white.color = Color(0.9, 0.94, 0.97, 0.0)
	white.set_anchors_preset(Control.PRESET_FULL_RECT)
	over.add_child(white)
	var fade := white.create_tween()
	fade.tween_property(white, "color:a", 1.0, 0.45)
	fade.tween_interval(0.2)
	fade.tween_callback(func() -> void:
		run.again()
		_hurt()
		_was = run.at
		_beast_was = run.beast
		_camera = Vector2.INF
		going = true)
	fade.tween_property(white, "color:a", 0.0, 0.6)
	fade.tween_callback(over.queue_free)


func describe() -> String:
	return "%d/%d gate %d knocks %d falls %d life %d%% %s %.1fs%s" % [int(run.at.y), run.ends, run.gate + 1, run.knocks, run.falls, roundi(run.life * 100.0), run.with if run.with != "" else "alone", run.seconds, " down" if run.done else ""] if run != null else "waiting"
