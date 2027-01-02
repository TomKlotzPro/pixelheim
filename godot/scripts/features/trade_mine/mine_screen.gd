class_name MineScreen
extends GestureScreen
## areas: screen trade dungeon
## A face of rock seen from close by (Mining): the small hammer asks it, ledge by ledge, and it
## answers, a thud and dust, a longer ring and a pebble that rolls, or a bell and a light that runs
## along the crack; then the wedges go in, each by a blow lifted as many clicks as it has rings,
## and what is under the crack leans out and comes away. Now and then the roof has a word to say.
## The rock is drawn by the lamp that goes with the hand (rock.gdshader, tools/hand/mine_faces.py),
## the rest is mine_things.py's. Left with Esc, nothing of it is kept.

const ART := "mine_things"
const SHADER := preload("res://shaders/rock.gdshader")
const SIZE := Vector2i(427, 240)
## As mine_faces.py has them, in order.
const ROCKS: Array[String] = ["blackiron", "old_steel", "ember", "ice", "sea", "black_seam"]
const HIM := Vector2(-10, 112)
## Garrick: at the rock, at you, at the roof, a wince, pleased.
enum { ROCKWARDS, CALM, ROOF, WINCE, PLEASED }
enum { LISTENING, STRIKING, LEAVING, SHOWN }
## The bells of the seam, from the ore on.
const SCALE := [1.0, 1.125, 1.25, 1.5, 1.667, 2.0]
## When the hammer clicks as it goes up, and when the arms have had enough.
const RINGS := [0.24, 0.66, 1.1]
const SPENT := 1.62
const FALLS_S := 0.09
## How fast the light runs along the crack, and the crack itself, in pixels a second.
const GLINT := 210.0
const CRACKS := 130.0
## The roof: how long it is told, and how long it comes down.
const TOLD_S := 1.5
const POURS_S := 1.1
## The block: it thinks, it leans, it falls.
const LEANS := Vector2(0.5, 1.5)
## Where what came of it lies, and how long between one and the next.
const LAID_Y := 200.0
const LAID_APART := 23.0
const LAYS_S := 0.16
const DEEP := 42
const GONE := 255

var row: Dictionary
## What the rock is drawn from, the same each time one comes back to it.
var from := 0
## Whether its master stands by, what he says, and what slept inside, {} for nothing.
var his := false
var words := {}
var find := {}
## What the harness's hand makes of it.
var bot_grade := Afternoons.SUPERB
var rock: Mining
var doing := LISTENING
## The ledge the hand is at, where it is by now, and where the lamp is.
var hand := Vector2i(3, 2)
var at := Vector2.ZERO
var lamp := Vector2(214, 90)
## Seconds: since the last tap, since the hammer went up (-1 down), since it came down, since he
## winced, since the roof spoke (-1 quiet), since the block began to go, since it lay there.
var tapped := 9.0
var raised := -1.0
var struck := 9.0
var winced := 9.0
var roof := -1.0
var leaving := 0.0
var shown := 0.0
var stepped := false
## The crack's height at each column, from the seam's left end to its right, and where it begins.
var line := PackedInt32Array()
var left := 0
## Of each joint, how far the crack is open, in pixels; whether the light ran there.
var opened: Array[float] = []
var seen: Array[bool] = []
## Whether each of the seam's places has rung, its chalk ring round it; where the light set out
## from, and how long since.
var rung: Array[bool] = []
var lit_from := 0
var ran := 99.0
var ran_since := 9.0
var over: Over
var pieces: Array[Sprite2D] = []
var tried: Array[Vector2i] = []
var _want := 3.0
var _pointed := false
var _stuff: Array[ShaderMaterial] = []
var _cut: Image
var _cut_shown: ImageTexture
var _clicks := 0
## How high it was let go from, -1 while none is on its way down.
var _aim := -1
var _laid := 0
var _bot_waits := 0.9
## Whether the light has stopped short once already, and somebody has said why.
var _choked := false


func _open() -> void:
	_lay(Vector2(SIZE), Rect2(90, 183, 178, 36))
	rock = Mining.new(from)
	for i in Mining.LONG - 1:
		opened.append(0.0)
		seen.append(false)
	rung.resize(Mining.LONG)
	_draw_line()
	_cut = Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_R8)
	_cut_shown = ImageTexture.create_from_image(_cut)
	_rock_piece(-1)
	# What is behind the heart of Blackiron needs no lamp.
	if row["id"] == "heart":
		_stuff[0].set_shader_parameter("rock", ROCKS.find("ice"))
		_stuff[0].set_shader_parameter("reach", 420.0)
		_stuff[0].set_shader_parameter("glow", 1.3)
		(stage.get_child(-1) as Sprite2D).texture = load("res://assets/world/mine_face_ice.png")
	_rock_piece(0)
	over = Over.new()
	over.of = self
	over.material = arms(0.45)
	_put_on(over)
	at = ledge(hand)
	lamp = at
	_light(1.0)
	if words.has("how"):
		say(words["how"], 3.0)


## The rock drawn once more: its niche (-1), what stays (0), or a piece that comes away.
func _rock_piece(which: int) -> Sprite2D:
	var out := Sprite2D.new()
	out.centered = false
	out.texture = load("res://assets/world/mine_face_%s.png" % row["rock"])
	var stuff := ShaderMaterial.new()
	stuff.shader = SHADER
	stuff.set_shader_parameter("facets", preload("res://assets/world/mine_facets.png"))
	stuff.set_shader_parameter("ramps", preload("res://assets/world/mine_ramps.png"))
	stuff.set_shader_parameter("cut", _cut_shown)
	stuff.set_shader_parameter("rock", ROCKS.find(row["rock"]))
	stuff.set_shader_parameter("piece", which)
	stuff.set_shader_parameter("open", which > 0)
	out.material = stuff
	_stuff.append(stuff)
	_put_on(out)
	if over != null:
		stage.move_child(out, over.get_index())
	return out


## Where the ledge `of` has its middle, in the picture's pixels.
func ledge(of: Vector2i) -> Vector2:
	var pair: Array = WorldArt.about("mine_faces", row["rock"])["ledges"][of.y * Mining.WIDE + of.x]
	return Vector2(pair[0], pair[1])


func mark(place: int) -> Vector2:
	return ledge(rock.seam[place])


## The crack as it will run, a height a column: from mark to mark, never straight.
func _draw_line() -> void:
	var marks: Array[Vector2] = []
	for i in Mining.LONG:
		marks.append(mark(i))
	if marks[-1].x < marks[0].x:
		marks.reverse()
	left = int(marks[0].x)
	for i in marks.size() - 1:
		var wide := marks[i + 1].x - marks[i].x
		for x in int(wide):
			var far := x / wide
			var turn := floori((marks[i].x + x) / 5.0)
			var stray := lerpf(_dice(turn), _dice(turn + 1), fposmod((marks[i].x + x) / 5.0, 1.0)) - 0.5
			line.append(roundi(lerpf(marks[i].y, marks[i + 1].y, far) + stray * 13.0 * minf(1.0, sin(far * PI) * 2.0)))
	line.append(int(marks[-1].y))


func _dice(n: int) -> float:
	return fposmod(sin(n * 127.1 + from % 97) * 43758.5453, 1.0)


func line_at(x: float) -> int:
	return line[clampi(int(x) - left, 0, line.size() - 1)]


func says(what: String, seconds := SAID_S) -> void:
	if words.has(what):
		say(words[what], seconds)


# --- The hands ------------------------------------------------------------------

func _command(event: InputEvent) -> Callable:
	var acts := event.is_action_pressed("interact") or event.is_action_pressed("attack")
	if roof >= 0.0:
		if event.is_action_pressed("move_down") or event.is_action_pressed("dodge"):
			return _step_back
		return Callable()
	match doing:
		LISTENING:
			if acts:
				return _ask
			for way: String in ["move_left", "move_right", "move_up", "move_down"]:
				if event.is_action_pressed(way, true):
					return _reach.bind({"move_left": Vector2i.LEFT, "move_right": Vector2i.RIGHT, "move_up": Vector2i.UP, "move_down": Vector2i.DOWN}[way])
		STRIKING:
			if acts:
				return _raise
			if event.is_action_released("interact") or event.is_action_released("attack"):
				return _let_go_of_it
		SHOWN:
			if acts:
				return _enough
	return Callable()


## Along a course, or to the next one, over what one stood under.
func _reach(by: Vector2i) -> void:
	_pointed = false
	var to := hand + by
	if by.y != 0:
		to.x = clampi(roundi(_want - 0.5 * (to.y & 1)), 0, Mining.WIDE - 1)
	if not Mining.is_ledge(to):
		return
	hand = to
	if by.x != 0:
		_want = Mining.across(hand)
	Sound.play("ui_tick", true, 1.0, -16.0)


## The mouse or a finger: the lamp goes with it, a press asks the ledge under it, and the big
## hammer goes up as long as it is held.
func _clicked_on(event: InputEvent) -> void:
	var move := event as InputEventMouseMotion
	if move != null and doing == LISTENING and roof < 0.0:
		_pointed = true
		_point(move.position)
	var click := event as InputEventMouseButton
	if click == null or click.button_index != MOUSE_BUTTON_LEFT:
		return
	if not click.pressed:
		if doing == STRIKING:
			_let_go_of_it()
	elif roof >= 0.0:
		_step_back()
	elif doing == LISTENING:
		_point(click.position)
		_ask()
	elif doing == STRIKING:
		_raise()
	elif doing == SHOWN:
		_enough()


func _point(where: Vector2) -> void:
	var best := 9999.0
	for y in Mining.TALL:
		for x in Mining.WIDE:
			var far := ledge(Vector2i(x, y)).distance_squared_to(where)
			if far < best:
				best = far
				hand = Vector2i(x, y)
	_want = Mining.across(hand)


# --- Asking -----------------------------------------------------------------------

func _ask() -> void:
	if tapped < 0.22:
		return
	tapped = 0.0
	at = ledge(hand)
	var said := rock.tap(hand)
	match said:
		Mining.DULL:
			Sound.play("hit_blunt", true, 0.62, -9.0)
			over.dust(at, 4, 0.7)
		Mining.HOLLOW:
			Sound.play("hit_blunt", true, 0.9, -16.0)
			Sound.play("forge_ring", false, 0.5, -15.0)
			over.pebble(at, rock.rolls(hand))
		Mining.CLEAR:
			_rings(rock.marks[hand])
	if said != Mining.CLEAR and hand not in tried:
		tried.append(hand)
		if said == Mining.DULL and rock.dull == Mining.PATIENCE:
			_roof_speaks()
		elif said == Mining.HOLLOW and not rock.marks.is_empty():
			says("hollow")


## A clear one: the light sets out from it, both ways, as far as the crack is true.
func _rings(place: int) -> void:
	over.sparks(at, 6, 0.5)
	rung[place] = false
	lit_from = place
	ran = 0.0


## The light goes by: each place it comes to rings its own bell, and keeps its chalk. Once all
## have, it runs the seam from end to end, and the wedges come out.
func _runs(delta: float) -> void:
	ran += delta
	var run := rock.runs(lit_from) if doing == LISTENING else Vector2i(0, Mining.LONG - 1)
	for place in range(run.x, run.y + 1):
		if rung[place] or not rock.marks.has(rock.seam[place]) or absf(mark(place).x - mark(lit_from).x) > ran * GLINT:
			continue
		rung[place] = true
		for joint in range(mini(place, lit_from), maxi(place, lit_from)):
			seen[joint] = true
		Sound.play("crystal", false, SCALE[place], -5.0)
		over.flash(mark(place))
		ran_since = 0.0
	ran_since += delta
	if doing == LISTENING and rock.found() and false not in rung and ran_since > 0.5:
		_all_found()
	elif doing == LISTENING and not _choked and ran_since > 0.3 and false in rung and true in rung:
		_choked = true
		says("ore", 3.0)


func _all_found() -> void:
	doing = STRIKING
	raised = -1.0
	struck = -1.5
	lit_from = 0
	ran = 0.0
	rung.fill(false)
	says("found", 2.4)


# --- Striking ---------------------------------------------------------------------

func _raise() -> void:
	if struck < 0.45 or raised >= 0.0 or opening() or roof >= 0.0:
		return
	raised = 0.0
	_clicks = 0


## How high it is by now: as many clicks, 4 for too long.
func lifted() -> int:
	if raised < 0.0:
		return 0
	return 4 if raised > SPENT else RINGS.filter(func(at_s: float) -> bool: return raised >= at_s).size()


func _let_go_of_it() -> void:
	if raised < 0.0:
		return
	_aim = lifted()
	raised = -1.0
	struck = -FALLS_S


## The hammer is down on the wedge.
func _land() -> void:
	var place := rock.done
	var on := mark(place)
	match rock.strike(_aim):
		Mining.SOFT:
			Sound.play("hum")
			over.hums = 0.0
			says("soft")
		Mining.RIGHT:
			Sound.play("forge_strike", false, 0.72 + 0.1 * rock.weights[place], -2.0)
			Sound.play("crystal", false, SCALE[place] * 0.5, -10.0)
			over.struck(on, 8 + 4 * _aim)
			say("", 0.0)
			_goes(place)
		Mining.HARD:
			Sound.play("forge_strike", false, 0.6, 0.0)
			Sound.play("ruin_falls", true, 1.2, -8.0)
			winced = 0.0
			over.struck(on, 14)
			over.corner(on)
			_bite(on)
			says("hard")
			_goes(place)


## Home: the crack goes on to the next, or all of it is open.
func _goes(place: int) -> void:
	if place < Mining.LONG - 1:
		opened[place] = 0.01


## Whether the crack is on its way somewhere.
func opening() -> bool:
	return range(Mining.LONG - 1).any(func(joint: int) -> bool: return opened[joint] > 0.0 and opened[joint] < _long(joint))


func _long(joint: int) -> float:
	return absf(mark(joint + 1).x - mark(joint).x)


## A corner gone by the wedge at `on`, out of the block that isn't one yet.
func _bite(on: Vector2) -> void:
	for x in range(-13, 14):
		var deep := roundi(sqrt(169.0 - x * x) * (0.6 + 0.5 * _dice(int(on.x) + x)))
		_mask(int(on.x) + x, line_at(on.x + x), deep, GONE)
	_shows_cut()


func _mask(x: int, y: int, tall: int, which: int) -> void:
	_cut.fill_rect(Rect2i(x, y, 1, tall).intersection(Rect2i(Vector2i.ZERO, SIZE)), Color8(which, 0, 0))


func _shows_cut() -> void:
	_cut_shown.update(_cut)
	for i in 2:
		_stuff[i].set_shader_parameter("open", true)


# --- It comes ---------------------------------------------------------------------

## All that stands under the crack, down to the next bed: one block, or what is left of one.
func _comes_away() -> void:
	doing = LEAVING
	leaving = 0.0
	var many := 1 if rock.grade() > Afternoons.POOR else 5
	var foot := mini(Array(line).max() + DEEP, 194)
	var was := _cut.duplicate() as Image
	for x in range(left - 12, left + line.size() + 12):
		var out := maxi(left - x, x - (left + line.size() - 1))
		var top := line_at(x) if out <= 0 else roundi(lerpf(line_at(x), foot, pow(out / 12.0, 1.7)) + _dice(x) * 2.0)
		var base := foot + roundi(4.0 * _dice(floori(x / 9.0)) + 2.0 * _dice(floori(x / 3.0)))
		_mask(x, top, base - top, 1 + clampi(floori((x - left + 9.0 * _dice(floori(x / 4.0))) * many / line.size()), 0, many - 1))
	# What flew off has flown.
	for i in rock.corners:
		var on := mark(i)
		for x in range(-14, 15):
			for y in range(-2, 18):
				var cell := Vector2i(int(on.x) + x, line_at(on.x + x) + y)
				if Rect2i(Vector2i.ZERO, SIZE).has_point(cell) and was.get_pixelv(cell).r > 0.9:
					_cut.set_pixelv(cell, Color8(GONE, 0, 0))
	_shows_cut()
	for i in many:
		pieces.append(_rock_piece(i + 1))
	Sound.play("rumble", true, 1.0, -4.0)


## Where piece `i` of the block is by now: out a little, then down to the ground.
func fallen(i: int) -> Vector2:
	if doing < LEAVING:
		return Vector2.ZERO
	var late := leaving - LEANS.x - 0.16 * i
	var lean := clampf(late / LEANS.y, 0.0, 1.0)
	var down := maxf(0.0, late - LEANS.y)
	var ground := 214.0 - minf(Array(line).max() + DEEP, 194.0) + (i % 3) * 3.0
	return Vector2(roundf((i - (pieces.size() - 1) / 2.0) * minf(down * 40.0, 9.0)), roundf(minf(lean * lean * 4.0 + 620.0 * down * down, ground)))


func _down(i: int) -> bool:
	return leaving - LEANS.x - 0.16 * i - LEANS.y > 0.34


func _leaves(delta: float) -> void:
	var was := leaving
	leaving += delta
	for i in pieces.size():
		var landed := LEANS.x + 0.16 * i + LEANS.y + 0.26
		if was < landed and leaving >= landed:
			Sound.play("ruin_falls", true, 0.8 if pieces.size() == 1 else 1.1, -1.0)
			over.lands(i)
		pieces[i].position = fallen(i)
		_stuff[2 + i].set_shader_parameter("off", fallen(i))
	if was < LEANS.x and leaving >= LEANS.x:
		Sound.play("cart_tips", true, 0.7, -4.0)
	if leaving > LEANS.x + 0.16 * pieces.size() + LEANS.y + 0.9:
		doing = SHOWN
		says(["crumbs", "corner", "whole"][rock.grade()], 3.0)


## What it held, one after the other, then what slept in it.
func _lays(delta: float) -> void:
	var was := shown
	shown += delta
	var many := int(row["count"][rock.grade()])
	while _laid < many and shown > 0.3 + _laid * LAYS_S:
		Sound.play("pickup", false, 0.9 + 0.08 * _laid, -6.0)
		_laid += 1
	var shows_it := 0.6 + many * LAYS_S
	if not find.is_empty() and was < shows_it and shown >= shows_it:
		Sound.play("rare_drop")
		say(find["line"], 5.0)
	if bot and shown > shows_it + 2.2:
		close()


## Whether E may end it: all it held is laid down.
func laid() -> bool:
	return doing == SHOWN and shown > 0.9 + int(row["count"][rock.grade()]) * LAYS_S


func _enough() -> void:
	if laid():
		close()


func _grade() -> int:
	return rock.grade() if doing == SHOWN else Afternoons.MISSED


# --- The roof ---------------------------------------------------------------------

func _roof_speaks() -> void:
	roof = 0.0
	stepped = false
	Sound.play("rumble", true, 1.2, -2.0)
	says("down", 2.0)


func _step_back() -> void:
	if stepped or roof > TOLD_S + 0.15:
		return
	stepped = true
	Sound.play("step_stone")


func _pours(delta: float) -> void:
	var was := roof
	roof += delta
	if was < TOLD_S and roof >= TOLD_S:
		Sound.play("ruin_falls", true, 1.4, -5.0)
		if not stepped:
			rock.grit += 1
			Sound.play("hit_blunt", true, 1.3, -4.0)
	if roof > TOLD_S + POURS_S + (0.0 if stepped else 0.7):
		roof = -1.0
		says("stepped" if stepped else "grit", 2.2)


# --- It goes on by itself -----------------------------------------------------------

func _going(delta: float) -> void:
	tapped += delta
	_runs(delta)
	winced += delta
	if roof >= 0.0:
		_pours(delta)
	else:
		match doing:
			STRIKING:
				_strikes(delta)
			LEAVING:
				_leaves(delta)
			SHOWN:
				_lays(delta)
	if bot:
		_plays_itself(delta)
	_light(delta)


func _strikes(delta: float) -> void:
	var was := struck
	struck += delta
	if struck >= 0.0 and _aim >= 0:
		_land()
		_aim = -1
	if raised >= 0.0:
		raised += delta
		if lifted() > _clicks and _clicks < 3:
			_clicks += 1
			Sound.play("ui_tick", false, 0.8 + 0.2 * _clicks, -3.0)
		if raised > SPENT + 0.5:
			_let_go_of_it()
	for joint in opened.size():
		if opened[joint] > 0.0 and opened[joint] < _long(joint):
			opened[joint] = minf(opened[joint] + CRACKS * delta, _long(joint))
			if opened[joint] >= _long(joint) and rock.done == rock.unsteady:
				_roof_speaks()
	if rock.split() and struck > 0.7 and not opening():
		_comes_away()


func _light(delta: float) -> void:
	match doing:
		LISTENING:
			at = ledge(hand) if still else at.lerp(ledge(hand), 1.0 - exp(-delta * 16.0))
		STRIKING:
			var to := mark(mini(rock.done, Mining.LONG - 1))
			if not opening():
				at = to if still else at.lerp(to, 1.0 - exp(-delta * 12.0))
	var goes := at + Vector2(-10, -8)
	if doing == LISTENING and _pointed:
		goes = stage.get_local_mouse_position()
	elif doing >= LEAVING:
		goes = Vector2(left + line.size() / 2.0, line[line.size() / 2] + 26.0)
	lamp = goes if still else lamp.lerp(goes, 1.0 - exp(-delta * (9.0 if doing < LEAVING else 2.5)))
	for stuff in _stuff:
		stuff.set_shader_parameter("lamp", lamp.round())


func _plays_itself(delta: float) -> void:
	_bot_waits -= delta
	if roof >= 0.0:
		if bot_grade > Afternoons.POOR and roof > 0.7:
			_step_back()
		return
	if _bot_waits > 0.0:
		return
	if doing == LISTENING and not rock.found():
		var next := rock.ear(tried)
		if hand != next:
			hand = next
			_bot_waits = 0.3
			return
		_ask()
		_bot_waits = 0.55
	elif doing == STRIKING and not rock.split():
		_raise()
		# A heavy hand: one corner for a good one, four for a poor one.
		var hard: bool = rock.done in ([[1, 2, 3, 4], [2], []] as Array)[bot_grade]
		if raised >= (SPENT + 0.1 if hard else RINGS[rock.weights[rock.done] - 1] + 0.14):
			_let_go_of_it()


func _keys_now() -> String:
	if roof >= 0.0:
		return "" if stepped or roof > TOLD_S else "{key:move_down}  step back"
	match doing:
		LISTENING:
			return "{key:move_up}/{key:move_left}/{key:move_down}/{key:move_right}  along the rock      {key:interact}  ask it      Esc  leave"
		STRIKING:
			return "{key:interact}  hold, then let go      Esc  leave"
		SHOWN:
			return "{key:interact}  go on" if laid() else ""
	return ""


## `what` of the picture's things, its foot on `foot`.
static func put(onto: CanvasItem, what: String, frame: int, foot: Vector2, tint := Color.WHITE) -> void:
	piece_on(onto, ART, what, frame, foot, tint)


## All that is not the rock: its ore and its marks, him, the hammers, and what flies.
class Over:
	extends Control

	const HOT: Array[Color] = [Color("fffbe0"), Color("ffe08a"), Color("ffae42"), Color("ee6a2c"), Color("8a2f30")]
	var of: MineScreen
	var hums := 9.0
	var _t := 0.0
	var _flash := 9.0
	var _flash_at := Vector2.ZERO
	var _shaken := 9.0
	var _bits: Array[Dictionary] = []
	var _puffs: Array[Dictionary] = []


	# --- What flies ---------------------------------------------------------------

	func flash(where: Vector2) -> void:
		_flash = 0.0
		_flash_at = where


	func sparks(where: Vector2, many: int, strong: float) -> void:
		for i in many:
			var way := Vector2.UP.rotated(randf_range(-1.5, 1.5))
			_bits.append({"at": where, "by": way * randf_range(60, 170) * strong, "left": randf_range(0.2, 0.5), "big": 0, "col": HOT[1]})


	func dust(where: Vector2, many: int, strong: float) -> void:
		for i in many:
			_puffs.append({"at": where + Vector2(randf_range(-7, 7), randf_range(-3, 4)) * strong * 1.6, "by": Vector2(randf_range(-14, 14), randf_range(2, 16)) * strong * (0.0 if of.still else 1.0), "age": -0.04 * i, "life": randf_range(0.5, 0.95)})
		chips(where, many, 0.5)


	## Chips of the rock itself, in its own colours.
	func chips(where: Vector2, many: int, strong: float) -> void:
		for i in many:
			var way := Vector2.UP.rotated(randf_range(-1.9, 1.9))
			_bits.append({"at": where, "by": way * randf_range(40, 130) * strong, "left": randf_range(0.5, 1.0), "big": randi_range(1, 2), "col": _tone(randi_range(3, 6))})


	func _tone(step: int) -> Color:
		return MineScreen.tones(of.row["rock"])[step]


	## It hops to the ledge `to`, its next, or dust trickles out of that one when it is higher up;
	## it only drops when there is nowhere to go.
	func pebble(where: Vector2, to: Vector2i) -> void:
		dust(where, 1, 0.4)
		if to == Mining.NOWHERE:
			_bits.append({"at": where + Vector2(0, 4), "by": Vector2(0, -40), "left": 1.0, "big": 4, "col": _tone(5)})
			return
		var there := of.ledge(to)
		if there.y < where.y - 12.0:
			for i in 26:
				_bits.append({"at": there + Vector2(randf_range(-5, 5), 4), "by": Vector2(randf_range(-5, 5), randf_range(0, 20)), "left": 0.5 + i * 0.03, "wait": i * 0.035, "big": 1 + int(i % 5 == 0), "col": _tone(6)})
			return
		# Two hops, each half the way, in 0.42 s.
		var fall := there.y - where.y
		_bits.append({"at": where + Vector2(0, 2), "by": Vector2((there.x - where.x) / 0.84, fall / 0.84 - 69.0), "left": 1.15, "big": 4, "col": _tone(6), "hops": 2, "hop": Vector2((there.x - where.x) / 0.84, fall / 0.84 - 69.0), "t": 0.0})


	func struck(where: Vector2, many: int) -> void:
		_shaken = 0.0
		sparks(where, many, 1.0)
		chips(where, many / 2, 1.0)


	func corner(where: Vector2) -> void:
		for i in 9:
			_bits.append({"at": where + Vector2(randf_range(-9, 9), randf_range(0, 9)), "by": Vector2(randf_range(-90, 90), randf_range(-150, -40)), "left": 1.3, "big": randi_range(3, 6), "col": _tone(randi_range(3, 5))})
		dust(where, 5, 1.0)


	func lands(i: int) -> void:
		_shaken = 0.0
		var wide := of.line.size() / of.pieces.size()
		for n in 14 if of.pieces.size() == 1 else 5:
			_puffs.append({"at": Vector2(of.left + wide * i + randf() * wide, 212 + randf_range(-4, 8)), "by": Vector2(randf_range(-38, 38), randf_range(-22, -3)) * (0.0 if of.still else 1.0), "age": -randf() * 0.15, "life": randf_range(0.8, 1.6)})
		chips(Vector2(of.left + wide * (i + 0.5), 208), 8, 1.2)


	func _process(delta: float) -> void:
		_t += delta
		hums += delta
		_flash += delta
		_shaken += delta
		for bit in _bits.duplicate():
			if bit.get("wait", 0.0) > 0.0:
				bit["wait"] -= delta
				continue
			bit["left"] -= delta
			if bit["left"] <= 0.0 or bit["at"].y > 236.0:
				_bits.erase(bit)
				continue
			bit["at"] += bit["by"] * delta
			bit["by"] += Vector2(0, 330) * delta
			if bit.has("hops"):
				bit["t"] += delta
				if bit["t"] >= 0.42:
					bit["t"] -= 0.42
					bit["hops"] -= 1
					bit["by"] = bit["hop"] if bit["hops"] > 0 else Vector2(0, -30)
					Sound.play("step_stone", true, 1.6, -14.0)
		for puff in _puffs.duplicate():
			puff["age"] += delta
			if puff["age"] > puff["life"]:
				_puffs.erase(puff)
			elif puff["age"] > 0.0:
				puff["at"] += puff["by"] * delta
				puff["by"] *= 1.0 - delta
		if of.roof >= 0.0 and randf() < delta * (30.0 if of.roof < MineScreen.TOLD_S else 260.0):
			_grit(6 if of.roof > MineScreen.TOLD_S else 1)
		(get_parent() as Control).position = Vector2(0, MineScreen.PX if _shaken < 0.06 and not of.still else 0)
		queue_redraw()


	## What the roof lets go: a few grains that say so, then all of it.
	func _grit(many: int) -> void:
		for i in many:
			_bits.append({"at": Vector2(clampf(of.at.x + randfn(0.0, 30.0), 104.0, 424.0), 15), "by": Vector2(randf_range(-8, 8), randf_range(30, 120)), "left": 1.4, "big": randi_range(0, 2) if many == 1 else randi_range(1, 4), "col": _tone(randi_range(3, 6))})


	# --- Drawn ----------------------------------------------------------------------

	func _draw() -> void:
		_ore()
		_cracks()
		_marks()
		if of.his:
			_him()
		_hammers()
		for puff in _puffs:
			if puff["age"] > 0.0:
				var far: float = puff["age"] / puff["life"]
				GestureScreen.piece_on(self, ForgeScreen.ART, "puff_%d" % mini(int(far * 4.0), 3), 0, puff["at"], Color(_tone(5), snappedf(minf(0.9, (1.0 - far) * 1.8), 0.15)))
		for bit in _bits:
			if bit.get("wait", 0.0) > 0.0:
				continue
			var big := maxi(1, int(bit["big"]))
			draw_rect(Rect2(bit["at"].round(), Vector2(big, maxi(1, big - 1))), bit["col"])
			if big > 2:
				draw_rect(Rect2(bit["at"].round(), Vector2(big - 1, 1)), (bit["col"] as Color).lightened(0.25))
		if of.doing == MineScreen.SHOWN:
			_held()
		if of.roof >= 0.0:
			_helmet()


	func _near(where: Vector2) -> float:
		return snappedf(clampf(1.25 - where.distance_to(of.lamp) / 120.0, 0.0, 1.0), 0.25)


	func _ore() -> void:
		var where := of.mark(0) + of.fallen(0) * float(of.doing >= MineScreen.LEAVING)
		if of.doing >= MineScreen.LEAVING:
			return
		MineScreen.put(self, "ore_" + of.row["rock"], 0, where)
		var near := _near(where)
		if near > 0.0:
			MineScreen.put(self, "ore_" + of.row["rock"], 1, where, Color(1, 1, 1, near))
		# In the dark it winks, for whoever looks about.
		var wink := fposmod(_t, 2.6)
		if wink < 0.3 and of.rock.marks.is_empty():
			_star(where + Vector2(-5 + 11 * (int(_t / 2.6) % 2), -3), 1 + int(wink > 0.08 and wink < 0.2), Color("fff3cf"))


	func _star(where: Vector2, big: int, col: Color) -> void:
		where = where.round()
		draw_rect(Rect2(where - Vector2(big, 0), Vector2(big * 2 + 1, 1)), col)
		draw_rect(Rect2(where - Vector2(0, big), Vector2(1, big * 2 + 1)), col)


	## The seam, joint by joint: a hair where the light ran, and open where the wedges went.
	func _cracks() -> void:
		for joint in of.opened.size():
			if of.seen[joint]:
				_along(joint, 0.0, 1.0, func(x: int, y: int, tall: int) -> void:
					if (x + joint) % 5 != 0:
						draw_rect(Rect2(x, y, 1, tall), Color(0.98, 0.86, 0.66, 0.16 + 0.34 * _near(Vector2(x, y)))))
			if of.opened[joint] > 0.0 and of.doing < MineScreen.LEAVING:
				_along(joint, 0.0, of.opened[joint] / absf(of.mark(joint + 1).x - of.mark(joint).x), func(x: int, y: int, tall: int) -> void:
					draw_rect(Rect2(x, y - 1, 1, tall + 2), Color("0d0a16"))
					draw_rect(Rect2(x, y + tall + 1, 1, 1), MineScreen.tones(of.row["rock"])[6]))
		if of.ran < 3.0:
			var run := of.rock.runs(of.lit_from) if of.doing == MineScreen.LISTENING else Vector2i(0, Mining.LONG - 1)
			_glint(of.lit_from, run.x)
			_glint(of.lit_from, run.y)


	## `does` at each column of joint `joint`, between two parts of it, from the ore's side.
	func _along(joint: int, a: float, b: float, does: Callable) -> void:
		var one := of.mark(joint).x
		var two := of.mark(joint + 1).x
		var x0 := roundi(lerpf(one, two, a))
		var x1 := roundi(lerpf(one, two, b))
		for x in range(mini(x0, x1), maxi(x0, x1)):
			var y := of.line_at(x)
			var next := of.line_at(x + 1)
			does.call(x, mini(y, next), absi(next - y) + 1)


	func _glint(from_place: int, to_place: int) -> void:
		var one := of.mark(from_place).x
		var two := of.mark(to_place).x
		if one == two:
			return
		var far := of.ran * MineScreen.GLINT
		var way := signf(two - one)
		for i in 26:
			var x := one + way * (far - i)
			if (x - one) * way < 0.0 or (two - x) * way < 0.0:
				continue
			var y := of.line_at(x)
			draw_rect(Rect2(roundf(x), y, 1, 1 + int(i < 4)), HOT[mini(i / 6, 3)])
			if i == 0:
				_star(Vector2(x, y), 2, HOT[0])
		# Where it stops it says so.
		var over_by := far - absf(two - one)
		if over_by > 0.0 and over_by < 60.0:
			_star(Vector2(two, of.line_at(two)), 3 - int(over_by / 20.0), HOT[int(over_by / 20.0)])


	func _marks() -> void:
		for ledge: Vector2i in of.tried:
			MineScreen.put(self, "bruise", 0, of.ledge(ledge), Color(1, 1, 1, 0.35 + 0.5 * _near(of.ledge(ledge))))
		if of.doing >= MineScreen.LEAVING:
			return
		for place in Mining.LONG:
			var where := of.mark(place)
			if not of.rung[place]:
				continue
			if of.doing != MineScreen.STRIKING or place > of.rock.done or of.struck < -MineScreen.FALLS_S - 0.01:
				# Its own dark under it: on ice, chalk alone is lost.
				MineScreen.put(self, "chalk", 0, where + Vector2(0, 1), Color(0.07, 0.05, 0.12, 0.8))
				MineScreen.put(self, "chalk", 0, where, Color(1, 1, 1, 0.5 + 0.5 * _near(where)))
			elif place < of.rock.done:
				MineScreen.put(self, "wedge_%d" % of.rock.weights[place], of.rock.weights[place] + 1, where)
			elif not of.opening():
				var shakes := roundi(sin(_t * 90.0)) if hums < 0.35 and not of.still else 0
				MineScreen.put(self, "wedge_%d" % of.rock.weights[place], mini(of.lifted(), of.rock.weights[place]), where + Vector2(shakes, 0))
		if _flash < 0.3:
			var wide := 6.0 + _flash * 60.0
			draw_arc(_flash_at.round(), wide, 0.0, TAU, 20, Color(1.0, 0.92, 0.7, 0.8 - _flash * 2.4), 1.0)


	func _him() -> void:
		var look := MineScreen.ROCKWARDS
		if of.roof >= 0.0:
			look = MineScreen.ROOF
		elif of.winced < 0.6:
			look = MineScreen.WINCE
		elif of.doing == MineScreen.SHOWN:
			look = MineScreen.PLEASED if of.rock.grade() == Afternoons.SUPERB else MineScreen.CALM
		elif of._word_left > 0.0:
			look = MineScreen.CALM
		MineScreen.put(self, "garrick", look, MineScreen.HIM)
		var near := snappedf(clampf(1.5 - (of.lamp.x - 60.0) / 190.0, 0.15, 1.0), 0.125)
		MineScreen.put(self, "garrick_lit", look, MineScreen.HIM, Color(1, 1, 1, near))


	func _hammers() -> void:
		if of.roof >= 0.0 and of.stepped:
			return
		match of.doing:
			MineScreen.LISTENING:
				MineScreen.put(self, "hammer", 2 if of.tapped < 0.1 else 0, of.at)
			MineScreen.STRIKING:
				if of.rock.split() or of.opening() and of.struck > 0.2 or of.struck < -MineScreen.FALLS_S - 0.01:
					return
				var weight: int = of.rock.weights[mini(of.rock.done, Mining.LONG - 1)]
				var tip: Vector2 = Vector2(0.5, -0.86) * float([0, 13, 18, 23][weight])
				var up := 0.0
				if of.raised >= 0.0:
					up = [0.0, 1.0, 3.0, 5.0, 5.0][of.lifted()]
					if of.lifted() < 3:
						var rings: Array = [0.0] + MineScreen.RINGS
						up += clampf((of.raised - rings[of.lifted()]) / (rings[of.lifted() + 1] - rings[of.lifted()]), 0.0, 1.0) * 0.9
				elif of.struck < 0.0:
					up = [0.0, 1.0, 3.0, 5.0, 5.0][of._aim] * of.struck / -MineScreen.FALLS_S
				elif of.struck > 0.12:
					up = minf((of.struck - 0.12) * 8.0, 1.0)
				var tired := roundi(sin(_t * 70.0)) if of.raised > MineScreen.SPENT - 0.25 and not of.still else 0
				MineScreen.put(self, "sledge", int(up), of.at + tip + Vector2(tired + 3.0 * float(up > 0.0), 0))


	## What the roof gives: over a brim one was quick enough to get under, or not.
	func _helmet() -> void:
		var pours := of.roof - MineScreen.TOLD_S
		var low := 0.0
		if of.stepped:
			low = clampf(of.roof * 4.0, 0.0, 1.0) * 6.0
		elif pours > 0.0:
			low = 6.0 + 120.0 * smoothstep(0.0, 0.16, pours) * (1.0 - smoothstep(1.1, 1.7, pours))
		if low > 6.0:
			draw_rect(Rect2(0, 0, 427, roundf(low) - 6), Color("291a25"))
		if low > 0.0:
			MineScreen.put(self, "brim", 0, Vector2(0, roundf(low) - 12))


	## What came of it, a row of it on the ground; over it, what slept there.
	func _held() -> void:
		var icon := ItemIcons.texture(of.row["gives"])
		for i in of._laid:
			var age := of.shown - 0.3 - i * MineScreen.LAYS_S
			var hop := 0.0 if of.still else maxf(0.0, sin(minf(age * 5.0, 1.0) * PI)) * 16.0
			var many := int(of.row["count"][of.rock.grade()])
			var middle := clampf(of.left + of.line.size() / 2.0, 104.0 + many * MineScreen.LAID_APART / 2.0, 420.0 - many * MineScreen.LAID_APART / 2.0)
			draw_texture(icon, (Vector2(middle + (i - (many - 1) / 2.0) * MineScreen.LAID_APART, MineScreen.LAID_Y - hop) - icon.get_size() * Vector2(0.5, 1.0)).round())
		if of.find.is_empty() or of.shown < 0.6 + int(of.row["count"][of.rock.grade()]) * MineScreen.LAYS_S:
			return
		var since := of.shown - 0.6 - int(of.row["count"][of.rock.grade()]) * MineScreen.LAYS_S
		var far := 1.0 if of.still else ease(clampf(since / 0.7, 0.0, 1.0), 0.35)
		MineScreen.put(self, "find_" + of.find["id"], 0, Vector2(of.left + of.line.size() / 2.0, lerpf(190.0, 112.0, far)).round())


static var _tones := {}

## The eight tones of a rock, from the dark to the lamp.
static func tones(name: String) -> Array:
	if not _tones.has(name):
		var ramps := (preload("res://assets/world/mine_ramps.png") as Texture2D).get_image()
		_tones[name] = range(8).map(func(x: int) -> Color: return ramps.get_pixel(x, ROCKS.find(name) * 6))
	return _tones[name]
