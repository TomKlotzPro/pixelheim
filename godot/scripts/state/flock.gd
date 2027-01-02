class_name Flock
extends RefCounted
## areas: town quest
## Sheep as they go (the hand lent to Bram): each walks away from whoever comes at it, near the
## others and the way the others go, so that a dozen move as one thing with a shape. Fear passes
## from one to the next and wears off in the grass. Run at, one bolts. And one never does like the
## rest: it isn't afraid of anybody, and comes along behind. In the pen they are at home, and
## stay. It knows no picture, and asks what ground is open.

signal went_in(i: int)
signal bolted(i: int)

## How far off somebody is minded, and how near is run at.
const SEES := 62.0
const TOO_NEAR := 14.0
## What each keeps round itself, and how far off it still goes by the others.
const ROOM := 17.0
const KEEPS := 84.0
## Pixels a second: grazing, driven, run at.
const WALK := 14.0
const TROT := 62.0
const RUN := 112.0
const BOLT_S := 0.8
## The one that follows: how near it comes, and from how far off it has other things to do.
const HEEL := 27.0
const FOLLOWS := 150.0
## How near the gate those who are going anyway go in.
const DRAWS := 44.0
## How far from the field's edge they begin to turn along it.
const EDGE := 26.0

var at: PackedVector2Array
var way := PackedVector2Array()
var fear := PackedFloat32Array()
var home := PackedByteArray()
## The one that follows.
var odd := 0
## Where whoever herds them by `shepherded` is bound.
var wanted: Vector2
## How many were run at.
var ran := 0
var pen: Rect2
## The ground they keep to.
var field: Rect2
## The middle of the gate, in the pen's west side.
var gate: Vector2
## What can't be stepped over, each [from, to].
var fences: Array[PackedVector2Array] = []
## Whether a spot can be stood on.
var open: Callable
var _bolts := PackedFloat32Array()
var _rests := PackedFloat32Array()
var _steps := PackedVector2Array()
var _dice := RandomNumberGenerator.new()


func _init(spots: PackedVector2Array, which: int, the_field: Rect2, the_pen: Rect2, its_gate: Vector2, gap: float, is_open: Callable, seed := 1) -> void:
	at = spots
	odd = which
	field = the_field
	pen = the_pen
	gate = its_gate
	open = is_open
	_dice.seed = seed
	for i in at.size():
		way.append(Vector2.ZERO)
		fear.append(0.0)
		home.append(0)
		_bolts.append(0.0)
		_rests.append(_dice.randf_range(0.0, 3.0))
		_steps.append(Vector2.ZERO)
	var top := pen.position
	var foot := Vector2(pen.position.x, pen.end.y)
	fences = [PackedVector2Array([top, Vector2(pen.end.x, top.y)]), PackedVector2Array([top, gate - Vector2(0, gap / 2.0)]), PackedVector2Array([gate + Vector2(0, gap / 2.0), foot])]


## All of them, a moment on. `dog` is INF when there is none.
func step(delta: float, hero: Vector2, dog := Vector2.INF) -> void:
	# (His work is done: she is the hero's, and he would keep her off the gate.)
	if loose().is_empty():
		dog = Vector2.INF
	for i in at.size():
		_bolts[i] = maxf(0.0, _bolts[i] - delta)
		var wants := _settles(i) if home[i] else _follows(hero, dog) if i == odd else _flees(i, hero, dog, delta)
		way[i] = way[i].lerp(wants, 1.0 - exp(-(14.0 if _bolts[i] > 0.0 else 5.0) * delta))
		_moves(i, way[i] * delta)
		if not home[i] and pen.grow(-5.0).has_point(at[i]):
			home[i] = 1
			went_in.emit(i)


func all_in() -> bool:
	return 0 not in home


## How it went when the gate is shut (Afternoons).
func grade() -> int:
	return Afternoons.POOR if not all_in() else Afternoons.SUPERB if ran == 0 else Afternoons.GOOD


## Those still out who have to be sent.
func loose() -> Array[int]:
	var out: Array[int] = []
	for i in at.size():
		if not home[i] and i != odd:
			out.append(i)
	return out


## The way a good shepherd standing at `from` walks now: round them, never through, to behind
## whoever strays or behind them all; then in by the gate, the last one at their heels.
func shepherded(from: Vector2) -> Vector2:
	var out := loose()
	if out.is_empty():
		# Back for her where she hasn't kept up.
		var lost := not home[odd] and from.distance_to(at[odd]) > 60.0
		wanted = _by_the_gate(from, at[odd] if lost else gate + Vector2(-20.0, 0.0) if from.x < gate.x - 4.0 and absf(from.y - gate.y) > 5.0 else pen.get_center())
		return from.direction_to(wanted)
	var mid := Vector2.ZERO
	for i in out:
		mid += at[i] / out.size()
	var stray := out[0]
	var nearest := out[0]
	for i in out:
		if at[i].distance_to(mid) > at[stray].distance_to(mid):
			stray = i
		if at[i].distance_to(from) < at[nearest].distance_to(from):
			nearest = i
	var wide := at[stray].distance_to(mid)
	# By the front of the gate, unless they are there: round the corner of the pen if need be.
	var to := gate + Vector2(20.0, 0.0)
	if mid.x > gate.x - 12.0:
		to = pen.position + Vector2(-44.0, -14.0)
	elif absf(mid.y - gate.y) > 14.0:
		to = gate + Vector2(-34.0, 0.0)
	var strays := wide > 20.0 + 9.0 * sqrt(out.size())
	var hub := at[stray] if strays else mid
	var girth := 0.0 if strays else wide
	var behind := mid.direction_to(at[stray]) if strays else to.direction_to(mid)
	var off := from - hub
	# From the side, where there is no room to come up behind them: the side one is on.
	for aside: float in [0.0, 0.5, 1.0, 1.5, -0.5, -1.0, -1.5]:
		var from_there := behind.rotated(aside if behind.angle_to(off) > 0.0 else -aside)
		var spot := hub + from_there * (girth + 36.0)
		if open.call(spot) and open.call(hub + from_there * (girth + 18.0)) and passes(hub, spot):
			behind = from_there
			break
	var turn := off.angle_to(behind)
	var near := from.distance_to(at[nearest])
	wanted = hub + behind * (girth + 36.0)
	if not passes(from, wanted):
		wanted = _by_the_gate(from, wanted)
		return from.direction_to(wanted)
	var goes := from.direction_to(wanted)
	if off.length() < girth + 70.0:
		if absf(turn) > 0.4:
			goes = off.normalized().rotated(signf(turn) * PI / 2.0) + off.normalized() * clampf((girth + 42.0 - off.length()) / 16.0, -1.0, 1.0)
		else:
			# Behind them: as near as moves them, no nearer.
			goes = from.direction_to(hub) * clampf((near - 31.0) / 8.0, -1.0, 1.0)
	if near < 30.0:
		goes += at[nearest].direction_to(from) * (30.0 - near) / 10.0
	return goes.limit_length(1.0)


## `to`, or what comes first on the way there from `from` when the hurdles stand between: the
## corner of the pen from over it, the front of the gate from within.
func _by_the_gate(from: Vector2, to: Vector2) -> Vector2:
	var front := gate + Vector2(-20.0, 0.0)
	var corner := pen.position + Vector2(-20.0, -14.0)
	if passes(from, to):
		return to
	for by: Vector2 in [front, corner]:
		if passes(from, by) and passes(by, to):
			return by
	return front if pen.has_point(from) else corner


## What they want, near the field's edge: not out of it but along it, the gate's way.
func _turned(here: Vector2, wants: Vector2) -> Vector2:
	# Above the pen: along its hurdles to the gate.
	if wants.y > 0.0 and here.x > pen.position.x - 6.0 and here.y < pen.position.y and here.y > pen.position.y - 18.0:
		return Vector2(-absf(wants.x) - wants.y, -0.2)
	var near := here - field.position
	var far := field.end - here
	var inward := Vector2(maxf(0.0, EDGE - near.x) - maxf(0.0, EDGE - far.x), maxf(0.0, EDGE - near.y) - maxf(0.0, EDGE - far.y)) / EDGE
	var out := -wants.dot(inward.normalized())
	if inward == Vector2.ZERO or out <= 0.0:
		return wants
	var along := inward.normalized().orthogonal()
	if along.dot(gate - here) < 0.0:
		along = -along
	return wants + inward * out * 1.3 + along * out * 0.9


func _flees(i: int, hero: Vector2, dog: Vector2, delta: float) -> Vector2:
	var here := at[i]
	var push := Vector2.ZERO
	var scare := 0.0
	for who: Vector2 in [hero, dog]:
		if who == Vector2.INF or here.distance_to(who) > SEES:
			continue
		var hard := clampf(inverse_lerp(SEES, TOO_NEAR, here.distance_to(who)), 0.0, 1.0)
		push += who.direction_to(here) * hard
		scare = maxf(scare, hard)
		if here.distance_to(who) < TOO_NEAR and _bolts[i] == 0.0:
			_bolts[i] = BOLT_S
			_steps[i] = who.direction_to(here).rotated(_dice.randf_range(-0.7, 0.7))
			fear[i] = 1.0
			if who == hero:
				ran += 1
			bolted.emit(i)
	if _bolts[i] > 0.0:
		return _steps[i] * RUN
	var mid := Vector2.ZERO
	var along := Vector2.ZERO
	var apart := Vector2.ZERO
	var heard := 0.0
	var near := 0
	for j in at.size():
		if j == i or home[j]:
			continue
		var off := here - at[j]
		var far := off.length()
		if far < ROOM:
			apart += (off / far if far > 0.1 else Vector2.RIGHT.rotated(i)) * (1.0 - far / ROOM)
		if far < KEEPS and j != odd:
			mid += at[j]
			along += way[j]
			heard = maxf(heard, fear[j] * (1.0 - far / KEEPS) * 0.9)
			near += 1
	var wary := maxf(scare, heard)
	fear[i] = move_toward(fear[i], wary, (5.0 if wary > fear[i] else 0.5) * delta)
	var wants := push * 1.5 + apart * 1.7
	if near > 0:
		wants += (mid / near - here).limit_length(40.0) / 40.0 * fear[i]
		wants += along / near / TROT * 0.9 * fear[i]
	# (Not while somebody stands in it.)
	if fear[i] > 0.08 and here.distance_to(gate) < DRAWS and minf(gate.distance_to(hero), gate.distance_to(dog)) > 22.0:
		wants += here.direction_to(gate + Vector2(18.0, 0.0)) * 1.4
	if fear[i] < 0.06 and apart == Vector2.ZERO:
		return _grazes(i, mid / near if near > 0 else here)
	return _turned(here, wants).limit_length(1.0) * lerpf(WALK, TROT, fear[i])


## Head down: a step now and then, sooner towards the others than away from them.
func _grazes(i: int, others: Vector2) -> Vector2:
	_rests[i] -= 1.0 / 60.0
	if _rests[i] < -0.9:
		_rests[i] = _dice.randf_range(1.5, 5.0)
	elif _rests[i] < 0.0 and _steps[i] == Vector2.ZERO:
		_steps[i] = Vector2.RIGHT.rotated(_dice.randf_range(-PI, PI)) if at[i].distance_to(others) < 46.0 else at[i].direction_to(others)
	if _rests[i] >= 0.0:
		_steps[i] = Vector2.ZERO
	return _steps[i] * WALK


## The one that isn't afraid: along behind, as far as your heels. The dog it minds.
func _follows(hero: Vector2, dog: Vector2) -> Vector2:
	var here := at[odd]
	if dog != Vector2.INF and here.distance_to(dog) < SEES * 0.7:
		return dog.direction_to(here) * TROT
	var far := here.distance_to(hero)
	if far > FOLLOWS:
		return Vector2.ZERO
	if not passes(here, hero):
		return here.direction_to(_by_the_gate(here, hero)) * TROT
	if far < HEEL - 9.0:
		return hero.direction_to(here) * WALK * 1.6
	return here.direction_to(hero) * lerpf(WALK, TROT, clampf((far - HEEL) / 50.0, 0.0, 1.0)) if far > HEEL else Vector2.ZERO


## At home: to a place of its own in the straw.
func _settles(i: int) -> Vector2:
	var across := ceili(at.size() / 2.0)
	var spot := pen.position + Vector2((i % across + 0.6 + 0.35 * (i / across)) * pen.size.x / (across + 0.4), pen.size.y * (0.34 if i < across else 0.8))
	return at[i].direction_to(spot) * WALK * 1.7 if at[i].distance_to(spot) > 2.0 else Vector2.ZERO


## Along what stands in the way, or round it, some by one side and some by the other.
func _moves(i: int, by: Vector2) -> void:
	var side := 1.0 if i % 2 == 0 else -1.0
	for how: Vector2 in [by, Vector2(by.x, 0.0), Vector2(0.0, by.y), by.rotated(1.7 * side), by.rotated(-1.7 * side), by.rotated(2.4 * side), by.rotated(-2.4 * side)]:
		if how.length() > maxf(0.001, 0.25 * by.length()) and passes(at[i], at[i] + how + how.normalized() * 3.0) and (home[i] or _stands(at[i] + how) or not _stands(at[i])):
			at[i] += how
			return
	way[i] *= 0.5


func _stands(spot: Vector2) -> bool:
	return field.has_point(spot) and open.call(spot)


func passes(from: Vector2, to: Vector2) -> bool:
	for fence in fences:
		if Geometry2D.segment_intersects_segment(from, to, fence[0], fence[1]) != null:
			return false
	return true
