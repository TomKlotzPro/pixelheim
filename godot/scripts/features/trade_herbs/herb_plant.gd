class_name HerbPlant
extends Node2D
## areas: trade field
## One of the ten plants with manners (Herbs), alive where it grows: what it does as
## somebody comes near, and what E does to it (`press`). Nothing says how it wants to be
## picked; looking at it does. `picked` once it is in the satchel.

signal picked(id: String)

const ART := "herbs"
const GROUP := "herb_plants"
## How near somebody has to be for it to mind them, and to have it at hand.
const MINDS := 52.0
const AT_HAND := 27.0
const HOLDS_S := 0.9
const TURNED_S := 0.7
const THINKS_S := 3.4
const BREATH_S := 2.6
const PULLS := 3
## The fern draws itself a quarter at a time, and stays so long before a breath melts it.
const DRAWS_S := 0.5
const STAYS_S := 1.7
const TIDE_S := 4.0
const BARED_S := 1.7
## How far the clover will go from home, how far it hops, and how long one stands still
## before it can't bear it.
const ROAMS := 62.0
const HOP := 17.0
const HOP_S := 0.24
const CURIOUS_S := 1.3
## How long the river keeps hands cold, in seconds.
const COLD_S := 45.0

## Till when the hero's hands are cold, by GameClock.
static var cold_till := -1.0

var row: Dictionary
## Played by itself, for the harness.
var bot := false
var frame := 0
var _hero: Player
## Seconds in what it is doing, and since somebody began to do what it waits for.
var _t := 0.0
var _since := 0.0
var _step := 0
var _held := false
var _gone := false
var _home := Vector2.ZERO
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _hop := -1.0
var _high := 0.0
var _shakes := 0.0
var _dots: Label
var _lamp: PointLight2D
var _still := false


func _ready() -> void:
	add_to_group(GROUP)
	_home = position
	_still = GameState.settings.reduce_motion
	_t = 9.0 if row["manner"] == "asks" else 0.0
	_look()


func _exit_tree() -> void:
	if is_instance_valid(_dots):
		_dots.queue_free()
	if _held and is_instance_valid(_hero):
		_hero.set_physics_process(true)


func cell() -> Vector2i:
	return Vector2i(((position - Vector2(0, 2)) / MapView.TILE).floor()) if row["manner"] == "runs" else Herbs.cell_of(row)


## Whether E means it now.
func at_hand() -> bool:
	if _gone or _held or not visible or _hero == null or _off().length() > AT_HAND:
		return false
	match row["manner"]:
		"away":
			return frame == 1
		"runs":
			return _hop < 0.0 and _since > 0.2
	return true


func box() -> Rect2:
	var size := Vector2(WorldArt.size(ART, row["id"]))
	return Rect2(position - WorldArt.foot(ART, row["id"]) + Vector2(0, 4 - row.get("up", 0)), size - Vector2(0, 4))


## From it to the hero's feet.
func _off() -> Vector2:
	return _hero.position + Vector2(0, 6) - position


func _physics_process(delta: float) -> void:
	if _gone:
		return
	if not is_instance_valid(_hero):
		var world := get_tree().current_scene as World
		if world == null or world.map == null or world.map.id != row["mapId"]:
			return
		_hero = world.player
	_t += delta
	_shakes = maxf(0.0, _shakes - delta)
	visible = Herbs.is_up(row, GameState.world.steps) or row["manner"] == "late"
	if visible:
		_goes(delta)
		if bot and at_hand():
			_play_itself()
		queue_redraw()


func _look() -> void:
	queue_redraw()


# --- Ten manners ------------------------------------------------------------------

func _goes(delta: float) -> void:
	match String(row["manner"]):
		"hold": _goes_hold()
		"away": _goes_away(delta)
		"runs": _goes_runs(delta)
		"asks": _goes_asks()
		"breath": _goes_breath()
		"late": _goes_late(delta)
		"frost": _goes_frost()
		"tide": _goes_tide()
		"cold": _goes_cold()


## The nettle: it bites a hand that lets go.
func _goes_hold() -> void:
	if not _held:
		return
	if not (bot or Input.is_action_pressed("interact") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)):
		_let_go()
		_hero.drawing.spring_from(Vector2(0.8, 1.24))
		Sound.play("unequip", true, 1.5)
		_hero.world.fx.say(Text.t("Ow."), _hero.global_position + Player.OVER)
		_shakes = 0.5
		return
	_shakes = 0.1 if _t < HOLDS_S * 0.75 else 0.0
	if _t > HOLDS_S:
		_pick()


func _let_go() -> void:
	_held = false
	frame = 0
	_hero.set_physics_process(true)


## The one that opens when nobody looks.
func _goes_away(delta: float) -> void:
	var to_it := _hero.facing.dot(-_off().normalized())
	var near := _off().length() < MINDS
	_since = _since + delta if near and to_it < -0.3 else 0.0
	if frame == 0 and _since > TURNED_S:
		frame = 1
		Sound.play("ui_page", true, 1.5, -12.0)
	elif frame == 1 and (to_it > 0.3 or _off().length() > MINDS * 1.5):
		frame = 0
		_shakes = 0.15
		Sound.play("ui_tick", true, 0.7, -8.0)


## The clover: off from whoever comes, back to whoever waits.
func _goes_runs(delta: float) -> void:
	var still := _hero.velocity.length() < 6.0
	_since = _since + delta if still else 0.0
	if _hop >= 0.0:
		_hop += delta
		var far := clampf(_hop / HOP_S, 0.0, 1.0)
		position = _from.lerp(_to, far)
		_high = sin(far * PI) * 7.0
		frame = 1 if far < 1.0 else 0
		if far >= 1.0:
			_hop = -1.0
			_t = 0.0
		return
	var off := _off()
	if not still and off.length() < MINDS and _t > 0.04:
		_hop_to(-off.normalized() * HOP)
	elif still and _since > CURIOUS_S and off.length() > 17.0 and off.length() < 150.0 and _t > 0.4:
		_hop_to(off.limit_length(minf(HOP, off.length() - 13.0)))


## A hop by `way`, or round the side of it when that is too far from home or no ground.
func _hop_to(way: Vector2) -> void:
	for turn: float in [0.0, 0.8, -0.8, 1.6, -1.6, 2.4]:
		var to := position + way.rotated(turn)
		if to.distance_to(_home) < ROAMS and _hero.world.map.is_walkable(Vector2i((to / MapView.TILE).floor())):
			_from = position
			_to = to.round()
			_hop = 0.0
			Sound.play("step_grass", true, 1.5, -6.0)
			return


## The thistle of good family: it is asked, and thinks it over.
func _goes_asks() -> void:
	if _step == 1:
		frame = int(_t * 1.1) % 2 if not _still else 0
		_dots.text = ".".repeat(1 + int(_t * 1.4) % 3)
		if _t > THINKS_S:
			_step = 2
			frame = 2
			_dots.queue_free()
			Sound.play("ui_confirm", true, 0.8, -6.0)
	if _step > 0 and _off().length() > MINDS * 2.0:
		_step = 0
		frame = 0
		if is_instance_valid(_dots):
			_dots.queue_free()


## The grumbling root: it swells as it breathes in, and out it goes, with a word.
func _goes_breath() -> void:
	var was := frame
	frame = _step + (1 if fmod(_t, BREATH_S) < BREATH_S / 2.0 else 0)
	if was > frame and _off().length() < 110.0:
		Sound.play("hum_low", true, 0.6, -8.0)
		_shakes = 0.2


func _breathes_out() -> bool:
	return fmod(_t, BREATH_S) >= BREATH_S / 2.0


## The lily that gets up at eleven.
func _goes_late(delta: float) -> void:
	if not Herbs.is_up(row, GameState.world.steps):
		_since = 0.0
	elif _off().length() < 150.0:
		_since += delta
	var now := 0 if _since < 0.9 else 1 if _since < 1.7 else 2
	if now > frame:
		Sound.play("crystal", true, 0.7 + now * 0.15, -8.0)
	frame = now
	if frame == 2 and _lamp == null:
		_lamp = PointLight2D.new()
		_lamp.texture = Lights.soft()
		_lamp.color = Lights.ICE
		_lamp.energy = 0.55
		_lamp.position = Vector2(0, -10)
		Lights.reach(_lamp, 52.0)
		add_child(_lamp)
	elif frame < 2 and _lamp != null:
		_lamp.queue_free()
		_lamp = null


## The fern on the pane: a quarter at a time, whole, and then their own breath is on it.
func _goes_frost() -> void:
	if _off().length() > MINDS:
		_t = 0.0
		frame = 1
		return
	var whole := DRAWS_S * 3.0
	var at := fmod(_t, whole + STAYS_S + 1.2)
	var drawn := mini(3, int(at / DRAWS_S)) if at < whole + STAYS_S else maxi(0, 3 - int((at - whole - STAYS_S) / 0.25))
	frame = (drawn + 1) % 4


func _is_whole() -> bool:
	var at := fmod(_t, DRAWS_S * 3.0 + STAYS_S + 1.2)
	return at >= DRAWS_S * 3.0 and at < DRAWS_S * 3.0 + STAYS_S


## The samphire: the sea's, but for the time between two waves.
func _goes_tide() -> void:
	var was := frame
	var at := fmod(_t, TIDE_S)
	var wet := TIDE_S - BARED_S
	frame = 1 if at < 0.15 else 0 if at < wet - 0.45 else mini(4, 1 + int((at - wet + 0.45) / 0.15))
	if was == 4 and frame < 4 and _off().length() < 130.0:
		Sound.play("step_sand", true, 0.6, -6.0)


## The moss of the burnt land: no hand but a cold one.
func _goes_cold() -> void:
	frame = int(_t * 5.0) % 3 if not _still else 1


static func hands_cold() -> bool:
	return GameClock.seconds() < cold_till


# --- E ------------------------------------------------------------------------------

func press() -> void:
	var fx := _hero.world.fx
	var over := _hero.global_position + Player.OVER
	match String(row["manner"]):
		"hold":
			_held = true
			_t = 0.0
			frame = 1
			_hero.velocity = Vector2.ZERO
			_hero.set_physics_process(false)
			_hero.drawing.reach()
			return
		"asks" when _step < 2:
			if _step == 0:
				fx.say(Text.t("May I?"), over)
				_dots = fx.over("...", position + Vector2(2, -34))
			else:
				fx.say(Text.t("It had nearly decided."), over)
				_shakes = 0.2
			_step = 1
			_t = 0.0
			return
		"breath":
			if not _breathes_out():
				var says: Array = Text.doc("herbs")["grumbles"]
				fx.say(Text.t(says[_step % says.size()]), position + Vector2(0, -30))
				Sound.play("hum_low", true, 0.9)
				_step = maxi(0, _step - 1)
				_shakes = 0.4
				return
			_step += 1
			_t = BREATH_S / 2.0 - 0.7
			_hero.drawing.reach()
			_hero.drawing.spring_from(Vector2(1.14, 0.86))
			Sound.play("step_dirt", true, 0.8 + _step * 0.12)
			if _step < PULLS:
				return
		"late" when frame < 2:
			_hero.world.messages.flash(Text.t("Fast asleep. It isn't eleven at night.") if not Herbs.is_up(row, GameState.world.steps) else Text.t("It's getting up. Give it a minute."))
			return
		"frost" when not _is_whole():
			_hero.world.messages.flash(Text.t("Half a fern is no use in a book."))
			return
		"tide" when frame < 4:
			fx.say(Text.t("Your sleeve is full of sea."), over)
			_hero.drawing.reach()
			Sound.play("bucket_fill", true, 1.2, -6.0)
			return
		"cold" when not hands_cold():
			_hero.world.messages.flash(Text.t("It shrinks from your hand. Too warm."))
			Sound.play("douse", true, 1.5, -10.0)
			_shakes = 0.5
			GameState.mark_seen(SHRANK)
			return
	_pick()


## Kept once the moss has shrunk from a warm hand: the river's edge is worth an E from then.
const SHRANK := "herb:warm"


## Up, over and into the satchel.
func _pick() -> void:
	_gone = true
	frame = 0 if row["manner"] in ["hold", "breath"] else frame
	z_index = 3
	if is_instance_valid(_dots):
		_dots.queue_free()
	_hero.velocity = Vector2.ZERO
	_hero.set_physics_process(false)
	_hero.face(-_off())
	_hero.drawing.reach()
	Sound.play("gather")
	var from := position
	var fly := create_tween()
	fly.tween_method(func(far: float) -> void:
		position = from.lerp(_hero.position + Vector2(0, 2), far * far)
		_high = sin(far * PI) * 20.0
		modulate.a = clampf((1.0 - far) * 4.0, 0.0, 1.0)
		queue_redraw(), 0.0, 1.0, 0.55)
	fly.tween_callback(func() -> void:
		_hero.set_physics_process(true)
		_held = false
		picked.emit(row["id"])
		queue_free())


# --- Drawn -----------------------------------------------------------------------------

func _draw() -> void:
	var at := Vector2(0, -_high - row.get("up", 0))
	if _shakes > 0.0 and not _still:
		at.x += signf(sin(_shakes * 70.0))
	if not _gone and String(row["manner"]) not in ["late", "frost", "tide"]:
		# Its shade on the ground, for those that stand on some.
		var half := roundf(WorldArt.size(ART, row["id"]).x * 0.3)
		draw_rect(Rect2(-half, -1, half * 2, 2), Color(0.06, 0.03, 0.12, 0.3))
		draw_rect(Rect2(2 - half, 1, half * 2 - 4, 1), Color(0.06, 0.03, 0.12, 0.3))
	match String(row["manner"]):
		"breath" when _gone:
			GestureScreen.piece_on(self, ART, "root_out", 0, at)
			return
		"tide" when not _gone:
			if frame > 0:
				GestureScreen.piece_on(self, ART, row["id"], 0, at)
			if frame < 4:
				GestureScreen.piece_on(self, ART, "wave", frame, at + Vector2(0, 5))
			return
		"breath" when _breathes_out() and _t > 0.0 and fmod(_t, BREATH_S) < BREATH_S * 0.75 and not _still:
			# Its breath, going off to one side.
			var far := (fmod(_t, BREATH_S) - BREATH_S / 2.0) / (BREATH_S * 0.25)
			for i in 3:
				draw_rect(Rect2((Vector2(9 + far * 9.0 + i * 3, -9 - far * 4.0 - i % 2 * 2)).round(), Vector2(3 - i, 2)), Color(0.93, 0.9, 0.84, 0.75 * (1.0 - far)))
	GestureScreen.piece_on(self, ART, row["id"], frame, at)
	if row["manner"] == "late" and frame == 2 and not _gone:
		# What else is up at that hour.
		for i in 3:
			var turn := (_t if not _still else 1.0) * (1.1 + i * 0.3) + i * 2.1
			draw_rect(Rect2((Vector2(cos(turn) * (13 + i * 3), -13 + sin(turn * 1.7) * 7.0)).round(), Vector2(2, 1 if sin(turn * 9.0) > 0.0 else 2)), Color("dff1ff"))


# --- The harness's hand -------------------------------------------------------------------

func _play_itself() -> void:
	match String(row["manner"]):
		"asks" when _step == 1:
			return
		"breath" when not _breathes_out() or fmod(_t, BREATH_S) < BREATH_S * 0.55:
			return
		"late" when frame < 2:
			return
		"frost" when not _is_whole():
			return
		"tide" when frame < 4:
			return
		"cold" when not hands_cold():
			cold_till = GameClock.seconds() + COLD_S
	press()
