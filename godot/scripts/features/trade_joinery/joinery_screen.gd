class_name JoineryScreen
extends GestureScreen
## areas: trade screen
## A piece of wood worked at Gudrun's bench (Joinery): the plane pushed in one long breath, E held and
## eased off for the knots, its shaving curling up as long as it is whole; the narrow saw, leant up or
## down to keep to the pencil; then the tenon, one of three, turned the right way and knocked home. The
## mouse or a finger holds the plane, leads the saw and turns the tenons. Drawn by tools/hand/joinery.py.
## Left with Esc, nothing of it is kept.

const ART := "joinery"
const WALL := preload("res://assets/world/joinery_wall.png")
const BENCH := preload("res://assets/world/joinery_bench.png")
const SIZE := Vector2(427, 240)
const BACK := 112.0
const HER := Vector2(-6, -6)
const PLANK := Vector2(118, 128)
## How far down the plank's face the plane goes, and how thick the plank is.
const PLANED_AT := 22.0
const THICK := 7
## The mortise's middle and the three tenons', and how much of one stands over what it goes in.
const HOLE := Vector2(178, 158)
const LYING: Array[Vector2] = [Vector2(262, 154), Vector2(320, 154), Vector2(378, 154)]
const HIGH: Array[float] = [10.0, 7.0, 4.0, 0.0]
const LINE := Color("1c1228")
const PENCIL := Color("4a3f58")
const SIDE := Color(0.62, 0.48, 0.5)
## A knot in wood that is still rough, and one the plane comes to slowly enough.
const ROUGH := Color(0.66, 0.55, 0.6)
const MINDED := Color(1.18, 1.16, 1.05)
const TICK := 1.0 / 60.0
## Seconds: the plane brought back, the pencil's line, the waste's fall, a tenon carried to its hole.
const BACK_S := 0.7
const DRAWN_S := 0.9
const FALLS_S := 1.2
const CARRIED_S := 0.16
enum { PLANING, BROUGHT_BACK, DRAWN, SAWING, FALLS, JOINING, KNOCKING, SHOWN }
## Gudrun: at the wood, at you, at the shaving, a wince, pleased.
enum { LOW, YOU, UP, WINCE, PLEASED }

var work: Joinery
var words: Dictionary
var doing := PLANING
## Whether E, or the mouse, is down, and which of the two it was.
var held := false
var pointed := false
var pointer := Vector2.ZERO
## Seconds: since this part began, since she winced, since the last knock.
var since := 0.0
var winced := 9.0
var knocked := 9.0
## Where the shaving began, along the plank; those that fly, and those that lie about.
var whole_from := 0.0
var flying: Array[Dictionary] = []
var lying: Array[Vector2] = []
var bits: Array[Dictionary] = []
## The pencil's line, a height a pixel.
var line := PackedInt32Array()
## The tenon on its way to the hole: seconds since it left, -1 for none.
var carried := -1.0
var knocks := 0
var picture: Picture
## How far the plane, or the saw, has gone since it was last heard, and what the saw's stroke is at.
var _heard := 0.0
var _stroke := 0.0
var _looks_up := 0.0
var _bot_waits := 0.5


func _open() -> void:
	_lay(SIZE, Rect2(98, 11, 226, 38))
	words = Text.doc("joinery")["says"]
	work = Joinery.new(entry["itemId"], entry["needs"])
	for x in Joinery.LONG:
		line.append(roundi(work.line_at(x)))
	picture = Picture.new()
	picture.of = self
	picture.material = arms(0.15)
	_put_on(picture)
	says("plane", 3.0)


func says(what: String, seconds := SAID_S) -> void:
	say(words[what], seconds)


func _becomes(what: int) -> void:
	doing = what
	since = 0.0


func _grade() -> int:
	return work.grade() if doing == SHOWN else Afternoons.MISSED


# --- The hands ------------------------------------------------------------------

func _command(event: InputEvent) -> Callable:
	var acts := event.is_action_pressed("interact") or event.is_action_pressed("attack")
	if event.is_action_released("interact") or event.is_action_released("attack"):
		return _grips.bind(false)
	match doing:
		JOINING:
			if acts:
				return _try_it
			for way: Array in [["move_left", _choose.bind(-1)], ["move_right", _choose.bind(1)], ["move_up", _turn.bind(-1)], ["move_down", _turn.bind(1)]]:
				if event.is_action_pressed(way[0]):
					return way[1]
		KNOCKING:
			if acts:
				return _knock
		SHOWN:
			if acts:
				return _enough
		_:
			if acts:
				return _grips.bind(true)
	return Callable()


func _grips(on: bool) -> void:
	held = on
	pointed = false


func _clicked_on(event: InputEvent) -> void:
	var move := event as InputEventMouse
	if move != null:
		pointer = move.position
	var click := event as InputEventMouseButton
	if click == null or click.button_index != MOUSE_BUTTON_LEFT:
		return
	_grips(click.pressed and doing < JOINING)
	pointed = held
	if not click.pressed:
		return
	match doing:
		JOINING:
			for i in LYING.size():
				if Rect2(LYING[i] - Vector2(28, 28), Vector2(56, 60)).has_point(click.position):
					if i == work.hand:
						_turn(1)
					else:
						_choose(i - work.hand)
			if Rect2(HOLE - Vector2(50, 34), Vector2(100, 78)).has_point(click.position):
				_try_it()
		KNOCKING:
			_knock()
		SHOWN:
			_enough()


## How the saw is asked to lean: after the pointer where it is what holds it, else by the keys.
func _leant() -> float:
	return clampf((pointer.y - PLANK.y - work.height()) / 7.0, -1.0, 1.0) if pointed else Input.get_axis("move_up", "move_down")


func _choose(by: int) -> void:
	if carried >= 0.0:
		return
	work.hand = clampi(work.hand + by, 0, LYING.size() - 1)
	Sound.play("ui_tick", true, 1.0, -10.0)


func _turn(by: int) -> void:
	if carried >= 0.0:
		return
	work.turn(by)
	Sound.play("step_wood", true, 1.3, -8.0)


func _try_it() -> void:
	if carried < 0.0:
		carried = 0.0


func _knock() -> void:
	if knocked < 0.24 or knocks == 3:
		return
	knocks += 1
	knocked = 0.0
	Sound.play("hit_blunt", false, 0.8 + 0.18 * knocks, -3.0)
	Sound.play("cheese_thud", false, 0.9 + 0.2 * knocks, -4.0)
	_chips(HOLE - Vector2(0, HIGH[knocks]), 5)
	if knocks == 3:
		_becomes(SHOWN)
		says(["poor", "good", "superb"][work.grade()], 3.0)
		if work.grade() == Afternoons.SUPERB:
			Sound.play("crystal", false, 1.0, -10.0)


## Whether E may end it: one has had a look.
func looked_at() -> bool:
	return doing == SHOWN and since > 0.6


func _enough() -> void:
	if looked_at():
		close()


# --- It goes on by itself ---------------------------------------------------------

func _going(delta: float) -> void:
	winced += delta
	knocked += delta
	_looks_up -= delta
	var steps := maxi(1, ceili(delta / TICK))
	for i in steps:
		_step(delta / steps)
	_falls_about(delta)
	picture.queue_redraw()


func _step(delta: float) -> void:
	since += delta
	_bot_waits -= delta
	match doing:
		PLANING:
			_planes(delta)
		BROUGHT_BACK:
			if since > BACK_S:
				if work.next_pass():
					whole_from = 0.0
					_becomes(PLANING)
					says("again")
				else:
					_becomes(DRAWN)
					Sound.play("ui_page", true, 1.2, -6.0)
					says("straight" if work.piece["line"] == "straight" else "saw", 3.0)
		DRAWN:
			if since > DRAWN_S:
				_becomes(SAWING)
		SAWING:
			_saws(delta)
		FALLS:
			if since > FALLS_S:
				_becomes(JOINING)
				_bot_waits = 0.8
				says("joint", 3.0)
		JOINING:
			_carries(delta)
			if bot and _bot_waits <= 0.0 and carried < 0.0:
				_bot_joins()
		KNOCKING:
			if bot and knocked > 0.45 and since > 0.5:
				_knock()
		SHOWN:
			if bot and since > 1.6:
				close()


func _planes(delta: float) -> void:
	var was := work.far
	match work.plane(_bot_pushes() if bot else held, delta):
		Joinery.OVER:
			Sound.play("hit_blunt", true, 0.7, -13.0)
		Joinery.TORN:
			Sound.play("ruin_falls", true, 1.5, -6.0)
			Sound.play("hit_blunt", true, 1.2, -4.0)
			_chips(_mouth(), 9)
			_breaks("torn")
		Joinery.STOPPED:
			_breaks("stopped")
		Joinery.DONE:
			var whole := work.faults[work.at_pass] == 0
			_lets_fly(7)
			Sound.play("whiff", true, 1.2, -8.0)
			_becomes(BROUGHT_BACK)
			if whole:
				Sound.play("crystal", false, 1.25, -14.0)
				_looks_up = 2.4
				if work.at_pass == 0:
					says("whole", 2.4)
			return
	_heard += (work.far - was) * Joinery.LONG
	if _heard > 11.0:
		_heard = 0.0
		Sound.play("step_sand", true, 0.95 + work.speed * 1.4, -15.0 + work.speed * 12.0)


## The shaving is in two: what there was of it flies off, and another begins.
func _breaks(why: String) -> void:
	winced = 0.0
	_lets_fly(_long())
	whole_from = work.far
	says(why)


func _mouth() -> Vector2:
	return PLANK + Vector2(work.far * Joinery.LONG, PLANED_AT)


## How long the shaving is by now, in its pictures; -1 before there is one.
func _long() -> int:
	return clampi(int((work.far - whole_from) * Joinery.LONG / 30.0), 0, 8) - 1


func _saws(delta: float) -> void:
	if not (held or bot):
		return
	var at := work.cut.size()
	var through := work.saw(clampf((work.line_at(at + 6.0) - work.height()) / 4.0, -1.0, 1.0) if bot else _leant(), delta)
	_stroke += delta
	if int(_stroke / 0.15) != int((_stroke - delta) / 0.15):
		var down := int(_stroke / 0.15) % 2 == 0
		Sound.play("step_sand", false, 1.5 if down else 1.25, -8.0 if down else -12.0)
		_chips(PLANK + Vector2(at, work.height()), 2)
	if through:
		_becomes(FALLS)
		held = false
		Sound.play("door", true, 1.5, -9.0)
		says("kept" if work.kept() > 0.8 else "strays")


func _carries(delta: float) -> void:
	if carried < 0.0:
		return
	var was := carried
	carried += delta
	if was < CARRIED_S and carried >= CARRIED_S:
		if work.goes_in():
			carried = -1.0
			Sound.play("step_wood", true, 0.8, -2.0)
			_becomes(KNOCKING)
			says("home", 2.4)
			return
		winced = 0.0
		Sound.play("hit_blunt", true, 1.25, -8.0)
		says("nearly")
	if carried > CARRIED_S * 2.0 + 0.3:
		carried = -1.0


## Where the tenon under the hand is: there, on its way, or knocking at a hole that isn't its own.
func tenon_at() -> Vector2:
	var there := HOLE - Vector2(0, HIGH[knocks])
	if doing >= KNOCKING:
		return there
	var lies := LYING[work.hand] - Vector2(0, 5)
	if carried < 0.0:
		return lies
	if carried < CARRIED_S:
		return lies.lerp(there, carried / CARRIED_S).round()
	var late := carried - CARRIED_S
	if late < 0.3:
		return there + Vector2(0 if still else roundi(sin(late * 60.0) * 1.5), -4)
	return there.lerp(lies, minf(1.0, (late - 0.3) / CARRIED_S)).round()


# --- The harness's hand --------------------------------------------------------------

func _bot_pushes() -> bool:
	if _bot_waits > 0.0:
		return false
	for knot: float in work.knots():
		var left := knot - Joinery.KNOT - work.far
		if left > 0.0 and left < 0.14 and work.speed > 0.2:
			return false
	return true


func _bot_joins() -> void:
	_bot_waits = 0.3
	var right := work.tenons.find_custom(func(one: Dictionary) -> bool: return one["joint"] == work.mortise["joint"] and not one["mirrored"])
	if work.hand != right:
		_choose(signi(right - work.hand))
	elif not work.fits():
		_turn(1)
	else:
		_try_it()


# --- What flies ------------------------------------------------------------------------

func _lets_fly(long: int) -> void:
	if long < 0:
		return
	var from := _mouth() + Vector2(2, -18)
	if still:
		lying.append(Vector2(from.x - 20, 190 + lying.size() * 5 % 16))
	else:
		flying.append({"frame": long, "at": from, "by": Vector2(-34, -46), "to": 190.0 + lying.size() * 5 % 16})


func _chips(where: Vector2, many: int) -> void:
	for i in 0 if still else many:
		bits.append({"at": where, "by": Vector2(randf_range(-36, 30), randf_range(-60, -8)), "left": randf_range(0.3, 0.7), "pale": i % 2 == 0})


func _falls_about(delta: float) -> void:
	for one in flying.duplicate():
		one["at"] += one["by"] * delta
		one["by"] += Vector2(0, 190) * delta
		if one["at"].y > one["to"]:
			flying.erase(one)
			lying.append(Vector2(one["at"].x, one["to"]))
	for bit in bits.duplicate():
		bit["left"] -= delta
		bit["at"] += bit["by"] * delta
		bit["by"] += Vector2(0, 260) * delta
		if bit["left"] <= 0.0:
			bits.erase(bit)


# --- What it says of itself ----------------------------------------------------------------

func _keys_now() -> String:
	match doing:
		PLANING, BROUGHT_BACK:
			return "{key:interact}  hold to push      Esc  leave"
		DRAWN, SAWING:
			return "{key:interact}  hold to saw      {key:move_up}/{key:move_down}  lean it      Esc  leave"
		JOINING:
			return "{key:move_left}/{key:move_right}  choose      {key:move_up}/{key:move_down}  turn it      {key:interact}  try it      Esc  leave"
		KNOCKING:
			return "{key:interact}  knock      Esc  leave"
		SHOWN:
			return "{key:interact}  go on" if looked_at() else ""
	return ""


func looks() -> int:
	if winced < 0.7:
		return WINCE
	if doing == SHOWN:
		return PLEASED if work.grade() > Afternoons.POOR else YOU
	if _looks_up > 0.0:
		return UP
	return YOU if _word_left > 0.0 and doing in [DRAWN, JOINING] or doing == PLANING and work.far == 0.0 else LOW


# --- Its picture -----------------------------------------------------------------------------

class Picture:
	extends Control

	var of: JoineryScreen


	func _put(what: String, frame: int, foot: Vector2, tint := Color.WHITE) -> void:
		GestureScreen.piece_on(self, ART, what, frame, foot, tint)


	func _draw() -> void:
		draw_texture(WALL, Vector2.ZERO)
		_put("gudrun", of.looks(), HER)
		draw_texture(BENCH, Vector2(0, BACK))
		for i in of.lying.size():
			_put("shaving_" + of.work.wood, i % 3, of.lying[i].round())
		if of.doing < JOINING:
			_plank()
		else:
			_joint()
		for one in of.flying:
			_put("ribbon_" + of.work.wood, one["frame"], one["at"])
		for bit in of.bits:
			draw_rect(Rect2((bit["at"] as Vector2).round(), Vector2.ONE * (2 if bit["pale"] else 1)), Color("fdf0ca") if bit["pale"] else Color("c8a064"))


	func _plank() -> void:
		var wood: String = of.work.wood
		var long := float(Joinery.LONG)
		if of.doing == FALLS:
			_cut_in_two()
			return
		draw_rect(Rect2(PLANK + Vector2(3, Joinery.WIDE + THICK), Vector2(long, 4)), Color(LINE, 0.4))
		draw_rect(Rect2(PLANK - Vector2.ONE, Vector2(long + 2, Joinery.WIDE + THICK + 2)), LINE)
		if of.doing >= DRAWN:
			_put("plank_" + wood, Joinery.PASSES, PLANK)
			_knots(Joinery.PASSES - 1, 0.0, long, false)
			_torn(Joinery.PASSES - 1, 0.0, long)
			_line(int(long * minf(1.0, of.since / DRAWN_S)) if of.doing == DRAWN else Joinery.LONG)
			if of.doing == SAWING:
				_kerf()
				var at := Vector2(of.work.cut.size(), of.work.height())
				var bob := sin(of._stroke * TAU / 0.3) * 3.0
				_put("saw", 0, PLANK + at + Vector2(-0.35, -0.94) * bob)
			return
		# Behind the plane it is a pass further on.
		var at_pass: int = of.work.at_pass
		var gone := roundf(long if of.doing == BROUGHT_BACK else of.work.far * long)
		for side: Array in [[at_pass + 1, 0.0, gone], [at_pass, gone, long]]:
			if side[2] > side[1]:
				_strip("plank_" + wood, side[0], side[1], side[2])
		_knots(mini(at_pass + 1, Joinery.PASSES - 1), 0.0, gone, false)
		_knots(at_pass, gone, long, at_pass == 0)
		_torn(at_pass, 0.0, gone)
		_torn(at_pass - 1, gone, long)
		var eased := not of.held and not of.bot
		if of.doing == BROUGHT_BACK:
			var back := smoothstep(0.1, 1.0, of.since / BACK_S)
			_put("plane", 1, PLANK + Vector2(long * (1.0 - back), PLANED_AT - 12.0 * sin(back * PI)))
			return
		var mouth := of._mouth()
		if of._long() >= 0:
			_put("ribbon_" + wood, of._long(), mouth + Vector2(2, -18))
		_put("plane", int(eased), mouth)


	func _strip(what: String, frame: int, from: float, to: float) -> void:
		var part := Rect2(from, 0, to - from, Joinery.WIDE + THICK)
		draw_texture_rect_region(WorldArt.texture(ART, what, frame), Rect2(PLANK + part.position, part.size), Rect2(part.position + Vector2.ONE, part.size))


	## The knots `at_pass` meets between `from` and `to`. The next one lights a little once the plane
	## comes to it slowly enough.
	func _knots(at_pass: int, from: float, to: float, rough: bool) -> void:
		for knot: float in of.work.piece["knots"][at_pass]:
			var x := knot * Joinery.LONG
			if x < from or x >= to:
				continue
			var ahead := x - of.work.far * Joinery.LONG
			var minded: bool = of.doing == PLANING and ahead > 0.0 and ahead < 70.0 and of.work.speed <= Joinery.TEARS and of.work.speed > 0.0
			_put("knot_" + of.work.wood, 0, PLANK + Vector2(x, PLANED_AT - 2), MINDED if minded else ROUGH if rough else Color.WHITE)


	func _torn(at_pass: int, from: float, to: float) -> void:
		if at_pass < 0:
			return
		for knot: float in of.work.torn[at_pass]:
			if knot * Joinery.LONG >= from and knot * Joinery.LONG < to:
				_put("torn_" + of.work.wood, 0, PLANK + Vector2(knot * Joinery.LONG, PLANED_AT - 2))


	## The pencil's, but where it was lifted.
	func _line(to: int) -> void:
		for run: Vector3i in _runs(of.line, mini(to, of.line.size())):
			if run.x % 37 != 5:
				draw_rect(Rect2(PLANK + Vector2(run.x, run.z), Vector2(run.y - run.x, 1)), PENCIL)


	func _kerf() -> void:
		for run: Vector3i in _runs(of.work.cut, of.work.cut.size()):
			draw_rect(Rect2(PLANK + Vector2(run.x, run.z), Vector2(run.y - run.x, 2)), LINE)


	## `heights` as level stretches: from, to, how high.
	static func _runs(heights: Variant, many: int) -> Array[Vector3i]:
		var out: Array[Vector3i] = []
		for x in many:
			var y := int(heights[x])
			if not out.is_empty() and out[-1].z == y:
				out[-1].y = x + 1
			else:
				out.append(Vector3i(x, x + 1, y))
		return out


	## What is under the cut leans out and drops; what stays has the shape the saw gave it.
	func _cut_in_two() -> void:
		var wood := WorldArt.texture(ART, "plank_" + of.work.wood, Joinery.PASSES)
		var late := maxf(0.0, of.since - 0.2)
		var drop := roundf(minf(3.0, late * 20.0) + 330.0 * late * late)
		var away := 0.0 if of.since < 0.85 else roundf(900.0 * pow(of.since - 0.85, 2.0) * 4.0)
		for run: Vector3i in _runs(of.work.cut, Joinery.LONG):
			var wide := float(run.y - run.x)
			var at := PLANK + Vector2(run.x + away, 0)
			draw_rect(Rect2(at + Vector2(-1, -1), Vector2(wide + 2, run.z + THICK + 2)), LINE)
		for run: Vector3i in _runs(of.work.cut, Joinery.LONG):
			var wide := float(run.y - run.x)
			var at := PLANK + Vector2(run.x + away, 0)
			draw_texture_rect_region(wood, Rect2(at, Vector2(wide, run.z)), Rect2(1 + run.x, 1, wide, run.z))
			draw_texture_rect_region(wood, Rect2(at + Vector2(0, run.z), Vector2(wide, THICK)), Rect2(1 + run.x, 1 + Joinery.WIDE, wide, THICK))
			var rest := Joinery.WIDE + THICK - run.z
			if drop < 110.0:
				draw_texture_rect_region(wood, Rect2(PLANK + Vector2(run.x, run.z + drop), Vector2(wide, rest)), Rect2(1 + run.x, 1 + run.z, wide, rest))
				draw_rect(Rect2(PLANK + Vector2(run.x, run.z + drop), Vector2(wide, 1)), LINE)


	func _joint() -> void:
		var comes := 0.0 if of.still or of.doing > JOINING else roundf(90.0 * pow(maxf(0.0, 1.0 - of.since / 0.3), 2.0))
		var work := of.work
		draw_rect(Rect2(HOLE + Vector2(-46, 42 + comes), Vector2(98, 5)), Color(LINE, 0.4))
		_put("mortise_" + String(work.mortise["joint"]), int(work.mortise["turns"]), HOLE + Vector2(0, comes))
		for i in work.tenons.size():
			if i != work.hand:
				_tenon(i, LYING[i] + Vector2(0, comes), HIGH[0], Color(0.72, 0.67, 0.74) if of.doing == JOINING else Color(0.5, 0.45, 0.55))
		_tenon(work.hand, of.tenon_at() + Vector2(0, comes), HIGH[of.knocks], Color.WHITE)
		if of.doing == KNOCKING:
			var down := of.knocked < 0.12
			_put("mallet", int(down), HOLE - Vector2(0, HIGH[of.knocks] + (0.0 if down else 26.0)))


	func _tenon(i: int, at: Vector2, high: float, tint: Color) -> void:
		var one: Dictionary = of.work.tenons[i]
		var what := "tenon_%s%s" % [one["joint"], "_mirrored" if one["mirrored"] else ""]
		if of.doing == JOINING:
			_put(what, one["turns"], at + Vector2(3, high + (10.0 if i == of.work.hand else 4.0)), Color(0.05, 0.03, 0.1, 0.45))
		if high > 0.0:
			_put(what, one["turns"], at + Vector2(0, high), SIDE * tint)
		_put(what, one["turns"], at, tint)
