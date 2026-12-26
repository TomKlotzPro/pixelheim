extends GutTest
## How a blow feels (PIX-583): the hit stop's length by the blow's weight and
## how two stops meet, the shove's share, the camera's rock along a heavy
## blow, and Reduce motion: no stop, no shake, no flash.


var _reduce_motion := false
var _rig: CameraRig


func before_each() -> void:
	_reduce_motion = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = false
	_rig = CameraRig.new()
	_rig.camera = Camera2D.new()
	_rig.add_child(_rig.camera)
	add_child_autofree(_rig)
	# No world to follow a hero in.
	_rig.set_physics_process(false)


func after_each() -> void:
	GameState.settings.reduce_motion = _reduce_motion
	Engine.time_scale = 1.0


## The frames of sixty a stop of `seconds` holds: it ends on the first frame
## past its time (the timer counts whole frames).
func _frames(seconds: float) -> int:
	return ceili(seconds * 60.0)


func test_a_heavier_blow_stops_the_world_longer() -> void:
	assert_eq(_frames(Juice.stop_seconds(false, false)), 3, "a solid hit: three frames")
	assert_eq(_frames(Juice.stop_seconds(true, false)), 4, "a crit: a frame more")
	assert_eq(_frames(Juice.stop_seconds(false, true)), 6, "a kill: six")
	for seconds: float in [Juice.STOP, Juice.CRIT_STOP, Juice.KILL_STOP]:
		assert_gt(absf(seconds * 60.0 - roundf(seconds * 60.0)), 0.2, "%s s stands clear of a frame's edge, where rounding picks its length" % seconds)
	assert_eq(Juice.stop_seconds(true, true), Juice.KILL_STOP, "a crit that kills is a kill")
	assert_eq(Juice.stop_seconds(false, false, true), 0.0, "a blow turned aside is no solid hit")
	assert_eq(Juice.stop_seconds(false, true, true), Juice.KILL_STOP, "though it may still fell")


func test_the_stop_lasts_its_time_and_hands_the_clock_back() -> void:
	_rig.hit_stop(Juice.STOP)
	assert_almost_eq(Engine.time_scale, 0.08, 0.0001, "the world all but held")
	assert_almost_eq(_rig._stop.time_left, Juice.STOP, 0.0001, "for the blow's time, in the machine's: the game's own is the thing stopped")
	await _rig._stop.timeout
	assert_almost_eq(Engine.time_scale, 1.0, 0.0001, "and let go")
	assert_null(_rig._stop)


func test_a_kill_inside_a_hits_stop_gets_its_own() -> void:
	_rig.hit_stop(Juice.STOP)
	_rig.hit_stop(Juice.KILL_STOP)
	assert_almost_eq(_rig._stop.time_left, Juice.KILL_STOP, 0.0001, "the longer takes over")
	_rig.hit_stop(Juice.STOP)
	assert_almost_eq(_rig._stop.time_left, Juice.KILL_STOP, 0.0001, "a shorter never cuts it, nor adds to it")


func test_a_blow_turned_aside_stops_nothing() -> void:
	_rig.hit_stop(Juice.stop_seconds(false, false, true))
	assert_eq(Engine.time_scale, 1.0)
	assert_null(_rig._stop)


func test_the_shove_is_the_blows() -> void:
	assert_eq(Juice.shove(false), 1.0)
	assert_lt(Juice.shove(false, true), 1.0, "turned aside, a nudge")
	assert_lt(Juice.shove(true, true), 1.0, "a crit turned aside too")
	assert_gt(Juice.shove(true), 1.0, "a crit throws it further")
	assert_gt(Juice.FELL, 1.0, "the blow that fells it carries the body further than a blow shoves")
	# PIX-377: 10 px threw a foe out of its own bite.
	assert_lt(EnemyWounds.KNOCK_PUSH * Juice.shove(true) * EnemyWounds.KNOCK_TIME / 2.0, 10.0)


func test_only_a_heavy_blow_is_heavy() -> void:
	assert_false(Juice.heavy(4, 144), "a nip")
	assert_true(Juice.heavy(28, 50), "half the hero's health")
	assert_true(Juice.heavy(15, 100), "from the share itself")


func test_a_heavy_blows_shake_rocks_along_it_and_ends() -> void:
	var total := Juice.HEAVY_SHAKE_S
	var first := CameraRig.shake_offset(Juice.HEAVY_SHAKE, 0.0, total, Vector2.RIGHT)
	assert_eq(first, Vector2(Juice.HEAVY_SHAKE, 0), "thrown the blow's way")
	var back := false
	for i in 13:
		var at := CameraRig.shake_offset(Juice.HEAVY_SHAKE, total * i / 12.0, total, Vector2.RIGHT)
		assert_eq(at.y, 0.0, "never across it")
		assert_eq(at, at.round(), "on whole screen pixels")
		back = back or at.x < 0.0
	assert_true(back, "and back")
	assert_eq(CameraRig.shake_offset(Juice.HEAVY_SHAKE, total, total, Vector2.RIGHT), Vector2.ZERO, "at rest at its end")


func test_the_shake_takes_its_time() -> void:
	_rig.shake(Juice.HEAVY_SHAKE, Juice.HEAVY_SHAKE_S, Vector2.DOWN)
	_rig.apply_shake(0.0)
	assert_eq(_rig.camera.offset, Vector2(0, Juice.HEAVY_SHAKE) / _rig.camera.zoom.x, "its first frame is its whole throw")
	_rig.apply_shake(Juice.HEAVY_SHAKE_S)
	assert_eq(_rig._shake_left, 0.0, "over in its fifth of a second")
	_rig.apply_shake(0.0)
	assert_eq(_rig.camera.offset, Vector2.ZERO, "and the view back where it was")


func test_reduce_motion_no_stop_no_shake_no_flash() -> void:
	GameState.settings.reduce_motion = true
	_rig.hit_stop(Juice.KILL_STOP)
	assert_eq(Engine.time_scale, 1.0, "no hit stop")
	assert_null(_rig._stop)
	_rig.shake(Juice.HEAVY_SHAKE, Juice.HEAVY_SHAKE_S, Vector2.RIGHT)
	_rig.apply_shake(0.0)
	assert_eq(_rig.camera.offset, Vector2.ZERO, "no shake")
	_rig.punch(Vector2.RIGHT)
	assert_eq(_rig._punch, Vector2.ZERO, "no punch")
	var sprite := Sprite2D.new()
	add_child_autofree(sprite)
	sprite.material = Juice.fighter_material()
	(sprite.material as ShaderMaterial).set_shader_parameter("flash", 0.0)
	Juice.flash(sprite)
	assert_eq(float((sprite.material as ShaderMaterial).get_shader_parameter("flash")), 0.0, "no flash")
	GameState.settings.reduce_motion = false
	Juice.flash(sprite)
	assert_eq(float((sprite.material as ShaderMaterial).get_shader_parameter("flash")), 1.0, "white with motion on")
