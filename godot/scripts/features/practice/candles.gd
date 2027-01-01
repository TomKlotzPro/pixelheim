extends PracticePlay
## areas: town combat
## The mage's exercise: seven candles on their stones, round whoever stands among them. A row
## of them lights up, each with its note, and a breath puts it out; they light it again with
## the staff, or with any spell, in the same order, and the tune grows by one (CandleRow). A
## wrong one goes out with a thread of smoke. All seven alight play it through at the end.

const FAMILY := "practice"
## Where each stands from the middle: one each way the keys go, but for the way in.
const RING: Array[Vector2] = [Vector2(-23, 25), Vector2(-33, 2), Vector2(-25, -19), Vector2(0, -27), Vector2(25, -20), Vector2(33, 3), Vector2(23, 24)]
const NOTES := [1.0, 1.125, 1.25, 1.5, 1.667, 2.0, 2.25]
## Between two lights of a row shown, and the breath before and after it.
const STEP_S := 0.36
const BREATH_S := 0.55
## They have come among them.
const AMONG := 44.0
## How far round from the way they look one may be, and how near, to be aimed at.
const WIDE := PI / 2.6
const FAR := 74.0
## A diagonal let go of one key before the other still counts as the diagonal.
const LET_GO_S := 0.1

enum { COMING, SHOWN, THEIRS, RESTS, DONE }

var tune := CandleRow.new()
var candles: Array[Candle] = []
var ring: Sprite2D
var aimed := -1
var turn := COMING
var _way := Vector2.UP
var _since := 0.0
var _wait := 1.0
var _shown := 0
var _bot_waits := 0.0


func _begin() -> void:
	for i in RING.size():
		var candle := Candle.new(i)
		candle.position = MIDDLE + RING[i]
		world.actors.add_child(candle)
		candle.add_to_group("decor")
		_things.append(candle)
		candles.append(candle)
		candle.rise(i * 0.05)
	ring = WorldArt.sprite(FAMILY, "aimed")
	ring.material = Lights.unshaded()
	ring.visible = false
	world.view.under.add_child(ring)
	super()


func _tick(delta: float) -> void:
	_wait -= delta
	match turn:
		COMING:
			# The first light waits for them to stand there, and for what is said.
			if hero().distance_to(MIDDLE) < AMONG and _wait <= 0.0 and (teacher == null or (teacher.there and _queue.is_empty()) or clock > 4.0):
				_show()
		SHOWN:
			if _wait <= 0.0:
				_show_next()
		THEIRS:
			_aim(delta)
		RESTS:
			if _wait <= 0.0:
				_breathe()
				_show()


func _show() -> void:
	turn = SHOWN
	_shown = 0
	_wait = 0.35
	_mark(-1)


func _show_next() -> void:
	var row_ := tune.row()
	if _shown < row_.size():
		candles[row_[_shown]].light_up(NOTES[row_[_shown]])
		_shown += 1
		_wait = STEP_S if _shown < row_.size() else BREATH_S
		return
	_breathe()
	turn = THEIRS


## All of them out at once, as with one breath.
func _breathe() -> void:
	for candle in candles:
		candle.put_out(false)
	Sound.play("whiff", true, 0.8, -12.0)


## Which one they look at: the nearest to the way last pressed.
func _aim(delta: float) -> void:
	if world.player.attacking:
		return
	var way := world.player.heading()
	_since += delta
	if way == Vector2.ZERO or way.is_equal_approx(_way):
		_since = 0.0
	elif _since > LET_GO_S or way.dot(_way) < 0.5 or way.x * way.y != 0.0:
		_way = way.normalized()
		_since = 0.0
	var best := INF
	var found := -1
	for i in candles.size():
		var to := candles[i].position - hero()
		var off := absf(_way.angle_to(to))
		if off < WIDE and to.length() < FAR and off * 40.0 + to.length() * 0.4 < best:
			best = off * 40.0 + to.length() * 0.4
			found = i
	_mark(found)


func _mark(which: int) -> void:
	aimed = which
	world.player.swing.mark = candles[which] if which >= 0 else null
	ring.visible = which >= 0
	if which >= 0:
		ring.position = candles[which].position


func struck(_finds: Callable) -> void:
	var candle := world.player.swing.mark as Candle
	if turn != THEIRS or candle == null or candle.lit:
		return
	aimed = candles.find(candle)
	if not tune.light(aimed):
		candle.light_up(0.0)
		candle.put_out.bind(true).call_deferred()
		slip()
		return
	candle.light_up(NOTES[aimed])
	if not tune.whole():
		return
	_mark(-1)
	if tune.grow():
		turn = RESTS
		_wait = BREATH_S
	else:
		turn = DONE
		_play_through()


## All seven alight: the whole tune through once more, by itself.
func _play_through() -> void:
	var tween := create_tween()
	tween.tween_interval(0.35)
	for which in tune.order:
		tween.tween_callback(candles[which].leap.bind(NOTES[which]))
		tween.tween_interval(0.15)
	tween.tween_callback(end.bind(tune.grade()))


func _leave() -> void:
	if is_instance_valid(ring):
		ring.queue_free()
	super()


func _bot() -> void:
	if turn == COMING:
		walk_to(MIDDLE, 3.0)
		return
	world.player.scripted_dir = Vector2.ZERO
	_bot_waits -= get_physics_process_delta_time()
	if turn != THEIRS or _bot_waits > 0.0 or not world.player.swing.can_attack():
		return
	# (Badly: whichever comes, one time in two.)
	var goal: int = tune.order[tune.at] if not badly or randf() < 0.5 else randi() % RING.size()
	_way = hero().direction_to(candles[goal].position)
	world.player.face(_way)
	_mark(goal)
	_bot_waits = 0.3
	world.player.swing.attack()


## A candle on its stone.
class Candle extends StaticBody2D:
	var lit := false
	var _flame: AnimatedSprite2D
	var _light: PointLight2D
	var _glow: Sprite2D
	var _wick: Vector2

	func _init(nth: int) -> void:
		var piece := "stone_%d" % nth
		_wick = Vector2(0, WorldArt.about(FAMILY, piece)["wick"])
		var stone := WorldArt.sprite(FAMILY, piece)
		add_child(stone)
		var shape := CollisionShape2D.new()
		var round_ := CircleShape2D.new()
		round_.radius = 5.0
		shape.shape = round_
		shape.position = Vector2(0, -4)
		add_child(shape)
		_glow = Sprite2D.new()
		_glow.texture = Candle.halo()
		_glow.material = Lights.glow()
		_glow.position = _wick + Vector2(0, -5)
		_glow.visible = false
		add_child(_glow)
		_flame = Candle.moving("flame", 9.0)
		_flame.position = _wick
		_flame.material = Lights.unshaded()
		_flame.frame = nth % 4
		_flame.visible = false
		add_child(_flame)
		_light = Lights.make(_wick + Vector2(0, -4), 40.0, Lights.LAMP, Lights.LAMP_ENERGY, true)
		_light.visible = false
		add_child(_light)
		Relief.dress(self)

	static var _halo: ImageTexture

	static func halo() -> ImageTexture:
		if _halo == null:
			_halo = Lights.glow_texture(17, Color(1.0, 0.7, 0.34), 0.34, 5, true)
		return _halo

	static func moving(piece: String, fps: float) -> AnimatedSprite2D:
		var sheet := SpriteFrames.new()
		sheet.set_animation_speed("default", fps)
		for i in int(WorldArt.about(FAMILY, piece)["frames"]):
			sheet.add_frame("default", WorldArt.texture(FAMILY, piece, i))
		var out := AnimatedSprite2D.new()
		out.sprite_frames = sheet
		out.centered = false
		out.offset = -WorldArt.foot(FAMILY, piece)
		out.play()
		return out

	## Out of the grass, one after the other.
	func rise(after: float) -> void:
		modulate.a = 0.0
		var tween := create_tween()
		tween.tween_interval(after)
		tween.tween_property(self, "modulate:a", 1.0, 0.3)

	## Alight, with its `note`; 0.0 for none.
	func light_up(note: float) -> void:
		lit = true
		for part: CanvasItem in [_flame, _light, _glow]:
			part.visible = true
		if note > 0.0:
			Sound.play("crystal", false, note, -9.0)
			_stretch(1.5)
		else:
			Sound.play("lamp_lit", true, 0.8, -12.0)

	func put_out(smokes: bool) -> void:
		if smokes:
			await get_tree().create_timer(0.22, false).timeout
			Sound.play("douse", true, 1.3, -12.0)
		if lit and (smokes or not GameState.settings.reduce_motion):
			_smoke(1.0 if smokes else 0.45)
		lit = false
		for part: CanvasItem in [_flame, _light, _glow]:
			part.visible = false

	## The tune's turn has come to it again.
	func leap(note: float) -> void:
		Sound.play("crystal", false, note, -8.0)
		_stretch(2.0)

	func _stretch(by: float) -> void:
		if GameState.settings.reduce_motion:
			return
		_flame.scale = Vector2(0.8, by)
		_flame.create_tween().tween_property(_flame, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_glow.scale = Vector2.ONE * by
		_glow.create_tween().tween_property(_glow, "scale", Vector2.ONE, 0.35)

	func _smoke(seen: float) -> void:
		var wisp := Candle.moving("smoke", 9.0)
		wisp.sprite_frames.set_animation_loop("default", false)
		wisp.material = Lights.unshaded()
		wisp.position = _wick
		wisp.modulate.a = seen
		add_child(wisp)
		wisp.animation_finished.connect(wisp.queue_free)
