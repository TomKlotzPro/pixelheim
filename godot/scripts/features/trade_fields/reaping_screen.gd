class_name ReapingScreen
extends GestureScreen
## areas: screen trade field
## Bram's wheat at the end of the afternoon. The scythe goes to and fro by itself, at the beat of
## whoever swings it: pressed when it is all the way back, it goes through, a swathe lies down in
## one long line, and a little more shows of what the wheat hid; too early or too late it only
## ruffles the ears, and nothing is lost by it but the time. A hare keeps one swing ahead. A quail
## asks for one tuft: whoever waits leaves it standing. The last swing takes the rest with it, and
## there is the village, in the sun.

enum { REAPS, SHOWN }
const ART := "reaping"
const FIELD := preload("res://assets/world/reaping_field.png")
const WORN := preload("res://shaders/worn.gdshader")
const OF := Vector2(427, 240)
## The rows of the picture where the wheat stands, where it lies down, and where the blade bites.
const FOOT := 171.0
const LAID := 190.0
const BITES := 177.0
## What one swing takes of it, and how many of those the picture is wide.
const STEP := 30.0
const WIDE := 15
const BRAM := Vector2(318, 112)
## The swing itself, how long what it took needs to lie down, the last ones one after another.
const STROKE_S := 0.3
const FALL_S := 0.36
const WAVE_S := 0.11
const POSES := 10
## At the quail's: a press before this is the last swing's still; and how long till one is past.
const GRACE_S := 0.45
const WAITS_S := 3.0
const SHOWN_S := 5.5
## The arms' tones as they are drawn, dark to light: reaping.py's.
const DRAWN: Array[String] = ["571e3f", "8b384d", "c35356", "e17c6a", "f8af8d", "7a3b45", "b0654c", "dc9866", "f6c795", "ffe6c2"]
const CHAFF: Array[Color] = [Color("fff4c2"), Color("fddc88"), Color("eeb957")]

var doing := REAPS
var cut := 0
var lost := 0
var beat := Reaping.BEAT
var tuft := 0
var nest_stands := false
## The harness's hand, in a hurry and not looking: early now and then, and through her roof.
var careless := false
## How far to and fro it is, in beats: 0 all the way back, a half all the way through.
var _phase := 0.5
## Since a swing that bites began, and the pose it began in; less than none between two.
var _stroke := -1.0
var _from := 0.0
var _took := true
## How long one has been before the quail's tuft, less than none anywhere else.
var _waits := -1.0
## What is on its way down: {which swathe: since when, less than none while it waits its turn}.
var _falls := {}
var _shakes := 0.0
var _x := 4.0
var _hare := 0.0
var _flown := -1.0
## {at, way, age}: the larks, and the chaff with its own colour.
var _larks: Array[Dictionary] = []
var _chaff: Array[Dictionary] = []
var _t := 0.0
var _since := 0.0
var _dice := RandomNumberGenerator.new()
var _scene := Node2D.new()
var _ours := Node2D.new()


func _open() -> void:
	_lay(OF, Rect2(66, 8, 296, 40))
	word.add_theme_color_override("font_color", UiStyle.INK)
	word.add_theme_color_override("font_outline_color", Color("fff0bf"))
	_dice.seed = 11
	_hare = _before(cut + 2)
	_scene.draw.connect(_draw_field)
	_put_on(_scene)
	_ours.material = arms()
	_ours.draw.connect(_draw_scythe)
	_put_on(_ours)
	say(_says("pace"), 4.0)


## The arms of whoever plays, in what they wear: for whatever is drawn with reaping.py's arm() and hand().
static func arms() -> ShaderMaterial:
	var shade := ShaderMaterial.new()
	shade.shader = WORN
	shade.set_shader_parameter("drawn", _tones(DRAWN))
	shade.set_shader_parameter("worn", _tones(HeroArt.arm(GameState.upkeep.hero_clad())))
	return shade


## As the screen shows them, whatever canvas they are drawn on (linear.gdshaderinc).
static func _tones(of: Variant) -> PackedVector3Array:
	return PackedVector3Array(Array(of).map(func(tone: Variant) -> Vector3: return Vector3(Color(tone).r, Color(tone).g, Color(tone).b)))


static func _says(which: String) -> String:
	return Text.doc("fields")["says"][which]


func _grade() -> int:
	return Afternoons.MISSED if doing != SHOWN else Reaping.grade(lost, nest_stands)


func _keys_now() -> String:
	if doing == SHOWN:
		return ""
	return "{key:interact}  through her roof      Esc  leave" if _waits >= 0.0 else "{key:interact}  swing, once it is all the way back      Esc  leave"


func _command(event: InputEvent) -> Callable:
	if not (event.is_action_pressed("interact") or event.is_action_pressed("attack")):
		return Callable()
	return swing if doing == REAPS else close if _since > 1.2 else Callable()


func _touched(_at: Vector2) -> void:
	if doing == REAPS:
		swing()
	elif _since > 1.2:
		close()


# --- The swing ------------------------------------------------------------------

func swing() -> void:
	if _stroke >= 0.0 or _shakes > 0.0 or _waits >= 0.0 and _waits < GRACE_S:
		return
	if not Reaping.bites(_phase):
		lost += 1
		_shakes = 0.5
		Sound.play("step_grass", true, 1.25, -2.0)
		_toss(6, 70.0)
		say(_says("tickled"))
		return
	beat = Reaping.beat_after(beat, _phase)
	_from = _pose()
	_stroke = 0.0
	_took = false
	_waits = -1.0
	Sound.play("whiff", true, 0.72)


## How far round it is, 0 all the way back to 1 all the way through.
func _pose() -> float:
	if _stroke >= 0.0:
		return lerpf(_from, 1.0, smoothstep(0.0, 1.0, _stroke / STROKE_S))
	return (1.0 - cos(_phase * TAU)) / 2.0


## The blade is where the wheat stands: what it takes goes over.
func _takes() -> void:
	_took = true
	Sound.play("gather", true, 0.95 + 0.02 * cut, -3.0)
	_toss(16, 110.0)
	if cut == tuft:
		_flown = 0.0
		Sound.play("duck", true, 2.1)
		say(_says("fled"), 3.0)
	_falls[cut] = 0.0
	cut += 1
	if cut % 3 == 0:
		_rise(2 + cut % 2)
	if cut < Reaping.ROW:
		if cut == tuft:
			Sound.play("duck", true, 1.9, -5.0)
			say(_says("quail"), 4.0)
		return
	# The last one has the rest of the field with it, one after another.
	for more in range(Reaping.ROW, WIDE):
		_falls[more] = -WAVE_S * (more - Reaping.ROW + 1)
	cut = WIDE
	doing = SHOWN
	_since = 0.0
	_rise(5)


## She is let be: her tuft stays, and the scythe goes round it.
func _goes_past() -> void:
	_waits = -1.0
	nest_stands = true
	cut += 1
	say(_says("stays"), 2.6)
	Sound.play("duck", true, 1.7, -7.0)


func _going(delta: float) -> void:
	_t += delta
	_since += delta
	_shakes = maxf(0.0, _shakes - delta)
	if _flown >= 0.0:
		_flown += delta
	for which: int in _falls:
		_falls[which] += delta
	_drift(_larks, delta, 0.0)
	_drift(_chaff, delta, 90.0)
	_hare = move_toward(_hare, _before(cut + 2) if cut + 2 < Reaping.ROW else OF.x + 40.0, 190.0 * delta)
	_x = move_toward(_x, minf(cut, Reaping.ROW - 1) * STEP + 4.0, 62.0 * delta)
	_scene.queue_redraw()
	_ours.queue_redraw()
	if doing == SHOWN:
		if _stroke >= 0.0:
			_stroke += delta
		if _since > 0.9 and _since - delta <= 0.9:
			Sound.play("quest_done", false, 1.0, -4.0)
			say(_says("home"), SHOWN_S)
		if _since > SHOWN_S:
			close()
	elif _stroke >= 0.0:
		_stroke += delta
		if not _took and _stroke > STROKE_S * 0.45:
			_takes()
		if _stroke >= STROKE_S and doing == REAPS:
			_stroke = -1.0
			_phase = 0.5
	elif _waits >= 0.0:
		_waits += delta
		if careless and _waits > GRACE_S + 0.1:
			swing()
		elif _waits > WAITS_S:
			_goes_past()
	else:
		_comes_back(delta)


func _comes_back(delta: float) -> void:
	var was := _phase
	_phase += delta / beat
	if _phase >= 1.0:
		_phase -= 1.0
		if cut == tuft:
			_phase = 0.0
			_waits = 0.0
			return
	if was < 0.55 and _phase >= 0.55 and not still:
		Sound.play("step_grass", true, 0.7, -14.0)
	if bot and (_phase < was or careless and lost * 3 < cut and was < 0.75 and _phase >= 0.75):
		swing()


# --- What is in it -----------------------------------------------------------------

func _before(which: int) -> float:
	return which * STEP + 16.0


func _rise(how_many: int) -> void:
	for i in how_many if not still else 0:
		_larks.append({"at": Vector2(minf(cut * STEP + 30.0 + 26.0 * i, 400.0), 92.0), "way": Vector2(_dice.randf_range(14, 40), _dice.randf_range(-34, -22)), "age": -0.16 * i, "life": 7.0})


func _toss(how_many: int, fast: float) -> void:
	for i in how_many if not still else 0:
		_chaff.append({"at": Vector2(cut * STEP + _dice.randf_range(0, 24), _dice.randf_range(88, 150)), "way": Vector2(_dice.randf_range(-fast, fast * 0.2), _dice.randf_range(-40, 10)), "age": 0.0, "life": _dice.randf_range(0.5, 0.9), "tone": CHAFF[i % 3]})


func _drift(things: Array[Dictionary], delta: float, falls: float) -> void:
	for thing in things:
		thing["age"] += delta
		if thing["age"] > 0.0:
			thing["way"].y += falls * delta
			thing["at"] += thing["way"] * delta
	for i in range(things.size() - 1, -1, -1):
		if things[i]["age"] > things[i]["life"]:
			things.remove_at(i)


func _draw_field() -> void:
	_scene.draw_texture(FIELD, Vector2.ZERO)
	for lark in _larks:
		if lark["age"] > 0.0:
			piece_on(_scene, ART, "lark", int(lark["age"] * 9.0) % 2, lark["at"])
	var edge := cut * STEP
	if cut < WIDE:
		_scene.draw_rect(Rect2(edge - 2.0, FOOT, OF.x - edge + 2.0, 8), Color(0.25, 0.1, 0.16, 0.3))
	if nest_stands:
		piece_on(_scene, ART, "tuft", _sways(tuft), Vector2(tuft * STEP + 6.0, FOOT))
	for which in range(cut, WIDE):
		piece_on(_scene, ART, "wheat", which % 4 * 3 + _sways(which), Vector2(which * STEP, FOOT))
	if cut < WIDE:
		piece_on(_scene, ART, "side", _sways(cut), Vector2(edge, FOOT))
	_draw_who_lives_there()
	for which in cut:
		if (which != tuft or not nest_stands) and _falls.get(which, 0.0) >= FALL_S:
			piece_on(_scene, ART, "laid", which % 3, Vector2(which * STEP - 14.0, LAID))
	for which: int in _falls:
		var age: float = _falls[which]
		if age < 0.0:
			piece_on(_scene, ART, "wheat", which % 4 * 3 + 1, Vector2(which * STEP, FOOT))
		elif age < FALL_S:
			var down := age / FALL_S
			piece_on(_scene, ART, "falls", mini(2, int(down * 3.0)), Vector2(which * STEP - 8.0 * down, FOOT + 12.0 * down * down))
	for bit in _chaff:
		_scene.draw_rect(Rect2((bit["at"] as Vector2).round(), Vector2(2, 1)), bit["tone"])
	piece_on(_scene, ART, "bram", 1 if doing == SHOWN and _since > 0.9 else 2 if _shakes > 0.0 or _waits >= 0.0 else 0, BRAM)


## Which way that part of it leans: the wind goes along the row; a swing that missed shakes what it met.
func _sways(which: int) -> int:
	if _shakes > 0.0 and which - cut < 3:
		return int(_shakes * 16.0) % 3
	if still:
		return 1
	var wind := sin(_t * 1.5 - which * 0.62)
	return 0 if wind < -0.45 else 2 if wind > 0.45 else 1


## The hare, a swing ahead of everybody; the quail by her tuft, and out from under it.
func _draw_who_lives_there() -> void:
	var goes := not is_equal_approx(_hare, _before(cut + 2))
	if _hare < OF.x + 20.0:
		piece_on(_scene, FieldsLayer.ART, "hare_run" if goes else "hare_sit", int(_t * 14.0) % 4 if goes else 0, Vector2(_hare, FOOT + 6.0 - absf(sin(_t * 12.0)) * 5.0 * float(goes)))
	var home := Vector2(tuft * STEP + 15.0, FOOT + 5.0)
	if _flown < 0.0:
		piece_on(_scene, FieldsLayer.ART, "quail" if nest_stands else "quail_up", 0, home)
		return
	for i in 6 if _flown < 4.0 else 0:
		var on := maxf(0.0, _flown - 0.14 * i) * 78.0
		piece_on(_scene, FieldsLayer.ART, "quail" if i == 0 else "quail_chick", int(_flown * 12.0 + i) % 2, home + Vector2(on, 9.0))


func _draw_scythe() -> void:
	var gone := maxf(0.0, _since - 0.5) * 190.0 if doing == SHOWN else 0.0
	if gone > 130.0:
		return
	var at := Vector2(_x, BITES + gone)
	piece_on(_ours, ART, "scythe_%d" % roundi(_pose() * POSES), 0, at)
	# All the way back: the sun on the blade says so.
	if doing == REAPS and _stroke < 0.0 and (Reaping.bites(_phase) or _waits >= 0.0):
		var glint := at + Vector2(48, -4)
		for arm: Vector2 in [Vector2.RIGHT, Vector2.DOWN]:
			_ours.draw_rect(Rect2((glint - arm * 4.0).round(), Vector2.ONE + arm * 8.0), Color("fffdf2"))
		_ours.draw_rect(Rect2(glint.round() - Vector2.ONE, Vector2(3, 3)), Color.WHITE)
