class_name AfternoonLaunch
extends AfternoonPlay
## areas: town story
## Three tax forms, folded: the hero's arm rises and falls, E lets the paper
## go, and the height of the arm is how far it flies. Short, it is filed in the
## fountain; far, Nell catches it.

const FROM := Vector2(33, 27)
const SWING := 1.5
const SHORT := 30.0
const FAR := 260.0

var flown: Array[float] = []
var paper: AnimatedSprite2D
var _since := 0.0
var _flying := false
var _let := 0.0


func _begin() -> void:
	_take()


func _take() -> void:
	paper = beast(["paper"], hero(), 5.0)
	paper.pause()
	_since = 0.0
	_flying = false


## How high the arm is now, 0 to 1.
func arm() -> float:
	return 0.5 - 0.5 * cos(TAU * _since / SWING)


func _tick(delta: float) -> void:
	_since += delta
	_look_after(delta)
	if not _flying:
		world.player.face(Vector2.RIGHT)
		paper.position = hero() + Vector2(9, 1)
		paper.offset.y = -WorldArt.foot("afternoon", "paper").y - 10.0 - arm() * 20.0
		paper.rotation = 0.0
		paper.frame = 1 if arm() > 0.8 else 0


## The view goes with the paper, and comes back for the next.
func _look_after(delta: float) -> void:
	if GameState.settings.reduce_motion:
		return
	var rig := world.camera_rig
	var to := Vector2(minf((paper.position.x - hero().x) * 0.6, 150.0), 0.0) if _flying and is_instance_valid(paper) else Vector2.ZERO
	rig.ahead = rig.ahead.lerp(to, 1.0 - exp(-4.0 * delta))


func _leave() -> void:
	super()
	world.camera_rig.ahead = Vector2.ZERO


func press() -> bool:
	if _flying:
		return true
	_flying = true
	_let = arm()
	var far := lerpf(SHORT, FAR, _let * _let)
	flown.append(_let)
	Sound.play("whiff")
	paper.play("paper")
	if _let > 0.82:
		cheer(0)
	var start := paper.position
	var high := paper.offset.y
	var tween := paper.create_tween()
	tween.tween_method(func(t: float) -> void:
		paper.position = start + Vector2(far * t, sin(t * 9.0) * 4.0)
		paper.offset.y = lerpf(high, -WorldArt.foot("afternoon", "paper").y, t * t) - sin(t * PI) * (26.0 + 34.0 * _let), 0.0, 1.0, 0.7 + 1.3 * _let)
	tween.tween_callback(_lands.bind(start + Vector2(far, 0)))
	return true


func _lands(where: Vector2) -> void:
	paper.pause()
	if absf(where.x - at(40, 0).x) < 34.0:
		# In the fountain: one sees it go.
		Sound.play("fish_cast")
		paper.create_tween().tween_property(paper, "modulate:a", 0.0, 0.5)
		say(Text.t("Filed."), Vector2(where.x, where.y - 54.0))
		cheer(2)
	elif where.x > at(44, 0).x:
		Sound.play("gather")
		cheer(1 if 3 in _said else 3)
	else:
		Sound.play("step_grass")
		say(Text.t("It's still here."), Vector2(where.x, where.y - 30.0))
	if flown.size() < 3:
		get_tree().create_timer(0.9, false).timeout.connect(_take)
		return
	hurrah()
	var good := flown.filter(func(high: float) -> bool: return high > 0.82).size()
	get_tree().create_timer(0.9, false).timeout.connect(end.bind(Afternoons.SUPERB if good == 3 else Afternoons.GOOD if good > 0 else Afternoons.POOR))


func _bot() -> void:
	if not _flying and arm() > 0.96:
		press()
