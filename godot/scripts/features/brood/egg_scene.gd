class_name EggScene
extends Node2D
## areas: town story
## The dragon's egg brought to whoever wears the crown (Brood). A shadow goes
## over the square; Fafnyr comes down, people make room, and he puts it at the
## hero's feet out of his own mouth, looks at them, and goes. Before he is free
## two miners push it up the road instead. Then the hero takes it up out of its
## straw. RevealScreen has it there for its tour, on the square or on the
## castle's step, and the egg is theirs as the tour goes, seen or skipped.

## How long each of its three stops plays, before its words.
const PASSES_S := 2.4
const COMES_S := 5.2
const TAKEN_S := 5.0
## From the hero: where the egg is laid, where the cart stops, and where the
## camera looks. On the square, down the carpet; on the step, along the street.
const SQUARE := {"laid": Vector2(4, 36), "cart": Vector2(58, 58), "view": Vector2(40, 24)}
const STEP := {"laid": Vector2(24, 7), "cart": Vector2(74, 10), "view": Vector2(60, 0)}
## Where he stands to put it down, from the egg; where he comes from, and how
## high.
const HIS_FEET := Vector2(86, 8)
const FROM := Vector2(250, -40)
const HIGH := 190.0
## The way the cart comes, up off the road.
const ROAD := Vector2(170, 24)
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

var world: World
## Where the hero stands (map pixels).
var hero: Vector2
var by_dragon := false
## What must be over before any of it (the crown on their head).
var after := Callable()
var _place: Dictionary
var _left: Array[Node] = []
var _egg: Node2D
var _shadow: AnimatedSprite2D
var _dragon: AnimatedSprite2D
var _miners: Array[AnimatedSprite2D] = []
var _cart: Sprite2D
## What is playing: finished at once by whoever moves on.
var _now: Tween


func _init(of: World, on_step := false) -> void:
	world = of
	_place = STEP if on_step else SQUARE
	# Beside the door: the smoke of the cabin below goes up before it.
	hero = HouseArt.foot_of(HouseArt.own_rect(world.view)) + Vector2(24, 6) if on_step else MapView.center(CrownScene.HERO)
	process_mode = Node.PROCESS_MODE_ALWAYS


func view() -> Vector2:
	return hero + _place["view"]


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

## His shadow over the square, everybody's eyes after it; or everybody turned
## to the road.
func pass_over() -> void:
	_begin()
	if not by_dragon:
		_now.tween_interval(seconds(0.4))
		_now.tween_callback(_look.bind(_at("cart") + Vector2(120, 0)))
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
	if _shadow != null:
		_shadow.hide()
	if by_dragon:
		_come_down()
	else:
		_push_it_up()


func _come_down() -> void:
	var lands := _at("laid") + HIS_FEET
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
	var stops := _at("cart")
	_cart = WorldArt.sprite("things", "cart_straw")
	_stand(_cart, stops)
	_egg = burning("egg", ON_CART)
	_stand(_egg, stops)
	_miners = [_figure(Figures.villager(BIG), stops), _figure(Figures.villager(LASS), stops)]
	_now.tween_method(func(off: float) -> void:
		var at := stops + ROAD * off
		_cart.position = at
		_egg.position = at + Vector2(-2, 1)
		_step(_miners[0], at + Vector2(30, 0), "left")
		_step(_miners[1], at + Vector2(-30, 2), "left")
		_look(at), 1.0, 0.0, seconds(3.4))
	_now.tween_interval(seconds(0.5))
	# She alone carries it from there.
	var from := stops + Vector2(-30, 2)
	_now.tween_callback(func() -> void:
		_egg.queue_free()
		_egg = burning("egg", IN_ARMS)
		_stand(_egg, from - HELD))
	_now.tween_method(func(way: float) -> void:
		var at := from.lerp(_at("laid") + Vector2(16, 3), way)
		_step(_miners[1], at, "left")
		_egg.position = at + Vector2(-HELD.x, HELD.y)
		_look(at), 0.0, 1.0, seconds(1.0))
	_now.tween_callback(func() -> void:
		_egg.queue_free()
		_lay()
		_miners[1].play("idle_left"))


## It lies there, in its straw.
func _lay() -> void:
	_egg = burning("egg_nest")
	_stand(_egg, _at("laid"))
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
			_wind(_at("laid") + HIS_FEET)
			_hat())
		_now.tween_method(_fly.bind(_at("laid") + HIS_FEET, _dragon.position.y), 0.0, 1.0, seconds(1.7)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		_now.tween_callback(func() -> void: _dragon.get_parent().hide())
	var pip := _one("kid_pip")
	if pip != null:
		var from := pip.position
		_now.tween_method(func(way: float) -> void: _walk(pip, from.lerp(_at("laid") + Vector2(17, -3), way)), 0.0, 1.0, seconds(0.7))
		_now.tween_callback(func() -> void: pip.look_to(Vector2i.LEFT))
	_now.tween_interval(seconds(0.5))
	_now.tween_callback(func() -> void:
		world.player.face(_at("laid") - hero)
		world.player.drawing.hold_out("reach"))
	_now.tween_interval(seconds(0.45))
	_now.tween_callback(func() -> void:
		_egg.queue_free()
		_stand(WorldArt.sprite("things", "egg_straw"), _at("laid"))
		_look(hero)
		world.player.face(Vector2.RIGHT)
		world.player.drawing.hold_out()
		_egg = burning("egg", IN_ARMS)
		_stand(_egg, hero + HELD))


# ---- What they share ---------------------------------------------------------------

## Whatever was playing at its end, and room for what plays now.
func _begin() -> void:
	if after.is_valid():
		after.call()
	if _now != null and _now.is_valid():
		_now.custom_step(60.0)
	_now = create_tween()
	_now.tween_interval(0.0)


## Nothing takes any time with motion reduced.
static func seconds(of: float) -> float:
	return 0.0 if GameState.settings.reduce_motion else of


func _at(what: String) -> Vector2:
	return hero + _place[what]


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


## Everybody there who can turn to look at something.
func _people() -> Array:
	return world.actors.get_children().filter(func(one: Node) -> bool: return one is Npc and RevealScreen.comes(one) and one.position.distance_to(hero) < 140.0)


func _one(id: String) -> Npc:
	var found := _people().filter(func(one: Npc) -> bool: return one.data.get("id", "") == id)
	return found[0] if not found.is_empty() else null


func _look(at: Vector2) -> void:
	for one: Npc in _people():
		one.look_to(Vector2i(at - one.position))
	world.player.face(at - hero)
	world.player.drawing.play("idle")


func _walk(one: Npc, to: Vector2) -> void:
	var way := to - one.position
	if way.length() > 0.1:
		one.sprite.animation = "walk_" + Gait.dir_of(way)
	one.sprite.frame = int(to.distance_to(hero) / STRIDE) % one.sprite.sprite_frames.get_frame_count(one.sprite.animation)
	one.position = to
	one.reset_physics_interpolation()


## Those who stood where he lands are somewhere else, either side of his head.
func _make_room() -> void:
	var gone := {}
	for one: Npc in _people():
		var over := one.position.x - hero.x
		if over > 20.0:
			gone[one] = [one.position, one.position + Vector2(42, -46) if over > 40.0 else Vector2(-2, -34)]
	if gone.is_empty():
		return
	var run := create_tween()
	run.tween_method(func(way: float) -> void:
		for one: Npc in gone:
			_walk(one, gone[one][0].lerp(gone[one][1], way)), 0.0, 1.0, seconds(0.6))
	run.tween_callback(func() -> void: _look(_at("laid") + HIS_FEET))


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
	for thing in _left:
		if is_instance_valid(thing):
			thing.queue_free()
	Brood.bring(GameState)
