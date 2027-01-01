class_name BellRound
extends RefCounted
## areas: travel story
## Three times round Saltmere's bell buoy and home, as Old Pike counts it: either way
## about, near or far. `tick` is given where she is in the bay (INF out of it) and says
## when she has been round once more; the seconds are his strokes.

const LAPS := 3
## The bell, in the bay's pixels (Hamlet.DRESSING's buoy).
const BELL := Vector2(656, 500)

var laps := 0
var seconds := 0.0
var _round := 0.0
var _last := INF


func tick(delta: float, at: Vector2) -> bool:
	seconds += delta
	if at == Vector2.INF:
		_last = INF
		return false
	var now := (at - BELL).angle()
	if _last != INF:
		_round += angle_difference(_last, now)
	_last = now
	if laps >= LAPS or absf(_round) < TAU:
		return false
	_round = 0.0
	laps += 1
	return true
