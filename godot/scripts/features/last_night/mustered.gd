class_name Mustered
extends Node2D
## areas: story night combat town
## One of those the hero brought together, on the square tonight (Muster): they walk
## to their place by the banner, do with their hands what the order asks, and sit
## down when it is over. Nothing strikes them, and the hero walks by them.

const PACE := 92.0
const HURRY := 150.0
const WORDS := Color(1.0, 0.94, 0.8)
## Seated: their legs folded away, as the companion's (Companion).
const SEAT := 7

var world: World
var sheet := ""
## Their place, and the way they look there.
var home := Vector2.ZERO
var looks := "down"
var sprite: AnimatedSprite2D
var gait: Gait
var facing := "down"
var seated := false
var _way: Array[Vector2] = []
var _pace := PACE
var _then := Callable()
var _busy := 0.0


func _ready() -> void:
	var art := Figures.villager(Faces.drawn_as(sheet))
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = Figures.frames(art)
	sprite.position = Vector2(0, Figures.lift(art))
	sprite.material = Juice.fighter_material()
	add_child(EnemyDrawing.ground_shadow(sprite, 1.0, sprite.position.y))
	add_child(NightShadowsLayer.occluder_of(NightShadows.FEET, NightShadows.FOLK))
	add_child(sprite)
	gait = Gait.new(sprite, art, 1.0)
	stand_at(home)


## There at once.
func stand_at(spot: Vector2) -> void:
	_way.clear()
	position = spot
	reset_physics_interpolation()
	_stand()


## Along `way`, and `then` once at its end.
func go(way: Array[Vector2], pace := PACE, then := Callable()) -> void:
	_way = way.duplicate()
	_pace = pace
	_then = then
	_busy = 0.0


func go_home() -> void:
	go([home] as Array[Vector2])


func _physics_process(delta: float) -> void:
	if _busy > 0.0:
		_busy -= delta
		if _busy <= 0.0:
			_stand()
	if _way.is_empty():
		if gait.rest(delta):
			_stand()
		return
	var to := _way[0] - position
	var step := _pace * delta
	if to.length() > step:
		position += to.normalized() * step
		facing = Gait.dir_of(to)
		gait.walk(facing, step, delta)
		return
	position = _way.pop_front()
	if _way.is_empty() and _then.is_valid():
		_then.call()


func _stand() -> void:
	facing = looks
	play("idle")


func play(anim: String) -> void:
	gait.halt()
	sprite.play(Figures.pick(sprite.sprite_frames, anim, facing))


## Their hands on it, turned to `at`, for so long.
func work(at: Vector2, seconds: float) -> void:
	facing = Gait.dir_of(at - position)
	play("give")
	_busy = seconds


func say(words: String) -> void:
	world.fx.say(words, global_position + Player.OVER)


## Down on the stones, all at once: it has been a long night.
func sit() -> void:
	_way.clear()
	_busy = 0.0
	seated = true
	facing = "down"
	play("idle")
	var coat := sprite.material as ShaderMaterial
	coat.set_shader_parameter("wade", float(SEAT))
	coat.set_shader_parameter("wade_lip", Companion.LEGS)
	coat.set_shader_parameter("wade_foot", Wading.foot(sprite))


## Off their feet for a moment: he has shaken them loose.
func stagger(from: Vector2) -> void:
	if GameState.settings.reduce_motion:
		return
	var rest := sprite.position
	var hop := sprite.create_tween()
	hop.tween_property(sprite, "position", rest + from.direction_to(position) * 5.0 + Vector2(0, -3), 0.1).set_ease(Tween.EASE_OUT)
	hop.tween_property(sprite, "position", rest, 0.35).set_ease(Tween.EASE_IN)
