class_name CameraRig
extends Node
## areas: travel combat
## The world's camera (Solid Ground, PIX-260: moved out of world.gd as it
## was). It rides the hero where they are drawn this frame, between physics
## ticks, and stands on a whole screen pixel so the world scrolls crisp; it
## takes a punch on a crit or a killing blow (PIX-226); it shakes (PIX-155)
## and holds the world's breath on a blow (hit_stop). It doesn't lean ahead
## of the hero: to get ahead it must outrun them, and the hero slips back on
## screen as they set off (the motion check's back-steps, PIX-135). It frames the world above the dock (PIX-142) and
## keeps an art pixel a whole number of screen pixels at any window size.
## world.gd calls update() each frame, in the order it always did.

var world: World
var camera: Camera2D
## False while something else frames the shot (the harness overview, the
## dawn and reveal tours).
var follows := true
## How many screen pixels an art pixel covers on the 1280x720 canvas: the
## one number for how close the camera stands. 3 shows ~27x15 tiles of
## the 16px world; it was 4 (~20x11, close to the web game's view) until
## Tom found the hero too tall and big on screen (PIX-244). Going back is
## this line: everything that hangs on it (the dock's cover, the view,
## the words over the world, the harness's `--zoom play`) reads it. The
## exact zoom keeps an art pixel a whole number of screen pixels at any
## window size (fit_zoom).
const ZOOM := 3.0
## Stood back for something too great for that view (the castle, going up): 640
## by 360 of the world's pixels, or more.
const FAR := 2.0
## How fast it goes back to the hero from a shot far off, a second, at most at
## first, and how far that is.
const FLIGHT := 1100.0
const FAR_OFF := 640.0
## Before the castle, on the middle of its esplanade (cells), the camera stands
## back too and looks up, both in one move so many seconds long: the towers
## over the hero, and the hero low on the screen, so far over the dock (canvas
## pixels). A step back over the edge isn't leaving yet.
const VISTA := Rect2i(115, 18, 33, 11)
const VISTA_SECONDS := 1.3
const VISTA_LOW := 48.0
const VISTA_EDGE := 24.0
## On the mountain's top it stands back for good, and hardly goes up or down
## after the hero: this share of their way, about the row (world pixels) where
## the sky, the floor and the clouds all stand in the picture.
const SUMMIT_GOES := 0.3
const SUMMIT_ROW := 222.0
## The UI's type drawn over the world (a foe's level and name, a sleeper's
## Z) at this scale: one pixel of the label per screen pixel at play zoom, so
## those words read at the UI's size and stay crisp whatever ZOOM is (a
## quarter, made for 4, drew them in pixels a screen pixel and a half wide
## at 3).
const LABEL_SCALE := 1.0 / ZOOM
## How fast the camera catches up with the hero (per second, eased).
const CAMERA_EASE := 8.0
## A crit or a killing blow punches it (PIX-226); not with reduced motion.
const PUNCH := 3.0
const PUNCH_EASE := 16.0
## How far up the view goes, at most, to keep a towering boss's head in it
## while they fight (_head_room), in world pixels, and how fast.
const LOOK_UP := 30.0
const LOOK_EASE := 2.5
var _look_up := 0.0
## How far back it stands: 0 at the play view, 1 at FAR; and how much of that
## is the castle's, which it looks up at.
var back := 0.0
var _leans := 0.0
## Something small goes on before the castle, or in the air: the view stays down for it.
var close := false
## Whether it stands back for as long as the crown's march is on the road (MarchRoad).
var stands_back := false
## How far from the hero it stands while they fly (Ride): up to where they are
## drawn, and on the way they go.
var ahead := Vector2.ZERO
## Held far back while something too tall for the near view goes on (SmokingIsle).
var stands_off := false
## The top of something tall that is worth looking up at (Blackiron's great
## wheel), INF for none: the view goes up for it too, at most so far, whole
## within SIGHT_NEAR pixels of it and no more past SIGHT_FAR.
var sight := Vector2.INF
const LOOK_HIGH := 46.0
const SIGHT_NEAR := 150.0
const SIGHT_FAR := 270.0
## The hero's position after the last two physics ticks (recorded after the
## hero has moved, see _physics_process), so the camera can stand exactly
## where the hero is drawn this frame.
var _hero_tick_from := Vector2.ZERO
var _hero_tick_to := Vector2.ZERO
## Where the camera eases to stand, before it settles on a whole pixel.
var _camera_at := Vector2.ZERO
var _punch := Vector2.ZERO
## As the last frame stood them (_follow_hero): how many screen pixels the
## hero was drawn from the camera (INF: not yet, or the camera was cut),
## and the screen pixel the hero was drawn on.
var _lag_shown := Vector2.INF
var _hero_px := Vector2.ZERO
## The screen shakes (PIX-155): `strength` pixels at first, easing out over
## `seconds`. Reduce motion keeps it still.
var _shake_left := 0.0
var _shake_total := 0.0
var _shake_strength := 0.0
var _shake_along := Vector2.ZERO
## How many times a shake along a blow rocks there and back.
const SHAKE_ROCKS := 1.5
## A blow lands: the world holds its breath for a few hundredths of a second
## (PIX-155), counted in real time so the stop can end itself.
var _stop: SceneTreeTimer
## What the camera is held in, in world pixels (set_bounds): the map the
## hero stands on, and the maps drawn beside it (One Reach, PIX-269, step
## 5); the bounds as they're held now, eased toward those as they grow or
## shrink (a map beside the hero's drawn, or let go) so the view never
## jumps.
var _bounds := Rect2()
var _held := Rect2()
## How fast the bounds ease to new ones, per second.
const BOUNDS_EASE := 6.0
## The hero has just walked onto this map (walk_over): the bounds close behind
## them at BOUNDS_WALK world pixels a second at most, no faster than they walk,
## so the view goes on following them as if there were no line; and it goes
## after them at `_pace` at most, which picks up by PICK_UP a second.
const BOUNDS_WALK := 90.0
const PICK_UP := 400.0
var _walked := false
var _pace := INF
## How much of the view's foot a talk's window covers (canvas pixels, 0 for none), and the
## feet, in the world, that are to stand so far clear of it (make_room).
const CLEAR := 24.0
var _covered := 0.0
var _feet := 0.0
var _gives: Tween


func _ready() -> void:
	# The hero's ticks are noted after the actors have moved (as the world's
	# own physics step was, before this moved out of it).
	process_physics_priority = 10


## The camera on `player`, fitted to the window, cut to where they stand.
func attach(player: Player) -> void:
	camera = Camera2D.new()
	camera.limit_left = 0
	camera.limit_top = 0
	# The camera follows where the hero is drawn (between physics ticks), not
	# where physics last put them: attached to the hero it would lag the drawn
	# sprite by up to a tick and snap back, a shake that blurs every step.
	camera.top_level = true
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	player.add_child(camera)
	fit_zoom()
	get_tree().root.size_changed.connect(fit_zoom)
	cut()


## Holds the camera inside `rect` (world pixels): at once (`cut`, a map
## entered), or easing out to it or in from it (One Reach, PIX-269: the
## maps beside the hero's drawn or let go) - a camera pressed against an
## edge that opens drifts out over what's beyond rather than jumping.
## It may look past the south edge as far as the dock covers (south_edge).
func set_bounds(rect: Rect2, cut := true) -> void:
	_bounds = rect
	if cut or not _held.has_area():
		_held = rect
		_walked = false
	_hold()
	camera.reset_smoothing()


## The bounds widened to a view of `at`, over the dark round a dungeon's
## floor: the Bone Abbot, at the end of his hall, made his entrance in a
## corner of the picture. They ease back in once the camera is the hero's.
func look_past(at: Vector2) -> void:
	var half := Touch.view_size(world) / 2.0 / camera.zoom.x
	# From where the view stands, not from where its bounds hold it back.
	camera.global_position = view_centre()
	_held = _held.merge(Rect2(at - half, half * 2.0))
	_hold()


## The limits for the bounds as they're held now, and the dock as it stands
## (it is laid out after the first map is entered, and its height in the
## world changes with the zoom).
func _hold() -> void:
	# Not while something else frames the shot (the overview frees it).
	if camera == null or not _held.has_area() or not follows:
		return
	var south := south_edge(_held.end.y, dock_top(), camera.zoom.y)
	if _covered > 0.0:
		south = maxf(south, _feet + _covered / camera.zoom.y)
	var limits := [int(floorf(_held.position.x)), int(floorf(_held.position.y)), int(ceilf(_held.end.x)), int(ceilf(south))]
	if [camera.limit_left, camera.limit_top, camera.limit_right, camera.limit_bottom] != limits:
		camera.limit_left = limits[0]
		camera.limit_top = limits[1]
		camera.limit_right = limits[2]
		camera.limit_bottom = limits[3]


## How far south the camera may look over bounds ending at `bottom` (world
## pixels): past them by what the dock covers, so a map's last rows stand
## above the dock, a road out to the south under the sky (PIX-269: the
## ground goes on under the dock) and a cave's or a room's floor alike
## (PIX-539: held at a cave's edge, the hero walked its south rows under
## the dock and the Next line).
static func south_edge(bottom: float, dock: float, zoom: float) -> float:
	return bottom + (720.0 - dock) / zoom


## The held bounds a frame nearer the wanted ones, each edge easing on its
## own and landing on the wanted one once within half a pixel.
func _ease_bounds(delta: float) -> void:
	if _held == _bounds:
		_walked = false
		return
	var step := 1.0 - exp(-BOUNDS_EASE * delta)
	var most := BOUNDS_WALK * delta if _walked else INF
	var from := [_held.position.x, _held.position.y, _held.end.x, _held.end.y]
	var to := [_bounds.position.x, _bounds.position.y, _bounds.end.x, _bounds.end.y]
	for i in 4:
		from[i] += clampf((to[i] - from[i]) * step, -most, most)
		if absf(from[i] - to[i]) < 0.5:
			from[i] = to[i]
	_held = Rect2(from[0], from[1], from[2] - from[0], from[3] - from[1])


## Whether the bounds have eased to the wanted ones.
func settled() -> bool:
	return _held == _bounds


## The world moved by `by` under the camera (One Reach, PIX-269: the hero
## handed over to the map beside theirs, the world back at its origin):
## everything the camera knows moves with it, so the view doesn't.
func shift(by: Vector2) -> void:
	_hero_tick_from += by
	_hero_tick_to += by
	_camera_at += by
	_bounds.position += by
	_held.position += by
	if camera == null:
		return
	_hero_px += (by * camera.zoom.x * stretch()).round()
	camera.global_position += by
	_hold()


## The hero walked on through the village's gate, the world moved by `by` under
## them (`shift`) and held in `rect` from now on (Arrival._walk_over): the view
## stays where it stood, whatever `rect` holds of it, and goes after them from
## there.
func walk_over(by: Vector2, rect: Rect2) -> void:
	var half := Touch.view_size(world) / 2.0 / camera.zoom.x
	var seen := view_centre() + by
	shift(by)
	_pace = (_hero_tick_to + Vector2(0, frame_lift()) - _camera_at).length() * CAMERA_EASE
	camera.global_position = seen
	_camera_at = seen
	_lag_shown = Vector2.INF
	_bounds = rect
	_held = rect.merge(Rect2(seen - half, half * 2.0))
	_walked = true
	_hold()


func _physics_process(_delta: float) -> void:
	if world.player == null:
		return
	_hero_tick_from = _hero_tick_to
	_hero_tick_to = world.player.position


## The frame's camera: following the hero, then the shake on top.
func update(delta: float) -> void:
	_ease_bounds(delta)
	_hold()
	if follows and camera != null:
		var step := INF if GameState.settings.reduce_motion else delta / VISTA_SECONDS
		_leans = move_toward(_leans, float(before_castle() and not world.player.aloft), step)
		if back != _wanted():
			_stand_back(move_toward(back, _wanted(), step))
	_follow_hero(delta)
	apply_shake(delta)


func before_castle() -> bool:
	var edge := VISTA_EDGE if back > 0.0 else 0.0
	return not close and world.map != null and world.map.id == "town" and Rect2(VISTA.position * MapView.TILE, VISTA.size * MapView.TILE).grow(edge).has_point(world.player.position)


## How far back it should stand: before the castle, over a square where many hold
## one (Muster), and over the land from the air, but with motion reduced.
func _wanted() -> float:
	var many := world.night != null and is_instance_valid(world.night.muster) and world.night.muster.wide()
	var aloft := world.player != null and world.player.aloft and not GameState.settings.reduce_motion
	return float(before_castle() or stands_off or many or (not close and (stands_back or on_summit() or aloft)))


func on_summit() -> bool:
	return world.map != null and world.map.style == MapView.SUMMIT


func _stand_back(by: float) -> void:
	back = by
	camera.zoom = near().lerp(far(), smoothstep(0.0, 1.0, back))


## Somebody talks: the view comes down to them and the hero, the world held as
## it is, and goes up again once they are done.
func come_down() -> void:
	if back <= 0.0 or not follows:
		return
	var down := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	down.tween_method(func(by: float) -> void:
		_stand_back(by)
		_follow_hero(0.0), back, 0.0, 0.0 if GameState.settings.reduce_motion else 0.5)


## A talk's window covers the view from `top` of the canvas down: the view goes down as far
## as it takes for `feet`, a height in the world, to be seen over it, the world held as it
## is, and stays where it stands if they are.
func make_room(top: float, feet: float) -> void:
	var view := Touch.view_size(world).y
	if camera == null or not follows or view / 2.0 + (feet - view_centre().y) * camera.zoom.y + CLEAR <= top:
		return
	_feet = feet
	_give_room(view - top + CLEAR)


## That talk over: the view where it was.
func take_room_back() -> void:
	if _covered > 0.0:
		_give_room(0.0)


func _give_room(covered: float) -> void:
	if _gives != null:
		_gives.kill()
	_gives = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_gives.tween_method(func(by: float) -> void:
		_covered = by
		_hold()
		_follow_hero(0.0), _covered, covered, 0.0 if GameState.settings.reduce_motion else 0.35)


## How much higher the view stands before the castle, its middle at `at` on the
## map without: up to the map's top, the hero clear of the dock.
func _lean(at: float) -> float:
	if on_summit():
		return (at - SUMMIT_ROW) * (1.0 - SUMMIT_GOES) * smoothstep(0.0, 1.0, back)
	var most := ((720.0 + dock_top()) / 2.0 - VISTA_LOW - 360.0) / camera.zoom.y
	return clampf(at - 360.0 / camera.zoom.y, 0.0, most) * smoothstep(0.0, 1.0, minf(back, _leans))


## The hero was placed, not walked: no interpolating from the old spot, and
## the camera cuts there.
func cut() -> void:
	var player: Player = world.player
	player.reset_physics_interpolation()
	_hero_tick_from = player.position
	_hero_tick_to = player.position
	_punch = Vector2.ZERO
	_look_up = 0.0
	_lag_shown = Vector2.INF
	_pace = INF
	if camera != null:
		var wanted := _wanted()
		_leans = float(before_castle() and not player.aloft)
		if back != wanted:
			_stand_back(wanted)
		_camera_at = player.position + Vector2(0, frame_lift()) + ahead
		camera.global_position = _camera_at
		camera.reset_smoothing()


## A picture framed (PhotoScreen): `at` in the middle of the view, on a whole
## pixel of the world, as near to it as keeps `size` of them round it on the
## map. Where it stands.
func frame(at: Vector2, size: Vector2, zoom: Vector2) -> Vector2:
	camera.zoom = zoom
	for side: String in ["limit_left", "limit_top", "limit_right", "limit_bottom"]:
		camera.set(side, -10000000 if side in ["limit_left", "limit_top"] else 10000000)
	camera.global_position = Vector2(
		held(at.x, _held.position.x, _held.end.x, size.x / 2.0),
		held(at.y, _held.position.y, _held.end.y, size.y / 2.0)).round()
	camera.reset_smoothing()
	return camera.global_position


## The camera the hero's again after something else framed the shot: it eases
## back to them from where it stands.
func take_back() -> void:
	follows = true
	_camera_at = camera.global_position
	_lag_shown = Vector2.INF
	# Closer again, if that shot stood back, as it goes home.
	back = clampf(inverse_lerp(near().x, far().x, camera.zoom.x), 0.0, 1.0)
	_leans = back
	if _camera_at.distance_to(world.player.position) > FAR_OFF:
		_pace = FLIGHT


## The camera eases toward where the hero is drawn this frame (between the
## last two ticks, as the physics interpolation draws them) and stands on a
## whole screen pixel, so the world scrolls crisp, all of a piece. It stands
## a whole number of screen pixels (its lag) from the pixel the hero is
## drawn on, so the hero moves on the screen only as the lag grows or
## shrinks: rounded each on its own, the hero and the camera crossed a
## pixel on different frames, and the hero stepped a pixel back and forth
## once the camera had caught up (the motion check's back-steps; at 3
## screen pixels an art pixel, PIX-244, most runs saw two or three). The
## lag changes by no more than the hero moves (lag_step), so the world
## never steps back either.
func _follow_hero(delta: float) -> void:
	if camera == null or not follows:
		return
	var drawn := _hero_tick_from.lerp(_hero_tick_to, Engine.get_physics_interpolation_fraction())
	drawn.y += frame_lift()
	_punch = _punch.lerp(Vector2.ZERO, 1.0 - exp(-PUNCH_EASE * delta))
	var closer := (drawn + ahead - _camera_at) * (1.0 - exp(-CAMERA_EASE * delta))
	if closer.length() <= _pace * delta:
		_pace = INF
	_camera_at += closer.limit_length(_pace * delta)
	_pace += PICK_UP * delta
	var pixels_per_unit := camera.zoom.x * stretch()
	var hero_px := (drawn * pixels_per_unit).round()
	var lag := ((drawn - _camera_at) * pixels_per_unit).round()
	if _lag_shown != Vector2.INF and ahead == Vector2.ZERO:
		var moved := hero_px - _hero_px
		lag = Vector2(lag_step(lag.x, _lag_shown.x, moved.x), lag_step(lag.y, _lag_shown.y, moved.y))
	_lag_shown = lag
	_hero_px = hero_px
	_look_up = lerpf(_look_up, _head_room(), 1.0 - exp(-LOOK_EASE * delta))
	var up := _look_up + (_lean(drawn.y) if back > 0.0 else 0.0)
	if _covered > 0.0:
		var middle := (hero_px - lag).y / pixels_per_unit - up
		up -= maxf(0.0, _feet - middle - (Touch.view_size(world).y / 2.0 - _covered) / camera.zoom.y)
	camera.global_position = (hero_px - lag - Vector2(0, roundf(up * pixels_per_unit)) + (_punch * pixels_per_unit).round()) / pixels_per_unit


## How far the view must go up for the head of the boss on the bar to stand
## under it: the tallest reach past the screen's top from two cells away.
func _head_room() -> float:
	var bar: BossBar = world.hud.boss_bar if world.hud != null else null
	if bar == null or not bar.following() or not is_instance_valid(bar.target):
		if sight == Vector2.INF:
			return 0.0
		var over := world.player.position.y + frame_lift() - 360.0 / camera.zoom.y - sight.y
		return clampf(over, 0.0, LOOK_HIGH) * smoothstep(SIGHT_FAR, SIGHT_NEAR, world.player.position.distance_to(sight))
	var foe := bar.target as Enemy
	var under := world.player.position.y + frame_lift() - (360.0 - bar.plate.get_rect().end.y) / camera.zoom.y
	return clampf(under - (foe.position.y + foe.drawing.crown), 0.0, LOOK_UP)


## The camera's lag behind the hero this frame on one axis, in screen
## pixels: the eased camera's (`wanted`), but while the hero moves `moved`
## pixels it grows by no more than that, so the camera never steps back
## against them (as they set off, the lag can grow by more pixels in a frame
## than they move); standing, the camera only closes in.
static func lag_step(wanted: float, shown: float, moved: float) -> float:
	if moved > 0.0:
		return minf(wanted, shown + moved)
	if moved < 0.0:
		return maxf(wanted, shown + moved)
	return wanted if absf(wanted) <= absf(shown) else shown


## A crit or a killing blow nudges the camera along the blow's `direction`
## for an instant (PIX-226); not with reduced motion.
func punch(direction: Vector2) -> void:
	if GameState.settings.reduce_motion or direction == Vector2.ZERO:
		return
	_punch = direction.normalized() * PUNCH


## `along` a blow's way (PIX-583), it rocks back and forth along it, on whole
## screen pixels and off the dice; without, it rattles every way.
func shake(strength: float, seconds: float, along := Vector2.ZERO) -> void:
	if GameState.settings.reduce_motion or camera == null:
		return
	if strength * seconds < _shake_strength * _shake_left:
		return
	_shake_strength = strength
	_shake_total = seconds
	_shake_left = seconds
	_shake_along = along.normalized()


func apply_shake(delta: float) -> void:
	if camera == null:
		return
	if _shake_left <= 0.0:
		# Only once: writing the offset every frame re-settles the camera.
		if camera.offset != Vector2.ZERO:
			camera.offset = Vector2.ZERO
		return
	# Drawn before it is counted down: its first frame is its whole throw.
	camera.offset = shake_offset(_shake_strength, _shake_total - _shake_left, _shake_total, _shake_along) / camera.zoom.x
	_shake_left = maxf(0.0, _shake_left - delta)


## A directional shake's offset in screen pixels, `since` seconds into its
## `total`: thrown the blow's way at first, rocking back and forth
## SHAKE_ROCKS times as it eases to nothing. Without a way, the rattle.
static func shake_offset(strength: float, since: float, total: float, along: Vector2) -> Vector2:
	var power := strength * maxf(0.0, 1.0 - since / total)
	if along == Vector2.ZERO:
		return Vector2(randf_range(-1, 1), randf_range(-1, 1)) * power
	return (along * power * cos(TAU * SHAKE_ROCKS * since / total)).round()


## The stop's timer goes with the rig (a reload: the title, another slot, a
## language), and the engine's clock is everyone's: handed back as the rig
## leaves (PIX-503: the title and the next world ran at a quarter speed).
func _exit_tree() -> void:
	if _stop != null:
		Engine.time_scale = 1.0
		_stop = null


## A stop inside a stop never stacks: the longer of the two is what is left
## (PIX-583: a kill landing inside a hit's stop got only the hit's).
func hit_stop(seconds: float, scale := 0.08) -> void:
	if seconds <= 0.0 or GameState.settings.reduce_motion:
		return
	if _stop != null:
		if seconds > _stop.time_left:
			_stop.time_left = seconds
			Engine.time_scale = scale
		return
	Engine.time_scale = scale
	_stop = get_tree().create_timer(seconds, true, false, true)
	_stop.timeout.connect(func() -> void:
		Engine.time_scale = 1.0
		_stop = null
	)


## The world the player can see: the screen above the dock, widened by
## `margin` world pixels on every side.
func view_rect(margin := 0.0) -> Rect2:
	if camera == null:
		return Rect2()
	var view := Touch.view_size(world)
	return Rect2(view_centre() - view / 2.0 / camera.zoom.x, Vector2(view.x, view.y - (720.0 - dock_top())) / camera.zoom.x).grow(margin)


## Where the camera stands, held inside the map as its limits hold it.
func view_centre() -> Vector2:
	var half := Touch.view_size(world) / 2.0 / camera.zoom.x
	return Vector2(
		held(camera.global_position.x, camera.limit_left, camera.limit_right, half.x),
		held(camera.global_position.y, camera.limit_top, camera.limit_bottom, half.y))


## Where the camera's middle stands on one axis, `half` the view each way,
## held between the limits `low` and `high` as Camera2D holds it: a map
## smaller than the view stands in the middle of it (every room at ZOOM 3).
static func held(at: float, low: float, high: float, half: float) -> float:
	if high - low < half * 2.0:
		return (low + high) / 2.0
	return clampf(at, low + half, high - half)


func in_view(at: Vector2, margin := 0.0) -> bool:
	return view_rect(margin).has_point(at)


## Where the dock begins on the 1280x720 canvas (the bottom, before it is built).
func dock_top() -> float:
	var dock: HudDock = world.hud.dock if world.hud != null else null
	return dock.top() if dock != null and dock.top() > 0 else 720.0


## How far below the hero the camera stands, so the hero is centred in the
## world above the dock rather than on the whole screen (PIX-142).
func frame_lift() -> float:
	if camera == null:
		return 0.0
	return roundf((720.0 - dock_top()) / 2.0 / camera.zoom.y)


## Screen pixels per pixel of the 1280x720 canvas (the window's stretch).
func stretch() -> float:
	return get_tree().root.get_final_transform().get_scale().x


## The zoom nearest ZOOM at which an art pixel covers a whole number of
## screen pixels: no uneven 4-and-5-pixel columns shimmering as the world
## scrolls.
func fit_zoom() -> void:
	if camera == null or not follows:
		return
	_stand_back(back)
	# The lag shown was counted in the old size's pixels.
	_lag_shown = Vector2.INF


func near(closer := 1.0) -> Vector2:
	var scale := stretch()
	# A phone's small screen still gets art pixels two screen pixels big
	# (PIX-162): a hero you can see.
	var least := 2.0 if Touch.enabled() else 1.0
	return Vector2.ONE * maxf(least, roundf(ZOOM * closer * scale)) / scale


## Stood back (FAR), an art pixel a whole number of screen pixels there too.
func far() -> Vector2:
	return Vector2.ONE * maxf(1.0, floorf(FAR * stretch())) / stretch()


## How much bigger the words over the world are written from where the view
## stands, to be on the screen what they are at the play view: crushed by a
## third, letters run together.
func grown() -> float:
	return near().x / camera.zoom.x
