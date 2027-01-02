class_name SailLesson
extends RefCounted
## areas: travel story
## The first lesson, learnt by doing it: out of the bay, with the wind, against it, the
## sail let right out, a whole turn about, and home. `tick` is given how she sails and
## says when a step is done. The one who watches, and what he says, are the tale's.

const STEPS: Array[String] = ["out", "with", "against", "full", "round", "home"]
## Long enough to feel it.
const HOLDS_S := 0.8
## Where she is out, on the Offing: water to run on before the wind from there, where in
## the bay the haze had her four seconds east of the jetty.
const OUT := Vector2i(91, 8)

var step := 0
var _held := 0.0
var _turned := 0.0
var _last := 0.0


func now() -> String:
	return STEPS[step]


## True as the step in hand is done; `out` once the bay is behind her. The wind is out of
## the west (Boat.pace).
func tick(delta: float, heading: float, speed: float, let_out: bool, out := true) -> bool:
	var turned := angle_difference(_last, heading)
	_last = heading
	var held := false
	match now():
		"out":
			if out:
				_next()
			return out
		"with":
			held = cos(heading) > 0.6 and speed > 120.0
		"against":
			held = cos(heading) < -0.6 and speed > 70.0
		"full":
			held = let_out and speed > 130.0
		"round":
			# Either way about; what she is turned back doesn't count.
			_turned += turned
			if absf(_turned) < TAU * 0.85:
				return false
			_next()
			return true
		"home":
			return false
	_held = _held + delta if held else maxf(0.0, _held - delta)
	if _held < HOLDS_S:
		return false
	_next()
	return true


func _next() -> void:
	step += 1
	_held = 0.0
	_turned = 0.0
