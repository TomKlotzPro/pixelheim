extends PracticePlay
## areas: town combat
## The ranger's exercise: barrel lids that run along a line between two masts, or tip up from
## behind the hay to either side, and each is shot before it is gone (LidRuns). Now and then
## the hen crosses in front. An arrow goes to whoever is nearest. One waits for the hen.

const FAMILY := "practice"
## From the middle: the two masts and how high their line hangs, and the two bales.
const MASTS := 42.0
const BACK := -30.0
const LINE := 34.0
const HAY: Array[Vector2] = [Vector2(-34, 8), Vector2(35, 8)]
const AMONG := 36.0
## An arrow lands as far as this from the middle of the hen.
const HEN_WALKS := 34.0
const HEN_RUNS := 120.0

enum { COMING, BETWEEN, UP, DONE }

var runs := LidRuns.new()
var turn := COMING
var lid: Lid
var hen: AnimatedSprite2D
var line: Line2D
var _hen_way := 1.0
var _wait := 1.0
var _bot_waits := 0.0


func _begin() -> void:
	for side: float in [-1.0, 1.0]:
		thing("pole", MIDDLE + Vector2(side * MASTS, BACK), FAMILY)
	for at_: Vector2 in HAY:
		thing("hay_bale", MIDDLE + at_, "nature")
	line = Line2D.new()
	line.width = 1.0
	line.default_color = Color("b9935e")
	line.points = [MIDDLE + Vector2(-MASTS, BACK - LINE), MIDDLE + Vector2(0, BACK - LINE + 3.0), MIDDLE + Vector2(MASTS, BACK - LINE)]
	stand(line)
	super()


## What is set out takes a lamp's light as the village does.
func thing(piece: String, where: Vector2, family := FAMILY) -> Node2D:
	var out := super(piece, where, family)
	Relief.dress(out)
	return out


func _tick(delta: float) -> void:
	_wait -= delta
	_hen(delta)
	match turn:
		COMING:
			if hero().distance_to(MIDDLE) < AMONG and _wait <= 0.0 and (teacher == null or (teacher.there and _queue.is_empty()) or clock > 4.0):
				_go_on()
		BETWEEN:
			if _wait <= 0.0:
				_send()
		UP:
			lid.goes(delta)
			if lid.gone():
				_drop()
				_go_on()
	_aim()


func _go_on() -> void:
	if not runs.next():
		turn = DONE
		end.bind(runs.grade()).call_deferred()
		return
	turn = BETWEEN
	_wait = runs.quick(LidRuns.BETWEEN)
	if runs.hen_comes():
		_hen_way = 1.0 if randf() < 0.5 else -1.0
		hen = FarmAnimals.stand("hen_white", "right" if _hen_way > 0.0 else "left")
		hen.position = MIDDLE + Vector2(-_hen_way * 46.0, -13)
		stand(hen)
		Sound.play("animal_hen", true, 1.0, -8.0)


func _send() -> void:
	turn = UP
	lid = Lid.new(runs.where, runs.quick(LidRuns.THERE))
	lid.play = self
	lid.goes(0.0)
	stand(lid)
	Sound.play("door", true, 2.0, -18.0)


func _drop() -> void:
	_forget(lid)
	_go_off(lid)
	lid = null


## Nothing flies to what has gone.
func _forget(what: Node2D) -> void:
	if world.player.swing.mark == what:
		world.player.swing.mark = null


## The hen on her way across, in no hurry unless somebody has just shot at her.
func _hen(delta: float) -> void:
	if not is_instance_valid(hen):
		return
	var runs_: bool = hen.has_meta("shot")
	hen.position.x += _hen_way * (HEN_RUNS if runs_ else HEN_WALKS) * delta
	var gait := "walk_" + ("right" if _hen_way > 0.0 else "left")
	if hen.sprite_frames.has_animation(gait) and hen.animation != gait:
		hen.play(gait)
	hen.speed_scale = 2.5 if runs_ else 1.0
	if absf(hen.position.x - MIDDLE.x) > 48.0 and signf(hen.position.x - MIDDLE.x) == _hen_way:
		_forget(hen)
		_go_off(hen)
		hen = null


## The nearest of them the way they look: the lid that is up, or the hen.
func _aim() -> void:
	var swing := world.player.swing
	if world.player.attacking and not swing.drawn:
		return
	swing.mark = null
	var near := INF
	for what: Node2D in [lid, hen]:
		if what == null or not is_instance_valid(what) or what == lid and turn != UP:
			continue
		var at_ := Vector2(what.position.x, MIDDLE.y + BACK) if what == lid and lid.where == LidRuns.LINE else what.position
		if Reach.lands(hero(), world.player.facing, at_, 9.0, swing.reach()) and hero().distance_to(at_) < near:
			near = hero().distance_to(at_)
			swing.mark = what


func struck(_finds: Callable) -> void:
	var on := world.player.swing.mark
	if on == null:
		slip()
	elif on == hen:
		runs.hens += 1
		hen.set_meta("shot", true)
		Sound.play("animal_hen", true, 1.25)
		world.fx.dust(hen.position)
	elif lid != null:
		runs.hits += 1
		Sound.play("hit_arrow")
		_forget(lid)
		lid.hit()
		lid = null
		_go_on()


func _bot() -> void:
	if turn == COMING:
		walk_to(MIDDLE, 3.0)
		return
	world.player.scripted_dir = Vector2.ZERO
	_bot_waits -= get_physics_process_delta_time()
	if lid == null or _bot_waits > 0.0 or not world.player.swing.can_attack():
		return
	world.player.face(Vector2.UP if lid.where == LidRuns.LINE else HAY[lid.where])
	_aim()
	if world.player.swing.mark == lid or badly:
		_bot_waits = 0.3 if not badly else 1.2
		world.player.swing.attack()


## A barrel's lid: along the line, or up from behind the hay and down again.
class Lid extends Node2D:
	var play: PracticePlay
	var where: int
	var _there: float
	var _age := 0.0
	var _from := 1.0
	var _sprite: Sprite2D

	func _init(at_: int, there: float) -> void:
		where = at_
		_there = there
		_from = 1.0 if randf() < 0.5 else -1.0
		_sprite = WorldArt.sprite(FAMILY, "lid")
		add_child(_sprite)
		Relief.dress(self)

	func goes(delta: float) -> void:
		_age += delta
		var t := clampf(_age / _there, 0.0, 1.0)
		if where == LidRuns.LINE:
			position = MIDDLE + Vector2(lerpf(-_from, _from, t) * (MASTS - 8.0), BACK)
			_sprite.position.y = -LINE + 13.0
		else:
			# Behind its bale till it shows over it.
			position = MIDDLE + HAY[where] + Vector2(0, -1)
			_sprite.position.y = -8.0 - 12.0 * minf(1.0, minf(t, 1.0 - t) * 7.0)

	func gone() -> bool:
		return _age >= _there

	## Round and round on its nail, an arrow in it, and out of the game.
	func hit() -> void:
		var tween := create_tween()
		for i in 7 if not GameState.settings.reduce_motion else 1:
			tween.tween_callback(func() -> void: _sprite.texture = WorldArt.texture(FAMILY, "lid", [1, 2, 1, 0][i % 4]))
			tween.tween_interval(0.05)
		tween.tween_callback(func() -> void: _sprite.texture = WorldArt.texture(FAMILY, "lid", 3))
		tween.tween_interval(0.25)
		tween.tween_property(self, "modulate:a", 0.0, 0.2)
		tween.tween_callback(queue_free)
