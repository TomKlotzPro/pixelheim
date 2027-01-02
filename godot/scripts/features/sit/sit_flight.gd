class_name SitFlight
extends SitStage
## areas: story night travel +overworld*
## The long way home: he flies them round the whole Reach as the day comes up over
## it, with nothing round his neck (tools/hand/fafnyr_fly.py). Nobody steers, and
## nobody says anything. The hero on his back is the hero the world follows, so the
## land below is there as it always is.

const DIR := "res://assets/sit/"
## The way, in cells of the overworld: off the mountain's gate, over the ridges to
## the east, the big river, the forests, round under the village's walls, the
## fields, the river again, and in by the gate.
const WAY: Array[Vector2] = [
	Vector2(48, 10), Vector2(58, 12), Vector2(72, 15), Vector2(83, 25), Vector2(80, 39), Vector2(68, 54), Vector2(49, 60),
	Vector2(28, 57), Vector2(15, 46), Vector2(19, 33), Vector2(34, 27), Vector2(47, 33), Vector2(48, 41), Vector2(48, 47),
]
const SPEED := 118.0
## How high over the ground he goes, and how long he takes to be up there.
const HIGH := 74.0
const RISES_S := 2.6
const LOOKS_ON := 34.0
## Seconds a picture of a beat stays; he beats, then glides.
const BEAT_S := 0.13
const BEATS := 3
const GLIDES_S := 2.2
const Z := 60
const SHADOW_Z := 30
## The two banks of cloud: how much faster than the land, how thick, how far they
## reach.
const BANKS: Array = [[1.35, 0.5, -26.0], [2.1, 0.34, -34.0]]
const ROWS := {"up": [11, 12, 13], "right": [14, 15, 0, 1, 2], "down": [3, 4, 5]}

var _about := {}
var _curve := Curve2D.new()
var _gone := 0.0
var _seconds := 0.0
var _him := Sprite2D.new()
var _shade := Sprite2D.new()
var _rider := Sprite2D.new()
var _clouds: Array[ColorRect] = []
var _over := false


func _ready() -> void:
	quiet_hud(true)
	_about = JSON.parse_string(FileAccess.get_file_as_string(DIR + "fafnyr_fly.json"))
	var way := _goes()
	for i in way.size():
		var leans := (way[mini(i + 1, way.size() - 1)] - way[maxi(i - 1, 0)]) * MapView.TILE / 5.0
		_curve.add_point(way[i] * MapView.TILE, -leans, leans)
	var hero := world.player
	hold_hero(true)
	hero.aloft = true
	hero.sprite.hide()
	hero.drawing.show_shadow(false)
	_him.texture = load(DIR + "fafnyr_fly.png")
	_shade.texture = _him.texture
	_shade.material = EnemyDrawing.foot_shade()
	_rider.texture = HeroArt.texture(GameState.upkeep.hero_clad())
	for part: Sprite2D in [_shade, _him, _rider]:
		part.region_enabled = true
		part.centered = false
		part.z_as_relative = false
		part.z_index = SHADOW_Z if part == _shade else Z
		add_child(part)
	for bank: Array in BANKS:
		_clouds.append(_cloud(Z + 5 if bank == BANKS[1] else SHADOW_Z + 5))
	_sets_off()
	_process(0.0)


func _goes() -> Array[Vector2]:
	return WAY


## The day comes up as they fly.
func _sets_off() -> void:
	Sound.play_theme("dawn")
	var day := create_tween()
	day.tween_property(GameState.world, "steps", Sit.sunrise(GameState.world.steps, Sit.MORNING), _curve.get_baked_length() / SPEED)


func _arrives() -> void:
	SitFeature.go(world, Sit.HOME)


func _cloud(z: int) -> ColorRect:
	var sky := ColorRect.new()
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky.size = Vector2.ONE * (1 << 17)
	sky.position = -sky.size / 2.0
	sky.z_as_relative = false
	sky.z_index = z
	sky.light_mask = 0
	var look := ShaderMaterial.new()
	look.shader = Ride.CLOUDS
	look.set_shader_parameter("clouds", preload("res://assets/world/cloud_shapes.png"))
	look.set_shader_parameter("drawn", Ride.DRAWN_OUT)
	sky.material = look
	sky.visible = not still()
	add_child(sky)
	return sky


func _exit_tree() -> void:
	super()
	world.camera_rig.ahead = Vector2.ZERO
	if is_instance_valid(world.player):
		world.player.aloft = false
		# Brought down on the square, they are on his back still (SitHome).
		if SitFeature.stage(world) == null:
			world.player.sprite.show()
			world.player.drawing.show_shadow(true)


func _process(delta: float) -> void:
	_seconds += delta
	var long := _curve.get_baked_length()
	_gone = minf(long, _gone + delta * SPEED * clampf(_seconds / RISES_S, 0.35, 1.0))
	var at := _curve.sample_baked(_gone, true)
	var to := _curve.sample_baked(minf(long, _gone + 14.0), true) - _curve.sample_baked(maxf(0.0, _gone - 14.0), true)
	world.player.position = at
	world.last_player_position = at
	# The view up where they are, and a little on the way they go.
	world.camera_rig.ahead = world.camera_rig.ahead.lerp(Vector2(0, -HIGH) + to.normalized() * LOOKS_ON, 1.0 - exp(-1.6 * delta) if _seconds > delta else 1.0)
	_pose(at, wrapi(roundi(to.angle() / TAU * 16.0), 0, 16))
	for i in _clouds.size():
		var look := _clouds[i].material as ShaderMaterial
		look.set_shader_parameter("at", (at * float(BANKS[i][0])).floor())
		look.set_shader_parameter("pixel", maxf(1.0, roundf(world.camera_rig.camera.zoom.x * world.camera_rig.stretch())))
		look.set_shader_parameter("reach", BANKS[i][2])
		look.set_shader_parameter("thick", float(BANKS[i][1]))
	if _gone >= long and not _over:
		_over = true
		_arrives()


## Him over `at`, going `way`, with whoever he carries.
func _pose(at: Vector2, way: int) -> void:
	var drawn: Array = _about["ways"]
	var left := float(way) not in drawn
	var column := drawn.find(float(wrapi(8 - way, 0, 16) if left else way))
	var cell := Vector2(_about["cell"][0], _about["cell"][1])
	var foot := Vector2(_about["foot"][0], _about["foot"][1])
	var row := _wing()
	var up := HIGH * smoothstep(0.0, RISES_S, _seconds + 0.5) + (0.0 if still() else 3.0 * sin(_seconds * 1.7))
	var region := Rect2(Vector2(column, row) * cell, cell)
	var corner := -Vector2(cell.x - foot.x if left else foot.x, foot.y)
	for part: Sprite2D in [_him, _shade]:
		part.region_rect = region
		part.flip_h = left
	_him.position = (at + corner - Vector2(0, up)).round()
	_shade.position = (at + corner + Vector2(10, 6)).round()
	_shade.modulate.a = 0.8
	var seat: Array = _about["seat"][row * drawn.size() + column]
	var facing := "left"
	for name: String in ROWS:
		if way in ROWS[name]:
			facing = name
	var said: Array = FigureArt.PERSON[facing]
	_rider.region_rect = Rect2(FigureArt.drawn("idle", 0) * HeroArt.CELL, int(said[0]) * HeroArt.CELL, HeroArt.CELL, SitSeat.HIPS)
	_rider.flip_h = said[1]
	_rider.position = (at - Vector2(0, up) + Vector2(-float(seat[0]) if left else float(seat[0]), float(seat[1])) - Vector2(HeroArt.CELL / 2.0, SitSeat.HIPS)).round()


## Which picture of his wings: some beats, and a long glide.
func _wing() -> int:
	if still():
		return int(_about["glide"])
	var beats := int(_about["beat"]) * BEATS * BEAT_S
	var t := fmod(_seconds, beats + GLIDES_S)
	return int(t / BEAT_S) % int(_about["beat"]) if t < beats else int(_about["glide"])


func says() -> String:
	return "flight:%d" % roundi(100.0 * _gone / _curve.get_baked_length())
