class_name Marcher
extends Node2D
## areas: story combat +summit*
## One of those who walk up behind the crown (Column): in the file, or off on
## an errand of their own (`go`), a torch or their group's banner in hand. They
## have no body: nobody is ever shut in by their own army.

const HAND := Vector2(7, -9)
const FLAME := Vector2(0, -12)
const TORCH_FPS := 9.0
const WAVE_FPS := 5.0
const TORCH_LIGHT := Color(1.0, 0.68, 0.36)
const TORCH_REACH := 74.0
const GLOW := 14
const PACE := 96.0
const HURRY := 150.0
const WORDS := Color(1.0, 0.94, 0.8)
## How much of each flame the wind leaves, 1 none of it lost (MarchRoad).
static var calm := 1.0
static var _halo: Texture2D

var world: World
var sheet := ""
var group := ""
## "torch", "banner" or nothing; and whether their torch lights the ground too.
var holds := ""
var lights := false
var sprite := AnimatedSprite2D.new()
var gait: Gait
var facing := "up"
## Where along the way they are, and how far off it (Column).
var along := 0.0
var aside := 0.0
## Off on their own: where to, what they do there, and how fast.
var goal := Vector2.INF
var then := Callable()
var pace := PACE
var _held: AnimatedSprite2D
var _glow: Sprite2D
var _light: PointLight2D
var _phase := randf() * 9.0


func _init(of: World, who: Dictionary, with := "", lit := false) -> void:
	world = of
	sheet = who["sheet"]
	group = who["group"]
	holds = with
	lights = lit


func _ready() -> void:
	var art := Figures.villager(sheet)
	sprite.sprite_frames = Figures.frames(art)
	sprite.position = Vector2(0, Figures.lift(art))
	sprite.material = Juice.fighter_material()
	add_child(EnemyDrawing.ground_shadow(sprite, 1.0, sprite.position.y))
	add_child(sprite)
	gait = Gait.new(sprite, art, 1.0)
	if holds != "":
		var piece := "torch" if holds == "torch" else "banner_" + group
		_held = AnimatedSprite2D.new()
		_held.sprite_frames = WorldArt.frames("march", piece, TORCH_FPS if holds == "torch" else WAVE_FPS)
		_held.centered = false
		_held.offset = -WorldArt.foot("march", piece)
		_held.material = Relief.material(Relief.PLAIN, false)
		add_child(_held)
		if not GameState.settings.reduce_motion:
			_held.play()
		_held.frame = randi() % 4
	if holds == "torch":
		_held.material = Lights.unshaded()
		if _halo == null:
			_halo = Lights.glow_texture(GLOW, TORCH_LIGHT, 0.22, 5)
		_glow = Sprite2D.new()
		_glow.texture = _halo
		_glow.material = Lights.glow()
		add_child(_glow)
		if lights:
			_light = Lights.make(Vector2.ZERO, TORCH_REACH, TORCH_LIGHT, 0.85)
			add_child(_light)
	look(facing)


## Turned `way` where they stand.
func look(way: String) -> void:
	facing = way
	gait.face(way)
	sprite.play(Figures.pick(sprite.sprite_frames, "idle", way))
	_hold()


func _hold() -> void:
	if _held == null:
		return
	var side := -1.0 if facing == "left" else 1.0
	_held.position = HAND * Vector2(side, 1)
	# A banner streams out behind whoever carries it.
	_held.scale.x = -side if holds == "banner" else 1.0
	_held.z_index = 0
	move_child(_held, 1 if facing == "up" else -1)
	if _glow != null:
		_glow.position = _held.position + FLAME
		move_child(_glow, -1)
	if _light != null:
		_light.position = _held.position + FLAME


## A step to `spot`, drawn as walked.
func step(spot: Vector2, delta: float) -> void:
	var by := spot - position
	if by.length() < 0.02:
		stand(delta)
		return
	position = spot
	var way := Gait.dir_of(by)
	if way != facing:
		facing = way
		_hold()
	gait.walk(facing, by.length(), delta)


func stand(delta: float) -> void:
	if gait.rest(delta):
		look(facing)


## Off to `spot` in a straight line, and `after` once there.
func go(spot: Vector2, after := Callable(), fast := HURRY) -> void:
	goal = spot
	then = after
	pace = fast


func _process(delta: float) -> void:
	if goal != Vector2.INF:
		if position.distance_to(goal) < 1.5:
			goal = Vector2.INF
			look(facing)
			if then.is_valid():
				then.call()
		else:
			step(position.move_toward(goal, pace * delta), delta)
	if _glow != null:
		var burns := calm * Lights.flicker(GameClock.played(), _phase, true)
		_glow.modulate.a = burns
		_held.skew = (1.0 - calm) * 0.9
		_held.modulate.a = 1.0 if calm > 0.55 or fmod(_phase * 7.0, 1.0) < calm else 0.35
		if _light != null:
			_light.energy = 0.85 * burns


## A word over their head.
func say(words: String, big := false) -> void:
	world.fx.float_text(Standing.addressed(words), global_position + Player.OVER, WORDS, big, self)


func hop() -> void:
	if GameState.settings.reduce_motion:
		return
	var rests := sprite.position.y
	var up := sprite.create_tween().set_loops(2)
	up.tween_property(sprite, "position:y", rests - 5.0, 0.13).set_ease(Tween.EASE_OUT)
	up.tween_property(sprite, "position:y", rests, 0.15).set_ease(Tween.EASE_IN)
