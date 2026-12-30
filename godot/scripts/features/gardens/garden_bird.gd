class_name GardenBird
extends Node2D
## areas: town night +town-age*
## A sparrow that comes down on the rim of the gardens' basin, drinks, and is
## off again: at once when the hero comes near, but not from one who sits still
## on the bench. By day, in fair weather (`awake`).

## The rim it drinks from, and how near the hero may walk.
const RIM := Vector2(853, 480)
const SHY := 44.0
## Seconds between two visits, how long one lasts, and how long it is seen
## coming and going.
const GONE := Vector2(8.0, 22.0)
const DRINKS := Vector2(7.0, 14.0)
const FLIGHT := 1.2
const SPEED := 110.0

var awake := true
var here := false
var _left := 3.0
var _flown := FLIGHT
var _way := Vector2.ZERO
var _bird: AnimatedSprite2D
var _dice := RandomNumberGenerator.new()


func _init() -> void:
	name = "garden_bird"
	position = RIM
	_dice.seed = hash(RIM)
	_bird = FarmAnimals.stand("sparrow", "right")
	_bird.hide()
	add_child(_bird)


func _process(delta: float) -> void:
	_left -= delta
	if here:
		_bird.position = _bird.position.move_toward(Vector2.ZERO, SPEED * delta)
		if _bird.position == Vector2.ZERO and String(_bird.animation).begins_with("fly"):
			_perch()
		if _left <= 0.0 or not awake or _scared():
			_fly_off()
		return
	_flown += delta
	_bird.position += _way * SPEED * delta
	_bird.visible = _flown < FLIGHT
	if _left <= 0.0 and awake and not _scared():
		_come()


## Whether somebody walks too near.
func _scared() -> bool:
	var world := get_tree().current_scene as World
	return world != null and world.player != null and world.player.global_position.distance_to(global_position) < SHY and ThroneSeat.taken(world) == null


func _come() -> void:
	here = true
	_left = _dice.randf_range(DRINKS.x, DRINKS.y)
	var side := -1.0 if _dice.randf() < 0.5 else 1.0
	_bird.position = Vector2(side, -0.8) * SPEED * FLIGHT
	_bird.play("fly_left" if side > 0.0 else "fly_right")
	_bird.z_index = 50
	(_bird.get_child(0) as Node2D).hide()
	_bird.show()


func _perch() -> void:
	_bird.play("idle_right")
	_bird.z_index = 1


func _fly_off() -> void:
	here = false
	_flown = 0.0
	_left = _dice.randf_range(GONE.x, GONE.y)
	_way = Vector2(-1.0 if _dice.randf() < 0.5 else 1.0, -0.8)
	_bird.play("fly_right" if _way.x > 0.0 else "fly_left")
	_bird.z_index = 50
