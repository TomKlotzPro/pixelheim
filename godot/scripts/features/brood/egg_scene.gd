class_name EggScene
extends TourScene
## areas: town story
## The dragon's egg brought to whoever wears the crown (Brood), before their
## castle. A shadow goes over it; Fafnyr comes down, people make room, and he puts it at the
## hero's feet out of his own mouth, looks at them, and goes. Before he is free
## two miners push it up the road instead. Then the hero takes it up out of its
## straw. RevealScreen has it there for its tour, the day of the crowning or
## another one, and the egg is theirs as the tour goes, seen or skipped.

## How long each of its three stops plays, before its words.
const PASSES_S := 2.4
const COMES_S := 5.2
const TAKEN_S := 5.0
## From the hero, on the castle's stair: where the egg is laid, down the carpet;
## where Pip keeps out of the way, by the mayor, and gets too near.
const LAID := Vector2(4, 36)
const PIP := Vector2(-15, 16)
const TOO_NEAR := LAID + Vector2(17, -3)
## Where he stands to put it down, beside the stair, the room his picture takes
## there, and what one looks at meanwhile; where he comes from, and how high.
const HE_STANDS := LAID + Vector2(86, 8)
const HE_FILLS := Rect2(-68, -104, 146, 116)
const LOOKS := Vector2(40, 28)
const FROM := Vector2(250, -40)
const HIGH := 190.0
## The miners' way: up the avenue behind the statues to beside the great
## fountain, where the cart stops, then she alone round it and up the carpet;
## and what one looks at.
const CART := Vector2(-86, 112)
const ROAD := Vector2(-190, 6)
const SHE_COMES: Array[Vector2] = [CART + Vector2(30, 2), Vector2(-32, 96), Vector2(-4, 64), LAID + Vector2(-16, 3)]
const LOOKS_LOW := Vector2(-28, 54)
## His head down over it: a picture of his lying down.
const BOWED := 1
## The egg over the ground, on the cart's straw and in somebody's arms, held
## before them.
const ON_CART := 14.0
const IN_ARMS := 4.0
const HELD := Vector2(11, 1)
const BIG := "pit_big"
const LASS := "pit_lass"
## How far one walks on a picture.
const STRIDE := 4.0
## Its fire goes round as slowly as one asleep breathes, and lights little
## more than whoever holds it.
const FPS := 2.0
const GLOW := 0.3

var by_dragon := false
## What must be over before any of it (the crown on their head).
var after := Callable()
var _egg: Node2D
var _shadow: AnimatedSprite2D
var _dragon: AnimatedSprite2D
var _miners: Array[AnimatedSprite2D] = []
var _cart: Sprite2D
var _pips: Tween


func _init(of: World) -> void:
	super(of, MapView.center(CrownScene.HERO))


func view() -> Vector2:
	return middle + (LOOKS if by_dragon else LOOKS_LOW)


## One of the egg's pictures, `raised` over the ground it is sorted on, its
## fire going round in it and the light it throws.
static func burning(piece: String, raised := 0.0) -> Node2D:
	var stands := Node2D.new()
	var shell := AnimatedSprite2D.new()
	shell.sprite_frames = WorldArt.frames("things", piece, FPS)
	shell.centered = false
	shell.offset = -WorldArt.foot("things", piece)
	shell.position.y = -raised
	stands.add_child(shell)
	shell.play()
	EnemyDrawing.shine_on(shell, WorldArt.frames("things", piece, FPS, true)).centered = false
	stands.add_child(Lights.make(Vector2(0, -8 - raised), 46.0, Lights.EMBER, GLOW, true))
	Relief.dress(stands)
	return stands


# ---- 1. The shouting stops ---------------------------------------------------------

## His shadow over them all, everybody's eyes after it; or everybody turned
## to the road.
func pass_over() -> void:
	_begin()
	_send_pip(PIP)
	if not by_dragon:
		_now.tween_interval(seconds(0.4))
		_now.tween_callback(_look.bind(middle + CART + ROAD))
		return
	_shadow = AnimatedSprite2D.new()
	_shadow.sprite_frames = Figures.frames(Remembers.FREED)
	_shadow.play(Figures.pick(_shadow.sprite_frames, "fly", "left"))
	_shadow.modulate = Color(0, 0, 0, 0.5)
	_shadow.scale = Vector2.ONE * 1.5
	_shadow.z_index = 40
	_stand(_shadow, view())
	Sound.play("distant_roar")
	if GameState.settings.reduce_motion:
		_look(_shadow.position)
		return
	_now.tween_method(func(way: float) -> void:
		_shadow.position = view() + Vector2(lerpf(330, -330, way), lerpf(-70, 40, way))
		_look(_shadow.position), 0.0, 1.0, PASSES_S)


# ---- 2. It comes -------------------------------------------------------------------

func bring() -> void:
	_begin()
	_send_pip(PIP)
	if _shadow != null:
		_shadow.hide()
	if by_dragon:
		_come_down()
	else:
		_push_it_up()


func _come_down() -> void:
	var lands := middle + HE_STANDS
	_dragon = _figure(Remembers.FREED, lands)
	var stood := _dragon.position.y
	_dragon.play(_way_of("fly"))
	_dragon.get_parent().z_index = 50
	Sound.play("dragon_embers")
	_now.tween_method(_fly.bind(lands, stood), 1.0, 0.0, seconds(2.0)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_now.parallel().tween_callback(_make_room).set_delay(seconds(0.9))
	_now.tween_callback(func() -> void:
		_dragon.get_parent().z_index = 0
		_dragon.play(_way_of("idle"))
		Sound.play("rumble")
		_wind(lands)
		_shake())
	_now.tween_interval(seconds(1.0))
	# Down over the carpet, and up again without it.
	_now.tween_callback(func() -> void:
		_dragon.play(_way_of("death"))
		_dragon.pause()
		_dragon.frame = BOWED)
	_now.tween_interval(seconds(0.8))
	_now.tween_callback(_lay)
	_now.tween_interval(seconds(0.7))
	_now.tween_callback(func() -> void: _dragon.play(_way_of("idle")))


## Him `off` the ground he comes to or leaves, 1 far, 0 there.
func _fly(off: float, ground: Vector2, stood: float) -> void:
	_dragon.get_parent().position = ground + FROM * off
	_dragon.position.y = stood - HIGH * off
	var shadow: Sprite2D = _dragon.get_parent().get_child(0)
	shadow.modulate.a = 1.0 - off


func _push_it_up() -> void:
	var stops := middle + CART
	_cart = WorldArt.sprite("things", "cart_straw")
	# Its shafts are behind it, from wherever it comes.
	_cart.scale.x = -1
	_stand(_cart, stops)
	_egg = burning("egg", ON_CART)
	_stand(_egg, stops)
	_miners = [_figure(Figures.villager(BIG), stops), _figure(Figures.villager(LASS), stops)]
	_now.tween_method(func(off: float) -> void:
		var at := stops + ROAD * off
		_cart.position = at
		_egg.position = at + Vector2(2, 1)
		_step(_miners[0], at + Vector2(-30, 0), "right")
		_step(_miners[1], at + Vector2(30, 2), "right")
		_look(at), 1.0, 0.0, seconds(2.8))
	_now.tween_interval(seconds(0.3))
	# She alone carries it from there.
	var way_up := Curve2D.new()
	for at in SHE_COMES:
		way_up.add_point(middle + at)
	_now.tween_callback(func() -> void:
		_egg.queue_free()
		_egg = burning("egg", IN_ARMS)
		_stand(_egg, middle + SHE_COMES[0] + HELD))
	_now.tween_method(func(way: float) -> void:
		var at := way_up.sample_baked(way * way_up.get_baked_length())
		_step(_miners[1], at, "right")
		_egg.position = at + HELD
		_look(at), 0.0, 1.0, seconds(2.0))
	_now.tween_callback(func() -> void:
		_egg.queue_free()
		_lay()
		_miners[1].play("idle_right"))


## It lies there, in its straw.
func _lay() -> void:
	_egg = burning("egg_nest")
	_stand(_egg, middle + LAID)
	Sound.play("step_grass")
	if not GameState.settings.reduce_motion:
		world.fx.dust(_egg.position, true)
	_look(_egg.position)


# ---- 3. It is theirs ---------------------------------------------------------------

## He goes, the mayor's hand to his hat; Pip gets too near; and the hero has
## it.
func take_up() -> void:
	# Hurried on before it was even brought.
	if _egg == null and _dragon == null:
		bring()
	_begin()
	if by_dragon:
		_now.tween_interval(seconds(0.7))
		_now.tween_callback(func() -> void:
			_dragon.play(_way_of("fly"))
			_dragon.get_parent().z_index = 50
			Sound.play("dragon_embers")
			_wind(middle + HE_STANDS)
			_hat())
		_now.tween_method(_fly.bind(middle + HE_STANDS, _dragon.position.y), 0.0, 1.0, seconds(1.7)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		_now.tween_callback(func() -> void: _dragon.get_parent().hide())
	_now.tween_callback(_send_pip.bind(TOO_NEAR))
	_now.tween_interval(seconds(0.7))
	_now.tween_interval(seconds(0.5))
	_now.tween_callback(func() -> void:
		world.player.face(LAID)
		world.player.drawing.hold_out("reach"))
	_now.tween_interval(seconds(0.45))
	_now.tween_callback(func() -> void:
		_egg.queue_free()
		_stand(WorldArt.sprite("things", "egg_straw"), middle + LAID)
		_look(middle)
		world.player.face(Vector2.RIGHT)
		world.player.drawing.hold_out()
		_egg = burning("egg", IN_ARMS)
		_stand(_egg, middle + HELD))


# ---- What they share ---------------------------------------------------------------

func _begin() -> void:
	if after.is_valid():
		after.call()
	super()


## Pip, who came with the crown, off to `there` (from the hero).
func _send_pip(there: Vector2) -> void:
	var pip := _one("kid_pip")
	if pip == null:
		return
	if _pips != null:
		_pips.kill()
	var from := pip.position
	_pips = create_tween()
	_pips.tween_method(func(way: float) -> void: pip.walked(from.lerp(middle + there, way)), 0.0, 1.0, seconds(0.6))
	_pips.tween_callback(func() -> void:
		pip.gait.halt()
		pip.look_to(Vector2i(LAID - there)))


func _stand(thing: Node2D, at: Vector2) -> void:
	thing.position = at
	thing.process_mode = Node.PROCESS_MODE_ALWAYS
	Relief.dress(thing)
	world.actors.add_child(thing)
	_left.append(thing)


## A figure on the ground `at`, its shadow under it.
func _figure(spec: Dictionary, at: Vector2) -> AnimatedSprite2D:
	var body := Node2D.new()
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = Figures.frames(spec)
	sprite.position.y = Figures.lift(spec)
	sprite.material = Npc.rim_material()
	body.add_child(EnemyDrawing.ground_shadow(sprite, 1.0, sprite.position.y))
	body.add_child(sprite)
	var shining := FigureArt.lit(spec)
	if shining != null:
		EnemyDrawing.shine_on(sprite, shining)
	_stand(body, at)
	return sprite


func _way_of(anim: String) -> String:
	return Figures.pick(_dragon.sprite_frames, anim, "left")


func _step(who: AnimatedSprite2D, to: Vector2, dir: String) -> void:
	who.get_parent().position = to
	who.animation = "walk_" + dir
	who.frame = int(absf(to.x) / STRIDE) % who.sprite_frames.get_frame_count(who.animation)


func _look(at: Vector2) -> void:
	super(at)
	world.player.face(at - middle)
	world.player.drawing.play("idle")


## Those who stood where he lands run to the nearest ground there is round him.
func _make_room() -> void:
	var his := Rect2(middle + HE_STANDS + HE_FILLS.position, HE_FILLS.size)
	var ground := OpenGround.new(world.view, his.get_center())
	ground.take(Vector2.ZERO, his)
	ground.take(Vector2.ZERO, CrownScene.CARPET)
	var gone := {}
	# The dog is as long as two people are wide.
	var half := func(one: Npc) -> Vector2: return Vector2(MapView.TILE / 2.0, 0) if one.data.get("id", "") == "town_dog" else Vector2.ZERO
	for one: Npc in _people():
		if his.intersects(one.figure()):
			gone[one] = [one.position, one.position]
		else:
			ground.take(one.position - half.call(one))
			ground.take(one.position + half.call(one))
	for one: Npc in gone:
		var long: Vector2 = half.call(one) * 2.0
		var to := ground.nearest(one.position, long)
		if to != Vector2.INF:
			gone[one][1] = to + long / 2.0
			ground.take(to)
			ground.take(to + long)
	if gone.is_empty():
		return
	var run := create_tween()
	run.tween_method(func(way: float) -> void:
		for one: Npc in gone:
			one.walked(gone[one][0].lerp(gone[one][1], way)), 0.0, 1.0, seconds(0.6))
	run.tween_callback(func() -> void: _look(middle + HE_STANDS))


## The mayor keeps his on.
func _hat() -> void:
	var mayor := _one("mayor")
	if mayor != null and mayor.sprite.sprite_frames.has_animation("task_down"):
		mayor.sprite.play("task_down")
		mayor.sprite.pause()
		mayor.sprite.frame = 2


## What his wings throw about: the dust under him, and the day's confetti up
## again.
func _wind(at: Vector2) -> void:
	if GameState.settings.reduce_motion:
		return
	for i in 9:
		world.fx.dust(at + Vector2(-56 + i * 14, (i % 3) * 6 - 8), true)
	for side: int in [-1, 1]:
		var blown := Stage.confetti_over(Rect2(at + Vector2(side * 40 - 30, -6), Vector2(60, 8)))
		blown.direction = Vector2(side, -0.35)
		blown.spread = 25.0
		blown.initial_velocity_min = 70.0
		blown.initial_velocity_max = 130.0
		blown.process_mode = Node.PROCESS_MODE_ALWAYS
		blown.finished.connect(blown.queue_free)
		world.actors.add_child(blown)


## The ground, as he comes down on it.
func _shake() -> void:
	if GameState.settings.reduce_motion:
		return
	var camera := world.camera_rig.camera
	var shake := create_tween()
	for i in 8:
		shake.tween_property(camera, "offset", Vector2(randf_range(-2, 2), randf_range(-2, 2)) * (1.0 - i / 8.0), 0.04)
	shake.tween_property(camera, "offset", Vector2.ZERO, 0.04)


func _exit_tree() -> void:
	world.camera_rig.camera.offset = Vector2.ZERO
	super()
	Brood.bring(GameState)
