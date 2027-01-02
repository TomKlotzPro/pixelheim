class_name ShearingScreen
extends GestureScreen
## areas: screen trade
## The ewe who won't be shorn, held at last, in the barn's half light. One holds, and the shears go
## along her back by themselves, three times, the fleece turning over as they pass; but it is her
## one watches, not the blades: an ear goes up, she looks, and whoever lets go then is a tree
## again. Whoever goes on hears her opinion. It comes off in one piece, or in as many as she
## gave opinions.

enum { SHEARS, SHOWN }
const ART := "shearing"
const BARN := preload("res://assets/world/shearing_barn.png")
const SHEET := preload("res://assets/world/shearing.png")
const OF := Vector2(427, 240)
const BRAM := Vector2(18, 0)
const HEAP := Vector2(168, 246)
## How far along the picture her wool goes; and of the turned fleece, its middle row and its last.
const WIDE := 351
const LIP := Vector2(14, 32)
## How far down the wool has gone after each time along, from her back (0) to the picture's foot.
const DOWN: Array[float] = [0.0, 0.36, 0.68, 1.16]
const TIMES := 3
## From the tail to her neck, and how quick: a little quicker where she is easy.
const FROM := 6.0
const TO := 284.0
const QUICK := 74.0
## How long she lets one be, how long an ear is up before she looks, how long she looks; and of
## that, how long she bears it. The first time she bears it while Bram says what to do.
const EASY := Vector2(1.2, 2.3)
const WARNS_S := 0.5
const LOOKS_S := 1.0
const BEARS_S := 0.35
const FIRST_S := 1.9
const KICK_S := 0.45
const SHOWN_S := 5.0

var doing := SHEARS
var along := 0
var at := FROM
var kicks := 0
## The harness's hand, that never looks up.
var careless := false
## How long till an ear goes up; and since it did, less than none while it is down.
var _easy := 1.7
var _hears := -1.0
var _kicked := 0.0
var _held := false
## A kick knocks the hand away: it must let go, and take hold again.
var _off := false
var _t := 0.0
var _since := 0.0
var _bears := FIRST_S
var _dice := RandomNumberGenerator.new()
var _scene := Node2D.new()
var _ours := Node2D.new()


func _open() -> void:
	_lay(OF, Rect2(132, 4, 288, 40))
	_dice.seed = 7
	_scene.draw.connect(_draw_her)
	_put_on(_scene)
	_ours.material = ReapingScreen.arms()
	_ours.draw.connect(_draw_shears)
	_put_on(_ours)
	say(_says("tail"), 3.4)


static func _says(which: String) -> String:
	return Text.doc("fields")["says"][which]


func _grade() -> int:
	return Afternoons.MISSED if doing != SHOWN else Afternoons.SUPERB if kicks == 0 else Afternoons.GOOD if kicks <= 2 else Afternoons.POOR


func _keys_now() -> String:
	return "{key:interact}  hold, and let go when she looks      Esc  leave" if doing == SHEARS else ""


## Keys, pad and pointer alike: what is held, and when it's let go.
func _input(event: InputEvent) -> void:
	for action: String in ["interact", "attack"]:
		if event.is_action_pressed(action):
			_held = true
		elif event.is_action_released(action):
			_held = false
			_off = false
	super(event)


func _command(event: InputEvent) -> Callable:
	return close if doing == SHOWN and _since > 1.2 and event.is_action_pressed("interact") else Callable()


func _clicked_on(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click != null and click.button_index == MOUSE_BUTTON_LEFT:
		_held = click.pressed
		_off = _off and click.pressed
		if doing == SHOWN and _since > 1.2 and click.pressed:
			close()


func looks() -> bool:
	return _hears > WARNS_S


func _cuts() -> bool:
	return doing == SHEARS and _held and not _off and _kicked <= 0.0


func _going(delta: float) -> void:
	_t += delta
	_since += delta
	_kicked = maxf(0.0, _kicked - delta)
	_scene.queue_redraw()
	_ours.queue_redraw()
	if doing == SHOWN:
		if _since > SHOWN_S:
			close()
		return
	if bot:
		_held = careless or _hears < WARNS_S * 0.7
		_off = false
	if _hears >= 0.0:
		_hears += delta
		if _cuts() and _hears > WARNS_S + _bears:
			_kick()
		elif _hears > WARNS_S + LOOKS_S and not _cuts():
			_rests()
			Sound.play("animal_sheep", true, 0.62, -14.0)
	elif _cuts():
		_easy -= delta
		if _easy <= 0.0:
			_hears = 0.0
			Sound.play("ui_tick", true, 0.8)
			if _bears == FIRST_S:
				say(_says("breath"), 2.6)
	if _cuts():
		_goes_on(delta)


func _rests() -> void:
	_hears = -1.0
	_bears = BEARS_S
	_easy = _dice.randf_range(EASY.x, EASY.y)


func _goes_on(delta: float) -> void:
	var before := int(at / 13.0)
	at += QUICK * delta
	if int(at / 13.0) != before:
		Sound.play("step_grass", true, 1.7 + 0.12 * (before % 2), -6.0)
	if at < TO:
		return
	at = FROM
	along += 1
	Sound.play("gather", true, 0.8 + 0.08 * along, -2.0)
	if along == TIMES:
		doing = SHOWN
		_since = 0.0
		_hears = -1.0
		Sound.play("animal_sheep", true, 0.8)
		say(_says("shorn"), SHOWN_S)


func _kick() -> void:
	kicks += 1
	_kicked = KICK_S
	_off = true
	_rests()
	at = maxf(FROM, at - 22.0)
	Sound.play("hit_blunt", true, 1.2)
	Sound.play("animal_sheep", true, 1.15)
	say(_says("kicked"), 2.4)


# --- What one sees --------------------------------------------------------------

## Her back, as far as it is wool: shearing.py's ridge().
static func _back(x: float) -> float:
	return 80.0 + 34.0 * pow((x - 150.0) / 180.0, 2.0)


## Where the wool begins in the column `x`, as the blades have left it.
func _down(x: float) -> float:
	var gone := DOWN[along]
	if doing == SHEARS:
		gone = lerpf(gone, DOWN[along + 1], smoothstep(at + 4.0, at - 24.0, x))
	return lerpf(_back(x), 232.0, gone)


func _draw_her() -> void:
	_scene.draw_texture(BARN, Vector2.ZERO)
	piece_on(_scene, ART, "bram", 1 if doing == SHOWN else 2 if _hears >= 0.0 or _kicked > 0.0 else 0, BRAM)
	var her := Vector2.ZERO
	if not still:
		her.y = roundf(sin(_t * 1.7) * 0.8) if _hears < 0.0 else 0.0
		if _kicked > 0.0:
			her.x = roundf(sin(_kicked * 46.0) * 4.0)
	piece_on(_scene, ART, "bare", 0, her)
	for x in WIDE:
		var down := roundf(_down(x))
		var off := down - _back(x)
		if off < 1.0:
			# Her own outline, tufts and all.
			_column("wool", x, 60.0, OF.y - 60.0, 60.0, her)
		elif down < OF.y:
			# What has turned over has slipped a little.
			_column("wool", x, down - off * 0.3, OF.y - down, down, her)
			_column("lip", x, 0.0, LIP.y, down - minf(LIP.x, off), her)
	piece_on(_scene, ART, "ruff", 0, her)
	piece_on(_scene, ART, "head", 3 if doing == SHOWN or _kicked > 0.0 else 2 if looks() else 1 if _hears >= 0.0 else 0, her)
	for i in 0 if still else 16:
		# The dust of it, in what comes between the boards.
		var mote := Vector2(fposmod(i * 97.0 + _t * (4.0 + i % 3), OF.x), 62.0 + fposmod(i * 53.0 + _t * 1.5, 130.0) + sin(_t * 0.7 + i) * 4.0)
		_scene.draw_rect(Rect2(mote.round(), Vector2.ONE), Color(1.0, 0.88, 0.56, 0.45 + 0.35 * sin(_t * 1.3 + i * 2.0)))
	if doing == SHEARS:
		piece_on(_scene, ART, "curl", 0, _points() + Vector2(7, -12))
	else:
		piece_on(_scene, ART, "cloud", 0, HEAP + Vector2(0, roundf(90.0 * pow(1.0 - minf(1.0, _since / 0.5), 2.0))))


func _points() -> Vector2:
	return Vector2(at, minf(lerpf(_back(at), 232.0, DOWN[along + 1]) - 6.0, 218.0)).round()


func _draw_shears() -> void:
	if doing == SHOWN:
		return
	var away := Vector2(-30, 26) * sin(_kicked / KICK_S * PI) if _kicked > 0.0 else Vector2.ZERO
	piece_on(_ours, ART, "shears", [0, 1, 2, 1][int(_t * 12.0) % 4] if _cuts() else 1, (_points() + away).round())


## Of her picture `which`, the column at `x` from the row `from`, `high` rows of it, laid at `y`.
func _column(which: String, x: int, from: float, high: float, y: float, her: Vector2) -> void:
	var sheet: Array = WorldArt.about(ART, which)["at"]
	_scene.draw_texture_rect_region(SHEET, Rect2(Vector2(x, y) + her, Vector2(1, high)), Rect2(sheet[0] + 1.0 + x, sheet[1] + 1.0 + from, 1, high))
