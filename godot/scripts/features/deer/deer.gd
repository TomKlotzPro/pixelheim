class_name Deer
extends Fowl
## areas: travel field night +overworld* +deepwood*
## One of the herd (DeerHerd), its feet on its node's spot as a Fowl's: it
## grazes, lifts its head, takes a few steps, bounds off, lies down. Its shadow
## stays on the ground under a bound. It blocks nothing and no rule knows of it.

## How far the drawn foot goes back in a second of its walk, in pixels.
const STRIDES := {"stag": 15.0, "hind": 14.0, "fawn": 9.5}
## A bound: about how far it carries, how high (pixels), in how many seconds.
const BOUNDS := {"stag": [56.0, 7.0, 0.5], "hind": [52.0, 8.0, 0.46], "fawn": [30.0, 6.0, 0.36]}
## The share of a bound each of its drawings begins at, and between which two it
## is off the ground, where it goes this much faster than on it.
const BEATS := [0.0, 0.13, 0.3, 0.55, 0.76, 0.89]
const ALOFT := Vector2(0.16, 0.8)
const FASTER := 2.4

var kind := ""
## "graze", "idle" (its head up, its ears turning), "look", "stamp", "sleep",
## "walk", "leap" or "gone".
var doing := "graze"
var goal := Vector2.ZERO
## What it does once it is there, and how fast it walks.
var after := "graze"
var pace := 0.0
var _bound := 0.0
var _carries := 0.0
var _shadow: Node2D
var _lies := 0.0


func _init(of_kind: String) -> void:
	super(of_kind)
	kind = of_kind
	_shadow = sprite.get_child(0)
	_shadow.show()
	_lies = _shadow.position.y


## `what` where it stands, turned to `x` if that says a side.
func stand(what: String, x := 0.0) -> void:
	doing = what
	height = 0.0
	sprite.speed_scale = 1.0
	play(what, x)


## Its head up and towards `at`, over its own back if that is behind it.
func look(at: Vector2) -> void:
	var ahead := (at.x > global_position.x) == String(sprite.animation).ends_with("right")
	stand("look" if ahead else "back")
	doing = "look"


func walk(to: Vector2, fast: float, then := "graze") -> void:
	doing = "walk"
	goal = to.round()
	pace = fast
	after = then
	sprite.speed_scale = fast / float(STRIDES[kind])
	play("walk", goal.x - position.x)


func bound(to: Vector2, then := "gone") -> void:
	doing = "leap"
	goal = to.round()
	after = then
	_bound = 0.0
	# So many whole bounds, the last one ending where it goes.
	var far := position.distance_to(goal)
	_carries = far / maxf(roundf(far / float(BOUNDS[kind][0])), 1.0)
	play("leap", goal.x - position.x)
	sprite.pause()
	sprite.frame = 0


func _physics_process(delta: float) -> void:
	if doing == "walk":
		position = position.move_toward(goal, pace * delta)
	elif doing == "leap":
		_leap(delta)
	else:
		return
	if position == goal and (doing == "walk" or _bound == 0.0):
		visible = after != "gone"
		stand(after if visible else "graze")
		doing = after


func _leap(delta: float) -> void:
	var seconds := float(BOUNDS[kind][2])
	var up := inverse_lerp(ALOFT.x, ALOFT.y, _bound)
	var share: float = (FASTER if up > 0.0 and up < 1.0 else 1.0) / lerpf(1.0, FASTER, ALOFT.y - ALOFT.x)
	position = position.move_toward(goal, _carries * share * delta / seconds)
	_bound += delta / seconds
	if _bound >= 1.0 or (_bound > ALOFT.y and position == goal):
		_bound = 0.0
	up = clampf(inverse_lerp(ALOFT.x, ALOFT.y, _bound), 0.0, 1.0)
	height = float(BOUNDS[kind][1]) * 4.0 * up * (1.0 - up)
	_shadow.position.y = _lies + roundf(height)
	sprite.frame = BEATS.rfind_custom(func(from: float) -> bool: return _bound >= from)
