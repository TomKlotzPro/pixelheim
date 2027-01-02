extends PracticePlay
## areas: town combat
## The warrior's exercise: four straw men on pivots, one each way the keys go. One turns its
## painted side and is struck before it turns away; now and then one comes round with its arm
## out, and they roll under it (StrawTurns). Nobody is hurt, and one of them is straw.

const FAMILY := "practice"
const RING: Array[Vector2] = [Vector2(34, 8), Vector2(0, 46), Vector2(-34, 8), Vector2(0, -25)]
## Where a blow finds one, from the middle, and how thick it is there.
const FRONT := 22.0
const THICK := 14.0
const AMONG := 40.0
const TELL_S := 0.6
const SWEEP_S := 0.42

enum { COMING, BETWEEN, ARM, TURNED, DONE }

var turns := StrawTurns.new()
var men: Array[Turner] = []
var turn := COMING
var turned := -1
var arm: Arm
var _next := -1
var _wait := 1.0
var _push := Vector2.ZERO
var _bot_waits := 0.0


func _begin() -> void:
	for i in RING.size():
		var man := Turner.new()
		man.position = MIDDLE + RING[i]
		world.actors.add_child(man)
		man.add_to_group("decor")
		man.modulate.a = 0.0
		man.create_tween().tween_property(man, "modulate:a", 1.0, 0.3).set_delay(i * 0.08)
		_things.append(man)
		men.append(man)
	super()


func _tick(delta: float) -> void:
	_wait -= delta
	if _push.length() > 4.0:
		world.player.move_and_collide(_push * delta)
		_push = _push.lerp(Vector2.ZERO, 9.0 * delta)
	match turn:
		COMING:
			if hero().distance_to(MIDDLE) < AMONG and _wait <= 0.0 and told():
				_go_on()
		BETWEEN:
			if _wait <= 0.0:
				_turn_one()
		ARM:
			if arm.swept(hero()) and not world.player.dodging and not world.player.moves.dodge_iframes:
				_bump()
			if arm.done():
				arm.queue_free()
				arm = null
				turn = BETWEEN
				# Time to walk back from a roll.
				_wait = 0.6
		TURNED:
			if _wait <= 0.0:
				_turn_away()
				_go_on()


func _go_on() -> void:
	_next = turns.next()
	if _next < 0:
		turn = DONE
		for man in men:
			man.bow()
		end.bind(turns.grade()).call_deferred()
		return
	turn = BETWEEN
	_wait = turns.quick(StrawTurns.BETWEEN)
	if turns.arm_comes():
		turn = ARM
		arm = Arm.new(MIDDLE - men[_next].position)
		arm.position = men[_next].position
		world.actors.add_child(arm)
		_things.append(arm)
		Sound.play("tell")


func _turn_one() -> void:
	turn = TURNED
	turned = _next
	_wait = turns.quick(StrawTurns.TURNED)
	men[turned].show_side(true)
	world.player.swing.mark = men[turned]
	Sound.play("door", true, 1.8, -16.0)


func _turn_away() -> void:
	men[turned].show_side(false)
	turned = -1
	world.player.swing.mark = null


func struck(finds: Callable) -> void:
	# A skill goes to the one that is turned; a blade to whoever it reaches.
	var on := world.player.swing.mark if world.player.casting else null
	for i in men.size():
		if on != null and men[i] != on or not finds.call(MIDDLE + RING[i].normalized() * FRONT, THICK):
			continue
		world.fx.skills.impact(men[i], hero())
		if i == turned:
			turns.hits += 1
			Sound.play("hit_blunt", true, 1.1)
			men[i].spin()
			turned = -1
			world.player.swing.mark = null
			_go_on()
			return
		Sound.play("hit_blunt", true, 0.7, -8.0)
		men[i].wobble()
		slip()


func _bump() -> void:
	turns.bumps += 1
	_push = (hero() - arm.position).normalized() * 170.0
	Sound.play("hit_blunt", true, 0.85)
	world.fx.dust(hero())
	if not world.player.attacking:
		world.player.drawing.play("hurt")


func _bot() -> void:
	if turn == COMING:
		# Round the one by the way in.
		walk_to(MIDDLE + Vector2(26, 28) if hero().y > MIDDLE.y + 30.0 else MIDDLE, 3.0)
		return
	_bot_waits -= get_physics_process_delta_time()
	if turn == ARM:
		if arm.clock > TELL_S * 0.9 and not badly and world.player.moves.can_dodge():
			world.player.moves.dodge(Vector2.RIGHT if hero().x < MIDDLE.x else Vector2.LEFT)
		return
	if turned < 0 and hero().distance_to(MIDDLE) > 5.0:
		world.player.scripted_dir = hero().direction_to(MIDDLE)
		return
	world.player.scripted_dir = Vector2.ZERO
	if turned < 0 or _bot_waits > 0.0 or not world.player.swing.can_attack():
		return
	_bot_waits = 0.3 if not badly else 1.1
	world.player.face(RING[turned])
	world.player.swing.attack()


## A sack of straw on its pivot; its painted side shows when it has turned all the way.
class Turner extends StaticBody2D:
	const TURN_FPS := 26.0
	var _sprite: Sprite2D
	var _side := 0.0
	var _goal := 0.0

	func _init() -> void:
		_sprite = WorldArt.sprite(FAMILY, "man")
		_sprite.material = MapLayer.see_through_material()
		add_child(_sprite)
		var shape := CollisionShape2D.new()
		var round_ := CircleShape2D.new()
		round_.radius = 7.0
		shape.shape = round_
		shape.position = Vector2(0, -3)
		add_child(shape)
		collision_layer = 0  # until they are off it (PracticePlay)
		Relief.dress(self)

	func _process(delta: float) -> void:
		if _side != _goal:
			_side = move_toward(_side, _goal, TURN_FPS * delta)
			_sprite.texture = WorldArt.texture(FAMILY, "man", int(_shown()))

	## How far round it stands, 0 its back to 3 its painted side.
	func _shown() -> float:
		return 3.0 - absf(3.0 - fmod(_side, 6.0))

	## Its painted side to them, or its back.
	func show_side(painted: bool) -> void:
		_goal = 3.0 if painted else 0.0
		_side = _shown()

	## Struck on its painted side: round and round, and straw in the air.
	func spin() -> void:
		_side = 3.0
		_goal = 12.0
		wobble()

	func wobble() -> void:
		if GameState.settings.reduce_motion:
			return
		_sprite.rotation = 0.16 * (1.0 if randf() < 0.5 else -1.0)
		_sprite.create_tween().tween_property(_sprite, "rotation", 0.0, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

	func bow() -> void:
		show_side(false)


## The long arm: out to one side while it is told, then round past whoever stands there.
class Arm extends Node2D:
	const LONG := 42.0
	const WIDE := 1.5
	const WOOD: Array[Color] = [Color("1c1228"), Color("967054"), Color("ba966e")]
	var clock := 0.0
	var _towards: float
	var _passed := false
	var _mitt: Sprite2D

	func _init(to_middle: Vector2) -> void:
		_towards = to_middle.angle()
		z_index = 1
		_mitt = WorldArt.sprite(FAMILY, "mitt")
		add_child(_mitt)
		Relief.dress(self, false)

	func _physics_process(delta: float) -> void:
		clock += delta
		_mitt.position = _end()
		queue_redraw()

	func _angle() -> float:
		# Drawn back a little further as it is told.
		if clock < TELL_S:
			return _towards - WIDE - 0.25 * sin(clock / TELL_S * PI / 2.0)
		return lerpf(_towards - WIDE - 0.25, _towards + WIDE, clampf((clock - TELL_S) / SWEEP_S, 0.0, 1.0))

	func _end() -> Vector2:
		return Vector2(0, -16) + Vector2.from_angle(_angle()) * LONG * minf(1.0, clock * 6.0)

	## Whether it goes past `who` this tick, in its reach.
	func swept(who: Vector2) -> bool:
		if _passed or clock < TELL_S or angle_difference(_angle(), (who - position).angle()) > 0.0:
			return false
		_passed = true
		return who.distance_to(position) < LONG + 8.0

	func done() -> bool:
		return clock > TELL_S + SWEEP_S + 0.12

	func _draw() -> void:
		var tip := _end()
		draw_line(Vector2(0, -16), tip, WOOD[0], 5.0)
		draw_line(Vector2(0, -16), tip, WOOD[1], 3.0)
		draw_line(Vector2(0, -17), tip + Vector2(0, -1), WOOD[2], 1.0)
