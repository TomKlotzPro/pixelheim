class_name ShearingScreen
extends GestureScreen
## areas: screen trade
## The ewe who won't be shorn, held at last: the shears along her side, three times, in one
## line, for as long as one holds. But she listens: when she looks round and stops breathing,
## one lets go, and it passes; whoever goes on is kicked. What comes off her is all in one piece,
## and what is left of her is half, and offended.

enum { SHEARS, SHOWN }
const ART := "shearing"
const MEADOW := preload("res://assets/world/shearing_meadow.png")
const SHEET := preload("res://assets/world/shearing.png")
const OF := Vector2(427, 240)
## Where her picture is laid, her head's foot, and the heap's.
const HER := Vector2(70, 20)
const HEAD := Vector2(322, 78)
const HEAP := Vector2(190, 230)
## The wool's own white, its shade and its line, for where it was cut.
const TUFT: Array[Color] = [Color("fffaf0"), Color("ddd0c6"), Color("2a1b2e")]
## Each time along: from what row of the picture to what row, and where the points go.
const ALONG: Array[Vector3] = [Vector3(20, 88, 72), Vector3(88, 130, 110), Vector3(130, 190, 150)]
const FROM := 88.0
const TO := 318.0
const QUICK := 66.0
## How long she lets one be, how long she looks before it matters, and how long it does.
const EASY := Vector2(1.1, 2.1)
const WARNS_S := 0.45
const MINDS_S := 0.75
const KICK_S := 0.45
const SHOWN_S := 3.2

var doing := SHEARS
var along := 0
var at := FROM
var kicks := 0
## How long till she looks; and since she did, less than none while she doesn't.
var _easy := 1.6
var _looks := -1.0
var _kicked := 0.0
var _held := false
## A kick knocks the hand away: it must be let go, and take hold again.
var _off := false
var _t := 0.0
var _since := 0.0
var _said := false
var _dice := RandomNumberGenerator.new()
var _scene: Node2D
## How far she goes, left and right, where the shears leave an edge: {row: Vector2}.
var _wide := {}


func _open() -> void:
	_lay(OF, Rect2(60, 4, 307, 34))
	_dice.seed = 7
	_scene = Node2D.new()
	_scene.draw.connect(_draw_her)
	_put_on(_scene)
	_scene.queue_redraw()


func _grade() -> int:
	return Afternoons.MISSED if doing != SHOWN else Afternoons.SUPERB if kicks == 0 else Afternoons.GOOD if kicks <= 2 else Afternoons.POOR


func _keys_now() -> String:
	return "{key:interact}  hold, and let go when she looks      Esc  leave" if doing == SHEARS else ""


## Keys, pad and pointer alike: what is held, and when it's let go.
func _input(event: InputEvent) -> void:
	for action: String in ["interact", "attack", "move_right"]:
		if event.is_action_pressed(action):
			_held = true
		elif event.is_action_released(action):
			_held = false
			_off = false
	super(event)


func _command(event: InputEvent) -> Callable:
	return close if doing == SHOWN and _since > 0.8 and event.is_action_pressed("interact") else Callable()


func _clicked_on(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click != null and click.button_index == MOUSE_BUTTON_LEFT:
		_held = click.pressed
		_off = _off and click.pressed


func _going(delta: float) -> void:
	_t += delta
	_since += delta
	_kicked = maxf(0.0, _kicked - delta)
	_scene.queue_redraw()
	if doing == SHOWN:
		if _since > SHOWN_S:
			close()
		return
	if bot:
		_held = _looks < 0.0 or _looks > WARNS_S + MINDS_S
		_off = false
	var cuts := _held and not _off and _kicked <= 0.0
	if _looks >= 0.0:
		_looks += delta
		if _looks > WARNS_S and _looks < WARNS_S + MINDS_S and cuts:
			_kick()
		elif _looks > WARNS_S + MINDS_S:
			_looks = -1.0
			_easy = _dice.randf_range(EASY.x, EASY.y)
			Sound.play("animal_sheep", true, 0.7, -12.0)
	elif cuts:
		_easy -= delta
		if _easy <= 0.0:
			_looks = 0.0
			Sound.play("ui_tick")
			if not _said:
				_said = true
				say(Text.doc("fields")["says"]["breath"])
	if not cuts or _looks >= 0.0 and _looks < WARNS_S + MINDS_S and _looks > WARNS_S:
		return
	var before := int(at / 15.0)
	at += QUICK * delta
	if int(at / 15.0) != before:
		Sound.play("step_grass", true, 1.6 + 0.1 * (before % 2), -5.0)
	if at < TO:
		return
	at = FROM
	along += 1
	Sound.play("gather", true, 0.9 + 0.1 * along)
	if along == ALONG.size():
		_all_off()


func _kick() -> void:
	kicks += 1
	_kicked = KICK_S
	_off = true
	_looks = -1.0
	_easy = _dice.randf_range(EASY.x, EASY.y)
	at = maxf(FROM, at - 18.0)
	Sound.play("hit_blunt", true, 1.2)
	Sound.play("animal_sheep", true, 1.15)
	say(Text.doc("fields")["says"]["kicked"])


func _all_off() -> void:
	doing = SHOWN
	_since = 0.0
	Sound.play("animal_sheep", true, 0.8)
	say(Text.doc("fields")["says"]["shorn"], SHOWN_S)


# --- What one sees --------------------------------------------------------------

func _draw_her() -> void:
	_scene.draw_texture(MEADOW, Vector2.ZERO)
	var off := Vector2(roundf(sin(_kicked * 46.0) * 3.0) if _kicked > 0.0 and not still else 0.0, 0)
	var shiver := Vector2(float(int(_looks * 24.0) % 2), 0) if _looks >= 0.0 and _looks < WARNS_S and not still else Vector2.ZERO
	# Row by row: what the shears have passed is the other picture.
	for i in ALONG.size():
		var rows := ALONG[i]
		var till := 400.0 if i < along or doing == SHOWN else at if i == along else 0.0
		_part("bare", Rect2(0, rows.x - HER.y if i > 0 else 0.0, till - HER.x, rows.y - rows.x), off)
		_part("wool", Rect2(maxf(0.0, till - HER.x), rows.x - HER.y if i > 0 else 0.0, 400.0, rows.y - rows.x), off + shiver)
	_part("bare", Rect2(0, 190 - HER.y, 322, 40), off)
	if doing == SHEARS:
		if along > 0:
			_edge(ALONG[along].x, at, TO)
		if along < ALONG.size() - 1:
			_edge(ALONG[along].y, 0.0, at)
	var done := along + int(at > 200.0) if doing == SHEARS else 4
	if done > 0:
		piece_on(_scene, ART, "heap", clampi(done - 1, 0, 3), HEAP)
	var mood := 3 if doing == SHOWN or _kicked > 0.0 else 2 if _looks >= 0.0 else int(fmod(_t, 0.8) > 0.4)
	piece_on(_scene, ART, "head", mood, HEAD + off)
	if doing == SHOWN:
		return
	var points := Vector2(at, ALONG[along].z) + (Vector2(-26, 22) * sin(_kicked / KICK_S * PI) if _kicked > 0.0 else Vector2.ZERO)
	var cutting := _held and not _off and _kicked <= 0.0
	piece_on(_scene, ART, "roll", clampi(int((at - FROM) / (TO - FROM) * 3.0), 0, 2), Vector2(at + 8, ALONG[along].z))
	piece_on(_scene, ART, "shears", int(_t * 9.0) % 3 if cutting else 0, points.round())


## Where the wool ends along row `y` of the picture, between there and there and no wider than
## she is: curls, never a ruled line.
func _edge(y: float, from: float, to: float) -> void:
	if not _wide.has(y):
		var wool := Ink.pixels(WorldArt.texture(ART, "wool"))
		var there := range(wool.get_width()).filter(func(x: int) -> bool: return wool.get_pixel(x, int(y - HER.y) + 4).a > 0.0)
		_wide[y] = Vector2(there[0], there[-1]) + Vector2(HER.x + 5.0, HER.x - 5.0)
	var curls: Array[Vector3] = []
	var x := (_wide[y] as Vector2).x
	while x < (_wide[y] as Vector2).y:
		var r := 4.0 + curls.size() % 3
		if x > from and x < to:
			curls.append(Vector3(roundf(x), y, r))
		x += r * 1.5
	for shape: Array in [[1.0, TUFT[2]], [0.0, TUFT[0]]]:
		for curl in curls:
			for cut: Vector2 in [Vector2(2, 0), Vector2(1, 1), Vector2(0, 2)]:
				var half := Vector2(curl.z - cut.x + shape[0], curl.z * 0.6 - cut.y + 1.0 + shape[0])
				_scene.draw_rect(Rect2(curl.x - half.x, curl.y - half.y, half.x * 2.0, half.y + 3.0), shape[1])
	for curl in curls:
		_scene.draw_rect(Rect2(curl.x + 1.0, curl.y, curl.z - 2.0, 2), TUFT[1])


## `from` her picture `which`, laid where it is on her.
func _part(which: String, from: Rect2, off: Vector2) -> void:
	var all: Array = WorldArt.about(ART, which)["at"]
	var cut := from.intersection(Rect2(1, 1, float(all[2]) - 2.0, float(all[3]) - 2.0))
	if cut.size.x <= 0.0 or cut.size.y <= 0.0:
		return
	_scene.draw_texture_rect_region(SHEET, Rect2(HER + cut.position + off, cut.size), Rect2(Vector2(all[0], all[1]) + cut.position, cut.size))
