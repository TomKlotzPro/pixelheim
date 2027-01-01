class_name GooseGreen
extends Node2D
## areas: town story night
## The third trial, after dark: a feather lies by the goose's nest. She looks away,
## stretches her neck, looks round; whoever walks while she looks (NightGuard.seen)
## is seen off the green by a very serious goose, and has only to come back.

enum { AWAY, STIRS, STARES, CHASES, HOME }
const CHASE_PX := 86.0
const HOME_PX := 62.0
const CHASE_S := 5.0
const BITES := 13.0
## She has a good run first: one is chased, not caught.
const RUNS_S := 1.5
const LETS_GO := 11.0 * 16
## Somebody who moves slower than this is a tree.
const STILL := 14.0
## White by moonlight: which way she looks is the whole of it, and has to be seen.
const MOONLIT := Color(0.66, 0.74, 0.96)

var world: World
var mood := AWAY
var chases := 0
var _left := 1.5
var _in := 0.0
var _was := Vector2.ZERO
var goose := AnimatedSprite2D.new()
var feather: Sprite2D
## Her nest, seen while she is off it.
var nest: Sprite2D
var _wall: StaticBody2D


func _ready() -> void:
	var frames := SpriteFrames.new()
	for pose: String in ["away", "up", "look", "run", "stand"]:
		frames.add_animation(pose)
		frames.set_animation_speed(pose, 10.0 if pose == "run" else 2.0)
		for i in int(WorldArt.about("tale_den", "goose_" + pose)["frames"]):
			frames.add_frame(pose, WorldArt.texture("tale_den", "goose_" + pose, i))
	goose.sprite_frames = frames
	goose.centered = false
	goose.offset = -WorldArt.foot("tale_den", "goose_away")
	goose.position = MapView.center(NightGuard.NEST) + Vector2(0, 7)
	goose.add_to_group("decor")
	nest = WorldArt.sprite("tale_den", "goose_gone")
	nest.position = goose.position
	nest.add_to_group("decor")
	world.view.ground.add_child(nest)
	world.actors.add_child(goose)
	feather = WorldArt.sprite("tale_den", "feather")
	feather.position = MapView.center(NightGuard.NEST + Vector2i.LEFT) + Vector2(-2, 5)
	feather.add_to_group("decor")
	world.view.ground.add_child(feather)
	for pale: CanvasItem in [goose, nest, feather]:
		pale.material = Lights.unshaded()
		pale.modulate = MOONLIT
	_wall = MapLayer.block(world.view, NightGuard.NEST)
	_was = world.player.position
	_be(AWAY)


func _be(next: int) -> void:
	mood = next as int
	_in = 0.0
	match mood:
		AWAY:
			# She looks at the river: it is east of her, and so is nobody.
			goose.flip_h = false
			goose.play("away")
			_left = randf_range(NightGuard.AWAY_S.x, NightGuard.AWAY_S.y)
		STIRS:
			goose.play("up")
			_left = NightGuard.STIRS_S
			if _far() < NightGuard.MINDS:
				Sound.play("goose", false, 1.5, -14.0)
		STARES:
			_turn(world.player.position.x)
			goose.play("look")
			goose.pause()
			_left = NightGuard.STARES_S
		CHASES:
			chases += 1
			goose.play("run")
			_left = CHASE_S
			Sound.play("goose", true, 1.0, -2.0)
			world.fx.say(Guards.cry("freeze"), goose.position + Vector2(0, -36))
			Guards.cries(world, NightGuard.PIP if chases % 2 else NightGuard.NELL, "run", chases - 1)
			Guards.cheer(world)
		HOME:
			goose.play("run")


## Both her standing pictures look right; she looks at `x`.
func _turn(x: float) -> void:
	goose.flip_h = x < goose.position.x


func _far() -> float:
	return world.player.position.distance_to(goose.position)


func _physics_process(delta: float) -> void:
	var hero := world.player
	var moving := hero.position.distance_to(_was) > STILL * delta
	_was = hero.position
	_left -= delta
	_in += delta
	match mood:
		AWAY, STIRS:
			if _left <= 0.0:
				_be(STIRS if mood == AWAY else STARES)
		STARES:
			if NightGuard.seen(_in, moving, _far()):
				_be(CHASES)
			elif _left <= 0.0:
				_be(AWAY)
		CHASES:
			_run(hero.position, CHASE_PX, delta)
			if _in > RUNS_S and _far() < BITES:
				_bite()
			elif _left <= 0.0 or hero.position.distance_to(_nest()) > LETS_GO:
				Guards.cries(world, NightGuard.NELL, "gave_up")
				_be(HOME)
		HOME:
			_run(_nest(), HOME_PX, delta)
			if goose.position == _nest():
				_be(AWAY)


static func _nest() -> Vector2:
	return MapView.center(NightGuard.NEST) + Vector2(0, 7)


func _run(to: Vector2, pace: float, delta: float) -> void:
	_turn(to.x)
	goose.position = goose.position.move_toward(to, pace * delta)


## Nothing that hurts: a hop, a cloud of feathers, and she has made her point.
func _bite() -> void:
	Sound.play("foe_bite", true, 1.3, -4.0)
	world.fx.dust(world.player.position)
	world.camera_rig.shake(2.0, 0.2)
	if not GameState.settings.reduce_motion:
		var hero := world.player.sprite
		var stood := hero.position.y
		var up := hero.create_tween()
		up.tween_property(hero, "position:y", stood - 9.0, 0.1).set_ease(Tween.EASE_OUT)
		up.tween_property(hero, "position:y", stood, 0.14).set_ease(Tween.EASE_IN)
	_be(HOME)


func at_hand() -> bool:
	return mood in [AWAY, STIRS, STARES] and world.player.position.distance_to(feather.position) < NightGuard.AT_HAND


func prompt_at(_cell: Vector2i) -> Variant:
	return Rect2(feather.position - Vector2(8, 10), Vector2(16, 12)) if at_hand() else null


func interact(_cell: Vector2i) -> bool:
	if not at_hand():
		return false
	feather.hide()
	_turn(world.player.position.x)
	goose.play("look")
	Sound.play("pickup")
	world.player.drawing.reach()
	Guards.cheer(world)
	Guards.cries(world, NightGuard.PIP, "feather")
	Tales.go_on(NightGuard.ID, GameState)
	queue_free()
	return true


func _exit_tree() -> void:
	if is_instance_valid(feather):
		feather.queue_free()


func describe() -> String:
	return "goose:%s chases %d" % [["away", "stirs", "stares", "chases", "home"][mood], chases]


## The harness: up to her as one should, and when `badly` once as one shouldn't.
func played_by(how: String) -> void:
	var hero := world.player
	if at_hand():
		hero.scripted_dir = Vector2.ZERO
		interact(NightGuard.NEST)
		return
	var goes := mood == AWAY or how == "badly" and chases == 0
	var to := feather.position + Vector2(-12, -2)
	if mood == CHASES:
		hero.scripted_dir = Vector2.LEFT
	else:
		hero.scripted_dir = hero.position.direction_to(to) if goes else Vector2.ZERO
