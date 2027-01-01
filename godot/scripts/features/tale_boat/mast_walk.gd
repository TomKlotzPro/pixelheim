class_name MastWalk
extends RefCounted
## areas: travel story
## Hob's way down to the jetty with a mast on his shoulder, without a picture
## (MastScene draws it): he keeps his pace, and turns right round, mast and all, to
## answer whoever says good morning. Whoever the hero has hushed first says nothing;
## the mast goes over who is ducking and into who is not. `tick` tells what came about.

## Pixels a second, and how far ahead of him or behind the hero may be before he waits.
const PACE := 40.0
const WAITS := 190.0
## At the jetty's end, nearer: nobody should miss the mast going up.
const WATCHES := 100.0
## Half the mast, on the ground's plane; what is seen of its depth; how near his own
## feet it goes over everybody.
const HALF := 46.0
const DEEP := 0.63
const CLEAR := 9.0
## How long they are at it: the call, the turn there, his answer, the turn back.
const CALL_S := 0.7
const TURN_S := 0.55
const SAYS_S := 0.9
## The corners of his way, in pixels.
const WAY: Array[Vector2] = [Vector2(648, 270), Vector2(400, 274), Vector2(400, 290), Vector2(516, 298), Vector2(520, 380), Vector2(520, 490)]

var along := 0.0
## The way the mast points, in radians on the ground's plane.
var angle := PI
## "walks", "waits", "call", "turn", "says", "back", "there".
var step := "walks"
var since := 0.0
## Each who says good morning: {along (where he is when they do), at, loud (cannot
## be hushed), hushed, done}.
var folk: Array[Dictionary] = []
var bonks := 0
var ducked := 0
var greeted := 0
var _curve := Curve2D.new()
var _from := 0.0
var _by := 0.0
var _now := -1
## Whether this sweep has gone over, or into, the hero.
var _passed := false


func _init() -> void:
	for corner in WAY:
		_curve.add_point(corner)


func far() -> float:
	return _curve.get_baked_length()


func at() -> Vector2:
	return _curve.sample_baked(along)


## Somebody standing `where`, who speaks as he comes by.
func stands(where: Vector2, loud := false) -> void:
	# Abreast of them, but for the length of a breath: he is then a step short.
	folk.append({"at": where, "along": _curve.get_closest_offset(where) - 12.0, "loud": loud, "hushed": false, "done": false})


## The way he walks at where he is.
func heading() -> Vector2:
	return (_curve.sample_baked(minf(along + 3.0, far())) - _curve.sample_baked(maxf(along - 3.0, 0.0))).normalized()


## Hushed in time: false for who has spoken, or never can be.
func hush(who: int) -> bool:
	if folk[who]["done"] or folk[who]["hushed"] or folk[who]["loud"]:
		return false
	folk[who]["hushed"] = true
	return true


func tick(delta: float, hero: Vector2, ducking: bool) -> Array[String]:
	var out: Array[String] = []
	since += delta
	match step:
		"walks", "waits":
			if hero.distance_to(at()) > WAITS:
				step = "waits"
				return out
			step = "walks"
			along = minf(along + PACE * delta, far())
			# It comes round after him at a corner, as slowly as he means it to.
			var ahead := heading()
			angle += clampf(angle_difference(angle, ahead.angle()), -2.0 * delta, 2.0 * delta)
			for i in folk.size():
				if along >= folk[i]["along"] and not folk[i]["done"]:
					folk[i]["done"] = true
					if folk[i]["hushed"]:
						out.append("hushed:%d" % i)
						continue
					_now = i
					greeted += 1
					_on("call")
					out.append("calls:%d" % i)
					return out
			if along >= far() and hero.distance_to(at()) < WATCHES:
				_on("there")
				out.append("there")
		"call":
			if since >= CALL_S:
				_turn("turn", PI)
		"turn", "back":
			var was := angle
			angle = _from + _by * smoothstep(0.0, 1.0, clampf(since / TURN_S, 0.0, 1.0))
			if step == "turn" and not folk[_now]["loud"] and sweeps(was, angle, (folk[_now]["at"] as Vector2) - at()):
				out.append("knocks:%d" % _now)
			if not _passed and sweeps(was, angle, hero - at()):
				_passed = true
				if ducking:
					ducked += 1
				else:
					bonks += 1
				out.append("over" if ducking else "bonk")
			if since >= TURN_S:
				if step == "turn":
					_on("says")
					out.append("answers:%d" % _now)
				else:
					_on("walks")
		"says":
			if since >= SAYS_S:
				_turn("back", -_by)
	return out


func _on(next: String) -> void:
	step = next
	since = 0.0


func _turn(next: String, by: float) -> void:
	_on(next)
	_from = angle
	_by = by
	_passed = false


## Whether the mast, turned from `was` to `now`, goes through what stands `off` him.
static func sweeps(was: float, now: float, off: Vector2) -> bool:
	var flat := Vector2(off.x, off.y / DEEP)
	if flat.length() < CLEAR or flat.length() > HALF + 5.0 or is_equal_approx(was, now):
		return false
	# Either end of it.
	for end: float in [0.0, PI]:
		var to := fposmod((flat.angle() + end - was) * signf(now - was), TAU)
		if to <= absf(now - was):
			return true
	return false
